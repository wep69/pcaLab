# pcaLab 0.8.0.9018 | v15 | Model-adjusted means and incomplete blocks
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r adjusted-profiles, eval=FALSE} ----
m <- expand.grid(trt = LETTERS[1:3], block = 1:4)
m <- m[-1, ]
m$observation_id <- paste0("p", seq_len(nrow(m)))
d <- pca_data(cbind(y = seq_len(nrow(m))^2, z = sin(seq_len(nrow(m)))),
              observation_id = m$observation_id, metadata = m)
g <- pca_design(d, "trt", "block", "RCBD")
f <- pca_experiment(d, g, level = "adjusted_means", formula = ~ trt + block)
pca_experiment_scores(f)
f$extra$adjustment$means

# ---- block 4, source line 63, {r, eval=FALSE} ----
library(pcaLab)
m <- expand.grid(trt=factor(LETTERS[1:3]), block=factor(1:4))
m$y <- c(2,3,5)[m$trt] + c(-1,0,1,2)[m$block]
m <- m[-1, ]
fit <- lm(y ~ trt + block, data=m)
new <- expand.grid(trt=levels(m$trt),block=levels(m$block))
tapply(predict(fit,newdata=new),new$trt,mean)
tapply(m$y,m$trt,mean)

# ---- block 5, source line 116, r ----
pca_adjusted_means(data, design, formula, random = character(),
  marginal_weights = c("equal", "proportional"), at = list())

# ---- block 6, source line 139, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("emmeans", quietly = TRUE)) {
  m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
  d <- pca_data(iris[,1:4], metadata=m)
  pca_adjusted_means(d, pca_design(d,"trt"), ~trt)$data$data
  m$cov <- rep(1:50,3)
  d <- pca_data(d$data, metadata=m)
  pca_adjusted_means(d,pca_design(d,"trt"),~trt+cov,at=list(cov=25))$means
  m <- expand.grid(trt=LETTERS[1:3], block=1:4); m <- m[-1,]
  m$observation_id <- paste0("p",seq_len(nrow(m)))
  d <- pca_data(cbind(y=seq_len(nrow(m))^2,z=sin(seq_len(nrow(m)))),
                observation_id=m$observation_id,metadata=m)
  pca_adjusted_means(d,pca_design(d,"trt","block","RCBD"),~trt+block)$data$data
}

# ---- block 7, source line 161, r ----
pca_experiment(data, design, level = "individual", method = "classical",
  center = TRUE, scale = TRUE, ncomp = NULL,
  transform = c("none", "log1p", "sqrt"), weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"),
  formula = NULL, random = character(),
  marginal_weights = c("equal", "proportional"), at = list())

# ---- block 8, source line 198, {r, eval=FALSE} ----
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

# ---- block 9, source line 238, {r r05-data-registry, eval=FALSE} ----
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 10, source line 312, {r r05-v15-balanced, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("emmeans", quietly=TRUE)) {
 z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
 d <- pca_data(z[cols],observation_id=z$observation_id,
               metadata=z[c("observation_id","trt","block","weight")])
 g <- pca_design(d,"trt",block="block",design="RCBD")
 a <- pca_aggregate(d,g)
 m <- pca_adjusted_means(d,g,formula=~trt+block,marginal_weights="equal")
 ix <- match(a$groups$trt,m$groups$trt)
 stopifnot(!anyNA(ix), max(abs(a$data$data-m$data$data[ix,]))<1e-8)
 f <- pca_experiment(d,g,level="adjusted_means",formula=~trt+block,ncomp=2)
 print(pca_experiment_scores(f))
}

# ---- block 11, source line 368, {r r05-v15-incomplete, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("emmeans", quietly=TRUE)) {
 z <- get_case("G03"); cols <- c("V1","V2","V3","V4")
 d <- pca_data(z[cols],observation_id=z$observation_id,
               metadata=z[c("observation_id","trt","block","weight")])
 g <- pca_design(d,"trt",block="block",design="RCBD")
 H <- model.matrix(~factor(trt)+factor(block),data=z)
 stopifnot(qr(H)$rank==ncol(H), nrow(H)-ncol(H)==15L)
 m <- pca_adjusted_means(d,g,~trt+block,marginal_weights="equal")
 print(m$means); print(m$diagnostics)
 f <- pca_experiment(d,g,level="adjusted_means",formula=~trt+block,ncomp=2)
 print(pca_experiment_scores(f))
}

# ---- block 12, source line 398, {r r05-v15-disconnected, eval=FALSE} ----
library(pcaLab)
z <- get_case("G02")
z <- z[(z$trt %in% c("T1","T2") & z$block %in% c("B1","B2","B3")) |
       (z$trt %in% c("T3","T4","T5") & z$block %in% c("B4","B5","B6")),]
cols <- c("V1","V2","V3","V4")
H <- model.matrix(~factor(trt)+factor(block),data=z)
stopifnot(qr(H)$rank<ncol(H))
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
if (requireNamespace("emmeans",quietly=TRUE)) {
 stopifnot(inherits(try(pca_adjusted_means(d,g,~trt+block),silent=TRUE),"try-error"))
}

# ---- block 13, source line 466, {r r05-v15-reference-grid, eval=FALSE} ----
library(pcaLab)
z <- get_case("G03"); cols <- c("V1","V2","V3","V4")
z$trt <- factor(z$trt); z$block <- factor(z$block)
H <- model.matrix(~trt+block,z)
G <- expand.grid(trt=levels(z$trt),block=levels(z$block))
G$trt <- factor(G$trt,levels=levels(z$trt)); G$block <- factor(G$block,levels=levels(z$block))
Hg <- model.matrix(~trt+block,G)
stopifnot(identical(colnames(H),colnames(Hg)))
coef <- qr.coef(qr(H),as.matrix(z[cols]))
L <- rowsum(Hg,G$trt)/as.vector(table(G$trt))
reference <- L %*% coef
if (requireNamespace("emmeans",quietly=TRUE)) {
 d <- pca_data(z[cols],observation_id=z$observation_id,
               metadata=z[c("observation_id","trt","block","weight")])
 g <- pca_design(d,"trt",block="block",design="RCBD")
 a <- pca_adjusted_means(d,g,~trt+block,marginal_weights="equal")
 k <- match(as.character(a$groups$trt),rownames(reference))
 stopifnot(!anyNA(k),max(abs(a$data$data-reference[k,]))<1e-8)
}
