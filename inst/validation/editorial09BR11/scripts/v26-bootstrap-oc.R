# pcaLab 0.8.0.9018 | v26 | Bootstrap Ovalles-Collins frequencies and margins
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
L <- c(.72,.53,NA,.65,.48)
sapply(c(.5,.6,.7),function(c) mean(L[is.finite(L)]>c))

# ---- block 5, source line 122, r ----
pca_boot_oc(aligned, components = seq_len(aligned$raw$plan$fit$ncomp),
  step = 0.01, cutoffs = NULL, conf = 0.95, min_valid = 100L,
  min_fraction = 0.8, tolerance = 1e-8)

# ---- block 6, source line 150, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=1))
pca_boot_oc(a,min_valid=2,min_fraction=0)$axis
pca_boot_oc(a,components=1,cutoffs=c(.55,.65),min_valid=2,min_fraction=0)$variable
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),10,seed=3))
pca_boot_oc(a,step=.05,min_valid=2,min_fraction=0)$axis

# ---- block 7, source line 166, {r r07-data-registry, eval=FALSE} ----
read_r07 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 8, source line 273, {r r07-oc-g07, eval=FALSE} ----
g <- read_r07("G07")
cols <- c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")
f <- pca_fit(g[cols],scale=TRUE,ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),49,seed=2601))
oc <- pca_boot_oc(a,cutoffs=c(.50,.60,.70),min_valid=2,min_fraction=0)
print(subset(oc$axis,variable=="P_g_kg"))
print(subset(oc$variable,variable=="P_g_kg"))
for (z in split(oc$axis,interaction(oc$axis$variable,oc$axis$component))) {
  z <- z[order(z$cutoff),]
  stopifnot(length(unique(z$n_eligible))==1L)
  if(all(is.finite(z$selection_frequency)))
    stopifnot(all(diff(z$selection_frequency)<=1e-12))
}

# ---- block 9, source line 305, {r r07-joint-example, eval=FALSE} ----
# Hand calculation on a common eligible set, independent of any package fit.
patterns <- rbind(c(0,0),c(1,0),c(0,1),c(1,1))
sel <- patterns[rep(1:4,c(10,20,40,30)),,drop=FALSE]>0
marg <- colMeans(sel)
fany <- mean(rowSums(sel)>0)
fall <- mean(rowSums(sel)==ncol(sel))
stopifnot(abs(sum(marg)-fall-fany)<1e-12)
print(c(marg,fany,fall))

# ---- block 10, source line 328, {r r07-oc-experiment, eval=FALSE} ----
g <- read_r07("G02")
x <- pca_data(g[c("V1","V2","V3","V4")],
              observation_id=g$observation_id, metadata=g[c("observation_id","trt","block")])
d <- pca_design(x,"trt",block="block",design="RCBD")
for (lev in c("individual","means")) {
  f <- pca_experiment(x,d,level=lev,scale=TRUE,ncomp=2)
  b <- pca_boot_design(pca_boot_plan(f,"block",confirm=TRUE),49,seed=2602)
  a <- pca_boot_align(b)
  cat("Level:",lev,"\n")
  print(a$axis_summary)
  print(subset(pca_boot_oc(a,cutoffs=c(.50,.60,.70),min_valid=2,
                         min_fraction=0)$axis,cutoff==.50))
}
