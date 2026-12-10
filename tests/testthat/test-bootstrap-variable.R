# Fixed geometry fixture, deliberately not a random bootstrap simulation.
boot_var_fit <- function(rho=.4, scale=TRUE, sd=c(1,1)) {
  U <- stats::contr.helmert(5)[,1:2,drop=FALSE]
  U <- sweep(U,2,sqrt(colSums(U^2)),"/")
  X <- 2*U %*% chol(matrix(c(1,rho,rho,1),2))
  X <- sweep(X,2,sd,"*"); colnames(X) <- c("a","b")
  pca_fit(X,scale=scale,ncomp=2)
}
boot_var_draw <- function(f) {
  list(eigenvalues=f$eigenvalues,full_eigenvalues=f$extra$singular_values^2/(nrow(f$processed_data)-1),
    variance_explained=f$variance_explained,loadings=f$loadings,scores=f$scores,
    correlation_loadings=f$correlation_loadings,processed_sd=apply(f$processed_data,2,stats::sd),
    total_inertia=f$extra$total_variance)
}
boot_var_fixture <- function() {
  f <- boot_var_fit(); plan <- pca_boot_plan(f,"iid",TRUE)
  draws <- lapply(c(.2,.4,.6,.8,0),function(r) boot_var_draw(boot_var_fit(r)))
  draws[6] <- list(NULL)
  ledger <- data.frame(attempt=1:6,status=c(rep("valid",5),"failed"),stringsAsFactors=FALSE)
  b <- structure(list(schema_version=1L,plan=plan,draws=draws,ledger=ledger,n_attempted=6L,
    n_valid=5L,alignment="not_aligned"),class="pca_design_bootstrap")
  pca_boot_align(b)
}
test_that("matched axis summaries and counts use only eligible draws", {
  a <- boot_var_fixture(); m <- pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)
  z <- subset(m$axis,variable=="a" & component_index==2 & metric=="cos2")
  expect_equal(z$n_attempted,6); expect_equal(z$n_eligible,4)
  expect_equal(z$bootstrap_mean,.25,tolerance=1e-8)
  expect_equal(c(z$lower,z$upper),as.numeric(quantile(c(.4,.3,.2,.1),c(.025,.975))),tolerance=1e-8)
})
test_that("full spectral subspace survives internal ties", {
  a <- boot_var_fixture(); m <- pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)
  z <- subset(m$subspace,k==2 & metric=="communality")
  expect_equal(z$n_eligible,rep(5,2)); expect_equal(z$bootstrap_mean,rep(1,2),tolerance=1e-8)
  expect_equal(z$lower,rep(1,2),tolerance=1e-8)
})
test_that("insufficient eligible draws suppress intervals but not summaries", {
  a <- boot_var_fixture(); m <- pca_boot_variable_metrics(a,min_valid=2,min_fraction=.8)
  expect_true(all(!m$axis$sufficient)); expect_true(all(is.na(m$axis$lower)))
  expect_true(all(is.finite(m$axis$bootstrap_mean)))
  expect_true(all(subset(m$subspace,k==2)$sufficient))
})
test_that("OC frequencies recompute the root and preserve strict decisions", {
  a <- boot_var_fixture(); o <- pca_boot_oc(a,cutoffs=c(.55,.6,.65),min_valid=2,min_fraction=0)
  z <- subset(o$axis,variable=="a" & component_index==2 & abs(cutoff-.5)<1e-10)
  expect_equal(z$n_eligible,4); expect_equal(z$n_selected,2)
  expect_equal(z$selection_frequency,.5)
  expect_equal(z$threshold_mean,mean(.5/sqrt(c(.8,.6,.4,.2))),tolerance=1e-8)
  expect_equal(z$margin_mean,mean(sqrt(c(.4,.3,.2,.1))-.5),tolerance=1e-8)
  expect_false(pcaLab:::.pca_oc_axis_rule(.5,1,.5,1e-8)$selected)
  expect_true(all(diff(subset(o$axis,variable=="a" & component_index==2)$selection_frequency)<=0))
})
test_that("joint any and all frequencies use common eligible attempts", {
  a <- boot_var_fixture(); a$draws[[1]]$axis$eligible[1] <- FALSE
  a$draws[[2]]$axis$eligible[2] <- FALSE
  o <- pca_boot_oc(a,step=.2,min_valid=2,min_fraction=0)
  expect_equal(o$n_joint_eligible,2)
  expect_true(all(o$variable$n_eligible==2))
  expect_true(all(o$axis$n_eligible==3))
})
test_that("zero eligible draws produce missing frequencies rather than zero", {
  a <- boot_var_fixture(); for(i in which(a$ledger$alignment_status=="aligned")) a$draws[[i]]$axis$eligible[] <- FALSE
  o <- pca_boot_oc(a,step=.2,min_valid=2,min_fraction=0)
  expect_true(all(o$axis$n_eligible==0)); expect_true(all(is.na(o$axis$selection_frequency)))
  expect_true(all(is.na(o$variable$selection_frequency)))
  m <- pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)
  expect_true(all(is.na(m$axis$bootstrap_mean)))
})
test_that("correlation geometry is required for OC", {
  a <- boot_var_fixture(); b <- a$raw
  b$draws[[1]] <- boot_var_draw(boot_var_fit(.2,scale=FALSE,sd=c(2,1)))
  a <- pca_boot_align(b)
  o <- pca_boot_oc(a,step=.2,min_valid=2,min_fraction=0)
  expect_equal(o$n_noncorrelation_aligned,1)
  f <- boot_var_fit(scale=FALSE,sd=c(2,1))
  b <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=7))
  expect_error(pca_boot_oc(b),"correlation PCA")
})
test_that("invalid settings and corrupt ledgers are rejected", {
  a <- boot_var_fixture()
  expect_error(pca_boot_variable_metrics(a,conf=1),"conf")
  expect_error(pca_boot_variable_metrics(a,min_valid=1),"at least two")
  expect_error(pca_boot_oc(a,cutoffs=c(.6,.55)),"cutoffs")
  a$ledger$attempt[1] <- 9L
  expect_error(pca_boot_variable_metrics(a),"ledger")
})
test_that("real bootstrap workflow returns plot-ready tables without changing raw draws", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),8,seed=12)
  a <- pca_boot_align(b); m <- pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)
  o <- pca_boot_oc(a,step=.05,min_valid=2,min_fraction=0)
  expect_identical(a$raw,b); expect_equal(nrow(m$axis),4*2*5)
  expect_equal(nrow(m$subspace),4*2*4); expect_equal(nrow(o$axis),4*2*5)
  expect_true(all(m$axis$n_eligible<=a$n_aligned)); expect_true(all(o$axis$n_selected<=o$axis$n_eligible))
})
