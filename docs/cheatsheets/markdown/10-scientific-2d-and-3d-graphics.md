# 10. Scientific 2D and 3D graphics

Choose the plot by the question, not by visual complexity.

## 01  Scores, biplots and groups

A score plot displays projected observations. A biplot uses a particular scaling of scores and vectors; distances and angles must be interpreted within that scaling. Distinguish data ellipses and centroid confidence regions. A hull describes the observed boundary.

```r
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
if (requireNamespace("ggplot2", quietly=TRUE)) {
  pca_plot(f,"scree")
  pca_plot_cluster(pca_cluster_hierarchical(f,k=3),
    "dendrogram")
}
```

## 02  Match variable plots to metrics

Use dot/heatmap for signed loadings, Pareto for contributions, and separate support panels for uncertainty. The cumulative Pareto curve has no bootstrap interval in the current implementation.

```r
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_variable(f,"heatmap",
    metric="correlation_loading")
```

## 03  Explore three dimensions

Use plotly for interactive rotation; keep the geometry and vector scaling recorded. Select three eligible components. A cube aspect can visually distort distances relative to a data aspect. A static companion is needed for publication.

```r
if (requireNamespace("plotly", quietly=TRUE)) {
  pca_plot_3d(f,group=iris$Species)
  pca_plot_3d(f,"biplot",vector_scale=3)
}
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_3d_static(f,group=iris$Species)
```

## 04  Graphic checklist

Label axes with variance fractions for the correct geometry. Provide sample size, grouping unit, scaling, cutoff, method and uncertainty type. Use accessible palettes; avoid overplotting. Do not change estimates when changing aesthetics.

**Read next:** v32–v36. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
