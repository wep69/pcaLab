pd_fixture <- function() {
  x <- rbind(cbind(0:4/20, 0), cbind(3 + 0:4/20, 3), c(10, 10))
  rownames(x) <- paste0("plot", seq_len(nrow(x)))
  x
}
pd_same <- function(a,b) identical(unname(outer(a,a,"==")), unname(outer(b,b,"==")))

test_that("k-means matches the engine and restores a local seed", {
  x <- pd_fixture(); set.seed(123); before <- .Random.seed
  z <- pca_cluster_partition(x, k=2, seed=7, algorithm="Lloyd")
  expect_identical(.Random.seed,before)
  set.seed(7); ref <- stats::kmeans(x,2,nstart=25,iter.max=100,algorithm="Lloyd")
  expect_true(pd_same(z$cluster,ref$cluster))
  expect_equal(z$wss,ref$tot.withinss)
  expect_identical(z$observation_id,rownames(x))
  expect_equal(z$coverage,1)
  expect_true(pd_same(z$cluster,pca_cluster(x,k=2,seed=7,algorithm="Lloyd")$cluster))
})

test_that("PAM uses the requested geometry", {
  skip_if_not_installed("cluster")
  x <- pd_fixture()
  z <- pca_cluster_partition(x,2,"pam",metric="manhattan")
  ref <- cluster::pam(x,2,metric="manhattan",stand=FALSE)
  expect_true(pd_same(z$cluster,ref$clustering))
  expect_equal(unname(z$silhouette_per_obs),unname(cluster::silhouette(z$cluster,stats::dist(x,method="manhattan"))[,"sil_width"]))
  expect_true(is.na(z$wss)); expect_true(is.na(z$ch))
})

test_that("CLARA has reproducible samples and optional exact silhouette", {
  skip_if_not_installed("cluster")
  x <- iris[,1:4]
  z <- pca_cluster_partition(x,3,"clara",seed=8,samples=4,sampsize=20,silhouette=FALSE)
  q <- pca_cluster(x,"clara",k=3,seed=8,samples=4,sampsize=20,silhouette=FALSE)
  expect_true(pd_same(z$cluster,q$cluster)); expect_identical(z$silhouette_status,"disabled")
  expect_equal(z$k,3); expect_true(all(is.na(z$silhouette_per_obs)))
  expect_error(pca_cluster_partition(x,3,"clara",sampsize=3),"sampsize")
  expect_error(pca_cluster_partition(x,3,"clara",max_dist_bytes=1),"workspace")
})

test_that("DBSCAN forwards eps and minPts and excludes noise", {
  skip_if_not_installed("dbscan"); skip_if_not_installed("cluster")
  x <- pd_fixture()
  z <- pca_cluster(x,"dbscan",eps=0.3,minPts=3)
  ref <- dbscan::dbscan(x,eps=0.3,minPts=3)
  expect_identical(z$cluster,as.integer(ref$cluster)); expect_equal(z$k,2)
  expect_equal(z$n_noise,1); expect_equal(z$coverage,10/11)
  expect_true(is.na(z$silhouette_per_obs[11])); expect_equal(z$silhouette_n,10)
  expect_true(is.na(z$ch)); expect_true(is.na(z$wss))
  expect_identical(z$membership$is_noise,z$cluster==0L)
  expect_error(pca_cluster(x,"dbscan",k=2,eps=.3,minPts=3),"omit k")
})

test_that("all-noise and one-group density outputs are valid", {
  skip_if_not_installed("dbscan")
  x <- pd_fixture()
  a <- pca_cluster_density(x,eps=.001,minPts=3)
  b <- pca_cluster_density(x,eps=20,minPts=3)
  expect_equal(a$k,0); expect_equal(a$coverage,0); expect_equal(a$n_noise,11)
  expect_equal(b$k,1); expect_equal(b$coverage,1)
  expect_identical(a$silhouette_status,"undefined"); expect_identical(b$silhouette_status,"undefined")
  expect_true(all(is.na(a$silhouette_per_obs))); expect_true(all(is.na(b$silhouette_per_obs)))
})

test_that("HDBSCAN keeps engine diagnostics with row identities", {
  skip_if_not_installed("dbscan")
  x <- pd_fixture(); z <- pca_cluster(x,"hdbscan",minPts=3)
  ref <- dbscan::hdbscan(x,minPts=3)
  expect_identical(z$cluster,as.integer(ref$cluster))
  expect_equal(z$membership$membership_strength,ref$membership_prob)
  expect_equal(z$membership$outlier_score,ref$outlier_scores)
  expect_equal(z$k,length(unique(z$cluster[z$cluster>0])))
  expect_error(pca_cluster_density(x,"hdbscan",eps=.2,minPts=3),"only to DBSCAN")
})

test_that("invalid controls and memory budgets fail explicitly", {
  x <- pd_fixture()
  expect_error(pca_cluster_partition(x,1.5),"integer")
  expect_error(pca_cluster_partition(x,2,metric="manhattan"),"Euclidean")
  expect_error(pca_cluster_partition(x,2,seed=-1),"seed")
  expect_error(pca_cluster_partition(x,2,stand=TRUE),"Unsupported")
  expect_error(pca_cluster_density(x,eps=-1,minPts=3),"positive")
  expect_error(pca_cluster_density(x,eps=.3,minPts=12),"minPts")
  z <- pca_cluster_partition(x,2,seed=7,max_dist_bytes=1)
  expect_identical(z$silhouette_status,"distance_budget_exceeded")
  expect_true(all(is.na(z$silhouette_per_obs)))
})

test_that("experimental clustering uses active rows and no supplementary memberships", {
  m <- data.frame(observation_id=rownames(iris),trt=iris$Species)
  d <- pca_data(iris[,1:4],metadata=m); g <- pca_design(d,"trt")
  i <- pca_experiment(d,g,ncomp=2); a <- pca_experiment(d,g,level="means",ncomp=2)
  zi <- pca_cluster_partition(i,k=2,seed=7)
  za <- pca_cluster_partition(a,k=2,seed=7,space="preprocessed")
  expect_identical(zi$level,"individual"); expect_identical(za$level,"means")
  expect_identical(zi$metadata$observation_id,zi$observation_id)
  expect_equal(nrow(zi$membership),150); expect_equal(nrow(za$membership),3)
  expect_equal(za$scores,a$processed_data)
})

test_that("legacy workflows cannot treat density noise as a group", {
  x <- pd_fixture()
  cmp <- pca_cluster_compare(x,methods=c("dbscan","kmeans"),seed=7)
  expect_identical(cmp$comparison$status[1],"failed")
  expect_true("dbscan" %in% names(cmp$errors))
  expect_error(pca_cluster_stability(x,method="dbscan"),"positive finite eps")
  expect_error(pca_cluster_report(x,method="dbscan"),"positive finite eps")
  expect_error(pca_cluster_boundary(x,c(rep(1L,10),0L)),"Noise label")
})

test_that("default partition evaluation can disable gap and guards custom geometry", {
  x <- pd_fixture()
  a <- pca_cluster_evaluate(x,method="kmeans",k_range=c(2,4),B=0)
  expect_equal(a$evaluation$k,c(2,4)); expect_false("gap" %in% names(a$evaluation))
  skip_if_not_installed("cluster")
  b <- pca_cluster_evaluate(x,method="pam",metric="manhattan",B=0,k_range=2:3)
  expect_true(all(is.na(b$evaluation$wss)))
  expect_equal(pca_cluster_report(x,method="pam",metric="manhattan",B=0,k_range=2:3)$distance_method,"manhattan")
})
