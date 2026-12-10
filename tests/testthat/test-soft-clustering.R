soft_fixture <- function() {
  z <- rbind(cbind(-4 + c(-.4,-.2,0,.2,.4,.1), c(.1,-.3,.4,-.1,.2,-.4)),
             cbind(4 + c(-.3,-.1,0,.2,.5,-.2), c(-.2,.4,-.3,.1,.2,-.1)))
  rownames(z) <- paste0("plot", seq_len(nrow(z)))
  z
}

test_that("Gaussian memberships and BIC match one engine fit", {
  skip_if_not_installed("mclust")
  x <- soft_fixture()
  g <- pca_cluster_probabilistic(x, 2, seed=3, modelNames="EEE")
  expect_equal(unname(g$posterior), unname(g$engine$z), tolerance=1e-7)
  expect_equal(g$bic, g$engine$bic)
  expect_equal(rowSums(g$posterior), setNames(rep(1,nrow(x)),rownames(x)))
  expect_identical(g$observation_id, rownames(x))
  expect_identical(g$membership_kind, "conditional_posterior")
  expect_equal(g$membership$ambiguity, unname(1-apply(g$posterior,1,max)))
})

test_that("One component and invalid Gaussian options are explicit", {
  skip_if_not_installed("mclust")
  x <- soft_fixture()
  g <- pca_cluster(x, "mclust", k=1, modelNames="EEE")
  expect_equal(g$model_k,1); expect_equal(g$k,1)
  expect_true(all(g$membership$entropy == 0))
  expect_true(all(is.na(g$membership$margin)))
  expect_error(pca_cluster_probabilistic(x,2, initialization=list(noise=1)),"noise")
  expect_error(pca_cluster_probabilistic(x,2, G=1), "Unsupported")
})

test_that("Fuzzy objective and indices use the returned degrees", {
  skip_if_not_installed("e1071")
  x <- soft_fixture(); f <- pca_cluster_fuzzy(x,2,seed=7,nstart=4)
  u <- f$membership_matrix
  expect_equal(unname(rowSums(u)), rep(1,nrow(x)))
  expect_true(all(u >= 0 & u <= 1))
  d2 <- sapply(seq_len(2),function(j) rowSums(sweep(x,2,f$centers[j,],"-")^2))
  expect_equal(f$objective,sum(u^2*d2))
  expect_equal(unname(f$fuzzy_indices["partition_coefficient"]),mean(rowSums(u^2)))
  expect_equal(unname(f$fuzzy_indices["xie_beni"]), f$objective/(nrow(x)*as.numeric(stats::dist(f$centers))^2))
  expect_equal(f$objective,min(f$start_diagnostics$objective[f$start_diagnostics$status=="eligible"]))
  expect_identical(f$membership_kind,"fuzzy_degree")
})

test_that("Fuzzy local seed and dispatch preserve reproducibility", {
  skip_if_not_installed("e1071")
  x <- soft_fixture(); set.seed(42); old <- .Random.seed
  a <- pca_cluster_fuzzy(x,2,seed=9,nstart=4)
  expect_identical(.Random.seed,old)
  b <- pca_cluster(x,"fuzzy",k=2,seed=9,nstart=4)
  expect_equal(a$membership_matrix,b$membership_matrix)
  expect_identical(.Random.seed,old)
  expect_error(pca_cluster_fuzzy(x,2,m=1),"greater than one")
  expect_error(pca_cluster_fuzzy(x,2,iter.max=1),"iter.max")
})

test_that("Soft membership diagnostics handle exact ties and empty hard groups", {
  x <- soft_fixture(); a <- pcaLab:::.pca_hierarchy_input(x,NULL,"scores")
  u <- matrix(.5,nrow(x),2)
  u <- pcaLab:::.pca_soft_membership(u,a$sc,2L)
  expect_warning(q <- pcaLab:::.pca_soft_result(a,NULL,"fuzzy",u,"scores",list(),FALSE,1e6,NULL),"no maximum")
  expect_equal(q$model_k,2); expect_equal(q$k,1)
  expect_equal(q$soft_mass$hard_count,c(nrow(x),0))
  expect_equal(q$membership$normalized_entropy,rep(1,nrow(x)))
  expect_equal(q$membership$margin,rep(0,nrow(x)))
  expect_error(pcaLab:::.pca_soft_membership(u*.9,a$sc,2L),"invalid")
  rownames(u) <- rev(rownames(x))
  expect_error(pcaLab:::.pca_soft_membership(u,a$sc,2L),"identifiers")
})

test_that("Soft clustering retains PCA score geometry and budget status", {
  skip_if_not_installed("e1071")
  x <- soft_fixture(); fit <- pca_fit(x,ncomp=2)
  f <- pca_cluster_fuzzy(fit,2,seed=11,nstart=4,max_dist_bytes=1)
  expect_equal(f$scores,fit$scores)
  expect_identical(f$silhouette_status,"distance_budget_exceeded")
  expect_equal(f$coverage,1)
  expect_identical(f$observation_id,rownames(fit$scores))
  expect_s3_class(pca_cluster_stability(x,method="fuzzy",k=2,nboot=3,seed=11,nstart=3),"pca_cluster_stability")
})

test_that("Soft clustering identifies experimental means and individual rows", {
  skip_if_not_installed("e1071")
  meta <- data.frame(observation_id=rownames(iris),trt=iris$Species)
  d <- pca_data(iris[,1:4],metadata=meta); g <- pca_design(d,"trt")
  i <- pca_experiment(d,g,ncomp=2); a <- pca_experiment(d,g,level="means",ncomp=2)
  fi <- pca_cluster_fuzzy(i,2,seed=12,nstart=4)
  fa <- pca_cluster_fuzzy(a,2,seed=12,nstart=4)
  expect_equal(fi$n,150); expect_equal(fa$n,3)
  expect_identical(fi$level,"individual"); expect_identical(fa$level,"means")
  expect_identical(fi$observation_id,as.character(fi$metadata$observation_id))
  expect_identical(fa$observation_id,as.character(fa$metadata$observation_id))
})
