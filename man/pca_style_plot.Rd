\name{pca_style_plot}
\alias{pca_style_plot}
\title{Apply a local editorial style to a ggplot or Plotly figure}
\usage{pca_style_plot(plot, style = pca_plot_style(), categories = NULL,
  aesthetics = c("colour", "fill"))}
\arguments{
\item{plot}{A ggplot or Plotly object.}
\item{style}{A specification from \code{pca_plot_style()}.}
\item{categories}{Optional full category universe for discrete scales (ggplot only).}
\item{aesthetics}{Discrete aesthetics to replace, from colour, fill and shape.}
}
\description{Apply a local theme or interactive layout without changing the input data or statistical model.}
\details{By default existing scales are preserved. Explicit category scales replace the corresponding existing discrete scales; use only with discrete aesthetics and include every observed category. Existing scales are trained before replacement to reject continuous aesthetics and omitted observed categories. Plotly styling sets layout only; trace colour assignment must occur at construction. Interactive font sizes use an approximate conversion from points to CSS pixels. Interactive output remains responsive; physical dimensions are not enforced.}
\value{A styled plot of the same backend.}
\examples{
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
}
