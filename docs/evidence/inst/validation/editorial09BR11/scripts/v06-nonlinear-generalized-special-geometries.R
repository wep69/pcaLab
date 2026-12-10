# pcaLab 0.8.0.9018 | v06 | Beyond Ordinary Euclidean PCA: Kernel, Nonlinear, Logistic, GLM, Compositional, Functional, Dynamic, and Multilevel PCA
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 15, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 21, {r legacy-1, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 69, {r r04-registry, eval=FALSE} ----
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

# ---- block 4, source line 89, {r legacy-2, eval=FALSE} ----
sim_nonlin <- pca_simulate(
  n = 220,
  p = 8,
  rank = 2,
  noise = 0.25,
  nonlinear = TRUE,
  seed = 4001
)

Xnl <- sim_nonlin$data

# ---- block 5, source line 104, {r legacy-3, eval=FALSE} ----
fit_nl_linear <- pca_fit(
  Xnl,
  method = "classical",
  center = TRUE,
  scale = TRUE,
  ncomp = 3
)

pca_plot(fit_nl_linear, type = "scores")

# ---- block 6, source line 118, {r legacy-4, eval=FALSE} ----
fit_kpca <- pca_fit(
  Xnl,
  method = "kernel",
  center = TRUE,
  scale = TRUE,
  ncomp = 3,
  kernel = "rbf"
)

pca_plot(
  fit_kpca,
  type = "scores",
  dims = c(1, 2)
)

# ---- block 7, source line 137, {r legacy-5, eval=FALSE} ----
fit_kpoly <- pca_fit(
  Xnl,
  method = "kernel",
  center = TRUE,
  scale = TRUE,
  ncomp = 3,
  kernel = "poly",
  degree = 2
)

# ---- block 8, source line 163, {r legacy-6, eval=FALSE} ----
if (requireNamespace("pcaMethods", quietly = TRUE)) {
  fit_nlpca <- pca_fit(
    Xnl,
    method = "nlpca",
    center = TRUE,
    scale = TRUE,
    ncomp = 2
  )

  fit_nlpca
}

# ---- block 9, source line 187, {r legacy-7, eval=FALSE} ----
set.seed(4002)
n_bin <- 120
latent_bin <- rnorm(n_bin)

prob_bin <- sapply(
  seq_len(12),
  function(j) {
    plogis(
      -0.5 +
      runif(1, -1.2, 1.2) * latent_bin +
      rnorm(n_bin, sd = 0.15)
    )
  }
)

Xbin <- matrix(
  rbinom(n_bin * 12, 1, as.vector(prob_bin)),
  nrow = n_bin,
  ncol = 12
)

colnames(Xbin) <- paste0("symptom_", seq_len(12))

# ---- block 10, source line 214, {r legacy-8, eval=FALSE} ----
if (requireNamespace("logisticPCA", quietly = TRUE)) {
  fit_logistic <- pca_fit(
    Xbin,
    method = "logistic",
    ncomp = 2,
    m = 4
  )

  fit_logistic
  pca_plot(fit_logistic, type = "scores")
}

# ---- block 11, source line 230, {r legacy-9, eval=FALSE} ----
if (exists("fit_logistic")) {
  select_logistic <- pca_ncomp(
    fit_logistic,
    methods = "engine_cv",
    cv_folds = 5,
    seed = 4002
  )

  select_logistic$recommendations
}

# ---- block 12, source line 255, {r legacy-10, eval=FALSE} ----
set.seed(4003)
n_count <- 100
p_count <- 16
z_count <- rnorm(n_count)

eta <- outer(z_count, seq(-0.8, 0.8, length.out = p_count))
eta <- sweep(eta, 2, runif(p_count, 0.5, 2.0), "+")
mu <- exp(eta)

Xcount <- matrix(
  rpois(n_count * p_count, lambda = as.vector(mu)),
  nrow = n_count,
  ncol = p_count
)

colnames(Xcount) <- paste0("taxon_", seq_len(p_count))

# ---- block 13, source line 276, {r legacy-11, eval=FALSE} ----
if (requireNamespace("glmpca", quietly = TRUE)) {
  fit_glmpca <- pca_fit(
    Xcount,
    method = "glmpca",
    ncomp = 2,
    fam = "poi"
  )

  fit_glmpca
  pca_plot(fit_glmpca, type = "scores")
}

# ---- block 14, source line 304, {r legacy-12, eval=FALSE} ----
set.seed(5001)
comp_raw <- matrix(
  rgamma(90 * 6, shape = rep(c(3, 4, 5, 2, 3, 4), each = 90)),
  nrow = 90,
  ncol = 6
)

comp <- comp_raw / rowSums(comp_raw)
colnames(comp) <- c("N", "P", "K", "Ca", "Mg", "other")

head(comp)
rowSums(comp)[1:5]

# ---- block 15, source line 321, {r legacy-13, eval=FALSE} ----
fit_comp <- pca_fit(
  comp,
  method = "compositional",
  coordinate = "ilr",
  center = TRUE,
  scale = FALSE,
  ncomp = 3
)

fit_comp
pca_plot(fit_comp, type = "scores")

# ---- block 16, source line 337, {r legacy-14, eval=FALSE} ----
fit_comp$extra$part_loadings

# ---- block 17, source line 343, {r legacy-15, eval=FALSE} ----
fit_comp_clr <- pca_fit(
  comp,
  method = "compositional",
  coordinate = "clr",
  center = TRUE,
  scale = FALSE,
  ncomp = 3
)

# ---- block 18, source line 356, {r legacy-16, eval=FALSE} ----
comp_zero <- comp
comp_zero[1, 1] <- 0

# This will fail unless a pseudocount is supplied.
try(
  pca_fit(
    comp_zero,
    method = "compositional",
    coordinate = "ilr"
  )
)

# ---- block 19, source line 372, {r legacy-17, eval=FALSE} ----
fit_comp_pc <- pca_fit(
  comp_zero,
  method = "compositional",
  coordinate = "ilr",
  pseudocount = 1e-4,
  ncomp = 3
)

# ---- block 20, source line 394, {r legacy-18, eval=FALSE} ----
set.seed(5002)
n_curve <- 70
wave <- seq(450, 900, length.out = 120)

curve_mat <- t(
  vapply(
    seq_len(n_curve),
    function(i) {
      a1 <- rnorm(1, 0.30, 0.04)
      a2 <- rnorm(1, 0.18, 0.03)
      base <- 0.15 + 0.00025 * (wave - 450)
      peak1 <- a1 * exp(-0.5 * ((wave - 550) / 35)^2)
      peak2 <- a2 * exp(-0.5 * ((wave - 720) / 55)^2)
      base + peak1 - peak2 + rnorm(length(wave), sd = 0.008)
    },
    numeric(length(wave))
  )
)

colnames(curve_mat) <- paste0("wl_", round(wave))
rownames(curve_mat) <- paste0("plot_", seq_len(n_curve))

# ---- block 21, source line 420, {r legacy-19, eval=FALSE} ----
fit_fpca <- pca_fit(
  curve_mat,
  method = "functional",
  grid = wave,
  smooth = TRUE,
  ncomp = 4
)

fit_fpca

# ---- block 22, source line 434, {r legacy-20, eval=FALSE} ----
pca_plot(
  fit_fpca,
  type = "eigenfunctions"
)

# ---- block 23, source line 443, {r legacy-21, eval=FALSE} ----
pca_plot(
  fit_fpca,
  type = "scores",
  dims = c(1, 2)
)

# ---- block 24, source line 463, {r legacy-22, eval=FALSE} ----
set.seed(5003)
ntime <- 240
tt <- seq_len(ntime)

Xtime <- cbind(
  temperature = 24 + 4 * sin(2 * pi * tt / 30) + rnorm(ntime, 0, 0.8),
  vapor_deficit = 1.4 + 0.5 * sin(2 * pi * (tt - 2) / 30) + rnorm(ntime, 0, 0.12),
  soil_moisture = 0.28 - 0.04 * sin(2 * pi * (tt - 6) / 30) + rnorm(ntime, 0, 0.015),
  photosynthesis = 18 + 2.0 * sin(2 * pi * (tt - 1) / 30) + rnorm(ntime, 0, 0.7)
)

# ---- block 25, source line 478, {r legacy-23, eval=FALSE} ----
fit_dyn <- pca_fit(
  Xtime,
  method = "dynamic",
  center = TRUE,
  scale = TRUE,
  ncomp = 4,
  lags = 1:3,
  include_current = TRUE
)

fit_dyn

# ---- block 26, source line 494, {r legacy-24, eval=FALSE} ----
pca_plot(
  fit_dyn,
  type = "trajectory",
  dims = c(1, 2)
)

# ---- block 27, source line 504, {r legacy-25, eval=FALSE} ----
pca_table(
  fit_dyn,
  type = "loadings"
)

# ---- block 28, source line 523, {r legacy-26, eval=FALSE} ----
set.seed(5004)
subject <- factor(rep(paste0("plant_", 1:30), each = 4))
time_ml <- rep(0:3, times = 30)

between <- rnorm(30, 0, 1)
between_rep <- rep(between, each = 4)
within <- scale(time_ml)[, 1] + rnorm(length(time_ml), 0, 0.4)

Xml <- cbind(
  height = 100 + 10 * between_rep + 6 * within + rnorm(120, 0, 2),
  leaf_area = 35 + 4 * between_rep + 5 * within + rnorm(120, 0, 1.5),
  chlorophyll = 42 + 3 * between_rep - 2 * within + rnorm(120, 0, 1),
  photosynthesis = 18 + 2 * between_rep + 1.8 * within + rnorm(120, 0, 0.8),
  conductance = 0.35 + 0.03 * between_rep - 0.04 * within + rnorm(120, 0, 0.015)
)

# ---- block 29, source line 543, {r legacy-27, eval=FALSE} ----
fit_within <- pca_fit(
  Xml,
  method = "multilevel",
  subject = subject,
  level = "within",
  center = TRUE,
  scale = TRUE,
  ncomp = 3
)

# ---- block 30, source line 557, {r legacy-28, eval=FALSE} ----
fit_between <- pca_fit(
  Xml,
  method = "multilevel",
  subject = subject,
  level = "between",
  center = TRUE,
  scale = TRUE,
  ncomp = 3
)

# ---- block 31, source line 571, {r legacy-29, eval=FALSE} ----
pca_table(fit_within, type = "loadings")
pca_table(fit_between, type = "loadings")

# ---- block 32, source line 591, {r legacy-30, eval=FALSE} ----
pca_fit(method = "logistic")
pca_fit(method = "glmpca")

# ---- block 33, source line 604, {r legacy-31, eval=FALSE} ----
pca_fit(method = "compositional")

# ---- block 34, source line 616, {r legacy-32, eval=FALSE} ----
pca_fit(method = "dynamic")

# ---- block 35, source line 628, {r legacy-33, eval=FALSE} ----
pca_fit(method = "multilevel", level = "within")
pca_fit(method = "multilevel", level = "between")

# ---- block 36, source line 687, {r r04-kernel-curve, eval=FALSE} ----
theta <- 2*pi*(0:89)/90
x_curve <- cbind(cos(theta), sin(theta), .4*cos(2*theta))
K <- exp(-.5*as.matrix(dist(x_curve))^2)
H <- diag(90)-matrix(1/90,90,90)
Kc <- H %*% K %*% H
stopifnot(max(abs(colSums(Kc))) < 1e-10)
e <- eigen(Kc, symmetric=TRUE, only.values=TRUE)$values
sum(e[1:2])/sum(e)
f_curve <- pca_fit(x_curve, method="kernel", kernel="rbf", sigma=.5,
                   center=FALSE, scale=FALSE, ncomp=2)
stopifnot(isTRUE(all.equal(as.numeric(f_curve$eigenvalues),e[1:2]/89,
                           tolerance=1e-8)))

# ---- block 37, source line 720, {r r04-deviance, eval=FALSE} ----
y <- c(1,0,1,0); pr <- c(.8,.2,.6,.4)
bernoulli_deviance <- function(y,p) -2*sum(ifelse(y==1,log(p),log1p(-p)))
bernoulli_deviance(y,pr)
bernoulli_deviance(y,rep(.5,4))
z <- c(0,1,4,7); mu <- c(.5,1,3,6)
terms <- mu-z
idx <- z>0
terms[idx] <- terms[idx]+z[idx]*log(z[idx]/mu[idx])
2*sum(terms)

# ---- block 38, source line 752, {r r04-logratio, eval=FALSE} ----
case <- get_case("G07"); x <- case$x
closed <- x/rowSums(x)
logx <- log(closed); clr <- sweep(logx,1,rowMeans(logx),"-")
Q <- qr.Q(qr(contr.helmert(ncol(x))))
ilr <- clr %*% Q
stopifnot(max(abs(as.vector(dist(clr))-as.vector(dist(ilr))))<1e-10)
f_rel <- pca_fit(closed,method="compositional",coordinate="ilr",
                 center=TRUE,scale=FALSE,ncomp=3)

# ---- block 39, source line 777, {r r04-repeated, eval=FALSE} ----
g <- get_case("G06")
z <- scale(g$x)
m <- rowsum(z,g$data$plot)/as.vector(table(g$data$plot))
b <- m[match(g$data$plot,rownames(m)),,drop=FALSE]
w <- z-b
stopifnot(isTRUE(all.equal(sum(z^2),sum(w^2)+sum(b^2))))
pca_fit(g$x,method="multilevel",subject=g$data$plot,level="within",ncomp=2)
first <- g$data$plot==g$data$plot[1]
ord <- order(g$data$day[first])
x_one <- g$x[first,,drop=FALSE][ord,,drop=FALSE]
pca_fit(x_one,method="dynamic",lags=1,include_current=TRUE,ncomp=2)

# ---- block 40, source line 799, {r r04-functional, eval=FALSE} ----
grid <- c(0,1,2,4,7)
F <- outer(sin((1:8)*.3),grid)+outer(cos(1:8),sqrt(grid))
f <- pca_fit(F,method="functional",grid=grid,smooth=FALSE,scale=FALSE,ncomp=2)
phi <- f$extra$eigenfunctions
W <- diag(f$extra$quadrature_weights)
stopifnot(isTRUE(all.equal(unname(crossprod(phi,W%*%phi)),diag(2),tolerance=1e-8)))

# ---- block 41, source line 850, {r r04c-kernel-prediction, eval=FALSE} ----
X <- get_case("G07")$x
train <- X[1:60, , drop=FALSE]
new <- X[61:72, , drop=FALSE]
mu <- colMeans(train); ss <- apply(train, 2, sd)
A <- scale(train, center=mu, scale=ss)
B <- scale(new, center=mu, scale=ss)
rbf <- function(a,b,gamma) exp(-gamma*pmax(outer(rowSums(a^2),rowSums(b^2),"+")-2*a%*%t(b),0))
gamma <- 0.3
K <- rbf(A,A,gamma); Kn <- rbf(B,A,gamma)
H <- diag(nrow(A))-1/nrow(A)
Kc <- H%*%K%*%H
E <- eigen(Kc,symmetric=TRUE)
alpha <- sweep(E$vectors[,1:2,drop=FALSE],2,sqrt(E$values[1:2]),"/")
center_cross <- function(x) sweep(sweep(x,2,colMeans(K),"-"),1,rowMeans(x),"-")+mean(K)
Tnew <- center_cross(Kn)%*%alpha
stopifnot(max(abs(center_cross(K)-Kc)) < 1e-10)
stopifnot(max(abs(center_cross(Kn[1,,drop=FALSE])%*%alpha-Tnew[1,,drop=FALSE])) < 1e-10)

# ---- block 42, source line 898, {r r04c-composition-limits, eval=FALSE} ----
X0 <- rbind(c(0,2,8),c(.1,2,8))
clr <- function(x) sweep(log(x),1,rowMeans(log(x)),"-")
for (delta in c(.01,.1,.5)) {
  Z <- clr(X0+delta)
  print(c(delta=delta,logratio=log((X0[1,1]+delta)/(X0[1,2]+delta)),distance=as.numeric(dist(Z))))
}
