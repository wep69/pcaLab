# pcaLab 0.8.0.9022 | 09E.3
# Scientific 2D and 3D graphics
# Illustrative code; not executed in R in this environment.

# 01  Scores, biplots and groups
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
if (requireNamespace("ggplot2", quietly=TRUE)) {
  pca_plot(f,"scree")
  pca_plot_cluster(pca_cluster_hierarchical(f,k=3),
    "dendrogram")
}

# 02  Match variable plots to metrics
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_variable(f,"heatmap",
    metric="correlation_loading")

# 03  Explore three dimensions
if (requireNamespace("plotly", quietly=TRUE)) {
  pca_plot_3d(f,group=iris$Species)
  pca_plot_3d(f,"biplot",vector_scale=3)
}
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_3d_static(f,group=iris$Species)
