.boot_exec_plan <- function() pca_boot_plan(pca_fit(iris[,1:4],scale=TRUE,ncomp=2),"iid",TRUE)

test_that("execution controls validate and preserve sequential defaults", {
  expect_identical(pca_boot_control()$workers,1L)
  expect_error(pca_boot_control(0),"workers")
  expect_error(pca_boot_control(batch_size=1.5),"batch_size")
  expect_error(pca_boot_control(max_result_bytes=0),"max_result_bytes")
  expect_error(pca_boot_control(keep_projections=NA),"keep_projections")
  bad <- pca_boot_control(); bad$workers <- 0
  expect_error(pca_boot_design(.boot_exec_plan(),2,control=bad),"workers|control")
})

test_that("batch boundaries preserve attempts, draws and maps", {
  p <- .boot_exec_plan(); set.seed(42); old <- .Random.seed
  a <- pca_boot_design(p,7,seed=17,control=pca_boot_control(batch_size=1))
  b <- pca_boot_design(p,7,seed=17,control=pca_boot_control(batch_size=3))
  expect_identical(.Random.seed,old)
  expect_identical(a$ledger,b$ledger); expect_identical(a$maps,b$maps)
  expect_equal(a$draws,b$draws,tolerance=1e-10)
  expect_equal(b$execution$n_batches,3)
  expect_equal(b$execution$workers_used,1)
  expect_equal(a$execution$task_result_bytes,b$execution$task_result_bytes)
})

test_that("budget aborts without retry and preserves seeded caller RNG", {
  p <- .boot_exec_plan(); set.seed(4); old <- .Random.seed
  expect_error(pca_boot_design(p,3,seed=2,control=pca_boot_control(max_result_bytes=1)),"budget exceeded")
  expect_identical(.Random.seed,old)
})

test_that("compact alignment preserves downstream variable summaries", {
  b <- pca_boot_design(.boot_exec_plan(),6,seed=3)
  a <- pca_boot_align(b)
  z <- pca_boot_align(b,control=pca_boot_control(batch_size=2,keep_projections=FALSE))
  expect_identical(a$ledger,z$ledger)
  expect_equal(a$axis_summary,z$axis_summary); expect_equal(a$subspace_summary,z$subspace_summary)
  expect_gt(a$n_aligned,0)
  i <- which(a$ledger$alignment_status=="aligned")[1]
  expect_true(is.matrix(a$draws[[i]]$subspaces[[1]]$scores))
  expect_null(z$draws[[i]]$subspaces[[1]]$scores)
  expect_null(z$draws[[i]]$subspaces[[1]]$loadings)
  expect_equal(a$draws[[i]]$subspaces[[1]]$rotation,z$draws[[i]]$subspaces[[1]]$rotation)
  expect_lt(z$execution$task_result_bytes,a$execution$task_result_bytes)
  expect_equal(pca_boot_oc(a,min_valid=2,min_fraction=0),pca_boot_oc(z,min_valid=2,min_fraction=0))
  expect_equal(pca_boot_variable_metrics(a,min_valid=2,min_fraction=0),pca_boot_variable_metrics(z,min_valid=2,min_fraction=0))
})

test_that("cluster batch sizing preserves consensus in both modes", {
  b <- pca_boot_design(.boot_exec_plan(),5,seed=3)
  ctl <- pca_boot_control(batch_size=2)
  a <- pca_boot_cluster(b,"hclust",k=3,seed=9)
  z <- pca_boot_cluster(b,"hclust",k=3,seed=9,control=ctl)
  expect_identical(a$ledger,z$ledger); expect_equal(a$consensus_matrix,z$consensus_matrix)
  expect_identical(a$partitions,z$partitions)
  x <- iris[,1:4]
  a <- pca_cluster_stability(x,"kmeans",k=3,nboot=5,seed=7)
  z <- pca_cluster_stability(x,"kmeans",k=3,nboot=5,seed=7,control=ctl)
  expect_identical(a$ledger,z$ledger); expect_equal(a$consensus_matrix,z$consensus_matrix)
})

test_that("nested worker pools are rejected before startup", {
  old <- options(pcaLab.bootstrap.worker=TRUE)
  tryCatch(expect_error(pca_boot_design(.boot_exec_plan(),3,seed=1,control=pca_boot_control(2)),"Nested"), finally=options(old))
})

test_that("attempt failures keep their positions across batches", {
  f <- pca_fit(cbind(a=c(1,2),b=c(2,4)),scale=TRUE,ncomp=1)
  p <- pca_boot_plan(f,"iid",TRUE)
  a <- pca_boot_design(p,40,seed=6,control=pca_boot_control(batch_size=1))
  b <- pca_boot_design(p,40,seed=6,control=pca_boot_control(batch_size=9))
  expect_lt(a$n_valid,40); expect_gt(a$n_valid,0)
  expect_identical(a$ledger,b$ledger); expect_identical(a$maps,b$maps)
  expect_equal(a$draws,b$draws)
})

test_that("installed PSOCK and sequential workflows agree", {
  skip_if(Sys.getenv("PCALAB_TEST_PSOCK")!="1","Explicit socket test opt-in")
  p <- .boot_exec_plan(); ctl <- pca_boot_control(2,batch_size=3)
  set.seed(12); old <- .Random.seed
  a <- pca_boot_design(p,6,seed=5); b <- pca_boot_design(p,6,seed=5,control=ctl)
  expect_identical(.Random.seed,old)
  expect_identical(a$ledger,b$ledger); expect_identical(a$maps,b$maps)
  expect_equal(a$draws,b$draws,tolerance=1e-8)
  expect_equal(b$execution$backend,"PSOCK")
  x <- pca_boot_align(a); y <- pca_boot_align(b,control=ctl)
  expect_identical(x$ledger,y$ledger); expect_equal(x$draws,y$draws,tolerance=1e-8)
  x <- pca_boot_cluster(a,"kmeans",k=3,seed=7); y <- pca_boot_cluster(b,"kmeans",k=3,seed=7,control=ctl)
  expect_identical(x$partitions,y$partitions); expect_equal(x$consensus_matrix,y$consensus_matrix)
  expect_identical(x$ledger$status,y$ledger$status)
})
