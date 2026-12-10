# Structured PCA: ASCA, Multiblock Integration, and Incremental Workflows

> **Execution status.** This is an instructional source for pcaLab
> 0.8.0.9010. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial.

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

Run this initialization once in a clean local R session before following
the examples.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`

## Structured PCA: ASCA, Multiblock Integration, and Incremental Workflows

**Package:** `pcaLab`\
**Target version:** `0.8.0.9009` (source candidate; R execution pending)
**Role in the vignette system:** PCA extensions that explicitly preserve
experimental design, measurement blocks, or streaming data structure.

> This source is intentionally instructional. It is not precompiled
> here. Code that requires an optional backend is guarded in the
> examples or should be run only after
> [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)
> confirms availability.

### Visual summary

![Structured, experimental and incremental PCA: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_07.svg)

Structured, experimental and incremental PCA: scientific teaching
infographic, diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Learning objectives

The reader will learn to:

1.  use ASCA for designed multivariate experiments rather than applying
    an undifferentiated PCA to all observations;
2.  interpret effect-specific component spaces;
3.  integrate multiple variable blocks with defensible block scaling;
4.  separate block dominance from shared latent structure;
5.  update PCA state incrementally as data arrive;
6.  validate incremental results against an ordinary batch PCA;
7.  recognize where multilevel PCA belongs in the broader
    structured-data family.

### Scope and relationship to the other vignettes

This vignette is intentionally focused. It develops the topics below in
depth and avoids reproducing material assigned to other blocks.

**Developed here:** PCA extensions that explicitly preserve experimental
design, measurement blocks, or streaming data structure.

**Not developed here:** General nonlinear geometry and robust
contamination algorithms are not repeated here.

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

## Part I. Structured experimental PCA

### Individual observations versus observed treatment means (03A–03B)

These descriptive analyses address different questions: individual PCA
summarizes total observed row variation; means PCA summarizes variation
among observed treatment/time profiles. Neither adjusts for blocks or
estimates a treatment effect. Each fitted profile has equal PCA weight,
regardless of replication count. Mean aggregation precedes
transformations and scaling; these operations generally do not commute.

\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, treatment ``=`` ``iris``$``Species``,`\
`                weight ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``iris``)``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` ``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"treatment"``)`\
`f_rows`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)`\
`f_means`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``, ncomp ``=`` ``2``)`\
`f_weighted`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"weighted_means"``, weights ``=`` ``"weight"``,`\
`                             ncomp ``=`` ``2``)`\
[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f_means``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``f_weighted``$``extra``$``aggregation``$``membership``)`

The weights above are arbitrary teaching weights, not recommended
scientific weights for iris. Use defensible weights in practice; a
weighted mean is not weighted PCA. For multiple rows in a unit and cell,
choose explicitly between equal unit weighting
(`unit_policy="equal_units"`) and row weighting
(`unit_policy="equal_rows"`). Declared time is retained in the grouping
to avoid pooling occasions silently. Absent cells are not imputed.
Mean-fit rank cannot exceed the number of observed profiles minus one.
For design-adjusted effects, use an appropriate fitted model rather than
treating these descriptive means as adjusted means. The experimental fit
interface blocks legacy row-wise resampling; use the design-aware
bootstrap (06A–06E) after reviewing its assumptions. Group IDs are local
to each aggregation, and must be joined through treatment/time labels
when comparing separate fits.

### 36. ASCA for factorial multivariate experiments

PCA is unsupervised. When the scientific question concerns designed
treatment effects on a multivariate response, ANOVA-Simultaneous
Component Analysis can decompose the response into effect matrices
before applying PCA.

Create a two-factor agronomic design:

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``6001``)`\
`design`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(`\
`  cultivar ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"C1"``, ``"C2"``, ``"C3"``)``)``,`\
`  nitrogen ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"N0"``, ``"N80"``, ``"N160"``)``)``,`\
`  block ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``5``)`\
`)`\
\
`n_asca`` ``<-`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``design``)`\
`cv_eff`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``C1 ``=`` ``-``0.6``, C2 ``=`` ``0.2``, C3 ``=`` ``0.8``)``[``design``$``cultivar``]`\
`n_eff`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``N0 ``=`` ``-``1.0``, N80 ``=`` ``0.2``, N160 ``=`` ``0.9``)``[``design``$``nitrogen``]`\
`int_eff`` ``<-`` `[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(`\
`  ``design``$``cultivar`` ``==`` ``"C3"`` ``&`` ``design``$``nitrogen`` ``==`` ``"N160"``,`\
`  ``0.8``,`\
`  ``0`\
`)`\
\
`Yasca`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  height ``=`` ``100`` ``+`` ``8`` ``*`` ``cv_eff`` ``+`` ``10`` ``*`` ``n_eff`` ``+`` ``3`` ``*`` ``int_eff`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_asca``, ``0``, ``3``)``,`\
`  biomass ``=`` ``2.0`` ``+`` ``0.25`` ``*`` ``cv_eff`` ``+`` ``0.45`` ``*`` ``n_eff`` ``+`` ``0.18`` ``*`` ``int_eff`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_asca``, ``0``, ``0.15``)``,`\
`  yield ``=`` ``3.5`` ``+`` ``0.35`` ``*`` ``cv_eff`` ``+`` ``0.60`` ``*`` ``n_eff`` ``+`` ``0.30`` ``*`` ``int_eff`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_asca``, ``0``, ``0.20``)``,`\
`  chlorophyll ``=`` ``42`` ``+`` ``2`` ``*`` ``cv_eff`` ``+`` ``4`` ``*`` ``n_eff`` ``-`` ``1.5`` ``*`` ``int_eff`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_asca``, ``0``, ``1.2``)``,`\
`  protein ``=`` ``11`` ``+`` ``0.5`` ``*`` ``cv_eff`` ``+`` ``0.9`` ``*`` ``n_eff`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_asca``, ``0``, ``0.5``)`\
`)`

Fit ASCA with permutation testing:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`asca`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(`\
`  data ``=`` ``Yasca``,`\
`  formula ``=`` ``~`` ``cultivar`` ``*`` ``nitrogen`` ``+`` ``block``,`\
`  design ``=`` ``design``,`\
`  ncomp ``=`` ``2``,`\
`  scale ``=`` ``TRUE``,`\
`  nperm ``=`` ``999``,`\
`  seed ``=`` ``6001``,`\
`  permutation_blocks ``=`` ``"block"``,`\
`  exchangeable ``=`` ``TRUE`\
`)`\
\
`asca``$``effect_ss`\
`asca``$``residual_ss`\
`asca``$``effect_p`

Inspect the PCA of the nitrogen effect matrix:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`nitrogen_asca_pca`` ``<-`` ``asca``$``pca``[[``"nitrogen"``]``]`\
\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``nitrogen_asca_pca``,`\
`  type ``=`` ``"loadings"``,`\
`  component ``=`` ``1`\
`)`

#### Interpretation

ASCA first uses the experimental design to partition the multivariate
response into model-effect matrices. PCA then summarizes each effect
matrix.

This is fundamentally different from coloring an unsupervised score plot
by treatment and calling the visible groups “significant.”

The permutation test is performed at the term level using a
reduced-model residual-permutation strategy in the package
implementation.

------------------------------------------------------------------------

### 37. Multiblock PCA: soil, plant, and spectral information in one consensus space

Suppose every plot has three measurement blocks.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``6002``)`\
`n_block`` ``<-`` ``90`\
`latent_block`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``)`\
\
`soil`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  pH ``=`` ``6.0`` ``+`` ``0.25`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``0.15``)``,`\
`  organic_matter ``=`` ``25`` ``+`` ``4`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``2``)``,`\
`  available_P ``=`` ``18`` ``+`` ``5`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``3``)``,`\
`  exchangeable_K ``=`` ``0.35`` ``+`` ``0.05`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``0.03``)`\
`)`\
\
`plant`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  height ``=`` ``100`` ``+`` ``12`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``5``)``,`\
`  biomass ``=`` ``2.2`` ``+`` ``0.35`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``0.18``)``,`\
`  yield ``=`` ``3.8`` ``+`` ``0.50`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``0.25``)`\
`)`\
\
`spectral_block`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  NDVI ``=`` ``0.65`` ``+`` ``0.06`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``0.025``)``,`\
`  PRI ``=`` ``0.04`` ``-`` ``0.01`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``0.006``)``,`\
`  red_edge ``=`` ``715`` ``+`` ``5`` ``*`` ``latent_block`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_block``, ``0``, ``2``)`\
`)`

Fit block-scaled consensus PCA:

\
`fit_mb`` ``<-`` `[`pca_multiblock`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md)`(`\
`  blocks ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    soil ``=`` ``soil``,`\
`    plant ``=`` ``plant``,`\
`    spectral ``=`` ``spectral_block`\
`  ``)``,`\
`  ncomp ``=`` ``3``,`\
`  block_scale ``=`` ``"frobenius"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE`\
`)`\
\
`fit_mb`\
`fit_mb``$``extra``$``block_scaling`\
`fit_mb``$``extra``$``block_contributions`

Visualize consensus scores:

\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``fit_mb``,`\
`  type ``=`` ``"scores"``,`\
`  dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)`\
`)`

#### Interpretation

Without block scaling, a block with many variables or large total
variance can dominate the concatenated PCA. Block scaling changes the
target from “variance of all columns pooled” to a more balanced
consensus across blocks.

Report the chosen block-scaling rule because it changes the scientific
weighting of data sources.

------------------------------------------------------------------------

### 38. Incremental PCA for streaming or very large datasets

When all rows cannot be held or processed at once, the package can
accumulate means and cross-products batch by batch.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``6003``)`\
`stream_sim`` ``<-`` `[`pca_simulate`](https://wep69.github.io/pcaLab/reference/pca_simulate.md)`(`\
`  n ``=`` ``1000``,`\
`  p ``=`` ``20``,`\
`  rank ``=`` ``4``,`\
`  noise ``=`` ``0.40``,`\
`  seed ``=`` ``6003`\
`)`\
\
`Xstream`` ``<-`` ``stream_sim``$``data`

Initialize:

\
`state`` ``<-`` `[`pca_incremental_init`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md)`(`\
`  p ``=`` `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``Xstream``)``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE`\
`)`

Update in batches:

\
`batch_id`` ``<-`` `[`split`](https://rdrr.io/r/base/split.html)`(`\
`  `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Xstream``)``)``,`\
`  `[`ceiling`](https://rdrr.io/r/base/Round.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Xstream``)``)`` ``/`` ``100``)`\
`)`\
\
`for`` ``(``ii`` ``in`` ``batch_id``)`` ``{`\
`  ``state`` ``<-`` `[`pca_incremental_update`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)`(`\
`    ``state``,`\
`    ``Xstream``[``ii``, , drop ``=`` ``FALSE``]`\
`  ``)`\
`}`

Finalize:

\
`fit_inc`` ``<-`` `[`pca_incremental_finalize`](https://wep69.github.io/pcaLab/reference/pca_incremental_finalize.md)`(`\
`  ``state``,`\
`  ncomp ``=`` ``5`\
`)`\
\
`fit_inc`\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(``fit_inc``, type ``=`` ``"loadings"``)`

#### Important limitation

The incremental state stores aggregated covariance information, not the
historical observation scores. Therefore the finalized object cannot
contain retrospective scores unless the data are replayed through
[`predict()`](https://rdrr.io/r/stats/predict.html) or otherwise
projected from the original observations.

#### Validation against full PCA

\
`fit_full_stream`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``Xstream``,`\
`  method ``=`` ``"classical"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``5`\
`)`\
\
`cmp_stream`` ``<-`` `[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    batch ``=`` ``fit_full_stream``,`\
`    incremental ``=`` ``fit_inc`\
`  ``)``,`\
`  ncomp ``=`` ``5`\
`)`\
\
`cmp_stream``$``subspace_angles`

For the same covariance target, the incremental and batch eigenspaces
should agree to numerical precision apart from sign orientation and
potential rotations within tied eigenspaces.

------------------------------------------------------------------------

## Part II. Supplementary information, groups, prediction, and projection

### Connecting structured PCA to experimental questions

Structured extensions should preserve the design logic that generated
the matrix. In designed experiments, ASCA decomposes multivariate
variation according to specified model terms before component analysis
of effect matrices. In multiblock problems, the analyst must define what
constitutes a block and whether each block should be scaled before
concatenation. In streaming problems, incremental updates are
computational devices and should be validated against a batch fit
whenever feasible.

A useful pre-analysis table is:

| Question | Structure to preserve | Suitable pcaLab route |
|----|----|----|
| Which multivariate treatment effects dominate a factorial experiment? | design matrix and effect terms | [`pca_asca()`](https://wep69.github.io/pcaLab/reference/pca_asca.md) |
| How do soil, plant, and spectral blocks contribute to a common latent space? | block identity and block scaling | [`pca_multiblock()`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md) |
| How do repeated observations separate within and between subjects? | subject identity | `pca_fit(method = "multilevel")` |
| How can a very large dataset be processed batch by batch? | running covariance/mean state | `pca_incremental_*()` |

### Where to continue

Continue to `08-tours-publication-reporting.Rmd` for exploratory
projection and scientific communication.

### Reproducibility note

The examples use package-generated or explicitly simulated teaching
data. They demonstrate workflow and interpretation, not empirical
evidence. For stochastic procedures, set and report a seed. For optional
engines, record backend versions with
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) and preserve
the preprocessing specification used to create the fitted object.

### Model-adjusted profiles (03C candidate)

For an incomplete block experiment, raw treatment means and estimated
marginal means answer different questions. Fit an explicit additive
model when scientifically appropriate. The adjusted profiles have equal
weight in PCA; the model-based marginal standard errors are recorded but
are not PCA confidence intervals. This workflow is not ASCA.

\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt ``=`` ``LETTERS``[``1``:``3``]``, block ``=`` ``1``:``4``)`\
`m`` ``<-`` ``m``[``-``1``, ``]`\
`m``$``observation_id`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"p"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``^``2``, z ``=`` `[`sin`](https://rdrr.io/r/base/Trig.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``)``)``,`\
`              observation_id ``=`` ``m``$``observation_id``, metadata ``=`` ``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``, ``"block"``, ``"RCBD"``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"adjusted_means"``, formula ``=`` ``~`` ``trt`` ``+`` ``block``)`\
[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)`\
`f``$``extra``$``adjustment``$``means`

For repeated occasions, declare the unit and time in the design and use
a unit random intercept only when that covariance model is defensible.
Other covariance structures are not implemented here. The model and grid
must be assessed before interpreting the geometry. No inferential
resampling is enabled.

### Design-aware effect decomposition (03D)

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

### Frozen projections and common-observation comparisons (03E)

An individual-observation PCA and a PCA of treatment profiles estimate
different geometries. Use the fitted mean axes to display the original
repetitions as supplementary points, or use the fitted individual axes
to display observed treatment centroids. The fitted axes, centering and
scaling never change during projection. Active adjusted profiles
represent the model estimates; supplementary raw observations are not
adjusted residuals. The same observed treatment/time cell membership is
retained for plotting.

\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``, ncomp ``=`` ``2``)`\
`p`` ``<-`` `[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(``m``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``p``$``observations``)`\
`p``$``profiles`\
[`pca_project_centroids`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)`(``i``)``$``profiles`\
[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual ``=`` ``i``, means ``=`` ``m``)``)``$``pairs`

Projection of an original-scale mean and the mean of projected scores
coincide for affine preprocessing with identical effective weights. They
can differ after log or square-root transformations; both are returned
for unadjusted profiles. For adjusted profiles, no weighted score
centroid is presented as a model-adjusted estimate. The supplementary
points do not estimate a confidence region.

The comparison centers the scores of the same source observations in
each fitted coordinate system, then calculates principal angles between
their column spaces. Mean squared canonical cosine ranges from zero
(orthogonal) to one (identical subspaces). Sign changes and rotations
within the selected space do not affect this measure. If the retained
boundary is near a tie, the chosen subspace may be unstable; inspect the
gap and vary the retained dimension. Different fit-specific explained
variance fractions have different denominators and must not be used to
rank model quality. This is descriptive and not a predictive validation
or a test of treatment effects.

### Independent benchmark: complete and incomplete blocks

The 09A synthetic trial contains five treatments and six blocks with
four responses. The incomplete version removes cells while preserving
connectedness. The profiles were calculated independently, followed by
centered standardized PCA. The table reports the actual NumPy reference
values and the active row count.

| Structure | Active level | Active rows | First two PCs (%) | Relative reconstruction loss |
|----|----|---:|---:|---:|
| balanced | individual | 30 | 74.50 | 0.2550 |
| balanced | means | 5 | 92.37 | 0.0763 |
| balanced | weighted_means | 5 | 92.14 | 0.0786 |
| balanced | adjusted_means | 5 | 92.37 | 0.0763 |
| unbalanced | individual | 25 | 76.17 | 0.2383 |
| unbalanced | means | 5 | 91.96 | 0.0804 |
| unbalanced | weighted_means | 5 | 91.74 | 0.0826 |
| unbalanced | adjusted_means | 5 | 92.34 | 0.0766 |

![Reference variance fractions for individual and profile-level
PCA.](figures09B/experimental-levels.svg)

Reference variance fractions for individual and profile-level PCA.

The balanced ordinary means and fixed-block adjusted means agree under
the chosen additive model and equal marginal weighting. This agreement
is an expected property of that particular design and model, not a
general identity. In the incomplete design the observed profile samples
a different mix of blocks, so adjusted predictions differ. Weighted
means can differ even in a balanced trial when within-cell weights are
unequal. The choice must be justified by the measurement target.

Higher explained variance for means does not imply better prediction or
stronger treatment effects. The denominator has changed because
within-cell variation was removed before PCA. A researcher who wishes to
compare the coordinates of individual plots against a mean-based
solution should project them into the frozen mean geometry, not directly
compare coordinates from unrelated fits.

### Current API contracts (0.8.0.9010)

The following independent recipes supplement the existing tutorial. Run
locally; the current manual takes precedence over historical examples.

#### `pca_multiblock()`

Multiblock PCA by block scaling and concatenation

\
[`pca_multiblock`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md)`(`\
`  ``blocks``,`\
`  ncomp ``=`` ``NULL``,`\
`  block_scale ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"frobenius"``, ``"first_singular"``, ``"none"``)``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``FALSE``,`\
`  transform ``=`` ``"none"`\
`)`

- **blocks:** Named list of numeric matrices sharing the same
  observations.

- **ncomp:** Number of consensus components.

- **block_scale:** “frobenius”, “first_singular”, or “none”.

- **center:** Center each block.

- **scale:** Variable scaling within each block.

- **transform:** Optional element-wise transformation applied within
  each block.

**Returns:** A pca_fit object augmented with block scores and block
contributions.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``2``)`\
`soil`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``60`` ``*`` ``4``)``, ``60``, ``4``)`\
`climate`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``60`` ``*`` ``3``)``, ``60``, ``3``)`\
`mb`` ``<-`` `[`pca_multiblock`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``soil ``=`` ``soil``, climate ``=`` ``climate``)``,`\
`                     block_scale ``=`` ``"frobenius"``, ncomp ``=`` ``2``)`\
`mb``$``extra``$``block_contributions`

#### `pca_incremental_init()`

Initialize an incremental PCA state

\
[`pca_incremental_init`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md)`(``p``, center ``=`` ``TRUE``, scale ``=`` ``FALSE``)`

- **p:** Number of variables.

- **center:** Center data in the final model.

- **scale:** Scale data to unit variance in the final model.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`# Streaming PCA over three chunks`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``9``)`\
`X`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``600``)``, ``150``, ``4``)`\
`st`` ``<-`` `[`pca_incremental_init`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md)`(``4``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``)`\
`st`` ``<-`` `[`pca_incremental_update`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)`(``st``, ``X``[``1``:``50``, ``]``)`\
`st`` ``<-`` `[`pca_incremental_update`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)`(``st``, ``X``[``51``:``100``, ``]``)`\
`st`` ``<-`` `[`pca_incremental_update`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)`(``st``, ``X``[``101``:``150``, ``]``)`\
`fit`` ``<-`` `[`pca_incremental_finalize`](https://wep69.github.io/pcaLab/reference/pca_incremental_finalize.md)`(``st``, ncomp ``=`` ``2``)`\
`fit``$``eigenvalues`

#### `pca_incremental_update()`

Update an incremental PCA state with a batch

\
[`pca_incremental_update`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)`(``state``, ``batch``)`

- **state:** Incremental state.

- **batch:** Numeric matrix with the same variables.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`st`` ``<-`` `[`pca_incremental_init`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md)`(``3``, center ``=`` ``TRUE``)`\
`st`` ``<-`` `[`pca_incremental_update`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)`(``st``, `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``, ``10``, ``3``)``)`\
`st``$``n`

#### `pca_incremental_finalize()`

Finalize an incremental PCA state

\
[`pca_incremental_finalize`](https://wep69.github.io/pcaLab/reference/pca_incremental_finalize.md)`(``state``, ncomp ``=`` ``NULL``)`

- **state:** Incremental state.

- **ncomp:** Number of components.

**Returns:** A pca_fit object containing eigenvectors/eigenvalues;
scores are not available without replaying observations.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`st`` ``<-`` `[`pca_incremental_init`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md)`(``3``, center ``=`` ``TRUE``)`\
`st`` ``<-`` `[`pca_incremental_update`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)`(``st``, `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``60``)``, ``20``, ``3``)``)`\
`fit`` ``<-`` `[`pca_incremental_finalize`](https://wep69.github.io/pcaLab/reference/pca_incremental_finalize.md)`(``st``, ncomp ``=`` ``2``)`\
`fit``$``loadings`

## Part III. Experimental effects, blocks of variables and streaming covariance

### Distinguishing three kinds of structure

The word block can refer to experimental blocks, measurement blocks or
batches of arriving data. An experimental block is a grouping of
experimental units, often intended to control nuisance variation. A
measurement block is a subset of columns, such as soil chemistry or
spectral information, with a scientifically meaningful common modality.
A computational batch is a subset of rows processed together because the
full data stream cannot conveniently be stored in memory. These three
structures require different mathematical operations. Adjusting for a
field block is not achieved by rescaling a block of variables. Giving a
measurement block equal total scatter is not the same as weighting
experimental units. Processing batches separately is not equivalent to
fitting a separate PCA to each batch and averaging the loading vectors.

The distinction matters in agronomic applications where an experiment
has spatially heterogeneous blocks and multiple sensor systems, with
observations collected sequentially over the season. A scientific
analysis may require all three structures at once. One might first
specify a treatment estimand and nuisance adjustment, then define a
common multivariate metric across measurement modalities, then use a
streaming algorithm to accumulate sufficient statistics for a covariance
summary. The order is part of the analysis. Applying each method
independently and comparing the resulting PC1 columns without accounting
for the metric, row identity and centering target is not meaningful.

### Model matrices and orthogonal effect decomposition

Let $`Y`$ be an $`n\times p`$ matrix of responses, and $`X`$ a model
matrix with full column rank. The fixed-effects least squares estimator
is $`\hat B=(X^\top X)^{-1}X^\top Y`$, although a QR decomposition is
preferable numerically. The fitted values are $`\hat Y=P_XY`$ where
$`P_X=X(X^\top X)^{-1}X^\top`$. The residual matrix is $`E=(I-P_X)Y`$.
When the model includes an intercept, the centered fitted matrix and
residual matrix are orthogonal in the observation space. Hence their
squared Frobenius norms sum to the centered total sum of squares.

In a balanced two-factor design with factors A and B, define the grand
mean $`\bar y`$, the A-specific mean $`\bar y_{a\cdot}`$, the B-specific
mean $`\bar y_{\cdot b}`$ and the cell mean $`\bar y_{ab}`$. The effect
matrix rows can be expressed as

``` math
A_{abr}=\bar y_{a\cdot}-\bar y,\quad B_{abr}=\bar y_{\cdot b}-\bar y,
```

``` math
(AB)_{abr}=\bar y_{ab}-\bar y_{a\cdot}-\bar y_{\cdot b}+\bar y,
```

``` math
E_{abr}=y_{abr}-\bar y_{ab}.
```

Every expression is a row vector with the same $`p`$ response columns.
The model-based decomposition preserves the experimental unit, unlike a
data table in which factor labels have been converted to numeric
variables and appended to the response matrix. For a balanced design
with complete cells and equal replication, summing over a factor’s
levels gives zero for the appropriate contrast matrices. Consequently
the cross-products of distinct effect matrices vanish in the Frobenius
inner product. It follows that

``` math
SS_T=\|A\|_F^2+\|B\|_F^2+\|AB\|_F^2+\|E\|_F^2.
```

This is the multivariate counterpart of the orthogonal ANOVA partition,
computed on the declared common response metric. Applying PCA to an
effect matrix summarizes how the responses vary jointly in that effect.
A rank-one effect matrix can only have one informative component
regardless of the number of response columns. PCA of a two-level factor
is such a case if the effect rows are just the two centered profiles. A
three-level factor has rank at most two. An interaction between factors
with three and two levels has at most two contrast dimensions under this
balanced construction. A high first-component fraction within such a
low-rank effect should not be interpreted as evidence of a large effect.
The effect could explain a negligible proportion of total response
scatter, while its own first axis explains nearly all of its tiny effect
matrix. Report both denominators separately.

The review by Camacho et al. ([2026](#ref-Camacho2026)) places
ANOVA-simultaneous component analysis in the wider setting of designed
multivariate data. In pcaLab, the effect decomposition uses a common
response preprocessing, sum contrasts and an explicit fixed or mixed
model specification. The `asca` engine is reserved for an orthogonal
design, while `asca_plus` handles nonorthogonal model decompositions.
The type of sums of squares used for a hypothesis and the norm of a
reconstructed effect matrix need not be the same quantity. This
distinction should be visible in scientific reporting.

### Case A. A balanced nitrogen by water factorial

The R01 registry dataset G04 contains 24 synthetic rows, with three
nitrogen levels, two water levels and four observations per cell. Four
quantitative response variables represent crop yield, height and two
nutrient concentrations. The analysis below uses the sample standard
deviation of every response computed across the whole dataset, rather
than rescaling the factor effect matrices separately. On that metric,
total scatter is $`4(24-1)=92`$ because the four standardized columns
each have sample variance one. The independent calculation partitions
this scatter as follows.

| Matrix      | Squared Frobenius norm | Fraction of total scatter |
|-------------|-----------------------:|--------------------------:|
| Nitrogen    |              45.851289 |                  49.8384% |
| Water       |              41.429101 |                  45.0316% |
| Interaction |               0.762174 |                   0.8285% |
| Residual    |               3.957436 |                   4.3016% |
| Total       |              92.000000 |                      100% |

Values are rounded independently. This constructed dataset was not
sampled from a field trial, so the large main-effect scatter should not
be presented as an agronomic finding. The interaction is small on the
shared response metric, but a scientist could still have a specific
interest in it. Its own internal score display may appear well separated
because the fitted profiles are repeated over replicates, not because a
new inferential result has been obtained. Displaying the observations
that contributed to those profiles, together with residual variation, is
essential when presenting effect scores.

![Balanced factorial effect scatter. Orthogonal balanced fixed-factor
decomposition on the same standardized scale. Independent Python
reference; not executed in pcaLab.](figuresR04/v07-01.svg)

Balanced factorial effect scatter. Orthogonal balanced fixed-factor
decomposition on the same standardized scale. Independent Python
reference; not executed in pcaLab.

![Interaction-effect scores. PCA of the interaction effect matrix;
repeated fitted profiles overlap. Independent Python reference; not
executed in pcaLab.](figuresR04/v07-02.svg)

Interaction-effect scores. PCA of the interaction effect matrix;
repeated fitted profiles overlap. Independent Python reference; not
executed in pcaLab.

The following base-R recipe reproduces the decomposition directly. A
second step requests the package model fit using the keyed design
contract. The two steps must be assessed independently: the first is an
explicit mathematical reference, and the second requires a successful
installation and the runtime behavior of pcaLab. The interaction scores
from an independent decomposition need not share the sign convention of
a package result. Test the matrix reconstruction or compare the subspace
projector instead.

\
`g`` ``<-`` ``get_case``(``"G04"``)`\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g``$``x``)``; ``d`` ``<-`` ``g``$``data`\
`mean_rows`` ``<-`` ``function``(``x``,``id``)`` ``{`\
`  ``mm`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``x``,``id``)``/`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``id``)``)`\
`  ``mm``[`[`match`](https://rdrr.io/r/base/match.html)`(``id``,`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``mm``)``)``,,drop``=``FALSE``]`\
`}`\
`a`` ``<-`` ``mean_rows``(``z``,``d``$``N_level``)`\
`b`` ``<-`` ``mean_rows``(``z``,``d``$``water``)`\
`cell`` ``<-`` ``mean_rows``(``z``,`[`interaction`](https://rdrr.io/r/base/interaction.html)`(``d``$``N_level``,``d``$``water``,drop``=``TRUE``)``)`\
`ab`` ``<-`` ``cell``-``a``-``b`\
`res`` ``<-`` ``z``-``cell`\
`s`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``N``=`[`sum`](https://rdrr.io/r/base/sum.html)`(``a``^``2``)``,Water``=`[`sum`](https://rdrr.io/r/base/sum.html)`(``b``^``2``)``,Interaction``=`[`sum`](https://rdrr.io/r/base/sum.html)`(``ab``^``2``)``,Residual``=`[`sum`](https://rdrr.io/r/base/sum.html)`(``res``^``2``)``)`\
`s``; `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``s``)``-`[`sum`](https://rdrr.io/r/base/sum.html)`(``z``^``2``)``)``<``1e-9``)`\
`meta`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(``d``,N_level``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``N_level``)``,water``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``water``)``,`\
`                  treatment``=`[`interaction`](https://rdrr.io/r/base/interaction.html)`(``N_level``,``water``,drop``=``TRUE``)``)`\
`obj`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``$``x``,observation_id``=``d``$``observation_id``,metadata``=``meta``)`\
`contract`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``obj``,`[`c`](https://rdrr.io/r/base/c.html)`(``"N_level"``,``"water"``)``,design``=``"factorial"``)`\
`as`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``obj``,``~``N_level``*``water``,``contract``,scale``=``TRUE``,ncomp``=``2``,nperm``=``0``)`\
[`str`](https://rdrr.io/r/utils/str.html)`(``as``,max.level``=``1``)`

The factorial design contract identifies the factors and observed units;
it does not turn a constructed dataset into a randomized experiment.
This example intentionally sets `nperm=0`. For an actual factorial
experiment, a test must respect which factor was randomized at which
unit and what nuisance effects are included in the reduced model. The
experimental design should define the resampling or randomization
scheme. In a split-plot experiment, the water treatment may be assigned
to a whole plot, while cultivar is assigned to subplots. Treating all
subplots as independent exchangeable rows in a test of water can yield
inappropriate uncertainty. A split-plot whole-plot effect has fewer
independent assignment units than the number of measured response rows.
The G05 registry encodes four blocks, two whole-plot water levels and
three cultivars per whole plot. It provides a separate design-check
exercise; it is not valid to apply the ordinary balanced factorial
permutation recipe unchanged merely because the incidence table is
rectangular.

#### Incomplete and nonorthogonal models

Consider a missing cell or an unequal number of replications. The
marginal means may now depend on the frequency of another factor. In the
linear model, fitted terms can still be expressed using columns of the
design matrix, but the terms may not be orthogonal. If $`F=A+B+AB`$,
then

``` math
\|F\|_F^2=\|A\|_F^2+\|B\|_F^2+\|AB\|_F^2+2\langle A,B\rangle_F+2\langle A,AB\rangle_F+2\langle B,AB\rangle_F.
```

Ignoring the cross-terms incorrectly suggests a unique additive variance
partition. A sequential hypothesis compares nested models in a specified
order; an adjusted hypothesis compares appropriate reduced and full
models subject to estimability. Neither is generally equal to the
squared norm of a particular reconstructed term. The implementation
records the model convention and rejects unsupported configurations.
Before choosing a type of sums of squares, ask which scientific contrast
is meaningful and whether the corresponding model matrix is estimable.
In a complete but unbalanced block experiment, the equal-block adjusted
treatment profiles depend on the model’s additive assumptions and the
reference distribution of blocks. In an incomplete connected design,
adjustment may be possible but uncertainty differs across contrasts. A
disconnected design may not support the desired contrast at all.

### Case B. Nutrient measurement blocks and consensus PCA

The G07 dataset contains five active nutrient concentrations, and a
supplementary yield variable. For demonstration, group the first three
active columns, N, P and K, into one measurement block and Ca and Mg
into another. These names do not imply that the two sets are independent
physiological processes. The block partition is a pedagogical decision
used to explain scaling. Never choose the partition because a subsequent
plot separates high-yield samples more clearly; that would use a
supplementary outcome to tune the unsupervised analysis and would
require independent validation.

Suppose $`Z_b`$ is the processed matrix for block $`b`$, with the same
ordered row identifiers for every block. A simple consensus
representation is the concatenation

``` math
Z_*=[Z_1/a_1\;|\;Z_2/a_2\;|\;\cdots\;|\;Z_B/a_B].
```

Each positive $`a_b`$ defines the contribution of the block to
distances. The Frobenius choice $`a_b=\|Z_b\|_F`$ gives each nonconstant
block unit total squared norm. The first-singular-value choice
$`a_b=d_{b1}`$ gives each block leading singular value one. With
unit-variance scaling within blocks and no block scaling, a block of
$`p_b`$ active columns contributes $`(n-1)p_b`$ total scatter if each
column is nonconstant. Larger blocks may dominate solely because there
are more measured features. Frobenius scaling counters this effect,
whereas first-singular normalization responds to the strongest direction
rather than total block scatter. The three choices encode different
metrics and may change the consensus plane. None is universally correct.

If $`v_h`$ is a unit loading vector of the concatenated matrix, its
squared coefficient mass on a block is $`c_{bh}=\sum_{j\in b}v_{jh}^2`$.
Because the blocks partition the coordinates, $`\sum_b c_{bh}=1`$. This
identity is not a decomposition of causal importance or even necessarily
a decomposition of variance due to each original modality. The
cross-covariances between block score contributions affect the variance
of their sum. In the independent G07 example, standardization within
each block followed by Frobenius normalization gives PC1 coefficient
masses of 0.567759 for N/P/K and 0.432241 for Ca/Mg. Equal block total
scatter does not force the masses on every direction to be equal. The
direction maximizes consensus scatter across all the columns after
scaling.

![Block coefficient mass. Two illustrative nutrient blocks, each
Frobenius normalized; coefficient mass is not causal influence.
Independent Python reference; not executed in
pcaLab.](figuresR04/v07-03.svg)

Block coefficient mass. Two illustrative nutrient blocks, each Frobenius
normalized; coefficient mass is not causal influence. Independent Python
reference; not executed in pcaLab.

\
`g`` ``<-`` ``get_case``(``"G07"``)``; ``x`` ``<-`` ``g``$``x`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` ``g``$``data``$``observation_id`\
`blocks`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``NPK``=``x``[``,``1``:``3``]``,CaMg``=``x``[``,``4``:``5``]``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``blocks``$``NPK``)``,`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``blocks``$``CaMg``)``)``)`\
`mb`` ``<-`` `[`pca_multiblock`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md)`(``blocks``,ncomp``=``2``,block_scale``=``"frobenius"``,scale``=``TRUE``)`\
`mb``$``extra``$``block_contributions`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``mb``$``extra``$``block_contributions``)``-``1``)``)``<``1e-8``)`\
`mb_none`` ``<-`` `[`pca_multiblock`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md)`(``blocks``,ncomp``=``2``,block_scale``=``"none"``,scale``=``TRUE``)`\
`mb_none``$``extra``$``block_contributions`

The current multiblock implementation requires equal row counts but does
not itself guarantee that rows identify the same units. A row-order
check is therefore mandatory before the fit. For data imported from
instruments, join by observation ID, detect duplicate keys, verify
sampling time and confirm that the two instruments measured the same
unit. If one modality is absent for a sample, neither dropping it nor
imputing it is a neutral preprocessing decision. Restrict the estimand
to complete cases only with a documented missingness rationale, or use a
method designed for incomplete multimodal data. A row-count match alone
cannot detect the accidental reversal of one file. For prediction,
calculate the block scales from training data and preserve them for new
rows. Recomputing them in the test sample changes the meaning of
distances. The package’s block-scaled concatenation is not a general
multi-table latent model or a proof of a shared causal factor. Report it
as the specific consensus representation that it implements.

### Case C. Exact online covariance without retaining the observations

The incremental implementation accumulates the count, mean, centered
scatter and raw cross-product for all batches. Let a stored group have
$`n_a`$ rows, mean $`\mu_a`$ and centered scatter $`M_a`$, and a new
batch have $`n_b`$, $`\mu_b`$ and $`M_b`$. Their joint mean is

``` math
\mu=\mu_a+\frac{n_b}{n_a+n_b}(\mu_b-\mu_a).
```

By writing each row’s deviation from the combined mean as its deviation
from its group mean plus the group-mean shift, one obtains

``` math
M=M_a+M_b+\frac{n_an_b}{n_a+n_b}(\mu_b-\mu_a)(\mu_b-\mu_a)^\top.
```

The cross-terms vanish within each group because the deviations sum to
zero. Omitting the mean-shift correction yields only within-batch
variation and misses differences among batches. Such an error could be
severe if a sensor streams early-season measurements before late-season
ones. The formula is a multivariate analogue of pairwise updating of
sample variance ([Chan et al. 1983](#ref-Chan1983)). The covariance at
the end of a centered stream is $`M/(n-1)`$. To form the correlation
geometry, divide its entries by the product of the square roots of its
diagonal elements. The current implementation also stores the raw sum of
outer products for an uncentered target, using the corresponding second
moment rather than treating uncentered and centered targets as
identical.

In the independent G07 reference, 72 rows are split into six batches of
12. The maximum absolute difference between the final accumulated
covariance and the covariance computed from all rows is
$`3.55\times10^{-15}`$. The small discrepancy is expected from different
floating-point summation orders. It does not imply that the two
computations are bitwise identical. The eigenvalue curves overlap in the
final figure. If the leading eigenvalues are nearly tied, individual
loading vectors can differ despite equivalent covariance matrices.
Compare invariant subspaces for a tied group of components.

![Streaming covariance versus batch covariance. Six batches; maximum
absolute discrepancy at each prefix. Independent Python reference; not
executed in pcaLab.](figuresR04/v07-04.svg)

Streaming covariance versus batch covariance. Six batches; maximum
absolute discrepancy at each prefix. Independent Python reference; not
executed in pcaLab.

![Streaming and batch eigenvalues. Full covariance scale; eigenvalues of
final accumulated scatter versus full batch. Independent Python
reference; not executed in pcaLab.](figuresR04/v07-05.svg)

Streaming and batch eigenvalues. Full covariance scale; eigenvalues of
final accumulated scatter versus full batch. Independent Python
reference; not executed in pcaLab.

\
`g`` ``<-`` ``get_case``(``"G07"``)``; ``x`` ``<-`` ``g``$``x`\
`state`` ``<-`` `[`pca_incremental_init`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``x``)``,center``=``TRUE``,scale``=``FALSE``)`\
`for``(``i`` ``in`` `[`split`](https://rdrr.io/r/base/split.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``)``,`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``6``,each``=``12``)``)``)`` ``{`\
`  ``state`` ``<-`` `[`pca_incremental_update`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)`(``state``,``x``[``i``,,drop``=``FALSE``]``)`\
`}`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``state``$``M2``/``(``state``$``n``-``1``)``)``,`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``x``)``)``,tolerance``=``1e-10``)``)``)`\
`f`` ``<-`` `[`pca_incremental_finalize`](https://wep69.github.io/pcaLab/reference/pca_incremental_finalize.md)`(``state``,ncomp``=`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``x``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``f``$``eigenvalues``)``,`[`eigen`](https://rdrr.io/r/base/eigen.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``x``)``,symmetric``=``TRUE``,only.values``=``TRUE``)``$``values``,tolerance``=``1e-8``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``f``$``scores``)``==``0``)`

The last assertion encodes an important API contract. The incremental
state is not a compressed archive of every row. Individual scores cannot
be reconstructed without replaying the observations through the frozen
mean, scale and loading matrix. A report requiring row-level
diagnostics, scores, clustering or an individual biplot must retain or
replay the input data. The state stores matrices whose size grows
quadratically with the number of variables, not with the number of
observations; this is not automatically an advantage for
ultra-high-dimensional data. Neither the independent covariance
calculation nor the package source inspection provides timing or
peak-memory evidence for a particular workstation. Benchmark both the
update and final eigendecomposition stages under the intended
conditions.

### Sensitivity, scientific reporting and reproducibility

A structured workflow must declare the meaning of each row, each column
block and each computational batch. When comparing fixed effect
matrices, use the same column scale for all effects; restandardizing the
small interaction matrix independently could make its numerical spread
look as large as a main effect. When comparing block weights, show how
the change affects both the total metric and each direction, without
calling one block biologically dominant from coefficient mass alone.
When streaming, verify the variable order in every batch; the
implementation checks column count, but a batch with permuted columns
can still produce a formally valid yet scientifically wrong covariance
matrix. Establish the schema once, validate it before updating, and
store the ordered variable names and transformations.

An auditable report includes the model formula and fixed-effect contrast
convention, the independent unit, the preprocessing metric, the block
definitions, the block normalization and the final accumulated count. It
distinguishes the Frobenius norm of an effect from the denominator used
to express its within-effect variance fraction. It also records any
unsupported random effects, incomplete cells, optional backends and
skipped computations. For a real agricultural experiment, uncertainty
and claims about treatment effects depend on the experimental
randomization and model, not on the overlap of points in a descriptive
PCA display. For a sensor network, chronological drift can change the
scientific meaning of a global covariance even when the online
calculation is exact. An expanding state gives a cumulative historical
summary, not automatically an adaptive estimator for a changing
distribution.

### Exercises and solutions

**Exercise 1 (conceptual).** In a balanced two-level water factor, the
fitted main effect explains 8% of total response scatter and PC1
explains 100% of the water-effect scatter. Is the main effect
necessarily dominant?

**Solution.** No. The main-effect matrix has rank at most one because
there is only one contrast between two water levels. Its internal
variance fraction is therefore naturally 100% if nonzero. The amount
relative to the total is 8%, with inferential interpretation requiring
the appropriate design-based evidence.

**Exercise 2 (conceptual).** Two response blocks contain three and six
unit-variance columns. Before block normalization, which contributes
more total scatter?

**Solution.** The six-column block contributes twice as much because the
total squared norm is $`(n-1)p_b`$. Frobenius normalization gives each
nonconstant block unit total scatter, but the mass of a particular
consensus loading depends on the combined covariance structure.

**Exercise 3 (conceptual).** Why does dropping the between-batch
correction in incremental covariance fail for a seasonal sensor stream?

**Solution.** The omitted term is proportional to the outer product of
the mean shift between batches. If the crop grows over time, batches may
have markedly different means. The within-batch scatter alone misses
that systematic variation, even when each batch covariance is calculated
accurately.

**Exercise 4 (computational).** Reverse the rows of only the Ca/Mg
measurement block while leaving their names in the reversed order. How
should the pipeline react?

**Solution.**
`identical(rownames(blocks$NPK),rownames(blocks$CaMg)[nrow(x):1])` is
false for the unique registry IDs. Reject the concatenation or reorder
by an exact verified ID match. Equal row counts are insufficient
evidence of agreement.

**Exercise 5 (computational).** Repeat the stream example with reversed
batch order. Compare the covariance and the eigenvalues, without
requiring identical signed loading vectors.

**Solution.** Initialize a fresh state, loop over the reversed batch
list and compare `state$M2/(state$n-1)` to `cov(x)` using a
scale-appropriate numerical tolerance. The combined covariance should
agree to rounding. For repeated eigenvalues compare the corresponding
projectors. Do not demand bitwise identity from different summation
orders.

## Part IV. Identifiability of effects, block weights, and stream integrity

### Constructing a contrast as a scientific estimand

Consider a fertilizer by irrigation factorial where a treatment
combination is absent because of a failed planting. There are several
scientific questions that might be asked of the remaining plots. The
first is whether the observed combination means differ, without
extrapolating to the missing combination. The second is whether the
average difference between two fertilizer levels is estimable over a
prespecified distribution of irrigation regimes. The third is whether
the effect of fertilizer changes with irrigation. These are not
interchangeable questions, and neither a full factorial analysis nor an
unsupervised component fit automatically recovers the information from
an absent combination. A missing combination can make a contrast
involving the corresponding mean unidentifiable without a model
restriction. The observation that software returned coefficients from a
rank-deficient fit is not evidence that the original question is
estimable.

With model matrix $`D`$ and response matrix $`Y`$, a contrast of the
coefficient matrix $`B`$ is $`c^\top B`$. If there exists a vector $`a`$
such that $`D^\top a=c`$, then $`c^\top B=a^\top DB`$ and is determined
by the fitted response mean under the model. Conversely, if $`c`$ has a
nonzero projection on the null space of $`D`$, there exists a
perturbation of coefficients leaving all observed fitted means unchanged
but changing the contrast. This gives an algebraic criterion for
estimability that is independent of which generalized inverse a
numerical routine uses. A fitted coefficient that was set to zero by a
software convention cannot restore a nonestimable contrast. The current
fixed-effects ASCA implementation checks model rank and rejects
rank-deficient models rather than silently substituting arbitrary
estimates. A simpler, scientifically justified additive model can be
evaluated, but assumes absence of interaction and is not a repair that
preserves the original interaction question.

The balanced G04 factorial can illustrate this distinction. Remove all
rows corresponding to one nitrogen by water combination only in a
temporary copy. The model matrix of the fully crossed factorial now
lacks one independent direction. In the additive model, the remaining
combinations may still connect all factor levels, so the main-effect
parameters can be estimated under that restriction. If the absent
combination reflects a biological failure, predicting its yield from the
additive model may be inappropriate: the absence is not merely a
mathematical inconvenience. The following local recipe examines the
design, without modifying G04 or generating an unobserved treatment
value.

\
`g`` ``<-`` ``get_case``(``"G04"``)`\
`m`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(``g``$``data``, N_level``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``N_level``)``, water``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``water``)``)`\
`D`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~``N_level``*``water``,``m``)`\
`keep`` ``<-`` ``!``(``m``$``N_level``==`[`levels`](https://rdrr.io/r/base/levels.html)`(``m``$``N_level``)``[``1``]`` ``&`` ``m``$``water``==`[`levels`](https://rdrr.io/r/base/levels.html)`(``m``$``water``)``[``1``]``)`\
`m2`` ``<-`` ``m``[``keep``,,drop``=``FALSE``]`\
`D2`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~``N_level``*``water``,``m2``)`\
`Da`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~``N_level``+``water``,``m2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(``full``=`[`c`](https://rdrr.io/r/base/c.html)`(``columns``=`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``D``)``,rank``=`[`qr`](https://rdrr.io/r/base/qr.html)`(``D``)``$``rank``)``,`\
`            missing_cell``=`[`c`](https://rdrr.io/r/base/c.html)`(``columns``=`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``D2``)``,rank``=`[`qr`](https://rdrr.io/r/base/qr.html)`(``D2``)``$``rank``)``,`\
`            additive``=`[`c`](https://rdrr.io/r/base/c.html)`(``columns``=`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``Da``)``,rank``=`[`qr`](https://rdrr.io/r/base/qr.html)`(``Da``)``$``rank``)``)``)`

With a complete balanced design, sum-coded model terms have orthogonal
column spaces, provided the factors and interaction are specified
consistently. After removing rows, this orthogonality is not guaranteed.
Two effect matrices can have positive or negative inner product. If
$`E_1`$ and $`E_2`$ denote such effect matrices, the squared norm of
their sum equals the sum of their squared norms plus
$`2\operatorname{tr}(E_1^\top E_2)`$. A negative cross-product means
that the effects partly cancel in the joint fitted response. Reporting
percentages computed from effect norms as if they partitioned the total
variation would be wrong in that case. A scientifically interpretable
report should give the effect norms and explicitly distinguish them from
hypothesis sums of squares. In pcaLab the fixed-effects ASCA+ interface
provides both types of output; a hypothesis comparison is not obtained
merely by taking the norm of a fitted term’s contribution.

### Sequential and marginal hypotheses in a nonorthogonal design

A sequential sum of squares measures improvement when a term is added to
a specified preceding model. For nested column spaces with projectors
$`P_0`$ and $`P_1`$, the improvement is $`\|(P_1-P_0)Y\|_F^2`$. Since
$`P_1-P_0`$ is an orthogonal projector in the nested case, the
expression also equals the difference between the two residual sums of
squares. When a factor is entered earlier, it may capture shared fitted
variation that would otherwise have been attributed to another term.
Reversing terms does not change the full fitted matrix, but can alter
sequential hypothesis sums of squares. This is not evidence that one
factor biologically changes the effect of the other by being mentioned
first in a formula. It is a mathematical consequence of nonorthogonal
covariates and the choice of reference model.

A reduced-model comparison for a particular term is conditional on other
included terms. Type II and Type III rules define different reduced
models, notably when an interaction is present. In the pcaLab
fixed-effects implementation, Type III uses sum contrasts and tests each
term in the full model against the model with its columns omitted; the
Type II construction excludes higher-order terms containing the tested
term from the comparison. For an interaction, the main-effect contrast
is not equivalent to the simple effect at one irrigation level. A
statement about the average fertilizer effect should specify the
reference levels and weighting, and follow-up simple effects should be
considered if interaction is scientifically important. None of these
definitions resolves the randomization or sampling issue by itself. A
trace-based pseudo-F statistic pools squared variation across the
response coordinates, making its meaning conditional on the response
scaling. If responses are standardized separately for each candidate
comparison, their relative contribution to the statistic changes, and
the tests no longer use the same multivariate metric.

The experimental hierarchy must also govern the null reference. In G05,
irrigation is assigned to whole plots within blocks, whereas cultivar is
assigned to subplots. The subplots sharing a whole plot are not
independent irrigation replicates. An unrestricted shuffle of rows would
destroy the hierarchy. Even a shuffle within blocks that treats all
subplots as interchangeable is not automatically valid for the
whole-plot effect. The ASCA implementation limits permutation inference
to specific fixed-model cases, with an explicit exchangeability
confirmation and approximate reduced-model residual permutation. It does
not offer a general exact test for a split-plot or repeated-measures
model. The mixed random-intercept candidate is descriptive in this
implementation. One should not infer a valid p-value for irrigation or
cultivar merely from a displayed effect score plot. The appropriate
inference may require a separate model or a restricted randomization
procedure matching the actual assignment mechanism. Report which effects
could be tested and which require a different method, rather than
silently dropping an inconvenient term.

### The meaning of consensus weights in a multiblock representation

Suppose plant traits and soil measurements are linked by exact
observation identifiers. A consensus representation of two blocks is
defined by the relative scale of the transformed blocks. If $`Z_1`$ and
$`Z_2`$ are preprocessed matrices and $`a_1,a_2`$ are positive weights,
ordinary PCA of their concatenation has the row Gram matrix

``` math
G=a_1^2 Z_1Z_1^\top+a_2^2 Z_2Z_2^\top.
```

This formula makes the scientific decision explicit: changing a block
weight changes the similarity between observations in the consensus
representation. It also shows why comparing the total loading mass
assigned to blocks is insufficient to identify which block contributes
most to score dispersion. The component score is the sum of block
partial scores. The covariance between the partial scores enters its
variance. Two blocks can provide aligned, redundant information, or
opposing information in the chosen direction. A percentage based on
squared loading coefficients reflects the squared norm of the
corresponding segment of a unit eigenvector, not the fraction of score
variance uniquely explained by that block. The `block_contributions`
field of the current engine uses this coefficient norm definition.

Frobenius block scaling equalizes the sum of squared entries of each
nonzero block. First-singular-value scaling equalizes its largest
singular value. These are different forms of balancing. A block with one
nearly deterministic gradient and a block with several independent
gradients may have the same total sum of squares but very different
maximum singular values. After first-singular-value scaling, the more
multidimensional block can have a larger total squared norm. Thus
equalizing the leading direction is not equivalent to giving each
measurement domain equal total variation. Choosing neither normalization
is legitimate when the block values have been calibrated to a meaningful
shared physical metric. State that metric rather than claiming that an
unscaled concatenation is neutral.

An additional concern is duplication of measurements. If a spectral
wavelength is copied into a second identical column, its squared
contribution to ordinary distance doubles. The underlying physical
information has not doubled. In a Frobenius-normalized block,
duplicating every column of that block leaves its row Gram matrix
unchanged: both numerator and denominator are multiplied by the
duplication factor. Duplicating only one column changes the metric
within the block even after total normalization. Hence block scaling
mitigates whole-block size effects but does not automatically correct
arbitrary within-block redundancy. Carefully chosen summaries,
scientifically defined weights, or sensitivity analysis over feature
sets may be needed for an instrument with dense correlated measurements.

The G07 nutrient example permits an exact numerical demonstration
without asserting that nutrients form separate experimental units.
Construct two illustrative blocks, one with N, P and K and another with
Ca and Mg. Standardize them on common rows. Duplicating the first block
in its entirety gives an identical Frobenius-normalized row kernel.
Duplicating just its first column changes that kernel. This is a metric
check rather than a biological result. Also note that the multiblock
function checks equal numbers of rows but the researcher must explicitly
verify matching row identifiers and order before passing matrices.
Accidental row permutation of only one block can preserve individual
block covariance while destroying their cross-block relationships.

\
`x`` ``<-`` ``get_case``(``"G07"``)``$``x`\
`A`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``x``[``,``1``:``3``]``)``; ``B`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``x``[``,``4``:``5``]``)`\
`G`` ``<-`` ``function``(``z``)`` `[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``z``)``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``z``^``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``G``(``A``)``-``G``(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``A``,``A``)``)``)``)``<``1e-10``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``G``(``A``)``-``G``(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``A``,``A``[``,``1``]``)``)``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`eigen`](https://rdrr.io/r/base/eigen.html)`(``G``(``A``)``+``G``(``B``)``,symmetric``=``TRUE``,only.values``=``TRUE``)``$``values``[``1``:``3``]``)`

### Streaming covariance and the provenance of a changing instrument

The online covariance update has a compact algebraic state but still
depends on data integrity. A soil sensor station may transmit batches
sorted by date; the first file can contain conductivity followed by
temperature, while a later file contains the same two variables in
reverse order. Updating the covariance state by column position would
merge physically different variables. In the current incremental update
implementation, the column count is checked and the first batch
establishes names, but subsequent names are not compared for equality.
The caller should therefore verify each batch against an immutable
variable schema before updating the state. This guard is important even
when both columns have similar numerical ranges, because the resulting
covariance can look perfectly reasonable. A validation routine can
compare the ordered names, units, and instrument calibration metadata,
and reject ambiguous or repeated identifiers. A new schema should start
a new stream or undergo an explicit scientifically documented
conversion.

The state also does not store row IDs, so it cannot detect that a
previously received batch has been delivered again. Duplicate deliveries
change the estimand by assigning additional weight to those
observations. Maintain a ledger outside the state with source
identifiers, batch checksums, row counts, and cumulative counts. Do not
treat a restart as an opportunity to merge the same records twice. An
update should either be committed with its ledger entry or retried from
a known checkpoint. This is particularly relevant to agricultural
monitoring, where communication failures can result in repeated
transmissions after a network outage.

A state aggregating all measurements since the start of a season
estimates a historical covariance across that entire period. It does not
automatically implement a moving window or exponential forgetting. If
the sensor response drifts after maintenance, the between-batch
correction in the covariance formula will include the shift of batch
means. That shift is a legitimate contribution to the global covariance
but may be undesirable for a current-calibration target. Compare the
covariances before and after a documented recalibration in a common
reference geometry, or construct separate states for scientifically
defined periods. In the latter case align the representations if their
subspaces are comparable. Independently fitted signs and orientations
can differ even in the absence of meaningful drift.

The computational advantage of storing only sums, means and
cross-products is strongest for a large number of rows and a moderate
number of variables. The covariance state contains matrices with
dimensions proportional to the square of the variable count. It is
therefore not a memory-free solution for extremely high-dimensional
spectral measurements. Storing a full covariance matrix for ten thousand
variables requires about 800 million bytes for one double-precision
matrix alone; the actual state contains more than one matrix, and an
eigenanalysis may require additional working memory. This arithmetic
estimate is not an observed memory benchmark. A low-rank sketch or
randomized SVD may be more appropriate in such circumstances, but it is
a different estimator with different approximation error. Finally, the
stored incremental fit has no historical row scores. A score plot of the
accumulated observations requires replay of the archived data through
the frozen final geometry. If data retention is prohibited, report only
summaries that can be derived from the state rather than reconstructing
fictitious individual points. The scientific record must make clear
which data can be replayed and which results are irrecoverable.

When using the accumulated state as a calibration reference for
subsequent batches, record the exact stopping date and do not update the
reference during the evaluation period unless adaptive calibration is
explicitly the object of study. The resulting prospective scores answer
a different question from scores retrospectively computed after the new
batches have entered the covariance estimate.

In the independent complementary calculations for G04, the complete
cell-means design has rank six, the design with one absent cell has rank
five, and the additive design on the remaining cells has rank four. The
G07 whole-block duplication identity agrees to numerical rounding, while
duplicating one column changes the normalized kernel by a maximum
absolute entry difference of approximately 0.01145. These values are
illustrative reference calculations, not estimates of agricultural
treatment effects.

## References

Camacho, José, Jokin Ezenarro, Daniel Schorn-García, and Johan A.
Westerhuis. 2026. “From Design of Experiments to Analysis of Variance of
Multivariate Data: A Tutorial Review on ANOVA Simultaneous Component
Analysis.” *Journal of Chemometrics* 40 (6): e70151.
<https://doi.org/10.1002/cem.70151>.

Chan, Tony F., Gene H. Golub, and Randall J. LeVeque. 1983. “Algorithms
for Computing the Sample Variance: Analysis and Recommendations.” *The
American Statistician* 37 (3): 242–47.
<https://www.jstor.org/stable/2683386>.
