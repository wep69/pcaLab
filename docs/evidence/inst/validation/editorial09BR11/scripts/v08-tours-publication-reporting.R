# pcaLab 0.8.0.9018 | v08 | Exploration and Communication: Tours, Publication-Ready Figures, Tables, and Reproducible Reports
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 15, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 21, {r legacy-1, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 67, {r r04-registry, eval=FALSE} ----
library(pcaLab)
root <- system.file("validation", "editorial09BR01", package="pcaLab")
stopifnot(nzchar(root))
registry <- read.csv(file.path(root,"dataset_registry.csv"), stringsAsFactors=FALSE)
get_case <- function(id) {
  r <- registry[registry$dataset==id,,drop=FALSE]
  stopifnot(nrow(r)==1L)
  d <- read.csv(file.path(root,"datasets",r$file),stringsAsFactors=FALSE)
  vars <- strsplit(r$response_columns,";",fixed=TRUE)[[1L]]
  list(data=d, x=as.matrix(d[,vars,drop=FALSE]), registry=r)
}

# ---- block 4, source line 93, {r legacy-2, eval=FALSE} ----
if (requireNamespace("tourr", quietly = TRUE)) {
  pca_tour(
    fit,
    type = "local",
    dims = c(1, 2),
    group = meta$treatment,
    angle = pi / 10,
    max_frames = 60
  )
}

# ---- block 5, source line 108, {r legacy-3, eval=FALSE} ----
if (requireNamespace("tourr", quietly = TRUE)) {
  pca_tour(
    fit,
    type = "grand",
    dims = c(1, 2),
    group = meta$treatment,
    max_frames = 60
  )
}

# ---- block 6, source line 122, {r legacy-4, eval=FALSE} ----
if (requireNamespace("tourr", quietly = TRUE)) {
  pca_tour(
    fit,
    type = "guided",
    dims = c(1, 2),
    group = meta$treatment,
    max_frames = 60
  )
}

# ---- block 7, source line 136, {r legacy-5, eval=FALSE} ----
if (requireNamespace("tourr", quietly = TRUE)) {
  pca_tour(
    fit,
    type = "radial",
    dims = c(1, 2),
    variable = 1,
    max_frames = 60
  )
}

# ---- block 8, source line 150, {r legacy-6, eval=FALSE} ----
if (requireNamespace("tourr", quietly = TRUE)) {
  tour_history <- pca_tour(
    fit,
    type = "history",
    dims = c(1, 2),
    max_frames = 40,
    save_history = TRUE
  )
}

# ---- block 9, source line 164, {r legacy-7, eval=FALSE} ----
if (
  requireNamespace("tourr", quietly = TRUE) &&
  requireNamespace("gifski", quietly = TRUE)
) {
  pca_tour(
    fit,
    type = "local",
    dims = c(1, 2),
    group = meta$treatment,
    gif_file = "pca_local_tour.gif",
    max_frames = 50
  )
}

# ---- block 10, source line 182, {r legacy-8, eval=FALSE} ----
if (requireNamespace("tourr", quietly = TRUE)) {
  tour_cmp <- pca_tour_compare(
    fit,
    dims = c(1, 2),
    max_bases = 50,
    angle = pi / 8
  )

  names(tour_cmp)
}

# ---- block 11, source line 211, {r legacy-9, eval=FALSE} ----
# Component spectrum.
pca_plot(fit, "scree")
pca_plot(fit, "cumulative")

# Observations.
pca_plot(fit, "scores", dims = c(1, 2))
pca_plot(fit, "scores", dims = c(1, 3), group = meta$treatment)

# Variables.
pca_plot(fit, "loadings", component = 1)
pca_plot(fit, "correlation_circle", dims = c(1, 2))
pca_plot(fit, "contributions", component = 1)
pca_plot(fit, "cos2", component = 1)
pca_plot(fit, "biplot", dims = c(1, 2))

# Diagnostics.
pca_plot(fit, "diagnostics")
pca_plot(fit, "reconstruction")

# Inference and stability.
pca_plot(fit, "bootstrap_loadings", component = 1, bootstrap = boot)
pca_plot(fit, "eigen_ci", bootstrap = boot)
pca_plot(fit, "inference_axes", inference = ptest)
pca_plot(fit, "dimension_selection", selection = selection)

# ---- block 12, source line 240, {r legacy-10, eval=FALSE} ----
pca_plot(fit_fpca, "eigenfunctions")

# ---- block 13, source line 246, {r legacy-11, eval=FALSE} ----
pca_plot(fit_dyn, "trajectory")

# ---- block 14, source line 252, {r legacy-12, eval=FALSE} ----
if (requireNamespace("plotly", quietly = TRUE)) {
  p3 <- pca_plot(
    fit,
    type = "scores3d",
    dims = c(1, 2, 3),
    group = meta$treatment
  )

  p3
}

# ---- block 15, source line 269, {r legacy-13, eval=FALSE} ----
pca_export_plot(
  p_scores_grouped,
  "pca_scores.pdf",
  width = 7,
  height = 5,
  dpi = 600
)

# ---- block 16, source line 281, {r legacy-14, eval=FALSE} ----
pca_export_plot(
  p_biplot,
  "pca_biplot.svg",
  width = 7,
  height = 5,
  dpi = 600
)

# ---- block 17, source line 293, {r legacy-15, eval=FALSE} ----
pca_export_plot(
  p_diag,
  "pca_diagnostics.tiff",
  width = 7,
  height = 5,
  dpi = 600
)

# ---- block 18, source line 305, {r legacy-16, eval=FALSE} ----
pca_export_plot(
  p_scree,
  "pca_scree.png",
  width = 7,
  height = 5,
  dpi = 600
)

# ---- block 19, source line 336, {r legacy-17, eval=FALSE} ----
tab_eigen <- pca_table(
  fit,
  type = "eigenvalues"
)

tab_eigen

# ---- block 20, source line 347, {r legacy-18, eval=FALSE} ----
tab_loadings <- pca_table(
  fit,
  type = "loadings"
)

# ---- block 21, source line 356, {r legacy-19, eval=FALSE} ----
tab_scores <- pca_table(
  fit,
  type = "scores"
)

# ---- block 22, source line 365, {r legacy-20, eval=FALSE} ----
tab_var <- pca_table(
  fit,
  type = "variables",
  component = 1
)

# ---- block 23, source line 375, {r legacy-21, eval=FALSE} ----
tab_diag <- pca_table(
  fit,
  type = "diagnostics"
)

# ---- block 24, source line 384, {r legacy-22, eval=FALSE} ----
tab_prep <- pca_table(
  fit,
  type = "preprocessing"
)

# ---- block 25, source line 393, {r legacy-23, eval=FALSE} ----
tab_ncomp <- pca_table(
  fit,
  type = "ncomp",
  selection = selection
)

# ---- block 26, source line 403, {r legacy-24, eval=FALSE} ----
tab_global <- pca_table(
  fit,
  type = "inference_global",
  inference = ptest
)

tab_axes <- pca_table(
  fit,
  type = "inference_axes",
  inference = ptest
)

# ---- block 27, source line 419, {r legacy-25, eval=FALSE} ----
tab_boot <- pca_table(
  fit,
  type = "bootstrap_eigenvalues",
  bootstrap = boot
)

# ---- block 28, source line 429, {r legacy-26, eval=FALSE} ----
tab_assoc <- pca_table(
  fit,
  type = "associations",
  inference = ptest,
  bootstrap = boot,
  association = assoc
)

# ---- block 29, source line 441, {r legacy-27, eval=FALSE} ----
if (requireNamespace("gt", quietly = TRUE)) {
  gt_eigen <- pca_table(
    fit,
    type = "eigenvalues",
    format = "gt"
  )

  gt_eigen
}

# ---- block 30, source line 455, {r legacy-28, eval=FALSE} ----
pca_export_table(tab_eigen, "pca_eigenvalues.csv")
pca_export_table(tab_eigen, "pca_eigenvalues.tsv")
pca_export_table(tab_eigen, "pca_eigenvalues.md")
pca_export_table(tab_eigen, "pca_eigenvalues.tex")

# ---- block 31, source line 464, {r legacy-29, eval=FALSE} ----
if (requireNamespace("openxlsx", quietly = TRUE)) {
  pca_export_table(tab_eigen, "pca_eigenvalues.xlsx")
}

if (requireNamespace("gt", quietly = TRUE)) {
  pca_export_table(tab_eigen, "pca_eigenvalues.html")
}

if (
  requireNamespace("officer", quietly = TRUE) &&
  requireNamespace("flextable", quietly = TRUE)
) {
  pca_export_table(tab_eigen, "pca_eigenvalues.docx")
}

# ---- block 32, source line 487, {r legacy-30, eval=FALSE} ----
pca_report(
  fit,
  file = "agronomy_pca_report.md",
  inference = ptest,
  selection = selection,
  bootstrap = boot
)

# ---- block 33, source line 499, {r legacy-31, eval=FALSE} ----
if (requireNamespace("rmarkdown", quietly = TRUE)) {
  pca_report(
    fit,
    file = "agronomy_pca_report.html",
    inference = ptest,
    selection = selection,
    bootstrap = boot
  )
}

# ---- block 34, source line 539, {r editorial-presets, eval=FALSE} ----
style <- pca_plot_style("single_column", legend_position = "bottom")
fit <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 3)
p <- pca_plot(fit, "scores", group = iris$Species, style = style)
pca_export_plot(p, "scores.png", width = style$width_in,
                height = style$height_in, dpi = style$dpi)
# Same style and group universe for the existing interactive view:
pca_plot(fit, "scores3d", dims = 1:3, group = iris$Species, style = style)

# ---- block 35, source line 557, {r experimental-score-views, eval=FALSE} ----
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
style <- pca_plot_style("double_column", legend_position = "bottom")
pca_plot_experiment(m, view = "combined", links = TRUE, style = style)
pca_plot_experiment(i, region = "hull", style = style)
pca_plot_experiment_compare(list(individual = i, means = m),
  view = "combined", style = style, draw = TRUE)

# ---- block 36, source line 576, {r variable-figures-07d, eval=FALSE} ----
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
style <- pca_plot_style("double_column")
pca_plot_variable(f, "dot", style=style)
pca_plot_variable(f, "pareto", components=1, style=style)
pca_plot_variable(f, "heatmap", metric="cos2", style=style)
pca_plot_variable(f, scope="subspace", components=2:3, style=style)
pca_plot_variable(f, "redundancy", threshold=.9, style=style)

plan <- pca_boot_plan(f, "iid", TRUE)
a <- pca_boot_align(pca_boot_design(plan, 1000, seed=123))
m <- pca_boot_variable_metrics(a)
pca_plot_variable(m, "dot", style=style)
pca_plot_variable(m, "eligibility", style=style)
pca_plot_variable(m, scope="subspace", components=3, style=style)

# ---- block 37, source line 599, {r oc-graphics-07e, eval=FALSE} ----
f <- pca_fit(iris[, 1:4], scale=TRUE, ncomp=2)
style <- pca_plot_style("double_column")
pca_plot_oc(f, "threshold", metric="contribution_pct", cutoff=.60, style=style)
pca_plot_oc(f, "persistence", scope="variable")
pca_plot_oc(f, "count")
plan <- pca_boot_plan(f, "iid", confirm=TRUE)
b <- pca_boot_design(plan, nboot=1000, seed=123)
o <- pca_boot_oc(pca_boot_align(b), step=.01)
pca_plot_oc(o, "frequency")
pca_plot_oc(o, "trajectory", scope="variable", rule="any")
pca_plot_oc(o, "eligibility", cutoff=.60)
pca_plot_oc_compare(list(Observed=f, Bootstrap=o), type="margin", cutoff=.60)

# ---- block 38, source line 620, {r graphics-3d-07f, eval=FALSE} ----
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
d3 <- pca_3d_data(f, group=iris$Species)
pca_plot_3d(d3, alpha=.75)
panels <- pca_plot_3d_static(d3)
panels$axis1_axis3
pca_plot_3d(f, "biplot", vector_scale=3, labels=TRUE)
pca_plot_3d(f, "loadings", metric="correlation_loading")
cl <- pca_cluster_hierarchical(f, k=3)
pca_plot_3d(cl, "clusters")

# ---- block 39, source line 638, {r export-07g, eval=FALSE} ----
style <- pca_plot_style("double_column")
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
p <- pca_plot(f, "scores", style=style)
dir.create("figures", showWarnings=FALSE)
manifest <- pca_export_batch(list("scores.pdf"=p, "scores.png"=p),
                             "figures", style=style)
manifest$ledger
manifest$manifest
pca_graphic_audit("figures/scores.png", style)

# ---- block 40, source line 657, {r report-snapshot, eval=FALSE} ----
a <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4],
                                    ncomp=3, cluster="hclust"))
report <- pca_report_data(a, title="Iris demonstration")
pca_report_render(report, "analysis.html", interactive=TRUE)
pca_report_render(report, "analysis.docx")
pca_report_render(report, "analysis.pdf")
pca_report_render(report, "analysis.md", figures=FALSE)

# ---- block 41, source line 705, {r r04-two-views, eval=FALSE} ----
g <- get_case("G02")
f <- pca_fit(g$x,center=TRUE,scale=TRUE,ncomp=3)
style <- pca_plot_style("double_column",legend_position="bottom")
if (requireNamespace("ggplot2",quietly=TRUE)) {
  p1 <- pca_plot(f,type="scores",dims=c(1,2),group=g$data$trt,style=style)
  p2 <- pca_plot(f,type="scores",dims=c(1,3),group=g$data$trt,style=style)
  print(p1); print(p2)
  d3 <- pca_3d_data(f,type="scores",group=g$data$trt,dims=c(1,2,3))
  panels <- pca_plot_3d_static(d3,style=style)
  names(panels)
}
if (requireNamespace("tourr",quietly=TRUE)) {
  set.seed(4108)
  h <- pca_tour(f,type="local",dims=c(1,2),group=g$data$trt,
                max_frames=10,save_history=TRUE)
  str(h,max.level=1)
}

# ---- block 42, source line 739, {r r04-circle-distance, eval=FALSE} ----
g <- get_case("G07"); z <- scale(g$x)
s <- svd(z); T <- sweep(s$u,2,s$d,"*")
r <- sweep(s$v,2,s$d/sqrt(nrow(z)-1),"*")
stopifnot(max(abs(unname(cor(z,T))-r))<1e-8)
d_all <- as.vector(dist(z)); d_2 <- as.vector(dist(T[,1:2]))
stopifnot(all(d_2<=d_all+1e-10))
mean(d_2/d_all)
f <- pca_fit(g$x,scale=TRUE,ncomp=3)
if (requireNamespace("ggplot2",quietly=TRUE)) pca_plot(f,type="scores")

# ---- block 43, source line 767, {r r04-export-report, eval=FALSE} ----
g <- get_case("G07"); f <- pca_fit(g$x,scale=TRUE,ncomp=3)
dir <- tempfile("pcalab-figures-"); dir.create(dir)
if (requireNamespace("ggplot2",quietly=TRUE)) {
  st <- pca_plot_style("double_column",dpi=600)
  p <- pca_plot(f,"scores",style=st)
  target <- file.path(dir,"scores.png")
  manifest <- pca_export_figure(p,target,style=st)
  print(manifest)
  print(pca_graphic_audit(target,style=st))
}
rpt <- pca_report_data(f,title="Synthetic nutrient PCA",profile="scientific")
pca_report_render(rpt,file.path(dir,"analysis.md"),figures=FALSE)

# ---- block 44, source line 834, {r r04c-pair-distortion, eval=FALSE} ----
g <- get_case("G07")
z <- scale(g$x)
T <- svd(z)$u %*% diag(svd(z)$d)
full <- as.vector(dist(T))^2
shown <- as.vector(dist(T[,1:2,drop=FALSE]))^2
valid <- full > 1e-12
print(quantile(shown[valid]/full[valid],c(0,.25,.5,.75,1)))
stopifnot(abs(sum(shown)/sum(full)-sum(T[,1:2]^2)/sum(T^2))<1e-10)
D <- as.matrix(dist(T)); D2 <- as.matrix(dist(T[,1:2,drop=FALSE]))
F <- D2^2/D^2; diag(F) <- NA_real_; F[D<1e-6] <- NA_real_
pair <- which(F==min(F,na.rm=TRUE),arr.ind=TRUE)[1,]
print(g$data$observation_id[pair])
