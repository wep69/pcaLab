# Teach variance maximization over projection directions

Teach variance maximization over projection directions

## Usage

``` r
pca_teach_variance(data = NULL, angles = seq(0, 180, by = 1))
```

## Arguments

- data:

  Two-column numeric data.

- angles:

  Candidate angles in degrees.

## Value

An object of class pca_teaching. Its data frame contains the candidate
angles and the sample variances of their projections.

## Examples

``` r
t <- pca_teach_variance()
head(t$data)
t$data$angle[which.max(t$data$projected_variance)]

# A coarse grid illustrates numerical approximation to the optimum.
pca_teach_variance(angles = seq(0, 180, by = 30))$data
# Two measured variables, on a finer grid.
pca_teach_variance(iris[, 1:2], angles = seq(0, 180, by = 5))$data
```
