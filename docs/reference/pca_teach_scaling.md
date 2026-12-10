# Teach the effects of scaling

Teach the effects of scaling

## Usage

``` r
pca_teach_scaling(data = NULL)
```

## Arguments

- data:

  Optional numeric data.

## Value

An object of class pca_teaching. Its data list contains two-component
covariance and correlation PCA fits.

## Examples

``` r
t <- pca_teach_scaling()
t$data$covariance_pca$eigenvalues
t$data$correlation_pca$eigenvalues

# Measurements in their original units.
pca_teach_scaling(iris[, 1:4])$data$correlation_pca$eigenvalues
# Change the first variable's unit without changing correlations.
x <- iris[, 1:4]; x[, 1] <- 100 * x[, 1]
pca_teach_scaling(x)$data$covariance_pca$eigenvalues
```
