# Compare Ovalles-Collins graphics

Compare original and bootstrap graphics or different PCA levels using
independent panels.

## Usage

``` r
pca_plot_oc_compare(objects, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)
```

## Arguments

- objects:

  Uniquely named list of at least two fits or bootstrap summaries.

- ...:

  Common arguments to
  [`pca_plot_oc()`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md).

- style:

  Editorial style.

- draw:

  Draw panels on the current device.

- ncol:

  Number of columns.

## Details

Axes are not automatically matched; their scientific targets and scales
may differ.

## Value

Named list of ggplots, invisibly if draw is TRUE.

## Examples

``` r
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  g <- pca_fit(iris[1:100,1:4],scale=TRUE,ncomp=2)
  pca_plot_oc_compare(list(full=f,subset=g))
  pca_plot_oc_compare(list(full=f,subset=g),type="margin")
  pca_plot_oc_compare(list(full=f,subset=g),type="persistence")
}
```
