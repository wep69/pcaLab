# Diagnose whether standard PCA assumptions and data geometry are suitable

Diagnose whether standard PCA assumptions and data geometry are suitable

## Usage

``` r
pca_doctor(data, scale = TRUE, nonlinear_check = TRUE)
```

## Arguments

- data:

  Numeric matrix or data frame.

- scale:

  Whether to standardize for the diagnostic PCA.

- nonlinear_check:

  Logical; calculate simple squared-correlation curvature diagnostics.

## Value

A structured diagnostic object with findings and suggested PCA families.

## Examples

``` r
pca_doctor(iris[, 1:4])

# Inspect missingness explicitly.
x <- iris[, 1:4]; x[1, 2] <- NA_real_
pca_doctor(x, nonlinear_check = FALSE)
# Inspect covariance-scale geometry with heterogeneous units.
x <- iris[, 1:4]; x[, 1] <- 100 * x[, 1]
pca_doctor(x, scale = FALSE)
```
