projection_fixture <- function() {
  m <- data.frame(observation_id = letters[1:8], trt = c("A","A","B","B","B","C","C","C"),
                  w = c(1,3,2,1,1,4,1,2), stringsAsFactors = FALSE)
  X <- cbind(y=c(2,6,4,8,10,3,9,12), z=c(10,4,5,2,8,7,3,1), h=c(3,9,2,6,5,10,2,8))
  d <- pca_data(X, observation_id=m$observation_id, metadata=m)
  list(d=d, g=pca_design(d,"trt"))
}
projection_matrix <- function(x) as.matrix(x[,grepl("^PC[0-9]+$",names(x)),drop=FALSE])

test_that("supplementary rows use the frozen means geometry and source IDs", {
  x <- projection_fixture(); f <- pca_experiment(x$d,x$g,level="means",ncomp=2)
  p <- pca_project_replicates(f)
  expect_identical(p$observations$observation_id,rownames(x$d$data))
  expect_equal(unname(projection_matrix(p$observations)),unname(predict(f,x$d$data)),tolerance=1e-12)
  expect_equal(unname(projection_matrix(p$profiles)),unname(f$scores),tolerance=1e-12)
  expect_equal(projection_matrix(p$profiles),projection_matrix(p$score_centroids),tolerance=1e-10)
  expect_identical(p$observation_role,"supplementary_raw_rows")
  expect_equal(nrow(p$profiles),3)
  expect_equal(nrow(p$observations),8)
})

test_that("weighted centroids preserve the effective weights and individual geometry", {
  x <- projection_fixture(); f <- pca_experiment(x$d,x$g,ncomp=2)
  p <- pca_project_centroids(f,weights="w")
  a <- pca_aggregate(x$d,x$g,weights="w")
  expect_equal(unname(projection_matrix(p$profiles)),unname(predict(f,a$data$data)))
  expect_equal(projection_matrix(p$profiles),projection_matrix(p$score_centroids),tolerance=1e-10)
  expect_identical(p$membership,a$membership)
  expect_equal(unname(projection_matrix(p$observations)),unname(f$scores))
  q <- pca_project_replicates(pca_experiment(x$d,x$g,level="weighted_means",weights="w"))
  expect_equal(projection_matrix(q$profiles),projection_matrix(q$score_centroids),tolerance=1e-10)
})

test_that("nonlinear transformations distinguish projected means and score centroids", {
  x <- projection_fixture()
  f <- pca_experiment(x$d,x$g,level="means",transform="log1p",ncomp=2)
  p <- pca_project_replicates(f)
  expect_gt(max(abs(projection_matrix(p$profiles)-projection_matrix(p$score_centroids))),1e-4)
  f <- pca_experiment(x$d,x$g,transform="sqrt",ncomp=2)
  p <- pca_project_centroids(f)
  expect_gt(max(abs(projection_matrix(p$profiles)-projection_matrix(p$score_centroids))),1e-4)
})

test_that("comparison is invariant to component sign and within-space rotation", {
  x <- projection_fixture(); f <- pca_experiment(x$d,x$g,ncomp=2)
  g <- f; Q <- matrix(c(0,-1,1,0),2)
  g$loadings[,] <- f$loadings %*% Q; g$scores[,] <- f$scores %*% Q
  # Synthetic axis rotation only for the geometry invariant, not a refitted PCA.
  c <- pca_compare_levels(list(original=f,rotated=g),ncomp=2)
  expect_equal(c$pairs$overlap,1,tolerance=1e-12)
  expect_lt(c$pairs$max_angle_deg,1e-5)
  expect_identical(c$source_ids,rownames(x$d$data))
})

test_that("different levels compare on identical original rows", {
  x <- projection_fixture(); f <- pca_experiment(x$d,x$g,ncomp=2)
  g <- pca_experiment(x$d,x$g,level="means",ncomp=2)
  h <- pca_experiment(x$d,x$g,level="weighted_means",weights="w",ncomp=2)
  c <- pca_compare_levels(list(i=f,m=g,w=h))
  expect_equal(nrow(c$pairs),3); expect_equal(nrow(c$angles),6)
  expect_true(all(c$pairs$overlap>=0 & c$pairs$overlap<=1))
  expect_true(all(c$angles$angle_deg>=0 & c$angles$angle_deg<=90))
  expect_equal(c$summary$fitted_rows,c(8,3,3))
  expect_equal(c$summary$variance_fraction_own_fit,c(sum(f$variance_explained),sum(g$variance_explained),sum(h$variance_explained)))
  rev_c <- pca_compare_levels(list(m=g,i=f))
  expect_equal(c$pairs$overlap[1],rev_c$pairs$overlap,tolerance=1e-12)
})

test_that("rank deficiency, mismatched source, and invalid requests are rejected", {
  x <- projection_fixture(); f <- pca_experiment(x$d,x$g,ncomp=2)
  expect_error(pca_project_replicates(f),"mean-profile")
  g <- pca_experiment(x$d,x$g,level="means")
  expect_error(pca_project_centroids(g),"individual-observation")
  expect_error(pca_project_replicates(g,ncomp=3),"ncomp")
  expect_error(pca_compare_levels(list(f,g)),"named")
  d <- pca_data(x$d$data*2,metadata=x$d$metadata); h <- pca_experiment(d,pca_design(d,"trt"),ncomp=2)
  expect_error(pca_compare_levels(list(a=f,b=h)),"identical source")
  X <- cbind(y=1:8,z=2*(1:8)); d <- pca_data(X,observation_id=x$d$metadata$observation_id,metadata=x$d$metadata)
  f <- pca_experiment(d,pca_design(d,"trt"),ncomp=2)
  expect_error(pca_compare_levels(list(a=f,b=f)),"rank-deficient")
})

test_that("adjusted active profiles remain distinct from supplementary raw rows", {
  skip_if_not_installed("emmeans")
  x <- projection_fixture(); f <- pca_experiment(x$d,x$g,level="adjusted_means",formula=~trt,ncomp=2)
  p <- pca_project_replicates(f)
  expect_null(p$score_centroids)
  expect_equal(unname(projection_matrix(p$observations)),unname(predict(f,x$d$data)))
  expect_equal(unname(projection_matrix(p$profiles)),unname(f$scores))
  expect_equal(nrow(pca_compare_levels(list(adjusted=f,individual=pca_experiment(x$d,x$g,ncomp=2)))$pairs),1)
})

test_that("serialization and previous creation versions remain compatible", {
  x <- projection_fixture(); f <- pca_experiment(x$d,x$g,level="means")
  f$version <- "0.2.0.9004"
  path <- tempfile(); on.exit(unlink(path)); saveRDS(f,path)
  expect_identical(pca_project_replicates(f),pca_project_replicates(readRDS(path)))
  expect_identical(pca_object_audit(f)$status,"current_schema")
  f$extra$aggregation$membership$effective_weight[1] <- 0
  expect_error(pca_project_replicates(f),"valid classical")
})

test_that("repeated subsamples require explicit centroid weighting", {
  x <- projection_fixture(); m <- x$d$metadata
  m$unit <- c("u1","u1","u2","u2","u3","u4","u5","u6")
  d <- pca_data(x$d$data,metadata=m); g <- pca_design(d,"trt",unit="unit")
  f <- pca_experiment(d,g,ncomp=2)
  expect_error(pca_project_centroids(f),"Multiple rows")
  p <- pca_project_centroids(f,unit_policy="equal_units")
  expect_equal(projection_matrix(p$profiles),projection_matrix(p$score_centroids),tolerance=1e-10)
  expect_equal(p$profiles$n_units,c(1,2,3))
})
