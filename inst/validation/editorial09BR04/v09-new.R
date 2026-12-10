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

g <- get_case("G03"); d <- g$data
model_data <- transform(d,trt=factor(trt),block=factor(block))
X <- model.matrix(~trt+block,model_data)
stopifnot(qr(X)$rank==ncol(X))
new <- expand.grid(trt=levels(model_data$trt),block=levels(model_data$block))
new$trt <- factor(new$trt,levels=levels(model_data$trt))
new$block <- factor(new$block,levels=levels(model_data$block))
Q <- model.matrix(~trt+block,new)
P <- Q %*% qr.coef(qr(X),g$x)
adj <- rowsum(P,new$trt)/as.vector(table(new$trt))
obs <- rowsum(g$x,model_data$trt)/as.vector(table(model_data$trt))
max(abs(adj-obs))
obj <- pca_data(g$x,observation_id=d$observation_id,metadata=model_data)
design <- pca_design(obj,"trt",block="block",design="RCBD")
f <- pca_experiment(obj,design,level="adjusted_means",formula=~trt+block,ncomp=2)
print(f)

g <- get_case("G10"); x <- g$x
f_all <- pca_fit(x,scale=FALSE,ncomp=2)
f_omit <- pca_fit(x[-1,,drop=FALSE],scale=FALSE,ncomp=2)
s <- svd(crossprod(f_all$loadings,f_omit$loadings),nu=0,nv=0)$d
acos(pmin(1,pmax(0,min(s))))*180/pi
print(pca_diagnose(f_all))
if (requireNamespace("rrcov",quietly=TRUE)) {
  alt <- try(pca_fit(x,method="robust",scale=FALSE,ncomp=2),silent=TRUE)
  print(alt)
}

g <- get_case("G07"); x <- g$x
train <- x[1:48,,drop=FALSE]; test <- x[49:72,,drop=FALSE]
mu <- colMeans(train); sdv <- apply(train,2,sd)
z <- scale(train,center=mu,scale=sdv)
a <- scale(test,center=mu,scale=sdv)
v <- svd(z)$v
err <- sapply(1:ncol(v),function(k) {
  b <- v[,seq_len(k),drop=FALSE]
  mean((a-a%*%b%*%t(b))^2)
})
stopifnot(all(diff(err)<=1e-10)); err
