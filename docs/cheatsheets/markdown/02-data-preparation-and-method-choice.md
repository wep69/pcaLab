# 02. Data preparation and method choice

Choose an estimator and preprocessing that match the data-generating process.

## 01  Audit the input

Check numeric response columns, missingness, constant variables, units and observation identifiers. Keep factors and identifiers outside the response matrix. Diagnose discrepancies before deciding on treatment.

```r
library(pcaLab)
X <- iris[, 1:4]
pca_doctor(X)
p <- pca_preprocess(X, scale = "uv")
p$audit
```

## 02  Make preprocessing explicit

Centering, scaling and nonlinear transformations change the estimand. log1p requires a valid domain. Document omissions and fit preprocessing using training data for prediction. Do not silently delete extreme observations.

```r
x <- X; x[1, 1] <- NA_real_
pca_preprocess(x, transform = "log1p",
  scale = TRUE, na_action = "omit")$audit
```

## 03  Select a method

Classical: complete quantitative data. Weighted: justified row weights. NIPALS/EM: method-specific missingness assumptions. Sparse: constrained loadings. Robust/cellwise: contamination model. Compositional: logratio coordinates and explicit zero policy. Kernel: nonlinear geometry; do not reuse classical loading formulas.

```r
subset(pca_capabilities(), available)
f <- pca_fit(X, method = "classical",
  scale = TRUE, ncomp = 2)
w <- pca_fit(X, method = "weighted",
  weights = seq_len(nrow(X)), ncomp = 2)
```

## 04  Preserve the contract

Check optional engines before fitting; availability does not prove appropriateness. Record the package version and input transformations. Compare methods only on commensurate targets.

**Read next:** v02, v04–v06, v09, v12. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
