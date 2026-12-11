# Native site generation: deliberately no deployment or modifications to source.
# Rscript build_pkgdown_09E9.R <extracted pcaLab root> <new output directory> [--examples]
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L || length(args) > 3L || (length(args) == 3L && args[3] != "--examples")) {
  stop("Usage: Rscript build_pkgdown_09E9.R <source-root> <new-output-dir> [--examples]")
}
src <- normalizePath(args[1], winslash = "/", mustWork = TRUE)
out <- normalizePath(args[2], winslash = "/", mustWork = FALSE)
if (file.exists(out) || dir.exists(out)) stop("Output must not exist; no overwrite allowed.")
if (startsWith(paste0(out, "/"), paste0(src, "/"))) stop("Output must be outside source root.")
if (!requireNamespace("pkgdown", quietly = TRUE)) stop("Install pkgdown and required dependencies first.")
if (!requireNamespace("rmarkdown", quietly = TRUE) || !rmarkdown::pandoc_available()) stop("Pandoc is required.")
d <- read.dcf(file.path(src, "DESCRIPTION"))
if (d[1,"Package"] != "pcaLab" || d[1,"Version"] != "0.9.5") stop("Use the exact 09E.9 snapshot.")
run_examples <- length(args) == 3L
scratch <- tempfile("pcaLab-pkgdown-"); dir.create(scratch)
# Keep scratch on failure to permit investigation. No upload or deployment is performed.
message("Disposable source: ", scratch)
entries <- list.files(src, all.files=TRUE, full.names=TRUE, no..=TRUE)
entries <- entries[!basename(entries) %in% c("docs", ".git", ".Rproj.user")]
if (!all(file.copy(entries, scratch, recursive=TRUE))) stop("Could not stage source.")
# Reference examples off by default; vignettes retain their original eval=FALSE flags.
# --examples requests execution where Rd markup permits, not certification of all examples.
pkgdown::build_site(pkg=scratch, examples=run_examples, run_dont_run=FALSE,
                    lazy=FALSE, preview=FALSE, devel=FALSE, quiet=FALSE)
site <- file.path(scratch, "docs")
if (!file.exists(file.path(site,"index.html"))) stop("Native homepage was not generated.")
ns <- readLines(file.path(src,"NAMESPACE"),warn=FALSE)
exports <- sub("^export\\(([^)]+)\\)$","\\1",grep("^export\\(",ns,value=TRUE))
articles <- sub("\\.Rmd$","",list.files(file.path(src,"vignettes"),pattern="^v[0-9][0-9]-.*\\.Rmd$"))
stopifnot(length(exports)==117L, length(articles)==40L)
if (!all(file.exists(file.path(site,"reference",paste0(exports,".html"))))) stop("Missing native API pages.")
if (!all(file.exists(file.path(site,"articles",paste0(articles,".html"))))) stop("Missing native article pages.")
# Attach immutable companion reading editions without overwriting native articles.
copy_dir <- function(from,to) {
  if (dir.exists(to)) stop("Resource destination already exists: ",to)
  if (!dir.create(to,recursive=TRUE)) stop("Cannot create: ",to)
  children <- list.files(from,all.files=TRUE,full.names=TRUE,no..=TRUE)
  if (!all(file.copy(children,to,recursive=TRUE))) stop("Resource copy failed: ",from)
}
for (nm in c("manual","cheatsheets","atlas","resources","evidence","tutorial","exercises","infographics","validation")) {
  copy_dir(file.path(src,"docs",nm),file.path(site,nm))
}
# Offline reading edition includes exercises and its own figure files.
copy_dir(file.path(src,"docs","articles"),file.path(site,"reading"))
dir.create(file.path(site,"assets"),showWarnings=FALSE)
if (!file.copy(file.path(src,"docs","assets","site.css"),file.path(site,"assets","site.css"),overwrite=FALSE)) stop("Offline CSS copy failed.")
required <- c("resources/index.html","manual/pcaLab_reference_manual.html","manual/pcaLab_reference_manual.pdf",
              "cheatsheets/pcaLab_cheatsheets_12.pdf","atlas/pcaLab_scientific_atlas.pdf","atlas/index.html",
              "reading/index.html","reading/exercises.html","tutorial/index.html",
              "tutorial/pcaLab_integrated_tutorial.html","tutorial/pcaLab_integrated_tutorial.pdf",
              "exercises/index.html","exercises/pcaLab_worked_exercises.pdf",
              "infographics/index.html","infographics/pcaLab_infographics_40.pdf","validation/index.html")
if (!all(file.exists(file.path(site,required)))) stop("Missing companion materials.")
writeLines(c(paste("Source version",d[1,"Version"]),paste("pkgdown",packageVersion("pkgdown")),
             paste("Reference examples requested",run_examples),"Native build completed; inspect warnings, pages and links before publishing.",
             "Reading edition R chunks intentionally unevaluated; no scientific certification implied."),file.path(site,"BUILD_09E9.txt"))
if (!dir.create(out,recursive=TRUE)) stop("Cannot create output directory.")
if (!all(file.copy(list.files(site,all.files=TRUE,full.names=TRUE,no..=TRUE),out,recursive=TRUE))) stop("Output copy failed; discard incomplete directory.")
message("Native site staged at: ",out,". No deployment performed.")
