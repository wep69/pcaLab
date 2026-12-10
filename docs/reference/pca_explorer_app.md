# Launch the integrated pcaLab Explorer

Local interactive research workflow for PCA, experimental profiles,
clustering, bootstrap and scientific graphics. Not a hardened public
hosting service.

## Usage

``` r
pca_explorer_app(launch.browser = TRUE, ..., run = TRUE)
```

## Arguments

- launch.browser:

  Open a browser when running the app.

- ...:

  Arguments passed to shiny::runApp for local use.

- run:

  If FALSE, return a Shiny application object without starting a server.

## Value

A Shiny application when run is FALSE; otherwise the result of runApp.

## Examples

``` r
# Construct the app without opening a browser or starting a server.
if (requireNamespace("shiny", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  app <- pca_explorer_app(run = FALSE)
  stopifnot(inherits(app, "shiny.appobj"))
}
if (FALSE) { # \dontrun{
# Launch the interactive app; stop it before running the next example.
pca_explorer_app()
# Run the server locally without opening the browser.
pca_explorer_app(launch.browser = FALSE, host = "127.0.0.1")
} # }
```
