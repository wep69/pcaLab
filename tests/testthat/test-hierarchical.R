hier_fixture <- function() {
  matrix(c(0, 1, 4, 8, 10, 15, 0, 2, 1, 6, 7, 11), ncol = 2,
         dimnames = list(letters[1:6], c("x", "y")))
}
co_membership <- function(g) outer(g, g, "==")

test_that("five linkages agree with stats on Euclidean data", {
  x <- hier_fixture()
  for (m in c("ward.D2", "average", "complete", "single", "mcquitty")) {
    h <- pca_cluster_hierarchical(x, k=3, linkage=m)
    ref <- stats::hclust(stats::dist(x), method=m)
    expect_equal(h$tree$height, ref$height, tolerance=1e-12)
    expect_equal(co_membership(h$cluster), unname(co_membership(stats::cutree(ref,k=3))))
    expect_identical(h$observation_id, rownames(x))
    expect_equal(h$cophenetic_correlation, stats::cor(as.numeric(stats::dist(x)),as.numeric(stats::cophenetic(ref))))
  }
})

test_that("distance geometry is explicit and guarded", {
  x <- hier_fixture()
  for (d in c("euclidean","manhattan","maximum","canberra","minkowski")) {
    h <- pca_cluster_hierarchical(x, k=2, linkage="average", distance=d)
    expect_equal(as.numeric(h$distance), as.numeric(stats::dist(x,method=d)))
  }
  expect_error(pca_cluster_hierarchical(x,distance="manhattan"),"Ward.D2")
  expect_error(pca_cluster_hierarchical(x,max_dist_bytes=1),"workspace")
  expect_error(pca_cluster_hierarchical(x,dims=c(1,1)),"dims")
  expect_error(pca_cluster_hierarchical(x,dims=1.1),"dims")
  rownames(x)[2] <- rownames(x)[1]
  expect_error(pca_cluster_hierarchical(x),"identifiers")
})

test_that("height cuts and legacy dispatch preserve the tree", {
  x <- matrix(c(0,1,5,7), ncol=1)
  h <- pca_cluster(x,method="hclust",height=2,linkage="single")
  expect_equal(h$k,2)
  expect_equal(h$cluster,c(1L,1L,2L,2L))
  expect_error(pca_cluster_hierarchical(x,k=2,height=2),"not both")
  expect_error(pca_cluster_hierarchical(x,k=1.2),"integer")
  expect_true(all(is.na(pca_cluster_hierarchical(x,k=1)$silhouette_per_obs)))
  expect_true(all(is.na(pca_cluster_hierarchical(x,k=4)$silhouette_per_obs)))
  expect_error(pca_cluster(x,method="hclust",unknown_option=TRUE),"unused argument")
})

test_that("silhouette uses the actual metric", {
  skip_if_not_installed("cluster")
  x <- hier_fixture()
  h <- pca_cluster_hierarchical(x,k=2,linkage="complete",distance="manhattan")
  expect_equal(unname(h$silhouette_per_obs),unname(cluster::silhouette(h$cluster,stats::dist(x,method="manhattan"))[,"sil_width"]))
})

test_that("hierarchical candidate cuts use the same tree and metric", {
  x <- hier_fixture()
  a <- pca_cluster_evaluate(x,method="hclust",k_range=c(2,4),B=0,linkage="average",distance="manhattan")
  expect_equal(a$evaluation$k,c(2,4))
  expect_true(all(is.na(a$evaluation$ch)))
  expect_true(all(is.na(a$evaluation$wss)))
  expect_identical(a$gap_status,"disabled")
  expect_equal(a$partitions[["4"]],as.integer(stats::cutree(a$tree,k=4)))
})

test_that("gap uses candidate k row indices and the same linkage", {
  skip_if_not_installed("cluster")
  x <- hier_fixture()
  set.seed(5)
  a <- pca_cluster_evaluate(x,method="hclust",k_range=c(2,4),B=9,linkage="complete")
  set.seed(5)
  ref <- cluster::clusGap(x,FUNcluster=function(z,k) list(cluster=if(k==1L) rep(1L,nrow(z)) else stats::cutree(stats::hclust(stats::dist(z),method="complete"),k=k)),K.max=4,B=9,d.power=2,verbose=FALSE)
  expect_equal(unname(a$evaluation$gap),unname(ref$Tab[c(2,4),"gap"]))
  expect_equal(unname(a$evaluation$gap_se),unname(ref$Tab[c(2,4),"SE.sim"]))
  expect_identical(pca_cluster_evaluate(x,method="hclust",B=9,linkage="single",distance="manhattan")$gap_status,"not_supported_for_distance")
})

test_that("WSS and CH agree with hand centering and permit singleton groups", {
  x <- hier_fixture(); g <- c(2,2,2,1,1,3)
  w <- sum(vapply(split(seq_len(nrow(x)),g),function(i) sum(scale(x[i,,drop=FALSE],center=TRUE,scale=FALSE)^2),numeric(1)))
  t <- sum(scale(x,center=TRUE,scale=FALSE)^2)
  expect_equal(pcaLab:::.pca_cluster_wss(g,x),w)
  expect_equal(pcaLab:::.pca_cluster_ch(g,x),((6-3)/(3-1))*(t-w)/w)
  o <- c(6,4,2,1,3,5)
  expect_equal(pcaLab:::.pca_cluster_ch(g[o],x[o,]),pcaLab:::.pca_cluster_ch(g,x))
})

test_that("Rand and ARI use the saved partitions", {
  x <- hier_fixture(); set.seed(8)
  r <- pca_cluster_compare(x,methods=c("kmeans","hclust"),k=2)
  a <- r$partitions$kmeans; b <- r$partitions$hclust
  a <- co_membership(a)[upper.tri(matrix(0,6,6))]; b <- co_membership(b)[upper.tri(matrix(0,6,6))]
  expect_equal(r$rand_index[[1]],mean(a==b))
  expected <- sum(a)*sum(b)/length(a)
  expect_equal(r$adjusted_rand_index[[1]],(sum(a&b)-expected)/((sum(a)+sum(b))/2-expected))
  expect_length(pca_cluster_compare(x,methods="hclust",k=2)$rand_index,0)
})

test_that("experimental active rows and means retain identities", {
  m <- data.frame(observation_id=rownames(iris),trt=iris$Species)
  d <- pca_data(iris[,1:4],metadata=m); g <- pca_design(d,"trt")
  i <- pca_experiment(d,g,ncomp=2); a <- pca_experiment(d,g,level="means",ncomp=2)
  hi <- pca_cluster_hierarchical(i,k=3); ha <- pca_cluster_hierarchical(a,k=2)
  expect_identical(hi$level,"individual"); expect_identical(ha$level,"means")
  expect_equal(nrow(hi$membership),150); expect_equal(nrow(ha$membership),3)
  expect_identical(hi$metadata$observation_id,hi$observation_id)
  expect_identical(ha$metadata$observation_id,ha$observation_id)
  h <- pca_cluster_hierarchical(i,k=3,space="preprocessed")
  expect_equal(h$scores,i$processed_data)
  expect_error(pca_cluster_hierarchical(i,k=3,space="preprocessed",dims=1),"dims selects PCs")
})

test_that("hierarchical report forwards geometry and uses selected PVE", {
  f <- pca_fit(iris[,1:4],ncomp=4)
  r <- pca_cluster_report(f,method="hclust",dims=c(2,4),k_range=2:3,B=0,linkage="complete",distance="manhattan")
  expect_identical(r$linkage,"complete"); expect_identical(r$distance_method,"manhattan")
  expect_equal(r$pve,round(sum(f$variance_explained[c(2,4)])*100,2))
  expect_true(all(is.na(r$evaluation$wss)))
})
