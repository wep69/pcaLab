# pcaLab 0.8.0.9018 | v03 | How Many Components? Dimensionality, Permutation Inference, Bootstrap, and Stability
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

# ---- block 3, source line 90, {r descriptive-retention} ----
g1 <- get_case("G01")
X <- g1$x
fit <- pca_fit(X, center=TRUE, scale=TRUE, ncomp=4)
pca_broken_stick(ncol(X))
pca_ncomp(fit, methods=c("scree","cumulative","kaiser","broken_stick"),
          cumulative_threshold=.80)$recommendations
pca_ncomp(fit, methods="cumulative", cumulative_threshold=.95)$recommendations
pca_teach_ncomp(X,nperm=49)$data
pa <- pca_parallel(fit, nperm=499, null="permutation", quantile=.95, seed=303)
pa$observed; pa$null_upper; pa$k

# ---- block 4, source line 115, {r null-inference} ----
pt <- pca_test(fit, nperm=999, alpha=.05, variable_tests=TRUE,
               adjust="BH", seed=304)
pt$global
pt$axes
pca_associate(fit, test=pt)

# ---- block 5, source line 141, {r masked-baseline} ----
X7 <- get_case("G07")$x
mask <- matrix(FALSE,nrow(X7),ncol(X7))
set.seed(305)
repeat {
  mask[] <- FALSE
  mask[sample.int(length(mask),round(.12*length(mask)))] <- TRUE
  if(all(rowSums(!mask)>0)&&all(colSums(!mask)>1)) break
}
Y <- as.matrix(X7); Y[mask] <- NA_real_
mu <- colMeans(Y,na.rm=TRUE); sig <- apply(Y,2,sd,na.rm=TRUE)
Z <- sweep(sweep(Y,2,mu,"-"),2,sig,"/")
mask_loss <- function(k) {
  A <- Z; A[mask] <- 0
  for (it in 1:80) {
    s <- svd(A,nu=k,nv=k)
    rec <- s$u %*% diag(s$d[seq_len(k)],k) %*% t(s$v)
    delta <- sqrt(sum((A[mask]-rec[mask])^2))
    A[mask] <- rec[mask]
    if(delta<1e-7) break
  }
  truth <- sweep(sweep(as.matrix(X7),2,mu,"-"),2,sig,"/")
  mean((truth[mask]-rec[mask])^2)
}
sapply(1:4,mask_loss)
# Separate package diagnostic: fixed processed geometry, not the same protocol.
pca_cv(X7, kmax=4, repeats=20, holdout=.12, seed=305)$table

# ---- block 6, source line 190, {r stability} ----
x11 <- get_case("G11")$x
f11 <- pca_fit(x11, scale=FALSE, ncomp=4)
s11 <- pca_stability(f11, nboot=250, kmax=2, seed=306)
s11$summary
# Ordinary row bootstrap under the independent-row teaching assumption.
b11 <- pca_boot(f11, nboot=199, seed=306)
str(b11, max.level=1)

# ---- block 7, source line 228, {r global-structure} ----
R <- cor(get_case("G01")$x)
e <- eigen(R,symmetric=TRUE)$values
psi <- sum((e-1)^2)
stopifnot(abs(psi-sum((R-diag(ncol(R)))^2))<1e-8)
pt$variable_correlation_q
pt$variable_index_q

# ---- block 8, source line 277, {r distinct-null-r03c} ----
gb <- get_case('G02'); zb <- scale(gb$x)
stat_pc1 <- function(z) svd(z,nu=0,nv=0)$d[1]^2/(nrow(z)-1)
observed <- stat_pc1(zb)
set.seed(92103)
null_free <- replicate(399,stat_pc1(apply(zb,2,sample)))
null_block <- replicate(399, {
  q <- zb
  for (b in unique(gb$data$block)) {
    ix <- which(gb$data$block==b)
    for (j in seq_len(ncol(q))) q[ix,j] <- sample(zb[ix,j])
  }
  stat_pc1(q)
})
# Independent R draws: exact quantiles need not match NumPy draws.
rbind(free=c(q95=unname(quantile(null_free,.95)),
  p=(1+sum(null_free>=observed))/400),
  block=c(q95=unname(quantile(null_block,.95)),
  p=(1+sum(null_block>=observed))/400))
