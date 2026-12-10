# Fuzzy c-means clustering of active PCA rows

Fuzzy c-means clustering of active PCA rows.

## Usage

``` r
pca_cluster_fuzzy(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), m = 2, nstart = 10L,
    iter.max = 300L, reltol = 1e-8, seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2)
```

## Arguments

- x:

  A pca_fit or real numeric matrix/data frame.

- k:

  Number of fuzzy groups, at least two and less than row count.

- dims:

  Selected PC indices.

- space:

  Scores or stored preprocessed classical PCA variables.

- m:

  Fuzzifier greater than one.

- nstart:

  Number of random initializations.

- iter.max:

  Maximum iterations per initialization.

- reltol:

  Positive engine stopping tolerance.

- seed:

  Optional local RNG seed.

- silhouette:

  Compute hard-partition silhouette when defined.

- max_dist_bytes:

  Approximate distance workspace budget.

## Value

A pca_cluster with fuzzy membership, centers, objective, per-start
diagnostics, partition coefficient, modified coefficient and Xie-Beni
index.

## Details

Uses e1071 batch c-means with equal row weights and Euclidean distances.
Only finite starts below the iteration cap are eligible; the lowest
recomputed objective is retained. This is not a global optimum or
independent convergence certificate. Fuzzy degrees are not
probabilities. Xie-Beni is undefined for coincident centers. No extra
scaling.

## Examples

``` r

if (requireNamespace("e1071", quietly = TRUE)) {
pca_cluster_fuzzy(iris[, 1:4], 3, seed = 7)
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_fuzzy(f, 2, m = 1.5, seed = 8)
pca_cluster_fuzzy(iris[, 1:4], 3, m = 2.5, seed = 9)
}
```
