# pcaLab 0.8.0.9018 | v28 | Partition and density clustering with noise
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 52, {r} ----
p <- pca_cluster_partition(fit, k = 3, dims = 1:2, seed = 17)
p$membership[1:6, ]
if (requireNamespace("cluster", quietly = TRUE)) {
  m <- pca_cluster_partition(fit, 3, "pam", dims = 1:2, metric = "manhattan")
  large <- pca_cluster_partition(fit, 3, "clara", seed = 17, silhouette = FALSE)
}
if (requireNamespace("dbscan", quietly = TRUE)) {
  z <- rbind(cbind(0:4/20, 0), cbind(3 + 0:4/20, 3), c(10, 10))
  d <- pca_cluster(z, method = "dbscan", eps = 0.3, minPts = 3)
  d$membership
  d$coverage
  h <- pca_cluster_density(z, "hdbscan", minPts = 3)
  h$membership
}

# ---- block 4, source line 80, {r, eval=FALSE} ----
library(pcaLab)
x <- c(1,2,3,4,30)
c(mean=mean(x),median=median(x))

# ---- block 5, source line 105, r ----
pca_cluster_partition(x, k = 3L, method = c("kmeans", "pam", "clara"),
    dims = NULL, metric = c("euclidean", "manhattan"),
    space = c("scores", "preprocessed"), nstart = 25L, seed = NULL,
    silhouette = TRUE, max_dist_bytes = 512 * 1024^2, ...)

# ---- block 6, source line 142, {r, eval=FALSE} ----
library(pcaLab)
pca_cluster_partition(iris[, 1:4], k = 3, seed = 7)
if (requireNamespace("cluster", quietly = TRUE))
  pca_cluster_partition(iris[, 1:4], 3, "pam", metric = "manhattan")
if (requireNamespace("cluster", quietly = TRUE))
  pca_cluster_partition(iris[, 1:4], 3, "clara", seed = 7, samples = 8)

# ---- block 7, source line 156, r ----
pca_cluster_density(x, method = c("dbscan", "hdbscan"), eps = NULL,
    minPts = 5L, dims = NULL, space = c("scores", "preprocessed"),
    borderPoints = TRUE, silhouette = TRUE, max_dist_bytes = 512 * 1024^2)

# ---- block 8, source line 187, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("dbscan", quietly = TRUE)) {
  z <- rbind(cbind(0:4/20, 0), cbind(3 + 0:4/20, 3), c(10, 10))
  pca_cluster_density(z, eps = 0.3, minPts = 3)
  pca_cluster_density(z, eps = 0.001, minPts = 3)
  pca_cluster_density(z, method = "hdbscan", minPts = 3)
}

# ---- block 9, source line 203, {r r08-data-helpers, eval=FALSE} ----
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

# ---- block 10, source line 260, {r r08-28-a, eval=FALSE} ----
d <- read_r08("G09"); f <- pca_fit(response_r08(d), scale=TRUE,ncomp=2)
for(k in 2:6) {
  a <- pca_cluster_partition(f, k=k,method="kmeans",seed=17,nstart=30)
  print(pca_cluster_validate(a)$metrics)
  if(requireNamespace("cluster",quietly=TRUE)) {
    b <- pca_cluster_partition(f,k=k,method="pam",seed=17)
    print(pca_cluster_validate(b)$metrics)
  }
  if(requireNamespace("mclust",quietly=TRUE))
    print(mclust::adjustedRandIndex(d$truth,a$cluster))
}
if(requireNamespace("cluster",quietly=TRUE))
  print(pca_cluster_partition(f,k=3,method="clara",samples=10,sampsize=50,seed=17))

# ---- block 11, source line 309, {r r08-28-b, eval=FALSE} ----
d <- read_r08("G10"); f <- pca_fit(response_r08(d), scale=TRUE,ncomp=2)
if(requireNamespace("dbscan",quietly=TRUE)) {
 for(e in c(.15,.3,.45,.6,.9,1.2,1.8,2.4)) {
   a <- pca_cluster_density(f,method="dbscan",eps=e,minPts=5)
   print(table(a$cluster)); print(pca_cluster_validate(a)$metrics)
   stopifnot(all(a$cluster>=0),sum(a$cluster==0)+sum(a$cluster>0)==nrow(f$scores))
 }
 h <- pca_cluster_density(f,method="hdbscan",minPts=5)
 print(pca_cluster_validate(h)$metrics)
}

# ---- block 12, source line 353, {r r08-28-c, eval=FALSE} ----
d <- read_r08("G12"); x <- response_r08(d)
f <- pca_fit(x,scale=TRUE,ncomp=30)
for(q in c(2,4,8,16,30)) {
 a <- pca_cluster_partition(f,k=3,dims=seq_len(q),seed=17,nstart=30)
 print(pca_cluster_validate(a)$metrics)
 print(median(stats::dist(f$scores[,seq_len(q),drop=FALSE])))
}

# ---- block 13, source line 413, {r r08-28-medoid-exact, eval=FALSE} ----
x <- rbind(A=c(0,0),B=c(0,1),C=c(1,0),D=c(5,5),E=c(5,6),F=c(9,2))
d <- as.matrix(dist(x)); pairs <- combn(nrow(x),2)
loss <- apply(pairs,2,function(j)sum(apply(d[,j,drop=FALSE],1,min)))
print(pairs[,abs(loss-min(loss))<1e-10,drop=FALSE]); print(min(loss))
if(requireNamespace("cluster",quietly=TRUE)) {
 a <- pca_cluster_partition(x,k=2,method="pam",seed=7)
 print(a$membership); print(a$engine)
}

# ---- block 14, source line 432, {r r08-28-starts, eval=FALSE} ----
d <- read_r08("G11"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
sol <- lapply(1:15,function(s)tryCatch(pca_cluster_partition(f,k=3,seed=s,nstart=1),error=identity))
ok <- !vapply(sol,inherits,logical(1),"error")
print(which(!ok))
print(vapply(sol[ok],function(a)pca_cluster_validate(a)$metrics$wss,numeric(1)))
if(sum(ok)>1 && requireNamespace("mclust",quietly=TRUE)) {
 a <- sol[ok]; print(sapply(a,function(b)mclust::adjustedRandIndex(a[[1]]$cluster,b$cluster)))
}

# ---- block 15, source line 449, {r r08-28-knn, eval=FALSE} ----
d <- read_r08("G10"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
D <- as.matrix(dist(f$scores)); kth <- apply(D,1,function(v)sort(v)[5L])
plot(sort(kth),type="l",xlab="Ordered observation",ylab="Radius for five rows including self")
print(quantile(kth,c(.1,.25,.5,.75,.9)))
