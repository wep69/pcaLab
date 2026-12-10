# Choosing the Right PCA: Method Comparison, Failure Modes, State of the Art, and Validation

> **Execution status.** This is an instructional source for pcaLab
> 0.8.0.9010. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial.

## Choosing the Right PCA: Method Comparison, Failure Modes, State of the Art, and Validation

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

Run this initialization once in a clean local R session before following
the examples.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`

**Package:** `pcaLab`\
**Target version:** `0.8.0.9009` (source candidate; R execution pending)
**Role in the vignette system:** Decision-oriented guidance for
comparing methods, recognizing when PCA is inappropriate, positioning
pcaLab scientifically, and validating analyses and releases.

> This source is intentionally instructional. It is not precompiled
> here. Code that requires an optional backend is guarded in the
> examples or should be run only after
> [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)
> confirms availability.

### Visual summary

![Choosing the right PCA: scientific teaching infographic, diagram and
interpretation guide.](figures09D/pcaLab_09.svg)

Choosing the right PCA: scientific teaching infographic, diagram and
interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Learning objectives

The reader will learn to:

1.  compare candidate PCA methods on quantities that are genuinely
    comparable;
2.  avoid ranking methods by a metric that has different meanings across
    geometries;
3.  recognize weak-correlation, isotropic, curved, discrete,
    compositional, repeated, temporal, functional, and supervised
    problems where ordinary PCA is inadequate;
4.  distinguish exploratory separation from supervised discrimination;
5.  use
    [`pca_doctor()`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)
    as a diagnostic aid rather than an automatic method selector;
6.  recognize common interpretation errors involving scaling, signs,
    loading thresholds, retention rules, and flagged observations;
7.  understand the integration gap that motivates `pcaLab`;
8.  validate statistical invariances, optional backends, documentation,
    vignettes, and final package archives before release.

### Scope and relationship to the other vignettes

This vignette is intentionally focused. It develops the topics below in
depth and avoids reproducing material assigned to other blocks.

**Developed here:** Decision-oriented guidance for comparing methods,
recognizing when PCA is inappropriate, positioning pcaLab
scientifically, and validating analyses and releases.

**Not developed here:** Detailed algebra and individual engine tutorials
are located in the preceding vignettes.

### R04 data registry

Run the following once before the new recipes. All R chunks remain
unevaluated in this reading edition. Historical recipes retained below
may require additional setup or optional dependencies.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`root`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, package``=``"pcaLab"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``root``)``)`\
`registry`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``,``"dataset_registry.csv"``)``, stringsAsFactors``=``FALSE``)`\
`get_case`` ``<-`` ``function``(``id``)`` ``{`\
`  ``r`` ``<-`` ``registry``[``registry``$``dataset``==``id``,,drop``=``FALSE``]`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``r``)``==``1L``)`\
`  ``d`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``,``"datasets"``,``r``$``file``)``,stringsAsFactors``=``FALSE``)`\
`  ``vars`` ``<-`` `[`strsplit`](https://rdrr.io/r/base/strsplit.html)`(``r``$``response_columns``,``";"``,fixed``=``TRUE``)``[[``1L``]``]`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(``data``=``d``, x``=`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``[``,``vars``,drop``=``FALSE``]``)``, registry``=``r``)`\
`}`

## Part I. Comparing methods without turning PCA into a leaderboard

### 46. Compare candidate methods on common quantities

A comparison can be generated from raw data:

\
`X`` ``<-`` ``get_case``(``"G07"``)``$``x`\
`cmp_auto`` ``<-`` `[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(`\
`  ``X``,`\
`  methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"classical"``, ``"rpca"``)``,`\
`  ncomp ``=`` ``2``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE`\
`)`\
\
`cmp_auto``$``metrics`\
`cmp_auto``$``subspace_angles`

Or from already fitted models:

\
`fit_classic2`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``X``,`\
`  method ``=`` ``"classical"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``2`\
`)`\
\
`fit_ppca2`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``X``,`\
`  method ``=`` ``"ppca"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``2`\
`)`\
\
`cmp_fitted`` ``<-`` `[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    classical ``=`` ``fit_classic2``,`\
`    ppca ``=`` ``fit_ppca2`\
`  ``)``,`\
`  ncomp ``=`` ``2`\
`)`\
\
`cmp_fitted``$``metrics`

The common comparison table can contain:

- retained variance where defined;
- reconstruction RMSE where reconstruction is defined;
- loading sparsity;
- component count;
- pairwise subspace angles when explicit compatible loading matrices
  exist.

#### Interpretation

The smallest reconstruction error is not automatically the best method.
Kernel PCA, generalized PCA, sparse PCA, robust PCA, and ordinary PCA
can optimize different targets.

Compare methods only on metrics that are meaningful for both methods,
and keep the scientific reason for each candidate visible.

------------------------------------------------------------------------

## Part II. Common mistakes and the functions that help prevent them

The following entries are function-selection catalogues, not standalone
executable recipes. Consult the relevant help page for required
arguments.

### 51. Standardizing automatically without considering units

Use:

```text
pca_preprocess()
pca_teach_scaling()
pca_doctor()
```

Unit-variance scaling is often sensible when variables are measured in
different units, but it changes the scientific weighting of the
variables.

------------------------------------------------------------------------

### 52. Treating eigenvalues as mysterious software output

Use:

```text
pca_teach_variance()
pca_teach_eigen()
pca_teach_svd()
```

Remember:

``` math
\lambda_k = \operatorname{Var}(PC_k)
```

for ordinary linear PCA, and

``` math
\lambda_k = d_k^2/(n-1).
```

------------------------------------------------------------------------

### 53. Interpreting PC signs as absolute biological directions

Use:

```text
pca_boot()
pca_stability()
```

A sign reversal of every loading and score on one component leaves the
PCA unchanged.

------------------------------------------------------------------------

### 54. Assuming uncorrelated means independent

PCA components are constructed to be uncorrelated in ordinary PCA.
Statistical independence is stronger and generally does not follow
unless additional distributional conditions hold.

------------------------------------------------------------------------

### 55. Selecting components only because cumulative variance exceeds 80% or 90%

Use:

```text
pca_ncomp()
pca_parallel()
pca_cv()
pca_stability()
```

Report disagreement among criteria.

------------------------------------------------------------------------

### 56. Declaring treatment separation significant from a score plot

Use group labels only as supplementary overlays:

```text
pca_group()
pca_plot()
```

For designed multivariate effects, consider:

```text
pca_asca()
```

------------------------------------------------------------------------

### 57. Calling every large loading important

Use:

```text
pca_associate()
pca_table(type = "variables")
pca_plot(type = "contributions")
pca_plot(type = "cos2")
```

Combine effect magnitude, representation, inference, and stability.

------------------------------------------------------------------------

### 58. Ignoring nearly tied eigenvalues

Use:

```text
pca_stability()
```

Interpret the stable subspace if individual axes are unstable.

------------------------------------------------------------------------

### 59. Deleting observations only because diagnostics flag them

Use:

```text
pca_diagnose()
pca_compare()
pca_fit(method = "robust")
pca_fit(method = "cellwise")
```

Investigate provenance and perform sensitivity analysis.

------------------------------------------------------------------------

### 60. Using ROBPCA for cellwise corruption

Casewise and cellwise contamination are different problems.

Use:

```text
pca_fit(method = "robust")
pca_fit(method = "cellwise")
```

according to the contamination mechanism.

------------------------------------------------------------------------

### 61. Calling RPCA/PCP and ROBPCA the same method

They solve different mathematical problems.

```text
pca_fit(method = "rpca")
pca_fit(method = "robust")
```

The first decomposes a matrix into low-rank and sparse parts. The second
estimates a resistant principal subspace under rowwise contamination.

------------------------------------------------------------------------

### 62. Using ordinary PCA on binary or count matrices without thinking about geometry

Consider:

```text
pca_fit(method = "logistic")
pca_fit(method = "glmpca")
```

Do not automatically transfer Gaussian eigenvalue rules to generalized
PCA.

------------------------------------------------------------------------

### 63. Using ordinary PCA directly on compositions

Use:

```text
pca_fit(method = "compositional")
```

and report the log-ratio coordinate system and any zero replacement.

------------------------------------------------------------------------

### 64. Treating time-lagged observations as independent columns without documenting the lag embedding

Use:

```text
pca_fit(method = "dynamic")
```

and report `lags`, `include_current`, scaling, and the interpretation of
lagged variables.

------------------------------------------------------------------------

### 65. Mixing within-subject and between-subject covariance

Use:

```text
pca_fit(method = "multilevel", level = "within")
pca_fit(method = "multilevel", level = "between")
```

when repeated measures create distinct covariance levels.

------------------------------------------------------------------------

### 66. Using advanced methods simply because they are available

Use:

```text
pca_capabilities()
pca_doctor()
pca_compare()
```

The correct engine is the one whose assumptions match the scientific
structure, not the one with the most elaborate name.

------------------------------------------------------------------------

## Part III. Compact function-selection guide

| Scientific question | Start with | Escalate when needed |
|----|----|----|
| Are my variables suitable for ordinary PCA? | [`pca_doctor()`](https://wep69.github.io/pcaLab/reference/pca_doctor.md) | inspect preprocessing, nonlinear, missing, or contamination alternatives |
| Should variables be scaled? | [`pca_teach_scaling()`](https://wep69.github.io/pcaLab/reference/pca_teach_scaling.md) | [`pca_preprocess()`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md) with `uv`, Pareto, range, or VAST |
| How does PCA arise mathematically? | [`pca_teach_rotation()`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md) | [`pca_teach_eigen()`](https://wep69.github.io/pcaLab/reference/pca_teach_eigen.md), [`pca_teach_svd()`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md) |
| I need ordinary linear PCA | `pca_fit(method="classical")` | weighted, shrinkage, randomized |
| How many PCs should I keep? | [`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md) | inspect parallel analysis, CV, stability, PPCA-BIC separately |
| Is the standardized PCA structure stronger than a null? | [`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md) | inspect global, axis, and variable-level evidence |
| Are loadings stable? | [`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md) | [`pca_stability()`](https://wep69.github.io/pcaLab/reference/pca_stability.md) for subspaces |
| Which variables characterize a PC? | [`pca_associate()`](https://wep69.github.io/pcaLab/reference/pca_associate.md) | inspect `pca_table(...,"variables")` and bootstrap plots |
| Are observations influential? | [`pca_diagnose()`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md) | compare robust or cellwise robust PCA |
| Whole rows are contaminated | `method="robust"` | robust sparse PCA if simple loadings are also required |
| Individual cells are corrupted | `method="cellwise"` | compare with RPCA when sparse additive corruption is plausible |
| I need a low-rank + sparse decomposition | `method="rpca"` | inspect sparse matrix and convergence |
| I need simpler loadings | `method="sparse"` | `method="robust_sparse"` under contamination |
| Data contain missing values | `method="nipals"` | `em`, `ppca`, `bayesian`, or `cellwise` |
| `p > n` | `method="randomized"` | shrinkage, sparse, PPCA, RMT screening |
| Structure is nonlinear | `method="kernel"` | `nlpca`, tours, or another nonlinear manifold method |
| Variables are binary | `method="logistic"` | use backend-specific rank validation |
| Variables are counts | `method="glmpca"` | choose family and rank by deviance/likelihood validation |
| Variables are proportions summing to a whole | `method="compositional"` | inspect ILR vs CLR and zero handling |
| Each observation is a curve | `method="functional"` | MFPCA for multivariate functional data |
| Data are multivariate time series | `method="dynamic"` | robust dynamic PCA if rowwise contamination is present |
| Repeated measurements mix levels | `method="multilevel"` | compare within and between PCA |
| Designed experiment has multivariate responses | [`pca_asca()`](https://wep69.github.io/pcaLab/reference/pca_asca.md) | add permutation testing |
| Several measurement blocks describe the same observations | [`pca_multiblock()`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md) | compare block-scaling strategies |
| Data arrive in batches | `pca_incremental_*()` | replay observations for scores after finalization |
| I have new observations | [`predict()`](https://rdrr.io/r/stats/predict.html) | [`pca_supplementary()`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md) |
| I have external variables | [`pca_supplementary()`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md) | inspect correlations with fitted scores |
| I have treatment labels | [`pca_group()`](https://wep69.github.io/pcaLab/reference/pca_group.md) | ASCA if the inferential target is the treatment effect |
| I want publication figures | [`pca_plot()`](https://wep69.github.io/pcaLab/reference/pca_plot.md) | [`pca_export_plot()`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md) |
| I want publication tables | [`pca_table()`](https://wep69.github.io/pcaLab/reference/pca_table.md) | [`pca_export_table()`](https://wep69.github.io/pcaLab/reference/pca_export_table.md) |
| I want a reproducible report | [`pca_report()`](https://wep69.github.io/pcaLab/reference/pca_report.md) | render HTML locally if needed |
| I want alternative projections | [`pca_tour()`](https://wep69.github.io/pcaLab/reference/pca_tour.md) | [`pca_tour_compare()`](https://wep69.github.io/pcaLab/reference/pca_tour_compare.md) |
| I want to teach the method | `pca_teach_*()` | [`pca_teach_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md) |

------------------------------------------------------------------------

## Part IV. Minimum reporting checklist

Before a PCA result leaves the analysis notebook, thesis, report, or
manuscript, document:

- [ ] scientific objective of the PCA;
- [ ] number of observations and variables;
- [ ] variable names and measurement units;
- [ ] missing-data pattern;
- [ ] transformations applied;
- [ ] centering strategy;
- [ ] scaling strategy;
- [ ] whether covariance or correlation geometry was targeted;
- [ ] PCA engine and backend;
- [ ] number of retained components;
- [ ] criteria used to select dimensionality;
- [ ] disagreement among criteria;
- [ ] eigenvalues and explained variance when valid for the engine;
- [ ] score interpretation;
- [ ] loading interpretation;
- [ ] correlation loadings where used;
- [ ] contributions and cos² where used;
- [ ] whether loading sign indeterminacy was considered;
- [ ] whether near-equal eigenvalues were present;
- [ ] bootstrap replication count and seed, when used;
- [ ] component matching and sign alignment strategy;
- [ ] subspace stability results when appropriate;
- [ ] null reference and permutation count for inferential PCA;
- [ ] multiplicity adjustment for variable-level tests;
- [ ] influence and orthogonal-distance diagnostics;
- [ ] reason for using a robust PCA, if applicable;
- [ ] whether contamination was casewise or cellwise;
- [ ] reason for using sparse PCA, if applicable;
- [ ] sparse-PCA tuning choices;
- [ ] missing-data PCA method and assumptions;
- [ ] nonlinear kernel and tuning parameters, if applicable;
- [ ] generalized PCA family and rank-selection rule, if applicable;
- [ ] compositional log-ratio coordinate and zero handling, if
  applicable;
- [ ] functional grid and smoothing, if applicable;
- [ ] dynamic lags, if applicable;
- [ ] multilevel level definition, if applicable;
- [ ] ASCA design formula and permutation strategy, if applicable;
- [ ] multiblock scaling rule, if applicable;
- [ ] whether group labels were supplementary or part of a
  designed-effect model;
- [ ] whether new observations were projected with training
  preprocessing;
- [ ] observed scores shown together with group summaries where
  possible;
- [ ] figure export format, dimensions, and resolution;
- [ ] package and backend versions;
- [ ] random seeds for stochastic procedures;
- [ ] session information and reproducibility details;
- [ ] limitations of interpreting only the displayed PC plane.

------------------------------------------------------------------------

## Part V. Suggested focused vignettes after this tutorial

After completing this tutorial, use the focused package material
approximately in this order:

1.  `01-intuition.Rmd`
2.  `02-eigen-svd.Rmd`
3.  `03-preprocessing.Rmd`
4.  `04-interpretation.Rmd`
5.  `05-number-components.Rmd`
6.  `06-inference.Rmd`
7.  `07-bootstrap-stability.Rmd`
8.  `08-missing-data.Rmd`
9.  `09-robust.Rmd`
10. `10-cellwise.Rmd`
11. `11-sparse.Rmd`
12. `12-rpca.Rmd`
13. `13-high-dimensional.Rmd`
14. `14-probabilistic.Rmd`
15. `15-nonlinear.Rmd`
16. `16-generalized.Rmd`
17. `17-compositional.Rmd`
18. `18-functional.Rmd`
19. `19-dynamic.Rmd`
20. `20-structured.Rmd`
21. `21-touring.Rmd`
22. `22-publication.Rmd`
23. `23-state-of-the-art.Rmd`
24. `24-when-not-pca.Rmd`

This additional tutorial is intentionally broader than those focused
vignettes. It is designed to be the first long-form entry point into the
entire package ecosystem.

------------------------------------------------------------------------

## Appendix A. Complete 44-block registry

| Block | Requirement | Main implementation | Principal public interface |
|---:|----|----|----|
| 1 | State of the art | dedicated vignette and references | state-of-the-art documentation |
| 2 | Gap analysis | competitor matrix and rationale | state-of-the-art documentation |
| 3 | Scope and taxonomy | separation of PCA families and neighboring embeddings | README and method vignettes |
| 4 | Mathematical foundations | rotation, variance, covariance, projections | [`pca_teach_rotation()`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md), [`pca_teach_variance()`](https://wep69.github.io/pcaLab/reference/pca_teach_variance.md) |
| 5 | Eigenvalues, eigenvectors, SVD | eigen problem, SVD, sign ambiguity | [`pca_teach_eigen()`](https://wep69.github.io/pcaLab/reference/pca_teach_eigen.md), [`pca_teach_svd()`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md) |
| 6 | Audit and preprocessing | missingness, scales, transformations, zero variance | [`pca_preprocess()`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md), [`pca_doctor()`](https://wep69.github.io/pcaLab/reference/pca_doctor.md) |
| 7 | Package architecture | unified fit object and engine registry | [`pca_fit()`](https://wep69.github.io/pcaLab/reference/pca_fit.md), [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md) |
| 8 | Classical PCA | SVD PCA | `pca_fit(method="classical")` |
| 9 | Weighted and scaled PCA | observation weighting and scaling strategies | `pca_fit(method="weighted")` |
| 10 | Scores and loadings | common score/loading metrics | [`summary()`](https://rdrr.io/r/base/summary.html), [`pca_table()`](https://wep69.github.io/pcaLab/reference/pca_table.md) |
| 11 | Representation quality | cos², contributions, communalities, reconstruction | [`pca_reconstruct()`](https://wep69.github.io/pcaLab/reference/pca_reconstruct.md), [`pca_table()`](https://wep69.github.io/pcaLab/reference/pca_table.md) |
| 12 | Number of components | scree, cumulative, Kaiser, broken-stick, parallel, RMT, CV, stability, PPCA-BIC | [`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md), [`pca_parallel()`](https://wep69.github.io/pcaLab/reference/pca_parallel.md), [`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md) |
| 13 | Global PCA significance | permutation Psi/Phi | [`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md) |
| 14 | Axis inference | permuted eigenvalue/rank-of-roots evidence | [`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md) |
| 15 | Variable-PC association | effect, cos², contribution, FDR, stability | [`pca_associate()`](https://wep69.github.io/pcaLab/reference/pca_associate.md) |
| 16 | Bootstrap | eigenvalue, PVE, loading, correlation intervals | [`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md) |
| 17 | Stability | matching, sign alignment, principal angles | [`pca_stability()`](https://wep69.github.io/pcaLab/reference/pca_stability.md) |
| 18 | Diagnostics and influence | score distance, orthogonal distance, leverage | [`pca_diagnose()`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md) |
| 19 | Casewise robust PCA | ROBPCA adapter | `pca_fit(method="robust")` |
| 20 | Cellwise robust PCA | MacroPCA adapter | `pca_fit(method="cellwise")` |
| 21 | Low-rank + sparse RPCA | internal PCP/IALM | `pca_fit(method="rpca")` |
| 22 | Sparse PCA | sparsepca/elasticnet adapters | `pca_fit(method="sparse")` |
| 23 | Robust sparse PCA | rospca/sparsepca adapters | `pca_fit(method="robust_sparse")` |
| 24 | High-dimensional PCA | shrinkage, randomized SVD, RMT screening | `method="shrinkage"`, `method="randomized"` |
| 25 | Missing-data PCA | NIPALS, EM, Bayesian backend | `method="nipals"`, `"em"`, `"bayesian"` |
| 26 | Probabilistic PCA | closed-form PPCA workflow | `method="ppca"` |
| 27 | Bayesian PCA | pcaMethods BPCA adapter | `method="bayesian"` |
| 28 | Kernel PCA | internal RBF, polynomial, linear kernels | `method="kernel"` |
| 29 | Nonlinear PCA | inverse NLPCA adapter | `method="nlpca"` |
| 30 | Generalized PCA | logistic and exponential-family PCA | `method="logistic"`, `method="glmpca"` |
| 31 | Compositional PCA | CLR/ILR geometry | `method="compositional"` |
| 32 | Functional PCA | dense-grid FPCA and MFPCA adapter | `method="functional"` |
| 33 | Dynamic PCA | lag embedding, optional robust base | `method="dynamic"` |
| 34 | Structured PCA | multilevel, ASCA, multiblock | `method="multilevel"`, [`pca_asca()`](https://wep69.github.io/pcaLab/reference/pca_asca.md), [`pca_multiblock()`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md) |
| 35 | Incremental PCA | online mean/covariance aggregation | [`pca_incremental_init()`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md), [`pca_incremental_update()`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md), [`pca_incremental_finalize()`](https://wep69.github.io/pcaLab/reference/pca_incremental_finalize.md) |
| 36 | Tuning and validation | masked CV and engine-aware criteria | [`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md), [`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md) |
| 37 | Method comparison | reconstruction and subspace metrics | [`pca_compare()`](https://wep69.github.io/pcaLab/reference/pca_compare.md) |
| 38 | Supplementary information | new observations, variables, post-hoc groups | [`pca_supplementary()`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md), [`pca_group()`](https://wep69.github.io/pcaLab/reference/pca_group.md) |
| 39 | Static publication graphics | ggplot2 figure system | [`pca_plot()`](https://wep69.github.io/pcaLab/reference/pca_plot.md), [`pca_export_plot()`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md) |
| 40 | 3D, interactivity, and touring | Plotly and tourr integration | `pca_plot(type="scores3d")`, [`pca_tour()`](https://wep69.github.io/pcaLab/reference/pca_tour.md) |
| 41 | Tables and reporting | structured tables and export | [`pca_table()`](https://wep69.github.io/pcaLab/reference/pca_table.md), [`pca_export_table()`](https://wep69.github.io/pcaLab/reference/pca_export_table.md), [`pca_report()`](https://wep69.github.io/pcaLab/reference/pca_report.md) |
| 42 | Expanded teaching module | ten teaching functions plus Shiny app | `pca_teach_*()`, [`pca_teach_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md) |
| 43 | Scientific/computational validation | tests and known-truth simulations | `tests/`, `inst/validation/` |
| 44 | Documentation and release | vignettes, README, citations, validation guide | package documentation |

------------------------------------------------------------------------

## Scientific positioning and ecosystem gap

### Scientific positioning

pcaLab does not claim that existing PCA software lacks advanced
algorithms. Its contribution is a unified workflow that links pedagogy,
dimensionality selection, inferential reference models,
bootstrap/subspace stability, robust/nonlinear/structured extensions,
tours, diagnostics, and publication outputs.

Important neighboring packages include base R `prcomp`,
FactoMineR/factoextra for conventional exploration, PCAtools for
high-quality PCA workflows, pcaMethods for missing-data and
Bayesian/nonlinear methods, rospca/rrcov for robust methods, cellWise
for cellwise robustness, sparsepca/elasticnet for sparse methods,
logisticPCA and glmpca for generalized low-rank models, MFPCA for
multivariate functional PCA, irlba for truncated SVD, and tourr for
projection tours.

### Design gap

The gap is the lack of a single auditable path from “what is an
eigenvector?” to “is this axis stronger than a null reference?”, “is
this loading stable under resampling?”, “would robust PCA change the
subspace?”, and “can the final figure/table be exported for
publication?”

### Reference basis

The teaching sequence is inspired by Saccenti (2024), while permutation
inference follows the conceptual organization of Camargo’s PCAtest. The
package source bibliography also records foundational and advanced PCA
references.

See `STATE_OF_ART.md` and `inst/references/REFERENCES.bib` in the source
package for the maintained reference list.

## When PCA is not the right tool

### Weak correlation or isotropic structure

If variables are nearly uncorrelated and have similar standardized
variance, no small set of linear directions may dominate. A flat
eigenspectrum is an informative result rather than a software failure.

### Curved manifolds

Linear PCA may miss nonlinear dependence. Compare kernel or nonlinear
methods only when the scientific objective supports nonlinear
coordinates.

### Discrete outcomes

Binary/count data can require logistic or generalized PCA rather than
Gaussian covariance PCA.

### Compositions

Closed proportions should usually be analyzed in log-ratio geometry
rather than directly.

### Repeated, temporal, functional, and multiblock data

Ignoring data structure can produce misleading uncertainty and component
interpretation. Use the corresponding structured methods when the design
requires them.

### Supervised separation is a different objective

PCA is not a classifier and does not seek group separation. Coloring
score plots by treatment after fitting is descriptive. If the scientific
question is a treatment effect, use a design-based multivariate
inferential model, ASCA/permutation design, discriminant method, mixed
model, or other approach appropriate to the experiment.

\
`ex`` ``<-`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``)`\
`d`` ``<-`` `[`pca_doctor`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)`(``ex``$``data``)`\
`d``$``warnings`\
`d``$``suggestions`

### A practical decision rule

Use PCA when the scientific question concerns dominant
variance/covariance structure and a linear low-dimensional
representation is meaningful. Select another method because its estimand
matches the scientific question, not because it gives a visually cleaner
plot.

### Local validation sequence before release

The documentation layer should be tested as part of the package, not as
an afterthought. A release-oriented local run should include, at
minimum:

1.  install all mandatory dependencies;
2.  install the development package into a clean library;
3.  run `testthat` tests;
4.  execute `inst/validation/validate_core.R`;
5.  execute optional-engine validation only for installed backends;
6.  build all R Markdown vignettes;
7.  inspect every warning about missing optional dependencies;
8.  run `R CMD build`;
9.  install the generated tarball into another clean library;
10. run `R CMD check --as-cran` on that exact tarball;
11. inspect examples, documentation aliases, URLs, package size, and
    undeclared globals;
12. verify deterministic outputs under frozen seeds and numerical
    tolerances;
13. render publication figures at their final dimensions;
14. verify that tables and reports preserve labels, units, and component
    numbering;
15. archive [`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html),
    test logs, and checksums with the release candidate.

The package-level file `LOCAL_VALIDATION.md` remains the authoritative
operational checklist. This vignette explains the statistical logic
behind those checks rather than duplicating every shell command.

### Where to continue

Return to `00-start-here-integrated-workflow.Rmd` for a complete
end-to-end analysis, or use `10-teaching-lab-course-sequence.Rmd` to
teach PCA progressively.

### Reproducibility note

The examples use package-generated or explicitly simulated teaching
data. They demonstrate workflow and interpretation, not empirical
evidence. For stochastic procedures, set and report a seed. For optional
engines, record backend versions with
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) and preserve
the preprocessing specification used to create the fitted object.

### Reproducible benchmark protocol (09A)

The installed `validation/benchmark09A` directory contains immutable
synthetic input matrices and independent NumPy/SciPy references. The R
driver checks spectra, rank-two projectors, score identities, original
experimental profiles, reconstruction and variable metrics. Compare
identical centered or standardized input matrices; convert
population-normalized eigenvalues from FactoMineR and ade4 by
multiplying by $`n/(n-1)`$. Signs and bases inside tied eigenspaces are
not unique. Optional packages are reported as skipped, never as passed.

The pilot simulates 120 independent Gaussian samples of size 80 under
each of two four-variable correlation structures and 199 resamples per
sample. It reports the proportion of intervals emitted, coverage
conditional on emission, joint emission-and-coverage and Monte Carlo
uncertainty. The pilot is independent Python evidence, not a validation
of the R engine. A nominal 95% interval is not guaranteed calibrated;
near-tie axis selection remains unstable at the population level even
when an individual sample passes diagnostic gates. Clustering agreement
is conditional on non-noise rows; report coverage alongside ARI.

\
`root`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"benchmark09A"``, package``=``"pcaLab"``)`\
[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``, ``"reference"``, ``"pilot_summary.csv"``)``)`\
`# In a terminal, run benchmark_09A.R with reference path and output directory.`

Timing measures end-to-end fits and returned object sizes, not peak RAM.
A separate PSOCK comparison uses identical seeds and compares stored
results. Full independent R validation and larger simulation studies are
required before publication.

## Part VI. Choosing and validating a component method through explicit scientific targets

### A decision starts with an estimand, not a method menu

A principal component analysis estimates a representation of variation
in a specified collection of observations and variables. The
representation may be chosen for description, for predicting new
observations, for assessing an experimental effect or for reducing a
measurement system to a more economical set of features. These purposes
are not interchangeable. A method that maximizes variance on a training
matrix may be a poor representation for predicting a future season. A
diagnostic method resistant to a few extreme rows may discard genuine
rare biological profiles from its central geometry. A method that yields
sparse loadings may help interpretation but no longer has the exact
orthogonal reconstruction properties of ordinary PCA. Method selection
should therefore identify the intended target and the loss associated
with it before inspecting candidate results.

The classical theory summarized by Jolliffe and Cadima
([2016](#ref-JolliffeCadima2016)) provides a reference because the
centered Euclidean rank-$`k`$ approximation has a precise optimality
criterion. For any rank-$`k`$ matrix $`A`$, the truncated SVD minimizes
$`\|Z-A\|_F^2`$ over matrices of rank at most $`k`$. That fact does not
imply it minimizes every scientifically interesting loss. A method with
a smaller in-sample squared reconstruction error than another is not
automatically preferable when the second method optimizes a different
target. For example, using an ordinary covariance reconstruction to
evaluate a Bernoulli latent model on its natural-parameter scale is a
comparison of incompatible quantities. A common comparison requires
mapping predictions to the same observable scale and using a loss that
is meaningful for both candidates.

A useful decision record has five fields: the scientific question, the
observational unit, the active response columns and transformation, the
target of the evaluation, and the proposed criterion of success. For a
descriptive study of crop genotypes, the target may be similarities of
their observed standardized profiles. For a breeding decision, it may be
prediction of an independently observed outcome; in that case PCA alone
is not the prediction model. For an experiment, the target may be
adjusted treatment contrasts in a multivariate response; treating all
observed plot rows as exchangeable independent units without considering
the design is insufficient. Each target has a different validation
contract.

### The difference between an implementation check and a scientific validation

An implementation check can compare the eigenvalues and projectors from
two algorithms given exactly the same matrix. This is a deterministic
numerical question. For example, agreement of `prcomp` and a covariance
eigenanalysis to rounding establishes that two calculations recover the
same classical geometry under common preprocessing. It does not
establish that the data matrix or preprocessing is suitable for a real
scientific question. A simulation study can assess whether an estimator
recovers a known generating subspace across independent samples. This is
a statistical performance question that depends on the generator,
dimensions, signal strength and sample size. An external validation can
assess transfer to new sites, seasons or independent experimental units.
This is a generalization question requiring an appropriate data split or
new data. Passing one kind of check does not automatically pass the
others.

For symmetric covariance matrices, one reference metric is the
difference between leading projectors $`P_A=V_AV_A^\top`$ and
$`P_B=V_BV_B^\top`$. The norm $`\|P_A-P_B\|_F`$ is unchanged when each
basis is independently rotated within its own subspace. This property
makes the metric preferable to column-by-column differences for nearly
tied axes. A comparison of spectra should use the same normalization. If
one engine reports a covariance with divisor $`n`$ and another uses
$`n-1`$, their eigenvalues differ by a factor of $`(n-1)/n`$ on the same
centered data. This normalization must be reconciled before applying a
tolerance. A difference in signs of eigenvectors has no scientific
consequence in itself. But an axis associated with an entirely different
feature map cannot be aligned using the same loading-column comparison;
establish common coordinates first.

The local benchmark infrastructure in this package separates the
numerical reference files from runtime results. It includes independent
synthetic datasets, a protocol for comparing R engines, and a pilot
study of bootstrap coverage. The independent reference data are not
evidence that the R implementation has passed its tests. Optional
engines that are unavailable must be recorded as skipped. A failed
candidate must remain in the comparison table, with its message and the
configuration that produced it. Removing a failed candidate from a
timing summary can make the reported speed or success rate artificially
favorable. For a release audit, record versions of R and optional
packages, operating system, linear algebra backend where available,
seeds, tolerances, and the source archive hash. Numerical equivalence
should be checked before timing comparisons are interpreted.

### Case A. Adjustment in a connected incomplete block design

G03 consists of 25 observed rows from the 30-row G02 balanced fixture,
with five treatment levels and six blocks. The rows missing from G03 are
entire plot records, not cells with unknown response values. A
complete-case imputation algorithm for missing matrix entries cannot
recover the unobserved treatment-by-block combinations without a model.
Simple observed means use the blocks in which each treatment was
actually observed, whereas a model-adjusted profile predicts a common
block reference distribution. This distinction matters if blocks have
different response means.

Fit an additive fixed-effects model separately for each response, or
equivalently fit the full response matrix by a shared model matrix.
Write $`Y=X\hat B+E`$. For treatment $`t`$, let $`l_t^\top`$ represent
the average of the model rows for that treatment over all six block
levels with equal weights. Its adjusted profile is $`l_t^\top\hat B`$.
This is a model-based estimand; it does not assume an unobserved raw
response is identical to its fitted value. Check that the model is full
rank under the chosen contrast coding and that the desired contrast is
estimable. The independent G03 reference uses treatment and block
indicators with an intercept and reference levels. The design matrix is
full rank. The largest absolute difference between the observed and
equal-block adjusted profiles across treatments and four generic
responses is 0.399634 in the unitless fixture. This is not a standard
error or a confidence limit. It measures the consequence of choosing a
different estimand under the additive model.

![Observed and adjusted treatment profiles. Equal-block fixed-model
predictions vs observed group means, generic response V1. Independent
Python reference; not executed in pcaLab.](figuresR04/v09-01.svg)

Observed and adjusted treatment profiles. Equal-block fixed-model
predictions vs observed group means, generic response V1. Independent
Python reference; not executed in pcaLab.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`g`` ``<-`` ``get_case``(``"G03"``)``; ``d`` ``<-`` ``g``$``data`\
`model_data`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(``d``,trt``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``trt``)``,block``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``block``)``)`\
`X`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~``trt``+``block``,``model_data``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(``X``)``$``rank``==`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``X``)``)`\
`new`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``model_data``$``trt``)``,block``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``model_data``$``block``)``)`\
`new``$``trt`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``new``$``trt``,levels``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``model_data``$``trt``)``)`\
`new``$``block`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``new``$``block``,levels``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``model_data``$``block``)``)`\
`Q`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~``trt``+``block``,``new``)`\
`P`` ``<-`` ``Q`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`qr.coef`](https://rdrr.io/r/base/qr.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(``X``)``,``g``$``x``)`\
`adj`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``P``,``new``$``trt``)``/`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``new``$``trt``)``)`\
`obs`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``g``$``x``,``model_data``$``trt``)``/`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``model_data``$``trt``)``)`\
[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``adj``-``obs``)``)`\
`obj`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``$``x``,observation_id``=``d``$``observation_id``,metadata``=``model_data``)`\
`design`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``obj``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``obj``,``design``,level``=``"adjusted_means"``,formula``=``~``trt``+``block``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``f``)`

A report comparing the individual PCA, observed means PCA and adjusted
means PCA must explain that each fit may use a different center and
scale. An adjusted mean estimated from the model is not an independent
replicate. A plot of treatment profiles can be useful to describe
multivariate contrasts, but a confidence interval computed by treating
the profiles as independent raw rows may be inappropriate. Use a
design-aware bootstrap or an inferential method that refits the model
under the declared resampling assumptions. The uncertainty of an
adjusted profile also depends on the connectedness and precision of the
design, not just on the number of profiles. If a model requires random
block effects rather than the illustrative fixed-block model, update the
inferential procedure and justify the change. The synthetic G03
comparison is a worked example of why this decision is important, not
proof that adjustment improves every dataset.

### Case B. Contamination, diagnostics and preservation of the scientific record

A large observed value may be an instrument error, a data-entry error, a
rare genuine biological phenotype, or an observation from a distinct
process. PCA diagnostics cannot determine which explanation is true on
their own. They measure how a row relates to a fitted geometry. For a
retained orthogonal loading basis $`V_k`$, the score distance may be
expressed as $`\sqrt{\sum_{h\leq k}t_{ih}^2/\lambda_h}`$ for positive
eigenvalues, while the orthogonal distance is
$`\|z_i-z_iV_kV_k^\top\|`$. The first quantity assesses position along
retained directions; the second assesses residual distance. An
observation can be extreme in one measure but not the other. The
reference geometry itself can be influenced by the observation, so a
sensitivity comparison with a different fit can be informative. It must
be reported as a sensitivity analysis, not as a justification for
deleting data automatically.

The independent G10 fixture contains one injected observation. On the
unscaled covariance geometry, temporarily omitting the first row changes
the leading two-dimensional subspace by a largest principal angle of
39.758 degrees. The full and temporary-omission eigenvalue profiles
differ. The first row remains in the stored data. The example
illustrates the contrast between influence on the geometry and a
decision about data quality. If this were a real field observation,
inspect the original measurement and experimental record. If there is
documented evidence of error, apply a transparent correction rule. If
the row is a genuine extreme phenotype, it may be scientifically
important. Report results for the intended full analysis and the
prespecified sensitivity analysis separately.

![Sensitivity to the injected observation. Temporary omission only;
full-data and omit-first covariance eigenvalues. Independent Python
reference; not executed in pcaLab.](figuresR04/v09-02.svg)

Sensitivity to the injected observation. Temporary omission only;
full-data and omit-first covariance eigenvalues. Independent Python
reference; not executed in pcaLab.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`g`` ``<-`` ``get_case``(``"G10"``)``; ``x`` ``<-`` ``g``$``x`\
`f_all`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``,scale``=``FALSE``,ncomp``=``2``)`\
`f_omit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``[``-``1``,,drop``=``FALSE``]``,scale``=``FALSE``,ncomp``=``2``)`\
`s`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``f_all``$``loadings``,``f_omit``$``loadings``)``,nu``=``0``,nv``=``0``)``$``d`\
[`acos`](https://rdrr.io/r/base/Trig.html)`(`[`pmin`](https://rdrr.io/r/base/Extremes.html)`(``1``,`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``0``,`[`min`](https://rdrr.io/r/base/Extremes.html)`(``s``)``)``)``)``*``180``/``pi`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_diagnose`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md)`(``f_all``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rrcov"``,quietly``=``TRUE``)``)`` ``{`\
`  ``alt`` ``<-`` `[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``,method``=``"robust"``,scale``=``FALSE``,ncomp``=``2``)``,silent``=``TRUE``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``alt``)`\
`}`

An outlier-resistant estimator defines a different central geometry,
typically by modifying the contribution of observations or using a
resistant covariance estimate. A low-rank plus sparse decomposition
instead represents a matrix as a low-rank signal and a sparse error
matrix. The distinction matters when contamination is cellwise rather
than rowwise. A sparse loading model changes the representation of
directions to favor interpretability. It is not synonymous with a sparse
error model. Compare each candidate using a metric compatible with its
objective. When comparing recovery in simulations, specify how
contamination is generated and whether the target is a clean-population
subspace or an observed-data representation. If the generator includes
rare but genuine subgroups, resistance to their influence may not be
desirable. An advanced method should solve a stated scientific
difficulty rather than produce a cleaner-looking plot by design.

### Case C. High dimension, regularization and validation on new rows

The G12 fixture contains 32 rows and 80 active variables. For centered
data, the row sum is zero and the rank is at most $`\min(n-1,p)=31`$.
The correlation matrix therefore has at least 49 null directions. A
positive-definite regularized covariance may have 80 positive
eigenvalues, but those directions are not 80 independently observed
dimensions. They include the regularization target. A student can see
this in the spectrum below, which includes the observed singular
spectrum and zero padding for the remaining directions.

![High-dimensional rank ceiling. G12 has 32 rows and 80 columns; pad
exact unobserved spectral directions with zero. Independent Python
reference; not executed in pcaLab.](figuresR04/v09-03.svg)

High-dimensional rank ceiling. G12 has 32 rows and 80 columns; pad exact
unobserved spectral directions with zero. Independent Python reference;
not executed in pcaLab.

A high-dimensional method should be evaluated against the scientific
target. If the goal is descriptive low-rank approximation, truncated SVD
is a useful reference. A randomized algorithm may approximate the
leading singular vectors with a controlled accuracy trade-off, requiring
explicit seeds and a benchmark under comparable tolerances. If the goal
is a stable estimate of covariance for downstream calculations, a
shrinkage target may be appropriate. If variable selection is the goal,
use a method whose selection criterion is defined, and examine how it
behaves under collinearity and sample variation. Do not use the number
of nonzero eigenvalues of a regularized matrix as an estimate of the
true latent dimension. The sample rank ceiling and the effective signal
dimension are different quantities.

A subtle issue arises when validating dimensionality using complete
held-out rows. Suppose a training fit provides a frozen center $`\mu`$,
scale $`D`$ and orthogonal loading matrix $`V`$. A new row $`x_*`$ is
mapped to $`z_*=(x_*-\mu)D^{-1}`$ and reconstructed as
$`z_*V_kV_k^\top`$. The reconstruction error is the norm of the omitted
coordinates. For nested orthogonal subspaces, that error cannot increase
as $`k`$ increases, even on held-out fully observed rows. Thus the
lowest complete-row reconstruction error alone favors retaining all
available directions. This validation is useful to detect transfer
degradation for a fixed rank, but it is not an unbiased mechanism for
identifying an optimal signal rank by minimizing error over all
dimensions. A different prediction target is needed, such as held-out
cells predicted from observed features, or prediction of an external
response with a rank selected inside training folds. The distinction
between reconstruction and predictive dimensionality is discussed in the
methodological context of Saccenti and Camacho
([2015](#ref-SaccentiCamacho2015)).

In the independent G07 example, the first 48 rows form the training set
and the remaining 24 rows are reserved for a fixed illustrative holdout.
The center and sample standard deviations are calculated from training
rows only. A rank-two reconstruction has mean squared residual 0.178182
on the held-out standardized entries. Because all five entries of a new
row are available for its projection, increasing the rank to five can
reconstruct the standardized row exactly. This is expected
algebraically, not evidence of overfitting or perfect prediction of
missing nutrient concentrations. The residual-by-variable figure
identifies which measured dimensions are less well represented by the
chosen fixed rank. It does not identify causal limitations of a crop
nutrient response.

![Held-out row reconstruction. Training transformation frozen; all
features observed at projection. Not missing-cell prediction.
Independent Python reference; not executed in
pcaLab.](figuresR04/v09-04.svg)

Held-out row reconstruction. Training transformation frozen; all
features observed at projection. Not missing-cell prediction.
Independent Python reference; not executed in pcaLab.

![Held-out residual by active variable. Rank-two frozen fit; residuals
evaluated only on the held-out rows. Independent Python reference; not
executed in pcaLab.](figuresR04/v09-05.svg)

Held-out residual by active variable. Rank-two frozen fit; residuals
evaluated only on the held-out rows. Independent Python reference; not
executed in pcaLab.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`g`` ``<-`` ``get_case``(``"G07"``)``; ``x`` ``<-`` ``g``$``x`\
`train`` ``<-`` ``x``[``1``:``48``,,drop``=``FALSE``]``; ``test`` ``<-`` ``x``[``49``:``72``,,drop``=``FALSE``]`\
`mu`` ``<-`` `[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``train``)``; ``sdv`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``train``,``2``,``sd``)`\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``train``,center``=``mu``,scale``=``sdv``)`\
`a`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``test``,center``=``mu``,scale``=``sdv``)`\
`v`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)``$``v`\
`err`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``1``:`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``v``)``,``function``(``k``)`` ``{`\
`  ``b`` ``<-`` ``v``[``,`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,drop``=``FALSE``]`\
`  `[`mean`](https://rdrr.io/r/base/mean.html)`(``(``a``-``a`[`%*%`](https://rdrr.io/r/base/matmult.html)`b`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``b``)``)``^``2``)`\
`}``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`diff`](https://rdrr.io/r/base/diff.html)`(``err``)``<=``1e-10``)``)``; ``err`

The split is deterministic for teaching and has no inferential
interpretation. For field applications, define independent units and
split by unit, site or time as appropriate. A random split of repeated
rows from the same plot leaks plot-specific information into the
validation sample. A standardization calculated from all rows leaks
information about the evaluation distribution into training. The
package’s internal geometry-based cross-validation is not automatically
the same as a fully nested prospective pipeline. Recompute preprocessing
and any rank selection inside the training fold for the intended target.
For a new method without a well-defined out-of-sample map, mark the
method ineligible for that validation task rather than refitting the
test rows and reporting the resulting training error as external
performance.

### Prespecified benchmark and release acceptance criteria

A minimal scientific benchmark should cover cases where the correct
behavior is known, cases where an algorithm can fail, and cases where
two methods legitimately estimate different objects. For the first
class, specify tolerances for eigenvalue spectra, reconstruction
identities, and projectors. For the second, include rank-deficient data,
incompatible response types, absent identifiers, disconnected designs
and unsupported prediction paths. Record whether the error is
intelligible and whether the original input is retained. For the third
class, compare metrics only after harmonizing the representation or
declaring the differences. A classical covariance fit and a block-scaled
concatenation may both be correct while producing different axes. A
successful benchmark does not require them to agree on an intentionally
different target.

For Monte Carlo studies, retain every simulated attempt, including
failure and eligibility status. If an interval is not emitted for six of
120 simulations, calculating coverage only among 114 emitted intervals
answers a conditional question. Joint emission and coverage over 120
simulations answers a different question. Reporting the conditional
coverage without the emission fraction can conceal the practical cost of
ineligible axes. The pilot in phase 09A provides a concrete example:
near-tied eigenvalues produced high conditional coverage for a
contribution interval but some intervals were not emitted. The study was
an independent Python pilot with Gaussian observations, not an
exhaustive calibration for agricultural experimental designs. A
confirmatory study should vary sample sizes, covariance patterns, signal
strengths and dependence, report Monte Carlo uncertainty and use
substantially more independent simulations than the pilot.

A computational benchmark should separate time for preprocessing,
fitting, optional inference and graph rendering if those distinctions
matter. Record whether the run is warm or cold, whether package loading
is included, and whether worker processes are started as part of timing.
A speed comparison between a serial algorithm and a parallel one
requires identical analysis targets, seeds and successful-output
criteria. Record memory measurement as either returned object size or
peak process memory; those are not equivalent. A claim of faster
computation must be supported by measurements under specified hardware
and workload. The local R validation remains pending, so no package
speedup is claimed in this chapter.

A scientifically responsible methods section should explain why the
chosen candidate suits the response geometry and the experimental
design, state the preprocessing and retained dimensions, and report the
diagnostics that could invalidate the interpretation. A supplementary
reproducibility file should contain all candidate settings, not just the
final successful choice. If method selection was exploratory, label it
as such. A future methodological paper on pcaLab can focus on
transparent integration of experimental geometry, design-aware
resampling, variable selection and stability; claims of superior
estimation or new statistical methods require appropriately controlled
comparisons and a literature review. Interface convenience alone is not
evidence of statistical superiority.

### Exercises and solutions

**Exercise 1 (conceptual).** Two engines return the same projector but
opposite signs for PC1 and PC2. Should the comparison be marked as a
numerical failure?

**Solution.** No. Simultaneous reversal of a loading and its score
leaves reconstruction unchanged. Projectors are sign invariant. Compare
spectra, projectors and consistent reconstruction identities.

**Exercise 2 (conceptual).** In G03, do adjusted treatment means restore
the five missing plot observations?

**Solution.** No. The adjusted profiles are predictions for a declared
common reference distribution. They do not supply independent plot
observations or restore the original replication count. Their
uncertainty depends on the fitted model and design.

**Exercise 3 (conceptual).** Why is minimizing complete-row
reconstruction error over ranks not a good criterion for predicting
missing measurements?

**Solution.** A projection uses all entries of a complete row. Nested
orthogonal subspaces can only reduce its reconstruction error as rank
grows. Missing-cell prediction requires withholding the target entry
from the process that estimates the latent coordinates, along with a
leakage-free training procedure.

**Exercise 4 (computational).** Compute the maximum possible centered
rank in G12 and verify the empirical rank using base R.

**Solution.**
`x <- get_case("G12")$x; c(bound=min(nrow(x)-1,ncol(x)),observed=qr(scale(x))$rank)`
should give 31 under a suitable numerical tolerance. A covariance
regularizer may produce positive eigenvalues outside that data rank, but
they reflect the chosen target.

**Exercise 5 (computational).** In a 120-simulation study, 114 intervals
are emitted and 113 cover the target. Compute emission, conditional
coverage and joint emission-and-coverage.

**Solution.** `c(emission=114/120,conditional=113/114,joint=113/120)`
yields 0.95, approximately 0.9912 and approximately 0.9417. All three
describe distinct properties. The joint rate is not a conditional
confidence level.

## Part VII. A validation protocol for choosing among incompatible component models

### Define the unit of evaluation before partitioning the observations

The meaning of a held-out sample depends on the scientific target.
Suppose measurements from multiple plots are collected at five
phenological stages, and the purpose is to predict the nutrient profile
of a previously unmeasured plot. Holding out random rows from the
complete longitudinal dataset would allow some measurements of each
evaluation plot into the training set. A fitted model can exploit
persistent plot-specific information, even without explicitly using the
plot identifier as a predictor. A low evaluation loss would then
describe interpolation within observed plots rather than transfer to new
plots. By contrast, if the purpose is to predict a later occasion of a
plot already observed, a chronological split within a plot may be
appropriate, provided future measurements and transformations based on
future values are unavailable at the prediction origin. Neither split is
universally preferable; each approximates a different intended use of
the fitted representation.

The same reasoning applies to genotypes and sites. A study with several
replicate plots per genotype may be interested in predicting new plots
of known genotypes or in characterizing genotypes absent from training.
The first target can allow different plots of the same genotype in
training and evaluation; the second requires a genotype-level split. A
multi-environment experiment poses still another question if transfer to
a new growing environment is the intended use. Define the relevant
independent units and the information expected to be available at
deployment, then construct resampling folds. Reusing a convenient
random-row split for every method does not make their comparisons
scientifically fair if the split answers the wrong question.

A small exercise with G06 illustrates the difference in fold
construction. The dataset contains twelve plots with five occasions
each. A random row split may put the same plot in both subsets. A
plot-level split ensures that the two sets of plot identifiers are
disjoint. Neither exercise supplies evidence for a general predictive
model, because the observations are synthetic and the number of
independent plots is small. It does provide a reproducible check of a
necessary condition for a new-plot evaluation. Treatment and date
coverage should also be examined; a split in which an entire treatment
is absent from training may inadvertently change the question into
extrapolation to an unrepresented treatment.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`g`` ``<-`` ``get_case``(``"G06"``)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``123``)`\
`rows`` ``<-`` `[`sample`](https://rdrr.io/r/base/sample.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``g``$``data``)``)``,``12``)`\
`row_overlap`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(``g``$``data``$``plot``[``rows``]``,``g``$``data``$``plot``[``-``rows``]``)`\
`plots`` ``<-`` `[`sample`](https://rdrr.io/r/base/sample.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``g``$``data``$``plot``)``,``3``)`\
`idx`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``g``$``data``$``plot`` `[`%in%`](https://rdrr.io/r/base/match.html)` ``plots``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(`[`intersect`](https://rdrr.io/r/base/sets.html)`(``g``$``data``$``plot``[``idx``]``,``g``$``data``$``plot``[``-``idx``]``)``)``==``0``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``row_overlap``=``row_overlap``,plot_holdout_rows``=`[`length`](https://rdrr.io/r/base/length.html)`(``idx``)``,`\
`           training_treatments``=`[`table`](https://rdrr.io/r/base/table.html)`(``g``$``data``$``trt``[``-``idx``]``)``,`\
`           evaluation_treatments``=`[`table`](https://rdrr.io/r/base/table.html)`(``g``$``data``$``trt``[``idx``]``)``)``)`

### Separate selection, calibration, and final evaluation

There are at least three decisions in a component workflow: defining the
scientific metric, selecting tuning parameters or dimensionality, and
estimating how the selected workflow performs on new data. The first
decision usually precedes computation and includes the variables, units,
transformations, sampling weights and experimental structure. The second
may use internal cross-validation or another training-only criterion.
The third requires independent information about the complete selected
procedure. If the same evaluation loss guides selection and is then
reported as the final expected loss, the reported performance is
optimistic because it is the minimum over a collection of noisy
estimates. The problem persists even when every individual candidate is
implemented correctly. Exploring a large number of preprocessing
variants is also a form of model selection.

A nested protocol places all data-dependent preprocessing and method
selection inside each outer training set. For each outer split, compute
scaling constants from training observations, fit each candidate using
the inner folds, select the candidate by the prespecified criterion,
refit on the outer training set, and evaluate once on its outer test
set. Aggregate the outer losses with a denominator appropriate to the
target. For a new-plot target, an equal-plot average may be more
meaningful than a row-weighted average when plots contribute unequal
numbers of occasions. The outer results estimate the behavior of a
selection procedure, not the performance of a single fit that has
already seen all observations. For an eventual deployed fit, reapply the
same selected procedure to the full available training sample, then
archive its final configuration.

Not every component method exposes the same out-of-sample operations. A
kernel representation supports projection via stored cross-kernel
coefficients; a generalized count model may require a separate
latent-score estimation procedure for a new row. If an algorithm cannot
perform the operation required by the scientific target, it is
ineligible for that comparison. Do not make its loss look worse by
assigning a fabricated numeric penalty, nor make it look better by
allowing it to refit using the evaluation outcomes. Record the candidate
as unsupported for that target, and consider a distinct comparison based
on in-sample description if that is scientifically useful. Similarly, a
method that fails to converge in a replicate should contribute to a
failure count. Reporting the mean error only among the successful fits
describes conditional performance and may conceal poor operational
reliability.

### Choosing a common loss rather than a common-looking table

For two methods producing reconstructed concentrations on the same
physical scale, one possible comparison uses absolute or squared error
for each nutrient, followed by an explicitly weighted average. Those
weights should represent the scientific importance and measurement
precision of the responses. A common standardized error makes sense when
variation in one standard deviation has comparable relevance across
responses and the scale is fitted on training data. It does not resolve
a situation where one variable has much greater measurement noise or
where errors near a deficiency threshold are more consequential than
errors elsewhere. A compositional model may be judged by log-ratio error
rather than original-scale error if the scientific question concerns
relative balance. An ordinary covariance PCA and a kernel PCA cannot be
ranked by comparing their percentages of explained variance, because
their numerators and denominators refer to different spaces.

Consider an illustrative calibration problem with two responses: yield
in tonnes per hectare and leaf concentration in grams per kilogram.
Candidate A has errors of 0.5 and 2 in these units, whereas B has errors
of 1 and 1.5. Summed squared raw error prefers B. If the corresponding
scientifically chosen reference scales are 0.5 and 5, standardized
squared error prefers A. Neither ordering is an implementation defect.
The choice of loss defines the relative importance of mistakes. The
researcher should choose that loss before inspecting which method
benefits from it. If no single weighting is scientifically defensible,
report the response-specific losses and the trade-off rather than
presenting a single winning method.

A similar distinction holds for clustering. When known labels exist in a
simulation, adjusted Rand index can measure recovery of the specified
classes. In observational data with no known classes, a silhouette or
stability score can describe a property of the partition, but cannot
establish recovery of a true biological class. A procedure that gives
stable but scientifically uninformative groups should not be preferred
solely because its bootstrap consensus is high. Assess external
characteristics not used to select the partition, or use a prospective
scientific design in which the group structure has an interpretable
target. If labels are subsequently attached to clusters using measured
treatment outcomes, those outcomes become part of the interpretation,
not independent validation of the unsupervised fit.

### Numerical acceptance versus scientific acceptance

A benchmark of a classical implementation can compare eigenvalues,
reconstruction and projectors against a trusted linear algebra
reference. This is a deterministic numerical task with specified
tolerances. The sign of an individual eigenvector is arbitrary; when
eigenvalues are nearly tied, comparing an entire subspace is more
appropriate than requiring equality of the individual columns. A
tolerance should be relative to the scale of the matrix and sensitive to
the conditioning of the problem. For a rank-deficient matrix, a
numerical rank threshold is part of the reference definition. Reporting
the largest observed difference without its scale or the expected
tolerance is insufficient to establish agreement.

A simulation study of interval coverage is instead stochastic. In the
previous pilot, a scenario with nearly tied leading eigenvalues produced
114 intervals from 120 simulated samples, of which 113 covered the
target. Conditional coverage was high, but the probability of obtaining
an interval that covers the target was lower. Monte Carlo error must
also be considered. For a binary event with true probability near 0.95,
a sample of 120 independent simulations has a standard error of
approximately 0.020. A nominal coverage assessment with so few
independent repetitions therefore has limited precision even before
accounting for missing intervals. Increasing the number of bootstrap
resamples per simulated dataset reduces simulation noise inside each fit
but does not replace independent outer simulations for estimating
coverage. Report both counts, interval widths, failure mechanisms and
Monte Carlo uncertainty.

A publication-quality benchmark should include ordinary cases and
deliberate stress cases, and it should specify in advance which failures
are expected rejections rather than implementation defects. An input
with fewer independent profiles than the requested number of positive
components may legitimately be rejected. An unavailable optional backend
is a dependency issue, not a numerical disagreement. A valid input
yielding a nonfinite reconstruction without a warning is a different
type of failure. Keep those categories distinct in the result ledger. If
a failed candidate is repaired after examining the benchmark outcomes,
retain the original failure and rerun the complete relevant suite under
the new version. This avoids a selective record in which only the
repaired cases are shown.

Finally, scientific acceptance requires interpretation in addition to
numerical success. For an incomplete agricultural experiment, compare
the estimands of unadjusted and adjusted profiles; for a contamination
study, retain the original observation record and investigate
provenance; for high-dimensional prediction, confirm the independence of
the evaluation units and report the complete tuning procedure. A
computationally fast algorithm is useful only if its approximation error
is acceptable for the intended target. A high percentage of variance
captured is useful only when that variance is in a scientifically
relevant geometry. The purpose of a method-selection guide is therefore
to delimit appropriate methods and identify evidence that would
discriminate among them, rather than to prescribe an automatic ranking.
The package’s benchmark infrastructure provides a starting point for
implementation and pilot comparisons; it does not yet constitute a
complete prospective validation of every estimator for every
agricultural design.

The complementary numerical reference independently verifies that
withholding three entire G06 plots with their five records each gives
fifteen held-out rows and zero overlap of plot identifiers. This check
verifies the split construction only. It does not establish predictive
performance or validate an inferential assumption about the plots.

## References

Jolliffe, Ian T., and Jorge Cadima. 2016. “Principal Component Analysis:
A Review and Recent Developments.” *Philosophical Transactions of the
Royal Society A* 374: 20150202.
<https://doi.org/10.1098/rsta.2015.0202>.

Saccenti, Edoardo, and Jose Camacho. 2015. “Determining the Number of
Components in Principal Components Analysis: A Comparison of
Statistical, Crossvalidation and Approximated Methods.” *Chemometrics
and Intelligent Laboratory Systems* 149: 99–116.
<https://doi.org/10.1016/j.chemolab.2015.10.006>.
