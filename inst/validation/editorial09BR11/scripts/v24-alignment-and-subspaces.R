# pcaLab 0.8.0.9018 | v24 | Optimal alignment, Procrustes and spectral ambiguity
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 48, {r eval=FALSE} ----
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
b <- pca_boot_design(pca_boot_plan(f, "iid", TRUE), 100, seed = 11)
a <- pca_boot_align(b, gap_tol = 0.05, min_similarity = 0.7)
a$axis_summary
a$subspace_summary
a$ledger

# ---- block 4, source line 72, {r, eval=FALSE} ----
library(pcaLab)
V <- diag(3)[,1:2]; theta <- pi/4
Q <- matrix(c(cos(theta),sin(theta),-sin(theta),cos(theta)),2)
stopifnot(max(abs(tcrossprod(V)-tcrossprod(V%*%Q)))<1e-12)

# ---- block 5, source line 116, r ----
pca_align_draw(fit, draw, gap_tol = 0.05, min_similarity = 0.7)

# ---- block 6, source line 140, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=1)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]])$axis
f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=2)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]],gap_tol=.1)$subspaces
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=1)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=3)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]],min_similarity=.9)$axis

# ---- block 7, source line 158, r ----
pca_boot_align(boot, gap_tol = 0.05, min_similarity = 0.7, control = NULL)

# ---- block 8, source line 178, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=1))$axis_summary
f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=2))$subspace_summary
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),5,seed=3))$ledger

# ---- block 9, source line 193, {r r07-data-registry, eval=FALSE} ----
read_r07 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 10, source line 282, {r r07-spectra, eval=FALSE} ----
set.seed(2401)
Q <- qr.Q(qr(cbind(1,matrix(rnorm(80*4),80,4))))[,2:5]
H <- matrix(c(1,1,1,1,1,-1,1,-1,1,1,-1,-1,1,-1,-1,1),4,4)/2
make_x <- function(e) {
  z <- Q %*% diag(sqrt(79*e)) %*% t(H)
  colnames(z) <- paste0("V",1:4)
  z
}
x1 <- make_x(c(2.4,.9,.5,.2))
x2 <- make_x(c(1.6,1.58,.6,.22))
stopifnot(isTRUE(all.equal(eigen(cor(x2),symmetric=TRUE)$values,
                           c(1.6,1.58,.6,.22),tolerance=1e-10)))
for (x in list(x1,x2)) {
  f <- pca_fit(x,scale=TRUE,ncomp=2)
  b <- pca_boot_design(pca_boot_plan(f,"iid",confirm=TRUE),49,seed=2402)
  a <- pca_boot_align(b,gap_tol=.05,min_similarity=.7)
  print(a$axis_summary); print(a$subspace_summary)
}

# ---- block 11, source line 323, {r r07-procrustes, eval=FALSE} ----
A <- diag(3)[,1:2]
theta <- 35*pi/180
R <- matrix(c(cos(theta),sin(theta),-sin(theta),cos(theta)),2,2)
B <- A %*% R
sv <- svd(crossprod(B,A))
Q <- sv$u %*% t(sv$v)
C <- crossprod(Q,diag(c(2,1)) %*% Q)
stopifnot(max(abs(B%*%Q-A))<1e-10,
          max(abs(tcrossprod(A)-tcrossprod(B)))<1e-10,
          isTRUE(all.equal(eigen(C,symmetric=TRUE)$values,c(2,1))))
print(C)

# ---- block 12, source line 349, {r r07-nutrient-alignment, eval=FALSE} ----
g <- read_r07("G07")
cols <- c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")
f <- pca_fit(g[cols],scale=TRUE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",confirm=TRUE),49,seed=2403)
i <- which(b$ledger$status=="valid")[1]
if (is.na(i)) stop("No valid draw; inspect ledger")
a1 <- pca_align_draw(f,b$draws[[i]])
raw <- b$draws[[i]]
stopifnot(isTRUE(all.equal(unname(a1$eigenvalues),
                    unname(raw$eigenvalues[a1$axis$draw_component]))))
stopifnot(max(abs(a1$scores %*% t(a1$loadings)-
                  raw$scores %*% t(raw$loadings)))<1e-8)
print(a1$axis);print(a1$subspaces[[2]]$score_covariance)
a <- pca_boot_align(b)
print(a$axis_summary);print(a$subspace_summary)

# ---- block 13, source line 377, {r r07-alignment-sensitivity, eval=FALSE} ----
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",confirm=TRUE),49,seed=2410)
lo <- pca_boot_align(b,gap_tol=.02,min_similarity=.70)
hi <- pca_boot_align(b,gap_tol=.10,min_similarity=.70,
                     control=pca_boot_control(keep_projections=FALSE))
stopifnot(all(hi$axis_summary$n_eligible<=lo$axis_summary$n_eligible))
print(lo$axis_summary); print(hi$axis_summary)
