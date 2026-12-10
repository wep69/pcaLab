# Run after installing the cumulative pcaLab source and dependencies.
args <- commandArgs(trailingOnly = TRUE)
root <- system.file('validation', 'editorial09BR01', package='pcaLab')
stopifnot(nzchar(root))
library(pcaLab)
r <- read.csv(file.path(root, 'dataset_registry.csv'), stringsAsFactors=FALSE)
get_x <- function(id) {
  a <- r[r$dataset == id, , drop=FALSE]
  stopifnot(nrow(a)==1L)
  d <- read.csv(file.path(root,'datasets',a$file), stringsAsFactors=FALSE)
  d[,strsplit(a$response_columns,';',fixed=TRUE)[[1L]],drop=FALSE]
}
x <- get_x('G07')
expected <- c(2.7534704399746457,1.6147615470315309,0.4996539492249337,0.07476734807103654,0.057346715697854066)
stopifnot(max(abs(prcomp(x,center=TRUE,scale.=TRUE)$sdev^2-expected)) < 1e-8)
f <- pca_fit(x,center=TRUE,scale=TRUE,ncomp=5)
stopifnot(max(abs(f$eigenvalues-expected)) < 1e-8)
recipe <- system.file('validation','editorial09BR02','integrated_workflow.R',package='pcaLab')
stopifnot(nzchar(recipe)); invisible(parse(file=recipe))
message('G07 reference and recipe parsing passed. Full recipe execution is separate.')
if ('--full' %in% args) source(recipe, local=new.env(parent=globalenv()))
