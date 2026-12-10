# Model-adjusted means and incomplete blocks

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

![Model-adjusted profiles: scientific teaching infographic, diagram and
interpretation guide.](figures09D/pcaLab_15.svg)

Model-adjusted profiles: scientific teaching infographic, diagram and
interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

When a treatment is absent from a particular block, observed treatment
means may compare different mixtures of environmental conditions.
Model-adjusted profiles aim to summarize predictions under a specified
marginal reference grid. The model is fitted for each response, and
predictions are assembled into a matrix for PCA. An additive fixed-block
model and a random-block model are not interchangeable without
scientific justification.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on model-adjusted means and incomplete blocks;
the integrated workflow is in `v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Model-adjusted profiles (03C candidate)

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

### A small verification: Connected incomplete additive trial

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``LETTERS``[``1``:``3``]``)``, block``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``4``)``)`\
`m``$``y`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``5``)``[``m``$``trt``]`` ``+`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``1``,``0``,``1``,``2``)``[``m``$``block``]`\
`m`` ``<-`` ``m``[``-``1``, ``]`\
`fit`` ``<-`` `[`lm`](https://rdrr.io/r/stats/lm.html)`(``y`` ``~`` ``trt`` ``+`` ``block``, data``=``m``)`\
`new`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``m``$``trt``)``,block``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``m``$``block``)``)`\
[`tapply`](https://rdrr.io/r/base/tapply.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``fit``,newdata``=``new``)``,``new``$``trt``,``mean``)`\
[`tapply`](https://rdrr.io/r/base/tapply.html)`(``m``$``y``,``m``$``trt``,``mean``)`

### Applied agronomy exercise

Start with a connected complete block experiment. Under an additive
model and equal marginal weights, raw and adjusted treatment means
should agree numerically. Remove a single cell and compare the profiles
again. Examine the model warnings, estimability and reference grid
before considering the resulting score plot.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Nonestimable profiles must not be silently imputed. Model uncertainty is
distinct from the variation among fitted profiles. A PCA of adjusted
means does not provide a test of treatment effects. Inspect
response-level models before interpreting the multivariate
representation.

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

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_adjusted_means()`

Fits separate Gaussian response models with lm or lmer (REML) and
estimates marginal profiles using emmeans. Only observed treatment/time
cells are returned.

\
[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``data``, ``design``, ``formula``, random ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``)``,`\
`  marginal_weights ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"equal"``, ``"proportional"``)``, at ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``)`

- **data:** Complete pca_data contract.

- **design:** Compatible pca_design contract.

- **formula:** Explicit one-sided fixed formula containing declared
  fixed factors and treatment/time columns. Plain metadata terms and
  interactions only.

- **random:** Declared grouping columns for random intercepts.

- **marginal_weights:** Equal or proportional factor weights in the
  reference grid.

- **at:** Named list of scalar numeric covariate reference values within
  observed ranges; other numeric covariates default to their overall
  means.

**Returns:** A pca_adjustment list with adjusted data contract, observed
cell membership, source contracts, settings, marginal estimates,
standard errors, diagnostics and backend versions. No fitted model
environments are stored.

Requires optional emmeans, and lme4 for random intercept models.
Treatment and time are categorical; declared block must be modeled.
Repeated occasions require a unit intercept; split plots require a
whole-plot intercept. Multiple rows per unit/occasion, deficient fixed
rank, singular or nonconverged models, model warnings and nonestimable
means are rejected. Random intercepts are not a general temporal
covariance model. The same explicit model structure is used for all
responses. No missing rows are discarded. Adjusted means precede PCA
transformations. Model-based marginal SEs are not PCA uncertainty or
simultaneous inference. The reference grid can involve unobserved
nuisance-factor combinations; inspect design and model assumptions.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)`\
`  ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``, metadata``=``m``)`\
`  `[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``, ``~``trt``)``$``data``$``data`\
`  ``m``$``cov`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``50``,``3``)`\
`  ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``d``$``data``, metadata``=``m``)`\
`  `[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``,``~``trt``+``cov``,at``=`[`list`](https://rdrr.io/r/base/list.html)`(``cov``=``25``)``)``$``means`\
`  ``m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=``LETTERS``[``1``:``3``]``, block``=``1``:``4``)``; ``m`` ``<-`` ``m``[``-``1``,``]`\
`  ``m``$``observation_id`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"p"``,`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``)`\
`  ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``^``2``,z``=`[`sin`](https://rdrr.io/r/base/Trig.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``)``)``,`\
`                observation_id``=``m``$``observation_id``,metadata``=``m``)`\
`  `[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,``"block"``,``"RCBD"``)``,``~``trt``+``block``)``$``data``$``data`\
`}`

#### `pca_experiment()`

Centered classical PCA of individual observations or observed
treatment/time cell profiles, with equal weight for each fitted row.
Adjusted means require an explicit model; does not test factor effects.
Row-wise inference and resampling are disabled.

\
[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``data``, ``design``, level ``=`` ``"individual"``, method ``=`` ``"classical"``,`\
`  center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``NULL``,`\
`  transform ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"none"``, ``"log1p"``, ``"sqrt"``)``, weights ``=`` ``NULL``,`\
`  unit_policy ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"error"``, ``"equal_units"``, ``"equal_rows"``)``,`\
`  formula ``=`` ``NULL``, random ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``)``,`\
`  marginal_weights ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"equal"``, ``"proportional"``)``, at ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``)`

- **data:** Validated pca_data contract with complete, nonconstant
  variables.

- **design:** Compatible pca_design contract.

- **level:** “individual”, “means”, “weighted_means” or
  “adjusted_means”.

- **method:** Only “classical” is currently implemented.

- **center:** Must be TRUE.

- **scale:** Scaling method accepted by pca_preprocess; defaults to unit
  variance.

- **ncomp:** Optional positive integer not exceeding the structural rank
  limit.

- **transform:** Element-wise transformation accepted by pca_fit,
  applied after aggregation.

- **weights:** Within-cell weights for weighted_means; see
  pca_aggregate.

- **formula, random, marginal_weights, at:** Model settings for
  adjusted_means; see pca_adjusted_means.

- **unit_policy:** Handling of multiple rows in a unit and cell; see
  pca_aggregate.

**Returns:** A pca_fit object.

Mean profiles are calculated on the original scale before
transformations. All treatment factors and any declared time define
cells. No absent cells are imputed. The original data, design, and
membership are kept in fit$`extra`$aggregation. Weighting observations
within cells is not weighted PCA across cells. Adjusted means are stored
separately in fit$`extra`$adjustment; all fitted profiles receive equal
PCA weight.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` ``m``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``, ncomp ``=`` ``2``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)``)`\
\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``, block ``=`` ``1``:``3``)`\
`m``$``observation_id`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"plot"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``)`\
`X`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``yield ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``, height ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``3``, ``5``, ``4``, ``6``, ``2``, ``8``, ``7``, ``9``, ``1``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X``, observation_id ``=`` ``m``$``observation_id``, metadata ``=`` ``m``)`\
[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``[``9``:``1``, ``]``, ``"trt"``, ``"block"``, ``"RCBD"``)``)`\
\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` ``letters``[``1``:``6``]``, trt ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, each ``=`` ``3``)``,`\
`                plot ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``, each ``=`` ``3``)``, day ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``2``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y ``=`` ``1``:``6``, z ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``4``, ``3``, ``6``, ``5``, ``8``)``)``,`\
`              observation_id ``=`` ``m``$``observation_id``, metadata ``=`` ``m``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``, unit ``=`` ``"plot"``, time ``=`` ``"day"``,`\
`                                 design ``=`` ``"repeated"``)``)`\
`f``$``extra``$``experiment``$``n_units`\
\
`# Arithmetic treatment means; compare to individual geometry separately.`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` ``m``)`\
[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``, level ``=`` ``"means"``)`\
\
`# Explicit within-cell weights.`\
`w`` ``<-`` ``stats``::`[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``iris``)``)``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``)`\
[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``, level ``=`` ``"weighted_means"``, weights ``=`` ``w``)`\
\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``, level ``=`` ``"adjusted_means"``,`\
`                 formula ``=`` ``~`` ``trt``)`\
`}`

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

## Part I. A profile is an estimand, not simply a vector of means

### Why an incomplete field layout changes the comparison

Consider an experiment with several treatments observed in different
blocks of a field. Blocks can represent variation in soil fertility,
topography, drainage, sampling logistics or a deliberately chosen
stratification of the experimental area. If each treatment is observed
exactly once in every block and an additive fixed-block model is
appropriate, ordinary treatment averages compare the same distribution
of block conditions. After loss of plots, the ordinary mean of treatment
A may represent a different mix of blocks from the mean of treatment B.
Even when the treatments are properly randomized, the observed summaries
no longer necessarily correspond to the same marginal reference grid. A
model-adjusted profile is a vector of predictions standardized to a
declared set of conditions, not a weighted version of the available
observations chosen to improve an ordination.

This chapter addresses the `adjusted_means` level of
[`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)
and its underlying
[`pca_adjusted_means()`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)
function. The current interface fits a separate Gaussian linear model
for each active response, using a specified fixed-effects formula and
optional random intercept groups, then calculates marginal means with
`emmeans`. It constructs profiles for observed treatment/time cells on
the original response scale. The subsequent PCA is descriptive, centered
and classical. It is not a joint multivariate mixed-effects model and
does not automatically supply uncertainty intervals for eigenvalues,
loadings, scores or clustering. The standard error reported for a
marginal mean is a model-based measure of uncertainty of that response
estimate; it cannot simply be attached as a confidence interval to a
nonlinear function of all estimates in PCA.

An adjusted profile can be useful if the research objective is to
compare treatments at a common block distribution or covariate
reference. Its validity requires an appropriate model, estimable
predictions and a scientifically meaningful reference grid. If an
additive model is misspecified, adjustment can remove or misattribute
variation in misleading ways. For example, if a cultivar responds
differently to irrigation in distinct soil environments, a common
additive block correction may not represent the intended comparison. A
profile adjusted to an average covariate value may describe a
hypothetical condition that is rare in some treatments. A scientifically
defensible analysis should inspect the support and precision of these
predictions, not merely the clarity of the resulting score plot.

### A fixed additive model for several responses

Write the response vector for treatment $`t`$ in block $`b`$ as
$`y_{tb}=\mu+\tau_t+\beta_b+e_{tb}`$, with each coefficient a
$`p`$-dimensional vector. This representation can use treatment and
block contrasts or an equivalent identifiable parameterization. Let
$`H`$ be the $`n\times q`$ fixed model matrix for the observed rows.
Collect the regression coefficients in $`B\in\mathbb R^{q\times p}`$ and
responses in $`Y`$. Under ordinary least squares with full column rank,

``` math
\widehat B=(H^\top H)^{-1}H^\top Y.
```

This formula is useful for a derivation, but a numerical implementation
should use QR or SVD rather than explicitly invert a potentially
ill-conditioned cross-product matrix. Each column of $`\widehat B`$ is
the least-squares solution for one response. When all responses share
the same complete design and ordinary least-squares model, the
columnwise fits can be represented compactly by this matrix expression.
This does not imply that residual correlations across traits have been
modeled for simultaneous inference. The fitted values are
$`\widehat Y=H\widehat B`$ and the residual matrix is
$`E=Y-\widehat Y`$. The usual projection identities include
$`H^\top E=0`$, provided the same Euclidean least-squares metric is
used.

For a reference grid with treatment $`t`$ and all $`B_0`$ block levels,
let $`h(t,b)^\top`$ be the model row for treatment $`t`$ in block $`b`$.
An equally weighted marginal design row is

``` math
l_t^\top=\frac{1}{B_0}\sum_{b=1}^{B_0}h(t,b)^\top.
```

Then the adjusted profile is $`\widehat m_t=l_t^\top\widehat B`$. Stack
the rows $`l_t^\top`$ in a matrix $`L`$ to obtain
$`\widehat M=L\widehat B`$. The marginal row must be constructed under
the same model coding and factor levels as $`H`$. Contrasts of adjusted
profiles can be written as $`c^\top L\widehat B`$, where $`c`$ defines a
comparison among treatment levels. This representation makes the
estimand explicit: the target is a model prediction averaged over a
stated reference distribution, not the unweighted empirical mean of the
observed rows of each treatment.

Under an additive model, averaging blocks with equal weights adds the
same average block contribution to every treatment. With a common
alternative set of block weights, the difference from equal weights is
another common shift across treatments. If the same weights apply to
every treatment and no interaction is included, centered profile
contrasts are unchanged by this common shift. However, in an interaction
model or with different target covariate values across treatments, the
change can alter the contrasts and therefore the geometry. Even for an
additive model, a nonlinear transformation after the original-scale
shift can change the centered geometry. This is why the reference grid
and the subsequent preprocessing must both be documented.

### Derivation of the balanced identity

Suppose every treatment is observed once in every block. Use sum-to-zero
constraints $`\sum_t\tau_t=0`$ and $`\sum_b\beta_b=0`$. In the balanced
additive design, the fitted treatment coefficients are determined by the
observed treatment means relative to the grand mean. The fitted
intercept is the grand mean, and the fitted block coefficients are block
means relative to the grand mean. To verify this, write the residual for
each cell as
$`e_{tb}=y_{tb}-\widehat\mu-\widehat\tau_t-\widehat\beta_b`$. The row
and column sums of the residual matrix vanish under the ordinary
least-squares normal equations. Since every treatment has the same block
support, the treatment-specific row mean of fitted values is
$`\widehat\mu+\widehat\tau_t+B_0^{-1}\sum_b\widehat\beta_b=\widehat\mu+\widehat\tau_t`$,
equal to the observed treatment mean.

Therefore the ordinary observed mean and the equal-block adjusted mean
coincide in this specific setting. The equality is not a property of
arbitrary randomized block experiments, weighted means, missing data,
nonlinear models or treatment-by-block interactions. It is a consequence
of balanced incidence and the chosen additive model. In a complete
balanced design with a common block distribution, the ordinary mean is
an exact comparator for the adjusted profile; it is a useful positive
test of the implementation. In an incomplete design the normal equations
do not imply that the empirical mean for each treatment samples the same
average block contribution. The adjusted profile estimates the
common-grid prediction instead.

## Part II. Estimability and the geometry of the design

A fixed model can include all treatment labels and all block labels yet
still fail to identify the desired contrasts. The key issue is the
column space of the design matrix, not simply the number of observed
records. If $`H`$ is rank deficient, there is a nonzero vector $`a`$
with $`Ha=0`$. Coefficient vectors $`b`$ and $`b+a`$ produce the same
fitted observations. A linear functional $`l^\top b`$ is identifiable
from the observed design only if $`l^\top a=0`$ for every such null
direction. Equivalently $`l`$ belongs to the row space of $`H`$. This is
the formal criterion for estimability in a linear model. A generalized
inverse produces one coefficient solution, but the prediction of a
nonestimable function depends on the arbitrary choice of solution;
numerical output is not evidence of identification.

The current adjusted-profile interface intentionally takes a
conservative route: it rejects a rank-deficient fixed model or a model
without residual degrees of freedom, rather than attempting to identify
a subset of estimable functions under arbitrary aliasing. That choice
avoids returning profiles that appear comparable despite unresolved
confounding. A separate specialist linear-model analysis can sometimes
estimate within-component contrasts in a rank-deficient design, but this
is not equivalent to constructing a single common-reference profile
table across disconnected treatment sets. The distinction should be
stated when explaining an error from the package. It is not a demand
that the researcher drop an arbitrary factor to obtain a result.

### A graph interpretation of incomplete blocks

Represent the design by a bipartite graph. One set of vertices
represents treatments, another represents blocks, and an edge indicates
an observed treatment/block cell. For the additive model with treatment
and block effects, connectivity of the graph ensures that treatment
differences can be related through paths of shared blocks under the
model assumptions. A missing edge does not necessarily disconnect the
graph. For example, if treatment T1 is absent from block B1 but both are
connected through other observed treatment/block combinations, a chain
of comparisons can relate the levels. If the graph splits into two
disjoint components, shifting all treatment effects in one component by
a constant and subtracting the same constant from its block effects
leaves all fitted observations unchanged. Cross-component contrasts are
therefore not identified.

With $`T`$ treatment vertices, $`B`$ block vertices and $`c`$ connected
components, the rank of the full additive incidence matrix with one
indicator per vertex is $`T+B-c`$, assuming each retained vertex occurs
in at least one observed edge. A conventional
intercept-plus-reference-contrast model has $`T+B-1`$ columns. It is
full rank when $`c=1`$ and loses $`c-1`$ ranks when the graph
disconnects. To understand the rank formula, consider a null vector
assigning a coefficient to every treatment and every block. On each
observed edge, their sum must vanish. Along a connected component all
treatment coefficients must share one value and all block coefficients
its negative. Each component therefore contributes one independent null
vector to the full incidence representation. Reference coding removes
the single global alias but cannot eliminate additional independent
disconnected-component aliases.

This graph argument is specific to the additive treatment-block model.
It does not guarantee full rank for a model with interactions,
covariates perfectly confounded with treatment or additional fixed
factors. A design matrix can also be nearly rank deficient rather than
exactly deficient. Small singular values indicate directions with little
numerical information. In that case the model may be formally estimable
but predictions can be very imprecise and sensitive to small changes.
Report rank, residual degrees of freedom, relevant singular values and
the support of the reference grid, rather than only the existence of a
fitted model.

### Precision of the adjusted means

Under a fixed homoscedastic Gaussian linear model for response $`j`$,
suppose the error variance is $`\sigma_j^2`$. The covariance of the
coefficient estimator is $`\sigma_j^2(H^\top H)^{-1}`$, and the
covariance matrix of the adjusted response profiles is

``` math
\operatorname{Cov}(\widehat M_{\cdot j})=\sigma_j^2 L(H^\top H)^{-1}L^\top.
```

An individual model standard error is the square root of the
corresponding diagonal element, using the estimated residual variance
$`s_j^2=\|E_{\cdot j}\|^2/(n-q)`$ in the full-rank ordinary
least-squares case. The off-diagonal elements matter when comparing
treatments: the two estimates share the fitted nuisance effects. A
contrast’s variance is not in general the sum of two marginal variances.
For a contrast $`c`$ it is $`s_j^2 c^\top L(H^\top H)^{-1}L^\top c`$.
This is another reason why a pointwise marginal standard error cannot be
used as an axis-aligned error bar for a PCA score without further
analysis.

If errors across responses are correlated and the row errors are
independent with common covariance $`\Sigma`$, the covariance of
$`\operatorname{vec}(\widehat M)`$ is
$`\Sigma\otimes L(H^\top H)^{-1}L^\top`$ under column-wise
vectorization. That expression is a theoretical joint covariance under a
simple shared design model; it is not a claim that the package returns
this full covariance object. Separate per-response marginal standard
errors do not convey all joint uncertainty. PCA of $`\widehat M`$
includes estimated centering, scaling and directions. Even if the
covariance of the mean estimates were known, the uncertainty of a
component loading or a projected score would require propagation through
these operations, with special care near tied eigenvalues. Design-aware
resampling from the original unit level and refitting the adjusted model
is one possible procedure; its validity must be assessed separately.

## Part III. Three contrasting cases and independent calculations

The numerical examples use G02 and G03, synthetic datasets inherited
from the 09A benchmark through the R01 registry. The responses V1 to V4
are generic unitless quantities. All tabulated model results below come
from independent least-squares calculations, not executed pcaLab or
emmeans output. The R recipes use the documented interface and must be
run in a local R session with optional `emmeans` installed. Sign
conventions and floating-point rounding may differ; compare
scientifically defined quantities and tolerances rather than exact
printed strings.

### Case A. Complete balanced blocks and an exact positive control

G02 contains 30 rows, five treatments and six blocks. Fit the additive
fixed model with a treatment factor and a block factor, using the same
observed data for all four response columns. The design has ten fixed
columns under intercept and reference coding, and 20 residual degrees of
freedom. Calculate the equally weighted marginal profiles over the six
blocks. The independent reference gives a maximum absolute difference of
approximately $`9.77\times10^{-15}`$ between these estimates and the
arithmetic treatment means. This is a floating-point residual compatible
with the exact balanced identity derived above. It is not evidence that
an adjusted model is unnecessary for all experiments; it is a positive
control for this particular design and model.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``, quietly``=``TRUE``)``)`` ``{`\
` ``z`` ``<-`` ``get_case``(``"G02"``)``; ``cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
` ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,`\
`               metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
` ``g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
` ``a`` ``<-`` `[`pca_aggregate`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)`(``d``,``g``)`\
` ``m`` ``<-`` `[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``d``,``g``,formula``=``~``trt``+``block``,marginal_weights``=``"equal"``)`\
` ``ix`` ``<-`` `[`match`](https://rdrr.io/r/base/match.html)`(``a``$``groups``$``trt``,``m``$``groups``$``trt``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``!`[`anyNA`](https://rdrr.io/r/base/NA.html)`(``ix``)``, `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``data``$``data``-``m``$``data``$``data``[``ix``,``]``)``)``<``1e-8``)`\
` ``f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,level``=``"adjusted_means"``,formula``=``~``trt``+``block``,ncomp``=``2``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)``)`\
`}`

The formula is one-sided and contains the declared treatment and block.
The adjusted means interface converts declared treatment, time, block
and fixed factor columns into categorical factors. A column that looks
numeric in the raw data is not necessarily a quantitative predictor
after it has been declared a treatment factor. The adjusted model is
estimated on the original response scale. If a different transform is
passed to the experimental PCA call, that transformation is applied to
the adjusted profiles afterward rather than automatically changing the
model’s response distribution. A researcher who needs log-scale models
or non-Gaussian response distributions should fit and validate the
appropriate statistical models separately; this interface is not a
universal generalized mixed-model procedure.

The positive control compares values by treatment labels, not by
generated group ID. This is necessary because an aggregation or adjusted
table can inherit a particular order of encountered cells. For robust
local verification, also permute the source observations and their
metadata consistently, refit the model and match predictions by the
treatment label. The numerical estimates should agree under this
unchanged fixed model. The subsequent PCA may differ in signs and, for
tied eigenvalues, rotations. These representational differences should
not be confused with a failure of the adjusted profiles. The mean and
adjusted matrices can be compared before PCA, which is a stronger and
simpler validation target.

### Case B. Connected incomplete block design

G03 removes five rows from G02. The additive design matrix retains rank
ten for ten columns, leaving 15 residual degrees of freedom. The
observed profiles average different subsets of the six blocks; the
adjusted profiles predict each treatment over the same equal-weight
block grid. The maximum absolute adjustment across all
treatment-response combinations is approximately 0.39963 generic units.
This magnitude is not an estimated bias relative to a known true
agronomic effect. It is the difference between two estimators of
different finite-sample summaries under the declared model.

|     |       V1 |       V2 |       V3 |       V4 |
|:----|---------:|---------:|---------:|---------:|
| T1  | 11.83587 |  5.13554 |  7.72486 | 10.64082 |
| T2  |  7.23988 |  6.72289 | 11.94506 | 10.85267 |
| T3  |  9.17087 | 10.72069 |  9.83360 | 10.70197 |
| T4  |  7.58643 |  5.07055 | 12.69781 | 11.09896 |
| T5  | 11.52815 | 10.31798 |  7.76767 |  8.26141 |

![Observed and adjusted profiles. G03: V1 estimates for the same five
treatment labels. Independent Python reference, not an executed pcaLab
result.](figuresR05/v15_02.svg)

Observed and adjusted profiles. G03: V1 estimates for the same five
treatment labels. Independent Python reference, not an executed pcaLab
result.

The table contains the independent marginal predictions. The figure uses
V1 to display the observed means and adjusted predictions, with one
model standard error shown for each adjusted value. These are not 95%
confidence intervals and they are not uncertainty regions for the PCA.
The maximum V1 standard error is approximately 0.11373 under the
independent homoscedastic fixed model. Inspection of the full table is
more informative than a single summary because both the correction and
precision depend on response and treatment support.

|     |      V1 |      V2 |      V3 |      V4 |
|:----|--------:|--------:|--------:|--------:|
| T1  | 0.11373 | 0.09436 | 0.13232 | 0.12072 |
| T2  | 0.11373 | 0.09436 | 0.13232 | 0.12072 |
| T3  | 0.11373 | 0.09436 | 0.13232 | 0.12072 |
| T4  | 0.11373 | 0.09436 | 0.13232 | 0.12072 |
| T5  | 0.11373 | 0.09436 | 0.13232 | 0.12072 |

|     |       V1 |       V2 |       V3 |       V4 |
|:----|---------:|---------:|---------:|---------:|
| T1  | -0.12148 | -0.36014 | -0.20894 | -0.06950 |
| T2  |  0.04146 |  0.38111 | -0.04807 |  0.00179 |
| T3  | -0.35208 |  0.39963 |  0.23175 |  0.01473 |
| T4  |  0.37110 |  0.07963 |  0.25848 |  0.06768 |
| T5  |  0.16139 | -0.12530 | -0.29193 |  0.32997 |

![Adjustment matrix. G03: equal-block marginal predictions minus
observed means. Independent Python reference, not an executed pcaLab
result.](figuresR05/v15_03.svg)

Adjustment matrix. G03: equal-block marginal predictions minus observed
means. Independent Python reference, not an executed pcaLab result.

Notice that the adjustment may differ in sign and size across responses
for the same treatment. This is expected because the four response
variables have different fitted block coefficients. A global scalar
correction to the treatment’s entire response vector would generally not
reproduce the separate-model adjustment. The PCA then summarizes the
covariance structure of the adjusted vectors. If a treatment’s
correction changes substantially when one block is omitted, examine
whether this reflects weak information, a large block effect or model
inadequacy. A leave-one-block sensitivity exercise can be informative,
but the reduced model must remain estimable and the changed target grid
must be stated; dropping a block changes both the sample and potentially
the marginal target.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``, quietly``=``TRUE``)``)`` ``{`\
` ``z`` ``<-`` ``get_case``(``"G03"``)``; ``cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
` ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,`\
`               metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
` ``g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
` ``H`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~`[`factor`](https://rdrr.io/r/base/factor.html)`(``trt``)``+`[`factor`](https://rdrr.io/r/base/factor.html)`(``block``)``,data``=``z``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(``H``)``$``rank``==`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``H``)``, `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``H``)``-`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``H``)``==``15L``)`\
` ``m`` ``<-`` `[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``d``,``g``,``~``trt``+``block``,marginal_weights``=``"equal"``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``m``$``means``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``m``$``diagnostics``)`\
` ``f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,level``=``"adjusted_means"``,formula``=``~``trt``+``block``,ncomp``=``2``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)``)`\
`}`

![Residual versus fitted for V1. G03: independent ordinary least
squares, one response; diagnostic, not an exclusion rule. Independent
Python reference, not an executed pcaLab result.](figuresR05/v15_05.svg)

Residual versus fitted for V1. G03: independent ordinary least squares,
one response; diagnostic, not an exclusion rule. Independent Python
reference, not an executed pcaLab result.

The independent residual-versus-fitted plot concerns V1 under ordinary
least squares. It is a preliminary diagnostic, not a complete test of
the Gaussian model. Inspect residual spread across fitted values and
treatments, influential observations, block patterns and any measurement
limitations. Repeat the diagnostic for all active responses because the
separate models can behave differently. A plot with an unusual residual
is a reason to investigate provenance and model structure; it does not
authorize deletion. A residual association among responses may be
important for joint uncertainty even when the separate mean models are
adequate. In a real experiment, consider whether the model captures the
physical sources of dependence and whether unobserved cells can
reasonably be predicted from its additive structure.

### Case C. Intentionally disconnected design

Construct a teaching subset of G02 that keeps T1 and T2 only in B1 to
B3, and T3, T4 and T5 only in B4 to B6. There are 15 observed rows and
every treatment and block label remains. However, the two sets of
treatment and block vertices are disconnected. The
intercept-plus-contrast model has ten columns and rank nine. This single
lost rank corresponds to an arbitrary shift between the two connected
components. The source G02 is not changed; this subset exists only as a
negative control for estimability.

![Disconnected teaching variant. Subset of G02 retaining every level but
no path across the two components. Independent Python reference, not an
executed pcaLab result.](figuresR05/v15_01.svg)

Disconnected teaching variant. Subset of G02 retaining every level but
no path across the two components. Independent Python reference, not an
executed pcaLab result.

![Design matrix singular values. G03 and disconnected variant:
estimability before PCA. Independent Python reference, not an executed
pcaLab result.](figuresR05/v15_04.svg)

Design matrix singular values. G03 and disconnected variant:
estimability before PCA. Independent Python reference, not an executed
pcaLab result.

The singular-value plot compares the full-rank incomplete G03 model and
the disconnected variant. The smallest singular value of the latter is
numerically close to zero. Do not use the arbitrary magnitude of the
plotted minimum as a universal numerical threshold. Rank depends on the
tolerance and scale of the design matrix, and a numerical QR rank should
be interpreted alongside the known incidence pattern. Here the graph
gives an exact structural explanation. A pseudoinverse can produce a
vector of coefficients, but the treatment difference across the two
components remains unidentified under the additive model. Creating
adjusted profiles for all five treatments from that arbitrary solution
would misrepresent the scientific comparison.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G02"``)`\
`z`` ``<-`` ``z``[``(``z``$``trt`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"T1"``,``"T2"``)`` ``&`` ``z``$``block`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"B1"``,``"B2"``,``"B3"``)``)`` ``|`\
`       ``(``z``$``trt`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"T3"``,``"T4"``,``"T5"``)`` ``&`` ``z``$``block`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"B4"``,``"B5"``,``"B6"``)``)``,``]`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
`H`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~`[`factor`](https://rdrr.io/r/base/factor.html)`(``trt``)``+`[`factor`](https://rdrr.io/r/base/factor.html)`(``block``)``,data``=``z``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(``H``)``$``rank``<`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``H``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,`\
`              metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``,quietly``=``TRUE``)``)`` ``{`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(`[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``d``,``g``,``~``trt``+``block``)``,silent``=``TRUE``)``,``"try-error"``)``)`\
`}`

A treatment comparison restricted to one connected component can be
estimable even though a global comparison is not. A separate analysis
would need to define which component, which contrasts and which
reference distribution are relevant. It is not scientifically justified
to remove the block term solely to make the full model rank acceptable:
the observed treatment differences would then confound the differences
between disjoint block sets. A different experiment, a bridge treatment
observed in both components, or independent information supporting
additional assumptions could make the global comparison meaningful. The
appropriate conclusion from the negative control is a limitation of the
design and model, not a demand for a more sophisticated matrix inverse.

## Part IV. Model choices, reference grids and uncertainty

### Fixed blocks, random intercepts and covariate adjustment

The current implementation permits an explicit one-sided fixed-effects
formula with plain metadata terms, main effects and interactions, and
optional declared random intercept groups. It rejects rank-deficient
fixed models, nonestimable marginal predictions, singular fits and model
warnings. Random intercept groups require `lme4` and use REML in the
underlying linear mixed models. A split-plot design requires the whole
plot among the random intercept groups in this interface. Repeated
occasions require a unit random intercept. These constraints make
certain dependencies visible but do not imply that random intercepts
adequately model every repeated or hierarchical experiment. In
particular, no general AR(1), continuous-time, heterogeneous residual or
multivariate covariance model is inferred automatically. If a scientific
question requires one, use a suitable external model and validate the
derived profile workflow separately.

For a continuous baseline covariate not declared categorical, `at` can
specify a reference value within the observed overall range. In the
absence of a specified value, the current implementation uses its
observed overall mean. This does not prove common support within each
treatment. For example, if all low nitrogen plots have baseline soil
nitrogen between 10 and 20 while all high nitrogen plots have values
between 30 and 40, evaluating both at 25 lies inside the overall range
but outside each treatment’s observed range. A model prediction there
relies on extrapolation. Check the overlap of covariates by treatment,
not just the global minimum and maximum. An interaction between
treatment and covariate can make the treatment contrast vary with the
reference value. Report the value, its justification and a sensitivity
analysis over plausible shared support.

An equal reference weighting averages the represented nuisance factor
levels equally. Proportional weighting uses the distribution defined by
the marginal means backend. The scientific target determines which is
meaningful. Equal blocks might represent a balanced hypothetical set of
observed environments; proportional weights may represent an observed
distribution of nuisance categories. Neither is automatically a
probability sample of the target region. When multiple nuisance factors
interact, the reference grid can contain combinations with limited or no
observations, and model predictions rely on the assumed structure. The
package restricts output to observed treatment/time cells, but that
restriction does not eliminate every extrapolation in nuisance
covariates. Examine the model and grid explicitly.

### The uncertainty of a profile-based PCA

An adjusted mean table is a derived object with correlated entries. The
PCA of that table is useful for describing the pattern of estimated
profiles. It should not be presented as though the profiles were
observed without error. A standard error for a single response and
treatment does not establish the joint uncertainty of the PCA geometry.
One possible resampling workflow is to sample original experimental
units according to a scientifically justified plan, reconstruct the
design, refit the separate adjustment models, rebuild the reference-grid
profile matrix, repeat the PCA and align axes or subspaces. In an
incomplete block design, some resamples can be disconnected, singular or
missing entire cells. These must be recorded as failures rather than
silently replaced by a different model. If a bootstrap plan samples
blocks as exchangeable population units, the resulting target differs
from inference conditional on the fixed observed block layout.

The bootstrap chapters develop conditional eligibility and interval
denominators. An important distinction here is that even a valid
marginal mean model in the original sample does not guarantee a valid
model in each bootstrap replicate. Report how many attempted samples
yielded a complete set of estimable profiles, how many yielded a
successful PCA, and how many had eligible aligned components. If the set
of available treatments differs among replicates, the geometries may not
be comparable without a defined policy. A high fraction of successful
fits does not prove interval calibration, and a low fraction signals
fragility of the selected procedure. The purpose of the bootstrap is to
investigate uncertainty under a stated sampling model, not to
manufacture a seemingly definitive plot.

## Part V. Five worked exercises

**Exercise 1.** In a complete balanced experiment with five treatments
and six blocks, how many model parameters does the additive
intercept-plus-contrast model contain and how many residual degrees of
freedom remain? Explain why the ordinary and equal-block adjusted
treatment means agree.

**Solution.** There is one intercept, four treatment contrasts and five
block contrasts, giving ten parameters. Thirty observations leave 20
residual degrees of freedom under full rank. Every treatment appears in
the same six blocks, and the additive model’s normal equations make the
residual sums by treatment and block vanish. Averaging the fitted values
over the same equally weighted block distribution therefore gives the
observed arithmetic treatment mean. This statement depends on the
complete balanced additive design and equal reference weights. It is not
valid for arbitrary interactions, unequal sampling weights or missing
cells.

**Exercise 2.** For a bipartite graph with five treatment vertices, six
block vertices and two disconnected components, determine the rank of
the full additive incidence representation and the rank deficiency of
the reference-coded design.

**Solution.** The full incidence rank is $`5+6-2=9`$. The usual
intercept-plus-treatment-plus-block model has $`5+6-1=10`$ columns, so
one additional alias remains. A shift in the treatment effects of one
component can be offset by the opposite block shift without changing any
fitted observed value. Cross-component treatment contrasts are not
identified. A generalized inverse chooses one numerical solution but
cannot supply information that was absent from the experimental layout.

**Exercise 3.** Two marginal estimates have standard errors 0.20 and
0.30, and their estimated covariance is 0.02 in squared response units.
Compute the standard error of their difference.

**Solution.** The variance of the difference is
$`0.20^2+0.30^2-2(0.02)=0.09`$, giving a standard error of 0.30.
Treating the estimates as independent would yield
$`\sqrt{0.13}\approx0.361`$, a different result. The covariance may
arise because the two adjusted means share fitted nuisance parameters.
This simple example illustrates why marginal error bars alone cannot
quantify the uncertainty of a multivariate profile contrast or PCA
score. The full joint dependence and the transformation of the estimates
matter.

**Exercise 4.** In G03, compare the ordinary and adjusted V1 profiles
using the Case B code. What must be verified before claiming that the
adjustment improves the scientific interpretation?

**Solution.** Verify complete response data, correct observation and
design keys, full fixed design rank, positive residual degrees of
freedom, the adequacy of the additive block model, and the
reference-grid weighting. Compare profiles by treatment labels and
inspect response-specific diagnostics and precision. The adjustment
estimates a common-grid model prediction rather than the empirical
observed mixture of blocks. It may better represent a scientifically
chosen target, but an observed difference does not prove that one
estimator is closer to an unknown true treatment effect. Report the
model assumptions and uncertainty; do not choose adjustment because the
resulting ordination is visually more separated.

**Exercise 5.** A plot-level repeated-measures trial is fitted with a
plot random intercept and no serial residual structure. The model
converges. Does this establish adequate temporal inference or PCA score
intervals?

**Solution.** No. A random intercept captures a shared unit-level
deviation but need not describe serial residual correlation, changing
variance over time or random slopes. Convergence is necessary but
insufficient for model adequacy. Examine the temporal residual
structure, scientific sampling schedule and appropriate covariance
models. Marginal model standard errors concern the estimated response
profiles and are not intervals for fitted PCA directions. If the current
backend cannot represent the required covariance, use a separately
justified modeling workflow. Any subsequent resampling must preserve the
experimental units, model estimand and profile reference grid.

## Part VI. Reporting the adjusted-profile analysis

State the complete model formula, fixed and random roles, response
scale, marginal weights, covariate reference values, observed cells and
numerical rank. Provide diagnostics and the response-specific marginal
means with standard errors, retaining the membership relation to the
original observations. State that PCA describes the resulting estimated
profile table and identify its separate transformation, centering,
scaling and active row count. If inference on the geometry is required,
report the uncertainty procedure and its eligibility/failure
denominators rather than treating a fitted score as an independently
measured quantity. Distinguish the mathematical feasibility of an
adjusted fit from its scientific suitability for the actual experimental
design.

## Part VII. Further validation of marginal predictions

### Constructing the reference grid explicitly

The design-matrix formula in Part I provides an independent validation
strategy that does not depend on a particular marginal-means display.
For a fixed additive model, construct every treatment-by-block reference
combination using the same factor levels and contrast coding as the
fitted model. Build its model matrix and average its rows within
treatment with the declared weights. Multiply this marginal design
matrix by the estimated coefficient matrix. This reproduces the target
predictions under the stated model, independent of the particular
printed arrangement of `emmeans` tables. The operation is particularly
useful when debugging a profile matrix because it separates model
fitting, reference-grid construction and PCA. A discrepancy at the
prediction stage should be investigated before comparing eigenvalues or
scores.

The following recipe is an independent base-R comparator for G03, not a
replacement for the model diagnostics or the adjusted-means backend. It
explicitly constructs the full reference grid with the factor levels of
the observed design. It compares the estimated profiles with the package
only if the optional marginal-means dependency is available. The
comparison is in original response units and uses matching treatment
labels.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G03"``)``; ``cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
`z``$``trt`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``z``$``trt``)``; ``z``$``block`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``z``$``block``)`\
`H`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~``trt``+``block``,``z``)`\
`G`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``z``$``trt``)``,block``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``z``$``block``)``)`\
`G``$``trt`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``G``$``trt``,levels``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``z``$``trt``)``)``; ``G``$``block`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``G``$``block``,levels``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``z``$``block``)``)`\
`Hg`` ``<-`` `[`model.matrix`](https://rdrr.io/r/stats/model.matrix.html)`(``~``trt``+``block``,``G``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``H``)``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``Hg``)``)``)`\
`coef`` ``<-`` `[`qr.coef`](https://rdrr.io/r/base/qr.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(``H``)``,`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``z``[``cols``]``)``)`\
`L`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``Hg``,``G``$``trt``)``/`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``G``$``trt``)``)`\
`reference`` ``<-`` ``L`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``coef`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``,quietly``=``TRUE``)``)`` ``{`\
` ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,`\
`               metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
` ``g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
` ``a`` ``<-`` `[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``d``,``g``,``~``trt``+``block``,marginal_weights``=``"equal"``)`\
` ``k`` ``<-`` `[`match`](https://rdrr.io/r/base/match.html)`(`[`as.character`](https://rdrr.io/r/base/character.html)`(``a``$``groups``$``trt``)``,`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``reference``)``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``!`[`anyNA`](https://rdrr.io/r/base/NA.html)`(``k``)``,`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``data``$``data``-``reference``[``k``,``]``)``)``<``1e-8``)`\
`}`

The factor levels and contrast coding must remain synchronized in this
comparator. A design matrix built independently with a different
reference treatment could have the same dimensions and represent the
same model space, while its columns no longer correspond to the
coefficient matrix. The multiplication would then be semantically wrong
despite being numerically valid. Matching column names and factor levels
is a practical guard. A more general comparator can use the fitted
model’s stored terms, contrasts and factor levels, especially when a
model includes interactions or numeric covariates. The present example
deliberately stays within the supported full-rank additive fixed model.
It verifies the reference-grid prediction, not the general behavior of
mixed-model marginal means.

### Precision, leverage and weakly connected layouts

Connectivity is a binary property of the incidence graph, while
precision is continuous. A graph linked through a single bridge can be
connected and the model can be full rank, but cross-component contrasts
may rely heavily on one observed plot or treatment shared across
environments. Removing that bridge would disconnect the design. Even
before removal, the estimate may be sensitive to measurement error on
the bridge. This distinction motivates a structural sensitivity
analysis: examine how the rank and the standard errors change when
individual blocks are temporarily omitted for diagnostic purposes. Do
not present the reduced designs as alternative primary analyses selected
according to their apparent treatment separation. Each reduced reference
grid has a changed population of represented blocks and may need to be
held constant conceptually to make a comparison interpretable.

For ordinary least squares the diagonal elements of the hat matrix
$`P_H=H(H^\top H)^{-1}H^\top`$ quantify the leverage of individual
observed design rows. A high-leverage observation corresponds to a
design configuration with relatively strong influence on its own fitted
value. It is not necessarily an erroneous response. A treatment/block
cell that is one of few connecting the graph can have high leverage for
structural reasons. The residual itself may be small partly because the
fitted model has substantial freedom to accommodate that row. An analyst
should therefore examine leverage together with residuals and graph
support. If the trial has very few residual degrees of freedom,
estimated residual variances and model standard errors can be unstable
even when all marginal predictions exist.

### When the intended marginal population differs from the observed grid

In a multilocation trial an agronomist may wish to average over a
distribution of environments defined by acreage, climatic zones or a
target population of farms. An equal-weight average of observed blocks
is not automatically that population. A proportional marginal weighting
is likewise determined by the observed design and backend rules, not by
an external survey of farms. If the scientific target requires
externally specified environment weights or predictions at unobserved
environmental conditions, the model and reference grid need to represent
those requirements explicitly. The current interface offers equal or
proportional marginal weighting and declared covariate reference values;
it does not implement every possible external target distribution. A
separate validated model may be needed. Document the distinction rather
than describe an adjusted mean as a universally corrected treatment
response.

An adjusted-profile comparison can be scientifically useful even when
the target is conditional on a finite observed field. In that case
explain that the profiles summarize model predictions over the specified
observed block levels, not across all farms in a region. A block
bootstrap aimed at an exchangeable population of blocks would introduce
a different inferential target. The uncertainty strategy should follow
from the declared population. The same issue appears for time: averaging
over measurement occasions defines a schedule-dependent summary;
comparing profiles at a declared time describes a different estimand.
Since the package retains declared time in its profile cells, any
subsequent averaging must be explicit and justified.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v07-structured-experimental-streaming-pca`
and the integrated tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

For design-based effect decomposition, see Camacho et al. (2026).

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
