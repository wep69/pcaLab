# Plot experimental PCA scores and profiles

Plot experimental PCA scores and profiles using frozen experimental PCA
geometry.

## Usage

``` r
pca_plot_experiment(fit, ..., style = pca_plot_style(),
  labels = c("none", "profiles", "all"))
```

## Arguments

- fit:

  Classical experimental PCA fit.

- ...:

  Arguments to pca_experiment_plot_data.

- style:

  Local editorial style.

- labels:

  Label none, profiles, or all points by ID.

## Details

Uses equal coordinate aspect ratio. Links are graphical associations,
not residuals. Labels may overlap. Regions are descriptive; no
inference.

## Value

A ggplot object with colour for category and shape for point role.

## Examples

``` r
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  pca_plot_experiment(i, region = "ellipse")
  pca_plot_experiment(m, view = "combined", links = TRUE, labels = "profiles")
  pca_plot_experiment(i, view = "profiles", style = pca_plot_style("single_column"))
}
```
