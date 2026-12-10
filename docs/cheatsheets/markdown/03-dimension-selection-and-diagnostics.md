# 03. Dimension selection and diagnostics

Triangulate dimensionality, reconstruction error and scientific interpretability.

## 01  Compare retention rules

Scree: shape of spectrum. Cumulative variance: descriptive target. Broken stick and parallel analysis: reference structures. Cross-validation: predictive reconstruction under its holdout scheme. No single criterion is universally optimal.

```r
library(pcaLab)
X <- iris[, 1:4]
f <- pca_fit(X, scale = TRUE)
s <- pca_ncomp(f, methods = c("scree",
  "cumulative", "broken_stick"))
s$recommendations
s$consensus
```

## 02  Independent reference checks

Use fixed seeds for Monte Carlo methods. Choose the null and the holdout scheme deliberately. The small simulation counts below demonstrate the API only.

```r
pca_parallel(X, nperm = 49, null = "normal",
  seed = 1)$k
pca_cv(X, kmax = 3, repeats = 5,
  seed = 1)$table
```

## 03  Inspect residual geometry

A large score distance and a large orthogonal residual answer different questions. Inspect outliers rather than removing them mechanically. Compare reconstruction errors in the same units.

```r
g <- pca_fit(X, scale = TRUE, ncomp = 2)
head(pca_diagnose(g))
r <- pca_reconstruct(g, 2, FALSE)
sqrt(mean((g$processed_data - r)^2))
```

## 04  Permutation inference

Column-wise permutations test a particular independence null; they are not a generic experimental randomization test. Respect exchangeability. The finite-simulation correction is (b+1)/(B+1). Do not interpret a component retention rule as a p-value.

```r
t <- pca_test(f, nperm = 49, seed = 1)
t$global
t$axes
```

**Read next:** v03, v04, v18, v19. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
