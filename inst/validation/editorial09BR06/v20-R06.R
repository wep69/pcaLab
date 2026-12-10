# New R06 recipes only. Install pcaLab 0.8.0.9013 before running.
library(pcaLab)

# r06-data-registry, eval=FALSE
read_r06 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r06-20-metrics, eval=FALSE
g7 <- read_r06("G07")
X7 <- as.matrix(g7[c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")])
rownames(X7) <- g7$observation_id
f7 <- pca_fit(X7, center=TRUE, scale=TRUE, ncomp=3)
a <- pca_variable_metrics(f7, components=1:2)
print(a$axis); print(a$variable); print(a$geometry)
stopifnot(all(abs(tapply(a$axis$contribution_pct,a$axis$component,sum)-100)<1e-6))
stopifnot(abs(sum(a$variable$subspace_contribution_pct)-100)<1e-6)
stopifnot(all(a$variable$communality <= 1+1e-6))

# r06-20-covariance, eval=FALSE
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

# r06-20-rotation, eval=FALSE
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

# r06-20-independent-audit, eval=FALSE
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
