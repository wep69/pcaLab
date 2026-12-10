# Prepare variable contribution graphics without refitting

Prepare keyed data for static figures of variable metrics, uncertainty
and descriptive selection.

## Usage

``` r
pca_variable_plot_data(object, type = c("dot", "heatmap", "pareto", "rank",
  "redundancy", "consensus", "eligibility"), metric = NULL,
  scope = c("axis", "subspace"), components = NULL,
  criterion = "contribution", threshold = .90, max_cells = 250000L)
```

## Arguments

- object:

  Centered classical PCA fit, output of
  [`pca_boot_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md),
  or named list of fits for consensus.

- type:

  Dot, heatmap, Pareto, rank, redundancy, consensus or bootstrap
  eligibility view.

- metric:

  Axis: eigenvector, covariance_loading, correlation_loading, cos2 or
  contribution_pct. Subspace: captured_variance, communality,
  subspace_contribution_pct or mean_axis_contribution_pct. NULL selects
  percent contribution.

- scope:

  Individual axes or leading spectral subspaces.

- components:

  Strictly increasing available indices. NULL selects all. For rank and
  redundancy these are the selected axes; subspace graphics use prefixes
  1:k.

- criterion:

  Ranking criterion for rank and redundancy.

- threshold:

  Minimum absolute correlation for redundancy grouping.

- max_cells:

  Maximum displayed rows or matrix cells.

## Details

For bootstrap summaries the point is the original estimate; limits are
conditional pointwise percentile intervals. Insufficient eligible draws
suppress intervals but not the reference estimates. Heatmaps and Pareto
display original estimates only. The eligibility view uses the fraction
of all attempts, not a probability of significance. Rank, redundancy and
consensus are descriptive and use original fits. No axes are matched
across fits.

## Value

A list containing keyed data, metric, scope, notes and view-specific
diagnostics.

## Examples

``` r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
pca_variable_plot_data(f, "pareto", components=1)
pca_variable_plot_data(f, "heatmap", metric="cos2")
pca_variable_plot_data(f, "redundancy", threshold=.8)

# Conditional interval and eligibility views, using a small demonstration B.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                  nboot = 12, seed = 42))
b <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)
pca_variable_plot_data(b, "dot", metric = "contribution_pct")
pca_variable_plot_data(b, "eligibility")
```
