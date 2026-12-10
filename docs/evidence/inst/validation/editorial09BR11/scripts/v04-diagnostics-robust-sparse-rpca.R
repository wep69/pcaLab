# pcaLab 0.8.0.9018 | v04 | Difficult Observations: Diagnostics, ROBPCA, Cellwise PCA, Sparse PCA, and RPCA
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

# ---- block 3, source line 103, {r contamination-reference} ----
g10 <- get_case("G10"); X <- g10$x
ref <- system.file("validation","benchmark09A","reference",package="pcaLab")
stopifnot(nzchar(ref))
clean <- read.csv(file.path(ref,"separated_cov_profiles.csv"))[,colnames(X),drop=FALSE]
changed <- which(apply(abs(as.matrix(X)-as.matrix(clean)),1,max)>1e-8)
stopifnot(length(changed)==1L, as.integer(changed)==1L)
f0 <- pca_fit(clean, scale=FALSE, ncomp=2)
f1 <- pca_fit(X, scale=FALSE, ncomp=2)
Z <- sweep(as.matrix(X),2,colMeans(clean),"-")
T <- Z%*%f0$loadings
SD <- sqrt(rowSums(sweep(T^2,2,f0$eigenvalues,"/")))
OD <- sqrt(rowSums((Z-T%*%t(f0$loadings))^2))
c(row=changed,score_distance=SD[changed],orthogonal_distance=OD[changed])
ang <- acos(pmin(1,svd(crossprod(f0$loadings,f1$loadings))$d))*180/pi
max(ang)
pca_diagnose(f1,level=.975)
pca_diagnose(f1,level=.90)
pca_plot(f1,type="diagnostics")

# ---- block 4, source line 134, {r rowwise-method} ----
if(requireNamespace("rospca",quietly=TRUE)) {
  fr <- pca_fit(X, method="robust", scale=FALSE, ncomp=2, alpha=.75)
  fr$extra$engine
  pca_diagnose(fr)
  pca_compare(list(classical=f1, rowwise=fr), ncomp=2)$subspace_angles
} else message("Optional rospca backend is not installed")

# ---- block 5, source line 151, {r cellwise-case} ----
g12 <- get_case("G12")$x
set.seed(404)
Xm <- as.matrix(g12)
ix <- sample.int(length(Xm),round(.02*length(Xm)))
Xm[ix] <- Xm[ix]+6
if(requireNamespace("cellWise",quietly=TRUE)) {
  fc <- pca_fit(Xm,method="cellwise",scale=TRUE,ncomp=3)
  fc$extra$engine
  str(fc$extra,max.level=1)
} else message("Optional cellWise backend is not installed")

# ---- block 6, source line 176, {r sparse-case} ----
X7 <- get_case("G07")$x
f7 <- pca_fit(X7,scale=TRUE,ncomp=2)
if(requireNamespace("elasticnet",quietly=TRUE)) {
  fsp <- pca_fit(X7,method="sparse",backend="elasticnet",scale=TRUE,
                 ncomp=2,cardinality=c(2,3))
  fsp$loadings
  fsp$extra$sparsity
  pca_compare(list(classical=f7,sparse=fsp),ncomp=2)$metrics
}
if(requireNamespace("sparsepca",quietly=TRUE)) {
  fsp2 <- pca_fit(X7,method="sparse",backend="sparsepca",scale=TRUE,
                  ncomp=2,alpha=.1,beta=.1)
  fsp2$extra$variance_partition_valid
}

# ---- block 7, source line 207, {r pcp-case} ----
set.seed(405)
L0 <- matrix(rnorm(32*3),32,3)%*%matrix(rnorm(3*80),3,80)
S0 <- matrix(0,32,80)
idx <- sample.int(length(S0),round(.02*length(S0)))
S0[idx] <- 8*sample(c(-1,1),length(idx),replace=TRUE)
fpcp <- pca_fit(L0+S0,method="rpca",center=FALSE,scale=FALSE,ncomp=3)
fpcp$extra$converged
fpcp$extra$relative_residual
norm(fpcp$extra$low_rank-L0,"F")/norm(L0,"F")
norm(fpcp$extra$sparse-S0,"F")/norm(S0,"F")

# ---- block 8, source line 234, {r combined-alternative} ----
if(requireNamespace("rospca",quietly=TRUE)) {
  fsr <- try(pca_fit(get_case("G10")$x,method="robust_sparse",
                     backend="rospca",scale=FALSE,ncomp=2,
                     lambda=.2,alpha=.75,grid=TRUE),silent=TRUE)
  if(inherits(fsr,"try-error")) message(as.character(fsr)) else {
    print(fsr$extra$engine)
    print(fsr$extra$variance_partition_valid)
  }
}

# ---- block 9, source line 308, {r leave-one-plane-r03c} ----
x10 <- get_case('G10')$x
vfull <- svd(scale(x10,scale=FALSE))$v[,1:2,drop=FALSE]
angle <- function(V,W) {
  cval <- svd(crossprod(V,W),nu=0,nv=0)$d
  max(acos(pmin(1,pmax(0,cval))))*180/pi
}
a10 <- vapply(seq_len(nrow(x10)),function(i) {
  vminus <- svd(scale(x10[-i,,drop=FALSE],scale=FALSE))$v[,1:2,drop=FALSE]
  angle(vfull,vminus)
},numeric(1))
c(maximum=max(a10),row=which.max(a10),median=median(a10),minimum=min(a10))
# Verify the centered scatter downdate separately.
zc <- scale(x10,scale=FALSE)
M <- crossprod(zc)
Mminus <- crossprod(scale(x10[-1,,drop=FALSE],scale=FALSE))
stopifnot(max(abs(Mminus-(M-nrow(x10)/(nrow(x10)-1)*tcrossprod(zc[1,]))))<1e-8)
