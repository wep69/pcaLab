# Teach biplot geometry

Teach biplot geometry

## Usage

``` r
pca_teach_biplot(fit = NULL, dims = c(1, 2))
```

## Arguments

- fit:

  Optional PCA fit.

- dims:

  Two components.

## Value

An object of class pca_teaching. Its data list contains scores,
loadings, and correlation loadings for the requested component indices.

## Examples

``` r
t <- pca_teach_biplot()
dim(t$data$scores)
dim(t$data$loadings)

# Use a fitted correlation PCA in a non-leading plane.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 3)
pca_teach_biplot(f, dims = c(1, 3))$data$loadings
# Contrast the covariance geometry.
f <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_teach_biplot(f)$data$correlation_loadings
```
