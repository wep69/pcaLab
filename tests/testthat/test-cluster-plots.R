.cluster_graph_fixture <- function() {
  z <- rbind(c(0,0),c(1,0),c(0,2),c(10,10),c(11,10),c(10,12))
  rownames(z)<-letters[1:6]; colnames(z)<-c("A","B");z
}
.cluster_graph_consensus <- function() {
  p<-cbind(c(1,1,2,0),c(2,2,1,NA),c(1,2,2,1));rownames(p)<-letters[1:4]
  pca_cluster_consensus(p,c(1,1,2,2),min_pair_count=2)
}
test_that("stored geometry and displayed arithmetic centers are preserved", {
  z<-.cluster_graph_fixture();cl<-pca_cluster_hierarchical(z,k=2)
  d<-pca_cluster_plot_data(cl,dims=2:1,region="hull")
  expect_identical(d$data$row_id,rownames(z));expect_equal(unname(d$data$x),unname(z[,2]))
  expect_equal(unname(d$data$y),unname(z[,1]));expect_equal(d$axis_labels,c("B","A"))
  expect_equal(nrow(d$centers),2);expect_true(all(d$region_audit$status=="available"))
  expect_error(pca_cluster_plot_data(cl,dims=c(1,1)),"distinct")
  bad<-cl;bad$observation_id<-rev(bad$observation_id);expect_error(pca_cluster_plot_data(bad),"identities")
})
test_that("tree segment endpoints and leaves use stored merge geometry", {
  cl<-pca_cluster_hierarchical(.cluster_graph_fixture(),k=2)
  d<-pca_cluster_plot_data(cl,"dendrogram")
  expect_equal(nrow(d$data),3*(cl$n-1));expect_identical(d$leaves$row_id,cl$tree$labels[cl$tree$order])
  expect_equal(max(d$data$yend),max(cl$tree$height));expect_equal(sum(d$data$y==0),cl$n)
  expect_equal(d$data$yend[seq(3,nrow(d$data),3)],cl$tree$height)
})
test_that("distance heatmap uses fitted metric and correct pair identities", {
  cl<-pca_cluster_hierarchical(.cluster_graph_fixture(),k=2,linkage="average",distance="manhattan")
  d<-pca_cluster_plot_data(cl,"distance",order="tree")$data
  ref<-as.matrix(cl$distance);expect_equal(d$value,unname(ref[cbind(match(as.character(d$row_id),rownames(ref)),match(as.character(d$column_id),colnames(ref)))]))
  expect_error(pca_cluster_plot_data(cl,"distance",max_cells=5),"max_cells")
  k<-pca_cluster_partition(.cluster_graph_fixture(),k=2,seed=2)
  expect_equal(pca_cluster_plot_data(k,"distance")$data$value,as.vector(as.matrix(stats::dist(k$scores))))
})
test_that("noise is not a grouped center or silhouette", {
  cl<-pca_cluster_hierarchical(.cluster_graph_fixture(),k=2)
  cl$cluster[c(1,6)]<-0L;cl$silhouette_per_obs<-c(0,.4,.3,.6,.5,0)
  d<-pca_cluster_plot_data(cl,region="ellipse")
  expect_equal(sum(d$data$cluster_label=="Noise"),2);expect_false("Noise" %in% d$centers$cluster_label)
  s<-pca_cluster_plot_data(cl,"silhouette");expect_equal(nrow(s$data),4);expect_false(any(s$data$row_id %in% c("a","f")))
  cl$cluster[]<-0L;d<-pca_cluster_plot_data(cl,region="hull");expect_identical(d$categories,"Noise");expect_null(d$centers);expect_null(d$regions)
})
test_that("consensus and support heatmaps preserve unsupported pairs", {
  s<-.cluster_graph_consensus();d<-pca_cluster_plot_data(s,"consensus")$data
  expect_equal(d$value,as.vector(s$consensus_matrix));expect_true(anyNA(d$value))
  expect_equal(pca_cluster_plot_data(s,"support")$data$value,as.vector(s$grouped_counts))
  expect_error(pca_cluster_plot_data(s,"dendrogram"),"tree")
  expect_equal(pca_cluster_plot_data(s,"jaccard")$data$n_eligible,s$jaccard_summary$n_eligible)
  expect_equal(pca_cluster_plot_data(s,"agreement")$data$value,s$agreement$ari)
  expect_equal(pca_cluster_plot_data(s,"agreement",metric="vi")$data$value,s$agreement$vi)
  expect_equal(pca_cluster_plot_data(s,"noise")$data$value,as.numeric(s$noise_fraction))
  expect_equal(pca_cluster_plot_data(s,"stability")$data$value,as.numeric(s$membership_stability))
})
test_that("supported consensus tree is not refitted", {
  p<-cbind(c(1,1,2),c(2,2,1),c(1,2,2));rownames(p)<-letters[1:3]
  s<-pca_cluster_consensus(p);d<-pca_cluster_plot_data(s,"dendrogram")
  expect_equal(max(d$data$yend),max(s$tree$height));expect_equal(d$leaves$row_id,s$tree$labels[s$tree$order])
})
test_that("soft membership remains conditional and outlier diagnostics retain IDs", {
  cl<-pca_cluster_hierarchical(.cluster_graph_fixture(),k=2)
  u<-cbind(c(.9,.8,.7,.2,.1,.3),c(.1,.2,.3,.8,.9,.7));rownames(u)<-cl$observation_id
  cl$membership_matrix<-u;cl$membership_kind<-"fuzzy_degree";cl$membership$ambiguity<-1-apply(u,1,max)
  d<-pca_cluster_plot_data(cl,"membership");expect_equal(d$data$value,as.vector(u));expect_match(d$notes,"not probabilities")
  expect_equal(unname(pca_cluster_plot_data(cl,"ambiguity")$data$value),unname(cl$membership$ambiguity))
  cl$membership_kind<-"conditional_posterior";expect_match(pca_cluster_plot_data(cl,"membership")$notes,"not bootstrap")
  cl$membership$outlier_score<-seq(0,1,length.out=cl$n);expect_equal(pca_cluster_plot_data(cl,"outlier")$data$value,cl$membership$outlier_score)
  cl$membership_matrix[1,1]<-2;expect_error(pca_cluster_plot_data(cl,"membership"),"invalid")
})
test_that("candidate graphics do not turn failed metrics into zero", {
  e<-structure(list(evaluation=data.frame(candidate=c("2","3","4"),method="hclust",k=2:4,status=c("ok","failed","ok"),coverage=c(1,NA,1),silhouette=c(.7,NA,.4),gap=c(.4,NA,.2),gap_se=c(.1,NA,.1))),class="pca_cluster_evaluate")
  d<-pca_cluster_plot_data(e,"evaluation");expect_equal(d$data$position,2:4);expect_true(is.na(d$data$value[2]));expect_true(d$fixed_k)
  expect_equal(pca_cluster_plot_data(e,"evaluation",metric="gap")$data$gap_se,e$evaluation$gap_se)
  expect_error(pca_cluster_plot_data(e,"evaluation",metric="nonexistent"),"unavailable")
})
test_that("experimental means and individual rows retain different fitted levels", {
  z<-iris[seq(1,150,by=5),];d<-pca_data(z[,1:4],metadata=data.frame(observation_id=rownames(z),trt=z$Species));g<-pca_design(d,"trt")
  a<-pca_experiment(d,g,ncomp=2);b<-pca_experiment(d,g,level="means",ncomp=2)
  x<-pca_cluster_hierarchical(a,k=2);y<-pca_cluster_hierarchical(b,k=2)
  expect_equal(nrow(pca_cluster_plot_data(x)$data),nrow(z));expect_equal(nrow(pca_cluster_plot_data(y)$data),3)
  expect_identical(pca_cluster_plot_data(y)$level,"means")
})
test_that("ggplot builds core views and independent panels", {
  skip_if_not_installed("ggplot2");cl<-pca_cluster_hierarchical(.cluster_graph_fixture(),k=2);s<-.cluster_graph_consensus()
  for(t in c("scores","dendrogram","distance","silhouette")) expect_silent(ggplot2::ggplot_build(pca_plot_cluster(cl,t)))
  for(t in c("consensus","support","jaccard","agreement","stability","noise")) expect_silent(ggplot2::ggplot_build(pca_plot_cluster(s,t)))
  panels<-pca_plot_cluster_compare(list(a=cl,b=cl));expect_identical(names(panels),c("a","b"));expect_true(all(vapply(panels,inherits,logical(1),"ggplot")))
})
