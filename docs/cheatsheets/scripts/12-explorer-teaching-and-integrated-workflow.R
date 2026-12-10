# pcaLab 0.8.0.9022 | 09E.3
# Explorer, teaching and integrated workflow
# Illustrative code; not executed in R in this environment.

# 01  Prepare a scientific workflow
library(pcaLab)
e <- pca_explorer_analyze(iris,list(
  variables=names(iris)[1:4],cluster="kmeans"))
r <- pca_report_data(e,title="Iris analysis")
pca_report_render(r,tempfile(fileext=".md"),
  figures=FALSE)

# 02  Teach using contrasts
a <- pca_teach_lab_data("mixed_units",
  standardize=FALSE,rank=2)
a$scaling
b <- pca_teach_lab_data("outlier",cutoff=.65,k=4)
b$reconstruction$rows

# 03  Launch or construct apps
if (requireNamespace("shiny",quietly=TRUE) &&
    requireNamespace("ggplot2",quietly=TRUE)) {
  app <- pca_explorer_app(run=FALSE)
  lab <- pca_teach_lab_app(run=FALSE)
  stopifnot(inherits(app,"shiny.appobj"),
            inherits(lab,"shiny.appobj"))
}
