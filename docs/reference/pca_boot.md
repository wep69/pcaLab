# Bootstrap PCA uncertainty with component alignment

Bootstrap PCA uncertainty with component alignment

## Usage

``` r
pca_boot(
  fit,
  nboot = 999L,
  refit = c("same", "classical"),
  conf = 0.95,
  seed = NULL
)
```

## Arguments

- fit:

  A fitted `pca_fit` object with loadings.

- nboot:

  Number of bootstrap resamples.

- refit:

  `"same"` attempts the same linear engine; `"classical"` evaluates
  stability of the local PCA geometry.

- conf:

  Confidence level.

- seed:

  Optional seed.

## Value

Bootstrap distributions and confidence intervals for eigenvalues, PVE,
loadings, and correlations.

## Note

Legacy processed-row bootstrap. For original-scale refits use
`pca_boot_plan` and `pca_boot_design`. Experimental fits are rejected
here. Signs are applied consistently; legacy intervals remain
uncalibrated and do not screen eigengaps. For design-aware alignment use
`pca_boot_align`.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
bt <- pca_boot(fit, nboot = 50, seed = 1)
bt$eigenvalue_ci
bt$sign_stability

# Compare a different nominal interval level.
pca_boot(fit, nboot = 30, conf = 0.90, seed = 2)$eigenvalue_ci
# Covariance geometry, with the classical refit explicitly requested.
f2 <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_boot(f2, nboot = 30, refit = "classical", seed = 3)$sign_stability
```
