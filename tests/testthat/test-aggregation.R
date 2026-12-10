aggregate_fixture <- function() {
  m <- data.frame(observation_id = letters[1:8], trt = c("A","A","B","B","B","C","C","C"),
                  w = c(1,3,2,1,1,4,1,2), stringsAsFactors = FALSE)
  X <- cbind(y = c(2,6,4,8,10,3,9,12), z = c(10,4,5,2,8,7,3,1))
  d <- pca_data(X, observation_id=m$observation_id, metadata=m)
  list(d=d, g=pca_design(d, "trt"))
}

test_that("arithmetic profiles, row membership and counts match direct calculations", {
  x <- aggregate_fixture(); a <- pca_aggregate(x$d,x$g)
  ref <- rbind(c(4,7),c(22/3,5),c(8,11/3))
  expect_equal(unname(a$data$data), ref)
  expect_identical(a$groups$trt,c("A","B","C"))
  expect_equal(a$groups$n_observations,c(2,3,3))
  expect_equal(a$groups$n_units,c(2,3,3))
  expect_identical(a$membership$observation_id,rownames(x$d$data))
  expect_equal(as.numeric(tapply(a$membership$effective_weight,a$membership$.pca_group_id,sum)),rep(1,3))
})

test_that("keyed weighted aggregation and normalization are invariant to order and global rescaling", {
  x <- aggregate_fixture(); a <- pca_aggregate(x$d,x$g,"w")
  w <- stats::setNames(x$d$metadata$w,rownames(x$d$data))
  b <- pca_aggregate(x$d,x$g,rev(w)*100)
  expect_equal(a$data$data,b$data$data,tolerance=1e-13)
  expect_equal(unname(a$data$data),rbind(c(5,5.5),c(6.5,5),c(45/7,33/7)))
  g <- pca_design(x$g$metadata[8:1,],"trt")
  expect_equal(pca_aggregate(x$d,g,"w")$data$data,a$data$data)
})

test_that("unit weighting is explicit and unequal subsampling is not concealed", {
  x <- aggregate_fixture(); m <- x$d$metadata
  m$unit <- c("u1","u2","u3","u3","u4","u5","u6","u6")
  d <- pca_data(x$d$data,metadata=m); g <- pca_design(d,"trt",unit="unit")
  expect_error(pca_aggregate(d,g),"Multiple rows")
  a <- pca_aggregate(d,g,unit_policy="equal_units")
  b <- pca_aggregate(d,g,unit_policy="equal_rows")
  expect_equal(unname(a$data$data[2,]),c(8,5.75))
  expect_equal(unname(b$data$data[2,]),c(22/3,5))
  expect_equal(a$groups$n_units,c(2,2,2))
  c <- pca_aggregate(d,g,"w",unit_policy="equal_units")
  expect_equal(unname(c$data$data[2,]),c(23/3,6))
})

test_that("factorial and time cells remain distinct and unobserved combinations are not filled", {
  m <- expand.grid(A=c("a","a:b"), B=c("b:c","c"), time=1:2, rep=1:2)
  m <- m[!(m$A=="a" & m$B=="c" & m$time==2),]
  m$observation_id <- paste0("o",seq_len(nrow(m))); m$unit <- paste(m$A,m$B,m$rep,sep="|")
  d <- pca_data(cbind(y=seq_len(nrow(m)),z=seq_len(nrow(m))^2),observation_id=m$observation_id,metadata=m)
  g <- pca_design(d,c("A","B"),unit="unit",time="time",design="repeated")
  a <- pca_aggregate(d,g)
  expect_equal(nrow(a$data$data),7)
  expect_equal(sum(a$groups$n_observations),nrow(m))
  expect_true(all(a$groups$n_units==2))
})

test_that("mean fits equal independent classical fits and retain original membership", {
  x <- aggregate_fixture()
  for (level in c("means","weighted_means")) {
    w <- if (level=="means") NULL else "w"
    a <- pca_aggregate(x$d,x$g,w)
    f <- pca_experiment(x$d,x$g,level=level,weights=w,ncomp=2)
    ref <- stats::prcomp(a$data$data,scale.=TRUE)
    expect_equal(unname(f$eigenvalues),ref$sdev^2,tolerance=1e-10)
    expect_equal(unname(tcrossprod(f$loadings)),unname(tcrossprod(ref$rotation)),tolerance=1e-10)
    expect_identical(f$extra$aggregation,a)
    expect_identical(f$extra$experiment$row_weighting,"equal_profiles")
    expect_equal(f$extra$experiment$n_observations,8)
    expect_equal(nrow(pca_experiment_scores(f)),3)
    expect_false(".pca_unit_id" %in% names(pca_experiment_scores(f)))
  }
})

test_that("transformation occurs after aggregation and predictions of profiles agree", {
  x <- aggregate_fixture(); a <- pca_aggregate(x$d,x$g)
  f <- pca_experiment(x$d,x$g,level="means",transform="log1p",scale=FALSE)
  Z <- log1p(a$data$data)
  expect_equal(f$processed_data,sweep(Z,2,colMeans(Z),"-"),tolerance=1e-10)
  expect_equal(predict(f,a$data$data),f$scores,tolerance=1e-10)
})

test_that("invalid weights, missing values and constant aggregated variables are rejected", {
  x <- aggregate_fixture()
  for(w in list(rep(1,8),"missing",stats::setNames(c(0,rep(1,7)),letters[1:8]),
                stats::setNames(c(Inf,rep(1,7)),letters[1:8]))) expect_error(pca_aggregate(x$d,x$g,w),"weights")
  expect_error(pca_experiment(x$d,x$g,level="weighted_means"),"requires weights")
  expect_error(pca_experiment(x$d,x$g,level="means",weights="w"),"requires level")
  X <- x$d$data; X[1,1] <- NA_real_; d <- pca_data(X,metadata=x$d$metadata)
  expect_error(pca_aggregate(d,x$g),"complete")
  X <- x$d$data; X[,1] <- c(1,3,2,2,2,2,2,2)
  d <- pca_data(X,metadata=x$d$metadata)
  expect_error(pca_experiment(d,x$g,level="means"),"nonconstant")
  expect_error(pca_experiment(x$d,x$g,level="means",ncomp=3),"ncomp")
})

test_that("aggregation contract survives serialization and detects changed membership", {
  x <- aggregate_fixture(); f <- pca_experiment(x$d,x$g,level="means")
  path <- tempfile(); saveRDS(f,path); h <- readRDS(path); unlink(path)
  expect_identical(pca_experiment_scores(f),pca_experiment_scores(h))
  expect_identical(pca_object_audit(h)$status,"current_schema")
  h$extra$aggregation$membership$effective_weight[1] <- 0
  expect_identical(pca_object_audit(h)$status,"invalid_or_unknown")
  expect_error(pca_experiment_scores(h),"Invalid experimental fit")
  expect_error(pca_attach_design(f,x$g),"aggregated fit")
  f <- pca_experiment(x$d,x$g); f$version <- "0.2.0.9001"
  expect_identical(pca_object_audit(f)$status,"current_schema")
})

test_that("legacy inferential procedures remain blocked on mean fits", {
  x <- aggregate_fixture(); f <- pca_experiment(x$d,x$g,level="means")
  for(fun in list(pca_test,pca_boot,pca_stability,pca_parallel,pca_cv,pca_cluster_stability))
    expect_error(fun(f),"design-aware")
})
