# Screen redundant variables with complete-linkage absolute correlation

Cluster nonconstant processed variables by complete linkage using one
minus absolute Pearson correlation.

## Usage

``` r
pca_variable_redundancy(fit, components = seq_len(fit$ncomp),
  threshold = 0.90, criterion = c("contribution", "communality",
    "mean_contribution", "persistence", "consensus"),
  tolerance = 1e-8, max_variables = 1000L)
```

## Arguments

- fit:

  Centered classical PCA fit.

- components:

  Positive retained axes for representative ranking.

- threshold:

  Minimum absolute Pearson correlation within each group, in (0,1\].

- criterion:

  Representative ranking criterion; see `pca_variable_rank`.

- tolerance:

  Geometry tolerance.

- max_variables:

  Maximum permitted number of variables before constructing the
  correlation matrix.

## Details

The dendrogram is cut at one minus threshold. Every pair in a
nonsingleton group must meet the threshold up to roundoff; not all
highly correlated pairs need be in the same group. Negative and positive
correlations are treated equally. The highest ranked variable represents
its group; original variable order breaks exact ties. Constants are
explicitly excluded from clustering, not deleted from the fit. Singleton
minimum correlation is NA. Results describe the processed observations
or mean profiles, not causal or biological redundancy. The analyst must
consider domain knowledge before removing variables.

## Value

List with membership, group summaries, signed correlation matrix, tree
(NULL for one eligible variable), and settings.

## See also

[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)

## Examples

``` r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_redundancy(f, 1:2)$groups
pca_variable_redundancy(f, 1:3, threshold=.6, criterion="persistence")$membership
x <- cbind(a=1:6,b=6:1,c=c(1,3,2,5,4,6))
f2 <- pca_fit(x, scale=TRUE, ncomp=2)
pca_variable_redundancy(f2, 1, threshold=.99)$groups
```
