# Run after installing the cumulative source on local R.
root <- system.file("validation", "editorial09BR01", package="pcaLab")
stopifnot(nzchar(root))
reg <- read.csv(file.path(root,"dataset_registry.csv"), stringsAsFactors=FALSE)
stopifnot(nrow(reg)==12L, !anyDuplicated(reg$dataset))
for(i in seq_len(nrow(reg))) {
  z <- read.csv(file.path(root,"datasets",reg$file[i]), check.names=FALSE)
  v <- strsplit(reg$response_columns[i],";",fixed=TRUE)[[1]]
  stopifnot(nrow(z)==reg$rows[i], length(v)==reg$responses[i], !anyDuplicated(z$observation_id), all(is.finite(as.matrix(z[v]))))
  m <- z[setdiff(names(z),v)]
  d <- pcaLab::pca_data(z[v], observation_id=z$observation_id, metadata=m)
  pcaLab::pca_validate_data(d)
  message(reg$dataset[i],": data contract validated")
}
# Metadata validation is not a certification of the randomization or resampling scheme.
