# pcaLab 0.8.0.9018 | v36 | Interactive three-dimensional PCA and projections
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r graphics-3d-07f, eval=FALSE} ----
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
d3 <- pca_3d_data(f, group=iris$Species)
pca_plot_3d(d3, alpha=.75)
panels <- pca_plot_3d_static(d3)
panels$axis1_axis3
pca_plot_3d(f, "biplot", vector_scale=3, labels=TRUE)
pca_plot_3d(f, "loadings", metric="correlation_loading")
cl <- pca_cluster_hierarchical(f, k=3)
pca_plot_3d(cl, "clusters")

# ---- block 4, source line 63, {r, eval=FALSE} ----
library(pcaLab)
X <- aggregate(iris[,1:4],list(iris$Species),mean)[,-1]
p <- prcomp(X,scale.=TRUE)
sum(p$sdev > max(p$sdev)*sqrt(.Machine$double.eps))

# ---- block 5, source line 89, r ----
pca_3d_data(object, type = c("scores", "experimental", "biplot",
  "clusters", "trajectory", "loadings"), dims = c(1L, 2L, 3L),
  group = NULL, view = "combined", profile = "projected_mean",
  weights = NULL, unit_policy = "error", links = FALSE,
  metric = c("correlation_loading", "eigenvector", "contribution_pct"),
  vector_scale = 1, max_points = 20000L)

# ---- block 6, source line 120, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
pca_3d_data(f,group=iris$Species)
pca_3d_data(f,"biplot",vector_scale=3)
cl <- pca_cluster_hierarchical(f,k=3)
pca_3d_data(cl,"clusters")

# ---- block 7, source line 134, r ----
pca_plot_3d(object, type = "scores", ..., style = pca_plot_style(),
  alpha = .8, labels = FALSE, aspect = c("data", "cube"))

# ---- block 8, source line 159, {r, eval=FALSE} ----
library(pcaLab)
if(requireNamespace("plotly",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  pca_plot_3d(f,group=iris$Species)
  pca_plot_3d(f,"biplot",vector_scale=3)
  pca_plot_3d(f,"loadings",metric="contribution_pct",labels=TRUE)
}

# ---- block 9, source line 174, r ----
pca_plot_3d_static(object, type = "scores", ..., style = pca_plot_style(),
  labels = FALSE, draw = FALSE)

# ---- block 10, source line 195, {r, eval=FALSE} ----
library(pcaLab)
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  pca_plot_3d_static(f,group=iris$Species)
  pca_plot_3d_static(f,"biplot",vector_scale=3)
  pca_plot_3d_static(f,"loadings",metric="correlation_loading")
}

# ---- block 11, source line 241, {r r10-36-case-a, eval=FALSE} ----
library(pcaLab)
a <- pca_teach_lab_data("balanced", standardize=TRUE, nboot=0)
f <- a$individual
D <- pca_3d_data(f, type="experimental", dims=1:3,
                 view="combined", links=TRUE)
stopifnot(inherits(D,"pca_3d_data"),
          !anyDuplicated(D$points[,c("role","id")]),
          all(is.finite(as.matrix(D$points[,c("x","y","z")]))))
head(D$points); head(D$segments); D$notes

# ---- block 12, source line 255, {r r10-36-case-a-render, eval=FALSE} ----
if (requireNamespace("plotly",quietly=TRUE)) {
  p <- pca_plot_3d(D, aspect="data", alpha=.7)
  print(p)
  print(pca_plot_3d(D, aspect="cube", alpha=.7))
}
if (requireNamespace("ggplot2",quietly=TRUE)) {
  panels <- pca_plot_3d_static(D)
  stopifnot(identical(names(panels),
    c("axis1_axis2","axis1_axis3","axis2_axis3")))
  print(panels$axis1_axis3)
}

# ---- block 13, source line 283, {r r10-36-case-b, eval=FALSE} ----
library(pcaLab)
a <- pca_teach_lab_data(level="means", standardize=TRUE)
f <- a$means
stopifnot(f$ncomp>=3L)
d <- pca_3d_data(f, "biplot", dims=1:3, vector_scale=3)
stopifnot(d$vector_scale==3)
if (requireNamespace("plotly",quietly=TRUE)) print(pca_plot_3d(d))
if (requireNamespace("ggplot2",quietly=TRUE))
  print(pca_plot_3d_static(d)$axis1_axis2)

# ---- block 14, source line 303, {r r10-36-case-b-metric, eval=FALSE} ----
J <- 1:3
V <- f$loadings[,J,drop=FALSE]; S <- f$scores[,J,drop=FALSE]
stopifnot(isTRUE(all.equal(S %*% t(3*V)/3,S %*% t(V))))
cor_view <- pca_3d_data(f,"loadings",dims=J,metric="correlation_loading")
pc_view <- pca_3d_data(f,"loadings",dims=J,metric="contribution_pct")
stopifnot(all(as.matrix(pc_view$points[,c("x","y","z")])>=0))

# ---- block 15, source line 318, {r r10-36-rank-rejection, eval=FALSE} ----
X <- aggregate(iris[,1:4], list(iris$Species), mean)[,-1]
base <- prcomp(X, center=TRUE, scale.=TRUE)
stopifnot(sum(base$sdev > max(base$sdev)*sqrt(.Machine$double.eps))<=2)
# Deliberate invalid request: third positive centered axis cannot exist.
try({ bad <- pca_fit(X,scale=TRUE,ncomp=3)
      pca_3d_data(bad,dims=1:3) })

# ---- block 16, source line 333, {r r10-36-case-c, eval=FALSE} ----
library(pcaLab)
a <- pca_teach_lab_data(standardize=TRUE)
f <- a$individual
cl <- pca_cluster_hierarchical(f,k=3,dims=1:4)
D3 <- pca_3d_data(cl,"clusters",dims=1:3)
print(D3$geometry); print(D3$axis_labels); print(D3$notes)
if (requireNamespace("plotly",quietly=TRUE)) print(pca_plot_3d(D3))

# ---- block 17, source line 351, {r r10-36-export, eval=FALSE} ----
# Use a fresh directory to avoid overwriting existing evidence.
if (requireNamespace("plotly",quietly=TRUE) &&
    requireNamespace("htmlwidgets",quietly=TRUE) &&
    requireNamespace("rmarkdown",quietly=TRUE) &&
    rmarkdown::pandoc_available()) {
  p <- pca_plot_3d(D3,aspect="data")
  path <- tempfile(fileext=".html")
  manifest <- pca_export_figure(p,path)
  print(manifest)
}

# ---- block 18, source line 404, {r r10-36-biplot-audit, eval=FALSE} ----
library(pcaLab)
f <- pca_teach_lab_data()$individual
J <- c(1L,3L,4L); q <- 2.5
bp <- pca_3d_data(f,"biplot",dims=J,vector_scale=q)
active <- subset(bp$points, role=="Active rows")
vr <- subset(bp$points, role=="Variable")
active <- active[match(rownames(f$scores),active$id),]
vr <- vr[match(rownames(f$loadings),vr$id),]
A <- as.matrix(active[,c("x","y","z")])
B <- as.matrix(vr[,c("x","y","z")])
expected <- f$scores[,J,drop=FALSE]%*%t(f$loadings[,J,drop=FALSE])
stopifnot(all(is.finite(A)),all(is.finite(B)),
          max(abs(A%*%t(B)/q-expected))<1e-8)

# ---- block 19, source line 426, {r r10-36-distance-audit, eval=FALSE} ----
S <- f$scores
full <- as.numeric(dist(S))^2
shown <- as.numeric(dist(S[,1:3,drop=FALSE]))^2
omitted <- as.numeric(dist(S[,4,drop=FALSE]))^2
stopifnot(max(abs(full-shown-omitted))<1e-8)
ratio <- ifelse(full>0,shown/full,NA_real_)
summary(ratio)

# ---- block 20, source line 444, {r r10-36-reorder, eval=FALSE} ----
a1 <- pca_3d_data(f,dims=c(1L,2L,3L))
a2 <- pca_3d_data(f,dims=c(3L,1L,2L))
stopifnot(identical(a1$points$id,a2$points$id))
stopifnot(isTRUE(all.equal(a1$points$z,a2$points$x)),
          isTRUE(all.equal(a1$points$x,a2$points$y)),
          isTRUE(all.equal(a1$points$y,a2$points$z)))
stopifnot(identical(a1$axis_labels[c(3,1,2)],a2$axis_labels))

# ---- block 21, source line 476, {r r10-36-coordinates-export, eval=FALSE} ----
folder <- tempfile("pcalab_coordinates_"); dir.create(folder)
write.csv(bp$points,file.path(folder,"points.csv"),row.names=FALSE)
if (!is.null(bp$segments))
  write.csv(bp$segments,file.path(folder,"segments.csv"),row.names=FALSE)
writeLines(c(bp$geometry,bp$axis_labels,bp$notes),file.path(folder,"geometry.txt"))
