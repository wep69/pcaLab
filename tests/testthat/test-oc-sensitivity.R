test_that("default grid reproduces every single-cutoff decision", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  z <- pca_oc_sensitivity(f)
  expect_equal(z$grid,seq(.5,.7,by=.01))
  expect_equal(dim(z$selection_matrix),c(12L,21L))
  for (j in seq_along(z$grid)) {
    a <- pca_ovalles_collins(f,cutoff=z$grid[j])$axis
    i <- z$trajectory$cutoff_index==j
    expect_identical(unname(z$selection_matrix[,j]),a$selected)
    expect_identical(z$trajectory$selected[i],a$selected)
    expect_equal(z$trajectory$correlation_margin[i],a$correlation_margin)
  }
})

test_that("custom and irregular grids include endpoints without rounding custom values", {
  f <- pca_fit(iris[,1:4],ncomp=3,scale=TRUE)
  g <- c(.5134567890123456,.59,.68)
  z <- pca_oc_sensitivity(f,c(1,3),cutoffs=g)
  expect_identical(z$grid,c(.5,g,.7))
  expect_equal(pca_oc_sensitivity(f,step=.03)$grid,c(.5,.53,.56,.59,.62,.65,.68,.7))
  expect_equal(pca_oc_sensitivity(f,step=.20)$grid,c(.5,.7))
  expect_equal(length(pca_oc_sensitivity(f,1,step=.0002)$grid),1001L)
  expect_identical(unique(z$axis$component_index),c(1L,3L))
})

test_that("invalid grids and unsupported geometry are rejected", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  for (bad in list(0,-.01,.0001,.21,NA_real_,Inf,c(.01,.02),".01",1i))
    expect_error(pca_oc_sensitivity(f,step=bad),"step")
  for (bad in list(numeric(),c(.6,.5),c(.5,.5),.49,.71,NA_real_,Inf,".6",1i))
    expect_error(pca_oc_sensitivity(f,cutoffs=bad),"cutoffs")
  expect_error(pca_oc_sensitivity(pca_fit(iris[,1:4],scale=FALSE,ncomp=2)),"correlation PCA")
  expect_error(pca_oc_sensitivity(f,components=c(2,1)),"components")
})

test_that("strict endpoint equality and persistence have distinct meanings", {
  g <- c(.5,.6,.7); v <- c(.49,-.5,.6,.7,-.71)
  s <- sapply(g,function(c0) pcaLab:::.pca_oc_axis_rule(v,rep(1,5),c0,1e-8)$selected)
  z <- pcaLab:::.pca_oc_persistence(s,abs(v),g)
  expect_identical(z$persistence_class,c("never","never","sensitive","sensitive","persistent"))
  expect_equal(z$interval_fraction,c(0,0,.5,1,1))
  expect_equal(z$grid_fraction,c(0,0,1/3,2/3,1))
  expect_equal(z$last_selected_grid,c(NA,NA,.5,.6,.7))
  expect_equal(z$first_unselected_grid,c(.5,.5,.6,.7,NA))
})

test_that("continuous persistence and endpoint classes do not depend on grid", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  a <- pca_oc_sensitivity(f)
  b <- pca_oc_sensitivity(f,cutoffs=c(.51,.52,.53,.54,.69))
  expect_equal(a$axis$interval_fraction,b$axis$interval_fraction)
  expect_identical(a$axis$persistence_class,b$axis$persistence_class)
  expect_equal(a$variable$interval_fraction,b$variable$interval_fraction)
  expect_equal(a$axis$critical_cutoff,sqrt(a$axis$eigenvalue)*abs(a$axis$eigenvector))
  expect_true(all(diff(a$overall$n_selected_pairs)<=0))
})

test_that("component and variable counts and contributions are consistent", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  z <- pca_oc_sensitivity(f,c(1,3))
  for (j in seq_along(z$grid)) {
    a <- pca_ovalles_collins(f,c(1,3),cutoff=z$grid[j])
    q <- z$component[z$component$cutoff_index==j,]
    expect_equal(q$n_selected,a$component$n_selected)
    expect_equal(q$selected_contribution_pct,a$component$selected_contribution_pct)
    expect_equal(z$overall$n_variables_any[j],sum(a$variable$selected_any))
    expect_equal(z$overall$n_variables_all[j],sum(a$variable$selected_all))
  }
  expect_true(all(z$variable$all_axes_interval_fraction<=z$variable$interval_fraction))
  expect_true(all(z$variable$all_axes_grid_fraction<=z$variable$grid_fraction))
})

test_that("sign reversals preserve trajectories and persistence", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  a <- pca_oc_sensitivity(f)
  f$loadings[,2] <- -f$loadings[,2]; f$scores[,2] <- -f$scores[,2]
  b <- pca_oc_sensitivity(f)
  expect_identical(a$selection_matrix,b$selection_matrix)
  expect_equal(a$axis$critical_cutoff,b$axis$critical_cutoff)
  expect_equal(a$trajectory,b$trajectory)
})

test_that("experimental mean fits are read without refitting or mutation", {
  d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
  f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=2)
  before <- serialize(f,NULL)
  z <- pca_oc_sensitivity(f,1)
  expect_identical(serialize(f,NULL),before)
  expect_identical(z$criterion$geometry$experimental_level,"means")
  expect_identical(z$criterion$bootstrap,"not_performed")
  expect_identical(z$criterion$inference,"descriptive_only")
})

test_that("previous creation version remains recognized", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  f$version <- "0.4.0.9002"
  expect_false("Unknown creation version." %in% pca_object_audit(f)$issues)
  expect_equal(nrow(pca_oc_sensitivity(f)$axis),8)
})
