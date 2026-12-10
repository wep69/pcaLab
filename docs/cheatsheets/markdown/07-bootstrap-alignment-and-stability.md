# 07. Bootstrap, alignment and stability

Resample the correct units and separate axis identity from subspace stability.

## 01  Specify the sampling unit

iid is for independent rows. Stratified, unit, block and whole_plot resampling preserve different structures. Choose using the scientific sampling mechanism, not merely a convenient data layout. The following simulation is an API demonstration.

```r
library(pcaLab)
s <- pca_simulate(n=80, p=5, rank=2, seed=7)
f <- pca_fit(s$data, scale=TRUE, ncomp=2)
p <- pca_boot_plan(f, "iid", confirm=TRUE)
b <- pca_boot_design(p, nboot=199, seed=7)
b$ledger
b$n_valid
```

## 02  Refit the complete workflow

Design-aware bootstrap reconstructs the data and re-estimates preprocessing and PCA. Failed draws are logged, not silently replaced. Record valid fraction and seed. Use larger B and calibrate coverage for actual inference.

## 03  Align axes and subspaces

Optimal matching and sign correction address arbitrary axis labeling. Near-tied eigenvalues make individual axes unreliable. Procrustes alignment compares subspaces; rotated axes are not individual eigenvectors with their original eigenvalues.

```r
a <- pca_boot_align(b)
a$axis_summary
a$subspace_summary
v <- pca_boot_variable_metrics(a)
v$axis
```

## 04  Cluster stability

Compare fixed-geometry reampling with complete refits only under comparable sampling assumptions. Inspect eligible denominators, failures, noise, and group-specific Jaccard stability. Conditional percentile intervals do not guarantee nominal coverage.

```r
pca_boot_cluster(b, "kmeans", k=3,
  seed=7)$jaccard_summary
```

**Read next:** v23–v26, v31. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
