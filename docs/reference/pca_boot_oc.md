# Bootstrap sensitivity of the Ovalles-Collins selection rule

Recalculate the strict Ovalles-Collins selection rule for each eligible
bootstrap eigenaxis.

## Usage

``` r
pca_boot_oc(aligned, components = seq_len(aligned$raw$plan$fit$ncomp),
  step = 0.01, cutoffs = NULL, conf = 0.95, min_valid = 100L,
  min_fraction = 0.8, tolerance = 1e-8)
```

## Arguments

- aligned:

  Output of `pca_boot_align` for classical correlation PCA.

- components:

  Strictly increasing positive retained indices.

- step:

  Grid increment (default 0.01).

- cutoffs:

  Optional strictly increasing custom grid; endpoints added.

- conf:

  Nominal percentile interval level for thresholds and margins.

- min_valid:

  Minimum eligible draws for reporting intervals, at least two.

- min_fraction:

  Minimum eligible fraction of attempted draws.

- tolerance:

  Geometry tolerance for unit sample variance.

## Value

A list with axis-level observed decisions, selection frequencies,
threshold and margin intervals; variable-level any/all frequencies on
common eligible attempts; grid, ledger and settings.

## Details

The original 0.50 cutoff and extensions up to 0.70 use the draw-specific
absolute eigenvector and eigenvalue. Non-correlation draws are excluded
and counted separately. Any/all-axis frequencies use complete common
eligibility, rather than combining marginal frequencies. Frequencies and
Monte Carlo standard errors are conditional descriptive estimates, not
tests or sampling-confidence measures for selection probabilities.
Limits are pointwise conditional percentile summaries and are
approximations, not calibrated confidence limits; a calibration study
with 1000 replications per scenario measured conditional coverage of
0.932–0.985 for a nominal 0.95 (separated axes: 0.932, 95% CI
0.916–0.948; near-tied pair: 0.985 with 91.2% of replicates emitting an
interval). Insufficient draws suppress limits, not descriptive
frequencies; see the sufficiency flag.

## References

Ovalles FA, Collins ME (1988). Variability of Northwest Florida Soils by
Principal Component Analysis. Soil Science Society of America Journal,
52, 1430–1435. doi:10.2136/sssaj1988.03615995005200050042x.

## Examples

``` r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=1))
pca_boot_oc(a,min_valid=2,min_fraction=0)$axis
pca_boot_oc(a,components=1,cutoffs=c(.55,.65),min_valid=2,min_fraction=0)$variable
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),10,seed=3))
pca_boot_oc(a,step=.05,min_valid=2,min_fraction=0)$axis
```
