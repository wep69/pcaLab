# pcaLab 0.8.0.9018 | v05 | Incomplete and High-Dimensional Data: NIPALS, EM, PPCA, Bayesian, Shrinkage, and Randomized PCA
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

# ---- block 3, source line 106, {r missing-audit} ----
g7 <- get_case("G07"); X <- g7$x
set.seed(505)
mask <- matrix(FALSE,nrow(X),ncol(X))
repeat {
  mask[] <- FALSE
  mask[sample.int(length(mask),45)] <- TRUE
  if(all(rowSums(!mask)>0)&&all(colSums(!mask)>1)) break
}
Xm <- as.matrix(X); Xm[mask] <- NA_real_
colSums(mask); rowSums(mask)
pca_doctor(Xm,scale=TRUE)
f.nip <- pca_fit(Xm,method="nipals",scale=TRUE,ncomp=2)
f.em <- pca_fit(Xm,method="em",scale=TRUE,ncomp=2)
f.nip$extra$iterations
f.em$extra$converged
f.em$extra$iterations

# ---- block 4, source line 127, {r missing-evaluation} ----
R.em <- pca_reconstruct(f.em,original_scale=TRUE)
R.nip <- pca_reconstruct(f.nip,original_scale=TRUE)
truth <- as.matrix(X)
report <- function(pred) {
  d <- pred-truth
  data.frame(variable=colnames(truth),
    n_heldout=colSums(mask),
    rmse=sapply(seq_len(ncol(truth)),function(j) {
      ix <- mask[,j]
      if(!any(ix)||any(!is.finite(d[ix,j]))) return(NA_real_)
      sqrt(mean(d[ix,j]^2))
    }))
}
report(R.em); report(R.nip)

# ---- block 5, source line 193, {r ppca-model} ----
W <- matrix(c(2,1,0),3,1); sigma2 <- 1
C <- tcrossprod(W)+sigma2*diag(3)
eigen(C,symmetric=TRUE)$values
x <- c(3,2,1)
A <- crossprod(W)+sigma2*diag(1)
solve(A,crossprod(W,x)); sigma2*solve(A)
obs <- c(1,3)
Wo <- W[obs,,drop=FALSE]
Ao <- crossprod(Wo)+sigma2*diag(1)
solve(Ao,crossprod(Wo,x[obs])); sigma2*solve(Ao)
f.pp <- pca_fit(X,method="ppca",scale=TRUE,ncomp=2)
f.pp$extra$sigma2
f.pp$extra$W
head(f.pp$extra$posterior_scores)

# ---- block 6, source line 214, {r bayesian-optional} ----
if(requireNamespace("pcaMethods",quietly=TRUE)) {
  f.bp <- pca_fit(Xm,method="bayesian",scale=TRUE,ncomp=2)
  f.bp$extra$engine
  str(f.bp$extra,max.level=1)
} else message("Optional pcaMethods backend is not installed")

# ---- block 7, source line 246, {r highdim} ----
X12 <- get_case("G12")$x
Z12 <- scale(X12)
s <- svd(Z12,nu=0,nv=0)$d
sum(s>max(s)*1e-10)
S12 <- crossprod(Z12)/(nrow(Z12)-1)
Sh <- .8*S12+.2*mean(diag(S12))*diag(ncol(S12))
min(eigen(Sh,symmetric=TRUE,only.values=TRUE)$values)
if(requireNamespace("corpcor",quietly=TRUE)) {
  f.sh <- pca_fit(X12,method="shrinkage",scale=TRUE,ncomp=5)
  f.sh$extra$engine
  f.sh$extra$lambda
}

# ---- block 8, source line 271, {r randomized-approximation} ----
f.exact <- pca_fit(X12,scale=TRUE,ncomp=3)
f.rand <- pca_fit(X12,method="randomized",backend="internal",scale=TRUE,
                  ncomp=3,oversample=5,power=2,seed=506)
loss <- function(f) sum((f$processed_data-
  pca_reconstruct(f,original_scale=FALSE))^2)
loss(f.rand)/loss(f.exact)
f.rand$extra$engine
pca_compare(list(exact=f.exact,approx=f.rand),ncomp=3)$subspace_angles

# ---- block 9, source line 302, {r likelihood-selection} ----
x1 <- get_case("G01")$x
f1 <- pca_fit(x1,scale=TRUE)
pca_ncomp(f1,methods=c("cumulative","ppca_bic"),
          cumulative_threshold=.90,seed=507)$recommendations

# ---- block 10, source line 361, {r pairwise-counterexample-r03c} ----
C_bad <- matrix(c(1,.9,.9,.9,1,-.9,.9,-.9,1),3,3)
e_bad <- eigen(C_bad,symmetric=TRUE)$values
stopifnot(min(e_bad)<0)
e_bad

# ---- block 11, source line 399, {r scalar-target-r03c} ----
Z12 <- scale(get_case('G12')$x)
S12 <- crossprod(Z12)/(nrow(Z12)-1)
p12 <- ncol(Z12)
tau12 <- sum(diag(S12))/p12
for (a in c(.05,.20,.50)) {
  Sh <- (1-a)*S12+a*tau12*diag(p12)
  ev <- eigen(Sh,symmetric=TRUE)$values
  stopifnot(min(ev)>0,abs(sum(ev)-sum(diag(S12)))<1e-8)
  print(c(alpha=a,minimum=min(ev),condition=max(ev)/min(ev)))
}
