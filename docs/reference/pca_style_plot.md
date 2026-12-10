# Apply a local editorial style to a ggplot or Plotly figure

Apply a local theme or interactive layout without changing the input
data or statistical model.

## Usage

``` r
pca_style_plot(plot, style = pca_plot_style(), categories = NULL,
  aesthetics = c("colour", "fill"))
```

## Arguments

- plot:

  A ggplot or Plotly object.

- style:

  A specification from
  [`pca_plot_style()`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md).

- categories:

  Optional full category universe for discrete scales (ggplot only).

- aesthetics:

  Discrete aesthetics to replace, from colour, fill and shape.

## Details

By default existing scales are preserved. Explicit category scales
replace the corresponding existing discrete scales; use only with
discrete aesthetics and include every observed category. Existing scales
are trained before replacement to reject continuous aesthetics and
omitted observed categories. Plotly styling sets layout only; trace
colour assignment must occur at construction. Interactive font sizes use
an approximate conversion from points to CSS pixels. Interactive output
remains responsive; physical dimensions are not enforced.

## Value

A styled plot of the same backend.

## Examples

``` r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width)) + ggplot2::geom_point()
  pca_style_plot(p, pca_plot_style("single_column"))
  g <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width,
                                        colour = Species)) +
  ggplot2::geom_point()
  pca_style_plot(g, pca_plot_style(palette = "grayscale"), levels(iris$Species), "colour")
}
if (requireNamespace("plotly", quietly = TRUE)) {
  p <- plotly::plot_ly(iris, x = ~Sepal.Length, y = ~Sepal.Width,
                     type = "scatter", mode = "markers")
  pca_style_plot(p, pca_plot_style("presentation"))
}
```
