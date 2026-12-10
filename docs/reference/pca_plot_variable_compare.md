# Compare variable graphics in separate panels

Compare figures across distinct PCA fits or bootstrap summaries.

## Usage

``` r
pca_plot_variable_compare(objects, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)
```

## Arguments

- objects:

  Uniquely named list of at least two fits or bootstrap summaries.

- ...:

  Common arguments passed to
  [`pca_plot_variable()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md).

- style:

  Local editorial style.

- draw:

  Draw a grid of panels on the current device.

- ncol:

  Number of panel columns.

## Details

Separate panels retain their own scales and geometry. No component
matching or inference across fits is performed.

## Value

Named list of ggplots; invisible when draw is TRUE.

## Examples

``` r
if (requireNamespace("ggplot2", quietly=TRUE)) {
  a <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  b <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
  pca_plot_variable_compare(list(scaled=a,raw=b))
  pca_plot_variable_compare(list(scaled=a,raw=b),type="heatmap",metric="cos2")
  pca_plot_variable_compare(list(scaled=a,raw=b),scope="subspace",components=2)
}
```
