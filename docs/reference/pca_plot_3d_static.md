# Orthogonal static projections of three-dimensional plots

Project the same 3D points and segments onto the three coordinate planes
with equal axis units. No refitting.

## Usage

``` r
pca_plot_3d_static(object, type = "scores", ..., style = pca_plot_style(),
  labels = FALSE, draw = FALSE)
```

## Arguments

- object:

  Input for
  [`pca_3d_data()`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)
  or prepared 3D plot data.

- type:

  Graphical family; ignored for prepared data.

- ...:

  Arguments for data preparation; omit with prepared data.

- style:

  Local editorial style.

- labels:

  Show point labels.

- draw:

  Draw the three panels on the current device.

## Value

Named list of three ggplot objects, invisibly when draw=TRUE.

## Examples

``` r
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  pca_plot_3d_static(f,group=iris$Species)
  pca_plot_3d_static(f,"biplot",vector_scale=3)
  pca_plot_3d_static(f,"loadings",metric="correlation_loading")
}

# Same geometry, static alternatives for print without WebGL.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ex <- pca_example_agronomy(seed = 12)
  md <- transform(ex$metadata, observation_id = rownames(ex$data))
  d <- pca_data(ex$data, metadata = md)
  g <- pca_design(d, "treatment", block = "block", design = "RCBD")
  m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
  pca_plot_3d_static(m, "experimental", view = "combined", links = TRUE)
}
```
