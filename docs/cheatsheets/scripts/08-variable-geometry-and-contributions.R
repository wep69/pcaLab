# pcaLab 0.8.0.9022 | 09E.3
# Variable geometry and contributions
# Illustrative code; not executed in R in this environment.

# 01  Interpret distinct metrics
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
m <- pca_variable_metrics(f, 1:2)
m$axis
m$variable

# 02  Rank and screen
pca_variable_rank(f, 1:2)$ranking
pca_variable_redundancy(f, 1:2,
  threshold=.9)$groups

# 03  Display the right units
if (requireNamespace("ggplot2", quietly=TRUE)) {
  pca_plot_variable(f,"pareto",components=1)
  pca_plot_variable(f,"heatmap",
    metric="correlation_loading")
}

# 04  Uncertainty
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),
  nboot=199, seed=7)
a <- pca_boot_align(b)
v <- pca_boot_variable_metrics(a)
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_variable(v,"dot",
    metric="contribution_pct")
