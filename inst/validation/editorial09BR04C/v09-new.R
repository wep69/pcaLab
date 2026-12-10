# R04C new recipes only. Requires installed pcaLab.
library(pcaLab)
root <- system.file("validation", "editorial09BR01", package="pcaLab")
stopifnot(nzchar(root))
registry <- read.csv(file.path(root,"dataset_registry.csv"), stringsAsFactors=FALSE)
get_case <- function(id) {
  r <- registry[registry$dataset==id,,drop=FALSE]
  stopifnot(nrow(r)==1L)
  d <- read.csv(file.path(root,"datasets",r$file),stringsAsFactors=FALSE)
  vars <- strsplit(r$response_columns,";",fixed=TRUE)[[1L]]
  list(data=d, x=as.matrix(d[,vars,drop=FALSE]), registry=r)
}

# r04c-split-unit, eval=FALSE
g <- get_case("G06")
set.seed(123)
rows <- sample(seq_len(nrow(g$data)),12)
row_overlap <- intersect(g$data$plot[rows],g$data$plot[-rows])
plots <- sample(unique(g$data$plot),3)
idx <- which(g$data$plot %in% plots)
stopifnot(length(intersect(g$data$plot[idx],g$data$plot[-idx]))==0)
print(list(row_overlap=row_overlap,plot_holdout_rows=length(idx),
           training_treatments=table(g$data$trt[-idx]),
           evaluation_treatments=table(g$data$trt[idx])))
