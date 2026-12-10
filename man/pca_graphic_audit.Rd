\name{pca_graphic_audit}
\alias{pca_graphic_audit}
\title{Inspect a scientific figure file without rendering it}
\usage{
pca_graphic_audit(filename, style = NULL)
}
\arguments{
\item{filename}{Path to a PDF, SVG, PNG, TIFF or HTML figure.}
\item{style}{Optional intended editorial specification.}
}
\description{Inspect a scientific figure file without rendering it}
\details{
This is a header-level check, not full decoding, font embedding, DPI, accessibility, vector purity or offline-browser certification. Classic TIFF only; unsupported TIFF variants fail the signature check. Pixel comparisons allow one pixel for device rounding.
}
\value{
One-row data frame with signature, file size, MD5, raster dimensions and dimension comparison. Manual inspection is always required.
}
\examples{
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
f <- tempfile(fileext=".pdf"); pca_export_figure(p,f)
pca_graphic_audit(f)
if (capabilities("png")) {
s <- pca_plot_style(dpi=100); g <- tempfile(fileext=".png")
pca_export_figure(p,g,s); pca_graphic_audit(g,s)
}
h <- tempfile(fileext=".html"); writeLines("<html><body>Example</body></html>",h)
pca_graphic_audit(h)
}

# Header-level negative control, independent of a graphics backend.
f <- tempfile(fileext = ".pdf")
writeLines("not a PDF", f)
stopifnot(!pca_graphic_audit(f)$signature_ok)
unlink(f)
}
