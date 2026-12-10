# New R07 recipes only. Install pcaLab 0.8.0.9014 before running.
library(pcaLab)

# r07-data-registry, eval=FALSE
read_r07 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r07-spectra, eval=FALSE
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

# r07-procrustes, eval=FALSE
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

# r07-nutrient-alignment, eval=FALSE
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

# r07-alignment-sensitivity, eval=FALSE
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",confirm=TRUE),49,seed=2410)
lo <- pca_boot_align(b,gap_tol=.02,min_similarity=.70)
hi <- pca_boot_align(b,gap_tol=.10,min_similarity=.70,
                     control=pca_boot_control(keep_projections=FALSE))
stopifnot(all(hi$axis_summary$n_eligible<=lo$axis_summary$n_eligible))
print(lo$axis_summary); print(hi$axis_summary)
