# ASCA and within-between experimental decomposition

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

Run this initialization once in a clean local R session before following
the examples.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`

> **Execution status.** This is an instructional source for pcaLab
> 0.8.0.9012. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![ASCA and within-between decomposition: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_16.svg)

ASCA and within-between decomposition: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

In a factorial experiment, cultivar, nitrogen and their interaction can
have different multivariate response patterns. An effect-specific matrix
permits the analyst to summarize an individual modeled source of
variation. Within-between decomposition instead separates variation of
unit profiles from deviations around those profiles. These are different
questions, not alternative labels for the same PCA.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on asca and within-between experimental
decomposition; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Design-aware effect decomposition (03D)

The current ASCA fits simultaneous sum-coded effects. For nonorthogonal
designs, effect norms and adjusted hypothesis sums of squares differ; do
not force percentages to sum to 100. `engine="auto"` selects the
fixed-model decomposition from orthogonality, or a random-intercept
mixed-model candidate if `random` is supplied. Type I follows formula
order, Type II omits higher-order containing terms and Type III uses
full-model adjustment. Approximate Type III residual permutations
require exchangeability; block-constant terms cannot be tested by
within-block permutations. The random-intercept candidate returns no
p-values. These are not general split-plot or longitudinal inference
engines. See Camacho et al. (2026), DOI 10.1002/cem.70151.

\
`# Keyed design and shared-scale within/between decomposition`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id``=``letters``[``1``:``6``]``, trt``=`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``,each``=``3``)``,`\
`                plot``=`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``,each``=``3``)``, day``=`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``,``2``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=``1``:``6``,z``=`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``7``,``5``,``8``,``9``)``)``,`\
`              observation_id``=``m``$``observation_id``,metadata``=``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,unit``=``"plot"``,time``=``"day"``,design``=``"repeated"``)`\
`w`` ``<-`` `[`pca_within_between`](https://wep69.github.io/pcaLab/reference/pca_within_between.md)`(``d``,``g``)`\
`w``$``ss`

Augmented scores use the same loadings and an explicit reference matrix.
They are not confidence regions. Untested effects require
`exploratory=TRUE`. `residual_Q` is a descriptive row diagnostic;
inspect residual heterogeneity and dependence before inference, without
automatic exclusion.

### A small verification: Within and between reconstruction

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`X`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``5``,``7``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``4``,``5``,``1``,``2``)``)`\
`u`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``,``2``)`\
`B`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``X``,``u``)``/`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``u``)``)`\
`W`` ``<-`` ``X``-``B``[``u``,``]`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``W``+``B``[``u``,``]``-``X``)``)``<``1e-12``)`

### Applied agronomy exercise

Construct a balanced factorial example with an additive nitrogen
gradient and a cultivar-specific response in one trait. Compare the
effect-specific scores with ordinary pooled PCA. In a
repeated-measurement example, compare the between-unit profile with the
within-unit deviations; verify the reconstruction identity before
interpreting plots.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Orthogonality of effect matrices depends on the design and coding.
Incomplete designs and nonorthogonal effects require a declared
decomposition convention. A descriptive effect PCA is not automatically
a permutation test of that effect. Read Camacho et al. (2026) for the
distinction between design, decomposition and inference.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_asca()`

Fit a simultaneous multivariate effect decomposition and an uncentered
SCA on each nonzero-rank effect matrix.

\
[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``data``, ``formula``, ``design``, ncomp ``=`` ``2L``, scale ``=`` ``FALSE``,`\
`  nperm ``=`` ``0L``, seed ``=`` ``NULL``,`\
`  engine ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"auto"``, ``"asca"``, ``"asca_plus"``, ``"rm_asca_plus"``)``,`\
`  ss_type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"III"``, ``"I"``, ``"II"``)``, random ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``)``,`\
`  permutation_blocks ``=`` ``NULL``, exchangeable ``=`` ``FALSE``)`

- **data:** Numeric response matrix or pca_data. Complete finite
  responses required.

- **formula:** One-sided fixed-effects formula with intercept and
  hierarchical named terms. Use factors for categorical variables.

- **design:** Design data frame (legacy positional rows) or keyed
  pca_design.

- **ncomp:** Maximum retained components per term, capped at numerical
  rank.

- **scale:** Global response scaling before decomposition.

- **nperm:** Number of approximate Type III reduced-model residual
  permutations; zero disables tests.

- **seed:** Optional nonnegative integer seed, restored on exit.

- **engine:** Auto-select by model-matrix orthogonality and random
  groups, or choose classical ASCA, ASCA+ OLS, or the random-intercept
  RM-ASCA+ candidate.

- **ss_type:** Hypothesis sums of squares I, II or III for fixed models.
  Type I uses formula order, II excludes higher-order terms containing
  the tested term, III adjusts for all remaining terms with sum coding.
  Mixed models have no hypothesis SS.

- **random:** Explicit random-intercept grouping columns, with globally
  unique identifiers; requires lme4.

- **permutation_blocks:** Optional single metadata column for
  within-stratum permutations.

- **exchangeable:** Explicit confirmation that the proposed
  exchangeability assumptions have been reviewed. Not a validation of
  them. Required for keyed permutation calls.

**Returns:** A list of class pca_asca: effect_matrices, pca, effect_ss,
residuals, residual_ss, total_ss, effect_p, permutation_null,
effect_table, hypothesis_table, intercept, random_effect, residual_Q,
reconstruction_error, nonadditivity, metadata and design information.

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

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`# Balanced factorial: joint effect decomposition`\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``A ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``2``)``, B ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``2``)``, rep ``=`` ``1``:``3``)`\
`Y`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y ``=`` ``2``*`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``m``$``A``)`` ``+`` ``m``$``rep``,`\
`           z ``=`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``m``$``B``)`` ``+`` ``m``$``rep``^``2``)`\
`f`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``Y``, ``~`` ``A`` ``*`` ``B``, ``m``, ncomp ``=`` ``2``)`\
`f``$``effect_table`\
`# Unbalanced factorial: adjusted hypothesis sums of squares`\
`k`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``[``-``1``]`\
`f`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``Y``[``k``, ``]``, ``~`` ``A`` ``*`` ``B``, ``m``[``k``, ``]``, engine ``=`` ``"asca_plus"``)`\
`f``$``hypothesis_table`\
`# Fixed block, restricted approximate permutations`\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``3``)``, block ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``4``)``)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``8``)`\
`Y`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y ``=`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``m``$``trt``)`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``,`\
`           z ``=`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``)`\
`f`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``Y``, ``~`` ``trt`` ``+`` ``block``, ``m``, nperm ``=`` ``19``, seed ``=`` ``3``,`\
`              permutation_blocks ``=`` ``"block"``, exchangeable ``=`` ``TRUE``)`\
`f``$``hypothesis_table`

#### `pca_asca_scores()`

Project an effect and the effect plus a reference matrix onto the same
effect loadings.

\
[`pca_asca_scores`](https://wep69.github.io/pcaLab/reference/pca_asca_scores.md)`(``fit``, ``term``, reference ``=`` ``"residual"``, exploratory ``=`` ``FALSE``)`

- **fit:** Current-schema pca_asca object.

- **term:** Nonzero-rank effect name.

- **reference:** “residual”, “random” (combined conditional random
  effects), or another named term.

- **exploratory:** Explicit opt-in for untested or nonsignificant
  effects or nonstandard references.

**Returns:** Effect and augmented score matrices with keyed metadata,
reference and inference labels.

The result is a descriptive representation of variability and not a
confidence region. Mixed models and nonstandard references always
require exploratory=TRUE; no validated mixed-model error denominator is
inferred. The default nonexploratory mode requires Holm-adjusted
approximate p below 0.05 and the fixed-model residual reference;
validity still depends on the unverified permutation assumptions.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``A``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``2``)``, B``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``2``)``, rep``=``1``:``3``)`\
`Y`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=``2``*`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``m``$``A``)``+``m``$``rep``,z``=`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``m``$``B``)``+``m``$``rep``^``2``)`\
`f`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``Y``,``~`` ``A``+``B``,``m``)`\
[`pca_asca_scores`](https://wep69.github.io/pcaLab/reference/pca_asca_scores.md)`(``f``,``"A"``,exploratory``=``TRUE``)`\
[`pca_asca_scores`](https://wep69.github.io/pcaLab/reference/pca_asca_scores.md)`(``f``,``"A"``,reference``=``"B"``,exploratory``=``TRUE``)`\
`k`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``[``-``1``]`\
`f`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``Y``[``k``,``]``,``~`` ``A``+``B``,``m``[``k``,``]``,engine``=``"asca_plus"``)`\
[`pca_asca_scores`](https://wep69.github.io/pcaLab/reference/pca_asca_scores.md)`(``f``,``"B"``,exploratory``=``TRUE``)`

#### `pca_within_between()`

Separate within-unit deviations and between-unit profiles on a single
scale, retaining all observations.

\
[`pca_within_between`](https://wep69.github.io/pcaLab/reference/pca_within_between.md)`(``data``, ``design``, scale ``=`` ``TRUE``, ncomp ``=`` ``2L``)`

- **data:** Numeric matrix or pca_data contract.

- **design:** Keyed pca_design with explicit experimental unit.

- **scale:** Global scaling before decomposition.

- **ncomp:** Maximum components per matrix.

**Returns:** A pca_within_between list containing within, between,
unit_means, unit_id, metadata, pca, ss, percent, closure and
preprocessing.

The total centered matrix equals the sum of the two matrices, whose
Frobenius sums of squares are additive. Between-unit means are repeated
per observation: units with more observations receive more weight. This
is not equal-unit PCA. No resampling or independence claim is made.
Zero-rank parts have NULL fits.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` ``letters``[``1``:``6``]``, trt ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``, each``=``3``)``,`\
`                plot ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``, each``=``3``)``, day ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``2``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=``1``:``6``,z``=`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``7``,``5``,``8``,``9``)``)``,`\
`              observation_id``=``m``$``observation_id``, metadata``=``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,unit``=``"plot"``,time``=``"day"``,design``=``"repeated"``)`\
[`pca_within_between`](https://wep69.github.io/pcaLab/reference/pca_within_between.md)`(``d``,``g``)``$``ss`\
`# Unequal numbers of occasions`\
`m`` ``<-`` ``m``[``-``1``, ``]``; ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=``2``:``6``,z``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``7``,``5``,``8``,``9``)``)``,`\
`              observation_id``=``m``$``observation_id``, metadata``=``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,unit``=``"plot"``,time``=``"day"``,design``=``"repeated"``)`\
[`pca_within_between`](https://wep69.github.io/pcaLab/reference/pca_within_between.md)`(``d``,``g``,scale``=``FALSE``)``$``percent`\
`# No between-unit variation`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id``=``letters``[``1``:``4``]``, trt``=`[`rep`](https://rdrr.io/r/base/rep.html)`(``"A"``,``4``)``,`\
`                plot``=`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``,each``=``2``)``,day``=`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``,``2``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``,``1``,``3``)``,z``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``4``,``2``,``4``)``)``,`\
`              observation_id``=``m``$``observation_id``,metadata``=``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,unit``=``"plot"``,time``=``"day"``,design``=``"repeated"``)`\
[`pca_within_between`](https://wep69.github.io/pcaLab/reference/pca_within_between.md)`(``d``,``g``)``$``pca``$``between`

## Expanded scientific tutorial (R05 reconstruction)

> **Reproducibility.** The following chapter is a reconstructed edition
> based on the last complete R04C source and the R01 datasets. All
> numerical outputs in new figures and tables are independent Python
> calculations. The R code is not executed during rendering. The
> datasets are synthetic.

\
`get_case`` ``<-`` ``function``(``id``)`` ``{`\
`  ``path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, ``"datasets"``,`\
`                      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``id``, ``".csv"``)``, package``=``"pcaLab"``)`\
`  ``if`` ``(``!`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Teaching dataset not found; install the updated pcaLab source."``)`\
`  ``utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``, stringsAsFactors``=``FALSE``, check.names``=``FALSE``,`\
`                  colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`}`

## Part I. Separating the scientific effects from the pooled variation

A factorial agricultural experiment may contain several measured traits
and several treatment factors. Ordinary PCA on all observations is
useful for describing their overall covariance, but it does not allocate
variation to the effects specified in the experiment. An axis that
summarizes plant height and nutrient concentrations can reflect nitrogen
treatments, water regimes, their interaction, block differences and
residual variation simultaneously. A scientist interested in the joint
response to nitrogen has a different objective from a scientist seeking
a low-dimensional representation of all observed rows. Analysis of
variance-simultaneous component analysis (ASCA) combines an experimental
model with a component analysis of its fitted effect matrices. This
chapter describes the mathematical basis and the specific contracts
implemented in pcaLab. It also distinguishes within-between
decomposition, which partitions repeated observations by unit but does
not by itself estimate experimental factor effects.

The basic idea is to fit a multivariate response table using a design
model, construct a matrix for each named effect, and examine the
low-dimensional structure of that effect. The factor labels enter the
decomposition, unlike the labels used to color an ordinary unsupervised
PCA. This distinction has consequences for interpretation. A clearly
separated plot of fitted effect scores is not independent evidence that
the effect exists: separation is partly a consequence of constructing
scores from the fitted effect. Inference requires a specified hypothesis
and a justified null reference. A variance fraction within an effect
describes the pattern of its fitted multivariate response; it is not a
p-value or a measure of causal importance.

### The balanced two-factor decomposition

Let $`Y_{abr}`$ denote a $`p`$-dimensional response vector observed at
level $`a`$ of factor A, level $`b`$ of factor B and replication $`r`$.
Assume a balanced crossed design with $`I`$ levels of A, $`J`$ levels of
B and $`R`$ independent observations per cell under the illustrative
fixed factorial model. Define the grand mean
$`\bar y_{\cdot\cdot\cdot}`$, the A means $`\bar y_{a\cdot\cdot}`$, the
B means $`\bar y_{\cdot b\cdot}`$ and the cell means
$`\bar y_{ab\cdot}`$. The centered effects are

``` math
A_a=\bar y_{a\cdot\cdot}-\bar y_{\cdot\cdot\cdot},\qquad B_b=\bar y_{\cdot b\cdot}-\bar y_{\cdot\cdot\cdot},
```

``` math
AB_{ab}=\bar y_{ab\cdot}-\bar y_{a\cdot\cdot}-\bar y_{\cdot b\cdot}+\bar y_{\cdot\cdot\cdot},\qquad E_{abr}=y_{abr}-\bar y_{ab\cdot}.
```

Each row of the effect matrix for A is the same vector $`A_a`$ for all
observations receiving level $`a`$; similarly for B and AB. Stack rows
into matrices $`X_A`$, $`X_B`$, $`X_{AB}`$ and $`E`$. The original
response table has the exact reconstruction

``` math
Y=\mathbf 1\bar y^\top+X_A+X_B+X_{AB}+E.
```

For centered responses $`Z`$ the intercept has been removed. If a common
column scaling is applied first, the same decomposition holds in that
common metric. The choice of scaling must be made once for the response
table, not separately for each effect, if the investigator wishes to
compare effect inertias in the same units.

The orthogonality of the balanced decomposition can be shown directly.
The Frobenius inner product between the A and B effect matrices is
$`\sum_{a,b,r} A_a^\top B_b=R(\sum_a A_a)^\top(\sum_b B_b)=0`$ because
each set of centered marginal effects sums to zero. For A and the
interaction, $`\sum_b AB_{ab}=0`$ in the balanced design, so
$`\sum_{a,b,r} A_a^\top AB_{ab}=0`$. The analogous identity holds for B
and the interaction. Residuals sum to zero within each observed cell, so
the inner product of a cell-constant effect with the residual matrix
vanishes. Thus all the effect matrices and residual matrix are mutually
orthogonal in the row-expanded Frobenius metric. Consequently the total
squared norm of the centered matrix is the sum of the squared norms of
the individual effect matrices and residual matrix. This proof uses the
balanced cell counts; it cannot be transferred automatically to an
incomplete or unevenly weighted factorial.

If $`Z`$ is standardized with sample standard deviations and all $`p`$
variables are nonconstant, its total inertia is $`\|Z\|_F^2=(n-1)p`$.
The fraction attributable to an orthogonal effect is
$`\|X_A\|_F^2/\|Z\|_F^2`$. This fraction is a descriptive proportion of
standardized sums of squares for the observed factorial model. Its value
depends on the chosen scale, the observed response variability and the
included effects. If the responses were in their original units, a
numerically large dispersion in one trait could dominate the Frobenius
norm. Standardization changes the metric to one based on empirical
standard deviations; it does not automatically equalize measurement
reliability or scientific relevance.

### SCA of one effect and its rank

For a particular nonzero effect matrix $`X_e`$, perform the singular
value decomposition $`X_e=U_eD_eV_e^\top`$. The effect score matrix for
$`k`$ retained directions is $`T_e=X_eV_{e,k}=U_{e,k}D_{e,k}`$. The
reconstructed effect is $`T_eV_{e,k}^\top`$. Since the effect has been
constructed relative to the common mean and coding convention, the
implemented SCA is uncentered on the effect matrix. Re-centering or
independently scaling each effect would generally change the
relationship between effect inertia and total response inertia. The
singular values yield the effect’s squared norm, $`\sum_h d_{eh}^2`$.
Within-effect variance fractions are $`d_{eh}^2/\sum_h d_{eh}^2`$. The
fraction of total response inertia captured by the first component of
this orthogonal effect is instead $`d_{e1}^2/\|Z\|_F^2`$. The two
fractions differ by the effect’s share of total inertia.

Rank is constrained by the experimental contrasts. In a balanced design
the A main effect has at most $`I-1`$ independent row patterns, so its
rank is at most $`\min(I-1,p)`$. The B rank is at most $`\min(J-1,p)`$
and the interaction rank at most $`\min((I-1)(J-1),p)`$. If water has
two levels, its main-effect matrix has at most one nonzero singular
direction. A single component explaining 100% of the water effect is
then a structural consequence of the contrast dimension, not proof that
the water response is biologically simple or large. An interaction can
have two degrees of freedom when nitrogen has three levels and water
two. Its rank may be lower if the trait-level interaction vectors are
collinear. A zero-rank fitted effect should not be forced into a nonzero
component display; the current interface handles effect-specific rank.

## Part II. Model-dependent decomposition and inferential boundaries

### Nonorthogonal effects in incomplete designs

For an arbitrary full-rank fixed model matrix $`H`$ with intercept,
ordinary least squares gives $`\widehat Y=H\widehat B`$ and
$`E=Y-\widehat Y`$. Partition the columns of $`H`$ and rows of
$`\widehat B`$ into terms according to the declared model and coding.
The fitted effect matrix for a term can be represented by its
corresponding block product $`H_e\widehat B_e`$. Their sum plus the
intercept and residual reconstructs the response matrix. Exact
reconstruction does not imply pairwise orthogonality of the term
matrices. If the design is unbalanced or contains correlated regressors,
the cross-products may be nonzero. The norm of a sum then includes cross
terms: $`\|A+B\|_F^2=\|A\|_F^2+\|B\|_F^2+2\langle A,B\rangle_F`$. A
naive percentage chart that forces these term norms to sum to 100% would
conceal this nonorthogonality.

The current interface distinguishes an orthogonal ASCA engine from an
ASCA+ fixed-model representation and an RM-ASCA+ random-intercept
representation. The engine selected automatically depends on the model
matrix orthogonality and declared random groups. The orthogonal engine
refuses a nonorthogonal design. In a nonorthogonal model the
reconstructed effect matrices and hypothesis sums of squares need not
coincide. The package implements Type I, II and III fixed hypotheses,
with restrictions for permutations and mixed models. These labels must
be interpreted in relation to the exact model, coding and hypothesis
tested. In particular, a Type III adjusted effect should not be
presented as a simple orthogonal partition of the full response variance
when the hypotheses overlap in their explanatory content. The report
should distinguish term-matrix norms, hypothesis sums of squares and
residual variation.

A simple geometric comparison explains why different hypothesis sums can
differ. Let $`P_H`$ be the orthogonal projector onto the full model’s
column space, and $`P_R`$ the projector onto a nested reduced model’s
column space. The squared norm $`\|(P_H-P_R)Z\|_F^2`$ measures the
additional fitted variation under this particular full-versus-reduced
comparison. Because the spaces are nested, their difference is an
orthogonal projector onto the additional subspace. Changing the reduced
model changes the additional subspace and thus the scientific
hypothesis. A sequential sum of squares depends on the order in which
terms enter; an adjusted sum may condition on other terms; a marginal
main-effect hypothesis in the presence of interaction requires careful
interpretation. One cannot infer a universal term importance by
comparing all possible adjusted sums as if each represented a disjoint
piece of the total inertia.

### Fixed and random effects: what the current engine does

A split-plot experiment involves multiple randomization levels. In an
illustrative scalar mixed model, a water main effect, cultivar main
effect and interaction are fixed, while block and whole-plot effects may
be represented with random intercepts. A repeated-measures model may
include a plot intercept and temporal covariance. The pcaLab RM-ASCA+
backend allows explicitly supplied random intercept groups, using
separate response models; it does not implement every possible error
stratum, covariance structure or mixed-model permutation method. The
source code rejects mixed-model permutation inference. It also restricts
the supported hypothesis sum-of-squares selection in the mixed engine.
This is an important scientific boundary: a descriptive mixed-effect
decomposition can be computed under the supported model, but the
software should not silently claim a validated F test or permutation
test for the split-plot water effect.

The choice of fixed and random roles should be consistent with the
experimental population. If the four observed blocks are specific
locations to be conditioned on, a fixed-block term may be appropriate in
a model with whole-plot random intercepts. If the blocks represent a
population of environments, a random-block model might be more relevant,
with associated assumptions and limited information from only four
blocks. The same physical layout can support different model targets.
What matters is the scientific question, the randomization and the
adequacy of the model. A successful mixed fit should still be checked
for singularity, convergence, residual patterns and the plausibility of
its variance structure. A zero variance component estimate does not
imply that the design level never existed; it may indicate weak
information about its variation under the specified model.

### Permutation inference and residual augmentation

The package’s current fixed-model permutation procedure is restricted to
Type III hypotheses. It requires explicit exchangeability review for
design-aware calls and a declared block restriction when blocks are
present. It does not authorize arbitrary permutations of dependent rows
in repeated, nested or split-plot designs. A researcher must understand
whether the permutation is intended to represent the original treatment
assignment or an approximate residual reference conditional on nuisance
effects. Approximate fixed-model residual permutations require suitable
residual exchangeability and a justified nuisance model. The fact that a
function accepts `exchangeable=TRUE` is an analyst declaration; it is
not a proof that the proposed reference is valid.

If $`B`$ random permutations are generated and $`b`$ of their test
statistics are at least as extreme as the observed statistic, the common
Monte Carlo estimate $`(b+1)/(B+1)`$ avoids reporting zero. The
attainable resolution depends on the number of permutations, and
repeated random permutations are computational replicates, not new
experimental units. If several terms are tested, consider the
multiplicity policy; the current score extractor uses the Holm-adjusted
result to gate its default augmentation display. An explicit
`exploratory=TRUE` permits inspecting untested or nonsignificant effects
and nonstandard augmentation references, but the display must then be
labeled as exploratory. A significant result does not make the score
axes confidence intervals.

Augmentation adds a reference matrix, commonly the fixed-model residual
matrix, to the fitted effect before projection onto the same effect
loadings. If $`V_e`$ denotes those loadings, the pure effect scores are
$`X_eV_e`$ and the augmented scores are $`(X_e+E)V_e=X_eV_e+EV_e`$. The
direction is frozen. The second term displays how the selected reference
variation appears in the effect subspace. It does not constitute an
interval for the estimated effect, and its spread depends on the
reference and the preprocessing. If the reference is another effect or a
combined random-effect matrix, interpretation changes again. The
implementation records whether the reference is the standard fixed-model
residual or an exploratory alternative. Do not turn a cloud of augmented
scores into a confidence region by adding an ellipse without a
defensible sampling interpretation.

## Part III. Three contrasting studies

These studies use the synthetic R01 datasets. The independent numeric
examples are calculated with NumPy and pandas. They verify algebraic
identities and illustrate scientific interpretation but do not reproduce
the R implementation’s entire model-fitting or permutation procedure.
Local R recipes are explicitly unevaluated.

### Case A. Nitrogen by water factorial: an orthogonal effect partition

G04 contains 24 synthetic observations from a three-level nitrogen
factor and a two-level water factor, with four replicates in each of the
six cells. The active responses are synthetic yield in t/ha, height in
cm, and leaf N and P in g/kg. The independent analysis centers and
scales the four variables using sample standard deviations, constructs
marginal and cell means, and expands the effect vectors back to the
original 24 rows. Total standardized inertia is $`(24-1)4=92`$. The
independently computed effect partition is reported below. The effect
matrices reconstruct the centered standardized response matrix and the
pairwise Frobenius inner products vanish to numerical precision.

|             |       SS | fraction |
|:------------|---------:|---------:|
| N           | 45.85129 |  0.49838 |
| Water       | 41.42910 |  0.45032 |
| Interaction |  0.76217 |  0.00828 |
| Residual    |  3.95744 |  0.04302 |

![Effect inertia in the balanced factorial. G04 standardized responses;
orthogonal sum of squares. Independent Python reference, not an executed
pcaLab result.](figuresR05/v16_01.svg)

Effect inertia in the balanced factorial. G04 standardized responses;
orthogonal sum of squares. Independent Python reference, not an executed
pcaLab result.

Nitrogen accounts for approximately 49.84% of the standardized total
inertia, water for 45.03%, interaction for 0.83% and residual for 4.30%
in this constructed dataset and specified balanced model. These
percentages are descriptive and depend on the synthetic data-generating
construction. They are not p-values, effect-size estimates for a real
field trial or evidence that nitrogen is scientifically more important
than water in other environments. A relatively small interaction
fraction can still be relevant to a particular trait or contrast.
Inspect response-specific interaction patterns in original units before
deciding how to describe the multivariate result.

![Nitrogen and water interaction in yield. G04: observed means in
original synthetic yield units. Independent Python reference, not an
executed pcaLab result.](figuresR05/v16_02.svg)

Nitrogen and water interaction in yield. G04: observed means in original
synthetic yield units. Independent Python reference, not an executed
pcaLab result.

The interaction plot displays mean synthetic yield across the water
regimes and nitrogen levels. The lines are a guide to the observed cell
means, not a fitted continuous dose-response model. Nitrogen levels are
categorical in this experiment. The biological meaning of a nonparallel
pattern depends on the design and uncertainty; the graph alone does not
establish interaction significance. ASCA summarizes the interaction
vectors across all active responses, which can reveal a multivariate
pattern even if one selected trait appears nearly additive. Conversely,
a large change in one trait can dominate an unscaled effect analysis.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G04"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``,``"height_cm"``,``"leaf_N_g_kg"``,``"leaf_P_g_kg"``)`\
`m`` ``<-`` ``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"N_level"``,``"water"``,``"rep"``)``]`\
`m``$``N_level`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``m``$``N_level``)``; ``m``$``water`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``m``$``water``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,metadata``=``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,treatment``=`[`c`](https://rdrr.io/r/base/c.html)`(``"N_level"``,``"water"``)``,design``=``"factorial"``)`\
`f`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``d``,``~``N_level``*``water``,``g``,scale``=``TRUE``,nperm``=``0``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``f``$``engine``)`\
`a`` ``<-`` `[`pca_asca_scores`](https://wep69.github.io/pcaLab/reference/pca_asca_scores.md)`(``f``,``"N_level"``,exploratory``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``a``$``effect``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``a``$``augmented``)``)`

![Nitrogen effect and residual augmentation. G04: unchanged nitrogen
effect loadings; gray points add residuals, not confidence regions.
Independent Python reference, not an executed pcaLab
result.](figuresR05/v16_03.svg)

Nitrogen effect and residual augmentation. G04: unchanged nitrogen
effect loadings; gray points add residuals, not confidence regions.
Independent Python reference, not an executed pcaLab result.

The independently produced nitrogen score plot illustrates pure effect
vectors and residual-augmented observations. Because the nitrogen factor
has three levels, the pure effect can have at most two nonzero
directions. The gray augmented points retain the residual projection in
the same axes. They are not a confidence cloud for the group mean and
are not an independent classification validation. For an untested effect
the exploratory flag is essential in the current API. If the goal were a
treatment hypothesis, formulate the null and validate the randomization
or residual-permutation reference separately. The example deliberately
uses zero permutations because its goal is to verify decomposition and
interpretation, not to generate a calibrated inferential result.

![Residual matrix after factorial fit. G04: standardized response
residuals; signed colors indicate deviations. Independent Python
reference, not an executed pcaLab result.](figuresR05/v16_04.svg)

Residual matrix after factorial fit. G04: standardized response
residuals; signed colors indicate deviations. Independent Python
reference, not an executed pcaLab result.

The residual matrix shows deviations from the fitted factorial cell
means in the common standardized response metric. Residual patterns
across rows and traits can reveal unmodeled variability, measurement
heterogeneity or dependence. The fact that the residual fraction is
small in this synthetic example does not guarantee adequate residual
distribution or a correct model. A useful independent check is to
calculate residual sums within each cell for each trait: they should be
zero up to rounding under the saturated factorial-cell fixed model. A
large residual in a single row should be traced to the source
observation and measurement process, not deleted because it weakens a
desired effect plot.

### Case B. Split-plot design: descriptive structure is not a validated test

G05 contains four blocks, two water regimes assigned to whole plots and
three cultivars assigned to subplots. The 24 multivariate response
vectors are not 24 independent whole-plot assignments. An ordinary fixed
factorial effect decomposition could be calculated algebraically from
all rows, but a row-permutation test for a water effect would disregard
the assignment hierarchy. The design contract must identify whole plots
and subplots. The mixed ASCA backend can be explored under a specified
random-intercept model, with fixed block, water, cultivar and
interaction terms and a whole-plot random intercept. This is a
model-based descriptive decomposition and its adequacy must be
evaluated. No mixed permutation test is implemented.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G05"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``,``"height_cm"``,``"leaf_N_g_kg"``,``"leaf_P_g_kg"``)`\
`m`` ``<-`` ``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"block"``,``"water"``,``"cultivar"``,``"whole_plot"``,``"plot"``)``]`\
`for`` ``(``nm`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``"block"``,``"water"``,``"cultivar"``)``)`` ``m``[[``nm``]``]`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``m``[[``nm``]``]``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,metadata``=``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,`[`c`](https://rdrr.io/r/base/c.html)`(``"water"``,``"cultivar"``)``,block``=``"block"``,design``=``"split_plot"``,`\
`                unit``=``"plot"``,whole_plot``=``"whole_plot"``,whole_plot_factors``=``"water"``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"lme4"``,quietly``=``TRUE``)``)`` ``{`\
`  ``ans`` ``<-`` `[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``d``,``~``block``+``water``*``cultivar``,``g``,scale``=``TRUE``,`\
`                     random``=``"whole_plot"``,engine``=``"rm_asca_plus"``,nperm``=``0``)``,silent``=``TRUE``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``if`` ``(`[`inherits`](https://rdrr.io/r/base/class.html)`(``ans``,``"try-error"``)``)`` ``ans`` ``else`` ``ans``$``engine``)`\
`}`

The code is an exploratory mixed-fit attempt, not a guaranteed
successful estimate. A warning, singular fit or nonconvergence must be
recorded rather than suppressed. The try wrapper displays the failure if
it occurs. A successful fit would still require model diagnostics and an
explicit interpretation of the fixed and random structures. The presence
of only eight whole plots means limited information about whole-plot
variability. The package’s mixed backend does not implement a general
collection of alternative random slopes or serial covariance structures.
A specialist mixed-model analysis may be needed for the intended
scientific inference. This example illustrates the importance of not
equating the automatic selection of an engine with automatic selection
of an adequate experimental model.

Consider a hypothetical reviewer asking why the analysis did not simply
use the ordinary ASCA engine and permute 24 rows. The correct response
is that the whole-plot factor is assigned to eight units, and
lower-level measurements share the same water assignment and potential
whole-plot effect. A permutation across individual subplots can generate
arrangements that were impossible under the original randomization. If
the target hypothesis is a water effect, the allowable rearrangements
concern the appropriate whole-plot assignments within blocks, not
individual cultivar subplots. The current mixed permutation feature is
absent, so an alternative validated design-specific procedure is
required. The absence of an implemented test is a scientific limitation
to disclose, not a reason to use an invalid reference.

### Case C. Within-between decomposition of repeated measurements

G06 contains 12 synthetic plots and five measurement occasions. A pooled
standardized PCA summarizes variation among all 60 measurement rows. To
separate stable plot differences from changes within plots, let
$`z_{it}`$ be the standardized response vector for plot $`i`$ at
occasion $`t`$. The plot mean in the common transformed geometry is
$`\bar z_i`$. Define the between matrix by repeating $`\bar z_i`$ on
each row belonging to plot $`i`$, and the within matrix by
$`w_{it}=z_{it}-\bar z_i`$. The reconstruction $`Z=B+W`$ is exact and
the cross-product matrix $`B^\top W`$ vanishes because the within
deviations sum to zero within each unit. Therefore
$`Z^\top Z=B^\top B+W^\top W`$ and the scalar inertia decomposes
accordingly.

![Repeated-measurement inertia. G06: within/between partition using
equal measurement rows. Independent Python reference, not an executed
pcaLab result.](figuresR05/v16_05.svg)

Repeated-measurement inertia. G06: within/between partition using equal
measurement rows. Independent Python reference, not an executed pcaLab
result.

The independent calculation yields approximately 31.63% within-plot
inertia and 68.37% between-plot inertia. These values describe the
row-weighted decomposition in the common standardized geometry. They are
not variance-component estimates from a longitudinal mixed model and do
not separate treatment from time automatically. The between matrix
contains stable plot differences, which can reflect treatment, inherent
plot properties or other factors. The within matrix contains deviations
from each plot’s average over the observed occasions, including
developmental time, treatment-by-time patterns and residual measurement
variation. A model with explicit time and treatment effects is needed to
separate those sources. The within-between decomposition is a
descriptive structural tool, not a causal attribution method.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G06"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``,``"height_cm"``,``"leaf_N_g_kg"``,``"leaf_P_g_kg"``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,`\
`              metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"plot"``,``"day"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,design``=``"repeated"``,unit``=``"plot"``,time``=``"day"``)`\
`a`` ``<-`` `[`pca_within_between`](https://wep69.github.io/pcaLab/reference/pca_within_between.md)`(``d``,``g``,scale``=``TRUE``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``ss``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``percent``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``closure``)``<``1e-8``,`\
`          `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``a``$``between``,``a``$``within``)``)``)``<``1e-8``)`

With unequal numbers of occasions, the row-expanded between matrix
weights each plot mean by its number of observed rows. This is the
implemented equal-row metric, not equal weighting of the independent
units. If one plot is measured ten times and another twice, their mean
vectors contribute with different multiplicity in the row-expanded
decomposition. A scientific target that assigns equal weight to plots
may instead require a separate PCA of plot profiles, with the
consequences discussed in chapter 14. The within component also depends
on the measurement schedule; if some plots lack early dates, their
within deviations and between means represent different observed time
distributions. A row-level decomposition cannot restore those missing
occasions or estimate a common temporal target without additional
modeling.

## Part IV. Five solved exercises and scientific interpretation

**Exercise 1.** A balanced factorial has three nitrogen levels, two
water levels and four replicates per cell. How many rows and total
standardized inertia are available if four nonconstant traits are scaled
using sample standard deviations? State the maximum rank of each fitted
treatment effect.

**Solution.** There are $`3\times2\times4=24`$ rows and total
standardized inertia $`(24-1)4=92`$. The nitrogen effect has at most two
independent contrasts and rank at most two; water has one contrast and
rank at most one; interaction has $`(3-1)(2-1)=2`$ contrasts and rank at
most two. If water’s single component explains all water-effect inertia,
that reflects the rank bound. The fraction of total inertia attributable
to water is a separate quantity. Neither fraction is a p-value. The
residual matrix has its own dimension and possible structure.

**Exercise 2.** An orthogonal effect has squared singular values 15 and
5, and the centered total response inertia is 80. Calculate the first
component’s variance fraction within the effect and its contribution to
total inertia.

**Solution.** The effect inertia is 20, so the first component accounts
for $`15/20=75\%`$ within the effect. Its fraction of total inertia is
$`15/80=18.75\%`$. The total effect accounts for $`20/80=25\%`$. These
three values have different denominators and should be labeled
explicitly. If a component plot shows 75% for the first effect
direction, it does not mean that direction captures 75% of all observed
response variation. In a nonorthogonal decomposition, further caution is
necessary because term-matrix norms need not form a disjoint total
partition.

**Exercise 3.** Two fitted effect matrices have squared norms 12 and 8,
with Frobenius inner product 3. What is the squared norm of their sum?
Why can their separate percentages not simply be treated as a disjoint
partition?

**Solution.** The squared norm of the sum is $`12+8+2(3)=26`$. The cross
term contributes six units, which would be omitted by treating the
matrices as orthogonal. Their individual squared norms sum to 20, not
26. In a nonorthogonal experimental design the effect decomposition can
reconstruct the observed fitted matrix while cross-products remain. A
hypothesis-specific projector comparison and a descriptive fitted-term
norm answer distinct questions. Do not force their percentages to sum to
100% by normalizing them against an arbitrary subtotal without
explaining the changed denominator.

**Exercise 4.** In G06, a student claims that 68.37% of variation is
caused by treatment because that is the between-plot fraction. Identify
the error and propose a better interpretation.

**Solution.** The between component contains the observed plot means in
the common standardized geometry, repeated by the number of rows for
each plot. It includes stable treatment differences, intrinsic plot
heterogeneity and any other source of persistent differences. It is not
a treatment-effect matrix estimated by a specified experimental model.
The correct interpretation is that about 68.37% of the row-level
standardized inertia lies between observed plot averages in this
synthetic dataset. To estimate treatment effects, use an appropriate
model for treatment, time and dependence; to assess uncertainty, use a
justified design-aware procedure. The decomposition is descriptive even
when its algebraic closure is exact.

**Exercise 5.** A split-plot ASCA plot shows two well-separated
augmented water groups. Can this be described as a statistically
significant water effect? What is required to justify inference?

**Solution.** No. The effect matrix was constructed using the water
labels, and the augmented scores project a specified reference onto
those fitted loadings. Their separation is not an independent hypothesis
test or confidence region. Water was assigned to whole plots, so the
inferential reference must respect the whole-plot stratum and blocking.
A suitable model or design-specific randomization test must be justified
and validated. The current mixed ASCA backend does not implement
mixed-model permutations. Report exploratory effect patterns and model
diagnostics, distinguish observed treatment effects from uncertainty,
and do not substitute an unrestricted subplot permutation for the
required inference.

## Part V. A reporting checklist for effect decompositions

Identify the design model, factor coding and response preprocessing.
State whether the effect decomposition is orthogonal; distinguish effect
matrix norms from hypothesis-specific sums of squares. Report the effect
rank and retained component count with the correct within-effect and
total-inertia denominators. Label all augmented scores and their
reference, and state whether the analysis is exploratory or supported by
a specified test. For mixed or repeated data, identify the random groups
and the limitations of the covariance model. A significant result, if
obtained through a justified procedure, concerns the declared
hypothesis; the effect score axes remain an exploratory representation
of the fitted multivariate pattern. The package’s design-aware contracts
help expose these distinctions, but scientific validity still requires
the study’s randomization, measurement and modeling assumptions.

## Part VI. Additional mathematical and methodological analysis

### Constructed example of an incomplete factorial and competing sums of squares

To understand nonorthogonality without relying on a particular software
convention, consider two factors A and B with levels coded zero and one.
The complete balanced layout has four cells with the same replication
count. If one cell is entirely absent, the interaction model can be rank
deficient because the missing combination does not provide an
independently observed interaction contrast. Even an additive model that
remains full rank may have correlated centered columns for A and B. For
instance, with three observed cells $`(0,0),(0,1),(1,1)`$ and one
observation per cell, the centered A and B vectors are
$`(-1/3,-1/3,2/3)`$ and $`(-2/3,1/3,1/3)`$. Their inner product is
$`1/3`$, not zero. The corresponding marginal directions in the
observation space are not orthogonal. If each cell is replicated, the
same structural correlation remains, even though residual degrees of
freedom may become available.

In a sequential decomposition, fit the intercept, then A, then B. The
increment for A includes any observed variation aligned with its
centered column, including the component shared with B. The increment
for B describes the additional fitted variation after A. Reversing the
order changes these increments when the column spaces overlap. The full
fitted value and residual are unchanged, provided the same full additive
model is estimable. The sequential increments add to the model sum of
squares because they correspond to nested projection differences. They
are not an order-invariant measure of each factor’s scientific
contribution. If the goal is an adjusted A hypothesis conditional on B,
the appropriate reduced model contains B before adding A. This
hypothesis has a different meaning from the first sequential increment.

The following base-R teaching calculation demonstrates that the
allocation of sequential sums of squares can depend on order while the
full model residual remains unchanged. The numeric responses are
illustrative; they are not measurements from G04 or results of package
ASCA.

\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``A``=`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``0``,``1``)``,each``=``3``)``)``,`\
`                B``=`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``,``1``)``,each``=``3``)``)``,`\
`                y``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``4``,``5``,``6``,``8``,``9``,``10``)``)`\
`a`` ``<-`` `[`lm`](https://rdrr.io/r/stats/lm.html)`(``y``~``A``+``B``,``d``)``; ``b`` ``<-`` `[`lm`](https://rdrr.io/r/stats/lm.html)`(``y``~``B``+``A``,``d``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`anova`](https://rdrr.io/r/stats/anova.html)`(``a``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`anova`](https://rdrr.io/r/stats/anova.html)`(``b``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`residuals`](https://rdrr.io/r/stats/residuals.html)`(``a``)``-`[`residuals`](https://rdrr.io/r/stats/residuals.html)`(``b``)``)``)``<``1e-10``)`

This example is deliberately scalar so that the hypothesis geometry is
visible. In a multivariate response, the corresponding ordinary
least-squares hypothesis sum can be computed by summing squared residual
differences over response columns in a common metric. The same
distinction between order-dependent increments and adjusted comparisons
remains. A multivariate test may use a different statistic, such as a
trace or a determinant-based function of a hypothesis and error matrix;
the statistic must be defined explicitly. The current pcaLab ASCA
implementation reports its particular fitted matrices and hypothesis
quantities. Do not assume that a classical multivariate ANOVA test
statistic is being returned simply because the effect decomposition uses
a multivariate response.

### Contrast coding and the interpretation of interaction matrices

An effect matrix is not just a coefficient table. It contains fitted
contributions on the original observation rows under the selected coding
and model. In an orthogonal balanced factorial, centered marginal
effects and deviations from additivity have a natural symmetric
interpretation. In a nonorthogonal design, the numerical allocation
among intercept, main-effect and interaction columns depends on the
coding convention. A reference-coded interaction coefficient measures
how a contrast changes relative to the chosen reference level.
Sum-to-zero coding instead relates terms to an average of levels under
its convention. The full fitted values can agree across
parameterizations, but the individual coefficient entries and term-wise
representations can differ. This matters when interpreting a plotted
direction built from one effect matrix rather than from the full fitted
values.

A scientifically useful interpretation starts with a specific contrast.
For example, the interaction of nitrogen with water might be described
by the difference between the nitrogen response under dry and wet
regimes. In a two-by-two factorial, one such interaction contrast is
$`(\mu_{11}-\mu_{01})-(\mu_{10}-\mu_{00})`$. In a three-by-two factorial
there are two independent contrasts in the nitrogen dimension, so
several comparisons may be relevant. If levels represent low, medium and
high doses, a researcher could predefine linear and curvature contrasts
where the numerical doses support that meaning. The current categorical
factorial effect representation does not automatically fit a
biologically meaningful continuous dose-response function. The
interaction component plot can summarize the pattern of estimated
deviations, but interpretation should be linked to the original cell
means and the declared contrasts.

Consider a factor with an interaction that acts in opposite directions
on two traits. Standardizing each trait may reveal this opposition in an
effect loading direction, whereas analyzing original covariance may
emphasize whichever trait has the larger units. Neither display alone
determines the appropriate scientific weighting. If a trait has a known
measurement error much larger than the expected effect, unit-variance
scaling can assign it disproportionate importance. A sensitivity
analysis with a predefined alternative scale can be informative, but the
effect inertia and singular values must be recalculated in the new
metric. Do not compare effect percentages across different scaling
choices as if they were estimates on a common denominator. Report the
metric explicitly with the selected active responses.

### Distinguishing model residuals, SCA residuals and prediction residuals

There are at least three residual notions in a structured PCA analysis.
The model residual is the response matrix minus the full fitted
experimental model. It represents variation not explained by the
specified fixed and random structure, conditional on the fitted model
convention. The SCA residual for a selected effect is that effect matrix
minus its rank-k approximation. It describes information within the
fitted effect that is discarded by the retained directions. A prediction
residual for a supplementary observation compares its measured vector
with a predicted or reconstructed vector in a declared reference. These
objects are not interchangeable. A small SCA residual does not show that
the factorial model fits adequately, and a small model residual does not
show that two retained effect components adequately represent every
relevant contrast.

For the balanced G04 example the water effect has at most rank one. A
rank-one reconstruction of that effect has zero SCA residual up to
floating-point rounding, even if the factorial model residual is
substantial. If the water main effect and the interaction share
scientifically important information about drought response, inspecting
only the perfectly reconstructed water main-effect matrix omits that
interaction. Conversely, a large residual matrix may motivate
examination of unmodeled environmental variation or response-specific
heterogeneity, rather than retention of additional effect components
that cannot reconstruct residual variation by definition. A report
should show both the model-level decomposition and the retained-rank
description of individual effects.

### A disciplined analysis of a significant effect

If a justified test finds evidence against a specified null, the next
scientific question is often which traits and contrasts characterize the
effect. Effect loadings and scores provide a low-dimensional descriptive
summary of the fitted multivariate pattern. However, selecting the
largest loading and then interpreting a response-specific post hoc
p-value as a preplanned test introduces selection and multiplicity
concerns. Where response-specific inference is desired, define the
contrasts and error control appropriately, and report the selection
procedure. An effect PCA direction can have both positive and negative
trait coefficients. The arbitrary sign must not be interpreted as
beneficial versus harmful without reference to the original response and
research objective. The component is chosen for its variation in the
fitted effect, not for its agronomic desirability.

A nonsignificant multivariate result also needs cautious interpretation.
A test may have limited power, especially when the independent unit
count is small or the hypothesis dimension is large. Failure to reject
the null is not evidence that every response is identical across
treatments. An exploratory ASCA plot may suggest a pattern worth
investigating in a future study, but its exploratory status and
uncertainty should be explicit. The default score-augmentation guard in
the current interface encourages this distinction: untested or
nonsignificant terms require an explicit exploratory flag. This guard
does not validate the test itself; it prevents a particular graphical
display from being presented automatically as confirmatory when the
recorded result does not meet its stated criterion.

### Interpreting a within-unit decomposition with unequal schedules

When plot measurements are available on unequal schedules, a within-unit
average is based on the observed dates rather than a common planned
schedule. If all early measurements are missing for one plot and plant
height increases over time, its average can be higher even in the
absence of a true between-plot difference. The between component of an
equal-row decomposition then contains a mixture of stable plot
differences and differing time support. Standardizing each plot
separately would remove between-plot variation by construction and
change the scientific question. A preferable response may be to model
trajectories or estimate profiles at common dates under a justified
model. The exact algebraic identity for the observed rows still holds,
but its scientific interpretation changes with the observation schedule.
This example underscores why closure of a sum-of-squares decomposition
is necessary for computational verification and insufficient for model
adequacy.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v07-structured-experimental-streaming-pca`
and the integrated tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Camacho, J., Ezenarro, J., Schorn-García, D., & Westerhuis, J. A.
(2026). From Design of Experiments to Analysis of Variance of
Multivariate Data: A Tutorial Review on ANOVA Simultaneous Component
Analysis. *Journal of Chemometrics*, 40, e70151.
[DOI](https://doi.org/10.1002/cem.70151).
