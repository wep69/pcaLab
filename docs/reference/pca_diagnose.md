# PCA influence and outlier diagnostics

PCA influence and outlier diagnostics

## Usage

``` r
pca_diagnose(fit, level = 0.975)
```

## Arguments

- fit:

  A `pca_fit` object.

- level:

  Reference probability for score-distance and orthogonal-distance
  cutoffs.

## Value

Observation-level diagnostic table.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
head(pca_diagnose(fit))

# Compare descriptive flags at a less restrictive threshold.
head(pca_diagnose(fit, level = 0.90))
# Introduce a synthetic extreme case; inspect rather than remove it.
x <- iris[, 1:4]
x[1, 1] <- 20
head(pca_diagnose(pca_fit(x, scale = TRUE, ncomp = 2)))

# Synthetic agronomy: inspect diagnostic extremes without deleting plots.
ex <- pca_example_agronomy(seed = 7)
f <- pca_fit(ex$data, scale = TRUE, ncomp = 2)
head(pca_diagnose(f))
```
