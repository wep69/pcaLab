# Export a scientific figure using an editorial specification

Export a scientific figure using an editorial specification

## Usage

``` r
pca_export_figure(plot, filename, style = pca_plot_style(),
  ncol = 2L, max_pixels = 5e7)
```

## Arguments

- plot:

  A ggplot, grid grob, list of ggplots (one page), or Plotly widget for
  HTML only.

- filename:

  Destination filename with supported extension; parent directory must
  exist.

- style:

  Intended physical dimensions, raster DPI and background from
  pca_plot_style(). Does not restyle an existing plot.

- ncol:

  Number of columns for a panel list.

- max_pixels:

  Maximum requested raster pixel count, not a RAM limit.

## Details

Uses base graphics devices through ggplot2; SVG requires Cairo. HTML
uses htmlwidgets and Pandoc in self-contained mode; external URLs in
user widgets may still require network access. Vector containers can
contain raster layers. DPI is requested, not measured. Plotly WebGL is
not exported as vector artwork; use static projections. Stages a
temporary file in the destination directory and checks its header before
publishing.

## Value

A one-row export manifest, invisibly. Existing files are rejected in
ordinary serial use; concurrent writers are not supported.

## Examples

``` r
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
pca_export_figure(p, tempfile(fileext=".pdf"))
pca_export_figure(list(p,p), tempfile(fileext=".pdf"), ncol=2)
if (capabilities("png")) pca_export_figure(p, tempfile(fileext=".png"), pca_plot_style(dpi=100))
}
```
