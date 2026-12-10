# Validate an experimental design contract

Rebuilds the contract to detect stale or noncanonical fields and
optionally checks metadata by observation identifier.

## Usage

``` r
pca_validate_design(object, data = NULL)
```

## Arguments

- object:

  A `pca_design` object.

- data:

  Optional keyed metadata or `pca_data` object to check for matching
  keys and metadata values. Extra metadata columns are allowed.

## Value

The unchanged object invisibly; errors on invalid or incompatible
inputs.

## Examples

``` r
m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
d <- pca_design(m, "trt")
pca_validate_design(d)
pca_validate_design(d, m[4:1, ])
x <- pca_data(matrix(1:8, 4), observation_id = letters[1:4], metadata = m)
pca_validate_design(d, x)

# Negative control: a metadata table omitting one known observation.
m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
d <- pca_design(m, "trt")
stopifnot(inherits(try(pca_validate_design(d, m[-1, ]),
                      silent = TRUE), "try-error"))
```
