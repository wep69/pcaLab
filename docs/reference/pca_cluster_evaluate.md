# Evaluate clustering across candidate values of k

Evaluate clustering across candidate values of k.

## Usage

``` r
pca_cluster_evaluate(x, method = c("kmeans", "pam", "hclust", "mclust"),
  k_range = 2:10, nstart = 25, B = 999, dims = NULL, ...)

# S3 method for class 'pca_cluster_evaluate'
print(x, ...)
```

## Arguments

- x:

  For the print method, an object returned by `pca_cluster_evaluate()`.
  For the fitting function: A pca_fit or numeric matrix.

- method:

  kmeans, pam, hclust, mclust, clara or fuzzy.

- k_range:

  Candidate integers. One is allowed for mixtures only.

- nstart:

  Random starts for k-means and fuzzy c-means.

- B:

  Gap reference simulations; zero disables gap.

- dims:

  Selected PC indices.

- ...:

  Named engine options and common space, seed and max_dist_bytes.

## Value

A pca_cluster_evaluate object with evaluation table, fits,
recommendations, gap status and errors.

## Details

BIC and ICL are maximized for Gaussian mixtures. Xie-Beni is minimized
for fuzzy clustering. Gap is available for Euclidean k-means, PAM and
hierarchy without fixed medoids. It simulates all k from one through the
maximum candidate; reported gap rows follow requested k. best_k uses the
in-range gap recommendation or silhouette (CH if unavailable) for hard
methods, BIC for mixtures, and Xie-Beni for fuzzy. Selection uses
unrounded values. Use pca_cluster_grid for density.

## Examples

``` r
pca_cluster_evaluate(iris[,1:4], k_range=2:4, B=0, seed=7)
pca_cluster_evaluate(iris[,1:4], method="hclust", k_range=c(2,4), B=0,
  linkage="complete",distance="manhattan")
if (requireNamespace("mclust",quietly=TRUE))
  pca_cluster_evaluate(iris[,1:4], method="mclust", k_range=1:3,B=0)
```
