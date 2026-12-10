# Run from an isolated Windows working directory with the exact candidate installed.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9025")
library(pcaLab)
root <- system.file("validation", "editorial09BR02", package = "pcaLab")
stopifnot(nzchar(root))
recipe <- file.path(root, "integrated_workflow.R")
stopifnot(file.exists(recipe)); invisible(parse(file = recipe))
registry <- system.file("validation", "editorial09BR01", package = "pcaLab")
r <- read.csv(file.path(registry,"dataset_registry.csv"), stringsAsFactors=FALSE)
a <- r[r$dataset=="G07",,drop=FALSE]
stopifnot(nrow(a)==1L)
d <- read.csv(file.path(registry,"datasets",a$file))
x <- d[,strsplit(a$response_columns,";",fixed=TRUE)[[1L]],drop=FALSE]
expected <- c(2.7534704399746457,1.6147615470315309,0.4996539492249337,0.07476734807103654,0.057346715697854066)
stopifnot(max(abs(prcomp(x,center=TRUE,scale.=TRUE)$sdev^2-expected)) < 1e-8)
f <- pca_fit(x, center=TRUE, scale=TRUE, ncomp=5)
stopifnot(max(abs(f$eigenvalues-expected)) < 1e-8)
message("G07 spectral checks and parsing passed. Full recipe execution is separate.")
if ("--full" %in% args) {
  message("Full recipe: inspect dependencies, graphics devices, output destinations and warnings first.")
  source(recipe, local=new.env(parent=globalenv()))
}
print(sessionInfo())
