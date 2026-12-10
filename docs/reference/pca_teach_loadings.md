# Teach loadings and variable-component relationships

Teach loadings and variable-component relationships

## Usage

``` r
pca_teach_loadings(fit = NULL)
```

## Arguments

- fit:

  Optional PCA fit.

## Value

An object of class pca_teaching. Its data list contains loadings,
correlation loadings, contributions, and cos2 as stored in the supplied
fit.

## Examples

``` r
t <- pca_teach_loadings()
t$data$loadings[, 1:2]
t$data$cos2[, 1:2]

# Standardized fit: compare contribution and representation.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
pca_teach_loadings(f)$data$contributions
# Covariance fit: examine the correlation loadings separately.
f <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_teach_loadings(f)$data$correlations
```
