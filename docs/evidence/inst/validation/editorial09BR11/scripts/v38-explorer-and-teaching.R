# pcaLab 0.8.0.9018 | v38 | Explorer and interactive agronomy laboratory
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r, eval=FALSE} [REVIEW INTERACTIVE/RENDER] ----
a <- pca_teach_lab_data(angle=90, rank=1)
a$projection
a$algebra
a$reconstruction$errors
b <- pca_teach_lab_data("mixed_units", standardize=FALSE)
b$scaling
m <- pca_teach_lab_data(level="means", cutoff=.65, nboot=50, seed=123)
m$bootstrap_oc$axis
pca_teach_lab_app()

# ---- block 4, source line 63, {r, eval=FALSE} ----
library(pcaLab)
a <- pca_teach_lab_data("balanced",standardize=TRUE)
b <- pca_teach_lab_data("mixed_units",standardize=TRUE)
a$scaling; b$scaling

# ---- block 5, source line 89, r ----
pca_explorer_analyze(data, settings = list())

# ---- block 6, source line 103, {r, eval=FALSE} ----
library(pcaLab)
a <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4]))
b <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4], cluster="kmeans"))
c <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4],
  design="CRD", treatment="Species", level="means"))

# ---- block 7, source line 116, r [REVIEW INTERACTIVE/RENDER] ----
pca_explorer_app(launch.browser = TRUE, ..., run = TRUE)

# ---- block 8, source line 130, {r, eval=FALSE} [REVIEW INTERACTIVE/RENDER] ----
library(pcaLab)
# Interactive/optional manual example; run deliberately.
pca_explorer_app()
pca_explorer_app(launch.browser=FALSE)
pca_explorer_app(run=FALSE)

# ---- block 9, source line 143, r ----
pca_teach_lab_data(scenario = c("balanced", "mixed_units", "outlier"),
  standardize = TRUE, angle = 45, rank = 2L, cutoff = 0.50, k = 3L,
  level = c("individual", "means"), nboot = 0L, seed = 123L)

# ---- block 10, source line 173, {r, eval=FALSE} ----
library(pcaLab)
a <- pca_teach_lab_data(angle=90, rank=1)
a$projection$variance
b <- pca_teach_lab_data("mixed_units", standardize=FALSE, rank=2)
b$scaling
c <- pca_teach_lab_data("outlier", cutoff=.65, k=4)
c$reconstruction$rows

# ---- block 11, source line 188, r [REVIEW INTERACTIVE/RENDER] ----
pca_teach_lab_app(launch.browser = TRUE, ..., run = TRUE)

# ---- block 12, source line 202, {r, eval=FALSE} [REVIEW INTERACTIVE/RENDER] ----
library(pcaLab)
# Interactive/optional manual example; run deliberately.
pca_teach_lab_app()
pca_teach_lab_app(launch.browser=FALSE)
pca_teach_lab_app(run=FALSE)

# ---- block 13, source line 218, r [REVIEW INTERACTIVE/RENDER] ----
pca_teach_app(launch.browser = TRUE, ...)

# ---- block 14, source line 229, {r, eval=FALSE} [REVIEW INTERACTIVE/RENDER] ----
library(pcaLab)
# Interactive/optional manual example; run deliberately.
pca_teach_app(launch.browser = FALSE)

# ---- block 15, source line 255, {r r10-38-case-a, eval=FALSE} ----
library(pcaLab)
lab <- pca_teach_lab_data("balanced", nboot=0)
path <- system.file("validation","editorial09BR10","data",
                    "teaching_lab_balanced.csv",package="pcaLab")
stopifnot(nzchar(path))
d <- read.csv(path,check.names=FALSE,colClasses=c(observation_id="character"))
vars <- c("Yield_t_ha","Height_cm","Nitrogen_pct","Phosphorus_pct")
s <- list(variables=vars,id="observation_id",design="RCBD",
          treatment="treatment",block="block",level="individual",
          ncomp=3L,scale=TRUE,cluster="hclust",cluster_dims=3L,k=3L)
a <- pca_explorer_analyze(d,s)
print(a$ledger); print(a$settings); print(a$tables$design_summary)
stopifnot(inherits(a,"pca_explorer_result"),nrow(a$fit$scores)==25L)

# ---- block 16, source line 273, {r r10-38-equivalence, eval=FALSE} ----
f <- lab$individual
U <- f$loadings[,1:3,drop=FALSE]; W <- a$fit$loadings[,1:3,drop=FALSE]
stopifnot(isTRUE(all.equal(unname(f$eigenvalues[1:3]),
                            unname(a$fit$eigenvalues[1:3]),tolerance=1e-8)))
stopifnot(max(abs(tcrossprod(U)-tcrossprod(W)))<1e-7)
print(a$tables$stage_ledger)

# ---- block 17, source line 304, {r r10-38-rayleigh, eval=FALSE} ----
library(pcaLab)
z <- pca_teach_lab_data(angle=45,rank=2,nboot=0)
stopifnot(isTRUE(all.equal(z$projection$variance,z$projection$rayleigh)))
stopifnot(max(z$projection$curve$variance)<=z$projection$maximum+1e-8)
print(z$algebra$eigen_residual); print(z$algebra$score_residual)

# ---- block 18, source line 318, {r r10-38-reconstruction, eval=FALSE} ----
err <- z$reconstruction$errors
stopifnot(all(diff(err$rmse)<=1e-10))
print(err)
if (requireNamespace("ggplot2",quietly=TRUE)) {
  print(ggplot2::ggplot(err,ggplot2::aes(rank,rmse))+
          ggplot2::geom_line()+ggplot2::geom_point())
}

# ---- block 19, source line 338, {r r10-38-outlier, eval=FALSE} ----
b <- pca_teach_lab_data("balanced",rank=2)
o <- pca_teach_lab_data("outlier",rank=2)
stopifnot(nrow(b$fit$scores)==nrow(o$fit$scores))
print(head(o$reconstruction$rows))
print(pca_compare(list(balanced=b$fit,outlier=o$fit)))

# ---- block 20, source line 360, {r r10-38-case-c, eval=FALSE} ----
s2 <- s; s2$level <- "means"; s2$ncomp <- 2L; s2$cluster_dims <- 2L
m <- pca_explorer_analyze(d,s2)
stopifnot(nrow(m$fit$scores)==5L)
print(m$tables$experimental_scores)
print(m$ledger)

# ---- block 21, source line 370, {r r10-38-boot, eval=FALSE} ----
s3 <- s2; s3$bootstrap <- TRUE; s3$scheme <- "block"
s3$confirm <- TRUE; s3$nboot <- 50L; s3$min_valid <- 20L
s3$min_fraction <- .8; s3$seed <- 123L; s3$workers <- 1L
s3$cutoff <- .65
mb <- pca_explorer_analyze(d,s3)
print(mb$ledger)
if (!is.null(mb$bootstrap)) print(mb$bootstrap$ledger)
if (!is.null(mb$bootstrap_oc)) print(head(mb$bootstrap_oc$axis))

# ---- block 22, source line 387, {r r10-38-apps, eval=FALSE} [REVIEW INTERACTIVE/RENDER] ----
if (requireNamespace("shiny",quietly=TRUE) &&
    requireNamespace("ggplot2",quietly=TRUE)) {
  app1 <- pca_explorer_app(run=FALSE)
  app2 <- pca_teach_lab_app(run=FALSE)
  stopifnot(inherits(app1,"shiny.appobj"),inherits(app2,"shiny.appobj"))
  # For manual local use, run one of these separately:
  # pca_explorer_app(host="127.0.0.1")
  # pca_teach_lab_app(host="127.0.0.1")
}

# ---- block 23, source line 401, {r r10-38-snapshot, eval=FALSE} ----
local_file <- tempfile(fileext=".rds")
saveRDS(list(data=a$source,settings=a$settings,version=a$version,
             rng_kind=a$rng_kind),local_file)
z <- readRDS(local_file) # trusted file created immediately above
stopifnot(as.character(packageVersion("pcaLab"))==z$version)
do.call(RNGkind,as.list(z$rng_kind))
a2 <- pca_explorer_analyze(z$data,z$settings)
stopifnot(isTRUE(all.equal(a$fit$eigenvalues,a2$fit$eigenvalues)))
print(a2$ledger)

# ---- block 24, source line 451, {r r10-38-negative-controls, eval=FALSE} ----
library(pcaLab)
path <- system.file("validation","editorial09BR10","data",
                    "teaching_lab_balanced.csv",package="pcaLab")
d <- read.csv(path,check.names=FALSE)
vars <- c("Yield_t_ha","Height_cm","Nitrogen_pct","Phosphorus_pct")
base <- list(variables=vars,id="observation_id",design="RCBD",
             treatment="treatment",block="block",ncomp=3L)
valid <- pca_explorer_analyze(d,base)
# Three independent deliberate invalid requests.
invalid_role <- base; invalid_role$variables <- c(vars,"block")
invalid_rank <- base; invalid_rank$ncomp <- 5L
unconfirmed <- base; unconfirmed$bootstrap <- TRUE
errors <- lapply(list(invalid_role,invalid_rank,unconfirmed),function(s)
  tryCatch(pca_explorer_analyze(d,s),error=identity))
stopifnot(all(vapply(errors,inherits,logical(1),"error")))
print(vapply(errors,conditionMessage,character(1)))

# ---- block 25, source line 476, {r r10-38-adjusted, eval=FALSE} ----
ref <- system.file("validation","benchmark09A","reference",package="pcaLab")
u <- read.csv(file.path(ref,"unbalanced_design.csv"),check.names=FALSE)
vars2 <- paste0("V",1:4)
q <- list(variables=vars2,id="observation_id",design="RCBD",
          treatment="trt",block="block",level="means",ncomp=2L)
raw <- pca_explorer_analyze(u,q)
if (requireNamespace("emmeans",quietly=TRUE)) {
  q2 <- q; q2$level <- "adjusted_means"
  adj <- pca_explorer_analyze(u,q2)
  print(adj$ledger)
  print(raw$tables$experimental_scores)
  print(adj$tables$experimental_scores)
}
