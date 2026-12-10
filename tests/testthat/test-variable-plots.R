vp_fit <- function() pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
vp_boot <- function() {
  f <- vp_fit(); a <- pca_variable_metrics(f,1:2)$axis
  a <- a[a$component_index==1,,drop=FALSE]
  d <- data.frame(variable=a$variable,component_index=1L,metric="contribution_pct",estimate=a$contribution_pct,
    lower=a$contribution_pct-1,upper=a$contribution_pct+1,sufficient=c(TRUE,FALSE,TRUE,FALSE),
    n_eligible=c(9,3,9,3),n_attempted=10,eligible_fraction_attempted=c(.9,.3,.9,.3))
  structure(list(axis=d,settings=list(conf=.95)),class="pca_boot_variable_metrics")
}
test_that("axis plot data retain reference contribution percentages", {
  f <- vp_fit(); a <- pca_variable_plot_data(f,components=c(1,3))$data
  expect_equal(a$value,pca_variable_metrics(f,c(1,3))$axis$contribution_pct)
  expect_equal(as.numeric(tapply(a$value,a$index,sum)),c(100,100))
})
test_that("subspace views use spectral prefixes not selected-axis sets", {
  f <- vp_fit(); a <- pca_variable_plot_data(f,scope="subspace",components=3)$data
  expect_equal(a$value,pca_variable_metrics(f,1:3)$variable$subspace_contribution_pct)
  expect_true(all(as.character(a$panel)=="PC1-PC3"))
})
test_that("Pareto ordering and cumulative totals are per panel", {
  a <- pca_variable_plot_data(vp_fit(),"pareto",components=1:2)$data
  for (z in split(a,a$index)) {expect_true(all(diff(z$value)<=0));expect_equal(tail(z$cumulative_pct,1),100)}
  expect_error(pca_variable_plot_data(vp_fit(),"pareto",metric="cos2"),"percent contributions")
})
test_that("insufficient intervals are missing but reference estimates remain", {
  b <- vp_boot(); a <- pca_variable_plot_data(b)$data
  expect_equal(a$value,b$axis$estimate)
  expect_true(all(is.na(a$lower[!a$sufficient])))
  expect_true(all(is.finite(a$lower[a$sufficient])))
  expect_equal(pca_variable_plot_data(b,"eligibility")$data$value,c(.9,.3,.9,.3))
})
test_that("rank and redundancy data retain identities", {
  f <- vp_fit(); r <- pca_variable_plot_data(f,"rank",components=1:2)$data
  expect_equal(r$value,pca_variable_rank(f,1:2)$ranking$rank)
  d <- pca_variable_plot_data(f,"redundancy",components=1:2)
  expect_equal(nrow(d$data),16L);expect_equal(sum(d$data$value[d$data$variable==d$data$panel]),4)
})
test_that("consensus uses the existing descriptive ranks", {
  f <- vp_fit(); d <- pca_variable_plot_data(list(raw=f),"consensus",components=1:2)
  expect_equal(d$data$value,pca_variable_consensus(list(raw=f),1:2)$detail$within_fit_rank)
})
test_that("invalid axes, metric, support and display budget fail explicitly", {
  f <- vp_fit();expect_error(pca_variable_plot_data(f,components=c(2,1)),"increasing")
  expect_error(pca_variable_plot_data(f,metric="communality"),"incompatible")
  expect_error(pca_variable_plot_data(f,max_cells=1),"max_cells")
  expect_error(pca_variable_plot_data(f,"eligibility"),"bootstrap")
  b<-vp_boot();b$axis$n_eligible[1]<-11;expect_error(pca_variable_plot_data(b),"counts")
})
test_that("all seven views produce buildable ggplots", {
  skip_if_not_installed("ggplot2"); f<-vp_fit(); b<-vp_boot()
  for (type in c("dot","heatmap","pareto","rank","redundancy")) {
    p<-pca_plot_variable(f,type,components=1:2);expect_silent(ggplot2::ggplot_build(p))
  }
  expect_silent(ggplot2::ggplot_build(pca_plot_variable(b,"dot")))
  expect_silent(ggplot2::ggplot_build(pca_plot_variable(b,"eligibility")))
  expect_silent(ggplot2::ggplot_build(pca_plot_variable(list(raw=f),"consensus",components=1:2)))
  expect_named(pca_plot_variable_compare(list(a=f,b=f)),c("a","b"))
})
