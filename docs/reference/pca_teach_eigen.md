# Teach eigenvalues and eigenvectors in PCA

Teach eigenvalues and eigenvectors in PCA

## Usage

``` r
pca_teach_eigen(data = NULL, scale = FALSE)
```

## Arguments

- data:

  Numeric data.

- scale:

  Standardize before building the covariance/correlation matrix.

## Value

An object of class pca_teaching. Its data list contains the covariance
or correlation matrix, eigenvalues, eigenvectors, and norms of the
eigen-equation residuals.

## Examples

``` r
t <- pca_teach_eigen(iris[, 1:4], scale = TRUE)
t$data$eigenvalues
max(t$data$eigen_equation_residual)

# Default two-variable teaching data.
pca_teach_eigen()$data$eigenvalues
# Covariance matrix instead of correlation matrix.
pca_teach_eigen(iris[, 1:4], scale = FALSE)$data$eigenvalues
```
