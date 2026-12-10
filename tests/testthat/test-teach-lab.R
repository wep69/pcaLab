test_that("constructed RCBD retains every source plot and five profiles", {
  a<-pca_teach_lab_data()
  expect_s3_class(a,"pca_teach_lab")
  expect_equal(nrow(a$data$data),25L);expect_equal(nrow(a$means$scores),5L)
  expect_true(all(table(a$data$metadata$block,a$data$metadata$treatment)==1))
  expect_identical(a$fit,a$individual)
  expect_identical(pca_teach_lab_data(level="means")$settings$level,"means")
})
test_that("projection satisfies the unit direction Rayleigh identity", {
  for(theta in c(0,45,90,180)) {
    p<-pca_teach_lab_data(angle=theta)$projection
    expect_equal(sum(p$direction^2),1,tolerance=1e-10)
    expect_equal(p$variance,p$rayleigh,tolerance=1e-10)
    expect_true(p$variance<=p$maximum+1e-10)
    expect_equal(drop((p$points-p$foot)%*%p$direction),rep(0,nrow(p$points)),ignore_attr=TRUE,tolerance=1e-10)
  }
})
test_that("eigen and SVD identities agree at both levels", {
  for(lv in c("individual","means")) {
    a<-pca_teach_lab_data(level=lv)$algebra
    expect_equal(unname(a$eigenvalues),unname(a$svd_eigenvalues),tolerance=1e-10)
    expect_lt(a$eigen_residual,1e-9);expect_lt(a$score_residual,1e-9);expect_lt(a$orthogonality_residual,1e-9)
  }
})
test_that("unit conversion affects covariance but not standardized spectra", {
  a<-pca_teach_lab_data(); b<-pca_teach_lab_data("mixed_units")
  expect_equal(unname(a$fit$eigenvalues),unname(b$fit$eigenvalues),tolerance=1e-10)
  expect_equal(a$scaling$correlation_pve,b$scaling$correlation_pve,tolerance=1e-10)
  expect_gt(max(abs(a$scaling$covariance_pve-b$scaling$covariance_pve)),.01)
  expect_null(pca_teach_lab_data(standardize=FALSE)$oc)
})
test_that("reconstruction error decreases and injected observation is retained", {
  a<-pca_teach_lab_data("outlier",rank=1)
  expect_equal(sum(a$data$metadata$injected),1L)
  expect_equal(nrow(a$fit$scores),25L)
  expect_true(all(diff(a$reconstruction$errors$rmse)<=1e-10))
  expect_lt(tail(a$reconstruction$errors$rmse,1),1e-10)
  expect_equal(sum(a$reconstruction$rows$squared_residual),sum((a$reconstruction$processed-a$reconstruction$reconstructed)^2))
})
test_that("Ward and OC are descriptive and use active axes", {
  a<-pca_teach_lab_data(k=4,cutoff=.5);b<-pca_teach_lab_data(k=2,cutoff=.7)
  expect_equal(length(unique(a$cluster$cluster)),4L)
  expect_equal(length(unique(b$cluster$cluster)),2L)
  expect_true(all(!b$oc$axis$selected|a$oc$axis$selected))
  expect_equal(a$oc$axis$selected,abs(a$oc$axis$eigenvector)>a$oc$axis$eigenvector_threshold)
})
test_that("near ties rotate the individual axis but preserve the chosen plane", {
  a<-pcaLab:::.pca_teach_tied_axes(.001,.05);b<-pcaLab:::.pca_teach_tied_axes(.5,.05)
  expect_gt(a$axis_angle_deg,b$axis_angle_deg)
  expect_equal(a$projector_distance,0,tolerance=1e-10)
  expect_equal(b$projector_distance,0,tolerance=1e-10)
})
test_that("bootstrap is explicit, bounded and reproducible", {
  expect_null(pca_teach_lab_data()$bootstrap)
  a<-pca_teach_lab_data(nboot=10,seed=9); b<-pca_teach_lab_data(nboot=10,seed=9)
  expect_identical(a$bootstrap$plan$scheme,"block")
  expect_equal(a$bootstrap$n_attempted,10L)
  expect_equal(a$bootstrap$ledger,b$bootstrap$ledger)
  expect_equal(a$bootstrap_oc$axis,b$bootstrap_oc$axis)
  expect_true(all(a$bootstrap_oc$axis$n_selected<=a$bootstrap_oc$axis$n_eligible))
})
test_that("invalid educational settings fail explicitly", {
  expect_error(pca_teach_lab_data(rank=5),"rank")
  expect_error(pca_teach_lab_data(nboot=9),"nboot")
  expect_error(pca_teach_lab_data(cutoff=.8),"cutoff")
  expect_error(pca_teach_lab_data(standardize=NA),"standardize")
})
test_that("advanced teaching application builds without starting server", {
  skip_if_not_installed("shiny");skip_if_not_installed("ggplot2")
  expect_s3_class(pca_teach_lab_app(run=FALSE),"shiny.appobj")
})
test_that("teaching server commits bootstrap and flags changed settings", {
  skip_if_not_installed("shiny");skip_if_not_installed("ggplot2")
  skip_if(utils::packageVersion("shiny")<"1.5.0")
  e<-new.env(parent=asNamespace("pcaLab"));sys.source(system.file("shiny","pca_teach_lab","app.R",package="pcaLab"),envir=e)
  shiny::testServer(e$server,{
    session$setInputs(scenario="balanced",standardize=TRUE,level="individual",angle=45,rank=2,k=3,cutoff=.5,nboot=10,seed=9,run_boot=0)
    session$flushReact();expect_s3_class(current(),"pca_teach_lab")
    session$setInputs(run_boot=1);expect_true(!is.null(snapshot()))
    session$setInputs(angle=90);expect_match(output$boot_status,"Settings changed")
    session$setInputs(nboot=0,run_boot=2);expect_null(snapshot());expect_match(status(),"failed")
  })
})
