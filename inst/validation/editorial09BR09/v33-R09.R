# New R09 recipes only. Run chapter in order. R execution pending.
# r09-data-helpers, eval=FALSE
library(pcaLab)
r09_read <- function(id) {
  path <- system.file("validation","editorial09BR01","datasets",paste0(id,".csv"),package="pcaLab")
  if(!nzchar(path)) stop("Install the updated pcaLab source with registered datasets.")
  utils::read.csv(path,stringsAsFactors=FALSE,check.names=FALSE,colClasses=c(observation_id="character"))
}
r09_matrix <- function(d,cols) {
  stopifnot(all(cols %in% names(d)),!anyDuplicated(d$observation_id))
  x <- as.matrix(d[,cols,drop=FALSE]); rownames(x) <- d$observation_id
  stopifnot(is.numeric(x),all(is.finite(x))); x
}

# r09-33-ward, eval=FALSE
d <- r09_read("G09")
f <- pca_fit(r09_matrix(d,paste0("V",1:4)),scale=TRUE,ncomp=2)
cl <- pca_cluster_hierarchical(f,k=3,dims=1:2,linkage="ward.D2")
q <- pca_cluster_plot_data(cl,type="scores",region="hull")
print(q$notes); print(pca_cluster_validate(cl))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_cluster(cl,"scores",region="hull"))
 print(pca_plot_cluster(cl,"dendrogram"))
 print(pca_plot_cluster(cl,"distance",order="tree"))
 print(pca_plot_cluster(cl,"silhouette"))
}

# r09-33-candidates, eval=FALSE
a <- pca_cluster_hierarchical(f,k=3,linkage="average")
w <- pca_cluster_partition(f,k=3,method="kmeans",seed=33009)
print(pca_cluster_validate(a)); print(pca_cluster_validate(w))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 pca_plot_cluster_compare(list(Ward=cl,Average=a,Kmeans=w),type="scores",draw=TRUE)
}

# r09-33-density, eval=FALSE
z <- r09_read("G10")
f10 <- pca_fit(r09_matrix(z,paste0("V",1:4)),scale=TRUE,ncomp=2)
if(requireNamespace("dbscan",quietly=TRUE)) {
 ds <- lapply(c(.35,.65),function(e) pca_cluster_density(f10,eps=e,minPts=5))
 names(ds) <- c("eps_035","eps_065")
 print(lapply(ds,function(x) table(x$cluster)))
 print(lapply(ds,pca_cluster_validate))
 if(requireNamespace("ggplot2",quietly=TRUE)) {
   pca_plot_cluster_compare(ds,type="scores",draw=TRUE)
   for(x in ds) print(pca_plot_cluster(x,"silhouette"))
 }
}

# r09-33-soft, eval=FALSE
if(requireNamespace("mclust",quietly=TRUE)) {
  g <- pca_cluster_probabilistic(f,k=3)
  if(requireNamespace("ggplot2",quietly=TRUE)) {
    print(pca_plot_cluster(g,"membership")); print(pca_plot_cluster(g,"ambiguity"))
  }
}
if(requireNamespace("e1071",quietly=TRUE)) {
  u <- pca_cluster_fuzzy(f,k=3,seed=33009)
  if(requireNamespace("ggplot2",quietly=TRUE)) print(pca_plot_cluster(u,"membership"))
}

# r09-33-consensus, eval=FALSE
plan <- pca_boot_plan(f,scheme="iid",confirm=TRUE)
b <- pca_boot_design(plan,nboot=80,seed=31008)
refit <- pca_boot_cluster(b,method="kmeans",k=3,seed=31008,min_pair_count=5)
print(refit$ledger); print(refit$jaccard_summary)
print(summary(refit$agreement$ari))
stopifnot(all(refit$coassigned_counts<=refit$grouped_counts),
          all(refit$grouped_counts<=refit$available_counts))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_cluster(refit,"consensus",order="input"))
 print(pca_plot_cluster(refit,"support",order="input"))
 print(pca_plot_cluster(refit,"jaccard"))
 print(pca_plot_cluster(refit,"agreement",metric="ari"))
}

# r09-33-small-ledger, eval=FALSE
P <- rbind(A=c(1,1,2,NA), B=c(1,2,2,1),
           C=c(2,2,1,2), D=c(0,1,NA,2), E=c(NA,0,NA,0))
present <- !is.na(P)
present["A",4] <- TRUE
out <- pca_cluster_consensus(P,present=present,
                              reference=c(A=1,B=1,C=2,D=2,E=0),min_pair_count=2)
print(out$present_counts); print(out$available_counts)
print(out$grouped_counts); print(out$coassigned_counts)
print(out$consensus_matrix)
stopifnot(all(out$coassigned_counts<=out$grouped_counts),
 all(out$grouped_counts<=out$available_counts),
 all(out$available_counts<=out$present_counts))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_cluster(out,"consensus")); print(pca_plot_cluster(out,"support"))
}

# r09-33-order-audit, eval=FALSE
if(!is.null(refit$reference)) {
 C1 <- pca_cluster_plot_data(refit,"consensus",order="cluster")
 S1 <- pca_cluster_plot_data(refit,"support",order="cluster")
 print(head(C1$data)); print(head(S1$data))
}
# Direct identity-indexed comparison of matrices
ids <- refit$observation_id
stopifnot(identical(rownames(refit$consensus_matrix),ids),
          identical(colnames(refit$consensus_matrix),ids),
          identical(rownames(refit$grouped_counts),ids))

# r09-33-experimental-clusters, eval=FALSE
d2 <- r09_read("G02")
o <- pca_data(r09_matrix(d2,paste0("V",1:4)),observation_id=d2$observation_id,
              metadata=d2[,c("observation_id","trt","block")])
g <- pca_design(o,"trt",block="block",design="RCBD")
fi <- pca_experiment(o,g,ncomp=2)
fm <- pca_experiment(o,g,level="means",ncomp=2)
ci <- pca_cluster_hierarchical(fi,k=3)
cm <- pca_cluster_hierarchical(fm,k=3)
print(table(ci$cluster)); print(table(cm$cluster))
if(requireNamespace("ggplot2",quietly=TRUE))
 pca_plot_cluster_compare(list(plots=ci,means=cm),type="scores",draw=TRUE)

# r09-33-export, eval=FALSE
if(requireNamespace("ggplot2",quietly=TRUE)) {
  style <- pca_plot_style("double_column",legend_position="bottom")
  panels <- list(consensus=pca_plot_cluster(refit,"consensus",style=style),
                 support=pca_plot_cluster(refit,"support",style=style))
  print(pca_export_figure(panels,tempfile("R09_consensus_support_",fileext=".pdf"),style=style))
  write.csv(refit$consensus_matrix,file.path(tempdir(),"R09_consensus.csv"))
  write.csv(refit$grouped_counts,file.path(tempdir(),"R09_support.csv"))
}
try(pca_cluster_plot_data(refit,"scores"))
try(pca_cluster_plot_data(cl,"distance",max_cells=2L))

# r09-33-dimensions, eval=FALSE
# G09 dataset, with the truth column retained only for evaluation.
ff <- pca_fit(r09_matrix(d,paste0("V",1:4)),scale=TRUE,ncomp=4)
fits <- lapply(2:4,function(k) pca_cluster_hierarchical(ff,k=3,dims=seq_len(k)))
names(fits) <- paste0("PC1_to_PC",2:4)
print(lapply(fits,pca_cluster_validate))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 pca_plot_cluster_compare(fits,type="scores",dims=1:2,draw=TRUE)
 for(x in fits) print(pca_plot_cluster(x,"silhouette"))
}

# r09-33-partition-table, eval=FALSE
a <- c(A=1,B=1,C=1,D=2,E=2,F=2)
b <- c(A=1,B=1,C=2,D=2,E=3,F=3)
print(table(a,b))
pa <- outer(a,a,"=="); pb <- outer(b,b,"==")
print(mean(pa[lower.tri(pa)]==pb[lower.tri(pb)]))
# This is the unadjusted Rand agreement, not adjusted Rand index.
