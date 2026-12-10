oc_plot_fit <- function() pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
oc_plot_fixture <- function() {
  f <- oc_plot_fit(); g <- c(.5,.6,.7)
  a <- do.call(rbind,lapply(g,function(c0) {
    d <- pca_ovalles_collins(f,1:2,c0)$axis
    data.frame(variable=d$variable,component_index=d$component_index,cutoff=c0,
      observed_selected=d$selected,observed_margin=d$correlation_margin,observed_threshold=d$eigenvector_threshold,
      threshold_lower=d$eigenvector_threshold*.9,threshold_upper=d$eigenvector_threshold*1.1,
      margin_lower=d$correlation_margin-.1,margin_upper=d$correlation_margin+.1,
      n_selected=if(c0==.5) 2L else 1L,n_eligible=4L,n_attempted=5L,sufficient=TRUE,
      selection_frequency=if(c0==.5) .5 else .25,eligible_fraction_attempted=.8)
  }))
  v <- do.call(rbind,lapply(g,function(c0) do.call(rbind,lapply(c("any","all"),function(r) {
    d <- subset(a,cutoff==c0)
    data.frame(variable=unique(d$variable),rule=r,cutoff=c0,observed_selected=vapply(unique(d$variable),function(x) {
      z <- d$observed_selected[d$variable==x]; if(r=="any")any(z) else all(z)
    },logical(1)),n_selected=1L,n_eligible=3L,n_attempted=5L,sufficient=FALSE,selection_frequency=1/3,eligible_fraction_attempted=.6)
  }))))
  structure(list(axis=a,variable=v,grid=g,settings=list(components=1:2)),class="pca_boot_oc")
}
test_that("threshold representations preserve original strict selection", {
  f <- oc_plot_fit(); a <- pca_oc_plot_data(f,cutoff=.6)$data
  b <- pca_oc_plot_data(f,cutoff=.6,metric="contribution_pct")$data
  c <- pca_oc_plot_data(f,cutoff=.6,metric="abs_correlation")$data
  expect_equal(b$value,100*a$value^2); expect_equal(b$threshold,100*a$threshold^2)
  expect_equal(c$threshold,rep(.6,nrow(c))); expect_identical(a$selected,b$selected)
  expect_identical(a$selected,pca_ovalles_collins(f,1:2,.6)$axis$selected)
})
test_that("bootstrap threshold bounds transform without changing original contributions", {
  f <- oc_plot_fit(); o <- oc_plot_fixture()
  a <- pca_oc_plot_data(o,metric="contribution_pct",cutoff=.6)$data
  b <- pca_oc_plot_data(f,metric="contribution_pct",cutoff=.6)$data
  expect_equal(a$value,b$value,tolerance=1e-8); expect_equal(a$threshold,b$threshold)
  expect_equal(a$lower,100*(subset(o$axis,cutoff==.6)$threshold_lower)^2)
  expect_true(all(is.na(pca_oc_plot_data(o,metric="abs_correlation")$data$lower)))
})
test_that("missing and insufficient bootstrap frequencies remain distinct", {
  o <- oc_plot_fixture(); o$axis$n_eligible[1] <- o$axis$n_selected[1] <- 0L
  o$axis$selection_frequency[1] <- NA_real_; o$axis$eligible_fraction_attempted[1] <- 0
  o$axis$sufficient[1:2] <- FALSE
  d <- pca_oc_plot_data(o,"frequency")$data
  expect_true(is.na(d$value[1])); expect_equal(d$status[1:2],c("Unavailable","Insufficient"))
  expect_equal(d$value[2],.5)
  expect_true(is.na(pca_oc_plot_data(o,"margin")$data$lower[2]))
})
test_that("joint rule uses stored common denominator", {
  o <- oc_plot_fixture(); d <- pca_oc_plot_data(o,"frequency",scope="variable",rule="all")$data
  expect_true(all(d$n_eligible==3)); expect_true(all(d$value==1/3))
  expect_error(pca_oc_plot_data(o,"frequency",components=1,scope="variable"),"all original")
})
test_that("deterministic persistence and count match sensitivity tables", {
  f <- oc_plot_fit(); s <- pca_oc_sensitivity(f,1:2,step=.05)
  d <- pca_oc_plot_data(f,"persistence",scope="variable",rule="all",step=.05)$data
  expect_equal(d$value,s$variable$all_axes_interval_fraction)
  a <- pca_oc_plot_data(f,"count",step=.05)$data
  for(pc in unique(a$panel)) expect_equal(subset(a,panel==pc)$value,s$component$n_selected[s$component$component==pc])
  expect_error(pca_oc_plot_data(f,"persistence",max_cells=1),"max_cells")
})
test_that("incompatible modes and corrupt denominators fail", {
  f <- oc_plot_fit(); o <- oc_plot_fixture()
  expect_error(pca_oc_plot_data(o,cutoff=.55),"not stored")
  expect_error(pca_oc_plot_data(f,"frequency"),"require")
  expect_error(pca_oc_plot_data(o,"persistence"),"deterministic")
  expect_error(pca_oc_plot_data(f,"margin",scope="variable"),"axis scope")
  o$axis$selection_frequency[1] <- .9
  expect_error(pca_oc_plot_data(o,"frequency"),"denominators")
})
test_that("all eight graphical views build on compatible inputs", {
  skip_if_not_installed("ggplot2"); f <- oc_plot_fit(); o <- oc_plot_fixture()
  for(t in c("threshold","margin","selection","persistence","trajectory","count"))
    expect_silent(ggplot2::ggplot_build(pca_plot_oc(f,t)))
  for(t in c("threshold","margin","selection","trajectory","frequency","eligibility"))
    expect_silent(ggplot2::ggplot_build(pca_plot_oc(o,t)))
  expect_length(pca_plot_oc_compare(list(Original=f,Bootstrap=o),type="margin"),2)
})
test_that("real bootstrap pipeline returns keyed OC plot data", {
  f <- oc_plot_fit(); b <- pca_boot_design(pca_boot_plan(f,"iid",confirm=TRUE),nboot=8,seed=12)
  o <- pca_boot_oc(pca_boot_align(b),step=.05,min_valid=2,min_fraction=0)
  d <- pca_oc_plot_data(o,"frequency")$data
  expect_equal(nrow(d),nrow(o$axis)); expect_equal(d$value,o$axis$selection_frequency)
  expect_true(all(d$n_selected<=d$n_eligible))
})
