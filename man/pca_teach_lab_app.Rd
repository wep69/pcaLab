\name{pca_teach_lab_app}
\alias{pca_teach_lab_app}
\title{Launch the advanced interactive PCA teaching laboratory}
\usage{pca_teach_lab_app(launch.browser = TRUE, ..., run = TRUE)}
\arguments{
\item{launch.browser}{Open a browser when running the application.}
\item{...}{Arguments passed to shiny::runApp.}
\item{run}{Return a Shiny application object without launching the server if FALSE.}
}
\value{A Shiny application when run is FALSE; otherwise the result of runApp.}
\description{Nine teaching tabs, constructed agronomy data, interactive projection and reconstruction, experimental PCA, clustering, variable selection, block bootstrap, optional 3D, and exercises with feedback. Requires shiny and ggplot2. The original teaching app and Explorer remain unchanged.}
\examples{
# Construct the app without opening a browser or starting a server.
if (requireNamespace("shiny", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  app <- pca_teach_lab_app(run = FALSE)
  stopifnot(inherits(app, "shiny.appobj"))
}
\dontrun{
# Launch the interactive app; stop it before running the next example.
pca_teach_lab_app()
# Run the server locally without opening the browser.
pca_teach_lab_app(launch.browser = FALSE, host = "127.0.0.1")
}
}
