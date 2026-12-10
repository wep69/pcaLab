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

theta <- 2*pi*(0:89)/90
x_curve <- cbind(cos(theta), sin(theta), .4*cos(2*theta))
K <- exp(-.5*as.matrix(dist(x_curve))^2)
H <- diag(90)-matrix(1/90,90,90)
Kc <- H %*% K %*% H
stopifnot(max(abs(colSums(Kc))) < 1e-10)
e <- eigen(Kc, symmetric=TRUE, only.values=TRUE)$values
sum(e[1:2])/sum(e)
f_curve <- pca_fit(x_curve, method="kernel", kernel="rbf", sigma=.5,
                   center=FALSE, scale=FALSE, ncomp=2)
stopifnot(isTRUE(all.equal(as.numeric(f_curve$eigenvalues),e[1:2]/89,
                           tolerance=1e-8)))

y <- c(1,0,1,0); pr <- c(.8,.2,.6,.4)
bernoulli_deviance <- function(y,p) -2*sum(ifelse(y==1,log(p),log1p(-p)))
bernoulli_deviance(y,pr)
bernoulli_deviance(y,rep(.5,4))
z <- c(0,1,4,7); mu <- c(.5,1,3,6)
terms <- mu-z
idx <- z>0
terms[idx] <- terms[idx]+z[idx]*log(z[idx]/mu[idx])
2*sum(terms)

case <- get_case("G07"); x <- case$x
closed <- x/rowSums(x)
logx <- log(closed); clr <- sweep(logx,1,rowMeans(logx),"-")
Q <- qr.Q(qr(contr.helmert(ncol(x))))
ilr <- clr %*% Q
stopifnot(max(abs(as.vector(dist(clr))-as.vector(dist(ilr))))<1e-10)
f_rel <- pca_fit(closed,method="compositional",coordinate="ilr",
                 center=TRUE,scale=FALSE,ncomp=3)

g <- get_case("G06")
z <- scale(g$x)
m <- rowsum(z,g$data$plot)/as.vector(table(g$data$plot))
b <- m[match(g$data$plot,rownames(m)),,drop=FALSE]
w <- z-b
stopifnot(isTRUE(all.equal(sum(z^2),sum(w^2)+sum(b^2))))
pca_fit(g$x,method="multilevel",subject=g$data$plot,level="within",ncomp=2)
first <- g$data$plot==g$data$plot[1]
ord <- order(g$data$day[first])
x_one <- g$x[first,,drop=FALSE][ord,,drop=FALSE]
pca_fit(x_one,method="dynamic",lags=1,include_current=TRUE,ncomp=2)

grid <- c(0,1,2,4,7)
F <- outer(sin((1:8)*.3),grid)+outer(cos(1:8),sqrt(grid))
f <- pca_fit(F,method="functional",grid=grid,smooth=FALSE,scale=FALSE,ncomp=2)
phi <- f$extra$eigenfunctions
W <- diag(f$extra$quadrature_weights)
stopifnot(isTRUE(all.equal(unname(crossprod(phi,W%*%phi)),diag(2),tolerance=1e-8)))
