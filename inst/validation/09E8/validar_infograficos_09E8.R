args <- commandArgs(trailingOnly = TRUE)
root <- if (length(args)) args[1L] else "pcaLab"
desc <- read.dcf(file.path(root, "DESCRIPTION"))
stopifnot(desc[1L,"Package"] == "pcaLab", desc[1L,"Version"] == "0.8.0.9027")
inv <- read.csv(file.path(root,"inst/validation/infographics09D/inventory.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
stopifnot(nrow(inv)==40L, identical(inv$vignette, sprintf("v%02d",0:39)), identical(as.integer(inv$page),1:40), !anyDuplicated(inv$sha256))
ns <- readLines(file.path(root,"NAMESPACE"), warn=FALSE)
exports <- sub("^export\\(([^)]+)\\)$", "\\1", grep("^export\\(", ns, value=TRUE))
for(i in seq_len(nrow(inv))) {
  stopifnot(file.exists(file.path(root,"vignettes/figures09D",inv$svg[i])))
  src <- readLines(file.path(root,"vignettes",inv$source_vignette[i]), warn=FALSE, encoding="UTF-8")
  stopifnot(any(grepl(inv$svg[i], src, fixed=TRUE)))
  apis <- trimws(strsplit(inv$api[i], "\u00b7", fixed=TRUE)[[1L]])
  stopifnot(all(apis %in% exports))
}
message("40 original SVG source links and their public API references confirmed. Use PowerShell SHA-256 procedure for content checks; native statistical runtime not tested by this script.")
