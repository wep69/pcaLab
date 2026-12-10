# pcaLab 0.8.0.9018 | v20 | Eigenvectors, correlations and contribution geometry
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 55, {r} ----
f_metrics <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
vm <- pca_variable_metrics(f_metrics, c(1,2))
vm$variable

# ---- block 4, source line 78, {r, eval=FALSE} ----
library(pcaLab)
z <- scale(iris[,1:4]); p <- prcomp(z,center=FALSE,scale.=FALSE)
V <- p$rotation; lambda <- p$sdev^2
r <- sweep(V,2,sqrt(lambda),"*")
stopifnot(max(abs(colSums(100*V^2)-100))<1e-10)
stopifnot(max(abs(r-cor(z,p$x)))<1e-10)

# ---- block 5, source line 121, r ----
pca_variable_metrics(fit, components = seq_len(fit$ncomp), tolerance = 1e-8)

# ---- block 6, source line 137, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_metrics(f, c(1,2))$axis
f <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
pca_variable_metrics(f, c(1,3))$variable
f <- pca_fit(cbind(a=1:5,b=c(2,1,4,2,5),c=rep(3,5)), ncomp=2)
pca_variable_metrics(f, 1)$variable

# ---- block 7, source line 151, {r r06-data-registry, eval=FALSE} ----
read_r06 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 8, source line 251, {r r06-20-metrics, eval=FALSE} ----
g7 <- read_r06("G07")
X7 <- as.matrix(g7[c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")])
rownames(X7) <- g7$observation_id
f7 <- pca_fit(X7, center=TRUE, scale=TRUE, ncomp=3)
a <- pca_variable_metrics(f7, components=1:2)
print(a$axis); print(a$variable); print(a$geometry)
stopifnot(all(abs(tapply(a$axis$contribution_pct,a$axis$component,sum)-100)<1e-6))
stopifnot(abs(sum(a$variable$subspace_contribution_pct)-100)<1e-6)
stopifnot(all(a$variable$communality <= 1+1e-6))

# ---- block 9, source line 275, {r r06-20-covariance, eval=FALSE} ----
fraw <- pca_fit(X7, center=TRUE, scale=FALSE, ncomp=3)
raw <- pca_variable_metrics(fraw, 1:2)
print(raw$variable)
print(merge(a$variable[,c("variable","communality","subspace_contribution_pct")],
            raw$variable[,c("variable","communality","subspace_contribution_pct")],
            by="variable", suffixes=c("_cor","_cov")))
Z <- fraw$processed_data
W <- fraw$loadings[,1:2,drop=FALSE]
T <- fraw$scores[,1:2,drop=FALSE]
s <- apply(Z,2,sd); lam <- fraw$eigenvalues[1:2]
R <- sweep(sweep(W,2,sqrt(lam),"*"),1,s,"/")
stopifnot(max(abs(R-cor(Z,T)))<1e-6)

# ---- block 10, source line 312, {r r06-20-rotation, eval=FALSE} ----
V <- f7$loadings[,1:2,drop=FALSE]
S <- cov(f7$processed_data)
a0 <- pi/4
Q <- matrix(c(cos(a0),sin(a0),-sin(a0),cos(a0)),2,2)
W <- V %*% Q
stopifnot(max(abs(V%*%t(V)-W%*%t(W)))<1e-10)
stopifnot(max(abs(rowSums(V^2)-rowSums(W^2)))<1e-10)
P <- V %*% t(V)
stopifnot(max(abs(diag(P%*%S%*%P)-diag(W%*%crossprod(W,S%*%W)%*%t(W))))<1e-8)
print(crossprod(W,S%*%W))

# ---- block 11, source line 345, {r r06-20-independent-audit, eval=FALSE} ----
Z <- f7$processed_data
V <- f7$loadings[,1:2,drop=FALSE]
T <- f7$scores[,1:2,drop=FALSE]
lam <- unname(f7$eigenvalues[1:2])
P <- tcrossprod(V)
Zhat <- Z %*% P
S <- cov(Z)
stopifnot(max(abs(cov(T)-diag(lam)))<1e-7)
stopifnot(max(abs(cov(Zhat)-P%*%S%*%P))<1e-7)
metric <- pca_variable_metrics(f7,1:2)$variable
stopifnot(max(abs(diag(cov(Zhat))-metric$captured_variance))<1e-7)
print(data.frame(variable=colnames(Z),
  observed_variance=diag(S),captured=diag(cov(Zhat)),
  residual=diag(cov(Z-Zhat))))
