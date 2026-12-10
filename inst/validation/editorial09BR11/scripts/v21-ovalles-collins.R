# pcaLab 0.8.0.9018 | v21 | Ovalles-Collins screening and cutoff sensitivity
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 51, {r} ----
f_oc <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
oc <- pca_ovalles_collins(f_oc, 1:3)
oc$component
oc$axis[oc$axis$selected, c("variable", "component", "eigenvector_margin")]
pca_ovalles_collins(f_oc, 1:3, cutoff=0.70)$variable

# ---- block 4, source line 88, {r} ----
sens_oc <- pca_oc_sensitivity(f_oc, 1:3)
sens_oc$axis
sens_oc$overall
pca_oc_sensitivity(f_oc, c(1,3), cutoffs=c(.51,.59,.68))$variable

# ---- block 5, source line 101, {r, eval=FALSE} ----
library(pcaLab)
lambda <- 2; v <- 0.40; c <- c(.50,.70)
data.frame(c,threshold=c/sqrt(lambda),contribution_threshold=100*c^2/lambda,selected=abs(v)>c/sqrt(lambda))

# ---- block 6, source line 141, r ----
pca_ovalles_collins(fit, components = seq_len(fit$ncomp),
                   cutoff = 0.50, tolerance = 1e-8)

# ---- block 7, source line 160, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_ovalles_collins(f, 1:2)$axis
pca_ovalles_collins(f, 1:3, cutoff=0.70)$variable
d <- pca_data(iris[,1:4], metadata=data.frame(
  observation_id=rownames(iris), trt=iris$Species))
e <- pca_experiment(d, pca_design(d,"trt"), level="means", ncomp=2)
pca_ovalles_collins(e, 1, cutoff=0.60)$component

# ---- block 8, source line 176, r ----
pca_oc_sensitivity(fit, components = seq_len(fit$ncomp),
                   step = 0.01, cutoffs = NULL, tolerance = 1e-8)

# ---- block 9, source line 197, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_oc_sensitivity(f, 1:3)$axis
pca_oc_sensitivity(f, c(1,3), step=0.03)$component
pca_oc_sensitivity(f, 1:2, cutoffs=c(.51,.59,.68))$variable

# ---- block 10, source line 209, {r r06-data-registry, eval=FALSE} ----
read_r06 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 11, source line 309, {r r06-21-screen, eval=FALSE} ----
g7 <- read_r06("G07")
X7 <- as.matrix(g7[c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")])
rownames(X7) <- g7$observation_id
f7 <- pca_fit(X7, center=TRUE, scale=TRUE, ncomp=3)
a50 <- pca_ovalles_collins(f7, 1:2, cutoff=.50)
a70 <- pca_ovalles_collins(f7, 1:2, cutoff=.70)
stopifnot(all(!a70$axis$selected | a50$axis$selected))
stopifnot(sum(a50$axis$selected)==8, sum(a70$axis$selected)==5)
stopifnot(sum(a70$variable$selected_any)==5)
s <- pca_oc_sensitivity(f7, 1:2, cutoffs=c(.51,.59,.68))
print(s$overall); print(s$axis); print(s$variable)
stopifnot(all(diff(s$overall$n_selected_pairs)<=0))

# ---- block 12, source line 338, {r r06-21-levels, eval=FALSE} ----
g2 <- read_r06("G02")
X2 <- as.matrix(g2[c("V1","V2","V3","V4")])
meta <- g2[c("observation_id","trt","block")]
d2 <- pca_data(X2, observation_id=meta$observation_id, metadata=meta)
g <- pca_design(d2, "trt", "block", design="RCBD")
i <- pca_experiment(d2,g,level="individual",scale=TRUE,ncomp=2)
m <- pca_experiment(d2,g,level="means",scale=TRUE,ncomp=2)
oi <- pca_ovalles_collins(i,1:2,cutoff=.60)
om <- pca_ovalles_collins(m,1:2,cutoff=.60)
print(merge(oi$variable,om$variable,by="variable",suffixes=c("_individual","_means")))

# ---- block 13, source line 359, {r r06-21-boundaries, eval=FALSE} ----
cutoff <- .70
V0 <- diag(2)
V45 <- matrix(c(1,1,-1,1),2,2)/sqrt(2)
stopifnot(max(abs(V0 %*% t(V0)-V45 %*% t(V45))) < 1e-12)
print(abs(V0)>cutoff)
print(abs(V45)>cutoff)
# Explicit arithmetic boundary, not a fabricated fitted object.
critical <- c(.50,.60,.70,.70004,.69996)
print(data.frame(critical=critical, selected_070=critical>.70,
                 interval_fraction=pmin(1,pmax(0,(critical-.50)/.20))))
