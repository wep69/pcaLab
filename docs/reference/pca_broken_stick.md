# Broken-stick expected proportions

Broken-stick expected proportions

## Usage

``` r
pca_broken_stick(p)
```

## Arguments

- p:

  Number of components/dimensions.

## Value

Expected variance proportions under the broken-stick model.

## Examples

``` r
bs <- pca_broken_stick(8)
bs
sum(bs)  # proportions sum to one

# Two-dimensional reference.
pca_broken_stick(2)
# Reference in a larger variable space.
head(pca_broken_stick(20))

# Compare observed proportions with the reference at the same dimension.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 4)
cbind(observed = f$eigenvalues / sum(f$eigenvalues),
      reference = pca_broken_stick(4))
```
