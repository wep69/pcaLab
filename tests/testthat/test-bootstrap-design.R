boot_fixture <- function() {
  m <- expand.grid(day=1:3,plot=1:6)
  m$trt <- rep(rep(LETTERS[1:2],each=3),each=3)
  m$observation_id <- paste0("p",1:18)
  d <- pca_data(cbind(y=1:18,z=sin(1:18)),observation_id=m$observation_id,metadata=m)
  g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
  list(d=d,g=g,f=pca_experiment(d,g,ncomp=1))
}

test_that("explicit confirmation and valid sampling scheme are mandatory", {
  f <- pca_fit(iris[,1:4],ncomp=2)
  expect_error(pca_boot_plan(f,"iid"),"confirm")
  expect_error(pca_boot_plan(f,"block",TRUE),"Only iid")
  expect_error(pca_boot_plan(boot_fixture()$f,"iid",TRUE),"incompatible")
})

test_that("iid draw refits preprocessing from original rows and restores seeded RNG", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  p <- pca_boot_plan(f,"iid",TRUE)
  set.seed(19); old <- .Random.seed
  b <- pca_boot_design(p,3,seed=7,keep_fits=TRUE)
  expect_identical(.Random.seed,old)
  expect_equal(b$n_valid,3)
  a <- b$draws[[1]]; x <- f$data[b$maps[[1]]$source_row,,drop=FALSE]
  expect_equal(unname(a$center),unname(colMeans(x)))
  expect_equal(unname(a$scale),unname(apply(x,2,sd)))
  expect_equal(unname(a$eigenvalues),unname(prcomp(x,scale.=TRUE)$sdev[1:2]^2))
  expect_identical(b$ledger,pca_boot_design(p,3,seed=7)$ledger)
})

test_that("unit bootstrap retains all repeated observations and creates distinct copies", {
  x <- boot_fixture(); p <- pca_boot_plan(x$f,"unit",TRUE)
  b <- pca_boot_sample(p,seed=3)
  expect_equal(nrow(b$map),18)
  expect_equal(b$design$audit$n_units,6)
  expect_equal(as.integer(table(b$map$sampling_copy)),rep(3L,6))
  expect_true(all(vapply(split(b$data$metadata$day,b$map$sampling_copy),function(z) identical(z,1:3),logical(1))))
  expect_false(anyDuplicated(b$map$observation_id)>0)
  expect_equal(as.integer(table(b$data$metadata$trt)),c(9L,9L))
  expect_invisible(pca_validate_design(b$design,b$data))
})

test_that("RCBD block bootstrap relabels block copies and rejects singleton strata", {
  m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
  d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
  f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
  expect_error(pca_boot_plan(f,"unit",TRUE),"two sampling units")
  b <- pca_boot_sample(pca_boot_plan(f,"block",TRUE),seed=2)
  expect_equal(length(unique(b$data$metadata$block)),4)
  expect_true(all(table(b$data$metadata$block,b$data$metadata$trt)==1))
  expect_equal(as.integer(table(b$map$sampling_copy)),rep(3L,4))
})

test_that("whole-plot bootstrap keeps subplots and repeated rows together", {
  m <- expand.grid(sub=LETTERS[1:2],wp=1:6)
  m$main <- rep(rep(c("X","Y"),each=3),each=2)
  m$unit <- 1:12; m$observation_id <- paste0("p",1:12)
  d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
  g <- pca_design(d,c("main","sub"),design="split_plot",unit="unit",whole_plot="wp",whole_plot_factors="main")
  f <- pca_experiment(d,g,ncomp=1)
  expect_error(pca_boot_plan(f,"unit",TRUE),"whole-plot")
  b <- pca_boot_sample(pca_boot_plan(f,"whole_plot",TRUE),seed=8)
  expect_equal(length(unique(b$data$metadata$wp)),6)
  expect_equal(length(unique(b$data$metadata$unit)),12)
  expect_true(all(table(b$data$metadata$wp,b$data$metadata$sub)==1))
})

test_that("weighted means are recomputed using weights of sampled source rows", {
  d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
  w <- setNames(1:150,rownames(iris))
  f <- pca_experiment(d,pca_design(d,"trt"),level="weighted_means",weights=w,ncomp=1)
  b <- pca_boot_design(pca_boot_plan(f,"stratified",TRUE),3,seed=9,keep_fits=TRUE)
  expect_equal(b$n_valid,3)
  a <- b$draws[[1]]$fit$extra$aggregation
  expect_equal(a$membership$input_weight,unname(w[b$maps[[1]]$source_observation_id]))
  for (i in seq_len(nrow(a$groups))) {
    j <- a$membership$.pca_group_id==a$groups$observation_id[i]
    expect_equal(unname(a$data$data[i,]),unname(colSums(a$source_data$data[j,,drop=FALSE]*a$membership$effective_weight[j])))
  }
})

test_that("adjusted means are refitted rather than sampled as fitted profiles", {
  skip_if_not_installed("emmeans")
  d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
  f <- pca_experiment(d,pca_design(d,"trt"),level="adjusted_means",formula=~trt,ncomp=1)
  b <- pca_boot_design(pca_boot_plan(f,"stratified",TRUE),3,seed=9,keep_fits=TRUE)
  expect_equal(b$n_valid,3)
  a <- b$draws[[1]]$fit$extra$adjustment
  expect_equal(nrow(a$source_data$data),150)
  expect_equal(nrow(a$data$data),3)
  expect_equal(unname(a$data$data),unname(pca_aggregate(a$source_data,a$source_design)$data$data),tolerance=1e-8)
})

test_that("degenerate draws are counted without retry and plans reject tampering", {
  f <- pca_fit(cbind(a=c(1,2),b=c(2,4)),ncomp=1)
  p <- pca_boot_plan(f,"iid",TRUE)
  b <- pca_boot_design(p,40,seed=6)
  expect_equal(nrow(b$ledger),40)
  expect_true(b$n_valid<40 && b$n_valid>0)
  expect_true(all(nzchar(b$ledger$reason[b$ledger$status=="failed"])))
  expect_equal(length(b$draws),40)
  p$rows[[1]] <- 2L
  expect_error(pca_boot_sample(p),"Stale")
})

test_that("random-intercept refits preserve the repeated-unit design", {
  skip_if_not_installed("emmeans"); skip_if_not_installed("lme4")
  m <- expand.grid(day=1:4,plot=1:16)
  m$trt <- rep(rep(c("A","B"),each=8),each=4)
  m$observation_id <- paste0("p",1:nrow(m))
  u <- rep(rep(c(-8,-5,-3,-1,1,3,5,8),2),each=4)
  d <- pca_data(cbind(y=20+u+m$day+2*(m$trt=="B")+sin(1:64),
    z=30+2*u+2*m$day+3*(m$trt=="B")+cos(1:64)),observation_id=m$observation_id,metadata=m)
  g <- pca_design(d,"trt",unit="plot",time="day",design="repeated",random="plot")
  f <- pca_experiment(d,g,level="adjusted_means",formula=~trt*day,random="plot",ncomp=1)
  b <- pca_boot_design(pca_boot_plan(f,"unit",TRUE),4,seed=3,keep_fits=TRUE)
  expect_equal(nrow(b$ledger),4)
  expect_gt(b$n_valid,0)
  for (i in which(b$ledger$status=="valid")) {
    a <- b$draws[[i]]$fit$extra$adjustment
    expect_equal(a$source_design$audit$n_units,16)
    expect_true(all(vapply(a$diagnostics,function(z) identical(z$engine,"lmer_REML"),logical(1))))
  }
})

test_that("attached design cannot silently enter legacy row resampling", {
  d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
  f <- pca_attach_design(pca_fit(d,ncomp=2),pca_design(d,"trt"))
  expect_error(pca_boot(f,nboot=3),"design-aware")
  expect_error(pca_boot_plan(f,"iid",TRUE),"Recreate attached-design")
})
