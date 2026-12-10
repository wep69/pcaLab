# New R06 recipes only. Install pcaLab 0.8.0.9013 before running.
library(pcaLab)

# r06-data-registry, eval=FALSE
read_r06 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r06-21-screen, eval=FALSE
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

# r06-21-levels, eval=FALSE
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

# r06-21-boundaries, eval=FALSE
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
