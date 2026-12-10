# Parse new recipes; optionally run in independent R sessions.
args <- commandArgs(trailingOnly=TRUE)
root <- if(length(args)) args[1] else "scripts"
files <- list.files(root, pattern="^v(06|07|08|09|10|11)-new[.]R$",full.names=TRUE)
stopifnot(length(files)==6L)
for (f in files) {parse(file=f); cat("PARSE OK:",f,"\n")}
if (length(args)>1 && args[2]=="run") {
  statuses <- vapply(files,function(f) system2(file.path(R.home("bin"),"Rscript"), shQuote(normalizePath(f)), stdout="",stderr=""),integer(1))
  print(setNames(statuses,basename(files))); if(any(statuses!=0L)) quit(status=1L)
}
