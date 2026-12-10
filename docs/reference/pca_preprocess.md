# Preprocess data for PCA

Centers, scales, transforms, audits, and optionally retains missing
values.

## Usage

``` r
pca_preprocess(
  data,
  center = TRUE,
  scale = FALSE,
  transform = c("none", "log1p", "sqrt"),
  na_action = c("keep", "omit", "fail")
)
```

## Arguments

- data:

  Numeric matrix or data frame, or a validated `pca_data` object.

- center:

  Logical; subtract column means.

- scale:

  Scaling method: `FALSE`, `TRUE`, `"none"`, `"uv"`, `"pareto"`,
  `"range"`, or `"vast"`.

- transform:

  Optional `"none"`, `"log1p"`, or `"sqrt"` transformation.

- na_action:

  `"keep"`, `"omit"`, or `"fail"`.

## Value

A list with processed data and a complete preprocessing audit.

## Examples

``` r
prep <- pca_preprocess(iris[, 1:4], center = TRUE, scale = "uv")
head(prep$data)
prep$audit

# Preserve covariance units while centering.
ex <- pca_example_agronomy(seed = 7)
pca_preprocess(ex$data, scale = FALSE)$audit
# Explicit nonlinear transformation and missing-row policy.
x <- iris[, 1:4]; x[1, 1] <- NA_real_
pca_preprocess(x, transform = "log1p", scale = TRUE, na_action = "omit")$audit
```
