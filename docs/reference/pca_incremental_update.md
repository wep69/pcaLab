# Update an incremental PCA state with a batch

Update an incremental PCA state with a batch

## Usage

``` r
pca_incremental_update(state, batch)
```

## Arguments

- state:

  Incremental state.

- batch:

  Numeric matrix with the same variables.

## Value

The updated pca_incremental_state containing the accumulated observation
count, mean and cross-products. Assign the returned object to retain the
update.

## Examples

``` r
set.seed(7)
st <- pca_incremental_init(3, center = TRUE)
st <- pca_incremental_update(st, matrix(rnorm(30), 10, 3))
st$n

# Add a second batch to an existing state.
set.seed(7)
st <- pca_incremental_update(st, matrix(rnorm(45), 15, 3))
st$n
# Accumulate observations in a standardized stream.
a <- pca_incremental_init(2, scale = TRUE)
a <- pca_incremental_update(a, matrix(rnorm(40), 20, 2))
pca_incremental_finalize(a, ncomp = 2)$eigenvalues
```
