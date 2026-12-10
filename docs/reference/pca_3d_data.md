# Prepare frozen three-dimensional PCA and cluster coordinates

Prepare coordinates, point roles, keyed segments and labels for
interactive or static graphics without refitting.

## Usage

``` r
pca_3d_data(object, type = c("scores", "experimental", "biplot",
  "clusters", "trajectory", "loadings"), dims = c(1L, 2L, 3L),
  group = NULL, view = "combined", profile = "projected_mean",
  weights = NULL, unit_policy = "error", links = FALSE,
  metric = c("correlation_loading", "eigenvector", "contribution_pct"),
  vector_scale = 1, max_points = 20000L)
```

## Arguments

- object:

  Centered classical PCA fit, experimental PCA fit, or stored clustering
  result for clusters.

- type:

  One of the six graphical families.

- dims:

  Three distinct retained PC indices; for clusters, positions in the
  actual clustering matrix.

- group:

  For scores and biplot, one category per active row in stored order
  (names, if supplied, must match row IDs). For experimental and
  trajectory, treatment/time columns as in
  [`pca_experiment_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md).

- view,profile,weights,unit_policy,links:

  Experimental projection options as in
  [`pca_experiment_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md).
  Use view="observations" for trajectories without profiles.

- metric:

  Variable coordinate metric for loadings.

- vector_scale:

  Positive explicit visual multiplier of eigenvector rays for biplot.

- max_points:

  Maximum number of displayed points, checked before plotting.

## Details

Classical fit views reject numerically null axes; three mean profiles
cannot define three positive centered PCs. Cluster coordinates are the
actual clustered columns, not necessarily PCA axes; labels are fitted in
the full clustering geometry. Noise is distinct from a group; posterior
probabilities, fuzzy degrees and density strengths are descriptive.
Experimental observations and profiles retain their active or
supplementary roles. Trajectories join observed times within units only.
Biplot uses scores and scaled unit eigenvectors: the score-ray inner
product divided by vector_scale reconstructs the selected processed
subspace. Rays are not correlation loadings. For loadings, undefined
correlations are rejected; percentages are nonnegative coordinates, not
signed rays. No inference.

## Value

A pca_3d_data list with points, segments, categories, axis labels,
dimensions, geometry, notes and metric metadata.

## Examples

``` r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
pca_3d_data(f,group=iris$Species)
pca_3d_data(f,"biplot",vector_scale=3)
cl <- pca_cluster_hierarchical(f,k=3)
pca_3d_data(cl,"clusters")

# Three retained axes of six synthetic treatment profiles.
ex <- pca_example_agronomy(seed = 12)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
pca_3d_data(m, "experimental", view = "combined", links = TRUE)
```
