# Launch the advanced interactive PCA teaching laboratory

Nine teaching tabs, constructed agronomy data, interactive projection
and reconstruction, experimental PCA, clustering, variable selection,
block bootstrap, optional 3D, and exercises with feedback. Requires
shiny and ggplot2. The original teaching app and Explorer remain
unchanged.

## Usage

``` r
pca_teach_lab_app(launch.browser = TRUE, ..., run = TRUE)
```

## Arguments

- launch.browser:

  Open a browser when running the application.

- ...:

  Arguments passed to shiny::runApp.

- run:

  Return a Shiny application object without launching the server if
  FALSE.

## Value

A Shiny application when run is FALSE; otherwise the result of runApp.

## Examples

``` r
# Construct the app without opening a browser or starting a server.
if (requireNamespace("shiny", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  app <- pca_teach_lab_app(run = FALSE)
  stopifnot(inherits(app, "shiny.appobj"))
}
if (FALSE) { # \dontrun{
# Launch the interactive app; stop it before running the next example.
pca_teach_lab_app()
# Run the server locally without opening the browser.
pca_teach_lab_app(launch.browser = FALSE, host = "127.0.0.1")
} # }
```
