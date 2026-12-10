# Validate the six new R04C scripts independently, after installing pcaLab.
args <- commandArgs(trailingOnly=TRUE)
root <- if(length(args)) args[1] else "scripts"
files <- list.files(root, pattern="^v(06|07|08|09|10|11)-new[.]R$",full.names=TRUE)
stopifnot(length(files)==6L)
for(f in files) {parse(file=f);cat("PARSE OK:",f,"\n")}
if(length(args)>1L && args[2]=="run") {
  out <- if(length(args)>2L) args[3] else "resultados_R04C"
  dir.create(out,recursive=TRUE,showWarnings=FALSE)
  statuses <- vapply(files,function(f) {
    log <- file.path(out,paste0(basename(f),".log"))
    system2(file.path(R.home("bin"),"Rscript"),c("--vanilla",shQuote(normalizePath(f))),stdout=log,stderr=log)
  },integer(1))
  write.csv(data.frame(script=basename(files),status=statuses),file.path(out,"status.csv"),row.names=FALSE)
  capture.output(sessionInfo(),file=file.path(out,"sessionInfo.txt"))
  print(setNames(statuses,basename(files))); if(any(statuses!=0L)) quit(status=1L)
}
