# Permutation tests for global PCA structure, axes, and variable contributions

Implements PCAtest-style Psi, Phi, rank-of-roots, loading-index, and
variable-PC correlation null distributions. Monte Carlo p-values use the
`(b + 1)/(B + 1)` correction so they are never zero.

## Usage

``` r
pca_test(
  x,
  nperm = 999L,
  alpha = 0.05,
  variable_tests = TRUE,
  adjust = "BH",
  seed = NULL
)
```

## Arguments

- x:

  A `pca_fit` object or numeric data.

- nperm:

  Number of column-wise random permutations.

- alpha:

  Significance level.

- variable_tests:

  Test loading indices and variable-PC correlations.

- adjust:

  Multiple-testing method for variable-level p-values.

- seed:

  Optional seed.

## Value

A structured permutation-inference object.

## Note

Individual experimental fits are rejected until design-aware inference
or resampling is implemented.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
tst <- pca_test(fit, nperm = 49, seed = 1)
tst$global
tst$axes

# Global and axis tests only; no variable-level tests.
pca_test(fit, nperm = 19, variable_tests = FALSE, seed = 7)$global
# Alternative multiplicity adjustment for the same variable geometry.
pca_test(fit, nperm = 19, adjust = "holm", seed = 7)$variable_correlation_q
```
