# Assess component and subspace stability

Assess component and subspace stability

## Usage

``` r
pca_stability(
  fit,
  nboot = 500L,
  kmax = min(fit$ncomp, 10L),
  seed = NULL,
  refit = c("same", "classical")
)
```

## Arguments

- fit:

  A `pca_fit` object.

- nboot:

  Number of bootstrap resamples.

- kmax:

  Largest nested subspace dimension assessed.

- seed:

  Optional seed.

- refit:

  Bootstrap refit target: `"same"` for supported engines or
  `"classical"` for an explicitly requested local Euclidean-PCA
  sensitivity analysis.

## Value

Stability summaries based on matched loading similarity and principal
angles of leading spectral subspaces.

## Note

Individual experimental fits are rejected until design-aware inference
or resampling is implemented.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
st <- pca_stability(fit, nboot = 40, seed = 1)
st$summary

# Assess only the leading one-dimensional subspace.
pca_stability(fit, kmax = 1, nboot = 30, seed = 7)$summary
# Covariance PCA instead of standardized PCA.
f2 <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_stability(f2, nboot = 30, refit = "classical", seed = 7)$summary
```
