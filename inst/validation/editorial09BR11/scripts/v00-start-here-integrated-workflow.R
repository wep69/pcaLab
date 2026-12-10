# pcaLab 0.8.0.9018 | v00 | Principal Component Analysis: From Mathematical Foundations to Advanced Agricultural and Experimental Applications with pcaLab
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 38, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>")

# ---- block 2, source line 42, {r registry} ----
library(pcaLab)
root <- system.file("validation", "editorial09BR01", package = "pcaLab")
stopifnot(nzchar(root))
registry <- read.csv(file.path(root, "dataset_registry.csv"),
                     stringsAsFactors = FALSE)
get_case <- function(id) {
  row <- registry[registry$dataset == id, , drop = FALSE]
  stopifnot(nrow(row) == 1L)
  d <- read.csv(file.path(root, "datasets", row$file),
                stringsAsFactors = FALSE, colClasses = c(observation_id = "character"))
  vars <- strsplit(row$response_columns, ";", fixed = TRUE)[[1L]]
  stopifnot(!anyDuplicated(d$observation_id), all(vars %in% names(d)))
  x <- d[, vars, drop = FALSE]
  rownames(x) <- d$observation_id
  list(data = d, x = x, vars = vars, registry = row)
}
g01 <- get_case("G01")
g02 <- get_case("G02")
g03 <- get_case("G03")
g07 <- get_case("G07")
g09 <- get_case("G09")

# ---- block 3, source line 88, {r geometry} ----
Z0 <- rbind(c(-2,-1), c(-1,-2), c(1,2), c(2,1))
colnames(Z0) <- c("x1", "x2")
vplus <- c(1,1) / sqrt(2)
vminus <- c(1,-1) / sqrt(2)
S0 <- crossprod(Z0) / (nrow(Z0)-1)
T0 <- Z0 %*% cbind(vplus, vminus)
stopifnot(isTRUE(all.equal(unname(var(T0)), diag(c(6, 2/3)))))
Zhat <- T0[,1,drop=FALSE] %*% t(vplus)
sum((Z0-Zhat)^2) / sum(Z0^2)
pca_teach_rotation()
pca_teach_variance()

# ---- block 4, source line 148, {r spectral} ----
Z <- scale(g07$x)
S <- crossprod(Z) / (nrow(Z)-1)
E <- eigen(S, symmetric = TRUE)
D <- svd(Z)
stopifnot(isTRUE(all.equal(E$values, D$d^2/(nrow(Z)-1), tolerance=1e-10)))
T <- Z %*% E$vectors
stopifnot(max(abs(cov(T)-diag(E$values))) < 1e-10)
f07 <- pca_fit(g07$x, center=TRUE, scale=TRUE, ncomp=5)
pca_table(f07, "eigenvalues")

# ---- block 5, source line 176, {r reconstruction} ----
ranks <- seq_len(ncol(Z))
err <- vapply(ranks, function(k) {
  Vk <- E$vectors[,seq_len(k),drop=FALSE]
  sum((Z-Z %*% Vk %*% t(Vk))^2)/sum(Z^2)
}, numeric(1))
stopifnot(all(diff(err) <= 1e-12))
data.frame(rank=ranks, relative_error=err)
pca_teach_svd()
pca_teach_reconstruction()

# ---- block 6, source line 204, {r audit-scaling} ----
pca_doctor(g01$x, scale=TRUE)
original <- pca_fit(g01$x, scale=TRUE)
converted <- g01$x
converted$yield_t_ha <- 1000 * converted$yield_t_ha
colnames(converted)[1] <- "yield_kg_ha"
f2 <- pca_fit(converted, scale=TRUE)
stopifnot(max(abs(original$eigenvalues-f2$eigenvalues)) < 1e-8)
pca_teach_scaling(g01$x)

# ---- block 7, source line 237, {r retention} ----
sel <- pca_ncomp(f07, methods=c("scree","cumulative","kaiser","broken_stick"),
                 cumulative_threshold=.90)
sel$recommendations
pca_ncomp(f07, methods="parallel", nperm=499, seed=23)$recommendations

# ---- block 8, source line 252, {r permutation} ----
# Teaching assumption: exchangeable independent rows, not field evidence.
pca_test(f07, nperm=999, seed=23)

# ---- block 9, source line 267, {r diagnose} ----
g10 <- get_case("G10")
f10 <- pca_fit(g10$x, scale=TRUE, ncomp=2)
pca_diagnose(f10)
if (requireNamespace("ggplot2", quietly=TRUE)) pca_plot(f10,"diagnostics")

# ---- block 10, source line 310, {r design-contract} ----
make_rcbd <- function(g) {
  m <- g$data[,c("observation_id","trt","block"),drop=FALSE]
  m$trt <- factor(m$trt)
  m$block <- factor(m$block)
  d <- pca_data(g$x, observation_id=m$observation_id, metadata=m)
  des <- pca_design(d, treatment="trt", block="block", design="RCBD")
  list(d=d, des=des)
}
bal <- make_rcbd(g02)
unbal <- make_rcbd(g03)
pca_design_audit(bal$des)
pca_design_audit(unbal$des)
fi <- pca_experiment(bal$d, bal$des, level="individual", scale=TRUE, ncomp=3)
fm <- pca_experiment(bal$d, bal$des, level="means", scale=TRUE, ncomp=3)
pca_experiment_scores(fi)
pca_experiment_scores(fm)
pca_compare_levels(list(individual=fi, means=fm), ncomp=2)

# ---- block 11, source line 334, {r experimental-projection} ----
pro <- pca_project_replicates(fm)
head(pro$observations)
pro$score_centroids
cent <- pca_project_centroids(fi)
cent$profiles
if (requireNamespace("ggplot2", quietly=TRUE)) {
  pca_plot_experiment(fm, view="combined", links=TRUE, labels="profiles")
  pca_plot_experiment(fi, view="combined", profile="score_centroid")
}

# ---- block 12, source line 354, {r weighted} ----
w <- setNames(g02$data$weight, g02$data$observation_id)
fw <- pca_experiment(bal$d, bal$des, level="weighted_means", weights=w,
                     scale=TRUE, ncomp=3)
pca_compare_levels(list(individual=fi, means=fm, weighted=fw), ncomp=2)

# ---- block 13, source line 367, {r adjusted} ----
fu <- pca_experiment(unbal$d, unbal$des, level="means", scale=TRUE, ncomp=3)
if (requireNamespace("emmeans", quietly=TRUE)) {
  adj <- pca_adjusted_means(unbal$d, unbal$des, formula=~trt+block,
                           marginal_weights="equal")
  print(adj$means)
  fa <- pca_experiment(unbal$d, unbal$des, level="adjusted_means",
                      formula=~trt+block, marginal_weights="equal",
                      scale=TRUE, ncomp=3)
  print(pca_compare_levels(list(raw=fu, adjusted=fa), ncomp=2))
}

# ---- block 14, source line 386, {r factorial} ----
g04 <- get_case("G04")
m4 <- g04$data[,c("observation_id","N_level","water"),drop=FALSE]
m4$N_level <- factor(m4$N_level); m4$water <- factor(m4$water)
d4 <- pca_data(g04$x, observation_id=m4$observation_id, metadata=m4)
des4 <- pca_design(d4, treatment=c("N_level","water"), design="factorial",
                   crossed=list(c("N_level","water")))
asca4 <- pca_asca(d4, formula=~N_level*water, design=des4,
                  ncomp=2, nperm=0, engine="auto")

# ---- block 15, source line 437, {r variable-metrics} ----
vm <- pca_variable_metrics(f07, components=1:2)
vm$axis
vm$variable
pca_variable_rank(f07, components=1:2, criterion="contribution")
pca_variable_rank(f07, components=1:2, criterion="communality")
pca_variable_redundancy(f07, components=1:2, threshold=.90)
cor(g07$data$yield_t_ha, f07$scores[,1:2,drop=FALSE])

# ---- block 16, source line 469, {r oc-manual} ----
lambda <- 2; coefficient <- .4
cut <- c(.50,.55,.60,.70)
threshold <- cut/sqrt(lambda)
data.frame(cutoff=cut, threshold=threshold,
           selected=abs(coefficient)>threshold,
           contribution=100*coefficient^2,
           required_contribution=100*cut^2/lambda)

# ---- block 17, source line 487, {r oc-sensitivity} ----
oc50 <- pca_ovalles_collins(f07, components=1:3, cutoff=.50)
oc70 <- pca_ovalles_collins(f07, components=1:3, cutoff=.70)
sens <- pca_oc_sensitivity(f07, components=1:3, step=.01)
oc50$axis
oc70$axis
sens$axis
sens$component
if (requireNamespace("ggplot2", quietly=TRUE)) {
  pca_plot_oc(f07, type="threshold", components=1:3, cutoff=.50)
  pca_plot_oc(f07, type="margin", components=1:3, cutoff=.70)
}

# ---- block 18, source line 533, {r near-tie} ----
g11 <- get_case("G11")
f11 <- pca_fit(g11$x, center=TRUE, scale=FALSE, ncomp=3)
plan11 <- pca_boot_plan(f11, "iid", confirm=TRUE)
ctl <- pca_boot_control(workers=1L, keep_projections=TRUE)
b11 <- pca_boot_design(plan11, nboot=199, seed=11, control=ctl)
a11 <- pca_boot_align(b11, gap_tol=.05, min_similarity=.7, control=ctl)
m11 <- pca_boot_variable_metrics(a11, components=1:2, min_valid=100,
                                 min_fraction=.80)
m11$axis
m11$subspace

# ---- block 19, source line 558, {r design-bootstrap} ----
# Hypothetical exchangeable block population, not fixed-block inference.
plan02 <- pca_boot_plan(fm, scheme="block", confirm=TRUE)
b02 <- pca_boot_design(plan02, nboot=199, seed=42, control=ctl)
a02 <- pca_boot_align(b02, control=ctl)
unc02 <- pca_boot_variable_metrics(a02, components=1:2,
                                 min_valid=100, min_fraction=.80)
occ02 <- pca_boot_oc(a02, components=1:2, cutoffs=c(.50,.60,.70),
                    min_valid=100, min_fraction=.80)
b02$ledger
unc02$subspace
occ02$axis

# ---- block 20, source line 588, {r clustering} ----
f09 <- pca_fit(g09$x, scale=TRUE, ncomp=3)
c09 <- pca_cluster_hierarchical(f09, k=3, dims=1:2, linkage="ward.D2")
pca_cluster_validate(c09)
km09 <- pca_cluster_partition(f09, k=3, method="kmeans", dims=1:2,
                              nstart=25, seed=9)
pca_cluster_evaluate(f09, method="hclust", k_range=2:5, B=0,
                     dims=1:2, linkage="ward.D2")
if (requireNamespace("dbscan", quietly=TRUE)) {
  # Illustrative sensitivity value, not an optimized epsilon.
  pca_cluster_density(f09, method="dbscan", eps=.5, minPts=5, dims=1:2)
}
if (requireNamespace("mclust", quietly=TRUE)) {
  pca_cluster_probabilistic(f09, k=3, dims=1:2, seed=9)
}
pca_cluster_fuzzy(f09, k=3, dims=1:2, m=2, seed=9)

# ---- block 21, source line 628, {r consensus-mini} ----
parts <- cbind(c(1,1,2), c(2,2,1), c(1,NA,2), c(1,0,2))
rownames(parts) <- c("a","b","c")
co <- pca_cluster_consensus(parts, reference=c(1,1,2), min_pair_count=2)
co$consensus_matrix
co$grouped_counts

# ---- block 22, source line 638, {r cluster-bootstrap} ----
b09 <- pca_boot_design(pca_boot_plan(f09,"iid",confirm=TRUE),
                        nboot=199, seed=9, control=ctl)
cb09 <- pca_boot_cluster(b09, method="hclust", k=3, dims=1:2,
                         linkage="ward.D2", min_pair_count=20, control=ctl)
cb09$jaccard_summary
cb09$agreement
cb09$ledger

# ---- block 23, source line 660, {r graphics} ----
if (requireNamespace("ggplot2", quietly=TRUE)) {
  style <- pca_plot_style("double_column", dpi=600)
  pca_plot_cluster(c09, type="scores", style=style)
  pca_plot_variable(f07, type="heatmap", style=style)
  pca_plot_oc(occ02, type="frequency", style=style)
  panels <- pca_plot_3d_static(pca_3d_data(f09, type="scores"), style=style)
  out <- tempfile("pcalab-figures-"); dir.create(out)
  p <- pca_plot_experiment(fm, view="combined", style=style)
  file <- file.path(out,"profiles.pdf")
  pca_export_figure(p,file,style=style)
  pca_graphic_audit(file)
}
if (requireNamespace("plotly", quietly=TRUE)) {
  pca_plot_3d(f09, type="scores")
}

# ---- block 24, source line 686, {r interactive-apps} [REVIEW INTERACTIVE/RENDER] ----
# Construction only: the calls do not launch a blocking local server.
if (requireNamespace("shiny", quietly=TRUE) &&
    requireNamespace("ggplot2", quietly=TRUE)) {
  explorer <- pca_explorer_app(run=FALSE)
  teaching <- pca_teach_lab_app(run=FALSE)
}
pca_teach_lab_data(scenario="mixed_units", standardize=TRUE)

# ---- block 25, source line 698, {r reporting} ----
settings <- list(variables=g02$vars, id="observation_id", design="RCBD",
                 treatment="trt", block="block", level="means",
                 method="classical", scale=TRUE, ncomp=3,
                 cluster="hclust", k=2, cluster_dims=2, bootstrap=FALSE)
result <- pca_explorer_analyze(g02$data, settings=settings)
result$ledger
report <- pca_report_data(result, title="Synthetic block-design PCA",
                          profile="scientific")
destination <- tempfile("pcalab-report-"); dir.create(destination)
pca_report_render(report,file.path(destination,"analysis.md"),figures=FALSE)
if (requireNamespace("rmarkdown", quietly=TRUE) && rmarkdown::pandoc_available()) {
  pca_report_render(report,file.path(destination,"analysis.html"),figures=FALSE)
  pca_report_render(report,file.path(destination,"analysis.docx"),figures=FALSE)
}
sessionInfo()

# ---- block 26, source line 732, {r workflow-one} ----
pca_compare_levels(list(individual=fi, means=fm, weighted=fw), ncomp=2)
pca_project_replicates(fm)$observations
pca_project_centroids(fi)$profiles

# ---- block 27, source line 742, {r workflow-two} ----
if (requireNamespace("emmeans", quietly=TRUE)) {
  adj <- pca_adjusted_means(unbal$d,unbal$des,~trt+block,
                           marginal_weights="equal")
  print(adj$means)
  print(pca_compare_levels(list(arithmetic=fu,adjusted=fa),ncomp=2))
}

# ---- block 28, source line 755, {r workflow-three} ----
p07 <- pca_boot_plan(f07,"iid",confirm=TRUE)
b07 <- pca_boot_design(p07,nboot=199,seed=70,control=ctl)
a07 <- pca_boot_align(b07,control=ctl)
bo07 <- pca_boot_oc(a07,components=1:2,min_valid=100,min_fraction=.80)
bo07$axis
pca_variable_rank(f07,components=1:2,criterion="persistence")

# ---- block 29, source line 768, {r workflow-four} ----
pca_cluster_validate(c09)
pca_cluster_compare(f09, methods=c("kmeans","hclust"), k=3, dims=1:2)
# Labels are arbitrary: inspect the contingency table, not equal label numbers.
table(assigned=c09$cluster, known=g09$data$truth)
cb09$agreement
cb09$jaccard_summary

# ---- block 30, source line 781, {r workflow-five} ----
saveRDS(result, file.path(destination,"trusted_local_result.rds"))
writeLines(capture.output(sessionInfo()), file.path(destination,"session.txt"))
write.csv(settings$variables,file.path(destination,"active_variables.csv"),row.names=FALSE)
# The report object retains tables not all visible in a formatted document.
names(report$tables)
