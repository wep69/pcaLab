# New R08 recipes only. Install pcaLab 0.8.0.9015 before running.
library(pcaLab)

# r08-data-helpers, eval=FALSE
read_r08 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets", paste0(id,".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Install the updated pcaLab source with registered datasets.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE, colClasses=c(observation_id="character"))
}
response_r08 <- function(d) {
  x <- as.matrix(d[,grep("^V[0-9]+$",names(d)),drop=FALSE])
  rownames(x) <- d$observation_id
  x
}

# r08-31-a, eval=FALSE
d <- read_r08("G09"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
fixed <- pca_cluster_stability(f,method="kmeans",k=3,nboot=80,seed=31008,min_pair_count=5)
plan <- pca_boot_plan(f,scheme="iid",confirm=TRUE)
b <- pca_boot_design(plan,nboot=80,seed=31008)
refit <- pca_boot_cluster(b,method="kmeans",k=3,seed=31008,min_pair_count=5)
for(a in list(fixed,refit)) {
 print(a$ledger); print(a$jaccard_summary); print(summary(a$agreement$ari))
 stopifnot(all(a$coassigned_counts<=a$grouped_counts),all(a$grouped_counts<=a$available_counts))
}

# r08-31-b, eval=FALSE
d <- read_r08("G02"); obj <- pca_data(response_r08(d),observation_id=d$observation_id,
 metadata=d[,c("observation_id","trt","block")])
des <- pca_design(obj,treatment="trt",block="block",design="RCBD")
f <- pca_experiment(obj,des,level="means",ncomp=2)
plan <- pca_boot_plan(f,scheme="block",confirm=TRUE)
b <- pca_boot_design(plan,nboot=80,seed=31009)
a <- pca_boot_cluster(b,method="hclust",k=3,seed=31009,min_pair_count=5)
print(a$ledger); print(a$grouped_counts); print(a$jaccard_summary)
stopifnot(nrow(a$consensus_matrix)==5L)

# r08-31-c, eval=FALSE
d <- read_r08("G10"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("dbscan",quietly=TRUE)) {
 b <- pca_boot_design(pca_boot_plan(f,scheme="iid",confirm=TRUE),nboot=80,seed=31008)
 a <- pca_boot_cluster(b,method="dbscan",eps=.6,minPts=5,seed=31008,min_pair_count=5)
 print(a$ledger); print(a$agreement); print(a$jaccard_summary)
 print(summary(a$noise_fraction)); print(mean(is.finite(a$consensus_matrix[lower.tri(a$consensus_matrix)])))
 stopifnot(all(is.na(a$consensus_matrix[a$grouped_counts<5])))
 if(any(!is.finite(a$consensus_matrix[lower.tri(a$consensus_matrix)]))) stopifnot(is.null(a$tree))
}

# r08-31-exact, eval=FALSE
p <- rbind(A=c(1,1,2),B=c(1,2,2),C=c(2,2,1),D=c(0,1,NA))
a <- pca_cluster_consensus(p,reference=c(A=1,B=1,C=2,D=0))
stopifnot(isTRUE(all.equal(unname(a$consensus_matrix["A","B"]),2/3)),
 a$grouped_counts["A","D"]==1,a$consensus_matrix["A","D"]==1)
b <- pca_cluster_consensus(p,reference=c(A=1,B=1,C=2,D=0),min_pair_count=2)
stopifnot(is.na(b$consensus_matrix["A","D"]),is.null(b$tree))

# r08-31-support-audit, eval=FALSE
p <- rbind(A=c(1,1,2,NA),B=c(1,2,2,1),C=c(2,2,1,2),
 D=c(0,1,NA,2),E=c(NA,0,NA,0),F=c(NA,NA,1,NA))
present <- !is.na(p); present["A",4] <- TRUE # sampled but conflicting copies
z <- pca_cluster_consensus(p,present=present,min_pair_count=2)
print(z$present_counts); print(z$available_counts); print(z$grouped_counts)
print(z$coassigned_counts); print(z$consensus_matrix)
stopifnot(all(z$coassigned_counts<=z$grouped_counts),all(z$grouped_counts<=z$available_counts),
 all(z$available_counts<=z$present_counts),all(is.na(z$consensus_matrix[z$grouped_counts<2])))

# r08-31-inclusion, eval=FALSE
n <- c(5,20,80,120,1000); B <- 80
joint <- 1-2*(1-1/n)^n+(1-2/n)^n
print(data.frame(n,joint,expected_support=B*joint))
