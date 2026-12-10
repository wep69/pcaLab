# pcaLab 0.8.0.9018 | v39 | Reproducible reports and benchmark evidence
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r report-snapshot, eval=FALSE} ----
a <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4],
                                    ncomp=3, cluster="hclust"))
report <- pca_report_data(a, title="Iris demonstration")
pca_report_render(report, "analysis.html", interactive=TRUE)
pca_report_render(report, "analysis.docx")
pca_report_render(report, "analysis.pdf")
pca_report_render(report, "analysis.md", figures=FALSE)

# ---- block 4, source line 61, {r, eval=FALSE} ----
library(pcaLab)
n <- 120; emitted <- 114; covered <- 113
c(conditional=covered/emitted,joint=covered/n,emission=emitted/n)

# ---- block 5, source line 105, r ----
pca_report_data(object, title = "Principal component analysis",
  profile = c("scientific", "teaching"), include_observations = FALSE)

# ---- block 6, source line 124, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
a <- pca_report_data(f)
b <- pca_report_data(f, profile="teaching", include_observations=TRUE)
e <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4]))
c <- pca_report_data(e, title="Iris analysis")

# ---- block 7, source line 138, r ----
pca_report_render(report, file, figures = TRUE, interactive = FALSE,
  max_rows = 20L, digits = 5L, style = pca_plot_style(),
  pdf_engine = c("xelatex", "pdflatex"))

# ---- block 8, source line 166, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4], ncomp=2)
a <- pca_report_data(f)
pca_report_render(a, tempfile(fileext=".md"), figures=FALSE)
if (requireNamespace("rmarkdown", quietly=TRUE) && rmarkdown::pandoc_available()) {
  pca_report_render(a, tempfile(fileext=".html"), figures=FALSE)
  pca_report_render(a, tempfile(fileext=".docx"), figures=FALSE)
}

# ---- block 9, source line 182, r ----
pca_report(
  fit,
  file = NULL,
  include_diagnostics = TRUE,
  include_variable_table = TRUE,
  inference = NULL,
  selection = NULL,
  bootstrap = NULL
)

# ---- block 10, source line 218, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
f <- tempfile(fileext = ".md")
pca_report(fit, f)
writeLines(head(readLines(f), 6))

# ---- block 11, source line 231, r ----
pca_table(
  fit,
  type = c("eigenvalues", "loadings", "scores", "variables", "diagnostics",
    "preprocessing", "ncomp", "inference_global", "inference_axes",
    "bootstrap_eigenvalues", "associations"),
  component = 1L,
  selection = NULL,
  inference = NULL,
  bootstrap = NULL,
  association = NULL,
  format = c("data.frame", "gt")
)

# ---- block 12, source line 275, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
pca_table(fit, type = "eigenvalues")
pca_table(fit, type = "variables", component = 1)

# ---- block 13, source line 287, r ----
pca_export_table(table, filename, digits = 4L)

# ---- block 14, source line 303, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
f <- tempfile(fileext = ".csv")
pca_export_table(pca_table(fit, type = "eigenvalues"), f)
utils::read.csv(f)

# ---- block 15, source line 316, r ----
pca_compare(
  fits,
  methods = c("classical", "robust", "sparse", "kernel"),
  ncomp = 2L,
  center = TRUE,
  scale = TRUE
)

# ---- block 16, source line 344, {r, eval=FALSE} ----
library(pcaLab)
# Compare classical and weighted PCA on common metrics
pca_compare(iris[, 1:4], methods = c("classical", "weighted"))

# ---- block 17, source line 355, r ----
pca_capabilities()

# ---- block 18, source line 363, {r, eval=FALSE} ----
library(pcaLab)
pca_capabilities()

# ---- block 19, source line 373, r ----
pca_simulate(
  n = 200L,
  p = 10L,
  rank = 3L,
  eigenvalues = NULL,
  noise = 0.3,
  casewise = 0,
  cellwise = 0,
  nonlinear = FALSE,
  seed = 1L
)

# ---- block 20, source line 417, {r, eval=FALSE} ----
library(pcaLab)
s <- pca_simulate(n = 150, p = 8, rank = 3,
                   eigenvalues = c(6, 4, 2), noise = 0.2, seed = 1)
dim(s$data)
s$eigenvalues
# recover the planted subspace with classical PCA
fit <- pca_fit(s$data, scale = FALSE)
fit$eigenvalues[1:3]

# ---- block 21, source line 434, r ----
pca_example_agronomy(seed = 42L)

# ---- block 22, source line 444, {r, eval=FALSE} ----
library(pcaLab)
ex <- pca_example_agronomy(seed = 1)
head(ex$data)
table(ex$metadata$treatment)

# ---- block 23, source line 463, {r r10-39-case-a, eval=FALSE} ----
library(pcaLab)
path <- system.file("validation","editorial09BR10","data",
                    "teaching_lab_balanced.csv",package="pcaLab")
stopifnot(nzchar(path))
d <- read.csv(path,check.names=FALSE,colClasses=c(observation_id="character"))
vars <- c("Yield_t_ha","Height_cm","Nitrogen_pct","Phosphorus_pct")
settings <- list(variables=vars,id="observation_id",design="RCBD",
  treatment="treatment",block="block",level="individual",ncomp=3L,
  scale=TRUE,cluster="hclust",cluster_dims=3L,k=3L)
a <- pca_explorer_analyze(d,settings)
print(a$ledger)
r <- pca_report_data(a,title="Constructed RCBD: individual PCA",
                     profile="scientific",include_observations=FALSE)
stopifnot(inherits(r,"pca_scientific_report"),r$session_role=="analysis")
print(names(r$tables)); print(r$notes)

# ---- block 24, source line 485, {r r10-39-render, eval=FALSE} ----
out <- tempfile("pcalab_report_R10_"); dir.create(out)
text_manifest <- pca_report_render(r,file.path(out,"analysis.md"),figures=FALSE)
print(text_manifest)
if (requireNamespace("rmarkdown",quietly=TRUE) && rmarkdown::pandoc_available()) {
  html_manifest <- pca_report_render(r,file.path(out,"analysis.html"),figures=FALSE)
  word_manifest <- pca_report_render(r,file.path(out,"analysis.docx"),figures=FALSE)
  print(html_manifest); print(word_manifest)
}

# ---- block 25, source line 502, {r r10-39-snapshot-check, eval=FALSE} ----
# The report should not change the frozen fit or the committed settings.
old <- serialize(list(a$fit$eigenvalues,a$fit$scores,a$settings),NULL)
second <- pca_report_data(a,title="Teaching copy",profile="teaching")
pca_report_render(second,tempfile(fileext=".md"),figures=FALSE)
new <- serialize(list(a$fit$eigenvalues,a$fit$scores,a$settings),NULL)
stopifnot(identical(old,new))
# Retain the full selected tables, not just the displayed rows.
for (nm in names(r$tables)) {
  tab <- r$tables[[nm]]
  if (is.data.frame(tab)) write.csv(tab,file.path(out,paste0(nm,".csv")),row.names=FALSE)
}

# ---- block 26, source line 530, {r r10-39-geometry, eval=FALSE} ----
library(pcaLab)
ref <- system.file("validation","benchmark09A","reference",package="pcaLab")
stopifnot(dir.exists(ref))
x <- read.csv(file.path(ref,"separated_uv_profiles.csv"),check.names=FALSE)
X <- as.matrix(x[,paste0("V",1:4)]); rownames(X)<-x$profile_id
f <- pca_fit(X,scale=TRUE,ncomp=2)
p <- prcomp(X,center=TRUE,scale.=TRUE)
U <- f$loadings[,1:2,drop=FALSE]; W <- p$rotation[,1:2,drop=FALSE]
stopifnot(max(abs(f$eigenvalues[1:2]-p$sdev[1:2]^2))<1e-7)
stopifnot(norm(tcrossprod(U)-tcrossprod(W),"F")<1e-6)
stopifnot(max(abs(f$scores-f$processed_data%*%U))<1e-7)

# ---- block 27, source line 558, {r r10-39-stored-cluster, eval=FALSE} ----
cl <- read.csv(file.path(ref,"oracle_clustering.csv"))
stopifnot(isTRUE(all.equal(cl$coverage,cl$grouped/cl$n)))
print(cl[,c("scenario","method","k","coverage","ari_grouped","silhouette")])

# ---- block 28, source line 584, {r r10-39-pilot, eval=FALSE} ----
sumtab <- read.csv(file.path(ref,"pilot_summary.csv"))
stopifnot(isTRUE(all.equal(sumtab$report_rate*sumtab$conditional_coverage,
                            sumtab$reported_and_covered)))
replicates <- read.csv(file.path(ref,"pilot_replicates.csv"))
replicates$width <- replicates$upper-replicates$lower
print(aggregate(width~scenario+metric,replicates,median,na.rm=TRUE))
print(sumtab[,c("scenario","metric","replicates","reported","covered",
               "conditional_coverage","reported_and_covered")])
