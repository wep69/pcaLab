# pcaLab 0.8.0.9018 | v30 | Cluster validation and candidate comparison
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 51, {r validation-grid-04d} ----
grid <- pca_cluster_grid(iris[,1:4], list(
  ward2=list(method="hclust",k=2),
  ward3=list(method="hclust",k=3),
  km3=list(method="kmeans",k=3)), seed=7)
grid$evaluation[,c("candidate","k","silhouette","ch","dunn","davies_bouldin")]
grid$agreement

# ---- block 4, source line 60, {r validation-density-04d} ----
if (requireNamespace("dbscan",quietly=TRUE)) {
  d <- pca_cluster_grid(iris[,1:4], list(
    eps03=list(method="dbscan",eps=.3,minPts=4),
    eps06=list(method="dbscan",eps=.6,minPts=4)))
  d$evaluation[,c("candidate","k","coverage","silhouette","status")]
}

# ---- block 5, source line 76, {r, eval=FALSE} ----
library(pcaLab)
assigned <- c(1,1,2,2,0,0,NA)
mean(assigned[!is.na(assigned)]>0)

# ---- block 6, source line 101, r ----
pca_cluster_validate(clustering, max_dist_bytes = 512 * 1024^2)

# ---- block 7, source line 115, {r, eval=FALSE} ----
library(pcaLab)
pca_cluster_validate(pca_cluster(iris[,1:4], k=3))$metrics
pca_cluster_validate(pca_cluster_hierarchical(iris[,1:4], k=3,
  linkage="average", distance="manhattan"))$metrics
if (requireNamespace("dbscan", quietly=TRUE))
  pca_cluster_validate(pca_cluster_density(iris[,1:4], eps=.4))$metrics

# ---- block 8, source line 129, r ----
pca_cluster_grid(x, candidates, dims = NULL, space = c("scores", "preprocessed"), seed = NULL, max_dist_bytes = 512 * 1024^2)

# ---- block 9, source line 151, {r, eval=FALSE} ----
library(pcaLab)
pca_cluster_grid(iris[,1:4], list(a=list(method="kmeans",k=2),
  b=list(method="hclust",k=3)), seed=7)$evaluation
pca_cluster_grid(iris[,1:4], list(a=list(method="hclust",k=2),
  b=list(method="hclust",k=3,linkage="average")))$agreement
if (requireNamespace("dbscan", quietly=TRUE))
  pca_cluster_grid(iris[,1:4], list(a=list(method="dbscan",eps=.3),
    b=list(method="dbscan",eps=.6)))$evaluation

# ---- block 10, source line 167, r ----
pca_cluster_evaluate(x, method = c("kmeans", "pam", "hclust", "mclust"), k_range = 2:10, nstart = 25, B = 999, dims = NULL, ...)

# ---- block 11, source line 191, {r, eval=FALSE} ----
library(pcaLab)
pca_cluster_evaluate(iris[,1:4], k_range=2:4, B=0, seed=7)
pca_cluster_evaluate(iris[,1:4], method="hclust", k_range=c(2,4), B=0,
  linkage="complete",distance="manhattan")
if (requireNamespace("mclust",quietly=TRUE))
  pca_cluster_evaluate(iris[,1:4], method="mclust", k_range=1:3,B=0)

# ---- block 12, source line 205, r ----
pca_cluster_compare(x, methods = c("kmeans", "pam", "hclust"), k = NULL, dims = NULL, nstart = 25, indices = c("silhouette", "ch", "wss"), ...)

# ---- block 13, source line 229, {r, eval=FALSE} ----
library(pcaLab)
pca_cluster_compare(iris[,1:4], methods=c("kmeans","hclust"), k=3, seed=7)
pca_cluster_compare(iris[,1:4], methods="hclust", k=2, indices=c("dunn","davies_bouldin"))
if (requireNamespace("dbscan",quietly=TRUE))
  pca_cluster_compare(iris[,1:4], methods=c("kmeans","dbscan"),
    method_options=list(dbscan=list(eps=.4,minPts=4)))

# ---- block 14, source line 243, r ----
pca_cluster_report(x, clustering = NULL, method = "kmeans", k_range = 2:8, dims = NULL, k_eval_only = FALSE, ...)

# ---- block 15, source line 267, {r, eval=FALSE} ----
library(pcaLab)
pca_cluster_report(iris[,1:4], k_range=2:3, B=0, seed=7)
pca_cluster_report(iris[,1:4], method="hclust", k_range=2:4, B=0,
  distance="manhattan",linkage="complete")
if (requireNamespace("dbscan",quietly=TRUE))
  pca_cluster_report(iris[,1:4],method="dbscan",eps=.4,minPts=4)

# ---- block 16, source line 282, {r r08-data-helpers, eval=FALSE} ----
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

# ---- block 17, source line 355, {r r08-30-a, eval=FALSE} ----
d <- read_r08("G09"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
candidates <- list(k2=list(method="kmeans",k=2),k3=list(method="kmeans",k=3),
 k4=list(method="kmeans",k=4),k5=list(method="kmeans",k=5),
 ward=list(method="hclust",k=3,linkage="ward.D2"),avg=list(method="hclust",k=3,linkage="average"),
 d03=list(method="dbscan",eps=.3,minPts=5),d06=list(method="dbscan",eps=.6,minPts=5),
 d12=list(method="dbscan",eps=1.2,minPts=5))
g <- pca_cluster_grid(f,candidates,seed=17)
print(g$evaluation); print(g$agreement); print(g$errors)
if(requireNamespace("mclust",quietly=TRUE)) {
 for(a in g$fits) {
  j <- a$cluster>0
  if(sum(j)>=2) print(c(coverage=mean(j),ARI=mclust::adjustedRandIndex(d$truth[j],a$cluster[j])))
 }
}

# ---- block 18, source line 404, {r r08-30-b, eval=FALSE} ----
d <- read_r08("G10"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
g <- pca_cluster_grid(f,list(k3=list(method="kmeans",k=3),
 avg=list(method="hclust",k=3,linkage="average"),
 d03=list(method="dbscan",eps=.3,minPts=5),d06=list(method="dbscan",eps=.6,minPts=5),
 d12=list(method="dbscan",eps=1.2,minPts=5)),seed=17)
print(g$evaluation); print(g$agreement)
for(a in g$fits) print(table(a$cluster))

# ---- block 19, source line 442, {r r08-30-c, eval=FALSE} ----
d <- read_r08("G11"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
a <- pca_cluster_evaluate(f,method="kmeans",k_range=2:5,B=0,seed=17)
print(a)
if(requireNamespace("cluster",quietly=TRUE)) {
  b <- pca_cluster_evaluate(f,method="kmeans",k_range=2:5,B=50,seed=17)
  print(b)
}
g <- pca_cluster_grid(f,list(k3=list(method="kmeans",k=3),
 k4=list(method="kmeans",k=4),ward=list(method="hclust",k=3)),seed=17)
print(g$evaluation); print(g$agreement)

# ---- block 20, source line 513, {r r08-30-inertia-audit, eval=FALSE} ----
x <- rbind(A=c(0,0),B=c(0,1),C=c(1,0),D=c(5,5),E=c(5,6),F=c(6,5))
a <- pca_cluster_hierarchical(x,k=2)
g <- a$cluster; z <- a$scores; n <- nrow(z); k <- length(unique(g))
W <- sum(vapply(split(seq_len(n),g),function(j)sum(sweep(z[j,,drop=FALSE],2,colMeans(z[j,,drop=FALSE]),"-")^2),numeric(1)))
T <- sum(sweep(z,2,colMeans(z),"-")^2); B <- T-W
CH <- (B/(k-1))/(W/(n-k)); m <- pca_cluster_validate(a)$metrics
stopifnot(isTRUE(all.equal(as.numeric(m$wss),W)),isTRUE(all.equal(as.numeric(m$ch),CH)))
print(c(W=W,B=B,T=T,CH=CH))

# ---- block 21, source line 534, {r r08-30-common-rows, eval=FALSE} ----
a <- data.frame(id=letters[1:6],label=c(1,1,2,2,0,3))
b <- data.frame(id=c("f","d","c","b","a","g"),label=c(8,7,7,9,9,8))
stopifnot(!anyDuplicated(a$id),!anyDuplicated(b$id))
j <- merge(a,b,by="id",suffixes=c("_a","_b"))
positive <- j$label_a>0 & j$label_b>0
print(j); print(table(j$label_a[positive],j$label_b[positive]))
if(requireNamespace("mclust",quietly=TRUE))
 print(mclust::adjustedRandIndex(j$label_a[positive],j$label_b[positive]))
