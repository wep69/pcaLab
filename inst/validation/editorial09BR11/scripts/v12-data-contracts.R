# pcaLab 0.8.0.9018 | v12 | Data contracts, identifiers and experimental metadata
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r, eval=FALSE} ----
ex <- pca_example_agronomy(seed = 42)
X <- ex$data
meta <- ex$metadata

head(X)
head(meta)

# ---- block 4, source line 56, {r, eval=FALSE} ----
doc <- pca_doctor(
  X,
  scale = TRUE,
  nonlinear_check = TRUE
)

doc$n
doc$p
doc$missing_rate
doc$mean_abs_correlation
doc$max_abs_correlation
doc$curvature_score
doc$condition_number
doc$warnings
doc$suggestions

# ---- block 5, source line 78, {r, eval=FALSE} ----
prep <- pca_preprocess(
  X,
  center = TRUE,
  scale = TRUE,
  transform = "none",
  na_action = "fail"
)

prep$audit

# ---- block 6, source line 104, {r, eval=FALSE} ----
pca_preprocess(X, scale = FALSE)
pca_preprocess(X, scale = TRUE)
pca_preprocess(X, scale = "uv")
pca_preprocess(X, scale = "pareto")
pca_preprocess(X, scale = "range")
pca_preprocess(X, scale = "vast")

# ---- block 7, source line 115, {r, eval=FALSE} ----
scale_demo <- pca_teach_scaling(X)
scale_demo$concept
scale_demo$steps

# ---- block 8, source line 129, {r, eval=FALSE} ----
# Positive count-like or concentration-like measurements.
Xp <- abs(X) + 1

prep_log <- pca_preprocess(
  Xp,
  center = TRUE,
  scale = TRUE,
  transform = "log1p"
)

prep_sqrt <- pca_preprocess(
  Xp,
  center = TRUE,
  scale = TRUE,
  transform = "sqrt"
)

# ---- block 9, source line 156, {r, eval=FALSE} ----
w <- rep(1, nrow(X))
w[1:6] <- 0.50

fit_weighted <- pca_fit(
  X,
  method = "weighted",
  center = TRUE,
  scale = TRUE,
  ncomp = 3,
  weights = w
)

fit_weighted

# ---- block 10, source line 174, {r, eval=FALSE} ----
vw <- rep(1, ncol(X))
names(vw) <- colnames(X)
vw["yield"] <- 1.5

fit_weighted_var <- pca_fit(
  X,
  method = "weighted",
  center = TRUE,
  scale = TRUE,
  ncomp = 3,
  weights = w,
  variable_weights = vw
)

# ---- block 11, source line 198, {r, eval=FALSE} ----
library(pcaLab)
m <- data.frame(observation_id = c("p3", "p1", "p2"), block = c(2, 1, 1))
X <- matrix(c(2,4,7,3,1,5), 3, dimnames=list(c("p1","p2","p3"),c("N","P")))
d <- pca_data(X, metadata=m)
stopifnot(identical(as.character(d$metadata$observation_id), rownames(X)))

# ---- block 12, source line 225, r ----
pca_data(data, observation_id = NULL, metadata = NULL,
  variable_metadata = NULL, missing = c("keep", "fail"),
  constant = c("flag", "fail"))
print(x, ...)

# ---- block 13, source line 252, {r, eval=FALSE} ----
library(pcaLab)
d <- pca_data(iris[, 1:4])
pca_validate_data(d)
f <- pca_fit(d, scale = TRUE, ncomp = 2)

X <- matrix(1:12, 4, dimnames = list(letters[1:4], c("N", "P", "K")))
m <- data.frame(observation_id = rev(letters[1:4]), block = c(2, 2, 1, 1))
pca_data(X, metadata = m)$metadata

X[1, 1] <- NA_real_
pca_data(X, missing = "keep")$audit

# ---- block 14, source line 271, r ----
pca_validate_data(object)

# ---- block 15, source line 281, {r, eval=FALSE} ----
library(pcaLab)
pca_validate_data(pca_data(iris[, 1:4]))

X <- matrix(1:8, 4)
pca_validate_data(pca_data(X, observation_id = letters[1:4]))

X[1, 1] <- NA_real_
pca_validate_data(pca_data(X, missing = "keep"))

# ---- block 16, source line 297, r ----
pca_doctor(data, scale = TRUE, nonlinear_check = TRUE)

# ---- block 17, source line 313, {r, eval=FALSE} ----
library(pcaLab)
pca_doctor(iris[, 1:4])

# ---- block 18, source line 323, r ----
pca_preprocess(
  data,
  center = TRUE,
  scale = FALSE,
  transform = c("none", "log1p", "sqrt"),
  na_action = c("keep", "omit", "fail")
)

# ---- block 19, source line 352, {r, eval=FALSE} ----
library(pcaLab)
prep <- pca_preprocess(iris[, 1:4], center = TRUE, scale = "uv")
head(prep$data)
prep$audit

# ---- block 20, source line 363, {r r05-data-registry, eval=FALSE} ----
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 21, source line 450, {r r05-v12-keyed, eval=FALSE} ----
library(pcaLab)
g <- get_case("G01")
xcols <- c("yield_t_ha", "height_cm", "leaf_N_g_kg", "leaf_P_g_kg")
m <- g[c("observation_id", "trt", "rep")]
m <- m[rev(seq_len(nrow(m))), ]
d <- pca_data(g[xcols], observation_id=g$observation_id, metadata=m)
stopifnot(identical(as.character(d$metadata$trt), as.character(g$trt)))
pca_validate_data(d)

# ---- block 22, source line 471, {r r05-v12-missing, eval=FALSE} ----
library(pcaLab)
g <- get_case("G01")
xcols <- c("yield_t_ha", "height_cm", "leaf_N_g_kg", "leaf_P_g_kg")
X <- g[xcols]
X[c(2,5,12), 1] <- NA_real_
X[c(4,8), 3] <- NA_real_
m <- g[c("observation_id", "trt", "rep")]
d <- pca_data(X, observation_id=g$observation_id, metadata=m, missing="keep")
print(d$audit)
stopifnot(sum(d$audit$missing)==5L, nrow(d$data)==24L)
try(pca_data(X, observation_id=g$observation_id, metadata=m, missing="fail"))
bad <- m; bad$observation_id[2] <- bad$observation_id[1]
try(pca_data(g[xcols], observation_id=g$observation_id, metadata=bad))

# ---- block 23, source line 501, {r r05-v12-supplementary, eval=FALSE} ----
library(pcaLab)
g <- get_case("G07")
xcols <- c("N_g_kg", "P_g_kg", "K_g_kg", "Ca_g_kg", "Mg_g_kg")
vm <- data.frame(variable_id=xcols, unit=rep("g/kg", length(xcols)))
d <- pca_data(g[xcols], observation_id=g$observation_id,
              metadata=g[c("observation_id", "yield_t_ha")],
              variable_metadata=vm)
f <- pca_fit(d, center=TRUE, scale=TRUE, ncomp=2)
z <- pca_supplementary(f, variables=cbind(yield=g$yield_t_ha))
print(z$variable_correlations)
