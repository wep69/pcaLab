# Compare PCA view with local and guided tour histories

Compare PCA view with local and guided tour histories

## Usage

``` r
pca_tour_compare(fit, dims = c(1, 2), max_bases = 50L, angle = pi/8)
```

## Arguments

- fit:

  A `pca_fit` object.

- dims:

  PCA dimensions used as the reference projection.

- max_bases:

  Number of saved bases per tour.

- angle:

  Local-tour radius.

## Value

A list with pca_basis, local, guided, grand, and note, containing the
reference PCA basis, three saved tour histories, and an interpretation
note.

## Examples

``` r
if (requireNamespace("tourr", quietly = TRUE)) {
  set.seed(7)
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 4)
  tc <- pca_tour_compare(fit, max_bases = 10)
  length(tc$local)
  length(tc$grand)
}

if (requireNamespace("tourr", quietly = TRUE)) {
  set.seed(7)
  fit <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 4)
  # Anchor the comparison in a different retained plane.
  pca_tour_compare(fit, dims = c(1, 3), max_bases = 5)$pca_basis
  # Restrict the local tour to smaller rotations.
  pca_tour_compare(fit, max_bases = 5, angle = pi/16)$pca_basis
}
```
