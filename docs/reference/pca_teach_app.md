# Launch the interactive PCA teaching laboratory

The application connects geometric rotation, projected variance,
eigenvalues/eigenvectors, scores, loadings, dimensionality selection,
and low-rank reconstruction. It uses only synthetic demonstration data
and is intended for teaching rather than inferential analysis.

## Usage

``` r
pca_teach_app(launch.browser = TRUE, ...)
```

## Arguments

- launch.browser:

  Passed to
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html).

- ...:

  Additional arguments passed to
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html).

## Value

The result of shiny::runApp after launching the installed teaching
application; the call runs the application until it stops.

## Examples

``` r
if (FALSE) { # \dontrun{
  pca_teach_app(launch.browser = FALSE)
} # }

if (FALSE) { # \dontrun{
  # Open the application in the default browser.
  pca_teach_app(launch.browser = TRUE)
  # Local server with an explicit port; stop it before running other examples.
  pca_teach_app(launch.browser = FALSE, host = "127.0.0.1", port = 8765)
} # }
```
