# Rscript preflight_09E9.R <source-root> <new-output-dir>
a <- commandArgs(TRUE); stopifnot(length(a)==2L)
root <- normalizePath(a[1], mustWork=TRUE)
stopifnot(!file.exists(a[2]), dir.create(a[2],recursive=TRUE))
out <- normalizePath(a[2],mustWork=TRUE)
d <- read.dcf(file.path(root,"DESCRIPTION"))
stopifnot(d[1,"Package"]=="pcaLab", d[1,"Version"]=="0.9.6", getRversion() >= "4.2.0")
parse_deps <- function(f) trimws(sub("\\s*\\(.*$", "", strsplit(d[1,f],",",fixed=TRUE)[[1]]))
required <- parse_deps("Imports"); optional <- parse_deps("Suggests")
dev <- c("devtools","roxygen2","pkgdown","yaml","FactoMineR","ade4")
pkgs <- unique(c(required,optional,dev))
info <- lapply(pkgs,function(p) {
  avail <- requireNamespace(p,quietly=TRUE)
  data.frame(package=p,role=if(p %in% required) "Imports" else if(p %in% optional) "Suggests" else "validation_only",
    installed=avail,version=if(avail) as.character(packageVersion(p)) else NA_character_,
    library=if(avail) find.package(p) else NA_character_)
})
write.csv(do.call(rbind,info),file.path(out,"dependencies.csv"),row.names=FALSE)
writeLines(c(capture.output(sessionInfo()),capture.output(Sys.info()),capture.output(extSoftVersion()),
 capture.output(.libPaths()),capture.output(Sys.which(c("make","pdflatex","pandoc"))),
 paste("Pandoc available:",requireNamespace("rmarkdown",quietly=TRUE) && rmarkdown::pandoc_available())),file.path(out,"session.txt"))
stopifnot(all(vapply(required,requireNamespace,logical(1),quietly=TRUE)))
message("Imports available; inspect Suggests, build tools, minimum versions and session log separately.")
