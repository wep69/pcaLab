# Run from the extracted documentation directory: Rscript validar_cheatsheets.R scripts
stopifnot(requireNamespace("pcaLab", quietly = TRUE))
stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9022")
args <- commandArgs(trailingOnly = TRUE)
folder <- if(length(args)) args[1] else "scripts"
files <- sort(list.files(folder, pattern = "[.]R$", full.names = TRUE))
stopifnot(length(files) == 12L)
optional <- c("ggplot2", "dbscan", "cluster", "emmeans", "lme4", "plotly", "shiny", "rmarkdown")
write.csv(data.frame(package=optional, available=vapply(optional, requireNamespace, logical(1), quietly=TRUE)), "optional_backends_09E3.csv", row.names=FALSE)
results <- lapply(files, function(f) {
  warnings <- character(); status <- "completed (optional guards may skip code)"; message <- ""
  tryCatch(withCallingHandlers(source(f, local=new.env(parent=globalenv()), print.eval=TRUE), warning=function(w) { warnings <<- c(warnings, conditionMessage(w)); invokeRestart("muffleWarning") }), error=function(e) { status <<- "error"; message <<- conditionMessage(e) })
  data.frame(file=basename(f), status=status, error=message, warnings=paste(warnings,collapse=" | "))
})
ledger <- do.call(rbind,results)
write.csv(ledger,"cheatsheet_validation_09E3.csv",row.names=FALSE)
capture.output(sessionInfo(),file="sessionInfo_09E3.txt")
print(ledger)
if(any(ledger$status=="error")) quit(status=1L)
