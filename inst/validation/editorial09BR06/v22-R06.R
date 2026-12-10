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

# r06-22-ranks, eval=FALSE
g8 <- read_r06("G08")
traits8 <- c("clay_pct","organic_C_g_kg","pH","CEC_cmolc_kg","bulk_density_g_cm3")
X8 <- as.matrix(g8[traits8]); rownames(X8) <- g8$observation_id
f8 <- pca_fit(X8,center=TRUE,scale=TRUE,ncomp=3)
rw <- pca_variable_rank(f8,1:2,"contribution")
rmn <- pca_variable_rank(f8,1:2,"mean_contribution")
rp <- pca_variable_rank(f8,1:2,"persistence")
rc <- pca_variable_rank(f8,1:2,"consensus")
print(rw$ranking); print(rmn$ranking); print(rp$ranking); print(rc$ranking)
a <- rw$ranking
stopifnot(all(abs(a$rank_contribution-a$rank_communality)<1e-7))
stopifnot(all(abs(a$consensus_score-(a$rank_contribution+a$rank_persistence)/2)<1e-10))

# r06-22-sensitivity, eval=FALSE
loo <- t(vapply(seq_len(nrow(X8)), function(i) {
  fi <- pca_fit(X8[-i,,drop=FALSE], center=TRUE, scale=TRUE, ncomp=2)
  ri <- pca_variable_rank(fi,1:2,"consensus")$ranking
  ri$rank[match(colnames(X8),ri$variable)]
}, numeric(ncol(X8))))
colnames(loo) <- colnames(X8); rownames(loo) <- rownames(X8)
print(apply(loo,2,range))
stopifnot(nrow(X8)==80)

# r06-22-redundancy, eval=FALSE
r6 <- pca_variable_redundancy(f8,1:2,threshold=.60,criterion="contribution")
r9 <- pca_variable_redundancy(f8,1:2,threshold=.90,criterion="consensus")
print(r6$groups); print(r9$membership)
for (res in list(r6,r9)) {
  group <- res$groups
  stopifnot(all(group$min_abs_correlation[group$n_variables>1] >= res$threshold-1e-10))
}
C <- matrix(c(1,.8,.3,.8,1,.8,.3,.8,1),3,3,
            dimnames=list(LETTERS[1:3],LETTERS[1:3]))
stopifnot(min(eigen(C,symmetric=TRUE,only.values=TRUE)$values)>0)
print(cutree(hclust(as.dist(1-abs(C)),method="complete"),h=.25))

# r06-22-consensus, eval=FALSE
g2 <- read_r06("G02")
X2 <- as.matrix(g2[c("V1","V2","V3","V4")])
meta <- g2[c("observation_id","trt","block")]
d2 <- pca_data(X2,observation_id=meta$observation_id,metadata=meta)
g <- pca_design(d2,"trt","block",design="RCBD")
i <- pca_experiment(d2,g,level="individual",scale=TRUE,ncomp=2)
m <- pca_experiment(d2,g,level="means",scale=TRUE,ncomp=2)
co60 <- pca_variable_consensus(list(individual=i,means=m),1:2,cutoff=.60)
co70 <- pca_variable_consensus(list(individual=i,means=m),1:2,cutoff=.70)
print(co60$ranking); print(co60$detail); print(co60$rank_matrix)
stopifnot(identical(co60$rank_matrix,co70$rank_matrix))
stopifnot(all(!co70$selection_matrix | co60$selection_matrix))
