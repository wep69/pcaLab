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

# r08-28-a, eval=FALSE
d <- read_r08("G09"); f <- pca_fit(response_r08(d), scale=TRUE,ncomp=2)
for(k in 2:6) {
  a <- pca_cluster_partition(f, k=k,method="kmeans",seed=17,nstart=30)
  print(pca_cluster_validate(a)$metrics)
  if(requireNamespace("cluster",quietly=TRUE)) {
    b <- pca_cluster_partition(f,k=k,method="pam",seed=17)
    print(pca_cluster_validate(b)$metrics)
  }
  if(requireNamespace("mclust",quietly=TRUE))
    print(mclust::adjustedRandIndex(d$truth,a$cluster))
}
if(requireNamespace("cluster",quietly=TRUE))
  print(pca_cluster_partition(f,k=3,method="clara",samples=10,sampsize=50,seed=17))

# r08-28-b, eval=FALSE
d <- read_r08("G10"); f <- pca_fit(response_r08(d), scale=TRUE,ncomp=2)
if(requireNamespace("dbscan",quietly=TRUE)) {
 for(e in c(.15,.3,.45,.6,.9,1.2,1.8,2.4)) {
   a <- pca_cluster_density(f,method="dbscan",eps=e,minPts=5)
   print(table(a$cluster)); print(pca_cluster_validate(a)$metrics)
   stopifnot(all(a$cluster>=0),sum(a$cluster==0)+sum(a$cluster>0)==nrow(f$scores))
 }
 h <- pca_cluster_density(f,method="hdbscan",minPts=5)
 print(pca_cluster_validate(h)$metrics)
}

# r08-28-c, eval=FALSE
d <- read_r08("G12"); x <- response_r08(d)
f <- pca_fit(x,scale=TRUE,ncomp=30)
for(q in c(2,4,8,16,30)) {
 a <- pca_cluster_partition(f,k=3,dims=seq_len(q),seed=17,nstart=30)
 print(pca_cluster_validate(a)$metrics)
 print(median(stats::dist(f$scores[,seq_len(q),drop=FALSE])))
}

# r08-28-medoid-exact, eval=FALSE
x <- rbind(A=c(0,0),B=c(0,1),C=c(1,0),D=c(5,5),E=c(5,6),F=c(9,2))
d <- as.matrix(dist(x)); pairs <- combn(nrow(x),2)
loss <- apply(pairs,2,function(j)sum(apply(d[,j,drop=FALSE],1,min)))
print(pairs[,abs(loss-min(loss))<1e-10,drop=FALSE]); print(min(loss))
if(requireNamespace("cluster",quietly=TRUE)) {
 a <- pca_cluster_partition(x,k=2,method="pam",seed=7)
 print(a$membership); print(a$engine)
}

# r08-28-starts, eval=FALSE
d <- read_r08("G11"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
sol <- lapply(1:15,function(s)tryCatch(pca_cluster_partition(f,k=3,seed=s,nstart=1),error=identity))
ok <- !vapply(sol,inherits,logical(1),"error")
print(which(!ok))
print(vapply(sol[ok],function(a)pca_cluster_validate(a)$metrics$wss,numeric(1)))
if(sum(ok)>1 && requireNamespace("mclust",quietly=TRUE)) {
 a <- sol[ok]; print(sapply(a,function(b)mclust::adjustedRandIndex(a[[1]]$cluster,b$cluster)))
}

# r08-28-knn, eval=FALSE
d <- read_r08("G10"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
D <- as.matrix(dist(f$scores)); kth <- apply(D,1,function(v)sort(v)[5L])
plot(sort(kth),type="l",xlab="Ordered observation",ylab="Radius for five rows including self")
print(quantile(kth,c(.1,.25,.5,.75,.9)))
