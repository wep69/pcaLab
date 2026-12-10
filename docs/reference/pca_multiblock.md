# Multiblock PCA by block scaling and concatenation

Multiblock PCA by block scaling and concatenation

## Usage

``` r
pca_multiblock(
  blocks,
  ncomp = NULL,
  block_scale = c("frobenius", "first_singular", "none"),
  center = TRUE,
  scale = FALSE,
  transform = "none"
)
```

## Arguments

- blocks:

  Named list of numeric matrices sharing the same observations.

- ncomp:

  Number of consensus components.

- block_scale:

  `"frobenius"`, `"first_singular"`, or `"none"`.

- center:

  Center each block.

- scale:

  Variable scaling within each block.

- transform:

  Optional element-wise transformation applied within each block.

## Value

A `pca_fit` object augmented with block scores and block contributions.

## Examples

``` r
set.seed(2)
soil <- matrix(rnorm(60 * 4), 60, 4)
climate <- matrix(rnorm(60 * 3), 60, 3)
mb <- pca_multiblock(list(soil = soil, climate = climate),
                     block_scale = "frobenius", ncomp = 2)
mb$extra$block_contributions

# Equalize the leading singular value of each block.
pca_multiblock(list(soil = soil, climate = climate),
               block_scale = "first_singular", ncomp = 2)$eigenvalues
# Keep block scales unchanged; compare the resulting geometry.
pca_multiblock(list(soil = soil, climate = climate),
               block_scale = "none", ncomp = 2)$extra$block_contributions
```
