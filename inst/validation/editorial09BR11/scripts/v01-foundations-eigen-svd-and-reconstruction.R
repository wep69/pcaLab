# pcaLab 0.8.0.9018 | v01 | PCA Foundations: Rotation, Eigenvalues, Eigenvectors, SVD, and Reconstruction
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 16, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval=FALSE, collapse=TRUE, comment="#>")

# ---- block 2, source line 24, {r registry} ----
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

# ---- block 3, source line 132, {r hand-matrix} ----
A <- matrix(c(-2,-1,-1,-2,1,0,2,3), ncol=2, byrow=TRUE,
            dimnames=list(NULL,c("trait1","trait2")))
S <- crossprod(A)/3
E <- eigen(S, symmetric=TRUE)
D <- svd(A)
stopifnot(max(abs(E$values-D$d^2/3)) < 1e-10)
fit_hand <- pca_fit(A, center=TRUE, scale=FALSE, ncomp=2)
fit_hand$eigenvalues
sum((A-pca_reconstruct(fit_hand, ncomp=1))^2)
rotation <- pca_teach_rotation(A, angle=37)
stopifnot(max(abs(as.matrix(dist(rotation$data$original))-
                  as.matrix(dist(rotation$data$rotated)))) < 1e-10)
pca_teach_variance(A, angles=seq(0,180,by=1))$data
pca_teach_eigen(A, scale=FALSE)$data
pca_teach_svd(A, scale=FALSE)$data

# ---- block 4, source line 164, {r crop-geometry} ----
g <- get_case("G01")
X <- g$x
fit <- pca_fit(X, center=TRUE, scale=TRUE, ncomp=4)
Z <- scale(X)
s <- svd(Z)
stopifnot(max(abs(fit$eigenvalues-s$d^2/(nrow(Z)-1))) < 1e-8)
loss <- sapply(1:4, function(k) sum((Z-
  pca_reconstruct(fit, ncomp=k, original_scale=FALSE))^2))
loss
pca_teach_reconstruction(fit)$data
pca_plot(fit, type="scree")

# ---- block 5, source line 192, {r near-tie-and-rank} ----
B <- diag(c(1.60,1.58,.40)); C <- B
C[1,2] <- C[2,1] <- .05
V <- eigen(B,symmetric=TRUE)$vectors
W <- eigen(C,symmetric=TRUE)$vectors
acos(abs(sum(V[,1]*W[,1])))*180/pi
norm(tcrossprod(V[,1:2])-tcrossprod(W[,1:2]),type="F")
G12 <- get_case("G12")$x
D12 <- svd(scale(G12),nu=0,nv=0)$d
sum(D12 > max(D12)*1e-10)

# ---- block 6, source line 232, {r dual-rank} ----
X <- get_case("G01")$x[,1:2,drop=FALSE]
Z <- scale(cbind(X, combination=2*X[,1]+X[,2]), scale=FALSE)
G <- tcrossprod(Z)/(nrow(Z)-1)
S <- crossprod(Z)/(nrow(Z)-1)
Eg <- eigen(G,symmetric=TRUE)
keep <- which(Eg$values>max(Eg$values)*1e-10)
Vdual <- sweep(crossprod(Z,Eg$vectors[,keep,drop=FALSE]),2,
               sqrt((nrow(Z)-1)*Eg$values[keep]),"/")
stopifnot(length(keep)==2L)
stopifnot(max(abs(crossprod(Vdual)-diag(length(keep))))<1e-8)

# ---- block 7, source line 317, {r dual-geometry-r03c} ----
Z01 <- scale(get_case('G01')$x)
S01 <- crossprod(Z01)/(nrow(Z01)-1)
G01_dual <- tcrossprod(Z01)/(nrow(Z01)-1)
e1 <- eigen(S01, symmetric=TRUE)$values
e2 <- eigen(G01_dual, symmetric=TRUE)$values
stopifnot(max(abs(e1-e2[seq_along(e1)])) < 1e-8)

# ---- block 8, source line 350, {r row-accounting-r03c} ----
s01 <- svd(Z01)
T01 <- Z01 %*% s01$v[,1:2,drop=FALSE]
Zhat01 <- T01 %*% t(s01$v[,1:2,drop=FALSE])
row_loss <- rowSums((Z01-Zhat01)^2)
stopifnot(max(abs(rowSums(Z01^2)-rowSums(T01^2)-row_loss)) < 1e-8)
lev <- rowSums(s01$u[,1:2,drop=FALSE]^2)
stopifnot(abs(sum(lev)-2)<1e-8)
c(total=rowSums(Z01^2)[1], retained=rowSums(T01^2)[1],
  residual=row_loss[1], max_leverage=max(lev))
