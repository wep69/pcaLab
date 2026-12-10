# Sensitivity of the Ovalles-Collins variable selection criterion

Reapply the strict Ovalles-Collins rule over the full cutoff interval
without refitting PCA.

## Usage

``` r
pca_oc_sensitivity(fit, components = seq_len(fit$ncomp),
                   step = 0.01, cutoffs = NULL, tolerance = 1e-8)
```

## Arguments

- fit:

  Centered classical correlation PCA, including experimental mean
  profiles.

- components:

  Strictly increasing retained positive component indices.

- step:

  Grid increment between 0.0002 and 0.20 when `cutoffs` is NULL. Default
  0.01.

- cutoffs:

  Optional strictly increasing finite values in \[0.50, 0.70\]. Both
  endpoints are included automatically. Overrides step. At most 1001
  grid values including endpoints.

- tolerance:

  Geometry and near-boundary diagnostic tolerance, positive and at most
  1e-4.

## Details

The theoretical critical cutoff is \\(c^\* =
\sqrt{\lambda_h}\|v\_{jh}\|\\). Selection uses the strict original
eigenvector comparison at each cutoff, as in `pca_ovalles_collins`;
floating-point arithmetic may cause tiny differences at the critical
cutoff. Near-boundary flags are diagnostic only. Persistent means
selected at both endpoints, sensitive means selected at 0.50 but not
0.70, and never means not selected at 0.50. Thus a variable exactly at
0.70 is not persistent under exact arithmetic. A variable-level
classification uses selection on any requested axis; all-axis fractions
and endpoint flags are also returned. Continuous interval fraction is
the length of the selected subset divided by 0.20, computed as the
clipped theoretical critical cutoff minus 0.50 divided by 0.20. Endpoint
equality does not affect length. Grid fraction counts equally weighted
grid points and may depend on grid spacing; it is not a probability or
confidence measure. Critical cutoffs outside the interval are retained.
A crossing can only be a loss as cutoff increases, never an entry. First
unselected and last selected grid values are NA if absent. Generated
cutoffs are rounded to 15 significant digits to avoid duplicate
endpoints. No bootstrap, significance test or refit is performed.
Individual axes with close eigenvalues may be unstable. The output is
limited to two million axis-cutoff pairs.

## Value

A list with `grid`, `axis` (one row per variable-component pair, with
axis_id and persistence), `trajectory` (one row per axis_id and cutoff,
including margin and strict selection), `variable` (any-axis and
all-axis summaries), `component` and `overall` (counts at each cutoff),
`selection_matrix` (logical rows indexed by axis_id and columns in grid
order), and `criterion` metadata.

## References

Ovalles, F. A. and Collins, M. E. (1988). Variability of Northwest
Florida Soils by Principal Component Analysis. Soil Science Society of
America Journal, 52(5), 1430-1435.
[doi:10.2136/sssaj1988.03615995005200050042x](https://doi.org/10.2136/sssaj1988.03615995005200050042x)
. The sensitivity interval is a package extension.

## See also

[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md),
[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)

## Examples

``` r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_oc_sensitivity(f, 1:3)$axis
pca_oc_sensitivity(f, c(1,3), step=0.03)$component
pca_oc_sensitivity(f, 1:2, cutoffs=c(.51,.59,.68))$variable
```
