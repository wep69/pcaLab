# Editorial styles, export and graphical audit

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

Run this initialization once in a clean local R session before following
the examples.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`

> **Execution status.** This is an instructional source for pcaLab
> 0.8.0.9017. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Editorial styles and audited export: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_37.svg)

Editorial styles and audited export: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

## Scientific question

A journal figure must remain legible at its intended physical size.
Choose dimensions in millimeters, appropriate font size and a raster
resolution only for raster outputs. A 180 by 120 mm figure at 600 dpi is
approximately 4252 by 2835 pixels. Color must not be the only encoding
of treatments or groups. Combine shapes, labels and faceting where
useful.

## Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on editorial styles, export and graphical
audit; the integrated workflow is in
`v00-start-here-integrated-workflow`.

## Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

### Editorial presets (0.6.0.9001)

A local style separates presentation choices from the statistical fit.
The single-column preset uses 85 by 65 mm and 9 pt text; the
double-column preset uses 180 by 120 mm and 11 pt. Both suggest 600 dpi
for raster figures. The presentation preset uses a 16:9 canvas and 16 pt
text. These are starting points, not requirements imposed by a journal.
Check final-size legibility, colour discrimination, and the installed
font.

\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"single_column"``, legend_position ``=`` ``"bottom"``)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"scores"``, group ``=`` ``iris``$``Species``, style ``=`` ``style``)`\
[`pca_export_plot`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)`(``p``, ``"scores.png"``, width ``=`` ``style``$``width_in``,`\
`                height ``=`` ``style``$``height_in``, dpi ``=`` ``style``$``dpi``)`\
`# Same style and group universe for the existing interactive view:`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"scores3d"``, dims ``=`` ``1``:``3``, group ``=`` ``iris``$``Species``, style ``=`` ``style``)`

For related figures, create a named colour map once from the complete
ordered category universe, or retain that universe in a factor. Use
distinct shapes and direct labels, not colour alone. More than eight
categories require additional visual separation; the HCL fallback is not
guaranteed to distinguish all groups. The new categorical palette
darkens three of the legacy colours to improve contrast against white;
this is not a certification of colour-vision accessibility. Grayscale is
useful for print but may still require labels or facets.

[`pca_style_plot()`](https://wep69.github.io/pcaLab/reference/pca_style_plot.md)
applies a local theme to existing ggplot objects or a layout to Plotly
objects. The default preserves existing colour and fill scales; supply
explicit discrete categories only when every observed category is
included. The Plotly layout does not recolour existing traces or impose
physical dimensions. A vector device is independent of raster dpi. The
current release still requires local rendering and export validation.

### Audited publication export (07G)

The legacy
[`pca_export_plot()`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)
remains unchanged. For reproducible physical dimensions, use
[`pca_export_figure()`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)
and retain its manifest. Use the same style at plot construction and
export: the exporter does not restyle figures. PDF and SVG are
vector-capable containers, not guarantees of all-vector content. The
raster pixel budget limits requested dimensions, not actual memory. HTML
export uses Pandoc and can still contain user-supplied external URLs;
test offline in a browser. Export static projections instead of treating
WebGL screenshots as vector figures.

\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
`p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f``, ``"scores"``, style``=``style``)`\
[`dir.create`](https://rdrr.io/r/base/files2.html)`(``"figures"``, showWarnings``=``FALSE``)`\
`manifest`` ``<-`` `[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``"scores.pdf"``=``p``, ``"scores.png"``=``p``)``,`\
`                             ``"figures"``, style``=``style``)`\
`manifest``$``ledger`\
`manifest``$``manifest`\
[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``"figures/scores.png"``, ``style``)`

Review labels, font substitution, clipping, uncertainty, contrast in
grayscale and simulated colour-vision deficiencies, axis proportions and
source identities manually. A header check is not a complete image
decoder, measured DPI, accessibility certification or font audit. Re-run
the installed gallery script in
`system.file("validation", "gallery_07G.R", package="pcaLab")` for local
rendering and preserve its logs.

## A small verification: Expected raster dimensions

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``width``=``180``,height``=``120``)``/``25.4``*``600``)`

## Applied agronomy exercise

Create one score plot and export it to PNG and PDF using the same style.
Verify the expected raster dimensions and inspect the PDF at high zoom.
Export a small batch to a new folder and inspect the manifest. For
interactive 3D, generate HTML and open it with the network disconnected
to check dependencies.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

## Interpretation and decision boundary

File signatures and dimensions cannot certify all visual properties. SVG
and PDF can include raster elements, and HTML embedding may retain
external references. Avoid overwriting figures and inspect fonts,
labels, contrast and clipped content before submission.

## Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

### `pca_plot_style()`

Create a local editorial specification. Does not set a global theme,
open a device or enforce journal requirements.

\
[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``preset ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"double_column"``, ``"single_column"``, ``"presentation"``)``,`\
`  base_size ``=`` ``NULL``, base_family ``=`` ``""``, palette ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"accessible"``, ``"grayscale"``)``,`\
`  legend_position ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"right"``, ``"bottom"``, ``"none"``)``, width_mm ``=`` ``NULL``,`\
`  height_mm ``=`` ``NULL``, dpi ``=`` ``NULL``)`

- **preset:** Target layout. Double column: 180 x 120 mm, 11 pt, 600
  dpi. Single column: 85 x 65 mm, 9 pt, 600 dpi. Presentation: 254 x
  142.875 mm, 16 pt, 150 dpi.

- **base_size:** Optional font size in points.

- **base_family:** Font family; empty uses the device default.

- **palette:** Categorical palette.

- **legend_position:** Legend location.

- **width_mm,height_mm:** Intended output dimensions in millimetres.

- **dpi:** Raster resolution.

**Returns:** A versioned list of class pca_plot_style, including
intended inches and pixels.

Dimensions are recommendations and can be supplied to the existing
export function. Verify font availability and journal specifications
locally. Raster pixel dimensions are rounded. Vector resolution is not
governed by dpi.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"single_column"``)`\
[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``, palette ``=`` ``"grayscale"``, dpi ``=`` ``300``)`\
[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"presentation"``, legend_position ``=`` ``"bottom"``)`

### `pca_plot_palette()`

Return named categorical colours.

\
[`pca_plot_palette`](https://wep69.github.io/pcaLab/reference/pca_plot_palette.md)`(``levels``, palette ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"accessible"``, ``"grayscale"``)``)`

- **levels:** Unique nonempty character category labels in intended
  order.

- **palette:** Okabe-Ito-based palette with three darkened colours, or
  grayscale.

**Returns:** A named character vector of hexadecimal colours.

Three colours are darkened relative to the legacy palette for contrast
against white. Supply the full category universe and subset the result
to keep colours consistent across figures. For more than eight groups an
HCL fallback (or grayscale) is used with a warning; colour
discrimination is not guaranteed. Use shapes, direct labels or facets as
well. Grayscale is a print-oriented option, not a guarantee of contrast.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_plot_palette`](https://wep69.github.io/pcaLab/reference/pca_plot_palette.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"Control"``, ``"Treatment"``)``)`\
[`pca_plot_palette`](https://wep69.github.io/pcaLab/reference/pca_plot_palette.md)`(``letters``[``1``:``4``]``, ``"grayscale"``)`\
[`pca_plot_palette`](https://wep69.github.io/pcaLab/reference/pca_plot_palette.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``[`[`c`](https://rdrr.io/r/base/c.html)`(``"C"``, ``"A"``)``]`

### `pca_style_plot()`

Apply a local theme or interactive layout without changing the input
data or statistical model.

\
[`pca_style_plot`](https://wep69.github.io/pcaLab/reference/pca_style_plot.md)`(``plot``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``, categories ``=`` ``NULL``,`\
`  aesthetics ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"colour"``, ``"fill"``)``)`

- **plot:** A ggplot or Plotly object.

- **style:** A specification from pca_plot_style().

- **categories:** Optional full category universe for discrete scales
  (ggplot only).

- **aesthetics:** Discrete aesthetics to replace, from colour, fill and
  shape.

**Returns:** A styled plot of the same backend.

By default existing scales are preserved. Explicit category scales
replace the corresponding existing discrete scales; use only with
discrete aesthetics and include every observed category. Existing scales
are trained before replacement to reject continuous aesthetics and
omitted observed categories. Plotly styling sets layout only; trace
colour assignment must occur at construction. Interactive font sizes use
an approximate conversion from points to CSS pixels. Interactive output
remains responsive; physical dimensions are not enforced.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``p`` ``<-`` ``ggplot2``::`[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``iris``, ``ggplot2``::`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``Sepal.Length``, ``Sepal.Width``)``)`` ``+`` ``ggplot2``::`[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(``)`\
`  `[`pca_style_plot`](https://wep69.github.io/pcaLab/reference/pca_style_plot.md)`(``p``, `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"single_column"``)``)`\
`  ``g`` ``<-`` ``ggplot2``::`[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``iris``, ``ggplot2``::`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``Sepal.Length``, ``Sepal.Width``, colour ``=`` ``Species``)``)`` ``+`` ``ggplot2``::`[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(``)`\
`  `[`pca_style_plot`](https://wep69.github.io/pcaLab/reference/pca_style_plot.md)`(``g``, `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``palette ``=`` ``"grayscale"``)``, `[`levels`](https://rdrr.io/r/base/levels.html)`(``iris``$``Species``)``, ``"colour"``)`\
`}`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``p`` ``<-`` ``plotly``::`[`plot_ly`](https://rdrr.io/pkg/plotly/man/plot_ly.html)`(``iris``, x ``=`` ``~``Sepal.Length``, y ``=`` ``~``Sepal.Width``, type ``=`` ``"scatter"``, mode ``=`` ``"markers"``)`\
`  `[`pca_style_plot`](https://wep69.github.io/pcaLab/reference/pca_style_plot.md)`(``p``, `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"presentation"``)``)`\
`}`

### `pca_theme_publication()`

Publication theme used by pcaLab

\
[`pca_theme_publication`](https://wep69.github.io/pcaLab/reference/pca_theme_publication.md)`(``base_size ``=`` ``11``, base_family ``=`` ``""``)`

- **base_size:** Base font size.

- **base_family:** Font family; empty uses the graphics-device default.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``ggplot2``::`[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``iris``, ``ggplot2``::`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``Sepal.Length``, ``Sepal.Width``)``)`` ``+`\
`    ``ggplot2``::`[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(``)`` ``+`\
`    `[`pca_theme_publication`](https://wep69.github.io/pcaLab/reference/pca_theme_publication.md)`(``12``)`\
`}`

### `pca_export_plot()`

Export a publication-ready PCA figure

\
[`pca_export_plot`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)`(``plot``, ``filename``, width ``=`` ``7``, height ``=`` ``5``, dpi ``=`` ``600``)`

- **plot:** ggplot object.

- **filename:** Output file; extension determines format.

- **width:** Width in inches.

- **height:** Height in inches.

- **dpi:** Resolution for raster formats.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`  ``f`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext ``=`` ``".png"``)`\
`  `[`pca_export_plot`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)`(`[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, type ``=`` ``"scree"``)``, ``f``,`\
`                  width ``=`` ``5``, height ``=`` ``4``, dpi ``=`` ``150``)`\
`  `[`file.exists`](https://rdrr.io/r/base/files.html)`(``f``)`\
`}`

### `pca_export_figure()`

Export a scientific figure using an editorial specification

\
[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``plot``, ``filename``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  ncol ``=`` ``2L``, max_pixels ``=`` ``5e7``)`

- **plot:** A ggplot, grid grob, list of ggplots (one page), or Plotly
  widget for HTML only.

- **filename:** Destination filename with supported extension; parent
  directory must exist.

- **style:** Intended physical dimensions, raster DPI and background
  from pca_plot_style(). Does not restyle an existing plot.

- **ncol:** Number of columns for a panel list.

- **max_pixels:** Maximum requested raster pixel count, not a RAM limit.

**Returns:** A one-row export manifest, invisibly. Existing files are
rejected in ordinary serial use; concurrent writers are not supported.

Uses base graphics devices through ggplot2; SVG requires Cairo. HTML
uses htmlwidgets and Pandoc in self-contained mode; external URLs in
user widgets may still require network access. Vector containers can
contain raster layers. DPI is requested, not measured. Plotly WebGL is
not exported as vector artwork; use static projections. Stages a
temporary file in the destination directory and checks its header before
publishing.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, ncomp``=``2``)``, ``"scree"``)`\
[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``p``, `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".pdf"``)``)`\
[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``p``,``p``)``, `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".pdf"``)``, ncol``=``2``)`\
`if`` ``(`[`capabilities`](https://rdrr.io/r/base/capabilities.html)`(``"png"``)``)`` `[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``p``, `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".png"``)``, `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``dpi``=``100``)``)`\
`}`

### `pca_export_batch()`

Export a named collection of scientific figures

\
[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(``plots``, ``directory``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  ncol ``=`` ``2L``, max_pixels ``=`` ``5e7``)`

- **plots:** Uniquely named list; each name is a destination filename
  including extension, without directory components.

- **directory:** Existing destination directory.

- **style:** Shared editorial specification.

- **ncol:** Number of columns for panel lists.

- **max_pixels:** Maximum raster pixel count per output.

**Returns:** List with a per-attempt ledger, successful export manifests
and captured warnings. A failed item does not prevent subsequent items.
Existing files are rejected; concurrent writers are not supported.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, ncomp``=``2``)``, ``"scree"``)`\
`d`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``)``; `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``d``)`\
[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``"scree.pdf"``=``p``)``, ``d``)`\
[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``"panel.pdf"``=`[`list`](https://rdrr.io/r/base/list.html)`(``p``,``p``)``)``, ``d``)`\
[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``"second.pdf"``=``p``,``"third.pdf"``=``p``)``, ``d``)`\
`}`

### `pca_graphic_audit()`

Inspect a scientific figure file without rendering it

\
[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``filename``, style ``=`` ``NULL``)`

- **filename:** Path to a PDF, SVG, PNG, TIFF or HTML figure.

- **style:** Optional intended editorial specification.

**Returns:** One-row data frame with signature, file size, MD5, raster
dimensions and dimension comparison. Manual inspection is always
required.

This is a header-level check, not full decoding, font embedding, DPI,
accessibility, vector purity or offline-browser certification. Classic
TIFF only; unsupported TIFF variants fail the signature check. Pixel
comparisons allow one pixel for device rounding.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, ncomp``=``2``)``, ``"scree"``)`\
`f`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".pdf"``)``; `[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``p``,``f``)`\
[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``f``)`\
`if`` ``(`[`capabilities`](https://rdrr.io/r/base/capabilities.html)`(``"png"``)``)`` ``{`\
`s`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``dpi``=``100``)``; ``g`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".png"``)`\
[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``p``,``g``,``s``)``; `[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``g``,``s``)`\
`}`\
`h`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".html"``)``; `[`writeLines`](https://rdrr.io/r/base/writeLines.html)`(``"<html><body>Example</body></html>"``,``h``)`\
[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``h``)`\
`}`

### `pca_plot()`

Publication-ready PCA figures

\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``fit``,`\
`  type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scree"``, ``"cumulative"``, ``"scores"``, ``"loadings"``, ``"correlation_circle"``,`\
`    ``"contributions"``, ``"cos2"``, ``"biplot"``, ``"diagnostics"``, ``"bootstrap_loadings"``, ``"eigen_ci"``,`\
`    ``"inference_axes"``, ``"dimension_selection"``, ``"trajectory"``, ``"eigenfunctions"``,`\
`    ``"reconstruction"``, ``"scores3d"``)``,`\
`  dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`  component ``=`` ``1L``,`\
`  group ``=`` ``NULL``,`\
`  labels ``=`` ``FALSE``,`\
`  group_region ``=`` ``NULL``,`\
`  bootstrap ``=`` ``NULL``,`\
`  selection ``=`` ``NULL``,`\
`  inference ``=`` ``NULL``,`\
`  base_size ``=`` ``11``,`\
`  style ``=`` ``NULL`\
`)`

- **fit:** A pca_fit object.

- **type:** Figure type: scree, cumulative, scores, loadings,
  correlation_circle, contributions, cos2, biplot, diagnostics,
  bootstrap_loadings, eigen_ci, inference_axes, dimension_selection,
  trajectory, eigenfunctions, reconstruction, or scores3d.

- **dims:** Component indices used by two-dimensional figures.

- **component:** Component used by one-dimensional variable summaries.

- **group:** Optional supplementary group labels for score plots.

- **labels:** Label observations/variables where meaningful.

- **group_region:** Optional result from pca_group().

- **bootstrap:** Optional result from pca_boot() for bootstrap-based
  plots.

- **selection:** Optional result from pca_ncomp() for
  dimensionality-selection plots.

- **inference:** Optional result from pca_test() for inferential plots.

- **base_size:** Publication-theme base font size.

- **style:** Optional specification from pca_plot_style(); overrides
  base_size.

**Returns:** A ggplot object, or a Plotly object for scores3d.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`  `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, type ``=`` ``"scree"``)`\
`  `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, type ``=`` ``"scores"``, group ``=`` ``iris``$``Species``)`\
`  `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, type ``=`` ``"loadings"``, component ``=`` ``1``)`\
`  `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, type ``=`` ``"correlation_circle"``)`\
`}`

### `pca_tour()`

Explore high-dimensional data with projection tours anchored to PCA

\
[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(`\
`  ``fit``,`\
`  type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"grand"``, ``"guided"``, ``"local"``, ``"radial"``, ``"history"``)``,`\
`  dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`  group ``=`` ``NULL``,`\
`  angle ``=`` ``pi``/``8``,`\
`  variable ``=`` ``1L``,`\
`  max_frames ``=`` ``60L``,`\
`  save_history ``=`` ``FALSE``,`\
`  gif_file ``=`` ``NULL``,`\
`  ``...`\
`)`

- **fit:** A pca_fit object with explicit loadings.

- **type:** “grand”, “guided”, “local”, “radial”, or “history”.

- **dims:** Starting PCA dimensions, usually c(1,2).

- **group:** Optional point grouping for display.

- **angle:** Local-tour angular radius.

- **variable:** Variable index used by radial tour.

- **max_frames:** Maximum interactive frames.

- **save_history:** Return a saved basis history instead of animating.

- **gif_file:** Optional GIF destination; when supplied, render the
  saved tour history to a GIF.

- **…:** Additional arguments passed to tourr animation/history
  functions.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``4``)`\
`  ``# headless-safe form: save projection histories instead of animating`\
`  ``h`` ``<-`` `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(``fit``, type ``=`` ``"grand"``, max_frames ``=`` ``20``, save_history ``=`` ``TRUE``)`\
`  `[`length`](https://rdrr.io/r/base/length.html)`(``h``)`\
`  ``h`` ``<-`` `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(``fit``, type ``=`` ``"local"``, max_frames ``=`` ``20``, save_history ``=`` ``TRUE``)`\
`  `[`length`](https://rdrr.io/r/base/length.html)`(``h``)`\
`  `\
`# Interactive/optional manual example; run deliberately.`\
[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(``fit``, type ``=`` ``"guided"``)``  ``# opens an interactive animation`\
\
`}`

### `pca_tour_compare()`

Compare PCA view with local and guided tour histories

\
[`pca_tour_compare`](https://wep69.github.io/pcaLab/reference/pca_tour_compare.md)`(``fit``, dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``, max_bases ``=`` ``50L``, angle ``=`` ``pi``/``8``)`

- **fit:** A pca_fit object.

- **dims:** PCA dimensions used as the reference projection.

- **max_bases:** Number of saved bases per tour.

- **angle:** Local-tour radius.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``4``)`\
`  ``tc`` ``<-`` `[`pca_tour_compare`](https://wep69.github.io/pcaLab/reference/pca_tour_compare.md)`(``fit``, max_bases ``=`` ``10``)`\
`  `[`length`](https://rdrr.io/r/base/length.html)`(``tc``$``local``)`\
`  `[`length`](https://rdrr.io/r/base/length.html)`(``tc``$``grand``)`\
`}`

## Editorial decisions as a reproducible layer

A scientific figure has three separable components: a statistical object
containing estimates, a graphical representation specifying coordinates
and mappings, and a physical output file with dimensions and a format.
The first is scientific evidence; the second is a choice about
communication; the third is a delivery artifact. Altering the third
cannot correct an invalid estimand in the first. Conversely, a correct
estimate does not guarantee a readable figure. The pcaLab editorial
layer makes several of these decisions explicit through a local style
specification, and its export layer records a manifest. Neither layer
can certify journal acceptance or infer the intended audience
automatically.

A single-column figure may be printed at 85 mm width, whereas a
double-column figure may occupy 180 mm. These are convenient defaults,
not universal journal requirements. Determine the actual target
dimensions from the journal instructions before selecting an export
profile. For a manuscript with several panels, the panel labels and the
smallest axis labels must be readable at the final printed width.
Reducing a double-column figure to single-column size after producing it
reduces the physical size of the labels, symbols and lines. A graph that
is excellent on a large monitor may therefore be unreadable on paper.
The appropriate approach is to design at the target physical size from
the start and inspect a final-size proof.

The
[`pca_plot_style()`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)
object stores a preset, a physical width and height, a base font size,
palette, legend position and requested resolution. These values are
explicit inputs, not global options that invisibly affect the rest of a
session. The constructor computes inches and expected raster dimensions.
The exporter does not apply the style to a previously constructed graph:
construct or restyle the graph using the intended style, then export
with the same specification. This protects against a common mistake in
which a manifest describes a font size different from the actual plot.
The manifest can only report what was requested, so inspect the rendered
result to confirm font and size.

### From millimeters to pixels

For a raster device, the expected pixel width is
$`\operatorname{round}(w_{mm}d/25.4)`$ and the expected height is
$`\operatorname{round}(h_{mm}d/25.4)`$, where $`d`$ is requested dots
per inch. The rounding rule can differ by one pixel between devices. The
current audit accepts a one-pixel difference in each dimension. This
tolerance concerns device rasterization and is unrelated to statistical
numerical tolerance. For vector outputs, coordinates and paths are not
governed by the raster resolution, although embedded raster layers may
still have a finite resolution.

![Figure R10-37.1. Physical width determines raster
dimensions.](figuresR10/R10_37_1.svg)

Figure R10-37.1. Physical width determines raster dimensions.

*Figure R10-37.1. Physical width determines raster dimensions.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `export_dimensions.csv` in the
R10 validation data folder.*

The independent calculations give 4252 by 2835 pixels for the 180 by 120
mm double-column preset at 600 dpi. This corresponds to 12,054,420
pixels. A hypothetical uncompressed four-channel, eight-bit buffer would
require about 45.98 MiB; this is not the file size and not a measurement
of peak memory. PNG compression, TIFF compression, device buffers,
antialiasing, intermediate plot objects and temporary files contribute
differently to disk and memory requirements. A program may allocate
multiple buffers while rendering a single image. An exported PDF can be
smaller or larger depending on the complexity of paths and embedded
images. The size alone cannot establish the scientific quality of a
figure.

![Figure R10-37.2. Pixel buffer size grows quadratically with
dpi.](figuresR10/R10_37_2.svg)

Figure R10-37.2. Pixel buffer size grows quadratically with dpi.

*Figure R10-37.2. Pixel buffer size grows quadratically with dpi.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `export_dimensions.csv` in the
R10 validation data folder.*

Doubling resolution approximately doubles each raster dimension and
quadruples pixel count. At 1200 dpi, the same double-column size
requests 8504 by 5669 pixels, or about 48.2 million pixels, which is
just under the default 50 million pixel guard. A presentation canvas of
254 by 142.875 mm at the same resolution would request 81 million pixels
and exceed that guard. A rejection in that case is not a failure of PCA.
It is an intentional bound on a potentially expensive export. Adjust the
resolution or dimensions to meet the actual journal requirement rather
than simply raising the guard without considering resources. If an
output needs vector text and lines, a vector-capable format may be a
better choice.

### Statistical visual semantics survive a change in medium

Changing colors should not change the correspondence between treatment
labels and point coordinates. Use a complete and ordered category
universe when constructing related figures. If T3 is absent from a
subset, its assigned color should remain reserved so T4 does not inherit
it in the new panel. A single shared legend is suitable only if all
panels use the same mappings. Compare the category labels, colors,
symbols and line types explicitly. When a plot represents means and
repetitions together, their different roles deserve distinct symbols
even if both use the treatment color. A visually striking palette that
hides these roles is a poorer scientific figure than a simple monochrome
design that retains them.

![Figure R10-37.3. Redundant group encoding survives
grayscale.](figuresR10/R10_37_3.svg)

Figure R10-37.3. Redundant group encoding survives grayscale.

*Figure R10-37.3. Redundant group encoding survives grayscale.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `scores.csv` in the R10
validation data folder.*

The independent figure demonstrates redundant categorical encoding with
distinct symbols and colors, then a grayscale version of the same
coordinates. It is not a formal accessibility certification. Some
symbols are difficult to distinguish when markers are very small, and
colors with high apparent contrast on a monitor may become similar in
print. For many categories, facets, labels or separate panels are often
more effective than a long list of colors. Use the publication palette
as a starting point, check the final physical size and inspect a
grayscale proof. Do not assume that the accessibility label in an API
guarantees universal visibility.

In addition, the geometry of a PCA or clustering display is part of its
scientific semantics. Equal axis units are essential for distance and
angular interpretations. A flexible layout can stretch the vertical
direction and make a cluster look elongated, or compress a separation
and make it look negligible. A covariance ellipse on axes with unequal
physical units may become visually misleading even when its underlying
coordinates are correct. A correlation circle should look circular if
the figure has equal units. These are reasons to inspect the actual
drawing instead of relying exclusively on a successful export manifest.

![Figure R10-37.4. Axis scaling can change apparent cluster
shape.](figuresR10/R10_37_4.svg)

Figure R10-37.4. Axis scaling can change apparent cluster shape.

*Figure R10-37.4. Axis scaling can change apparent cluster shape.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `scores.csv` in the R10
validation data folder.*

The two independent panels use identical score coordinates and limits.
Only the plot aspect changes. The apparent shape differs because the
physical length per data unit differs. The difference is a property of
the graphic, not a difference in fitted covariance or group separation.
A scientist can legitimately use unequal units for a nongeometric trend
plot, where reading values rather than distances is the aim. However, a
biplot or a score plot used to support a distance-based interpretation
should retain the appropriate aspect, or clearly state why it does not.

## Case A. A single-column experimental score figure

**Question.** A crop scientist plans to submit an individual-plot PCA
with five treatment labels. The journal layout permits a narrow figure
and the author must deliver a vector file plus a high-resolution raster
copy. The analysis is already fitted; the purpose of this case is to
produce and audit two formats from the same graphical object. The
experimental data are the constructed teaching laboratory, which
deliberately include four traits on different scales. They are not
actual field observations.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``standardize``=``TRUE``)`\
`f`` ``<-`` ``a``$``individual`\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"single_column"``,legend_position``=``"bottom"``)`\
`style``$``pixels``; ``style``$``width_mm``; ``style``$``height_mm`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f``,``"scores"``,style``=``style``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``p``)`\
`  ``out`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"pcalab_R10_single_"``)``; `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``out``)`\
`  ``files`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``"scores.pdf"``=``p``,``"scores.png"``=``p``)`\
`  ``result`` ``<-`` `[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(``files``,``out``,style``=``style``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``result``$``ledger``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``result``$``manifest``)`\
`}`

The two files should represent the same observations, coordinates and
mappings. The vector file should be inspected at high magnification for
labels and line breaks. The PNG should be decoded in an image viewer and
checked at its intended size. The expected dimensions for the preset at
600 dpi are approximately 2008 by 1535 pixels. If the actual decoded
image differs by more than one pixel per side, investigate the device or
conversion path. If the manifest is correct but the figure is
unreadable, revise the graphical layout, not the PCA. Consider placing
treatment labels in a separate legend or using a compact label key
rather than overlaying them all on a small panel. Do not shrink the font
until the figure technically fits but loses legibility.

The base font size is nominal, and actual glyph dimensions depend on the
typeface. One typographic point is approximately $`25.4/72`$ millimeters
in the common digital point convention. A nine-point base size
corresponds nominally to 3.175 mm; glyph height is not necessarily 3.175
mm. If a PDF is resized to 70% of its original physical width, the
nominal text size is also scaled to 70%, unless text is separately
replaced in the layout software. A manuscript proof should therefore use
the intended physical dimensions. An accurate manifest at the original
dimensions cannot guarantee legibility after later resizing.

![Figure R10-37.5. Point size is a physical specification, not a
legibility guarantee.](figuresR10/R10_37_5.svg)

Figure R10-37.5. Point size is a physical specification, not a
legibility guarantee.

*Figure R10-37.5. Point size is a physical specification, not a
legibility guarantee. Independent Python reference or reanalysis of
stored 09A independent evidence, not evaluated R output. Source:
`font_units.csv` in the R10 validation data folder.*

For repeated export, retain the original plot specification alongside
the final file. A hash of the file helps detect accidental substitution.
It does not guarantee that the file contains the correct data or is
visually adequate. The package uses MD5 as a file-identity check; for
archival inventories, consider adding SHA-256 outside the package as a
separate provenance record. Treat checksums as tools for matching bytes,
not as evidence for statistical validity. Two files generated on
different systems may differ in metadata or font embedding while
retaining equivalent graphics. Compare the content and the coordinates,
not only the hash, when assessing cross-platform reproducibility.

### A checklist for physical proofing

Open the actual output rather than relying on the R plot window. Confirm
the axis labels, variance percentages, group legend, plot caption and
point roles. Check that the units and labels match the data dictionary.
Look at the smallest text at the intended size. Confirm that no labels
or confidence intervals are clipped at the margins. View the color and
monochrome versions. Check whether any point symbols become
indistinguishable in dense regions. Verify that the axis limits do not
suppress observations or errors silently. If a display omits labels to
reduce clutter, retain the keyed coordinate table to permit inspection.
The final manuscript caption should communicate the analysis level and
uncertainty source; it should not assume the reader has opened the
supplementary files.

## Case B. A composite figure and batch-export failures

**Question.** An analyst wants a double-column figure with several
orthogonal PCA views and a second set of files for a supplement. The
exporter accepts a list of ggplots for a single-page panel. This is
useful when the researcher has stored a three-dimensional representation
and wishes to give readers its static projections. The panel layout
should not create independent fits or rescale the statistical axes to
fit the page.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``standardize``=``TRUE``)``$``individual`\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``,legend_position``=``"bottom"``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``d`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,dims``=``1``:``3``)`\
`  ``panels`` ``<-`` `[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``d``,style``=``style``)`\
`  ``out`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"pcalab_R10_panels_"``)``; `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``out``)`\
`  ``export1`` ``<-`` `[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``"orthogonal.pdf"``=``panels``,`\
`                                   ``"axis13.png"``=``panels``$``axis1_axis3``)``,`\
`                             ``out``,``style``,ncol``=``2L``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``export1``$``ledger``)`\
`  ``# Intentional collision followed by a new valid destination.`\
`  ``export2`` ``<-`` `[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``"orthogonal.pdf"``=``panels``,`\
`                                   ``"axis23.pdf"``=``panels``$``axis2_axis3``)``,`\
`                             ``out``,``style``,ncol``=``2L``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``export2``$``ledger``)`\
`}`

The second batch is deliberately constructed to test failure handling.
If the first PDF was successfully exported, the repeated destination
must be rejected. The subsequent new file should still be attempted. The
actual status depends on local devices and dependencies, so inspect the
ledger instead of claiming these outcomes before execution. Preserve
failed item names, messages and warnings. An empty or missing figure is
not equivalent to a successful export simply because other files in the
same batch exist. A report should say how many of the requested
artifacts were successfully produced and what remains unresolved.

For a journal requiring a TIFF version, use a destination with the
supported extension and a suitable style, and verify that the local R
installation supports the TIFF device. The exporter uses LZW compression
for TIFF. A vector PDF and an SVG are different containers, and Cairo
support is required for the SVG path. Optional device support must be
checked in the actual R environment. Do not convert a low-resolution
screenshot to a higher dpi file and claim that additional detail was
created. Resampling can add pixels without recovering lost information.
Export directly from the stored graph or approved coordinate source at
the desired physical dimensions.

### Local style adjustments are not data transformations

The style layer can apply a local ggplot theme and, if explicitly
requested, discrete categories. It does not estimate PCA. Avoid
overwriting continuous color scales with a categorical palette when the
color represents a numeric uncertainty quantity. A gradient for a
bootstrap frequency has a different meaning from a group color palette.
If a plot already contains a scientific mapping, verify that restyling
preserves it. For example, a heatmap of coassociation probabilities uses
a bounded continuous scale; replacing it with cluster colors would
destroy the interpretation of the values. Similarly, a diverging color
scale is appropriate for signed loadings when zero is meaningful, while
a sequential scale is appropriate for nonnegative contributions.

The Plotly style path modifies layout but does not recolor existing
traces or impose physical dimensions. If a Plotly view is intended to
match a static publication figure, build both from the same coordinate
object and intentionally use matching categorical mappings. Browser zoom
and viewport width can change the widget appearance without changing the
stored dimensions of a static export. A self-contained HTML file is
designed for interactive exploration, not for journal vector artwork.
Keep the static companion, and describe any visual differences as
presentation choices rather than different models.

## Case C. Offline HTML, large output and publication audit

**Question.** A journal supplement accepts an interactive HTML display
in addition to the static manuscript figure. The data are the same
constructed teaching scores used in Case B. The analyst must test that
the HTML opens offline, and must record what information it embeds. The
interactive supplement should not replace a readable static figure;
readers may have disabled scripts, lack a compatible graphics context,
or use a device with limited memory.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``)``$``individual`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``,quietly``=``TRUE``)`` ``&&`\
`    `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"htmlwidgets"``,quietly``=``TRUE``)`` ``&&`\
`    `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rmarkdown"``,quietly``=``TRUE``)`` ``&&`\
`    ``rmarkdown``::`[`pandoc_available`](https://pkgs.rstudio.com/rmarkdown/reference/pandoc_available.html)`(``)``)`` ``{`\
`  ``w`` ``<-`` `[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``f``,aspect``=``"data"``)`\
`  ``path`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".html"``)`\
`  ``a`` ``<-`` `[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``w``,``path``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``a``)`\
`  ``# Manually open path with network disabled and check all trace controls.`\
`}`

The manifest indicates the requested format and whether the file header
matches the expected type. It cannot establish that the browser can
execute the widget or that all resources are embedded. A user-supplied
external URL can still require a network connection. Test offline and
check the browser console if the widget fails. Inspect identifiers
embedded in HTML. This is particularly important when research plot IDs
can reveal geographical location, ownership or confidential germplasm.
Use an approved release dataset and regenerate the output; hiding labels
is not an anonymization step.

For a large raster request, compute the pixel count before opening a
graphics device. The style object gives a clear way to predict that
burden. The following deliberate example tests the guard without trying
to consume excessive memory. It requests the double-column dimensions at
1200 dpi but sets a smaller limit. If the local dependencies exist, the
exporter should reject the request before writing a final output. Do not
increase the guard until the scientific purpose, physical dimensions and
resource costs are understood.

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``,dpi``=``1200``)`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`prod`](https://rdrr.io/r/base/prod.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``style``$``pixels``)``)``>``1e7``)`\
`  ``p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f``,``"scores"``,style``=``style``)`\
`  ``destination`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".png"``)`\
`  ``attempted`` ``<-`` `[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``p``,``destination``,``style``,max_pixels``=``1e7``)``,silent``=``TRUE``)`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``attempted``,``"try-error"``)``,``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``destination``)``)`\
`}`

Use
[`pca_graphic_audit()`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)
for an existing file. For raster formats, compare the decoded width and
height from the header with the expected dimensions. For a vector
format, there is no corresponding raster dimension test; the audit
returns missing dimensions rather than inventing a pixel count. The file
should be examined with an appropriate reader. A signature check is not
a complete structural parser; it does not guarantee that a truncated
image can be decoded to its final row or that a PDF contains all pages.
It cannot assess font embedding, clipping, accessibility or the
scientific accuracy of the displayed data. Treat the audit as a
preliminary automated check followed by visual review and the
coordinate-level evidence.

## Five solved exercises

**Exercise 1.** Compute the requested dimensions for an 85 by 65 mm PNG
at 600 dpi. How would the pixel count change at 1200 dpi?

**Solution.** The dimensions are
$`\operatorname{round}(85\times600/25.4)=2008`$ and
$`\operatorname{round}(65\times600/25.4)=1535`$. The pixel count is
3,082,280. At 1200 dpi the expected dimensions are 4016 by 3071, or
12,333,136 pixels. The ratio is close to four, with small rounding
differences. These are requested dimensions, not measured peak RAM. The
figure’s physical size remains 85 by 65 mm.

**Exercise 2.** A 180 by 120 mm figure is exported with nominal 11-point
text, then placed at 90 mm width in a manuscript. Assuming uniform
scaling, what is its nominal effective text size?

**Solution.** The linear scale factor is $`90/180=0.5`$. The nominal
effective size becomes 5.5 points. Even if the original artwork was
readable, the reduced text may not be. Design a single-column version at
the actual target size with a suitable font size. Do not merely rely on
the original manifest. The appropriate layout may have fewer panels or a
different legend arrangement.

**Exercise 3.** A raster export has a correct header and requested
dimensions. A colleague asserts that all labels are readable and that
the figure is accessible. Is the inference valid?

**Solution.** No. The automated header and dimension checks establish
only a limited property of the file. Open the complete image, inspect
the labels at publication size, compare color and grayscale versions,
and check the correspondence between legend and data. A color-vision
simulation may be useful but does not certify readability for every
reader. Include redundant encodings when possible and retain the data
table.

**Exercise 4.** Three export requests are made; one PDF already exists,
one new PNG is accepted, and an SVG fails because Cairo is unavailable.
How should the result be recorded?

**Solution.** Record three attempts, one successful new file, and two
failures with different reasons. Do not delete or overwrite the existing
PDF to force a success. Preserve it as previous evidence and choose a
new path if a replacement is necessary. For the SVG, install or use an
appropriate device in a controlled environment, or provide an accepted
alternative format. A batch ledger should preserve the distinction;
there is no reason to describe the full batch as validated.

**Exercise 5.** The author has a color plot of five treatment clusters.
T3 is absent in a second panel, and the automatic palette assigns T4 the
original T3 color. What correction is scientifically important?

**Solution.** Define the category universe once and maintain the mapping
across panels, including absent categories when needed. Add direct
labels or distinct point symbols. A reader must not infer that the same
color indicates a different treatment in a related panel. This
correction changes presentation only; the cluster assignments and score
geometry must remain unchanged. If color instead encodes membership
strength, preserve the numeric scale and its legend rather than applying
this categorical solution.

## Export dossier for the manuscript

A complete publication dossier should contain the intended figure
number, analytical source object, variable and observation identifiers,
analysis level, plotted components, plotted uncertainty quantity, point
or line encodings, units, target width and height, file format,
requested dpi for raster, actual raster dimensions when measured,
package version, device, output checksum and review status. Where the
figure is generated from a stored bootstrap or cluster object, retain
its attempt ledger and denominators. For a multi-panel figure, document
the source for every panel rather than describing them collectively as a
single estimate. Use portable filenames and avoid concurrent writers to
the same destination. The current exporter stages an output before
renaming it, but it does not provide a transaction across several files
or protect against every concurrent modification.

The reviewer should confirm that all data points, uncertainty marks and
labels correspond to the intended result. If the caption claims an
interval, check the interval type, confidence level and eligibility
rule. If the figure uses a subset of observations, disclose the subset
and keep the full analysis intact. If it uses a representative profile,
distinguish arithmetic, weighted and adjusted means. A well-documented
figure can be modified for a new journal without rerunning the
statistical procedure. The new output receives its own file manifest and
review record.

The independent graphics in this chapter were generated outside R, from
deterministic scores and exact physical conversions. They test
particular visual and algebraic ideas, not the installed R devices. A
native runtime audit still requires local installation, the existing
gallery script, the additional R10 smoke script, and visual inspection
of exported figures. Keep the resulting logs with the package version
rather than treating a successful Python illustration as evidence that
all output formats work in R.

## Advanced editorial laboratory: traceability from a figure to its scientific source

### Design a figure family before choosing a file format

A paper on multivariate treatment responses often needs more than one
figure: a scree diagram, a score plot of individual observations, a
profile comparison, a contribution panel, and possibly a clustering
stability diagram. These graphics should share a visual language where
appropriate, but they do not all have the same scientific mapping. The
scree plot uses an ordered quantitative horizontal axis and a variance
fraction or eigenvalue on the vertical axis. A score plot uses
coordinates in a particular fitted geometry. The contribution panel uses
nonnegative percentages, whereas signed loadings can be positive or
negative. A stability heatmap uses a bounded measure whose
interpretation depends on its denominator. Applying an identical
categorical palette and axis format to every figure would not improve
consistency; it could obscure these different quantities.

A useful editorial plan identifies the scientific question of every
panel before setting dimensions. If a contribution panel is meant to
explain the formation of PC1, the reference line for mean contribution
is a function of the number of active variables and should not be
described as a significance threshold. If it displays bootstrap
intervals, specify which attempts were eligible and whether the
intervals are conditional. If a variable-selection panel shows
Ovalles-Collins cutoffs, the vertical axis and the threshold must be in
the same units. For a clustering display, identify noise separately and
record whether the displayed geometry is the actual clustering input or
a projection of it. The corresponding manuscript captions should
preserve these distinctions even when the figures are placed together.

Use the style constructor to define common physical defaults for the
manuscript. For a multi-panel figure, reserve room for panel labels and
a legend. Consider whether a shared legend is scientifically valid: if
two panels use different encodings, combining them under one legend can
imply a correspondence that does not exist. An apparently consistent
design that maps the same color to treatment in one panel and bootstrap
frequency in another may be confusing. The solution is to use
distinguishable scales and explicit legends, not simply to suppress the
legend. Review the combined page at final size before creating
alternative formats.

### Test the category contract across subsets

Consider two related score plots, one containing all five treatments and
one containing a deliberately selected subset for a descriptive
comparison. The subset must not be used to estimate a new PCA unless
that is the stated scientific intent. Maintain a frozen geometry and
stable category mapping. The function
[`pca_plot_palette()`](https://wep69.github.io/pcaLab/reference/pca_plot_palette.md)
can be used to inspect the category colors as a named vector. When a
plot already uses a meaningful continuous scale, do not pass discrete
categories to the restyling function. For a new categorical plot, use
the complete universe explicitly. The actual graph should be inspected
to ensure that labels, shapes and colors are compatible with the stored
categories.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`lev`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"T"``,``1``:``5``)`\
`map`` ``<-`` `[`pca_plot_palette`](https://wep69.github.io/pcaLab/reference/pca_plot_palette.md)`(``lev``,palette``=``"accessible"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``map``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``lev`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`names`](https://rdrr.io/r/base/names.html)`(``map``)``)``,``!`[`anyDuplicated`](https://rdrr.io/r/base/duplicated.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``map``)``)``)`\
`subset_levels`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"T1"``,``"T4"``,``"T5"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``map``[``subset_levels``]``)`

The output from the subset operation preserves the original mapping
because the names index the complete palette. A fresh palette assigned
only to the three observed labels may not produce the same assignments.
Treat the named mapping as part of the figure specification and store
it. A scientifically meaningful reason for changing a palette, such as a
journal requesting grayscale, should lead to a documented alternative
mapping rather than a silent overwrite. A grayscale palette alone may
still fail to distinguish adjacent categories; combine shape, labels or
faceting when appropriate.

When figures are generated from different experimental levels, a group
label may refer to a different point role. A treatment mean is not the
same data object as a plot observation of that treatment. A shared
treatment color can help relate them, but the legend should also
communicate roles. The same principle applies to supplementary variables
in a biplot and to uncertainty regions. An ellipse representing
dispersion of the observations is not a confidence region for the mean.
The distinction should be preserved by line type or a clear caption, not
merely a color choice.

### Calculate a reviewable physical export budget

For a manuscript with twelve double-column raster figures at 600 dpi,
the requested pixel buffer for each figure is approximately 46 MiB under
a simple four-channel eight-bit calculation. If rendered sequentially,
this does not imply that 552 MiB must be simultaneously allocated. If
rendered in parallel, more than one figure may be resident at a time,
and device and language overhead add to the buffers. The output file may
be far smaller due to compression. A scientific software benchmark
should measure actual peak resident memory rather than multiplying this
illustrative estimate by the number of figures. Nevertheless, the
estimate is a useful planning tool for deciding whether to export
sequentially on a modest laptop.

\
`styles`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``single``=`[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"single_column"``)``,`\
`               double``=`[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``)``,`\
`               slides``=`[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"presentation"``)``)`\
`budget`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``,`[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``styles``)``,``function``(``nm``)`` ``{`\
`  ``z`` ``<-`` ``styles``[[``nm``]``]``; ``pixels`` ``<-`` `[`prod`](https://rdrr.io/r/base/prod.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``z``$``pixels``)``)`\
`  `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``preset``=``nm``,width``=``z``$``pixels``[``1``]``,height``=``z``$``pixels``[``2``]``,`\
`             pixels``=``pixels``,RGBA_MiB``=``4``*``pixels``/``2``^``20``)`\
`}``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``budget``)`

The physical dimensions and expected raster dimensions are explicit,
making it possible to identify an accidental oversized request before
rendering. The presentation preset is designed for a wider display and
uses a different default dpi. Do not assume that a presentation file is
automatically higher quality than a publication file; they are optimized
for different media. A slide may use larger labels and less dense
annotation because it is viewed from a distance. A manuscript may need
finer details and a more complete caption because the reader can study
it at leisure. An interactive HTML supplement can include hover details
that would overcrowd a static page, but those details must not be the
only place where essential scientific results are reported.

### Review files, not just their manifests

An export audit should include at least two independent views of the
result: the metadata and the visual content. For a PNG, verify that the
signature and dimensions are correct and then open the complete image.
For a TIFF, check the expected compression and the ability of the target
submission system or image viewer to decode it. For an SVG, inspect
whether the text and shapes remain legible in the software that will
actually open it. Some viewers may substitute fonts, which can alter
text widths and clipping. For a PDF, check pages, font representation
and embedded raster objects. An exported vector-capable file is not
necessarily composed exclusively of vector paths. In every case, compare
visible quantities with the original scientific data or a documented
coordinate table.

When comparing figures produced on different platforms, use the same
input object and style, and record the device and font configuration.
Byte equality is not an appropriate universal criterion because
timestamps, metadata and renderer internals can differ. Compare the
logical figure content and scientific mappings first. For a raster
device, dimensions and a careful visual comparison are useful secondary
checks. If a journal has strict requirements for embedded fonts or image
resolution, verify those with suitable external tooling. The pcaLab
header audit does not inspect every font or estimate the effective
resolution of each embedded raster layer. Report these additional checks
separately instead of implying that the manifest performs them.

A useful local regression test is to export a small gallery of
deterministic plots and retain both the manifest and the diagnostic
outputs. Re-run it after a package upgrade, checking for meaningful
changes in plotted values, roles, labels and dimensions. A change in
default colors may be expected if it was documented in the release
notes. A change in treatment identities, plotted estimates or
uncertainty denominators is a different matter and requires scientific
investigation. If only the typography changes, revise the editorial
specification as necessary without modifying the underlying estimates.
This separation helps maintain a stable scientific API while allowing
improvements to presentation.

## Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v08-tours-publication-reporting` and the
integrated tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

## References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).
