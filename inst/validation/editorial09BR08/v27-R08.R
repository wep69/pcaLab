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

# r08-27-a, eval=FALSE
d <- read_r08("G09")
x <- response_r08(d)
f <- pca_fit(x, scale=TRUE, ncomp=2)
h <- pca_cluster_hierarchical(f, k=3, dims=1:2, linkage="ward.D2")
ref <- stats::hclust(stats::dist(f$scores[,1:2]), method="ward.D2")
stopifnot(isTRUE(all.equal(unname(h$tree$height), unname(ref$height), tolerance=1e-10)))
stopifnot(identical(outer(h$cluster,h$cluster,"=="), outer(as.integer(cutree(ref,k=3)),as.integer(cutree(ref,k=3)),"==")))
print(h$membership)
plot(h$tree, labels=rownames(f$scores), cex=.4)
if(requireNamespace("mclust",quietly=TRUE)) print(mclust::adjustedRandIndex(h$cluster,d$truth))

# r08-27-b, eval=FALSE
d <- read_r08("G10"); f <- pca_fit(response_r08(d), scale=TRUE,ncomp=2)
fits <- lapply(c("ward.D2","average","complete","single","mcquitty"), function(m)
  pca_cluster_hierarchical(f,k=3,linkage=m))
print(lapply(fits, function(a) table(a$cluster)))
print(sapply(fits, function(a) a$cophenetic_correlation))
for(a in fits) print(pca_cluster_validate(a)$metrics)
man <- pca_cluster_hierarchical(f,k=3,linkage="average",distance="manhattan")
print(pca_cluster_validate(man)$metrics)
stopifnot(inherits(try(pca_cluster_hierarchical(f,k=3,linkage="ward.D2",distance="manhattan"),silent=TRUE),"try-error"))

# r08-27-c, eval=FALSE
d <- read_r08("G02"); x <- response_r08(d)
obj <- pca_data(x, observation_id=d$observation_id,
                metadata=d[,c("observation_id","trt","block")])
des <- pca_design(obj, treatment="trt",block="block",design="RCBD")
fi <- pca_experiment(obj,des,level="individual",ncomp=2)
fm <- pca_experiment(obj,des,level="means",ncomp=2)
hi <- pca_cluster_hierarchical(fi,k=3); hm <- pca_cluster_hierarchical(fm,k=3)
stopifnot(nrow(hi$membership)==30L,nrow(hm$membership)==5L)
print(hi$membership); print(hm$membership)
print(pca_project_replicates(fm))

# r08-27-units, eval=FALSE
x <- rbind(A=c(4.1,52,160,23),B=c(4.8,57,172,24),
 C=c(5.2,60,181,27),D=c(4.4,54,163,26),E=c(5.1,59,179,25))
colnames(x) <- c("yield","flowering","height","leafN")
y <- x; y[,"height"] <- y[,"height"]/100
stopifnot(isTRUE(all.equal(as.numeric(dist(scale(x))),as.numeric(dist(scale(y))),tolerance=1e-10)))
print(dist(x)); print(dist(y))
for(a in list(x,y)) {
  f <- pca_fit(a,scale=TRUE,ncomp=2)
  print(pca_cluster_hierarchical(f,k=2)$membership)
}

# r08-27-projection-audit, eval=FALSE
d <- read_r08("G09"); x <- response_r08(d)
f <- pca_fit(x,scale=TRUE,ncomp=4)
full <- as.numeric(dist(scale(x))); reduced <- as.numeric(dist(f$scores[,1:2]))
stopifnot(all(reduced<=full+1e-10))
positive <- full>1e-8
print(quantile(1-(reduced[positive]/full[positive])^2,c(0,.25,.5,.75,.95,1)))
a <- pca_cluster_hierarchical(f,k=3,dims=1:2)
b <- pca_cluster_hierarchical(f,k=3,space="preprocessed")
print(table(a$cluster,b$cluster)); print(c(a$cophenetic_correlation,b$cophenetic_correlation))

# r08-27-rotation, eval=FALSE
d <- read_r08("G11"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
t <- f$scores; ang <- 35*pi/180
Q <- matrix(c(cos(ang),sin(ang),-sin(ang),cos(ang)),2,2)
u <- t%*%Q
stopifnot(isTRUE(all.equal(as.numeric(dist(t)),as.numeric(dist(u)),tolerance=1e-10)))
print(max(abs(as.numeric(dist(t,method="manhattan"))-as.numeric(dist(u,method="manhattan")))))

# r08-27-tie-audit, eval=FALSE
x <- rbind(A=c(0,0),B=c(0,1),C=c(1,0),D=c(1,1),E=c(5,5))
a <- pca_cluster_hierarchical(x,k=3,linkage="complete")
b <- pca_cluster_hierarchical(x[c(4,2,1,3,5),],k=3,linkage="complete")
q <- b$cluster[match(a$observation_id,b$observation_id)]
print(table(a$cluster,q))
print(a$tree$height); print(b$tree$height)
