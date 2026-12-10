# Separate panels of fitted clustering results

Compare stored clustering results in separate panels, including distinct
experimental levels.

## Usage

``` r
pca_plot_cluster_compare(objects, ..., style = pca_plot_style(), draw = FALSE,
  ncol = 2L)
```

## Arguments

- objects:

  Uniquely named list of at least two compatible clustering results.

- ...:

  Common arguments to pca_plot_cluster.

- style:

  Local editorial style.

- draw:

  Draw a grid of panels on the current device.

- ncol:

  Number of columns in the drawn layout.

## Details

No common geometry or label matching is imposed. Cluster colours do not
imply cross-panel correspondence. Numerical comparison of partitions
requires a common set of row identities.

## Value

Named list of ggplot objects; invisible when draw is TRUE.

## Examples

``` r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  z <- iris[seq(1,150,by=5),1:4]
  a <- pca_cluster_hierarchical(z,k=2)
  b <- pca_cluster_hierarchical(z,k=3,linkage="average")
  pca_plot_cluster_compare(list(two=a,three=b))
  pca_plot_cluster_compare(list(two=a,three=b),type="dendrogram")
  pca_plot_cluster_compare(list(two=a,three=b),type="distance",order="tree")
}
```
