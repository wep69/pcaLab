# Scientific variable contribution and uncertainty graphics

Construct ggplot figures for PCA variable metrics and conditional
bootstrap intervals.

## Usage

``` r
pca_plot_variable(object, type = c("dot", "heatmap", "pareto", "rank",
  "redundancy", "consensus", "eligibility"), ..., style = pca_plot_style())
```

## Arguments

- object:

  Input accepted by
  [`pca_variable_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md).

- type:

  Graphical view.

- ...:

  Arguments passed to
  [`pca_variable_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md).

- style:

  Local editorial style.

## Details

Dot plots show original estimates with eligible percentile intervals,
and open symbols for insufficient bootstrap draws. Missing estimates are
not zero. Heatmaps and Pareto show original estimates only. The
cumulative Pareto line has no bootstrap interval. See
[`pca_variable_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)
for numerical data.

## Value

A ggplot object.

## Examples

``` r
if (requireNamespace("ggplot2", quietly=TRUE)) {
  f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
  pca_plot_variable(f,"dot")
  pca_plot_variable(f,"pareto",components=1)
  pca_plot_variable(f,"heatmap",metric="correlation_loading")
}

# Original contributions plus conditional bootstrap intervals.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
  a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                    nboot = 12, seed = 42))
  b <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)
  pca_plot_variable(b, "dot", metric = "contribution_pct")
}
```
