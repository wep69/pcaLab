# Create publication-ready PCA tables

Create publication-ready PCA tables

## Usage

``` r
pca_table(
  fit,
  type = c("eigenvalues", "loadings", "scores", "variables", "diagnostics",
    "preprocessing", "ncomp", "inference_global", "inference_axes",
    "bootstrap_eigenvalues", "associations"),
  component = 1L,
  selection = NULL,
  inference = NULL,
  bootstrap = NULL,
  association = NULL,
  format = c("data.frame", "gt")
)
```

## Arguments

- fit:

  A `pca_fit` object.

- type:

  `"eigenvalues"`, `"loadings"`, `"scores"`, `"variables"`,
  `"diagnostics"`, `"preprocessing"`, `"ncomp"`, `"inference_global"`,
  `"inference_axes"`, `"bootstrap_eigenvalues"`, or `"associations"`.

- component:

  Optional component for variable summaries.

- selection:

  Optional result from
  [`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)
  used by `type = "ncomp"`.

- inference:

  Optional result from
  [`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md).

- bootstrap:

  Optional result from
  [`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md).

- association:

  Optional result from
  [`pca_associate()`](https://wep69.github.io/pcaLab/reference/pca_associate.md).

- format:

  `"data.frame"` or `"gt"`.

## Value

A data frame or gt table.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
pca_table(fit, type = "eigenvalues")
pca_table(fit, type = "variables", component = 1)

# Observation coordinates rather than variable contributions.
head(pca_table(fit, type = "scores"))
```
