# Local validation of the R08 additions. The reference Python calculations
# are independent and do not certify the R implementation.
args <- commandArgs(trailingOnly=TRUE)
if(length(args)<2L) stop('Usage: Rscript validar_R08.R <pcaLab source directory> <output directory>')
root <- normalizePath(args[1],mustWork=TRUE)
dir.create(args[2],recursive=TRUE,showWarnings=FALSE)
out <- normalizePath(args[2],mustWork=TRUE)
stopifnot(requireNamespace('pcaLab',quietly=TRUE),
          as.character(packageVersion('pcaLab'))=='0.8.0.9015')
base <- file.path(root,'inst','validation','editorial09BR08')
scripts <- list.files(base,pattern='^v(27|28|29|30|31)-R08\\.R$',full.names=TRUE)
stopifnot(length(scripts)==5L)
optional <- c('knitr','rmarkdown','pkgdown','cluster','dbscan','mclust','e1071','emmeans','lme4','testthat')
write.csv(data.frame(package=optional,available=vapply(optional,requireNamespace,logical(1),quietly=TRUE)),file.path(out,'optional_dependencies.csv'),row.names=FALSE)
rs <- file.path(R.home('bin'),if(.Platform$OS.type=='windows') 'Rscript.exe' else 'Rscript')
results <- lapply(scripts,function(f){
 log <- file.path(out,paste0(basename(f),'.log'))
 parsed <- tryCatch({parse(file=f);TRUE},error=function(e){writeLines(conditionMessage(e),log);FALSE})
 status <- if(parsed) tryCatch(system2(rs,c('--vanilla',shQuote(normalizePath(f))),stdout=log,stderr=log,timeout=600L),error=function(e){writeLines(conditionMessage(e),log);NA_integer_}) else NA_integer_
 data.frame(script=basename(f),parsed=parsed,exit_status=status,log=basename(log))
})
r <- do.call(rbind,results);write.csv(r,file.path(out,'new_recipes.csv'),row.names=FALSE)
if(requireNamespace('knitr',quietly=TRUE)) {
 files <- list.files(file.path(root,'vignettes'),pattern='^v(27|28|29|30|31)-.*\\.Rmd$',full.names=TRUE)
 v <- lapply(files,function(f){
  dest <- file.path(out,paste0(basename(f),'.R'))
  ok <- tryCatch({knitr::purl(f,output=dest,quiet=TRUE,documentation=0);parse(file=dest);TRUE},error=function(e){writeLines(conditionMessage(e),paste0(dest,'.log'));FALSE})
  data.frame(vignette=basename(f),extracted_and_parsed=ok)
 })
 write.csv(do.call(rbind,v),file.path(out,'vignette_parse.csv'),row.names=FALSE)
}
writeLines(capture.output(sessionInfo()),file.path(out,'sessionInfo.txt'))
print(r)
if(any(!r$parsed | is.na(r$exit_status) | r$exit_status!=0L)) quit(status=1L)
# Exit zero is not a statistical validation certificate. Review logs,
# warning-producing draws, ledger eligibility, and optional dependency status.
