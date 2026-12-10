# Teach component-number selection

Teach component-number selection

## Usage

``` r
pca_teach_ncomp(data = NULL, nperm = 99L)
```

## Arguments

- data:

  Optional numeric data.

- nperm:

  Number of reference datasets for the demonstration.

## Value

An object of class pca_teaching containing the pca_ncomp result in its
data field.

## Examples

``` r
t <- pca_teach_ncomp(nperm = 19)
t$data$recommendations

# Small simulation with a planted rank-two signal.
s <- pca_simulate(n = 60, p = 5, rank = 2, seed = 7)
pca_teach_ncomp(s$data, nperm = 19)$data$recommendations
# Real measurements, with a different reference ensemble size.
pca_teach_ncomp(iris[, 1:4], nperm = 29)$data$recommendations
```
