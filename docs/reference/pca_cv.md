# Masked cross-validation for PCA dimensionality

Masked cross-validation for PCA dimensionality

## Usage

``` r
pca_cv(x, kmax = NULL, repeats = 20L, holdout = 0.1, seed = NULL)
```

## Arguments

- x:

  A `pca_fit` object or numeric data.

- kmax:

  Maximum number of candidate components.

- repeats:

  Number of random masking repeats.

- holdout:

  Fraction of matrix cells held out per repeat.

- seed:

  Optional random seed.

## Value

Cross-validation table and selected component number.

## Note

Individual experimental fits are rejected until design-aware inference
or resampling is implemented.

## Examples

``` r
cv <- pca_cv(iris[, 1:4], kmax = 4, repeats = 5, seed = 1)
cv$table
cv$k

# Smaller candidate rank and a different held-out fraction.
pca_cv(iris[, 1:4], kmax = 2, repeats = 5, holdout = 0.20, seed = 2)$table
# Simulated latent structure, with a bounded candidate rank.
s <- pca_simulate(n = 60, p = 5, rank = 2, seed = 4)
pca_cv(s$data, kmax = 3, repeats = 5, seed = 4)$table
```
