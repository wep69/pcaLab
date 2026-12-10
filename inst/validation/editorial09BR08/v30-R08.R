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

# r08-30-a, eval=FALSE
d <- read_r08("G09"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
candidates <- list(k2=list(method="kmeans",k=2),k3=list(method="kmeans",k=3),
 k4=list(method="kmeans",k=4),k5=list(method="kmeans",k=5),
 ward=list(method="hclust",k=3,linkage="ward.D2"),avg=list(method="hclust",k=3,linkage="average"),
 d03=list(method="dbscan",eps=.3,minPts=5),d06=list(method="dbscan",eps=.6,minPts=5),
 d12=list(method="dbscan",eps=1.2,minPts=5))
g <- pca_cluster_grid(f,candidates,seed=17)
print(g$evaluation); print(g$agreement); print(g$errors)
if(requireNamespace("mclust",quietly=TRUE)) {
 for(a in g$fits) {
  j <- a$cluster>0
  if(sum(j)>=2) print(c(coverage=mean(j),ARI=mclust::adjustedRandIndex(d$truth[j],a$cluster[j])))
 }
}

# r08-30-b, eval=FALSE
d <- read_r08("G10"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
g <- pca_cluster_grid(f,list(k3=list(method="kmeans",k=3),
 avg=list(method="hclust",k=3,linkage="average"),
 d03=list(method="dbscan",eps=.3,minPts=5),d06=list(method="dbscan",eps=.6,minPts=5),
 d12=list(method="dbscan",eps=1.2,minPts=5)),seed=17)
print(g$evaluation); print(g$agreement)
for(a in g$fits) print(table(a$cluster))

# r08-30-c, eval=FALSE
d <- read_r08("G11"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
a <- pca_cluster_evaluate(f,method="kmeans",k_range=2:5,B=0,seed=17)
print(a)
if(requireNamespace("cluster",quietly=TRUE)) {
  b <- pca_cluster_evaluate(f,method="kmeans",k_range=2:5,B=50,seed=17)
  print(b)
}
g <- pca_cluster_grid(f,list(k3=list(method="kmeans",k=3),
 k4=list(method="kmeans",k=4),ward=list(method="hclust",k=3)),seed=17)
print(g$evaluation); print(g$agreement)

# r08-30-inertia-audit, eval=FALSE
x <- rbind(A=c(0,0),B=c(0,1),C=c(1,0),D=c(5,5),E=c(5,6),F=c(6,5))
a <- pca_cluster_hierarchical(x,k=2)
g <- a$cluster; z <- a$scores; n <- nrow(z); k <- length(unique(g))
W <- sum(vapply(split(seq_len(n),g),function(j)sum(sweep(z[j,,drop=FALSE],2,colMeans(z[j,,drop=FALSE]),"-")^2),numeric(1)))
T <- sum(sweep(z,2,colMeans(z),"-")^2); B <- T-W
CH <- (B/(k-1))/(W/(n-k)); m <- pca_cluster_validate(a)$metrics
stopifnot(isTRUE(all.equal(as.numeric(m$wss),W)),isTRUE(all.equal(as.numeric(m$ch),CH)))
print(c(W=W,B=B,T=T,CH=CH))

# r08-30-common-rows, eval=FALSE
a <- data.frame(id=letters[1:6],label=c(1,1,2,2,0,3))
b <- data.frame(id=c("f","d","c","b","a","g"),label=c(8,7,7,9,9,8))
stopifnot(!anyDuplicated(a$id),!anyDuplicated(b$id))
j <- merge(a,b,by="id",suffixes=c("_a","_b"))
positive <- j$label_a>0 & j$label_b>0
print(j); print(table(j$label_a[positive],j$label_b[positive]))
if(requireNamespace("mclust",quietly=TRUE))
 print(mclust::adjustedRandIndex(j$label_a[positive],j$label_b[positive]))
