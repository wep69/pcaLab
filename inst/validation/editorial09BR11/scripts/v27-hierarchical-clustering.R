# pcaLab 0.8.0.9018 | v27 | Hierarchical clustering and geometry of distances
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 49, {r} ----
h <- pca_cluster_hierarchical(fit, k = 3, dims = 1:2)
h$membership[1:6, ]
h$cophenetic_correlation
h2 <- pca_cluster(fit, method = "hclust", k = 3,
                  linkage = "average", distance = "manhattan", dims = 1:2)
pca_cluster_evaluate(fit, method = "hclust", k_range = c(2, 4), B = 0,
                     linkage = "average", distance = "manhattan", dims = 1:2)

# ---- block 4, source line 69, {r, eval=FALSE} ----
library(pcaLab)
z <- prcomp(iris[,1:4],scale.=TRUE)$x[,1:2]
h <- hclust(dist(z),method="ward.D2")
table(cutree(h,k=3)); table(cutree(h,k=2))

# ---- block 5, source line 99, r ----
pca_cluster(
  x,
  method = c("kmeans", "pam", "hclust", "mclust", "dbscan", "clara", "hdbscan", "fuzzy"),
  k = NULL,
  dims = NULL,
  nstart = 25,
  ...
)

# ---- block 6, source line 137, {r, eval=FALSE} ----
library(pcaLab)
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
cl
table(cl$cluster, iris$Species)
cl <- pca_cluster(iris[, 1:4], method = "hclust", k = 3, linkage = "average", distance = "manhattan")
pca_cluster(matrix(c(0, 1, 5, 7), ncol = 1), method = "hclust", linkage = "single", height = 2)

# ---- block 7, source line 151, r ----
pca_cluster_hierarchical(x, k = NULL, dims = NULL,
  linkage = c("ward.D2", "average", "complete", "single", "mcquitty"),
  distance = c("euclidean", "manhattan", "maximum", "canberra", "minkowski"),
  minkowski_p = 2, height = NULL, space = c("scores", "preprocessed"),
  max_dist_bytes = 512 * 1024^2)

# ---- block 8, source line 183, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_hierarchical(f, k = 3)
pca_cluster_hierarchical(iris[, 1:4], k = 3,
  linkage = "average", distance = "manhattan")
z <- matrix(c(0, 1, 5, 7), ncol = 1)
pca_cluster_hierarchical(z, height = 2, linkage = "single")

# ---- block 9, source line 202, r ----
pca_cluster_boundary(
  x,
  clustering,
  method = c("ellipse", "convex", "svm"),
  level = 0.95,
  dims = 1:2,
  npoints = 200
)

# ---- block 10, source line 239, {r, eval=FALSE} ----
library(pcaLab)
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
bd <- pca_cluster_boundary(iris[, 1:4], cl$cluster, method = "ellipse")
nrow(bd$boundaries)

# ---- block 11, source line 255, r ----
pca_cluster_labels(
  x,
  clustering,
  type = c("observation", "mean", "group", "external"),
  labels = NULL,
  dims = NULL
)

# ---- block 12, source line 287, {r, eval=FALSE} ----
library(pcaLab)
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
pca_cluster_labels(iris[, 1:4], cl$cluster, type = "group")
pca_cluster_labels(iris[, 1:4], cl$cluster, type = "mean")

# ---- block 13, source line 300, {r r08-data-helpers, eval=FALSE} ----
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

# ---- block 14, source line 361, {r r08-27-a, eval=FALSE} ----
d <- read_r08("G09")
x <- response_r08(d)
f <- pca_fit(x, scale=TRUE, ncomp=2)
h <- pca_cluster_hierarchical(f, k=3, dims=1:2, linkage="ward.D2")
ref <- stats::hclust(stats::dist(f$scores[,1:2]), method="ward.D2")
stopifnot(isTRUE(all.equal(unname(h$tree$height), unname(ref$height), tolerance=1e-10)))
stopifnot(identical(outer(h$cluster,h$cluster,"=="), outer(as.integer(cutree(ref,k=3)),as.integer(cutree(ref,k=3)),"==")))
print(h$membership)
plot(h$tree, labels=rownames(f$scores), cex=.4)
if(requireNamespace("mclust",quietly=TRUE)) print(mclust::adjustedRandIndex(h$cluster,d$truth))

# ---- block 15, source line 409, {r r08-27-b, eval=FALSE} ----
d <- read_r08("G10"); f <- pca_fit(response_r08(d), scale=TRUE,ncomp=2)
fits <- lapply(c("ward.D2","average","complete","single","mcquitty"), function(m)
  pca_cluster_hierarchical(f,k=3,linkage=m))
print(lapply(fits, function(a) table(a$cluster)))
print(sapply(fits, function(a) a$cophenetic_correlation))
for(a in fits) print(pca_cluster_validate(a)$metrics)
man <- pca_cluster_hierarchical(f,k=3,linkage="average",distance="manhattan")
print(pca_cluster_validate(man)$metrics)
stopifnot(inherits(try(pca_cluster_hierarchical(f,k=3,linkage="ward.D2",distance="manhattan"),silent=TRUE),"try-error"))

# ---- block 16, source line 446, {r r08-27-c, eval=FALSE} ----
d <- read_r08("G02"); x <- response_r08(d)
obj <- pca_data(x, observation_id=d$observation_id,
                metadata=d[,c("observation_id","trt","block")])
des <- pca_design(obj, treatment="trt",block="block",design="RCBD")
fi <- pca_experiment(obj,des,level="individual",ncomp=2)
fm <- pca_experiment(obj,des,level="means",ncomp=2)
hi <- pca_cluster_hierarchical(fi,k=3); hm <- pca_cluster_hierarchical(fm,k=3)
stopifnot(nrow(hi$membership)==30L,nrow(hm$membership)==5L)
print(hi$membership); print(hm$membership)
print(pca_project_replicates(fm))

# ---- block 17, source line 510, {r r08-27-units, eval=FALSE} ----
x <- rbind(A=c(4.1,52,160,23),B=c(4.8,57,172,24),
 C=c(5.2,60,181,27),D=c(4.4,54,163,26),E=c(5.1,59,179,25))
colnames(x) <- c("yield","flowering","height","leafN")
y <- x; y[,"height"] <- y[,"height"]/100
stopifnot(isTRUE(all.equal(as.numeric(dist(scale(x))),as.numeric(dist(scale(y))),tolerance=1e-10)))
print(dist(x)); print(dist(y))
for(a in list(x,y)) {
  f <- pca_fit(a,scale=TRUE,ncomp=2)
  print(pca_cluster_hierarchical(f,k=2)$membership)
}

# ---- block 18, source line 529, {r r08-27-projection-audit, eval=FALSE} ----
d <- read_r08("G09"); x <- response_r08(d)
f <- pca_fit(x,scale=TRUE,ncomp=4)
full <- as.numeric(dist(scale(x))); reduced <- as.numeric(dist(f$scores[,1:2]))
stopifnot(all(reduced<=full+1e-10))
positive <- full>1e-8
print(quantile(1-(reduced[positive]/full[positive])^2,c(0,.25,.5,.75,.95,1)))
a <- pca_cluster_hierarchical(f,k=3,dims=1:2)
b <- pca_cluster_hierarchical(f,k=3,space="preprocessed")
print(table(a$cluster,b$cluster)); print(c(a$cophenetic_correlation,b$cophenetic_correlation))

# ---- block 19, source line 547, {r r08-27-rotation, eval=FALSE} ----
d <- read_r08("G11"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
t <- f$scores; ang <- 35*pi/180
Q <- matrix(c(cos(ang),sin(ang),-sin(ang),cos(ang)),2,2)
u <- t%*%Q
stopifnot(isTRUE(all.equal(as.numeric(dist(t)),as.numeric(dist(u)),tolerance=1e-10)))
print(max(abs(as.numeric(dist(t,method="manhattan"))-as.numeric(dist(u,method="manhattan")))))

# ---- block 20, source line 570, {r r08-27-tie-audit, eval=FALSE} ----
x <- rbind(A=c(0,0),B=c(0,1),C=c(1,0),D=c(1,1),E=c(5,5))
a <- pca_cluster_hierarchical(x,k=3,linkage="complete")
b <- pca_cluster_hierarchical(x[c(4,2,1,3,5),],k=3,linkage="complete")
q <- b$cluster[match(a$observation_id,b$observation_id)]
print(table(a$cluster,q))
print(a$tree$height); print(b$tree$height)
