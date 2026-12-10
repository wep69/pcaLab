# Associate original variables with principal components

Associate original variables with principal components

## Usage

``` r
pca_associate(
  fit,
  test = NULL,
  boot = NULL,
  alpha = 0.05,
  min_sign_stability = 0.8
)
```

## Arguments

- fit:

  A `pca_fit` object.

- test:

  Optional result from
  [`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md).

- boot:

  Optional result from
  [`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md).

- alpha:

  FDR threshold.

- min_sign_stability:

  Minimum bootstrap sign stability for the combined flag.

## Value

Long-form variable-by-component table combining effect size,
representation, inference, and stability.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
bt <- pca_boot(fit, nboot = 30, seed = 1)
head(pca_associate(fit, boot = bt))

# Descriptive variable-component relationships, without inference.
head(pca_associate(fit))
# Permutation-adjusted associations (small demonstration, not final inference).
tst <- pca_test(fit, nperm = 19, seed = 7)
head(pca_associate(fit, test = tst, alpha = 0.10))
```
