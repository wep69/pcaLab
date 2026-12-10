validation_fixture <- function() {
  matrix(c(0,2,8,10), ncol=1, dimnames=list(letters[1:4],"x"))
}
validation_fit <- function(g, method="hclust", x=validation_fixture(), metric="euclidean") {
  structure(list(method=method,scores=x,cluster=as.integer(g),
    observation_id=rownames(x),distance_method=metric),class="pca_cluster")
}
test_that("Dunn DB CH and WSS match exact references", {
  cl <- validation_fit(c(1,1,2,2)); v <- pca_cluster_validate(cl)$metrics
  expect_equal(v$dunn,3); expect_equal(v$davies_bouldin,.25)
  expect_equal(v$ch,32); expect_equal(v$wss,4)
  expect_equal(v$coverage,1)
  if(requireNamespace("cluster",quietly=TRUE)) expect_equal(v$silhouette, mean(c(1-2/9,1-2/7,1-2/7,1-2/9)))
  expect_equal(pca_cluster_validate(validation_fit(c(2,2,1,1)))$metrics,v)
})
test_that("noise is excluded and all-noise partitions are defined as unavailable", {
  x <- rbind(validation_fixture(),e=100)
  v <- pca_cluster_validate(validation_fit(c(1,1,2,2,0),"dbscan",x))
  expect_equal(v$metrics$coverage,.8); expect_equal(v$metrics$dunn,3)
  expect_true(is.na(v$silhouette_per_obs[5])); expect_true(is.na(v$metrics$ch))
  z <- pca_cluster_validate(validation_fit(rep(0,5),"dbscan",x))$metrics
  expect_equal(z$k,0); expect_equal(z$coverage,0); expect_true(is.na(z$dunn))
})
test_that("non-Euclidean and distance-budget policies are explicit", {
  v <- pca_cluster_validate(validation_fit(c(1,1,2,2),metric="manhattan"))$metrics
  expect_true(all(is.na(v[,c("ch","wss","davies_bouldin")])))
  expect_equal(v$dunn,3)
  z <- pca_cluster_validate(validation_fit(c(1,1,2,2)),max_dist_bytes=1)$metrics
  expect_identical(z$distance_status,"distance_budget_exceeded")
  expect_true(is.na(z$dunn)); expect_equal(z$ch,32)
})
test_that("grid preserves failures and fits once per candidate", {
  x <- validation_fixture(); set.seed(21); before <- .Random.seed
  z <- pca_cluster_grid(x,list(a=list(method="hclust",k=2),
    b=list(method="hclust",k=99),c=list(method="kmeans",k=2)),seed=7)
  expect_identical(.Random.seed,before)
  expect_identical(z$evaluation$status,c("ok","failed","ok"))
  expect_identical(names(z$fits),c("a","c")); expect_true("b" %in% names(z$errors))
  expect_equal(z$agreement$ari,1); expect_equal(z$agreement$common_coverage,1)
})
test_that("agreement is computed on jointly grouped rows", {
  x <- rbind(validation_fixture(),e=100)
  a <- validation_fit(c(1,1,2,2,0),"dbscan",x)
  b <- validation_fit(c(2,2,1,1,3),"hclust",x)
  z <- pcaLab:::.pca_cluster_agreement(a,b)
  expect_equal(z$ari,1); expect_equal(z$rand,1); expect_equal(z$n_common,4)
  expect_equal(z$common_coverage,.8); expect_false(z$same_grouped_rows)
})
test_that("candidate selection keeps unrounded metric values and requested k", {
  z <- pca_cluster_evaluate(iris[,1:4],method="hclust",k_range=c(2,4),B=0)
  expect_equal(z$evaluation$k,c(2,4)); expect_identical(z$gap_status,"disabled")
  expect_equal(z$recommendations[["davies_bouldin"]],z$evaluation$k[which.min(z$evaluation$davies_bouldin)])
  expect_equal(z$evaluation$dunn[1],pca_cluster_validate(z$fits[["2"]])$metrics$dunn)
})
test_that("Gaussian and fuzzy recommendations use method-specific criteria", {
  skip_if_not_installed("mclust"); skip_if_not_installed("e1071")
  x <- iris[,1:4]
  g <- pca_cluster_evaluate(x,method="mclust",k_range=1:3,B=0,modelNames="EEE",seed=8)
  expect_true(any(is.finite(g$evaluation$bic)))
  expect_equal(g$best_k,g$evaluation$k[which.max(g$evaluation$bic)])
  expect_true(all(g$evaluation$icl <= g$evaluation$bic,na.rm=TRUE))
  f <- pca_cluster_evaluate(x,method="fuzzy",k_range=2:3,B=0,seed=8,nstart=3)
  expect_true(any(is.finite(f$evaluation$xie_beni)))
  expect_equal(f$best_k,f$evaluation$k[which.min(f$evaluation$xie_beni)])
})
test_that("density grid and report retain coverage and do not select k", {
  skip_if_not_installed("dbscan")
  x <- rbind(cbind(0:4/20,0),cbind(3+0:4/20,3),c(10,10))
  z <- pca_cluster_grid(x,list(a=list(method="dbscan",eps=.3,minPts=3),
    b=list(method="dbscan",eps=.001,minPts=3)))
  expect_equal(z$evaluation$coverage,c(10/11,0)); expect_equal(z$evaluation$k,c(2,0))
  r <- pca_cluster_report(x,method="dbscan",eps=.3,minPts=3)
  expect_equal(r$coverage,10/11); expect_equal(r$noise_count,1); expect_true(is.na(r$best_k))
  expect_equal(sum(r$cluster_sizes),10)
})
test_that("comparison respects requested indices and validates row identity", {
  z <- pca_cluster_compare(iris[,1:4],methods=c("kmeans","hclust"),k=3,
    indices=c("dunn","davies_bouldin","BIC"),seed=7)
  expect_true(all(c("dunn","davies_bouldin","bic")%in%names(z$comparison)))
  expect_false("wss"%in%names(z$comparison))
  x <- validation_fit(c(1,1,2,2)); x$observation_id <- rev(x$observation_id)
  expect_error(pca_cluster_validate(x),"identities")
})
