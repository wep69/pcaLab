# Teach low-rank reconstruction

Teach low-rank reconstruction

## Usage

``` r
pca_teach_reconstruction(fit = NULL)
```

## Arguments

- fit:

  Optional PCA fit.

## Value

An object of class pca_teaching. Its data frame contains the retained
rank k and reconstruction RMSE in processed coordinates.

## Examples

``` r
t <- pca_teach_reconstruction()
t$data  # RMSE decreases with retained rank

# Complete correlation geometry of four variables.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 4)
pca_teach_reconstruction(f)$data
# Truncated covariance geometry: residual error need not reach zero.
f <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_teach_reconstruction(f)$data
```
