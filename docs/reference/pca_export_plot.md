# Export a publication-ready PCA figure

Export a publication-ready PCA figure

## Usage

``` r
pca_export_plot(plot, filename, width = 7, height = 5, dpi = 600)
```

## Arguments

- plot:

  ggplot object.

- filename:

  Output file; extension determines format.

- width:

  Width in inches.

- height:

  Height in inches.

- dpi:

  Resolution for raster formats.

## Value

Invisibly returns the normalized path to the saved figure. File creation
is a side effect of ggplot2::ggsave.

## Examples

``` r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
  f <- tempfile(fileext = ".png")
  pca_export_plot(pca_plot(fit, type = "scree"), f,
                  width = 5, height = 4, dpi = 150)
  file.exists(f)
}

if (requireNamespace("ggplot2", quietly = TRUE)) {
  # A vector PDF for a manuscript.
  fit <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
  f <- tempfile(fileext = ".pdf")
  pca_export_plot(pca_plot(fit, "scores"), f, width = 5, height = 4)
  stopifnot(file.exists(f)); unlink(f)
  # A raster TIFF for submission (when the device is available).
  if (capabilities("tiff")) {
    f <- tempfile(fileext = ".tiff")
    pca_export_plot(pca_plot(fit, "scree"), f, width = 4, height = 3, dpi = 300)
    stopifnot(file.exists(f)); unlink(f)
  }
}
```
