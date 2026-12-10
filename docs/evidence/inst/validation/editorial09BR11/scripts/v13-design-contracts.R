# pcaLab 0.8.0.9018 | v13 | Experimental design, units and exchangeability
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r experimental-means} ----
m <- data.frame(observation_id = rownames(iris), treatment = iris$Species,
                weight = seq_len(nrow(iris)))
d <- pca_data(iris[, 1:4], metadata = m)
g <- pca_design(d, "treatment")
f_rows <- pca_experiment(d, g, ncomp = 2)
f_means <- pca_experiment(d, g, level = "means", ncomp = 2)
f_weighted <- pca_experiment(d, g, level = "weighted_means", weights = "weight",
                             ncomp = 2)
pca_experiment_scores(f_means)
head(f_weighted$extra$aggregation$membership)

# ---- block 4, source line 64, {r, eval=FALSE} ----
library(pcaLab)
m <- expand.grid(plot=1:6, day=1:3)
m$trt <- rep(c("A","B"), each=3)[m$plot]
c(rows=nrow(m), units=length(unique(m$plot)))

# ---- block 5, source line 90, r ----
pca_design(data, treatment, block = NULL,
  design = c("CRD", "RCBD", "factorial", "split_plot", "repeated", "custom"),
  unit = NULL, time = NULL, fixed = treatment, random = character(),
  within = character(), nested = list(), crossed = list(),
  replicate = NULL, whole_plot = NULL, whole_plot_factors = character())
print(x, ...)

# ---- block 6, source line 135, {r, eval=FALSE} ----
library(pcaLab)
m <- data.frame(observation_id = letters[1:6],
  trt = rep(c("A", "B"), 3), block = rep(1:3, each = 2))
pca_design(m, "trt", block = "block", design = "RCBD")

m <- data.frame(observation_id = letters[1:8],
  plot = rep(1:4, each = 2), trt = rep(c("A", "B"), each = 4),
  day = rep(c(0, 30), 4))
pca_design(m, "trt", unit = "plot", time = "day", design = "repeated")

m <- expand.grid(A = c("low", "high"), B = c("dry", "wet"), rep = 1:2)
m$observation_id <- paste0("p", seq_len(nrow(m)))
pca_design(m[-1, ], c("A", "B"), design = "factorial",
  crossed = list(c("A", "B")))

# ---- block 7, source line 157, r ----
pca_validate_design(object, data = NULL)

# ---- block 8, source line 169, {r, eval=FALSE} ----
library(pcaLab)
m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
d <- pca_design(m, "trt")
pca_validate_design(d)
pca_validate_design(d, m[4:1, ])
x <- pca_data(matrix(1:8, 4), observation_id = letters[1:4], metadata = m)
pca_validate_design(d, x)

# ---- block 9, source line 184, r ----
pca_design_audit(object)

# ---- block 10, source line 194, {r, eval=FALSE} ----
library(pcaLab)
m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, 3))
pca_design_audit(pca_design(m, "trt"))$treatment_cells
m$block <- rep(1:3, each = 2)
pca_design_audit(pca_design(m[-1, ], "trt", "block", "RCBD"))$block_cells
m$plot <- rep(1:3, each = 2); m$trt <- rep(1:3, each = 2)
pca_design_audit(pca_design(m, "trt", unit = "plot"))$potential_pseudoreplication

# ---- block 11, source line 209, r ----
pca_attach_design(fit, design, data = NULL)

# ---- block 12, source line 223, {r, eval=FALSE} ----
library(pcaLab)
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_fit(d, ncomp = 2)
pca_attach_design(f, pca_design(d, "trt"))
pca_attach_design(pca_fit(d$data, ncomp = 2), pca_design(d, "trt"), d)
m <- m[150:1, ]; pca_attach_design(f, pca_design(m, "trt"))

# ---- block 13, source line 238, r ----
pca_object_audit(fit)

# ---- block 14, source line 250, {r, eval=FALSE} ----
library(pcaLab)
pca_object_audit(pca_fit(iris[, 1:4], ncomp = 2))
f <- pca_fit(iris[, 1:4]); f$schema_version <- NULL; f$version <- "0.1.0"
pca_object_audit(f)
pca_object_audit(pca_fit(iris[, 1:4], method = "incremental", ncomp = 2))

# ---- block 15, source line 263, r ----
pca_upgrade_fit(fit)

# ---- block 16, source line 273, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_upgrade_fit(f)
f$schema_version <- NULL; f$version <- "0.1.0"
g <- pca_upgrade_fit(f); identical(f$scores, g$scores)
h <- pca_fit(iris[, 1:4], method = "incremental", ncomp = 2)
pca_upgrade_fit(h)

# ---- block 17, source line 287, {r r05-data-registry, eval=FALSE} ----
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 18, source line 357, {r r05-v13-block, eval=FALSE} ----
library(pcaLab)
b <- get_case("G02"); i <- get_case("G03")
cols <- c("V1", "V2", "V3", "V4")
make_block <- function(z) {
  d <- pca_data(z[cols], observation_id=z$observation_id,
                metadata=z[c("observation_id", "trt", "block", "weight")])
  g <- pca_design(d, treatment="trt", block="block", design="RCBD")
  list(data=d, design=g)
}
full <- make_block(b); inc <- make_block(i)
pca_design_audit(full$design); pca_design_audit(inc$design)
print(with(b, table(block,trt))); print(with(i, table(block,trt)))
f <- pca_experiment(full$data, full$design, ncomp=2)
plan <- pca_boot_plan(f, scheme="block", confirm=TRUE)
print(plan$audit)

# ---- block 19, source line 389, {r r05-v13-split, eval=FALSE} ----
library(pcaLab)
z <- get_case("G05")
cols <- c("yield_t_ha", "height_cm", "leaf_N_g_kg", "leaf_P_g_kg")
m <- z[c("observation_id", "block", "water", "cultivar", "whole_plot", "plot")]
d <- pca_data(z[cols], observation_id=z$observation_id, metadata=m)
g <- pca_design(d, treatment=c("water","cultivar"), block="block",
                design="split_plot", unit="plot", whole_plot="whole_plot",
                whole_plot_factors="water")
print(pca_design_audit(g))
stopifnot(length(unique(m$whole_plot))==8L, length(unique(m$plot))==24L)
f <- pca_experiment(d,g,ncomp=2)
try(pca_boot_plan(f,scheme="unit",confirm=TRUE))

# ---- block 20, source line 420, {r r05-v13-repeated, eval=FALSE} ----
library(pcaLab)
z <- get_case("G06")
cols <- c("yield_t_ha", "height_cm", "leaf_N_g_kg", "leaf_P_g_kg")
m <- z[c("observation_id", "trt", "plot", "day")]
d <- pca_data(z[cols], observation_id=z$observation_id, metadata=m)
g <- pca_design(d,treatment="trt",design="repeated",unit="plot",time="day")
print(pca_design_audit(g))
f <- pca_experiment(d,g,ncomp=2)
try(pca_boot_plan(f,scheme="iid",confirm=TRUE))
p <- pca_boot_plan(f,scheme="unit",confirm=TRUE)
print(p$audit)
