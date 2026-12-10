# pcaLab 0.8.0.9018 | v29 | Gaussian mixtures and fuzzy membership
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 48, {r soft-clustering} ----
if (requireNamespace("mclust", quietly = TRUE)) {
  g <- pca_cluster_probabilistic(iris[, 1:4], k = 3, modelNames = "EEE")
  head(g$membership)
  g$soft_mass
  g$bic
}
if (requireNamespace("e1071", quietly = TRUE)) {
  fz <- pca_cluster_fuzzy(iris[, 1:4], k = 3, m = 2, seed = 17)
  head(fz$membership_matrix)
  fz$fuzzy_indices
  fz$start_diagnostics
}

# ---- block 4, source line 80, {r, eval=FALSE} ----
library(pcaLab)
u <- rbind(c(.9,.1),c(.5,.5),c(.6,.4))
stopifnot(all(abs(rowSums(u)-1)<1e-12))
1-apply(u,1,max)

# ---- block 5, source line 106, r ----
pca_cluster_probabilistic(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2, ...)

# ---- block 6, source line 140, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("mclust", quietly = TRUE)) {
pca_cluster_probabilistic(iris[, 1:4], 3, modelNames = "EEE")
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_probabilistic(f, 2, dims = 1:2, modelNames = "EII")
pca_cluster_probabilistic(iris[, 1:4], 1, modelNames = "EEE")
}

# ---- block 7, source line 155, r ----
pca_cluster_fuzzy(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), m = 2, nstart = 10L,
    iter.max = 300L, reltol = 1e-8, seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2)

# ---- block 8, source line 195, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("e1071", quietly = TRUE)) {
pca_cluster_fuzzy(iris[, 1:4], 3, seed = 7)
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_fuzzy(f, 2, m = 1.5, seed = 8)
pca_cluster_fuzzy(iris[, 1:4], 3, m = 2.5, seed = 9)
}

# ---- block 9, source line 211, {r r08-data-helpers, eval=FALSE} ----
read_r08 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets", paste0(id,".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Install the updated pcaLab source with registered datasets.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE, colClasses=c(observation_id="character"))
}
response_r08 <- function(d) {
  x <- as.matrix(d[,grep("^V[0-9]+$",names(d)),drop=FALSE])
  rownames(x) <- d$observation_id
  x
}

# ---- block 10, source line 270, {r r08-29-a, eval=FALSE} ----
d <- read_r08("G09"); f <- pca_fit(response_r08(d), scale=TRUE,ncomp=2)
if(requireNamespace("mclust",quietly=TRUE)) {
 a <- pca_cluster_probabilistic(f,k=3,modelNames="VVV",seed=19)
 stopifnot(max(abs(rowSums(a$membership_matrix)-1))<1e-8)
 print(a$soft_mass); print(a$membership); print(a$bic)
}
if(requireNamespace("e1071",quietly=TRUE)) {
 b <- pca_cluster_fuzzy(f,k=3,m=2,seed=42,nstart=12,iter.max=500)
 stopifnot(max(abs(rowSums(b$membership_matrix)-1))<1e-8)
 print(b$soft_mass); print(b$membership)
}

# ---- block 11, source line 308, {r r08-29-b, eval=FALSE} ----
d <- read_r08("G11"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("e1071",quietly=TRUE)) {
  for(m in c(1.5,2,2.5,3)) {
    b <- pca_cluster_fuzzy(f,k=3,m=m,seed=42,nstart=12,iter.max=500)
    print(c(m=m,entropy=b$mean_normalized_entropy,ambiguity=b$mean_ambiguity))
    print(b$soft_mass); print(pca_cluster_validate(b)$metrics)
  }
}
if(requireNamespace("mclust",quietly=TRUE)) {
 a <- pca_cluster_probabilistic(f,k=3,modelNames=c("EII","EEE","VVV"),seed=19)
 print(a$model_name); print(a$mean_normalized_entropy)
}

# ---- block 12, source line 355, {r r08-29-c, eval=FALSE} ----
d <- read_r08("G10"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("mclust",quietly=TRUE)) {
 a <- pca_cluster_probabilistic(f,k=3,modelNames=c("EII","EEE","VVV"),seed=19)
 print(a$soft_mass); print(head(a$membership[order(a$membership$ambiguity),],10))
}
if(requireNamespace("e1071",quietly=TRUE)) {
 b <- pca_cluster_fuzzy(f,k=3,m=2,seed=42,nstart=12,iter.max=500)
 print(b$soft_mass); print(pca_cluster_validate(b)$metrics)
}

# ---- block 13, source line 417, {r r08-29-density-example, eval=FALSE} ----
z <- c(0,2,4,8,12)
logw <- cbind(log(.5)+dnorm(z,0,1,log=TRUE),log(.5)+dnorm(z,4,1,log=TRUE))
mx <- apply(logw,1,max); u <- exp(logw-mx); u <- u/rowSums(u)
logdensity <- mx+log(rowSums(exp(logw-mx)))
print(data.frame(z,u,logdensity,ambiguity=1-apply(u,1,max)))

# ---- block 14, source line 435, {r r08-29-covariance-grid, eval=FALSE} ----
d <- read_r08("G09"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("mclust",quietly=TRUE)) {
 cand <- list(spherical=list(method="mclust",k=3,modelNames="EII"),
              common=list(method="mclust",k=3,modelNames="EEE"),
              flexible=list(method="mclust",k=3,modelNames="VVV"),
              two=list(method="mclust",k=2,modelNames=c("EII","EEE","VVV")))
 a <- pca_cluster_grid(f,cand,seed=19)
 print(a$evaluation); print(a$warnings); print(a$errors)
}

# ---- block 15, source line 455, {r r08-29-label-audit, eval=FALSE} ----
u <- rbind(A=c(.55,.35,.10),B=c(.20,.40,.40),C=c(.05,.15,.80),D=c(.4,.3,.3))
v <- u[,c(3,1,2)]
ent <- function(a)-rowSums(ifelse(a>0,a*log(pmax(a,.Machine$double.xmin)),0))
stopifnot(isTRUE(all.equal(ent(u),ent(v))))
print(cbind(hard1=max.col(u,ties.method="first"),hard2=max.col(v,ties.method="first"),max1=apply(u,1,max),max2=apply(v,1,max)))

# ---- block 16, source line 469, {r r08-29-fuzzy-audit, eval=FALSE} ----
d <- read_r08("G09"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("e1071",quietly=TRUE)) {
 a <- pca_cluster_fuzzy(f,k=3,m=2,nstart=12,seed=42,iter.max=500)
 u <- a$membership_matrix; C <- a$engine$centers; z <- a$scores
 d2 <- vapply(seq_len(nrow(C)),function(j)rowSums(sweep(z,2,C[j,],"-")^2),numeric(nrow(z)))
 J <- sum(u^2*d2); PC <- sum(u^2)/nrow(u)
 XB <- J/(nrow(u)*min(as.numeric(dist(C))^2))
 print(c(J=J,PC=PC,MPC=(ncol(u)*PC-1)/(ncol(u)-1),XB=XB))
 print(pca_cluster_validate(a)$metrics)
}
