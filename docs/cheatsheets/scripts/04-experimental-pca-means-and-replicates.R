# pcaLab 0.8.0.9022 | 09E.3
# Experimental PCA: means and replicates
# Illustrative code; not executed in R in this environment.

# 01  Define the experiment
library(pcaLab)
e <- pca_example_agronomy(seed = 12)
md <- transform(e$metadata,
  observation_id = rownames(e$data))
d <- pca_data(e$data, metadata = md)
g <- pca_design(d, "treatment", block = "block",
  design = "RCBD")
pca_design_audit(g)

# 02  Choose the active rows
i <- pca_experiment(d, g, level = "individual",
  ncomp = 2)
m <- pca_experiment(d, g, level = "means",
  ncomp = 2)

# 03  Adjust and project
if (requireNamespace("emmeans", quietly=TRUE)) {
  a <- pca_experiment(d, g, level="adjusted_means",
    formula=~ treatment + block, ncomp=2)
}
head(pca_project_replicates(m)$observations)

# 04  Compare, not conflate
pca_compare_levels(list(individual=i, means=m))
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_experiment(m, view="combined",
    links=TRUE, labels="profiles")
