# New R04 recipes only. Requires installed pcaLab.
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

g <- get_case("G09"); z <- scale(g$x)
s <- svd(z); T <- sweep(s$u,2,s$d,"*")
stopifnot(max(abs(as.vector(dist(z))-as.vector(dist(T))))<1e-8)
f <- pca_fit(g$x,center=TRUE,scale=TRUE,ncomp=4)
ward <- pca_cluster_hierarchical(f,k=3,dims=1:2,linkage="ward.D2")
# R and Python use different initializers; compare objectives and results, not bitwise labels.
fits <- lapply(1:4,function(k) pca_cluster_partition(f,k=3,method="kmeans",
                        dims=seq_len(k),seed=4104,nstart=20))
lapply(fits,function(a) pca_cluster_validate(a)$metrics)

g <- get_case("G09"); f <- pca_fit(g$x,scale=TRUE,ncomp=4)
if(requireNamespace("dbscan",quietly=TRUE)) {
 radii <- seq(.15,1.5,length.out=10)
 dens <- lapply(radii,function(eps) pca_cluster_density(f,method="dbscan",
                    eps=eps,minPts=5,dims=1:2))
 data.frame(eps=radii,coverage=sapply(dens,function(a) mean(a$cluster>0)),
            groups=sapply(dens,function(a) length(unique(a$cluster[a$cluster>0]))))
}

g <- get_case("G10"); x <- g$x
rownames(x) <- g$data$observation_id
f <- pca_fit(x,scale=TRUE,ncomp=2)
a <- pca_cluster_partition(f,k=3,dims=1:2,seed=4111)
f2 <- pca_fit(x[-1,,drop=FALSE],scale=TRUE,ncomp=2)
b <- pca_cluster_partition(f2,k=3,dims=1:2,seed=4111)
# The common row IDs are explicit because both subsets are known here.
common <- intersect(rownames(x),rownames(x)[-1])
table(a$cluster[match(common,rownames(x))],b$cluster[match(common,rownames(x)[-1])])
