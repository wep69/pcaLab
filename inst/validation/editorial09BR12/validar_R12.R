# Execute locally; not executed in authoring environment.
stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9019")
root <- system.file("validation", "editorial09BR12", package="pcaLab")
stopifnot(nzchar(root))
api <- read.csv(file.path(root,"api_signatures.csv"), check.names=FALSE)
stopifnot(setequal(api[["function"]], getNamespaceExports("pcaLab")))
for (i in seq_len(nrow(api))) {
  f <- getExportedValue("pcaLab", api[["function"]][i])
  expected <- strsplit(api$formals[i], ";", fixed=TRUE)[[1]]
  stopifnot(identical(names(formals(f)), expected))
}
# Parse the inherited source-order R scripts; parsing is not execution.
scripts <- system.file("validation", "editorial09BR11", "scripts", package="pcaLab")
paths <- list.files(scripts, pattern="^v[0-9][0-9]-.*[.]R$", full.names=TRUE)
stopifnot(length(paths)==40L)
for (f in paths) parse(file=f)
print(sessionInfo())
message("R12 API and script-parse checks passed; scientific runtime and vignette examples are separate.")
