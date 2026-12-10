# Teach planar rotation and weighted linear combinations

Teach planar rotation and weighted linear combinations

## Usage

``` r
pca_teach_rotation(data = NULL, angle = 45)
```

## Arguments

- data:

  Two-column numeric data; a simple example is generated when NULL.

- angle:

  Rotation angle in degrees.

## Value

An object of class pca_teaching. Its data list contains original
coordinates, rotated coordinates, the rotation matrix, and the angle in
degrees.

## Examples

``` r
t <- pca_teach_rotation(angle = 37)
t$data$rotation
# pairwise distances are preserved under rotation
as.matrix(dist(t$data$original))
as.matrix(dist(t$data$rotated))

# Identity rotation on two measured variables.
pca_teach_rotation(iris[, 1:2], angle = 0)$data$rotation
# Right-angle rotation exchanges the coordinate directions.
pca_teach_rotation(iris[, 1:2], angle = 90)$data$rotation
```
