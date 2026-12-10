# 11. Publication export and reporting

Export figures at physical dimensions and retain the numerical provenance.

## 01  Editorial settings

Define output size in mm, base typography, palette, legend and dpi. For raster images, pixels = mm/25.4 × dpi. Resolution does not improve statistical accuracy. Vector PDF/SVG preserves scalable geometry where supported.

```r
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
s <- pca_plot_style("single_column", dpi=300)
if (requireNamespace("ggplot2",quietly=TRUE)) {
  p <- pca_plot(f,"scree")
  path <- tempfile(fileext=".pdf")
  pca_export_figure(p,path,style=s)
  pca_graphic_audit(path,style=s)
}
```

## 02  Audit the export

Use unique file destinations. Check physical dimensions, resolution, readable text and colors; an audit of file headers does not replace visual inspection. Archive figure inputs and scripts.

## 03  Reproducible reports

Generate reports from existing estimates, not a fresh stochastic fit. Store settings, package version, random seed and data identity. Observation-level tables can disclose data; enable them deliberately.

```r
r <- pca_report_data(f, profile="scientific")
pca_report_render(r, tempfile(fileext=".md"),
  figures=FALSE)
if (requireNamespace("rmarkdown",quietly=TRUE) &&
    rmarkdown::pandoc_available()) {
  pca_report_render(r,tempfile(fileext=".html"),
    figures=FALSE)
}
```

## 04  Evidence and limitations

Distinguish independent numerical checks, native unit tests, benchmark accuracy, inference calibration and performance. Keep failed or unavailable cases in the ledger. HTML interactivity, DOCX/PDF generation and optional engines need local checks.

**Read next:** v08, v37, v39. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
