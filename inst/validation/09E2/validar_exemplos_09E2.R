# Rscript validar_exemplos_09E2.R <source-package-directory> <output-directory> [timeout-seconds] [topic]
# Each help topic executes in a separate vanilla R process and isolated temporary directory.
# All examples are parsed, including dontrun; only automatic examples are evaluated.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) && identical(args[1], "--child")) {
  rd <- normalizePath(args[2], mustWork = TRUE)
  wd <- tempfile("pcaLab-example-"); dir.create(wd)
  setwd(wd)
  library(pcaLab)
  stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9021")
  set.seed(20261203)
  full <- tempfile(fileext = ".R"); auto <- tempfile(fileext = ".R")
  obj <- tools::parse_Rd(rd)
  tools::Rd2ex(obj, out = full, commentDontrun = FALSE, commentDonttest = FALSE)
  invisible(parse(file = full, keep.source = TRUE))
  tools::Rd2ex(obj, out = auto, commentDontrun = TRUE, commentDonttest = TRUE)
  expr <- parse(file = auto, keep.source = TRUE)
  cat("FULL_SYNTAX_OK\n", "AUTOMATIC_EXPRESSIONS=", length(expr), "\n", sep = "")
  if (!length(expr)) {
    cat("NO_AUTOMATIC_EXPRESSIONS\n")
    quit(save = "no", status = 0L)
  }
  # No claim that a guarded branch executed; see optional dependency inventory.
  env <- new.env(parent = globalenv())
  withCallingHandlers({
    for (i in seq_along(expr)) {
      cat("EXPRESSION ", i, "\n", sep = "")
      ans <- withVisible(eval(expr[[i]], envir = env))
      if (ans$visible) print(ans$value)
    }
  }, warning = function(w) {
    cat("WARNING: ", conditionMessage(w), "\n", sep = "")
    invokeRestart("muffleWarning")
  })
  cat("AUTOMATIC_SECTION_COMPLETED\n")
  quit(save = "no", status = 0L)
}
if (length(args) < 2L) stop("Usage: Rscript validar_exemplos_09E2.R <pcaLab source folder> <output folder> [timeout seconds] [topic]")
root <- normalizePath(args[1], mustWork = TRUE)
dir.create(args[2], recursive = TRUE, showWarnings = FALSE)
out <- normalizePath(args[2], mustWork = TRUE)
stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9021")
seconds <- if (length(args) >= 3L) as.integer(args[3]) else 180L
stopifnot(length(seconds) == 1L, !is.na(seconds), seconds >= 1L)
scriptarg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
stopifnot(length(scriptarg) == 1L)
script <- normalizePath(sub("^--file=", "", scriptarg), mustWork = TRUE)
ns <- readLines(file.path(root, "NAMESPACE"), warn = FALSE)
exports <- sub("^export\\(([^)]+)\\)$", "\\1", grep("^export\\(", ns, value = TRUE))
stopifnot(length(exports) == 117L, !anyDuplicated(exports))
if (length(args) >= 4L) { stopifnot(args[4] %in% exports); exports <- args[4] }
manifest <- read.csv(file.path(root, "inst", "validation", "09E2", "contrast_inventory.csv"), stringsAsFactors = FALSE, check.names = FALSE)
stopifnot(all(exports %in% manifest[["function"]]))
exe <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
writeLines(capture.output(sessionInfo()), file.path(out, "sessionInfo.txt"))
results <- list()
for (f in exports) {
  m <- manifest[manifest[["function"]] == f, , drop = FALSE]
  rd <- file.path(root, "man", paste0(f, ".Rd")); stopifnot(file.exists(rd))
  log <- file.path(out, paste0(f, ".log"))
  deps <- if (is.na(m$optional_guards) || !nzchar(m$optional_guards)) character() else strsplit(m$optional_guards, ";", fixed = TRUE)[[1L]]
  missing <- deps[!vapply(deps, requireNamespace, logical(1), quietly = TRUE)]
  started <- proc.time()[[3]]
  rc <- tryCatch(suppressWarnings(system2(exe, args = c("--vanilla", shQuote(script), "--child", shQuote(rd)), stdout = log, stderr = log, timeout = seconds)), error = function(e) {writeLines(conditionMessage(e), log); 1L})
  lines <- if (file.exists(log)) readLines(log, warn = FALSE) else character()
  status <- if (rc == 124L) "timeout" else if (rc != 0L) "failed" else if (any(grepl("^NO_AUTOMATIC_EXPRESSIONS$", lines))) "manual_only" else if (any(grepl("^AUTOMATIC_SECTION_COMPLETED$", lines))) "automatic_section_completed" else "unverified"
  results[[f]] <- data.frame(topic = f, exit_code = rc, status = if (status == "automatic_section_completed" && length(missing)) "automatic_section_completed_optional_missing" else status, full_syntax_ok = any(grepl("^FULL_SYNTAX_OK$", lines)), manual_only_calls = m$manual_only_calls, missing_optional = paste(missing, collapse = ";"), warnings = sum(grepl("^WARNING:", lines)), elapsed_s = proc.time()[[3]] - started, log = basename(log), stringsAsFactors = FALSE)
  write.csv(do.call(rbind, results), file.path(out, "example_results.csv"), row.names = FALSE)
  cat(f, ": ", status, "\n", sep = "")
}
cat("Automatic completion is not evidence that optional branches or interactive launches ran. Inspect all logs.\n")
if (any(vapply(results, function(r) r$status %in% c("failed", "timeout", "unverified"), logical(1)))) quit(save = "no", status = 1L)
