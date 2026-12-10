test_that("original rule agrees with correlation and contribution thresholds away from boundaries", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  z <- pca_ovalles_collins(f)
  a <- z$axis
  expect_equal(a$eigenvector_threshold,0.5/sqrt(a$eigenvalue))
  expect_equal(a$contribution_threshold_pct,100*0.5^2/a$eigenvalue)
  expect_identical(a$selected,abs(a$eigenvector)>a$eigenvector_threshold)
  far <- !a$near_boundary
  expect_identical(a$selected[far],(abs(a$correlation_loading)>0.5)[far])
  expect_identical(a$selected[far],(a$contribution_pct>a$contribution_threshold_pct)[far])
  expect_true(z$criterion$original_cutoff)
})

test_that("strict equality and negative coefficients have the original meaning", {
  z <- pcaLab:::.pca_oc_axis_rule(c(-0.50001,-0.5,0.49999,0.5,0.50001),rep(1,5),0.5,1e-4)
  expect_identical(z$selected,c(TRUE,FALSE,FALSE,FALSE,TRUE))
  expect_true(all(z$near_boundary))
  # The margin is a difference of numbers near 0.5, so double-precision
  # rounding makes its relative error about 1e-11; 1e-8 remains a tight bound.
  expect_equal(z$correlation_margin,c(1e-5,0,-1e-5,0,1e-5),tolerance=1e-8)
})

test_that("cutoff extension is nested and strictly validated", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  a <- pca_ovalles_collins(f,cutoff=0.50)$axis
  b <- pca_ovalles_collins(f,cutoff=0.60)$axis
  c <- pca_ovalles_collins(f,cutoff=0.70)
  expect_true(all(!c$axis$selected | b$selected))
  expect_true(all(!b$selected | a$selected))
  expect_false(c$criterion$original_cutoff)
  for (bad in list(0.49,0.71,NA_real_,Inf,c(.5,.6),"0.5",NULL,0.5+0i))
    expect_error(pca_ovalles_collins(f,cutoff=bad),"cutoff")
})

test_that("component and variable summaries preserve the requested axes and counts", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  z <- pca_ovalles_collins(f,c(1,3),cutoff=.6)
  expect_identical(z$component$component_index,c(1L,3L))
  expect_identical(z$variable$variable,colnames(f$processed_data))
  expect_equal(sum(z$component$n_selected),sum(z$axis$selected))
  expect_equal(sum(z$variable$n_selected),sum(z$axis$selected))
  expect_identical(z$variable$selected_any,z$variable$n_selected>0)
  expect_identical(z$variable$selected_all,z$variable$n_selected==2)
  expect_equal(z$component$selected_contribution_pct,
    vapply(c(1,3),function(h) sum(z$axis$contribution_pct[z$axis$selected & z$axis$component_index==h]),numeric(1)))
})

test_that("sign reversal preserves selection, contribution and margin", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  a <- pca_ovalles_collins(f)$axis
  f$loadings[,2] <- -f$loadings[,2]; f$scores[,2] <- -f$scores[,2]
  b <- pca_ovalles_collins(f)$axis
  expect_identical(a$selected,b$selected)
  expect_equal(a$correlation_margin,b$correlation_margin)
  expect_equal(a$contribution_pct,b$contribution_pct)
})

test_that("unsupported covariance, constant and uncentered geometries are rejected", {
  expect_error(pca_ovalles_collins(pca_fit(iris[,1:4],scale=FALSE,ncomp=2)),"correlation PCA")
  expect_error(pca_ovalles_collins(pca_fit(iris[,1:4],center=FALSE,ncomp=2)),"centered")
  f <- suppressWarnings(pca_fit(cbind(a=1:5,b=c(2,1,4,2,5),c=rep(3,5)),scale=TRUE,ncomp=1))
  expect_error(pca_ovalles_collins(f),"correlation PCA")
  f <- pca_fit(cbind(a=1:5,b=2*(1:5)),scale=TRUE,ncomp=2)
  expect_error(pca_ovalles_collins(f),"null")
})

test_that("unit variance geometry is accepted regardless of scale label", {
  x <- scale(as.matrix(iris[,1:4]))
  a <- pca_ovalles_collins(pca_fit(x,scale=FALSE,ncomp=2))
  b <- pca_ovalles_collins(pca_fit(iris[,1:4],scale=TRUE,ncomp=2))
  expect_identical(a$axis$selected,b$axis$selected)
  expect_equal(a$axis$correlation_margin,b$axis$correlation_margin,tolerance=1e-9)
})

test_that("experimental means have their own geometry and fit is unchanged", {
  d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
  design <- pca_design(d,"trt")
  f <- pca_experiment(d,design,level="means",ncomp=2)
  before <- serialize(f,NULL)
  z <- pca_ovalles_collins(f,1,cutoff=.6)
  expect_identical(z$criterion$geometry$experimental_level,"means")
  expect_identical(serialize(f,NULL),before)
  expect_identical(z$criterion$inference,"descriptive_only")
  expect_identical(z$criterion$bootstrap,"not_performed")
})

test_that("a historical creation version remains accepted", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  f$version <- "0.4.0.9001"
  expect_false("Unknown creation version." %in% pca_object_audit(f)$issues)
  expect_equal(nrow(pca_ovalles_collins(f)$axis),8)
})
