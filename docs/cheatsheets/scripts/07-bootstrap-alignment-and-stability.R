# pcaLab 0.8.0.9022 | 09E.3
# Bootstrap, alignment and stability
# Illustrative code; not executed in R in this environment.

# 01  Specify the sampling unit
library(pcaLab)
s <- pca_simulate(n=80, p=5, rank=2, seed=7)
f <- pca_fit(s$data, scale=TRUE, ncomp=2)
p <- pca_boot_plan(f, "iid", confirm=TRUE)
b <- pca_boot_design(p, nboot=199, seed=7)
b$ledger
b$n_valid

# 03  Align axes and subspaces
a <- pca_boot_align(b)
a$axis_summary
a$subspace_summary
v <- pca_boot_variable_metrics(a)
v$axis

# 04  Cluster stability
pca_boot_cluster(b, "kmeans", k=3,
  seed=7)$jaccard_summary
