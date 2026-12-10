# Construct a validated PCA data contract

Stores a numeric response matrix and keyed observation and variable
metadata. Metadata are matched by identifier, not by row position. This
contract does not yet define experimental units or exchangeability.

## Usage

``` r
pca_data(data, observation_id = NULL, metadata = NULL,
  variable_metadata = NULL, missing = c("keep", "fail"),
  constant = c("flag", "fail"))
# S3 method for class 'pca_data'
print(x, ...)
```

## Arguments

- data:

  Numeric matrix or data frame, at least two rows and one column.

- observation_id:

  Optional unique row identifiers; defaults to row names or generated
  identifiers.

- metadata:

  Optional data frame with key `observation_id`.

- variable_metadata:

  Optional data frame with key `variable_id` matching the response
  column names.

- missing:

  Policy `"keep"` or `"fail"`; no rows are removed.

- constant:

  Policy `"flag"` or `"fail"` for constant variables or variables with
  fewer than two observed values. Entirely missing variables are always
  rejected.

- x:

  A `pca_data` object.

- ...:

  Unused.

## Value

A versioned S3 `pca_data` object with matrix `data`, aligned `metadata`,
`variable_metadata`, policies and diagnostic `audit`. The print method
returns it invisibly.

## Examples

``` r
d <- pca_data(iris[, 1:4])
pca_validate_data(d)
f <- pca_fit(d, scale = TRUE, ncomp = 2)

X <- matrix(1:12, 4, dimnames = list(letters[1:4], c("N", "P", "K")))
m <- data.frame(observation_id = rev(letters[1:4]), block = c(2, 2, 1, 1))
pca_data(X, metadata = m)$metadata

X[1, 1] <- NA_real_
pca_data(X, missing = "keep")$audit
```
