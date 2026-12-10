# Teach singular value decomposition and its equivalence to PCA

Teach singular value decomposition and its equivalence to PCA

## Usage

``` r
pca_teach_svd(data = NULL, scale = FALSE)
```

## Arguments

- data:

  Numeric data.

- scale:

  Standardize variables.

## Value

An object of class pca_teaching. Its data list contains U, D (singular
values), V, and the corresponding PCA eigenvalues.

## Examples

``` r
t <- pca_teach_svd(iris[, 1:4], scale = TRUE)
head(t$data$V)
t$data$eigenvalues

# Default simulated agronomy demonstration.
pca_teach_svd()$data$eigenvalues
# Covariance SVD rather than standardized SVD.
pca_teach_svd(iris[, 1:4], scale = FALSE)$data$eigenvalues
```
