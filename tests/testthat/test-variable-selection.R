test_that("rankings match metrics and preserve original order on ties", {
  f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
  m <- pca_variable_metrics(f,1:2)$variable
  r <- pca_variable_rank(f,1:2)$ranking
  expect_equal(r$rank[match(m$variable,r$variable)],rank(-m$subspace_contribution_pct))
  expect_equal(r$rank_contribution,r$rank_communality)
})
test_that("persistence and consensus agree with sensitivity", {
  f <- pca_fit(iris[,1:4], scale=TRUE,ncomp=3)
  r <- pca_variable_rank(f,c(1,3),"consensus")$ranking
  s <- pca_oc_sensitivity(f,c(1,3))$variable
  expect_equal(r$interval_fraction,s$interval_fraction[match(r$variable,s$variable)])
  expect_equal(r$rank,rank((r$rank_contribution+r$rank_persistence)/2))
})
test_that("covariance PCA cannot rank OC persistence", {
  f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
  expect_error(pca_variable_rank(f,1,"persistence"),"undefined")
  expect_equal(nrow(pca_variable_rank(f,1,"communality")$ranking),4L)
})
test_that("complete linkage identifies negative redundant pairs", {
  f <- pca_fit(cbind(a=1:6,b=6:1,c=c(1,3,2,5,4,6)),scale=TRUE,ncomp=2)
  r <- pca_variable_redundancy(f,1,threshold=.99)
  expect_equal(r$membership$group[1],r$membership$group[2])
  expect_false(r$membership$group[1]==r$membership$group[3])
  expect_equal(sum(r$membership$representative),2)
  expect_true(all(r$groups$min_abs_correlation>=.99,na.rm=TRUE))
  expect_equal(r$correlation[1,2],-1)
})
test_that("constant variables and singleton groups remain explicit", {
  f <- pca_fit(cbind(a=1:6,b=rep(1,6)),scale=FALSE,ncomp=1)
  r <- pca_variable_redundancy(f,1)
  expect_null(r$tree)
  expect_equal(r$membership$status,c("eligible","constant_excluded"))
  expect_true(is.na(r$membership$group[2]))
  expect_false(r$membership$representative[2])
})
test_that("redundancy rejects bad limits", {
  f <- pca_fit(iris[,1:4],ncomp=2)
  expect_error(pca_variable_redundancy(f,1,threshold=0),"threshold")
  expect_error(pca_variable_redundancy(f,1,max_variables=2),"max_variables")
})
test_that("consensus preserves variable identity across levels", {
  d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
  g <- pca_design(d,"trt")
  i <- pca_experiment(d,g,ncomp=2)
  m <- pca_experiment(d,g,level="means",ncomp=2)
  c <- pca_variable_consensus(list(i=i,m=m),1:2,cutoff=.6)
  expect_equal(c$ranking$mean_rank,unname(rowMeans(c$rank_matrix)[match(c$ranking$variable,rownames(c$rank_matrix))]))
  expect_equal(c$ranking$selected_fraction,unname(rowMeans(c$selection_matrix)[match(c$ranking$variable,rownames(c$selection_matrix))]))
  expect_equal(c$n_fits,2L)
  expect_equal(nrow(c$detail),8L)
})
test_that("single fit consensus and invalid inputs", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  c <- pca_variable_consensus(list(a=f),1:2)
  expect_equal(c$ranking$rank,pca_variable_rank(f,1:2,"consensus")$ranking$rank)
  expect_error(pca_variable_consensus(list(f),1),"named")
  expect_error(pca_variable_consensus(list(a=f,b=f),1),"pca_experiment")
  expect_error(pca_variable_consensus(list(a=f),1,cutoff=.8),"cutoff")
})
