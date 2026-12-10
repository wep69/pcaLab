# 12. Explorer, teaching and integrated workflow

Use the same public API for interactive and scripted analyses.

## 01  Prepare a scientific workflow

Import complete finite numeric responses, preserve metadata, choose the analysis unit and diagnose preprocessing. Explorer accepts a data frame and settings list. Start small, then reproduce with a scripted workflow.

```r
library(pcaLab)
e <- pca_explorer_analyze(iris,list(
  variables=names(iris)[1:4],cluster="kmeans"))
r <- pca_report_data(e,title="Iris analysis")
pca_report_render(r,tempfile(fileext=".md"),
  figures=FALSE)
```

## 02  Teach using contrasts

Vary one element at a time: scaling, angle, rank, cutoff or outliers. Ask students to predict the change before revealing the result. Synthetic scenarios illustrate concepts, not empirical crop conclusions.

```r
a <- pca_teach_lab_data("mixed_units",
  standardize=FALSE,rank=2)
a$scaling
b <- pca_teach_lab_data("outlier",cutoff=.65,k=4)
b$reconstruction$rows
```

## 03  Launch or construct apps

Use run=FALSE for noninteractive smoke checks; interactive launch needs local Shiny and compatible dependencies. Keep data and settings under local control.

```r
if (requireNamespace("shiny",quietly=TRUE) &&
    requireNamespace("ggplot2",quietly=TRUE)) {
  app <- pca_explorer_app(run=FALSE)
  lab <- pca_teach_lab_app(run=FALSE)
  stopifnot(inherits(app,"shiny.appobj"),
            inherits(lab,"shiny.appobj"))
}
```

## 04  End-to-end checklist

1. Define question and units. 2. Audit inputs and design. 3. Fit and select axes. 4. Inspect diagnostics. 5. Evaluate contributions and clustering. 6. Resample compatible units. 7. Export figures and report. 8. Archive scripts, seeds and failures. Compare methods using the same target, not just attractive plots.

**Read next:** v00, v10, v38, v39. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
