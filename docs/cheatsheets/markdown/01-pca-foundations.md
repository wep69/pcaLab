# 01. PCA foundations

Understand the geometry before interpreting any component.

## 01  Geometry

For a centered n × p matrix Z, the singular value decomposition is Z = U D Vᵀ. Scores T = ZV = UD; eigenvalues of the sample covariance are λₖ = dₖ²/(n−1). Columns of V are orthonormal. PCA maximizes projected variance, not biological relevance.

```r
library(pcaLab)
X <- iris[, 1:4]
f <- pca_fit(X, scale = TRUE, ncomp = 3)
summary(f)
```

## 02  Select the geometry

Use covariance PCA when units and relative variances are scientifically meaningful; use correlation PCA when variables on unlike scales should receive equal variance weighting. Standardization is not a substitute for data quality.

```r
g <- pca_fit(X, scale = FALSE, ncomp = 3)
summary(g)
```

## 03  Interpret and reconstruct

For a standardized classical PCA, rⱼₖ = √λₖ vⱼₖ and contribution (%) = 100 vⱼₖ². Squared correlations describe representation, not contribution. Truncated reconstruction in processed coordinates is Tₖ Vₖᵀ. Signs of axes are arbitrary.

```r
pca_variable_metrics(f, 1:2)$axis
r <- pca_reconstruct(f, ncomp = 2)
head(r)
```

## 04  Check before reporting

State the preprocessing, retained axes, variance denominator and variable units. Near-tied eigenvalues make individual directions unstable; interpret the joint subspace. Do not label a component solely from one high loading.

**Read next:** v01, v02, v20. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
