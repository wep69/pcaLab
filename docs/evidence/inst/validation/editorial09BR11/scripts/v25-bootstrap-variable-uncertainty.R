# pcaLab 0.8.0.9018 | v25 | Bootstrap intervals for contributions and communalities
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 43, {r eval=FALSE} ----
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
b <- pca_boot_design(pca_boot_plan(f, "iid", TRUE), 999, seed = 11)
a <- pca_boot_align(b)
m <- pca_boot_variable_metrics(a)
subset(m$axis, metric == "contribution_pct")
m$subspace
oc <- pca_boot_oc(a, step = 0.01)
subset(oc$axis, cutoff == 0.50)
oc$variable

# ---- block 4, source line 78, {r, eval=FALSE} ----
library(pcaLab)
x <- c(12,14,17,NA,NA,20)
valid <- is.finite(x)
c(attempted=length(x),eligible=sum(valid),fraction=mean(valid))
quantile(x[valid],c(.025,.975),type=7)

# ---- block 5, source line 124, r ----
pca_boot_variable_metrics(aligned, components = seq_len(aligned$raw$plan$fit$ncomp),
  conf = 0.95, min_valid = 100L, min_fraction = 0.8)

# ---- block 6, source line 145, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=1))
pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)$axis
f <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=2))
pca_boot_variable_metrics(a,c(1,3),min_valid=2,min_fraction=0)$subspace
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),10,seed=3))
pca_boot_variable_metrics(a,conf=.90,min_valid=2,min_fraction=0)$axis

# ---- block 7, source line 163, {r r07-data-registry, eval=FALSE} ----
read_r07 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 8, source line 241, {r r07-g07-metrics, eval=FALSE} ----
g <- read_r07("G07")
cols <- c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")
f <- pca_fit(g[cols],scale=TRUE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",confirm=TRUE),49,seed=2501)
a <- pca_boot_align(b)
m <- pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)
first <- subset(m$axis,metric=="contribution_pct" & component_index==1)
plane <- subset(m$subspace,metric=="communality" & k==2)
print(first);print(plane)
stopifnot(abs(sum(first$estimate)-100)<1e-8,
          all(first$n_eligible<=first$n_attempted))
# A final analysis needs its prespecified count/fraction and an adequate nboot.
m_default <- pca_boot_variable_metrics(a)
stopifnot(all(is.na(m_default$axis$lower)))

# ---- block 9, source line 276, {r r07-neartie-metrics, eval=FALSE} ----
set.seed(2502)
Q <- qr.Q(qr(cbind(1,matrix(rnorm(80*4),80,4))))[,2:5]
H <- matrix(c(1,1,1,1,1,-1,1,-1,1,1,-1,-1,1,-1,-1,1),4,4)/2
z <- Q %*% diag(sqrt(79*c(1.6,1.58,.6,.22))) %*% t(H)
colnames(z) <- paste0("V",1:4)
f <- pca_fit(z,scale=TRUE,ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),49,seed=2503))
m <- pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)
stopifnot(all(m$axis$n_eligible==0),all(is.na(m$axis$lower)))
print(subset(m$subspace,k==2 & metric=="communality"))

# ---- block 10, source line 309, {r r07-paired-description, eval=FALSE} ----
g <- read_r07("G07")
f <- pca_fit(g[c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")],
             scale=TRUE,ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),49,seed=2504))
ids <- which(vapply(a$draws,function(x) !is.null(x) && isTRUE(x$axis$eligible[1]),logical(1)))
if(length(ids)>1) {
  delta <- vapply(a$draws[ids],function(x)
    100*(x$loadings["N_g_kg",1]^2-x$loadings["K_g_kg",1]^2),numeric(1))
  print(quantile(delta,c(.025,.5,.975),type=7))
  print(c(n_eligible=length(ids),n_attempted=length(a$draws)))
}
