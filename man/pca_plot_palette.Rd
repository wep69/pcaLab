\name{pca_plot_palette}
\alias{pca_plot_palette}
\title{Named categorical palette for consistent scientific graphics}
\usage{pca_plot_palette(levels, palette = c("accessible", "grayscale"))}
\arguments{
\item{levels}{Unique nonempty character category labels in intended order.}
\item{palette}{Okabe-Ito-based palette with three darkened colours, or grayscale.}
}
\description{Return named categorical colours.}
\details{Three colours are darkened relative to the legacy palette for contrast against white. Supply the full category universe and subset the result to keep colours consistent across figures. For more than eight groups an HCL fallback (or grayscale) is used with a warning; colour discrimination is not guaranteed. Use shapes, direct labels or facets as well. Grayscale is a print-oriented option, not a guarantee of contrast.}
\value{A named character vector of hexadecimal colours.}
\examples{
pca_plot_palette(c("Control", "Treatment"))
pca_plot_palette(letters[1:4], "grayscale")
pca_plot_palette(c("A", "B", "C"))[c("C", "A")]
}
