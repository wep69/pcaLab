# Teach scores

Teach scores

## Usage

``` r
pca_teach_scores(fit = NULL)
```

## Arguments

- fit:

  Optional PCA fit.

## Value

An object of class pca_teaching containing the fitted score matrix in
its data field.

## Examples

``` r
t <- pca_teach_scores()
head(t$data)

# Standardized measurements in two retained dimensions.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
head(pca_teach_scores(f)$data)
# Compare scores in a rank-one covariance approximation.
ex <- pca_example_agronomy(seed = 7)
f <- pca_fit(ex$data, scale = FALSE, ncomp = 1)
head(pca_teach_scores(f)$data)
```
