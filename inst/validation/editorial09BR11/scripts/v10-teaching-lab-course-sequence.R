# pcaLab 0.8.0.9018 | v10 | Teaching PCA with pcaLab: From Visual Rotation to Advanced Component Reasoning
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

# ---- block 4, source line 84, {r legacy-2, eval=FALSE} ----
pca_teach_rotation()
pca_teach_variance()
pca_teach_eigen()
pca_teach_svd()
pca_teach_scores()
pca_teach_loadings()
pca_teach_reconstruction()
pca_teach_scaling()
pca_teach_ncomp()
pca_teach_biplot()

# ---- block 5, source line 121, {r legacy-3, eval=FALSE} [REVIEW INTERACTIVE/RENDER] ----
if (requireNamespace("shiny", quietly = TRUE)) {
  pca_teach_app()
}

# ---- block 6, source line 138, {r legacy-4, eval=FALSE} ----
rot <- pca_teach_rotation(angle = 45)
rot$title
rot$concept
rot$equations
rot$data$original
rot$data$rotated
rot$data$rotation

# ---- block 7, source line 162, {r legacy-5, eval=FALSE} ----
X0 <- rot$data$original
X1 <- rot$data$rotated

as.matrix(dist(X0))
as.matrix(dist(X1))

max(abs(as.matrix(dist(X0)) - as.matrix(dist(X1))))

# ---- block 8, source line 176, {r legacy-6, eval=FALSE} ----
var_demo <- pca_teach_variance(
  angles = seq(0, 180, by = 1)
)

head(var_demo$data)
var_demo$steps

# ---- block 9, source line 187, {r legacy-7, eval=FALSE} ----
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p_var <- ggplot2::ggplot(
    var_demo$data,
    ggplot2::aes(angle, projected_variance)
  ) +
    ggplot2::geom_line(linewidth = 0.7) +
    ggplot2::labs(
      x = "Projection angle (degrees)",
      y = "Variance of projected scores",
      title = "Searching for the maximum-variance direction"
    ) +
    pca_theme_publication()

  p_var
}

# ---- block 10, source line 273, {r legacy-8, eval=FALSE} ----
eig_demo <- pca_teach_eigen(scale = FALSE)

eig_demo$data$covariance
eig_demo$data$eigenvalues
eig_demo$data$eigenvectors
eig_demo$data$eigen_equation_residual

# ---- block 11, source line 362, {r legacy-9, eval=FALSE} ----
svd_demo <- pca_teach_svd(
  data = pca_example_agronomy(seed = 42)$data,
  scale = TRUE
)

names(svd_demo$data)
svd_demo$equations
svd_demo$steps

# ---- block 12, source line 431, {r legacy-10, eval=FALSE} [REVIEW INTERACTIVE/RENDER] ----
a <- pca_teach_lab_data(angle=90, rank=1)
a$projection
a$algebra
a$reconstruction$errors
b <- pca_teach_lab_data("mixed_units", standardize=FALSE)
b$scaling
m <- pca_teach_lab_data(level="means", cutoff=.65, nboot=50, seed=123)
m$bootstrap_oc$axis
pca_teach_lab_app()

# ---- block 13, source line 483, {r r04-hand-calculation, eval=FALSE} ----
Z <- matrix(c(-2,-1,-1,-2,1,0,2,3),ncol=2,byrow=TRUE)
S <- cov(Z)
stopifnot(max(abs(S-matrix(c(10,10,10,14),2,2)/3))<1e-12)
ee <- eigen(S,symmetric=TRUE)
angles <- (0:180)*pi/180
U <- cbind(cos(angles),sin(angles))
v <- rowSums((U%*%S)*U)
c(grid_angle=which.max(v)-1,grid_max=max(v),eigenvalue=ee$values[1])
f <- pca_fit(Z,center=TRUE,scale=FALSE,ncomp=2)
stopifnot(isTRUE(all.equal(as.numeric(f$eigenvalues),ee$values,tolerance=1e-8)))

# ---- block 14, source line 506, {r r04-unit-conversion, eval=FALSE} ----
g <- get_case("G01"); x <- g$x
x2 <- x; x2[,1] <- 1000*x2[,1]
colnames(x2)[1] <- "yield_kg_ha"
f1 <- pca_fit(x,scale=FALSE); f2 <- pca_fit(x2,scale=FALSE)
f3 <- pca_fit(x,scale=TRUE); f4 <- pca_fit(x2,scale=TRUE)
frac <- function(f) f$eigenvalues[1]/sum(f$eigenvalues)
sapply(list(f1,f2,f3,f4),frac)
stopifnot(isTRUE(all.equal(as.numeric(f3$eigenvalues),as.numeric(f4$eigenvalues),tolerance=1e-8)))

# ---- block 15, source line 521, {r r04-reconstruction-class, eval=FALSE} ----
z <- scale(x); s <- svd(z)
errs <- sapply(0:ncol(z),function(k) {
 if(k==0) return(sum(z^2))
 V <- s$v[,seq_len(k),drop=FALSE]
 sum((z-z%*%V%*%t(V))^2)
})
errs; stopifnot(all(diff(errs)<=1e-10))

# ---- block 16, source line 547, {r r04-centroid-lab, eval=FALSE} ----
g <- get_case("G02"); x <- g$x; labels <- g$data$trt
mu <- colMeans(x); sc <- apply(x,2,sd)
z <- scale(x,center=mu,scale=sc); V <- svd(z)$v[,1:2]
T <- z%*%V
mt <- rowsum(T,labels)/as.vector(table(labels))
mx <- rowsum(x,labels)/as.vector(table(labels))
stopifnot(isTRUE(all.equal(mt,scale(mx,center=mu,scale=sc)%*%V,tolerance=1e-9)))

# ---- block 17, source line 559, {r r04-teaching-app, eval=FALSE} [REVIEW INTERACTIVE/RENDER] ----
a <- pca_teach_lab_data(scenario="balanced",angle=45,rank=1)
b <- pca_teach_lab_data(scenario="mixed_units",standardize=FALSE,rank=2)
c <- pca_teach_lab_data(scenario="outlier",rank=2)
str(a$projection,max.level=1)
if(requireNamespace("shiny",quietly=TRUE)) {
 app <- pca_teach_lab_app(run=FALSE)
 stopifnot(inherits(app,"shiny.appobj"))
}

# ---- block 18, source line 626, {r r04c-classroom-metrics, eval=FALSE} ----
g <- get_case("G07")
z <- scale(g$x)
E <- eigen(cov(z),symmetric=TRUE)
V <- E$vectors[,1:2,drop=FALSE]
T <- z%*%V
C <- 100*V^2
R <- cor(z,T)
H <- rowSums(R^2)
stopifnot(max(abs(colSums(C)-100))<1e-10)
stopifnot(max(abs(R-sweep(V,2,sqrt(E$values[1:2]),"*")))<1e-10)
print(data.frame(variable=colnames(z),C1=C[,1],C2=C[,2],
                 r1=R[,1],r2=R[,2],communality=H))
