test_that("correlation PCA separates eigenvectors, correlations and contributions", {
  f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
  m <- pca_variable_metrics(f)
  expect_true(m$geometry$correlation_pca)
  expect_equal(matrix(m$axis$correlation_loading,4), unname(cor(f$processed_data,f$scores)), tolerance=1e-9)
  expect_equal(matrix(m$axis$contribution_pct,4),100*unname(f$loadings^2))
  expect_equal(as.numeric(tapply(m$axis$contribution_pct,m$axis$component,sum)),rep(100,3))
  expect_equal(sum(m$variable$subspace_contribution_pct),100)
  expect_equal(m$variable$communality,rowSums(unname(f$cos2)))
})

test_that("covariance PCA uses processed standard deviations and full inertia", {
  f <- pca_fit(iris[,1:4], scale=FALSE,ncomp=2)
  m <- pca_variable_metrics(f)
  expect_false(m$geometry$correlation_pca)
  expect_equal(matrix(m$axis$correlation_loading,4),unname(cor(f$processed_data,f$scores)),tolerance=1e-9)
  expect_equal(m$geometry$total_inertia,sum(apply(f$processed_data,2,var)))
  expect_equal(m$geometry$selected_fraction_total,sum(f$variance_explained))
  expect_equal(sum(m$variable$captured_variance),sum(f$eigenvalues))
  expect_false(isTRUE(all.equal(m$axis$covariance_loading,m$axis$correlation_loading)))
})

test_that("nonconsecutive axes accumulate only selected cos2", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=4)
  m <- pca_variable_metrics(f,c(1,3))
  expect_equal(m$variable$communality,rowSums(unname(f$cos2[,c(1,3)])))
  expect_equal(tail(m$axis$cumulative_cos2,4),m$variable$communality)
  expect_equal(sum(m$variable$mean_axis_contribution_pct),100)
  expect_error(pca_variable_metrics(f,c(3,1)),"strictly increasing")
  expect_error(pca_variable_metrics(f,c(1,1)),"strictly increasing")
})

test_that("two observations and one variable retain correct metric shapes", {
  f <- pca_fit(cbind(a=c(1,2),b=c(4,2)),scale=TRUE)
  m <- pca_variable_metrics(f)
  expect_equal(abs(m$axis$correlation_loading),c(1,1))
  expect_equal(dim(f$cos2),c(2L,1L))
  expect_equal(as.numeric(f$cos2),c(1,1))
  g <- pca_fit(matrix(1:5,ncol=1))
  expect_equal(dim(g$communalities),c(1L,1L))
  expect_equal(pca_variable_metrics(g)$axis$contribution_pct,100)
})

test_that("constant variables and null axes are handled separately", {
  f <- pca_fit(cbind(a=1:5,b=2*(1:5),c=rep(3,5)),ncomp=3)
  m <- pca_variable_metrics(f,1)
  expect_true(is.na(m$variable$communality[3]))
  expect_equal(m$variable$captured_variance[3],0)
  expect_equal(m$components$positive,c(TRUE,FALSE,FALSE))
  expect_true(all(is.na(f$contributions[,2:3])))
  expect_equal(as.numeric(f$communalities[1:2,3]),c(1,1))
  expect_error(pca_variable_metrics(f),"null directions")
})

test_that("axis signs and subspace rotations of tied eigenvalues are respected", {
  x <- cbind(a=c(1,-1,0,0),b=c(0,0,1,-1))
  f <- pca_fit(x,ncomp=2)
  a <- pca_variable_metrics(f)
  g <- f; g$loadings[,1] <- -g$loadings[,1]; g$scores[,1] <- -g$scores[,1]
  b <- pca_variable_metrics(g)
  expect_equal(a$variable,b$variable)
  expect_equal(a$axis$correlation_loading[1:2],-b$axis$correlation_loading[1:2])
  Q <- matrix(c(1,1,-1,1),2)/sqrt(2)
  g$loadings[] <- f$loadings %*% Q; g$scores[] <- f$scores %*% Q
  expect_equal(pca_variable_metrics(g)$variable,a$variable,tolerance=1e-9)
})

test_that("old stored metric fields are not trusted or changed", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  a <- pca_variable_metrics(f)
  f$version <- "0.4.0"; f$contributions[] <- -1; f$correlation_loadings[] <- -2
  expect_equal(pca_variable_metrics(f),a)
  expect_true(all(f$contributions == -1))
  expect_length(pca_object_audit(f)$issues,0)
})

test_that("unsupported and corrupted geometries fail explicitly", {
  f <- pca_fit(iris[,1:4],center=FALSE,ncomp=2)
  expect_error(pca_variable_metrics(f),"centered")
  f <- pca_fit(iris[,1:4],method="weighted",ncomp=2)
  expect_error(pca_variable_metrics(f),"unweighted")
  f <- pca_fit(iris[,1:4],ncomp=2); f$scores[1,1] <- f$scores[1,1]+1
  expect_error(pca_variable_metrics(f),"geometry checks")
  f <- pca_fit(iris[,1:4],ncomp=2); rownames(f$loadings) <- rev(rownames(f$loadings))
  expect_error(pca_variable_metrics(f),"identities")
})

test_that("experimental mean profiles retain their fitted level", {
  m <- data.frame(observation_id=rownames(iris),trt=iris$Species)
  d <- pca_data(iris[,1:4],metadata=m)
  design <- pca_design(d,"trt")
  f <- pca_experiment(d,design,level="means",ncomp=2)
  out <- pca_variable_metrics(f)
  expect_identical(out$geometry$experimental_level,"means")
  expect_equal(out$geometry$total_inertia,sum(apply(f$processed_data,2,var)))
})
