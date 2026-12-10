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

# r07-oc-g07, eval=FALSE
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

# r07-joint-example, eval=FALSE
# Hand calculation on a common eligible set, independent of any package fit.
patterns <- rbind(c(0,0),c(1,0),c(0,1),c(1,1))
sel <- patterns[rep(1:4,c(10,20,40,30)),,drop=FALSE]>0
marg <- colMeans(sel)
fany <- mean(rowSums(sel)>0)
fall <- mean(rowSums(sel)==ncol(sel))
stopifnot(abs(sum(marg)-fall-fany)<1e-12)
print(c(marg,fany,fall))

# r07-oc-experiment, eval=FALSE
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
