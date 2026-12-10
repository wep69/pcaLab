# Prepare Ovalles-Collins graphical data

Prepare keyed selection, sensitivity and uncertainty tables without
refitting.

## Usage

``` r
pca_oc_plot_data(object, type = c("threshold", "margin", "selection",
  "persistence", "trajectory", "frequency", "eligibility", "count"),
  components = NULL, cutoff = 0.50,
  metric = c("abs_eigenvector", "contribution_pct", "abs_correlation"),
  scope = c("axis", "variable"), rule = c("any", "all"),
  step = 0.01, max_cells = 250000L)
```

## Arguments

- object:

  Classical correlation PCA fit or result of
  [`pca_boot_oc()`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md).

- type:

  Graphical view. Threshold and margin require axis scope. Persistence
  and count require an original fit; frequency and eligibility require
  bootstrap results.

- components:

  Strictly increasing available axis indices, or NULL for all. Joint
  bootstrap summaries require all axes originally requested.

- cutoff:

  Fixed-view cutoff in \[0.50, 0.70\]. Must exactly match a stored grid
  value for bootstrap results.

- metric:

  Threshold display scale: absolute unit eigenvector, percent
  contribution or absolute correlation.

- scope:

  Per-axis or joint variable summary.

- rule:

  Joint selection rule, any or all axes.

- step:

  Grid increment for deterministic sensitivity, ignored for bootstrap
  results.

- max_cells:

  Maximum output rows.

## Details

Original selection uses the strict rule from Ovalles and Collins (1988),
DOI 10.2136/sssaj1988.03615995005200050042x. Threshold limits on the
contribution scale are monotone transformations of the eigenvector
threshold percentiles. With interpolated type-7 quantiles, these
transformed bounds need not equal quantiles recalculated on the
transformed draws. They are not intervals of variable contribution.
Bootstrap original magnitudes are recovered algebraically from stored
original margin and threshold; the stored strict selection is preserved.
Frequencies are conditional on eligible draws and not p-values. Missing
frequencies remain missing; insufficient intervals are suppressed.
Persistence measures continuous interval length, not probability.
Trajectories connect grid decisions by steps, not exact critical
locations between grid points.

## Value

List with data, type, metric, notes, bootstrap flag and threshold table
where applicable.

## Examples

``` r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_oc_plot_data(f,"threshold",metric="contribution_pct")
pca_oc_plot_data(f,"persistence",scope="variable")
pca_oc_plot_data(f,"trajectory",step=.05)

# Bootstrap support and selection frequency; tiny B is only a smoke example.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                  nboot = 12, seed = 42))
o <- pca_boot_oc(a, cutoffs = c(.50, .60, .70), min_valid = 2, min_fraction = 0)
pca_oc_plot_data(o, "frequency")
pca_oc_plot_data(o, "eligibility", cutoff = .60)
```
