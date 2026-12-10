# pcaLab 0.8.0.9018 | v17 | Frozen projections, centroids and comparable levels
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r frozen-projection, eval=FALSE} ----
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
p <- pca_project_replicates(m)
head(p$observations)
p$profiles
pca_project_centroids(i)$profiles
pca_compare_levels(list(individual = i, means = m))$pairs

# ---- block 4, source line 66, {r, eval=FALSE} ----
library(pcaLab)
X <- as.matrix(iris[,1:4]); p <- prcomp(X,scale.=TRUE)
z <- scale(X[1:3,],center=p$center,scale=p$scale)
stopifnot(isTRUE(all.equal(unname(z%*%p$rotation),unname(p$x[1:3,]))))

# ---- block 5, source line 115, r ----
pca_project_replicates(fit, ncomp = fit$ncomp)

# ---- block 6, source line 132, {r, eval=FALSE} ----
library(pcaLab)
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
head(pca_project_replicates(pca_experiment(d, g, level = "means"))$observations)
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_project_replicates(pca_experiment(d, g, level = "weighted_means",
weights = w), ncomp = 1)$score_centroids
pca_project_replicates(pca_experiment(d, g, level = "means",
transform = "log1p"))$score_centroids

# ---- block 7, source line 150, r ----
pca_project_centroids(fit, weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"), ncomp = fit$ncomp)

# ---- block 8, source line 172, {r, eval=FALSE} ----
library(pcaLab)
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
pca_project_centroids(pca_experiment(d, g, ncomp = 2))$profiles
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_project_centroids(pca_experiment(d, g, ncomp = 2), weights = w)$profiles
pca_project_centroids(pca_experiment(d, g, transform = "sqrt"),
ncomp = 1)$score_centroids

# ---- block 9, source line 189, r ----
pca_compare_levels(fits, ncomp = NULL, tol = sqrt(.Machine$double.eps))

# ---- block 10, source line 213, {r, eval=FALSE} ----
library(pcaLab)
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_compare_levels(list(individual = i, means = m))$pairs
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
b <- pca_experiment(d, g, level = "weighted_means", weights = w, ncomp = 2)
pca_compare_levels(list(means = m, weighted = b), ncomp = 1)$angles
pca_compare_levels(list(raw = i, transformed = pca_experiment(d, g,
transform = "log1p", ncomp = 2)))$score_correlations

# ---- block 11, source line 233, r ----
pca_supplementary(fit, observations = NULL, variables = NULL)

# ---- block 12, source line 249, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
sup <- pca_supplementary(fit,
        observations = iris[1:3, 1:4],
        variables = cbind(ratio = iris$Petal.Length / iris$Petal.Width))
sup$observation_scores
sup$variable_correlations

# ---- block 13, source line 264, r ----
pca_group(
  fit,
  group,
  dims = c(1, 2),
  region = c("mean_chisq", "data_chisq", "bootstrap", "circle_chisq", "none"),
  level = 0.95,
  nboot = 999L,
  npoints = 200L,
  seed = NULL
)

# ---- block 14, source line 304, {r, eval=FALSE} ----
library(pcaLab)
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
grp <- pca_group(fit, iris$Species, region = "data_chisq")
grp$centroids
head(grp$regions)
# group labels remain supplementary to the unsupervised fit

# ---- block 15, source line 317, {r r05-data-registry, eval=FALSE} ----
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 16, source line 403, {r r05-v17-replicates, eval=FALSE} ----
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
f <- pca_experiment(d,g,level="means",ncomp=2)
a <- pca_project_replicates(f)
print(a$profiles); print(head(a$observations)); print(a$score_centroids)

# ---- block 17, source line 436, {r r05-v17-centroids, eval=FALSE} ----
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
i <- pca_experiment(d,g,level="individual",ncomp=2)
m <- pca_experiment(d,g,level="means",ncomp=2)
a <- pca_project_centroids(i)
print(a$profiles); print(a$score_centroids)
c <- pca_compare_levels(list(individual=i,means=m),ncomp=2)
print(c$pairs); print(c$angles)

# ---- block 18, source line 472, {r r05-v17-time, eval=FALSE} ----
library(pcaLab)
z <- get_case("G06")
cols <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
base <- z[z$day==min(z$day),]
d <- pca_data(base[cols],observation_id=base$observation_id,
              metadata=base[c("observation_id","trt","plot","day")])
f <- pca_fit(d,center=TRUE,scale=TRUE,ncomp=2)
s <- pca_supplementary(f,observations=z[cols])
print(head(s$observation_scores))
