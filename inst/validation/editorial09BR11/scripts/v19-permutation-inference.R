# pcaLab 0.8.0.9018 | v19 | Permutation inference and variable associations
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 51, {r, eval=FALSE} ----
ptest <- pca_test(
  fit,
  nperm = 999,
  alpha = 0.05,
  variable_tests = TRUE,
  adjust = "BH",
  seed = 42
)

ptest$global
ptest$axes

# ---- block 4, source line 75, {r, eval=FALSE} ----
pca_table(
  fit,
  type = "inference_global",
  inference = ptest
)

pca_table(
  fit,
  type = "inference_axes",
  inference = ptest
)

# ---- block 5, source line 91, {r, eval=FALSE} ----
pca_plot(
  fit,
  type = "inference_axes",
  inference = ptest
)

# ---- block 6, source line 111, {r, eval=FALSE} ----
library(pcaLab)
B <- 999; exceed <- 4
(exceed+1)/(B+1) # finite simulation resolution

# ---- block 7, source line 138, r ----
pca_test(
  x,
  nperm = 999L,
  alpha = 0.05,
  variable_tests = TRUE,
  adjust = "BH",
  seed = NULL
)

# ---- block 8, source line 170, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
tst <- pca_test(fit, nperm = 49, seed = 1)
tst$global
tst$axes

# ---- block 9, source line 183, r ----
pca_associate(
  fit,
  test = NULL,
  boot = NULL,
  alpha = 0.05,
  min_sign_stability = 0.8
)

# ---- block 10, source line 211, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
bt <- pca_boot(fit, nboot = 30, seed = 1)
head(pca_associate(fit, boot = bt))

# ---- block 11, source line 223, r ----
pca_boot(
  fit,
  nboot = 999L,
  refit = c("same", "classical"),
  conf = 0.95,
  seed = NULL
)

# ---- block 12, source line 251, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
bt <- pca_boot(fit, nboot = 50, seed = 1)
bt$eigenvalue_ci
bt$sign_stability

# ---- block 13, source line 264, r ----
pca_stability(
  fit,
  nboot = 500L,
  kmax = min(fit$ncomp, 10L),
  seed = NULL,
  refit = c("same", "classical")
)

# ---- block 14, source line 293, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
st <- pca_stability(fit, nboot = 40, seed = 1)
st$summary

# ---- block 15, source line 304, {r r06-data-registry, eval=FALSE} ----
read_r06 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 16, source line 390, {r r06-19-test, eval=FALSE} ----
g7 <- read_r06("G07")
X <- as.matrix(g7[c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")])
rownames(X) <- g7$observation_id
f <- pca_fit(X, center=TRUE, scale=TRUE, ncomp=2)
tst <- pca_test(f, nperm=999, alpha=.05, variable_tests=TRUE,
                adjust="BH", seed=90613)
print(tst$global); print(tst$axes)
stopifnot(all(tst$global$p_value > 0))
stopifnot(all(tst$variable_index_q >= tst$variable_index_p-1e-12))

# ---- block 17, source line 434, {r r06-19-design-boundary, eval=FALSE} ----
g2 <- read_r06("G02")
X2 <- as.matrix(g2[c("V1","V2","V3","V4")])
meta <- g2[c("observation_id","trt","block")]
d2 <- pca_data(X2, observation_id=meta$observation_id, metadata=meta)
design2 <- pca_design(d2, "trt", "block", design="RCBD")
f2 <- pca_experiment(d2, design2, level="individual", ncomp=2)
refusal <- try(pca_test(f2, nperm=19), silent=TRUE)
stopifnot(inherits(refusal, "try-error"))
print(pca_ncomp(f2, methods=c("scree","cumulative"))$recommendations)

# ---- block 18, source line 454, {r r06-19-associate, eval=FALSE} ----
stopifnot(identical(rownames(tst$variable_index_q), rownames(f$loadings)))
k <- f$ncomp
# Only compare absolute loadings when both fits describe the same geometry.
stopifnot(max(abs(abs(f$loadings) - abs(tst$loadings[,seq_len(k),drop=FALSE]))) < 1e-6)
legacy <- pca_boot(f, nboot=199, seed=90613)
a0 <- pca_associate(f)
a1 <- pca_associate(f, test=tst, boot=legacy, alpha=.05,
                    min_sign_stability=.80)
print(a0); print(a1)
