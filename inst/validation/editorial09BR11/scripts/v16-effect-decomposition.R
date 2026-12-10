# pcaLab 0.8.0.9018 | v16 | ASCA and within-between experimental decomposition
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r, eval=FALSE} ----
# Keyed design and shared-scale within/between decomposition
m <- data.frame(observation_id=letters[1:6], trt=rep(1:2,each=3),
                plot=rep(1:2,each=3), day=rep(1:3,2))
d <- pca_data(cbind(y=1:6,z=c(4,2,7,5,8,9)),
              observation_id=m$observation_id,metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
w <- pca_within_between(d,g)
w$ss

# ---- block 4, source line 62, {r, eval=FALSE} ----
library(pcaLab)
X <- cbind(c(1,2,5,7), c(4,5,1,2))
u <- c(1,1,2,2)
B <- rowsum(X,u)/as.vector(table(u))
W <- X-B[u,]
stopifnot(max(abs(W+B[u,]-X))<1e-12)

# ---- block 5, source line 90, r ----
pca_asca(data, formula, design, ncomp = 2L, scale = FALSE,
  nperm = 0L, seed = NULL,
  engine = c("auto", "asca", "asca_plus", "rm_asca_plus"),
  ss_type = c("III", "I", "II"), random = character(),
  permutation_blocks = NULL, exchangeable = FALSE)

# ---- block 6, source line 128, {r, eval=FALSE} ----
library(pcaLab)
# Balanced factorial: joint effect decomposition
m <- expand.grid(A = factor(1:2), B = factor(1:2), rep = 1:3)
Y <- cbind(y = 2*as.numeric(m$A) + m$rep,
           z = as.numeric(m$B) + m$rep^2)
f <- pca_asca(Y, ~ A * B, m, ncomp = 2)
f$effect_table
# Unbalanced factorial: adjusted hypothesis sums of squares
k <- seq_len(nrow(m))[-1]
f <- pca_asca(Y[k, ], ~ A * B, m[k, ], engine = "asca_plus")
f$hypothesis_table
# Fixed block, restricted approximate permutations
m <- expand.grid(trt = factor(1:3), block = factor(1:4))
set.seed(8)
Y <- cbind(y = as.numeric(m$trt) + rnorm(nrow(m)),
           z = rnorm(nrow(m)))
f <- pca_asca(Y, ~ trt + block, m, nperm = 19, seed = 3,
              permutation_blocks = "block", exchangeable = TRUE)
f$hypothesis_table

# ---- block 7, source line 155, r ----
pca_asca_scores(fit, term, reference = "residual", exploratory = FALSE)

# ---- block 8, source line 173, {r, eval=FALSE} ----
library(pcaLab)
m <- expand.grid(A=factor(1:2), B=factor(1:2), rep=1:3)
Y <- cbind(y=2*as.numeric(m$A)+m$rep,z=as.numeric(m$B)+m$rep^2)
f <- pca_asca(Y,~ A+B,m)
pca_asca_scores(f,"A",exploratory=TRUE)
pca_asca_scores(f,"A",reference="B",exploratory=TRUE)
k <- seq_len(nrow(m))[-1]
f <- pca_asca(Y[k,],~ A+B,m[k,],engine="asca_plus")
pca_asca_scores(f,"B",exploratory=TRUE)

# ---- block 9, source line 190, r ----
pca_within_between(data, design, scale = TRUE, ncomp = 2L)

# ---- block 10, source line 208, {r, eval=FALSE} ----
library(pcaLab)
m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, each=3),
                plot = rep(1:2, each=3), day = rep(1:3, 2))
d <- pca_data(cbind(y=1:6,z=c(4,2,7,5,8,9)),
              observation_id=m$observation_id, metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g)$ss
# Unequal numbers of occasions
m <- m[-1, ]; d <- pca_data(cbind(y=2:6,z=c(2,7,5,8,9)),
              observation_id=m$observation_id, metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g,scale=FALSE)$percent
# No between-unit variation
m <- data.frame(observation_id=letters[1:4], trt=rep("A",4),
                plot=rep(1:2,each=2),day=rep(1:2,2))
d <- pca_data(cbind(y=c(1,3,1,3),z=c(2,4,2,4)),
              observation_id=m$observation_id,metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g)$pca$between

# ---- block 11, source line 234, {r r05-data-registry, eval=FALSE} ----
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 12, source line 321, {r r05-v16-factorial, eval=FALSE} ----
library(pcaLab)
z <- get_case("G04")
cols <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
m <- z[c("observation_id","N_level","water","rep")]
m$N_level <- factor(m$N_level); m$water <- factor(m$water)
d <- pca_data(z[cols],observation_id=z$observation_id,metadata=m)
g <- pca_design(d,treatment=c("N_level","water"),design="factorial")
f <- pca_asca(d,~N_level*water,g,scale=TRUE,nperm=0)
print(f$engine)
a <- pca_asca_scores(f,"N_level",exploratory=TRUE)
print(head(a$effect)); print(head(a$augmented))

# ---- block 13, source line 347, {r r05-v16-split, eval=FALSE} ----
library(pcaLab)
z <- get_case("G05")
cols <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
m <- z[c("observation_id","block","water","cultivar","whole_plot","plot")]
for (nm in c("block","water","cultivar")) m[[nm]] <- factor(m[[nm]])
d <- pca_data(z[cols],observation_id=z$observation_id,metadata=m)
g <- pca_design(d,c("water","cultivar"),block="block",design="split_plot",
                unit="plot",whole_plot="whole_plot",whole_plot_factors="water")
if (requireNamespace("lme4",quietly=TRUE)) {
  ans <- try(pca_asca(d,~block+water*cultivar,g,scale=TRUE,
                     random="whole_plot",engine="rm_asca_plus",nperm=0),silent=TRUE)
  print(if (inherits(ans,"try-error")) ans else ans$engine)
}

# ---- block 14, source line 375, {r r05-v16-within, eval=FALSE} ----
library(pcaLab)
z <- get_case("G06")
cols <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","plot","day")])
g <- pca_design(d,"trt",design="repeated",unit="plot",time="day")
a <- pca_within_between(d,g,scale=TRUE,ncomp=2)
print(a$ss); print(a$percent)
stopifnot(abs(a$closure)<1e-8,
          max(abs(crossprod(a$between,a$within)))<1e-8)

# ---- block 15, source line 426, {r r05-v16-order, eval=FALSE} ----
d <- data.frame(A=factor(rep(c(0,0,1),each=3)),
                B=factor(rep(c(0,1,1),each=3)),
                y=c(1,2,3,4,5,6,8,9,10))
a <- lm(y~A+B,d); b <- lm(y~B+A,d)
print(anova(a)); print(anova(b))
stopifnot(max(abs(residuals(a)-residuals(b)))<1e-10)
