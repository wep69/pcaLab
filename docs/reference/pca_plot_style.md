# Editorial presets for scientific PCA figures

Create a local editorial specification. Does not set a global theme,
open a device or enforce journal requirements.

## Usage

``` r
pca_plot_style(preset = c("double_column", "single_column", "presentation"),
  base_size = NULL, base_family = "", palette = c("accessible", "grayscale"),
  legend_position = c("right", "bottom", "none"), width_mm = NULL,
  height_mm = NULL, dpi = NULL)
```

## Arguments

- preset:

  Target layout. Double column: 180 x 120 mm, 11 pt, 600 dpi. Single
  column: 85 x 65 mm, 9 pt, 600 dpi. Presentation: 254 x 142.875 mm, 16
  pt, 150 dpi.

- base_size:

  Optional font size in points.

- base_family:

  Font family; empty uses the device default.

- palette:

  Categorical palette.

- legend_position:

  Legend location.

- width_mm,height_mm:

  Intended output dimensions in millimetres.

- dpi:

  Raster resolution.

## Details

Dimensions are recommendations and can be supplied to the existing
export function. Verify font availability and journal specifications
locally. Raster pixel dimensions are rounded. Vector resolution is not
governed by dpi.

## Value

A versioned list of class `pca_plot_style`, including intended inches
and pixels.

## Examples

``` r
pca_plot_style("single_column")
pca_plot_style("double_column", palette = "grayscale", dpi = 300)
pca_plot_style("presentation", legend_position = "bottom")
```
