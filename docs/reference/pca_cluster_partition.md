# Partition clustering of active PCA rows

Fit a hard partition to the supplied matrix or the active rows of a PCA
fit.

## Usage

``` r
pca_cluster_partition(x, k = 3L, method = c("kmeans", "pam", "clara"),
    dims = NULL, metric = c("euclidean", "manhattan"),
    space = c("scores", "preprocessed"), nstart = 25L, seed = NULL,
    silhouette = TRUE, max_dist_bytes = 512 * 1024^2, ...)
```

## Arguments

- x:

  A pca_fit or numeric matrix/data frame.

- k:

  Requested number of groups, less than the row count.

- method:

  K-means, PAM or CLARA.

- dims:

  Distinct positive component indices.

- metric:

  Euclidean or Manhattan; k-means requires Euclidean.

- space:

  Scores or stored preprocessed classical PCA variables.

- nstart:

  Number of random starts for k-means.

- seed:

  Optional local seed, restoring the caller's RNG state.

- silhouette:

  Whether to compute exact silhouettes when feasible.

- max_dist_bytes:

  Approximate four-vector distance workspace budget.

- ...:

  Named engine options: k-means algorithm, iter.max, trace; PAM medoids,
  do.swap, trace.lev, variant, pamonce; CLARA samples, sampsize, trace,
  pamLike, correct.d.

## Details

No additional scaling. CLARA uses R's RNG and defaults to five samples,
with pamLike and correct.d enabled. K-means defaults to 100 iterations.
The engine result and active row metadata are retained. The budget is
not a total memory bound. Exact silhouette may be omitted for large
inputs, with status recorded. Euclidean WSS and CH are not reported for
Manhattan geometry. Engine warnings remain visible. Supplementary rows
are not assigned. Results are descriptive.

## Value

A pca_cluster object with keyed membership, geometry, engine and
diagnostics.

## See also

[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md),
[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)

## Examples

``` r
pca_cluster_partition(iris[, 1:4], k = 3, seed = 7)
if (requireNamespace("cluster", quietly = TRUE))
  pca_cluster_partition(iris[, 1:4], 3, "pam", metric = "manhattan")
if (requireNamespace("cluster", quietly = TRUE))
  pca_cluster_partition(iris[, 1:4], 3, "clara", seed = 7, samples = 8)

# Cluster treatment means rather than plots; keep the two targets separate.
ex <- pca_example_agronomy(seed = 12)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_cluster_partition(m, k = 2, seed = 42)
```
