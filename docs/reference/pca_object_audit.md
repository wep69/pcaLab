# Inspect compatibility of a stored PCA fit

Inspect compatibility of a stored PCA fit.

## Usage

``` r
pca_object_audit(fit)
```

## Arguments

- fit:

  A pca_fit object (including legacy S3 fits).

## Details

Structural checks do not establish numerical validity or safe loading of
untrusted serialized objects. Automatic migration is limited to
classical and incremental fits with the known layout; other methods
require review.

## Value

A list of structural issues, backend callbacks and migration status.

## Examples

``` r
pca_object_audit(pca_fit(iris[, 1:4], ncomp = 2))
f <- pca_fit(iris[, 1:4]); f$schema_version <- NULL; f$version <- "0.1.0"
pca_object_audit(f)
pca_object_audit(pca_fit(iris[, 1:4], method = "incremental", ncomp = 2))
```
