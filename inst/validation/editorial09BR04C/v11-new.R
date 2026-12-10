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

# r04c-whitening, eval=FALSE
g <- get_case("G09")
A <- scale(g$x)
S <- svd(A)
T <- sweep(S$u[,1:3,drop=FALSE],2,S$d[1:3],"*")
lam <- S$d[1:3]^2/(nrow(A)-1)
W <- sweep(T,2,sqrt(lam),"/")
stopifnot(max(abs(cov(W)-diag(3)))<1e-10)
print(c(distance_correlation=cor(as.vector(dist(T)),as.vector(dist(W)))))
set.seed(91); a <- kmeans(T,centers=3,nstart=30)
set.seed(91); b <- kmeans(W,centers=3,nstart=30)
print(table(a$cluster,b$cluster))

# r04c-ward-identity, eval=FALSE
g <- get_case("G09"); z <- scale(g$x)
T <- svd(z)$u[,1:2,drop=FALSE]%*%diag(svd(z)$d[1:2])
A <- T[1:12,,drop=FALSE]; B <- T[13:32,,drop=FALSE]
ss <- function(x) sum(sweep(x,2,colMeans(x),"-")^2)
actual <- ss(rbind(A,B))-ss(A)-ss(B)
expected <- nrow(A)*nrow(B)/(nrow(A)+nrow(B))*sum((colMeans(A)-colMeans(B))^2)
stopifnot(abs(actual-expected)<1e-10)
