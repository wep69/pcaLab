\name{pca_explorer_app}
\alias{pca_explorer_app}
\title{Launch the integrated pcaLab Explorer}
\usage{pca_explorer_app(launch.browser = TRUE, ..., run = TRUE)}
\arguments{
\item{launch.browser}{Open a browser when running the app.}
\item{...}{Arguments passed to shiny::runApp for local use.}
\item{run}{If FALSE, return a Shiny application object without starting a server.}
}
\value{A Shiny application when run is FALSE; otherwise the result of runApp.}
\description{Local interactive research workflow for PCA, experimental profiles, clustering, bootstrap and scientific graphics. Not a hardened public hosting service.}
\examples{
# Construct the app without opening a browser or starting a server.
if (requireNamespace("shiny", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  app <- pca_explorer_app(run = FALSE)
  stopifnot(inherits(app, "shiny.appobj"))
}
\dontrun{
# Launch the interactive app; stop it before running the next example.
pca_explorer_app()
# Run the server locally without opening the browser.
pca_explorer_app(launch.browser = FALSE, host = "127.0.0.1")
}
}
