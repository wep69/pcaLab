# Explicitly upgrade the schema of a compatible legacy fit

Explicitly upgrade the schema of a compatible legacy fit.

## Usage

``` r
pca_upgrade_fit(fit)
```

## Arguments

- fit:

  A classical or incremental pca_fit object.

## Value

A copy with schema metadata added. Numerical fields and creation version
are preserved, including historical inference (not revalidated).

## Examples

``` r
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_upgrade_fit(f)
f$schema_version <- NULL; f$version <- "0.1.0"
g <- pca_upgrade_fit(f); identical(f$scores, g$scores)
h <- pca_fit(iris[, 1:4], method = "incremental", ncomp = 2)
pca_upgrade_fit(h)
```
