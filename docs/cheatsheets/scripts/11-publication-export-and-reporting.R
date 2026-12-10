# pcaLab 0.8.0.9022 | 09E.3
# Publication export and reporting
# Illustrative code; not executed in R in this environment.

# 01  Editorial settings
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
s <- pca_plot_style("single_column", dpi=300)
if (requireNamespace("ggplot2",quietly=TRUE)) {
  p <- pca_plot(f,"scree")
  path <- tempfile(fileext=".pdf")
  pca_export_figure(p,path,style=s)
  pca_graphic_audit(path,style=s)
}

# 03  Reproducible reports
r <- pca_report_data(f, profile="scientific")
pca_report_render(r, tempfile(fileext=".md"),
  figures=FALSE)
if (requireNamespace("rmarkdown",quietly=TRUE) &&
    rmarkdown::pandoc_available()) {
  pca_report_render(r,tempfile(fileext=".html"),
    figures=FALSE)
}
