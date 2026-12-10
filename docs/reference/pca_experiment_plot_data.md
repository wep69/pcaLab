# Prepare experimental PCA plot data

Prepare experimental PCA plot data using frozen experimental PCA
geometry.

## Usage

``` r
pca_experiment_plot_data(fit, dims = c(1L, 2L),
  view = c("active", "combined", "observations", "profiles"),
  profile = c("projected_mean", "score_centroid"), group = NULL,
  weights = NULL, unit_policy = c("error", "equal_units", "equal_rows"),
  links = FALSE, trajectory = FALSE, region = c("none", "hull", "ellipse"),
  mass = 0.95)
```

## Arguments

- fit:

  Classical experimental PCA fit.

- dims:

  Two distinct retained component indices.

- view:

  Active rows, combined observations and profiles, observations only, or
  profiles only.

- profile:

  Projected original-scale means (or fitted adjusted profiles), or
  centroids of projected scores.

- group:

  Treatment/time columns; NULL uses treatment factors; character(0)
  pools categories.

- weights,unit_policy:

  Aggregation settings for supplementary profiles of individual fits.

- links:

  Connect observations to their displayed profile in combined view.

- trajectory:

  Connect successive observed occasions within each unit; reject
  duplicate unit/time.

- region:

  None, convex hull or descriptive covariance ellipse of displayed
  observations.

- mass:

  Nominal Gaussian content for ellipse, not a confidence level.

## Details

No refitting. Raw supplementary observations are not adjusted residuals.
Score centroids need not coincide with projected original-scale means.
Ellipses use sample covariance and a chi-squared quantile with two
degrees of freedom; they are descriptive, not confidence regions, and
require full two-dimensional rank. Trajectories join successive observed
occasions, including across gaps.

## Value

Keyed points, links, trajectories, regions, region audit and geometry
metadata.

## Examples

``` r
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_experiment_plot_data(i, region = "hull")$region_audit
pca_experiment_plot_data(m, view = "combined", links = TRUE)$links
pca_experiment_plot_data(i, view = "profiles", profile = "score_centroid")$points
```
