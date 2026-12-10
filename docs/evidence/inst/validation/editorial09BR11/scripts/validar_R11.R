# R11: structural smoke test, to run locally after installation.
# Not executed in the authoring environment.
stopifnot(requireNamespace("pcaLab", quietly=TRUE))
stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9018")
root <- system.file("validation", "editorial09BR11", package="pcaLab")
stopifnot(nzchar(root))
api <- read.csv(file.path(root, "api_coverage_R11.csv"), stringsAsFactors=FALSE, check.names=FALSE)
stopifnot(nrow(api)==117L, all(api[["function"]] %in% getNamespaceExports("pcaLab")))
inv <- read.csv(file.path(root,"inventory_R11.csv"), stringsAsFactors=FALSE)
stopifnot(nrow(inv)==40L, !anyDuplicated(inv$id))
ex <- read.csv(file.path(root,"exercise_inventory.csv"), stringsAsFactors=FALSE)
stopifnot(nrow(ex)==200L, all(table(ex$chapter)==5L))
print(utils::sessionInfo())
message("Structural smoke test complete; statistical runtime validation remains separate.")
