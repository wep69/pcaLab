# ANOVA simultaneous component analysis and extensions

Fit a simultaneous multivariate effect decomposition and an uncentered
SCA on each nonzero-rank effect matrix.

## Usage

``` r
pca_asca(data, formula, design, ncomp = 2L, scale = FALSE,
  nperm = 0L, seed = NULL,
  engine = c("auto", "asca", "asca_plus", "rm_asca_plus"),
  ss_type = c("III", "I", "II"), random = character(),
  permutation_blocks = NULL, exchangeable = FALSE)
```

## Arguments

- data:

  Numeric response matrix or `pca_data`. Complete finite responses
  required.

- formula:

  One-sided fixed-effects formula with intercept and hierarchical named
  terms. Use factors for categorical variables.

- design:

  Design data frame (legacy positional rows) or keyed `pca_design`.

- ncomp:

  Maximum retained components per term, capped at numerical rank.

- scale:

  Global response scaling before decomposition.

- nperm:

  Number of approximate Type III reduced-model residual permutations;
  zero disables tests.

- seed:

  Optional nonnegative integer seed, restored on exit.

- engine:

  Auto-select by model-matrix orthogonality and random groups, or choose
  classical ASCA, ASCA+ OLS, or the random-intercept RM-ASCA+ candidate.

- ss_type:

  Hypothesis sums of squares I, II or III for fixed models. Type I uses
  formula order, II excludes higher-order terms containing the tested
  term, III adjusts for all remaining terms with sum coding. Mixed
  models have no hypothesis SS.

- random:

  Explicit random-intercept grouping columns, with globally unique
  identifiers; requires lme4.

- permutation_blocks:

  Optional single metadata column for within-stratum permutations.

- exchangeable:

  Explicit confirmation that the proposed exchangeability assumptions
  have been reviewed. Not a validation of them. Required for keyed
  permutation calls.

## Details

The legacy seven positional arguments and result fields are retained,
but estimates and permutation statistics may change. Fixed effects are
estimated jointly using sum coding. Orthogonal designs have additive
sums of squares. Nonorthogonal effect norms need not add to total
centered SS; the intercept is retained separately and the closure
diagnostic includes all matrices. Hypothesis SS and effect SS are
distinct. Fixed models return approximate F statistics with the full
residual denominator, not parametric p-values. Permutations are Type III
only; the reduced model retains all other columns, residual rows are
permuted jointly across responses and the F statistic recomputed. Both
raw and Holm-adjusted approximate p-values are stored in the hypothesis
table. Restricted permutations do not test terms constant within strata.
Legacy unkeyed calls with permutations warn unless exchangeable is
explicitly confirmed. Repeated, nested and random-factor contract
inference is not supported. No calibration or general exchangeability
guarantee is claimed. Mixed models estimate each response by REML with
random intercepts, report fixed effects, combined conditional random
effects and residuals, and do not return hypothesis F or p-values. No
automatic outlier removal. Zero-rank effects have NULL fits. Component
percentages refer to effect inertia, not total response variance. The
PCA fits of effects must not be used for row-wise inference.

## Value

A list of class `pca_asca`: effect_matrices, pca, effect_ss, residuals,
residual_ss, total_ss, effect_p, permutation_null, effect_table,
hypothesis_table, intercept, random_effect, residual_Q,
reconstruction_error, nonadditivity, metadata and design information.

## References

Camacho J, Ezenarro J, Schorn-Garcia D, Westerhuis JA (2026). From
Design of Experiments to Analysis of Variance of Multivariate Data: A
Tutorial Review on ANOVA Simultaneous Component Analysis. Journal of
Chemometrics 40, e70151.
[doi:10.1002/cem.70151](https://doi.org/10.1002/cem.70151) .

## Examples

``` r
# Balanced factorial: joint effect decomposition
m <- expand.grid(A = factor(1:2), B = factor(1:2), rep = 1:3)
Y <- cbind(y = 2*as.numeric(m$A) + m$rep,
           z = as.numeric(m$B) + m$rep^2)
f <- pca_asca(Y, ~ A * B, m, ncomp = 2)
f$effect_table
# Unbalanced factorial: adjusted hypothesis sums of squares
k <- seq_len(nrow(m))[-1]
f <- pca_asca(Y[k, ], ~ A * B, m[k, ], engine = "asca_plus")
f$hypothesis_table
# Fixed block, restricted approximate permutations
m <- expand.grid(trt = factor(1:3), block = factor(1:4))
set.seed(8)
Y <- cbind(y = as.numeric(m$trt) + rnorm(nrow(m)),
           z = rnorm(nrow(m)))
f <- pca_asca(Y, ~ trt + block, m, nperm = 19, seed = 3,
              permutation_blocks = "block", exchangeable = TRUE)
f$hypothesis_table
```
