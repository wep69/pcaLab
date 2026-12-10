# Fit Principal Component Analysis and advanced variants

A unified interface for classical and advanced PCA engines.

## Usage

``` r
pca_fit(
  data,
  method = c("classical", "weighted", "nipals", "em", "ppca", "bayesian", "robust",
    "cellwise", "sparse", "robust_sparse", "rpca", "kernel", "nlpca", "shrinkage",
    "logistic", "glmpca", "compositional", "functional", "dynamic", "multilevel",
    "multiblock", "randomized", "incremental"),
  center = TRUE,
  scale = FALSE,
  ncomp = NULL,
  transform = c("none", "log1p", "sqrt"),
  weights = NULL,
  ...
)

# S3 method for class 'pca_fit'
print(x, ...)

# S3 method for class 'pca_fit'
summary(object, ...)

# S3 method for class 'summary.pca_fit'
print(x, ...)

# S3 method for class 'pca_fit'
fitted(object, ...)

# S3 method for class 'pca_fit'
residuals(object, original_scale = TRUE, ...)

# S3 method for class 'pca_fit'
predict(object, newdata, ncomp = object$ncomp, ...)

# S3 method for class 'pca_fit'
plot(x, ...)
```

## Arguments

- data:

  Numeric matrix/data frame, or a `pca_data` object for ordinary matrix
  engines. Specialized engines use their documented input.

- method:

  PCA engine. See
  [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md).

- center:

  Logical; center variables before fitting.

- scale:

  Scaling method accepted by
  [`pca_preprocess()`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md).

- ncomp:

  Number of retained components. `NULL` uses the maximum meaningful rank
  for most engines.

- transform:

  Optional element-wise preprocessing transformation: `"none"`,
  `"log1p"`, or `"sqrt"`. Specialized data-type engines may require
  `"none"`.

- weights:

  Optional observation weights for weighted PCA.

- ...:

  Engine-specific arguments.

- x:

  A `pca_fit` object.

- object:

  A `pca_fit` object.

- original_scale:

  Return residuals in the original measurement scale.

- newdata:

  New observations with the original variables. Named columns must match
  the training variables; unnamed matrices are allowed only for the
  canonical V1, V2, ... naming convention.

## Value

An object of class `pca_fit`.

## Examples

``` r
# Classical standardized PCA on Fisher's iris measurements
fit <- pca_fit(iris[, 1:4], method = "classical", center = TRUE, scale = TRUE)
summary(fit)
head(predict(fit, iris[1:5, 1:4]))

# Observation-weighted PCA
pca_fit(iris[, 1:4], method = "weighted", ncomp = 2,
        weights = seq_len(nrow(iris)))

# Compositional PCA on a small parts matrix
parts <- matrix(c(1, 2, 3, 2, 5, 4, 4, 3, 2), nrow = 3, byrow = TRUE)
pca_fit(parts, method = "compositional", coordinate = "ilr", ncomp = 2)

# Synthetic agronomy with heterogeneous physical units.
ex <- pca_example_agronomy(seed = 7)
fa <- pca_fit(ex$data, scale = TRUE, ncomp = 2)
summary(fa)
```
