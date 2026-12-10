# pcaLab 0.8.0.9018 | v14 | Individual PCA and observed treatment profiles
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
X <- matrix(c(2,4,3,7,5,8,4,1,3,9,2,6), 3)
Z <- scale(X, center=TRUE, scale=FALSE)
stopifnot(qr(Z)$rank <= nrow(X)-1)

# ---- block 5, source line 113, r ----
pca_experiment(data, design, level = "individual", method = "classical",
  center = TRUE, scale = TRUE, ncomp = NULL,
  transform = c("none", "log1p", "sqrt"), weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"),
  formula = NULL, random = character(),
  marginal_weights = c("equal", "proportional"), at = list())

# ---- block 6, source line 150, {r, eval=FALSE} ----
library(pcaLab)
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_experiment(d, pca_design(d, "trt"), ncomp = 2)
head(pca_experiment_scores(f))

m <- expand.grid(trt = c("A", "B", "C"), block = 1:3)
m$observation_id <- paste0("plot", seq_len(nrow(m)))
X <- cbind(yield = seq_len(nrow(m)), height = c(3, 5, 4, 6, 2, 8, 7, 9, 1))
d <- pca_data(X, observation_id = m$observation_id, metadata = m)
pca_experiment(d, pca_design(m[9:1, ], "trt", "block", "RCBD"))

m <- data.frame(observation_id = letters[1:6], trt = rep(c("A", "B"), each = 3),
                plot = rep(1:2, each = 3), day = rep(1:3, 2))
d <- pca_data(cbind(y = 1:6, z = c(2, 4, 3, 6, 5, 8)),
              observation_id = m$observation_id, metadata = m)
f <- pca_experiment(d, pca_design(d, "trt", unit = "plot", time = "day",
                                 design = "repeated"))
f$extra$experiment$n_units

# Arithmetic treatment means; compare to individual geometry separately.
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
pca_experiment(d, pca_design(d, "trt"), level = "means")

# Explicit within-cell weights.
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_experiment(d, pca_design(d, "trt"), level = "weighted_means", weights = w)

if (requireNamespace("emmeans", quietly = TRUE)) {
  pca_experiment(d, pca_design(d, "trt"), level = "adjusted_means",
                 formula = ~ trt)
}

# ---- block 7, source line 191, r ----
pca_aggregate(data, design, weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"))

# ---- block 8, source line 210, {r, eval=FALSE} ----
library(pcaLab)
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
pca_aggregate(d, pca_design(d, "trt"))$data$data

m <- data.frame(observation_id = letters[1:6], trt = rep(LETTERS[1:3], each=2),
                w = c(1, 3, 2, 1, 4, 1))
d <- pca_data(cbind(y=1:6, z=c(2,5,3,9,8,4)), observation_id=m$observation_id,
              metadata=m)
pca_aggregate(d, pca_design(d,"trt"), weights="w")$membership

m$unit <- c("u1", "u1", "u2", "u3", "u4", "u5")
d <- pca_data(d$data, metadata=m)
pca_aggregate(d, pca_design(d,"trt",unit="unit"), unit_policy="equal_units")$groups

# ---- block 9, source line 232, r ----
pca_experiment_scores(fit)

# ---- block 10, source line 242, {r, eval=FALSE} ----
library(pcaLab)
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_experiment(d, pca_design(d, "trt"), ncomp = 2)
head(pca_experiment_scores(f))

m <- expand.grid(trt = c("A", "B"), block = 1:3)
m$observation_id <- letters[1:6]
d <- pca_data(cbind(y = 1:6, z = c(1, 4, 3, 2, 6, 5)),
              observation_id = m$observation_id, metadata = m)
f <- pca_experiment(d, pca_design(m[6:1, ], "trt", "block", "RCBD"))
pca_experiment_scores(f)

m$plot <- rep(1:2, each = 3); m$trt <- rep(c("A", "B"), each = 3)
m$day <- rep(1:3, 2)
d <- pca_data(d$data, metadata = m)
f <- pca_experiment(d, pca_design(d, "trt", unit = "plot", time = "day",
                                 design = "repeated"))
table(pca_experiment_scores(f)$.pca_unit_id)

# Scores of observed treatment profiles, not individual replicates.
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
pca_experiment_scores(pca_experiment(d, pca_design(d, "trt"), level = "means"))

# ---- block 11, source line 273, {r r05-data-registry, eval=FALSE} ----
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 12, source line 367, {r r05-v14-individual, eval=FALSE} ----
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols], observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
f <- pca_experiment(d,g,level="individual",ncomp=2)
print(head(pca_experiment_scores(f)))
Z <- scale(as.matrix(z[cols])); B <- do.call(rbind,lapply(seq_len(nrow(z)),
  function(i) colMeans(Z[z$trt==z$trt[i],,drop=FALSE])))
W <- Z-B
stopifnot(max(abs(crossprod(Z)-crossprod(B)-crossprod(W)))<1e-9)
print(c(within=sum(W^2)/sum(Z^2),between=sum(B^2)/sum(Z^2)))

# ---- block 13, source line 400, {r r05-v14-means, eval=FALSE} ----
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols], observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
a <- pca_aggregate(d,g)
f <- pca_experiment(d,g,level="means",ncomp=2)
print(a$groups); print(a$data$data); print(pca_experiment_scores(f))
stopifnot(nrow(a$data$data)==5L, qr(scale(a$data$data))$rank<=4L)

# ---- block 14, source line 434, {r r05-v14-weighted, eval=FALSE} ----
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
a <- pca_aggregate(d,g); w <- pca_aggregate(d,g,weights="weight")
print(w$data$data-a$data$data)
print(head(w$membership))
f <- pca_experiment(d,g,level="weighted_means",weights="weight",ncomp=2)
print(pca_experiment_scores(f))
