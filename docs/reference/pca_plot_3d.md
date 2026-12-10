# Interactive three-dimensional scientific plots

Use Plotly scatter3d traces, category colours, point roles, hover and
segmented paths on frozen coordinates.

## Usage

``` r
pca_plot_3d(object, type = "scores", ..., style = pca_plot_style(),
  alpha = .8, labels = FALSE, aspect = c("data", "cube"))
```

## Arguments

- object:

  Input for
  [`pca_3d_data()`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)
  or a prepared pca_3d_data object.

- type:

  Graphical family; ignored for prepared data.

- ...:

  Arguments for data preparation; omit with prepared data.

- style:

  Local editorial style.

- alpha:

  Scalar marker opacity in (0,1\].

- labels:

  Show point labels in addition to hover details.

- aspect:

  Data-proportional or cube display. Cube mode does not preserve
  distance proportions.

## Details

Rotate and zoom using Plotly controls. Legend toggles traces, not data
or clustering. No selection-based refitting. WebGL is required for
interactive rendering. The static counterpart uses orthogonal
projections, not a screenshot.

## Value

A Plotly object.

## Examples

``` r
if(requireNamespace("plotly",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  pca_plot_3d(f,group=iris$Species)
  pca_plot_3d(f,"biplot",vector_scale=3)
  pca_plot_3d(f,"loadings",metric="contribution_pct",labels=TRUE)
}

# Supplementary plot-level points on the treatment-mean geometry.
if (requireNamespace("plotly", quietly = TRUE)) {
  ex <- pca_example_agronomy(seed = 12)
  md <- transform(ex$metadata, observation_id = rownames(ex$data))
  d <- pca_data(ex$data, metadata = md)
  g <- pca_design(d, "treatment", block = "block", design = "RCBD")
  m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
  pca_plot_3d(m, "experimental", view = "combined", links = TRUE)
}
```
