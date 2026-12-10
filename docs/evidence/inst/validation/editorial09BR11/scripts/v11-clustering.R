# pcaLab 0.8.0.9018 | v11 | Clustering on PCA Scores
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 15, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 21, {r legacy-1, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 37, {r r04-registry, eval=FALSE} ----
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

# ---- block 4, source line 114, {r legacy-2} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 4)
summary(fit)
fit$variance_explained[1:2]

# ---- block 5, source line 125, {r legacy-3} ----
sel <- pca_ncomp(fit, methods = c("parallel", "cv"), nperm = 49, seed = 1)
sel$recommendations

# ---- block 6, source line 138, {r legacy-4} ----
ev <- pca_cluster_evaluate(fit, method = "kmeans", k_range = 2:6, B = 499)
ev

# ---- block 7, source line 151, {r legacy-5} ----
cl <- pca_cluster(fit, method = "kmeans", k = 3, dims = 1:2)
cl

# ---- block 8, source line 160, {r legacy-6} ----
cl2 <- pca_cluster(fit, method = "kmeans", k = 3, dims = 1:3)
table(cl2$cluster, iris$Species)

# ---- block 9, source line 171, {r legacy-7} ----
cmp <- pca_cluster_compare(fit, methods = c("kmeans", "pam", "hclust"), k = 3)
cmp

# ---- block 10, source line 184, {r legacy-8} ----
st <- pca_cluster_stability(fit, method = "kmeans", k = 3, nboot = 19, seed = 1)
st
st$jaccard_summary

# ---- block 11, source line 192, {r legacy-9} ----
f <- pca_fit(iris[,1:4], ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),nboot=5,seed=1)
r <- pca_boot_cluster(b,"hclust",k=3,seed=2)
r$agreement

# ---- block 12, source line 209, {r legacy-10} ----
bd <- pca_cluster_boundary(fit, cl$cluster, method = "ellipse", level = 0.95)
nrow(bd$boundaries)

# ---- block 13, source line 216, {r legacy-11} ----
bd_hull <- pca_cluster_boundary(fit, cl$cluster, method = "convex")
nrow(bd_hull$boundaries)

# ---- block 14, source line 223, {r legacy-12} ----
if (requireNamespace("e1071", quietly = TRUE)) {
  bd_svm <- pca_cluster_boundary(fit, cl$cluster, method = "svm")
  nrow(bd_svm$boundaries)
}

# ---- block 15, source line 236, {r legacy-13} ----
head(pca_cluster_labels(fit, cl$cluster, type = "group"), 10)
head(pca_cluster_labels(fit, cl$cluster, type = "mean"), 3)
head(pca_cluster_labels(fit, cl$cluster, type = "observation"), 5)
ext_lab <- c(rep("Setosa", 50), rep("Vers", 50), rep("Virgin", 50))
head(pca_cluster_labels(fit, cl$cluster, type = "external", labels = ext_lab), 5)

# ---- block 16, source line 250, {r legacy-14} ----
rpt <- pca_cluster_report(fit, method = "kmeans", k_range = 2:3)
print(rpt)

# ---- block 17, source line 269, {r legacy-15} ----
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE)
ev <- pca_cluster_evaluate(fit, k_range = 2:5, B = 499)
cl <- pca_cluster(fit, method = "kmeans", k = ev$best_k, dims = 1:2)
st <- pca_cluster_stability(fit, method = "kmeans", k = ev$best_k, nboot = 199, seed = 1)
bd <- pca_cluster_boundary(fit, cl$cluster, method = "ellipse", level = 0.95)
lb <- pca_cluster_labels(fit, cl$cluster, type = "group")
rpt <- pca_cluster_report(fit, clustering = cl$cluster, k_range = 2:3)
cat(sprintf("k = %d | mean silhouette = %.3f | stability = %.3f | PVE = %.1f%%\n",
            cl$k, mean(cl$silhouette_per_obs, na.rm = TRUE),
            st$mean_stability, sum(fit$variance_explained[1:2]) * 100))

# ---- block 18, source line 299, {r legacy-16} ----
h <- pca_cluster_hierarchical(fit, k = 3, dims = 1:2)
h$membership[1:6, ]
h$cophenetic_correlation
h2 <- pca_cluster(fit, method = "hclust", k = 3,
                  linkage = "average", distance = "manhattan", dims = 1:2)
pca_cluster_evaluate(fit, method = "hclust", k_range = c(2, 4), B = 0,
                     linkage = "average", distance = "manhattan", dims = 1:2)

# ---- block 19, source line 326, {r legacy-17} ----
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

# ---- block 20, source line 357, {r soft-clustering} ----
if (requireNamespace("mclust", quietly = TRUE)) {
  g <- pca_cluster_probabilistic(fit, k = 3, modelNames = "EEE")
  head(g$membership)
  g$soft_mass
  g$bic
}
if (requireNamespace("e1071", quietly = TRUE)) {
  fz <- pca_cluster_fuzzy(fit, k = 3, m = 2, seed = 17)
  head(fz$membership_matrix)
  fz$fuzzy_indices
  fz$start_diagnostics
}

# ---- block 21, source line 396, {r validation-grid-04d} ----
grid <- pca_cluster_grid(fit, list(
  ward2=list(method="hclust",k=2),
  ward3=list(method="hclust",k=3),
  km3=list(method="kmeans",k=3)), seed=7)
grid$evaluation[,c("candidate","k","silhouette","ch","dunn","davies_bouldin")]
grid$agreement

# ---- block 22, source line 405, {r validation-density-04d} ----
if (requireNamespace("dbscan",quietly=TRUE)) {
  d <- pca_cluster_grid(fit, list(
    eps03=list(method="dbscan",eps=.3,minPts=4),
    eps06=list(method="dbscan",eps=.6,minPts=4)))
  d$evaluation[,c("candidate","k","coverage","silhouette","status")]
}

# ---- block 23, source line 426, {r cluster-editorial-07c, eval=FALSE} ----
z <- iris[seq(1, 150, by = 5), 1:4]
f <- pca_fit(z, ncomp = 3)
a <- pca_cluster_hierarchical(f, k = 3, dims = 1:3)
b <- pca_cluster_hierarchical(f, k = 2, linkage = "average")
p <- pca_plot_cluster(a, region = "hull")
pca_plot_cluster(a, "dendrogram", labels = TRUE)
pca_plot_cluster(a, "distance", order = "tree")
pca_plot_cluster(a, "silhouette")
pca_plot_cluster_compare(list(Ward = a, Average = b))

# ---- block 24, source line 443, {r cluster-consensus-07c, eval=FALSE} ----
s <- pca_cluster_stability(f, method = "hclust", k = 3, nboot = 200, seed = 1)
pca_plot_cluster(s, "consensus")
pca_plot_cluster(s, "support")
pca_plot_cluster(s, "jaccard")
pca_plot_cluster(s, "agreement", metric = "ari")
pca_plot_cluster(s, "noise")

# ---- block 25, source line 522, {r r04-cluster-rank, eval=FALSE} ----
g <- get_case("G09"); z <- scale(g$x)
s <- svd(z); T <- sweep(s$u,2,s$d,"*")
stopifnot(max(abs(as.vector(dist(z))-as.vector(dist(T))))<1e-8)
f <- pca_fit(g$x,center=TRUE,scale=TRUE,ncomp=4)
ward <- pca_cluster_hierarchical(f,k=3,dims=1:2,linkage="ward.D2")
# R and Python use different initializers; compare objectives and results, not bitwise labels.
fits <- lapply(1:4,function(k) pca_cluster_partition(f,k=3,method="kmeans",
                        dims=seq_len(k),seed=4104,nstart=20))
lapply(fits,function(a) pca_cluster_validate(a)$metrics)

# ---- block 26, source line 560, {r r04-density-coverage, eval=FALSE} ----
g <- get_case("G09"); f <- pca_fit(g$x,scale=TRUE,ncomp=4)
if(requireNamespace("dbscan",quietly=TRUE)) {
 radii <- seq(.15,1.5,length.out=10)
 dens <- lapply(radii,function(eps) pca_cluster_density(f,method="dbscan",
                    eps=eps,minPts=5,dims=1:2))
 data.frame(eps=radii,coverage=sapply(dens,function(a) mean(a$cluster>0)),
            groups=sapply(dens,function(a) length(unique(a$cluster[a$cluster>0]))))
}

# ---- block 27, source line 579, {r r04-cluster-sensitivity, eval=FALSE} ----
g <- get_case("G10"); x <- g$x
rownames(x) <- g$data$observation_id
f <- pca_fit(x,scale=TRUE,ncomp=2)
a <- pca_cluster_partition(f,k=3,dims=1:2,seed=4111)
f2 <- pca_fit(x[-1,,drop=FALSE],scale=TRUE,ncomp=2)
b <- pca_cluster_partition(f2,k=3,dims=1:2,seed=4111)
# The common row IDs are explicit because both subsets are known here.
common <- intersect(rownames(x),rownames(x)[-1])
table(a$cluster[match(common,rownames(x))],b$cluster[match(common,rownames(x)[-1])])

# ---- block 28, source line 633, {r r04c-whitening, eval=FALSE} ----
g <- get_case("G09")
A <- scale(g$x)
S <- svd(A)
T <- sweep(S$u[,1:3,drop=FALSE],2,S$d[1:3],"*")
lam <- S$d[1:3]^2/(nrow(A)-1)
W <- sweep(T,2,sqrt(lam),"/")
stopifnot(max(abs(cov(W)-diag(3)))<1e-10)
print(c(distance_correlation=cor(as.vector(dist(T)),as.vector(dist(W)))))
set.seed(91); a <- kmeans(T,centers=3,nstart=30)
set.seed(91); b <- kmeans(W,centers=3,nstart=30)
print(table(a$cluster,b$cluster))

# ---- block 29, source line 659, {r r04c-ward-identity, eval=FALSE} ----
g <- get_case("G09"); z <- scale(g$x)
T <- svd(z)$u[,1:2,drop=FALSE]%*%diag(svd(z)$d[1:2])
A <- T[1:12,,drop=FALSE]; B <- T[13:32,,drop=FALSE]
ss <- function(x) sum(sweep(x,2,colMeans(x),"-")^2)
actual <- ss(rbind(A,B))-ss(A)-ss(B)
expected <- nrow(A)*nrow(B)/(nrow(A)+nrow(B))*sum((colMeans(A)-colMeans(B))^2)
stopifnot(abs(actual-expected)<1e-10)
