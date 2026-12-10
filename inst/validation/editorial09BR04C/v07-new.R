# R04C new recipes only. Requires installed pcaLab.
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

# r04c-factorial-estimability, eval=FALSE
g <- get_case("G04")
m <- transform(g$data, N_level=factor(N_level), water=factor(water))
D <- model.matrix(~N_level*water,m)
keep <- !(m$N_level==levels(m$N_level)[1] & m$water==levels(m$water)[1])
m2 <- m[keep,,drop=FALSE]
D2 <- model.matrix(~N_level*water,m2)
Da <- model.matrix(~N_level+water,m2)
print(rbind(full=c(columns=ncol(D),rank=qr(D)$rank),
            missing_cell=c(columns=ncol(D2),rank=qr(D2)$rank),
            additive=c(columns=ncol(Da),rank=qr(Da)$rank)))

# r04c-block-duplication, eval=FALSE
x <- get_case("G07")$x
A <- scale(x[,1:3]); B <- scale(x[,4:5])
G <- function(z) tcrossprod(z)/sum(z^2)
stopifnot(max(abs(G(A)-G(cbind(A,A))))<1e-10)
print(max(abs(G(A)-G(cbind(A,A[,1])))))
print(eigen(G(A)+G(B),symmetric=TRUE,only.values=TRUE)$values[1:3])
