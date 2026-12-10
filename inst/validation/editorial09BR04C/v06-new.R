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

# r04c-kernel-prediction, eval=FALSE
X <- get_case("G07")$x
train <- X[1:60, , drop=FALSE]
new <- X[61:72, , drop=FALSE]
mu <- colMeans(train); ss <- apply(train, 2, sd)
A <- scale(train, center=mu, scale=ss)
B <- scale(new, center=mu, scale=ss)
rbf <- function(a,b,gamma) exp(-gamma*pmax(outer(rowSums(a^2),rowSums(b^2),"+")-2*a%*%t(b),0))
gamma <- 0.3
K <- rbf(A,A,gamma); Kn <- rbf(B,A,gamma)
H <- diag(nrow(A))-1/nrow(A)
Kc <- H%*%K%*%H
E <- eigen(Kc,symmetric=TRUE)
alpha <- sweep(E$vectors[,1:2,drop=FALSE],2,sqrt(E$values[1:2]),"/")
center_cross <- function(x) sweep(sweep(x,2,colMeans(K),"-"),1,rowMeans(x),"-")+mean(K)
Tnew <- center_cross(Kn)%*%alpha
stopifnot(max(abs(center_cross(K)-Kc)) < 1e-10)
stopifnot(max(abs(center_cross(Kn[1,,drop=FALSE])%*%alpha-Tnew[1,,drop=FALSE])) < 1e-10)

# r04c-composition-limits, eval=FALSE
X0 <- rbind(c(0,2,8),c(.1,2,8))
clr <- function(x) sweep(log(x),1,rowMeans(log(x)),"-")
for (delta in c(.01,.1,.5)) {
  Z <- clr(X0+delta)
  print(c(delta=delta,logratio=log((X0[1,1]+delta)/(X0[1,2]+delta)),distance=as.numeric(dist(Z))))
}
