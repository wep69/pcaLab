# Extract observed experimental design diagnostics

Returns observed cell counts, unit counts, occasion counts, layout
diagnostics and dependence flags. Exchangeability remains unassessed.

## Usage

``` r
pca_design_audit(object)
```

## Arguments

- object:

  A `pca_design` object.

## Value

A list of audit summaries. `row_iid_blocked_by_structure` flags declared
dependence or design constraints; even if false, it does not certify row
independence.

## Examples

``` r
m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, 3))
pca_design_audit(pca_design(m, "trt"))$treatment_cells
m$block <- rep(1:3, each = 2)
pca_design_audit(pca_design(m[-1, ], "trt", "block", "RCBD"))$block_cells
m$plot <- rep(1:3, each = 2); m$trt <- rep(1:3, each = 2)
pca_design_audit(pca_design(m, "trt", unit = "plot"))$potential_pseudoreplication
```
