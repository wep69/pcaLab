\name{pca_export_batch}
\alias{pca_export_batch}
\title{Export a named collection of scientific figures}
\usage{
pca_export_batch(plots, directory, style = pca_plot_style(),
  ncol = 2L, max_pixels = 5e7)
}
\arguments{
\item{plots}{Uniquely named list; each name is a destination filename including extension, without directory components.}
\item{directory}{Existing destination directory.}
\item{style}{Shared editorial specification.}
\item{ncol}{Number of columns for panel lists.}
\item{max_pixels}{Maximum raster pixel count per output.}
}
\description{Export a named collection of scientific figures}
\value{
List with a per-attempt ledger, successful export manifests and captured warnings. A failed item does not prevent subsequent items. Existing files are rejected; concurrent writers are not supported.
}
\examples{
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
d <- tempfile(); dir.create(d)
pca_export_batch(list("scree.pdf"=p), d)
pca_export_batch(list("panel.pdf"=list(p,p)), d)
pca_export_batch(list("second.pdf"=p,"third.pdf"=p), d)
}

# Collision is logged; a subsequent valid item is still attempted.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p <- pca_plot(pca_fit(iris[, 1:4], ncomp = 2), "scree")
  d <- tempfile(); dir.create(d)
  pca_export_batch(list("existing.pdf" = p), d)
  pca_export_batch(list("existing.pdf" = p, "new.pdf" = p), d)
  unlink(d, recursive = TRUE)
}
}
