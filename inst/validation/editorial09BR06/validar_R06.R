# R06 local validation, Windows or other supported R platform.
# Install the cumulative source before running this script.
args <- commandArgs(trailingOnly=TRUE)
if (length(args)<2L) stop('Usage: Rscript validar_R06.R <source pcaLab directory> <output directory>')
root <- normalizePath(args[1], mustWork=TRUE)
out <- args[2]; dir.create(out,recursive=TRUE,showWarnings=FALSE); out <- normalizePath(out)
stopifnot(requireNamespace('pcaLab',quietly=TRUE), as.character(packageVersion('pcaLab'))=='0.8.0.9013')
base <- file.path(root,'inst','validation','editorial09BR06')
scripts <- list.files(base,pattern='^v(18|19|20|21|22)-R06\\.R$',full.names=TRUE)
stopifnot(length(scripts)==5L)
optional <- c('emmeans','lme4','knitr','rmarkdown','pkgdown')
deps <- data.frame(package=optional, available=vapply(optional,requireNamespace,logical(1),quietly=TRUE))
write.csv(deps,file.path(out,'optional_dependencies.csv'),row.names=FALSE)
rs <- file.path(R.home('bin'),if (.Platform$OS.type=='windows') 'Rscript.exe' else 'Rscript')
results <- lapply(scripts,function(f){
 name <- basename(f); log <- file.path(out,paste0(name,'.log'))
 parsed <- tryCatch({parse(file=f);TRUE},error=function(e){writeLines(conditionMessage(e),log);FALSE})
 status <- if(parsed) tryCatch(system2(rs,c('--vanilla',shQuote(normalizePath(f))),stdout=log,stderr=log),error=function(e){writeLines(conditionMessage(e),log);NA_integer_}) else NA_integer_
 data.frame(script=name,parsed=parsed,exit_status=status,log=basename(log))
})
r <- do.call(rbind,results);write.csv(r,file.path(out,'new_recipes.csv'),row.names=FALSE)
if(requireNamespace('knitr',quietly=TRUE)){
 files <- list.files(file.path(root,'vignettes'),pattern='^v(18|19|20|21|22)-.*\\.Rmd$',full.names=TRUE)
 v <- lapply(files,function(f){
  dest <- file.path(out,paste0(basename(f),'.R'))
  ok <- tryCatch({knitr::purl(f,output=dest,quiet=TRUE,documentation=0);parse(file=dest);TRUE},error=function(e){writeLines(conditionMessage(e),paste0(dest,'.log'));FALSE})
  data.frame(vignette=basename(f),extracted_and_parsed=ok)
 })
 write.csv(do.call(rbind,v),file.path(out,'vignette_parse.csv'),row.names=FALSE)
}
writeLines(capture.output(sessionInfo()),file.path(out,'sessionInfo.txt'))
print(r);print(deps)
if(any(!r$parsed | is.na(r$exit_status) | r$exit_status!=0L)) quit(status=1L)
# Exit 0 is not a certificate: inspect optional skips, exploratory try() results,
# warnings and scientific assertions, then render vignettes and run R CMD check.
