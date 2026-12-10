# New R04 recipes only. Requires installed pcaLab.
library(pcaLab)
root <- system.file("validation", "editorial09BR01", package="pcaLab")
stopifnot(nzchar(root))
registry <- read.csv(file.path(root,"dataset_registry.csv"), stringsAsFactors=FALSE)
get_case <- function(id) {
  r <- registry[registry$dataset==id,,drop=FALSE]
  stopifnot(nrow(r)==1L)
  d <- read.csv(file.path(root,"datasets",r$file),stringsAsFactors=FALSE)
  vars <- strsplit(r$response_columns,";",fixed=TRUE)[[1L]]
  list(data=d, x=as.matrix(d[,vars,drop=FALSE]), registry=r)
}

Z <- matrix(c(-2,-1,-1,-2,1,0,2,3),ncol=2,byrow=TRUE)
S <- cov(Z)
stopifnot(max(abs(S-matrix(c(10,10,10,14),2,2)/3))<1e-12)
ee <- eigen(S,symmetric=TRUE)
angles <- (0:180)*pi/180
U <- cbind(cos(angles),sin(angles))
v <- rowSums((U%*%S)*U)
c(grid_angle=which.max(v)-1,grid_max=max(v),eigenvalue=ee$values[1])
f <- pca_fit(Z,center=TRUE,scale=FALSE,ncomp=2)
stopifnot(isTRUE(all.equal(as.numeric(f$eigenvalues),ee$values,tolerance=1e-8)))

g <- get_case("G01"); x <- g$x
x2 <- x; x2[,1] <- 1000*x2[,1]
colnames(x2)[1] <- "yield_kg_ha"
f1 <- pca_fit(x,scale=FALSE); f2 <- pca_fit(x2,scale=FALSE)
f3 <- pca_fit(x,scale=TRUE); f4 <- pca_fit(x2,scale=TRUE)
frac <- function(f) f$eigenvalues[1]/sum(f$eigenvalues)
sapply(list(f1,f2,f3,f4),frac)
stopifnot(isTRUE(all.equal(as.numeric(f3$eigenvalues),as.numeric(f4$eigenvalues),tolerance=1e-8)))

z <- scale(x); s <- svd(z)
errs <- sapply(0:ncol(z),function(k) {
 if(k==0) return(sum(z^2))
 V <- s$v[,seq_len(k),drop=FALSE]
 sum((z-z%*%V%*%t(V))^2)
})
errs; stopifnot(all(diff(errs)<=1e-10))

g <- get_case("G02"); x <- g$x; labels <- g$data$trt
mu <- colMeans(x); sc <- apply(x,2,sd)
z <- scale(x,center=mu,scale=sc); V <- svd(z)$v[,1:2]
T <- z%*%V
mt <- rowsum(T,labels)/as.vector(table(labels))
mx <- rowsum(x,labels)/as.vector(table(labels))
stopifnot(isTRUE(all.equal(mt,scale(mx,center=mu,scale=sc)%*%V,tolerance=1e-9)))

a <- pca_teach_lab_data(scenario="balanced",angle=45,rank=1)
b <- pca_teach_lab_data(scenario="mixed_units",standardize=FALSE,rank=2)
c <- pca_teach_lab_data(scenario="outlier",rank=2)
str(a$projection,max.level=1)
if(requireNamespace("shiny",quietly=TRUE)) {
 app <- pca_teach_lab_app(run=FALSE)
 stopifnot(inherits(app,"shiny.appobj"))
}
