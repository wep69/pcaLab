adjusted_fixture <- function() {
  m <- expand.grid(trt=LETTERS[1:3], block=1:4)
  m <- m[-1,]; m$observation_id <- paste0("p",seq_len(nrow(m)))
  k <- match(m$trt,LETTERS); b <- m$block
  X <- cbind(y=c(2,5,9)[k]+c(0,4,8,12)[b]+sin(seq_len(nrow(m))),
             z=c(8,1,6)[k]+c(8,2,5,0)[b]+cos(seq_len(nrow(m))))
  d <- pca_data(X,observation_id=m$observation_id,metadata=m)
  list(d=d,g=pca_design(d,"trt","block","RCBD"))
}

test_that("unbalanced fixed block means match an independent prediction grid", {
  skip_if_not_installed("emmeans")
  x <- adjusted_fixture(); a <- pca_adjusted_means(x$d,x$g,~trt+block)
  m <- x$d$metadata; m$block <- factor(m$block)
  grid <- expand.grid(trt=LETTERS[1:3],block=levels(m$block))
  for(j in seq_len(ncol(x$d$data))) {
    m$y <- x$d$data[,j]; ref <- stats::lm(y~trt+block,data=m)
    pred <- tapply(stats::predict(ref,grid),grid$trt,mean)
    expect_equal(unname(a$data$data[,j]),as.vector(pred[as.character(a$groups$trt)]),tolerance=1e-10)
  }
  expect_equal(nrow(a$membership),nrow(m)); expect_true(all(a$means$SE>0))
  expect_false(isTRUE(all.equal(a$data$data,pca_aggregate(x$d,x$g)$data$data)))
})

test_that("equal and proportional nuisance weights match direct prediction averaging", {
  skip_if_not_installed("emmeans")
  x <- adjusted_fixture(); a <- pca_adjusted_means(x$d,x$g,~trt+block,marginal_weights="proportional")
  m <- x$d$metadata; m$block <- factor(m$block); m$y <- x$d$data[,1]
  ref <- stats::lm(y~trt+block,data=m)
  grid <- expand.grid(trt=LETTERS[1:3],block=levels(m$block)); grid$p <- predict(ref,grid)
  w <- as.numeric(table(m$block)); z <- vapply(as.character(a$groups$trt),function(t) weighted.mean(grid$p[grid$trt==t],w),numeric(1))
  expect_equal(unname(a$data$data[,1]),unname(z),tolerance=1e-10)
})

test_that("covariate reference values are explicit and missing cells not fabricated", {
  skip_if_not_installed("emmeans")
  m <- data.frame(observation_id=letters[1:12],trt=rep(LETTERS[1:3],each=4),cov=rep(1:4,3))
  d <- pca_data(cbind(y=rep(c(1,3,5),each=4)+2*m$cov+sin(1:12),z=cos(1:12)+m$cov),metadata=m,observation_id=m$observation_id)
  g <- pca_design(d,"trt")
  a <- pca_adjusted_means(d,g,~trt+cov,at=list(cov=2))
  b <- pca_adjusted_means(d,g,~trt+cov)
  expect_equal(b$at$cov,2.5); expect_equal(a$at$cov,2)
  expect_error(pca_adjusted_means(d,g,~trt+cov,at=list(cov=10)),"observed range")
})

test_that("adjusted PCA matches prcomp and retains provenance and guards", {
  skip_if_not_installed("emmeans")
  x <- adjusted_fixture(); f <- pca_experiment(x$d,x$g,level="adjusted_means",formula=~trt+block)
  a <- f$extra$adjustment; ref <- stats::prcomp(a$data$data,scale.=TRUE)
  expect_equal(unname(f$eigenvalues),ref$sdev^2,tolerance=1e-10)
  expect_equal(nrow(pca_experiment_scores(f)),3)
  expect_identical(pca_object_audit(f)$status,"current_schema")
  expect_error(pca_boot(f),"design-aware")
  path <- tempfile(); saveRDS(f,path); h <- readRDS(path); unlink(path)
  expect_identical(pca_experiment_scores(h),pca_experiment_scores(f))
  h$extra$adjustment$means$estimate[1] <- 999
  expect_identical(pca_object_audit(h)$status,"invalid_or_unknown")
})

test_that("omitted blocks, rank deficiency, missing responses and invalid models fail", {
  skip_if_not_installed("emmeans")
  x <- adjusted_fixture()
  expect_error(pca_adjusted_means(x$d,x$g,~trt),"block")
  expect_error(pca_adjusted_means(x$d,x$g,~trt*block),"Rank-deficient")
  expect_error(pca_experiment(x$d,x$g,level="adjusted_means"),"formula")
  expect_error(pca_experiment(x$d,x$g,formula=~trt+block),"Model arguments")
  y <- x$d$data; y[1,1] <- NA_real_; d <- pca_data(y,metadata=x$d$metadata)
  expect_error(pca_adjusted_means(d,x$g,~trt+block),"complete")
})

test_that("repeated designs require the declared random unit and reject subsamples", {
  skip_if_not_installed("emmeans")
  m <- expand.grid(day=1:3,plot=1:6); m$trt <- ifelse(m$plot<=3,"A","B")
  m$observation_id <- paste0("p",1:nrow(m))
  d <- pca_data(cbind(y=seq_len(nrow(m)),z=sin(seq_len(nrow(m)))),metadata=m,observation_id=m$observation_id)
  g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
  expect_error(pca_adjusted_means(d,g,~trt*day),"random intercept")
})

test_that("random intercept means match lmer and emmeans in a controlled repeated design", {
  skip_if_not_installed("emmeans"); skip_if_not_installed("lme4")
  m <- expand.grid(day=1:3,plot=1:12); m$trt <- ifelse(m$plot<=6,"A","B")
  m$observation_id <- paste0("p",1:nrow(m)); u <- rep(c(-5,-3,-1,1,3,5),2)[m$plot]
  y <- 10+2*(m$trt=="B")+m$day+u+sin(seq_len(nrow(m)))
  z <- 5+3*(m$trt=="A")-m$day+2*u+cos(seq_len(nrow(m)))
  d <- pca_data(cbind(y=y,z=z),metadata=m,observation_id=m$observation_id)
  g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
  a <- pca_adjusted_means(d,g,~trt*day,random="plot")
  m$day <- factor(m$day); m$plot <- factor(m$plot); m$y <- y
  ref <- lme4::lmer(y~trt*day+(1|plot),data=m,REML=TRUE)
  tab <- as.data.frame(emmeans::emmeans(ref,c("trt","day"),lmer.df="asymptotic"))
  idx <- match(paste(a$groups$trt,a$groups$day),paste(tab$trt,tab$day))
  expect_equal(unname(a$data$data[,1]),tab$emmean[idx],tolerance=1e-7)
})

test_that("03B fits remain structurally compatible", {
  x <- adjusted_fixture(); f <- pca_experiment(x$d,x$g,level="means")
  f$version <- "0.2.0.9002"
  expect_identical(pca_object_audit(f)$status,"current_schema")
})

test_that("additive model returns only observed factorial cells", {
  skip_if_not_installed("emmeans")
  m <- expand.grid(A=LETTERS[1:2],B=c("dry","wet"),rep=1:4)
  m <- m[!(m$A=="B" & m$B=="wet"),]; m$observation_id <- paste0("p",seq_len(nrow(m)))
  d <- pca_data(cbind(y=seq_len(nrow(m)),z=sin(seq_len(nrow(m)))),metadata=m,observation_id=m$observation_id)
  g <- pca_design(d,c("A","B"),design="factorial")
  a <- pca_adjusted_means(d,g,~A+B)
  expect_equal(nrow(a$data$data),3)
  expect_false(any(a$groups$A=="B" & a$groups$B=="wet"))
})
