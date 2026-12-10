# Project original observations into a fitted mean-profile PCA

Project original observations into a fitted mean-profile PCA.

## Usage

``` r
pca_project_replicates(fit, ncomp = fit$ncomp)
```

## Arguments

- fit:

  Experimental PCA at means, weighted_means or adjusted_means level.

- ncomp:

  Number of retained components to project.

## Details

The preprocessing and axes are frozen. Raw repetitions are not adjusted
residuals. For nonlinear transformations the average of projected scores
need not equal the projection of the original-scale mean. No inference.

## Value

A list with supplementary scores, active profiles, source membership,
weighted projected score centroids (unadjusted fits only), and geometry
metadata.

## Examples

``` r
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
head(pca_project_replicates(pca_experiment(d, g, level = "means"))$observations)
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_project_replicates(pca_experiment(d, g, level = "weighted_means",
weights = w), ncomp = 1)$score_centroids
pca_project_replicates(pca_experiment(d, g, level = "means",
transform = "log1p"))$score_centroids
```
