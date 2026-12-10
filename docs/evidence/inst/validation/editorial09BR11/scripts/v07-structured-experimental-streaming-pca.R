# pcaLab 0.8.0.9018 | v07 | Structured PCA: ASCA, Multiblock Integration, and Incremental Workflows
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 15, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 21, {r legacy-1, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 66, {r r04-registry, eval=FALSE} ----
library(pcaLab)
root <- system.file("validation", "editorial09BR01", package="pcaLab")
stopifnot(nzchar(root))
registry <- read.csv(file.path(root,"dataset_registry.csv"), stringsAsFactors=FALSE)
get_case <- function(id) {
  r <- registry[registry$dataset==id,,drop=FALSE]
  stopifnot(nrow(r)==1L)
  d <- read.csv(file.path(root,"datasets",r$file),stringsAsFactors=FALSE)
  vars <- strsplit(r$response_columns,";",fixed=TRUE)[[1L]]
  list(data=d, x=as.matrix(d[,vars,drop=FALSE]), registry=r)
}

# ---- block 4, source line 86, {r experimental-means} ----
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

# ---- block 5, source line 107, {r legacy-2, eval=FALSE} ----
set.seed(6001)
design <- expand.grid(
  cultivar = factor(c("C1", "C2", "C3")),
  nitrogen = factor(c("N0", "N80", "N160")),
  block = factor(1:5)
)

n_asca <- nrow(design)
cv_eff <- c(C1 = -0.6, C2 = 0.2, C3 = 0.8)[design$cultivar]
n_eff <- c(N0 = -1.0, N80 = 0.2, N160 = 0.9)[design$nitrogen]
int_eff <- ifelse(
  design$cultivar == "C3" & design$nitrogen == "N160",
  0.8,
  0
)

Yasca <- cbind(
  height = 100 + 8 * cv_eff + 10 * n_eff + 3 * int_eff + rnorm(n_asca, 0, 3),
  biomass = 2.0 + 0.25 * cv_eff + 0.45 * n_eff + 0.18 * int_eff + rnorm(n_asca, 0, 0.15),
  yield = 3.5 + 0.35 * cv_eff + 0.60 * n_eff + 0.30 * int_eff + rnorm(n_asca, 0, 0.20),
  chlorophyll = 42 + 2 * cv_eff + 4 * n_eff - 1.5 * int_eff + rnorm(n_asca, 0, 1.2),
  protein = 11 + 0.5 * cv_eff + 0.9 * n_eff + rnorm(n_asca, 0, 0.5)
)

# ---- block 6, source line 135, {r legacy-3, eval=FALSE} ----
asca <- pca_asca(
  data = Yasca,
  formula = ~ cultivar * nitrogen + block,
  design = design,
  ncomp = 2,
  scale = TRUE,
  nperm = 999,
  seed = 6001,
  permutation_blocks = "block",
  exchangeable = TRUE
)

asca$effect_ss
asca$residual_ss
asca$effect_p

# ---- block 7, source line 155, {r legacy-4, eval=FALSE} ----
nitrogen_asca_pca <- asca$pca[["nitrogen"]]

pca_plot(
  nitrogen_asca_pca,
  type = "loadings",
  component = 1
)

# ---- block 8, source line 179, {r legacy-5, eval=FALSE} ----
set.seed(6002)
n_block <- 90
latent_block <- rnorm(n_block)

soil <- cbind(
  pH = 6.0 + 0.25 * latent_block + rnorm(n_block, 0, 0.15),
  organic_matter = 25 + 4 * latent_block + rnorm(n_block, 0, 2),
  available_P = 18 + 5 * latent_block + rnorm(n_block, 0, 3),
  exchangeable_K = 0.35 + 0.05 * latent_block + rnorm(n_block, 0, 0.03)
)

plant <- cbind(
  height = 100 + 12 * latent_block + rnorm(n_block, 0, 5),
  biomass = 2.2 + 0.35 * latent_block + rnorm(n_block, 0, 0.18),
  yield = 3.8 + 0.50 * latent_block + rnorm(n_block, 0, 0.25)
)

spectral_block <- cbind(
  NDVI = 0.65 + 0.06 * latent_block + rnorm(n_block, 0, 0.025),
  PRI = 0.04 - 0.01 * latent_block + rnorm(n_block, 0, 0.006),
  red_edge = 715 + 5 * latent_block + rnorm(n_block, 0, 2)
)

# ---- block 9, source line 206, {r legacy-6, eval=FALSE} ----
fit_mb <- pca_multiblock(
  blocks = list(
    soil = soil,
    plant = plant,
    spectral = spectral_block
  ),
  ncomp = 3,
  block_scale = "frobenius",
  center = TRUE,
  scale = TRUE
)

fit_mb
fit_mb$extra$block_scaling
fit_mb$extra$block_contributions

# ---- block 10, source line 226, {r legacy-7, eval=FALSE} ----
pca_plot(
  fit_mb,
  type = "scores",
  dims = c(1, 2)
)

# ---- block 11, source line 246, {r legacy-8, eval=FALSE} ----
set.seed(6003)
stream_sim <- pca_simulate(
  n = 1000,
  p = 20,
  rank = 4,
  noise = 0.40,
  seed = 6003
)

Xstream <- stream_sim$data

# ---- block 12, source line 261, {r legacy-9, eval=FALSE} ----
state <- pca_incremental_init(
  p = ncol(Xstream),
  center = TRUE,
  scale = TRUE
)

# ---- block 13, source line 271, {r legacy-10, eval=FALSE} ----
batch_id <- split(
  seq_len(nrow(Xstream)),
  ceiling(seq_len(nrow(Xstream)) / 100)
)

for (ii in batch_id) {
  state <- pca_incremental_update(
    state,
    Xstream[ii, , drop = FALSE]
  )
}

# ---- block 14, source line 287, {r legacy-11, eval=FALSE} ----
fit_inc <- pca_incremental_finalize(
  state,
  ncomp = 5
)

fit_inc
pca_table(fit_inc, type = "loadings")

# ---- block 15, source line 303, {r legacy-12, eval=FALSE} ----
fit_full_stream <- pca_fit(
  Xstream,
  method = "classical",
  center = TRUE,
  scale = TRUE,
  ncomp = 5
)

cmp_stream <- pca_compare(
  list(
    batch = fit_full_stream,
    incremental = fit_inc
  ),
  ncomp = 5
)

cmp_stream$subspace_angles

# ---- block 16, source line 355, {r adjusted-profiles, eval=FALSE} ----
m <- expand.grid(trt = LETTERS[1:3], block = 1:4)
m <- m[-1, ]
m$observation_id <- paste0("p", seq_len(nrow(m)))
d <- pca_data(cbind(y = seq_len(nrow(m))^2, z = sin(seq_len(nrow(m)))),
              observation_id = m$observation_id, metadata = m)
g <- pca_design(d, "trt", "block", "RCBD")
f <- pca_experiment(d, g, level = "adjusted_means", formula = ~ trt + block)
pca_experiment_scores(f)
f$extra$adjustment$means

# ---- block 17, source line 373, {r legacy-13, eval=FALSE} ----
# Keyed design and shared-scale within/between decomposition
m <- data.frame(observation_id=letters[1:6], trt=rep(1:2,each=3),
                plot=rep(1:2,each=3), day=rep(1:3,2))
d <- pca_data(cbind(y=1:6,z=c(4,2,7,5,8,9)),
              observation_id=m$observation_id,metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
w <- pca_within_between(d,g)
w$ss

# ---- block 18, source line 390, {r frozen-projection, eval=FALSE} ----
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

# ---- block 19, source line 440, r ----
pca_multiblock(
  blocks,
  ncomp = NULL,
  block_scale = c("frobenius", "first_singular", "none"),
  center = TRUE,
  scale = FALSE,
  transform = "none"
)

# ---- block 20, source line 472, {r legacy-14, eval=FALSE} ----
library(pcaLab)
set.seed(2)
soil <- matrix(rnorm(60 * 4), 60, 4)
climate <- matrix(rnorm(60 * 3), 60, 3)
mb <- pca_multiblock(list(soil = soil, climate = climate),
                     block_scale = "frobenius", ncomp = 2)
mb$extra$block_contributions

# ---- block 21, source line 487, r ----
pca_incremental_init(p, center = TRUE, scale = FALSE)

# ---- block 22, source line 501, {r legacy-15, eval=FALSE} ----
library(pcaLab)
# Streaming PCA over three chunks
set.seed(9)
X <- matrix(rnorm(600), 150, 4)
st <- pca_incremental_init(4, center = TRUE, scale = TRUE)
st <- pca_incremental_update(st, X[1:50, ])
st <- pca_incremental_update(st, X[51:100, ])
st <- pca_incremental_update(st, X[101:150, ])
fit <- pca_incremental_finalize(st, ncomp = 2)
fit$eigenvalues

# ---- block 23, source line 519, r ----
pca_incremental_update(state, batch)

# ---- block 24, source line 530, {r legacy-16, eval=FALSE} ----
library(pcaLab)
st <- pca_incremental_init(3, center = TRUE)
st <- pca_incremental_update(st, matrix(rnorm(30), 10, 3))
st$n

# ---- block 25, source line 542, r ----
pca_incremental_finalize(state, ncomp = NULL)

# ---- block 26, source line 555, {r legacy-17, eval=FALSE} ----
library(pcaLab)
st <- pca_incremental_init(3, center = TRUE)
st <- pca_incremental_update(st, matrix(rnorm(60), 20, 3))
fit <- pca_incremental_finalize(st, ncomp = 2)
fit$loadings

# ---- block 27, source line 611, {r r04-factorial, eval=FALSE} ----
g <- get_case("G04")
z <- scale(g$x); d <- g$data
mean_rows <- function(x,id) {
  mm <- rowsum(x,id)/as.vector(table(id))
  mm[match(id,rownames(mm)),,drop=FALSE]
}
a <- mean_rows(z,d$N_level)
b <- mean_rows(z,d$water)
cell <- mean_rows(z,interaction(d$N_level,d$water,drop=TRUE))
ab <- cell-a-b
res <- z-cell
s <- c(N=sum(a^2),Water=sum(b^2),Interaction=sum(ab^2),Residual=sum(res^2))
s; stopifnot(abs(sum(s)-sum(z^2))<1e-9)
meta <- transform(d,N_level=factor(N_level),water=factor(water),
                  treatment=interaction(N_level,water,drop=TRUE))
obj <- pca_data(g$x,observation_id=d$observation_id,metadata=meta)
contract <- pca_design(obj,c("N_level","water"),design="factorial")
as <- pca_asca(obj,~N_level*water,contract,scale=TRUE,ncomp=2,nperm=0)
str(as,max.level=1)

# ---- block 28, source line 657, {r r04-blocks, eval=FALSE} ----
g <- get_case("G07"); x <- g$x
rownames(x) <- g$data$observation_id
blocks <- list(NPK=x[,1:3],CaMg=x[,4:5])
stopifnot(identical(rownames(blocks$NPK),rownames(blocks$CaMg)))
mb <- pca_multiblock(blocks,ncomp=2,block_scale="frobenius",scale=TRUE)
mb$extra$block_contributions
stopifnot(max(abs(colSums(mb$extra$block_contributions)-1))<1e-8)
mb_none <- pca_multiblock(blocks,ncomp=2,block_scale="none",scale=TRUE)
mb_none$extra$block_contributions

# ---- block 29, source line 689, {r r04-stream, eval=FALSE} ----
g <- get_case("G07"); x <- g$x
state <- pca_incremental_init(ncol(x),center=TRUE,scale=FALSE)
for(i in split(seq_len(nrow(x)),rep(1:6,each=12))) {
  state <- pca_incremental_update(state,x[i,,drop=FALSE])
}
stopifnot(isTRUE(all.equal(unname(state$M2/(state$n-1)),unname(cov(x)),tolerance=1e-10)))
f <- pca_incremental_finalize(state,ncomp=ncol(x))
stopifnot(isTRUE(all.equal(as.numeric(f$eigenvalues),eigen(cov(x),symmetric=TRUE,only.values=TRUE)$values,tolerance=1e-8)))
stopifnot(nrow(f$scores)==0)

# ---- block 30, source line 741, {r r04c-factorial-estimability, eval=FALSE} ----
g <- get_case("G04")
m <- transform(g$data, N_level=factor(N_level), water=factor(water))
D <- model.matrix(~N_level*water,m)
keep <- !(m$N_level==levels(m$N_level)[1] & m$water==levels(m$water)[1])
m2 <- m[keep,,drop=FALSE]
D2 <- model.matrix(~N_level*water,m2)
Da <- model.matrix(~N_level+water,m2)
print(rbind(full=c(columns=ncol(D),rank=qr(D)$rank),
            missing_cell=c(columns=ncol(D2),rank=qr(D2)$rank),
            additive=c(columns=ncol(Da),rank=qr(Da)$rank)))

# ---- block 31, source line 778, {r r04c-block-duplication, eval=FALSE} ----
x <- get_case("G07")$x
A <- scale(x[,1:3]); B <- scale(x[,4:5])
G <- function(z) tcrossprod(z)/sum(z^2)
stopifnot(max(abs(G(A)-G(cbind(A,A))))<1e-10)
print(max(abs(G(A)-G(cbind(A,A[,1])))))
print(eigen(G(A)+G(B),symmetric=TRUE,only.values=TRUE)$values[1:3])
