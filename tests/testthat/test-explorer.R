explorer_settings <- function(...) c(list(variables=names(iris)[1:4]),list(...))

test_that("Explorer matches direct classical PCA and preserves RNG", {
  set.seed(88); old <- .Random.seed
  a <- pca_explorer_analyze(iris,explorer_settings(ncomp=3L))
  f <- pca_fit(pca_data(iris[,1:4],observation_id=paste0("obs",1:150),
    metadata=data.frame(Species=iris$Species,observation_id=paste0("obs",1:150))),scale=TRUE,ncomp=3L)
  expect_equal(a$fit$eigenvalues,f$eigenvalues)
  expect_equal(a$fit$scores,f$scores)
  expect_identical(.Random.seed,old)
  expect_true(all(c("scores","eigenvalues","variable_axis","oc_axis","stage_ledger") %in% names(a$tables)))
})

test_that("Explorer retains exact text IDs and numeric string responses", {
  d <- iris; d$id <- sprintf("%04d",seq_len(nrow(d)));d$Sepal.Length <- as.character(d$Sepal.Length)
  a <- pca_explorer_analyze(d,explorer_settings(id="id"))
  expect_identical(a$tables$scores$observation_id,d$id)
  expect_identical(a$source,d)
  d$id[2] <- d$id[1];expect_error(pca_explorer_analyze(d,explorer_settings(id="id")),"unique")
})

test_that("settings and data reject ambiguous or invalid inputs", {
  expect_error(pca_explorer_analyze(iris,explorer_settings(unknown=TRUE)),"Unknown")
  expect_error(pca_explorer_analyze(iris,explorer_settings(id="Sepal.Length")),"disjoint")
  d<-iris;d$Sepal.Length[1]<-NA_real_
  expect_error(pca_explorer_analyze(d,explorer_settings()),"finite numeric")
  expect_error(pca_explorer_analyze(iris,explorer_settings(ncomp=5)),"rank")
  expect_error(pca_explorer_analyze(iris,explorer_settings(bootstrap=TRUE)),"confirmed")
})

test_that("experimental means preserve fitted level and weights", {
  d<-iris;d$w<-seq_len(nrow(d))
  a<-pca_explorer_analyze(d,explorer_settings(design="CRD",treatment="Species",level="means"))
  b<-pca_explorer_analyze(d,explorer_settings(design="CRD",treatment="Species",level="weighted_means",weight="w"))
  expect_equal(nrow(a$fit$scores),3L);expect_equal(nrow(b$fit$scores),3L)
  expect_identical(a$fit$extra$experiment$level,"means")
  expect_identical(b$fit$extra$experiment$level,"weighted_means")
  expect_false(isTRUE(all.equal(a$fit$data,b$fit$data)))
  expect_error(pca_explorer_analyze(d,explorer_settings(design="CRD",treatment="Species",level="means",ncomp=3)),"ncomp")
})

test_that("restricted adjusted means model runs when emmeans is installed", {
  skip_if_not_installed("emmeans")
  a<-pca_explorer_analyze(iris,explorer_settings(design="CRD",treatment="Species",level="adjusted_means"))
  expect_identical(a$fit$extra$experiment$level,"adjusted_means")
  expect_equal(nrow(a$fit$scores),3L)
})

test_that("optional clustering failure does not destroy core results", {
  a<-pca_explorer_analyze(iris,explorer_settings(cluster="hclust",cluster_dims=3L,ncomp=2L))
  expect_null(a$cluster);expect_s3_class(a$fit,"pca_fit")
  expect_equal(a$ledger$status[a$ledger$stage=="clustering"],"failed")
  b<-pca_explorer_analyze(iris,explorer_settings(cluster="hclust",k=3L))
  expect_s3_class(b$cluster,"pca_cluster");expect_equal(nrow(b$tables$clusters),150L)
})

test_that("bootstrap uses explicit plan and exposes attempt ledger", {
  a<-pca_explorer_analyze(iris,explorer_settings(bootstrap=TRUE,confirm=TRUE,nboot=8L,min_valid=2L,min_fraction=.25))
  expect_s3_class(a$bootstrap,"pca_design_bootstrap")
  expect_equal(nrow(a$tables$bootstrap_ledger),8L)
  expect_s3_class(a$aligned,"pca_aligned_bootstrap")
  expect_s3_class(a$bootstrap_metrics,"pca_boot_variable_metrics")
  expect_s3_class(a$bootstrap_oc,"pca_boot_oc")
})

test_that("committed inputs can reproduce a snapshot", {
  a<-pca_explorer_analyze(iris,explorer_settings(cluster="kmeans"))
  b<-pca_explorer_analyze(a$source,a$settings)
  expect_equal(a$tables$scores,b$tables$scores)
  expect_equal(a$cluster$cluster,b$cluster$cluster)
  expect_identical(a$settings,b$settings)
})

test_that("Explorer builds an app without launching a browser", {
  skip_if_not_installed("shiny");skip_if_not_installed("ggplot2")
  expect_s3_class(pca_explorer_app(run=FALSE),"shiny.appobj")
})

test_that("Explorer server commits, detects drafts and clears failed runs", {
  skip_if_not_installed("shiny");skip_if_not_installed("ggplot2")
  skip_if(utils::packageVersion("shiny") < "1.5.0")
  env<-new.env(parent=asNamespace("pcaLab"))
  sys.source(system.file("shiny","pca_explorer","app.R",package="pcaLab"),envir=env)
  shiny::testServer(env$server,{
    session$setInputs(source="iris",variables=names(iris)[1:4],ncomp=2L,run=0L)
    session$flushReact()
    session$setInputs(run=1L)
    expect_s3_class(committed(),"pca_explorer_result")
    session$setInputs(ncomp=3L)
    expect_match(output$snapshot,"differ")
    expect_equal(committed()$fit$ncomp,2L)
    session$setInputs(ncomp=100L,run=2L)
    expect_null(committed());expect_match(status(),"failed")
  })
})
