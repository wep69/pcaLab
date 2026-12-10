# 08. Variable geometry and contributions

Distinguish coefficients, correlation loadings, contributions and representation.

## 01  Interpret distinct metrics

For classical correlation PCA: vⱼₖ is an eigenvector coefficient; rⱼₖ = √λₖ vⱼₖ is a correlation; contribution = 100 vⱼₖ²; cos² = rⱼₖ². Contributions sum to 100% for a nonzero axis. Communality over retained axes is the sum of squared correlations. Do not apply correlation-PCA identities unchanged to other geometries.

```r
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
m <- pca_variable_metrics(f, 1:2)
m$axis
m$variable
```

## 02  Rank and screen

Weighted contribution and communality are proportional in correlation PCA. Avoid double counting. Redundancy based on correlation does not imply biological equivalence.

```r
pca_variable_rank(f, 1:2)$ranking
pca_variable_redundancy(f, 1:2,
  threshold=.9)$groups
```

## 03  Display the right units

Use signed correlation plots to show direction, contribution percentages for relative importance, and communality to show quality of representation. A contribution above 100/p is a descriptive reference, not significance.

```r
if (requireNamespace("ggplot2", quietly=TRUE)) {
  pca_plot_variable(f,"pareto",components=1)
  pca_plot_variable(f,"heatmap",
    metric="correlation_loading")
}
```

## 04  Uncertainty

Use eligible aligned draws to estimate conditional intervals. A missing interval is not a zero contribution. For nearly tied axes emphasize the joint subspace rather than a deceptively precise axis-specific ranking.

```r
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),
  nboot=199, seed=7)
a <- pca_boot_align(b)
v <- pca_boot_variable_metrics(a)
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_variable(v,"dot",
    metric="contribution_pct")
```

**Read next:** v20, v22, v25, v34. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
