# pcaLab 0.8.0.9018 | v18 | Dimensionality selection and validation leakage
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r, eval=FALSE} ----
selection <- pca_ncomp(
  fit,
  methods = "all",
  cumulative_threshold = 0.90,
  nperm = 499,
  nboot = 250,
  seed = 42
)

selection$recommendations
selection$consensus
selection$disagreement_range
selection$caution

# ---- block 4, source line 65, {r, eval=FALSE} ----
pca_plot(fit, type = "scree")

# ---- block 5, source line 73, {r, eval=FALSE} ----
pca_plot(fit, type = "cumulative")

# ---- block 6, source line 87, {r, eval=FALSE} ----
bs <- pca_broken_stick(ncol(X))
bs

# ---- block 7, source line 98, {r, eval=FALSE} ----
pa_normal <- pca_parallel(
  fit,
  nperm = 999,
  null = "normal",
  seed = 42
)

pa_normal$k

# ---- block 8, source line 111, {r, eval=FALSE} ----
pa_perm <- pca_parallel(
  fit,
  nperm = 999,
  null = "permutation",
  seed = 42
)

pa_perm$k

# ---- block 9, source line 126, {r, eval=FALSE} ----
cv <- pca_cv(
  fit,
  kmax = 6,
  repeats = 30,
  holdout = 0.10,
  seed = 42
)

cv$k
cv$table

# ---- block 10, source line 163, {r, eval=FALSE} ----
pca_plot(
  fit,
  type = "dimension_selection",
  selection = selection
)

# ---- block 11, source line 187, {r, eval=FALSE} ----
library(pcaLab)
p <- 5
b <- sapply(1:p,function(k) sum(1/(k:p))/p)
stopifnot(abs(sum(b)-1)<1e-12)
b

# ---- block 12, source line 232, r ----
pca_ncomp(
  x,
  methods = "all",
  cumulative_threshold = 0.9,
  nperm = 199L,
  nboot = 100L,
  cv_folds = 5L,
  seed = NULL
)

# ---- block 13, source line 270, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE)
sel <- pca_ncomp(fit, methods = c("scree", "cumulative", "broken_stick"),
                 nperm = 19, nboot = 20, seed = 1)
sel$recommendations
sel$consensus

# ---- block 14, source line 284, r ----
pca_parallel(
  x,
  nperm = 499L,
  quantile = 0.95,
  null = c("permutation", "normal"),
  seed = NULL
)

# ---- block 15, source line 312, {r, eval=FALSE} ----
library(pcaLab)
# Horn parallel analysis with independent Gaussian reference variables
pa <- pca_parallel(iris[, 1:4], nperm = 49, null = "normal", seed = 1)
pa$k
# Column-wise permutation parallel analysis
pa <- pca_parallel(iris[, 1:4], nperm = 49, null = "permutation", seed = 1)
pa$k

# ---- block 16, source line 327, r ----
pca_cv(x, kmax = NULL, repeats = 20L, holdout = 0.1, seed = NULL)

# ---- block 17, source line 349, {r, eval=FALSE} ----
library(pcaLab)
cv <- pca_cv(iris[, 1:4], kmax = 4, repeats = 5, seed = 1)
cv$table
cv$k

# ---- block 18, source line 361, r ----
pca_broken_stick(p)

# ---- block 19, source line 371, {r, eval=FALSE} ----
library(pcaLab)
bs <- pca_broken_stick(8)
bs
sum(bs)  # proportions sum to one

# ---- block 20, source line 382, {r r06-data-registry, eval=FALSE} ----
read_r06 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 21, source line 444, {r r06-18-dimensions, eval=FALSE} ----
g7 <- read_r06("G07")
traits7 <- c("N_g_kg", "P_g_kg", "K_g_kg", "Ca_g_kg", "Mg_g_kg")
X7 <- as.matrix(g7[traits7]); rownames(X7) <- g7$observation_id
f7 <- pca_fit(X7, center=TRUE, scale=TRUE, ncomp=2)
sel7 <- pca_ncomp(f7, methods=c("scree", "cumulative", "kaiser",
  "broken_stick", "parallel", "permutation"), cumulative_threshold=.90,
  nperm=399, seed=90613)
print(sel7$recommendations)
pa7 <- pca_parallel(f7, nperm=399, null="permutation", seed=90613)
print(data.frame(root=pa7$observed, upper=pa7$null_upper,
                 pass=pa7$observed > pa7$null_upper))

# ---- block 22, source line 507, {r r06-18-cv, eval=FALSE} ----
cv7 <- pca_cv(f7, kmax=4, repeats=30, holdout=.1, seed=90613)
print(cv7$table)
print(colSums(is.finite(cv7$replicate_mse)))
# Complete independent training split and partial prediction of Mg.
set.seed(90613)
train <- sample(seq_len(nrow(X7)), 50)
ref <- prcomp(X7[train, , drop=FALSE], center=TRUE, scale.=TRUE)
ztest <- scale(X7[-train, , drop=FALSE], center=ref$center, scale=ref$scale)
errs <- sapply(1:4, function(k) {
  W <- ref$rotation[, seq_len(k), drop=FALSE]
  full <- ztest %*% W %*% t(W)
  Wo <- W[-5, , drop=FALSE]
  if (qr(Wo)$rank < k) return(c(full=mean((ztest-full)^2), Mg=NA))
  scores <- t(qr.solve(Wo, t(ztest[, -5, drop=FALSE])))
  pred <- drop(scores %*% t(W[5, , drop=FALSE]))
  c(full=mean((ztest-full)^2), Mg=mean((ztest[,5]-pred)^2))
})
print(errs)

# ---- block 23, source line 549, {r r06-18-highdim, eval=FALSE} ----
g12 <- read_r06("G12")
X12 <- as.matrix(g12[setdiff(names(g12), "observation_id")])
rownames(X12) <- g12$observation_id
f12 <- pca_fit(X12, center=TRUE, scale=TRUE, ncomp=3)
stopifnot(qr(scale(X12))$rank <= nrow(X12)-1)
print(pca_ncomp(f12, methods=c("cumulative", "kaiser", "broken_stick", "rmt"))$recommendations)
