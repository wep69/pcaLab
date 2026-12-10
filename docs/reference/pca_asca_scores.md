# ASCA effect and augmented scores

Project an effect and the effect plus a reference matrix onto the same
effect loadings.

## Usage

``` r
pca_asca_scores(fit, term, reference = "residual", exploratory = FALSE)
```

## Arguments

- fit:

  Current-schema pca_asca object.

- term:

  Nonzero-rank effect name.

- reference:

  "residual", "random" (combined conditional random effects), or another
  named term.

- exploratory:

  Explicit opt-in for untested or nonsignificant effects or nonstandard
  references.

## Details

The result is a descriptive representation of variability and not a
confidence region. Mixed models and nonstandard references always
require exploratory=TRUE; no validated mixed-model error denominator is
inferred. The default nonexploratory mode requires Holm-adjusted
approximate p below 0.05 and the fixed-model residual reference;
validity still depends on the unverified permutation assumptions.

## Value

Effect and augmented score matrices with keyed metadata, reference and
inference labels.

## Examples

``` r
m <- expand.grid(A=factor(1:2), B=factor(1:2), rep=1:3)
Y <- cbind(y=2*as.numeric(m$A)+m$rep,z=as.numeric(m$B)+m$rep^2)
f <- pca_asca(Y,~ A+B,m)
pca_asca_scores(f,"A",exploratory=TRUE)
pca_asca_scores(f,"A",reference="B",exploratory=TRUE)
k <- seq_len(nrow(m))[-1]
f <- pca_asca(Y[k,],~ A+B,m[k,],engine="asca_plus")
pca_asca_scores(f,"B",exploratory=TRUE)
```
