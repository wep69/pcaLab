# Project supplementary observations or variables without refitting PCA

Project supplementary observations or variables without refitting PCA

## Usage

``` r
pca_supplementary(fit, observations = NULL, variables = NULL)
```

## Arguments

- fit:

  A linear `pca_fit` object.

- observations:

  Optional new observations with original variables.

- variables:

  Optional matrix of supplementary variables measured on the original
  observations.

## Value

Supplementary scores and/or correlations.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
sup <- pca_supplementary(fit,
        observations = iris[1:3, 1:4],
        variables = cbind(ratio = iris$Petal.Length / iris$Petal.Width))
sup$observation_scores
sup$variable_correlations

# Project new observations without refitting the PCA.
pca_supplementary(fit, observations = iris[51:55, 1:4])$observation_scores
# Describe a supplementary variable measured on the active observations.
pca_supplementary(fit, variables = cbind(area = iris$Sepal.Length *
                    iris$Sepal.Width))$variable_correlations
```
