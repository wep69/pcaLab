# Add external group summaries and confidence regions to PCA scores

PCA itself remains unsupervised; group labels are used only after
fitting.

## Usage

``` r
pca_group(
  fit,
  group,
  dims = c(1, 2),
  region = c("mean_chisq", "data_chisq", "bootstrap", "circle_chisq", "none"),
  level = 0.95,
  nboot = 999L,
  npoints = 200L,
  seed = NULL
)
```

## Arguments

- fit:

  A `pca_fit` object.

- group:

  Group/treatment label with one value per fitted observation.

- dims:

  Two principal-component indices.

- region:

  `"mean_chisq"`, `"data_chisq"`, `"bootstrap"`, `"circle_chisq"`, or
  `"none"`.

- level:

  Confidence/content level.

- nboot:

  Bootstrap replicates for centroid regions.

- npoints:

  Number of points per region curve.

- seed:

  Optional seed.

## Value

Group centroids, sizes, and region coordinates.

## Note

For individual experimental fits, only none and data_chisq descriptive
regions are available.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
grp <- pca_group(fit, iris$Species, region = "data_chisq")
grp$centroids
head(grp$regions)
# group labels remain supplementary to the unsupervised fit

# Centroids only, with no regions.
ex <- pca_example_agronomy(seed = 7)
f_ag <- pca_fit(ex$data, scale = TRUE, ncomp = 2)
pca_group(f_ag, ex$metadata$treatment, region = "none")$centroids
# Descriptive regions in another retained plane.
pca_group(fit, iris$Species, dims = c(1, 3), region = "data_chisq",
          level = 0.80)$regions
```
