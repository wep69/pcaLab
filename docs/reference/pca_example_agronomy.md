# Synthetic agronomy dataset for examples and teaching

This function returns simulated, not empirical, measurements. It is
intended for demonstrations and software tests only.

## Usage

``` r
pca_example_agronomy(seed = 42L)
```

## Arguments

- seed:

  Random seed.

## Value

List with numeric traits and supplementary treatment/block metadata.

## Examples

``` r
ex <- pca_example_agronomy(seed = 1)
head(ex$data)
table(ex$metadata$treatment)

# Reproduce the same simulated experiment using a fixed seed.
a <- pca_example_agronomy(seed = 12)
stopifnot(identical(a$data, pca_example_agronomy(seed = 12)$data))
# Inspect a different simulated experiment before fitting.
b <- pca_example_agronomy(seed = 22)
summary(b$data)

# Use synthetic treatment means; metadata are supplementary.
ex <- pca_example_agronomy(seed = 7)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
pca_experiment(d, g, level = "means", ncomp = 2, scale = TRUE)
```
