# Scientific figures for clustering and bootstrap consensus

Build ggplot2 clustering diagnostics from stored estimates.

## Usage

``` r
pca_plot_cluster(object, type = "scores", ..., style = pca_plot_style(),
  labels = FALSE, centers = TRUE)
```

## Arguments

- object:

  Stored result compatible with the selected view.

- type:

  View as in pca_cluster_plot_data.

- ...:

  Arguments to pca_cluster_plot_data.

- style:

  Local editorial style.

- labels:

  Show row labels in scores, tree or heatmap views.

- centers:

  Show arithmetic centers of grouped rows in the score view.

## Details

Noise is grey with a separate symbol. Regions are descriptive. Missing
consensus entries are grey, not zero. Candidate metrics are shown
separately, without universal rankings. No inference or refitting.

## Value

A ggplot object.

## Examples

``` r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  cl <- pca_cluster_hierarchical(iris[seq(1,150,by=5),1:4], k=3)
  pca_plot_cluster(cl, region="ellipse")
  pca_plot_cluster(cl, "dendrogram")
  pca_plot_cluster(pca_cluster_consensus(cbind(c(1,1,2),c(1,2,2))), "support")
}
```
