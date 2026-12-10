# Register an experimental design for PCA workflows

Records the experimental structure without fitting a model or
establishing exchangeability. No observations are deleted.

## Usage

``` r
pca_design(data, treatment, block = NULL,
  design = c("CRD", "RCBD", "factorial", "split_plot", "repeated", "custom"),
  unit = NULL, time = NULL, fixed = treatment, random = character(),
  within = character(), nested = list(), crossed = list(),
  replicate = NULL, whole_plot = NULL, whole_plot_factors = character())
# S3 method for class 'pca_design'
print(x, ...)
```

## Arguments

- data:

  A `pca_data` contract or metadata data frame with unique
  `observation_id` keys.

- treatment:

  Names of categorical treatment columns; numeric labels are treated as
  levels, not continuous effects.

- block:

  Optional block column.

- design:

  Design label: completely randomized (CRD), randomized complete block
  (RCBD), factorial, split-plot, repeated measures or custom.

- unit:

  Optional column with globally unique experimental-unit labels
  (repeated rows of a unit share its label). If absent, observation
  identifiers are assumed to identify units, and this assumption is
  flagged.

- time:

  Optional finite numeric, Date or ordered-factor time column.

- fixed,random:

  Names of disjoint fixed and random factors. Each treatment factor must
  be declared in one of these.

- within:

  Treatment factors permitted to vary within experimental units.

- nested:

  Named list mapping globally identified child levels to one or more
  parent columns. Qualify reused child labels by their parents before
  constructing the contract.

- crossed:

  List of character vectors of declared crossed factors. Missing
  observed combinations are flagged.

- replicate:

  Optional replicate label, constant within unit. Labels do not
  establish independence.

- whole_plot:

  Optional globally identified whole-plot column. Subplot units must
  belong to one whole plot.

- whole_plot_factors:

  Treatment factors assigned at whole-plot level.

- x:

  A design contract.

- ...:

  Unused.

## Details

Cell counts are based on observed levels only; entirely absent planned
levels require a separate design manifest. Unit balance is based on
counts of distinct declared units per cell, not numbers of measurements.
Multiple rows at a unit/time/within-treatment occasion are flagged as
potential subsampling or pseudoreplication. Equal counts do not
establish independence, randomization, estimability or orthogonality.
The split-plot contract records whole-plot assignments but does not
select the error stratum or generate permutations. A time-varying
treatment must be declared in `within`. The contract does not modify the
existing PCA or ASCA engines.

## Value

A versioned S3 `pca_design` object with keyed metadata, factor
declarations, unit identifiers and an audit. Print returns the object
invisibly.

## References

Camacho J, Ezenarro J, Schorn-Garcia D, Westerhuis JA (2026). From
Design of Experiments to Analysis of Variance of Multivariate Data: A
Tutorial Review on ANOVA Simultaneous Component Analysis. Journal of
Chemometrics 40, e70151.
[doi:10.1002/cem.70151](https://doi.org/10.1002/cem.70151) .

## Examples

``` r
m <- data.frame(observation_id = letters[1:6],
  trt = rep(c("A", "B"), 3), block = rep(1:3, each = 2))
pca_design(m, "trt", block = "block", design = "RCBD")

m <- data.frame(observation_id = letters[1:8],
  plot = rep(1:4, each = 2), trt = rep(c("A", "B"), each = 4),
  day = rep(c(0, 30), 4))
pca_design(m, "trt", unit = "plot", time = "day", design = "repeated")

m <- expand.grid(A = c("low", "high"), B = c("dry", "wet"), rep = 1:2)
m$observation_id <- paste0("p", seq_len(nrow(m)))
pca_design(m[-1, ], c("A", "B"), design = "factorial",
  crossed = list(c("A", "B")))
```
