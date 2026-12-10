# Individual PCA and observed treatment profiles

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

![Individual PCA and treatment profiles: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_14.svg)

Individual PCA and treatment profiles: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

Suppose five nitrogen treatments are measured in six blocks. Individual
PCA summarizes the covariance across plots, including within-treatment
variability, whereas mean PCA summarizes variation across observed
treatment profiles. The number of active rows changes from 30 to five. A
centered mean PCA has rank at most four, even with 20 measured traits.
This changes the scientific estimand and the denominator of explained
variance.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on individual pca and observed treatment
profiles; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Individual observations versus observed treatment means (03A–03B)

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

### A small verification: Rank bound for centered profiles

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`X`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``4``,``3``,``7``,``5``,``8``,``4``,``1``,``3``,``9``,``2``,``6``)``, ``3``)`\
`Z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``X``, center``=``TRUE``, scale``=``FALSE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(``Z``)``$``rank`` ``<=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``X``)``-``1``)`

### Applied agronomy exercise

Compare both geometries on the same response columns; report the number
of active profiles and their rank. For weighted means, define weights at
the observational level and justify them by the measurement process.
Compare equal weights with deliberately unequal teaching weights, then
ask which population each summary describes.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Do not select a level solely because it gives a higher cumulative
explained variance. Mean aggregation is performed on the original scale
before preprocessing. Equal weight of active profiles is distinct from
weighting observations within profiles. Neither descriptive geometry
adjusts for block effects.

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

#### `pca_aggregate()`

Construct descriptive arithmetic or weighted profiles for observed
combinations of all treatment factors and declared time.

\
[`pca_aggregate`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)`(``data``, ``design``, weights ``=`` ``NULL``,`\
`  unit_policy ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"error"``, ``"equal_units"``, ``"equal_rows"``)``)`

- **data:** Validated pca_data contract with complete responses.

- **design:** Compatible pca_design contract.

- **weights:** NULL, one numeric metadata column name, or a positive
  finite numeric vector named by all observation IDs.

- **unit_policy:** Policy for multiple rows per unit/cell: error
  (default), equal_units, or equal_rows.

**Returns:** An S3 pca_aggregation list with aggregate pca_data
contract, cell metadata, membership and effective weights, original data
and design, and aggregation settings.

Weights are normalized within cells, or within units followed by equal
unit weighting under equal_units. No cells are imputed and no
observations are discarded. The means are computed on the original
response scale. Group IDs follow first appearance and are local to the
aggregation. No adjustment for blocks, inference, or claim of
independence is made.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
[`pca_aggregate`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``)``$``data``$``data`\
\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` ``letters``[``1``:``6``]``, trt ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``LETTERS``[``1``:``3``]``, each``=``2``)``,`\
`                w ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``3``, ``2``, ``1``, ``4``, ``1``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=``1``:``6``, z``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``5``,``3``,``9``,``8``,``4``)``)``, observation_id``=``m``$``observation_id``,`\
`              metadata``=``m``)`\
[`pca_aggregate`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``, weights``=``"w"``)``$``membership`\
\
`m``$``unit`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"u1"``, ``"u1"``, ``"u2"``, ``"u3"``, ``"u4"``, ``"u5"``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``d``$``data``, metadata``=``m``)`\
[`pca_aggregate`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,unit``=``"unit"``)``, unit_policy``=``"equal_units"``)``$``groups`

#### `pca_experiment_scores()`

Returns a data frame with metadata and scores in fitted row order.
Individual fits include .pca_unit_id; mean and adjusted-mean fits
include cell IDs and observation/unit counts, not individual unit IDs.
Conflicting metadata names are rejected rather than overwritten.

\
[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``fit``)`

- **fit:** Fit created by pca_experiment.

**Returns:** A keyed data frame.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` ``m``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``, ncomp ``=`` ``2``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)``)`\
\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, block ``=`` ``1``:``3``)`\
`m``$``observation_id`` ``<-`` ``letters``[``1``:``6``]`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y ``=`` ``1``:``6``, z ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``3``, ``2``, ``6``, ``5``)``)``,`\
`              observation_id ``=`` ``m``$``observation_id``, metadata ``=`` ``m``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``[``6``:``1``, ``]``, ``"trt"``, ``"block"``, ``"RCBD"``)``)`\
[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)`\
\
`m``$``plot`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``, each ``=`` ``3``)``; ``m``$``trt`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, each ``=`` ``3``)`\
`m``$``day`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``2``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``d``$``data``, metadata ``=`` ``m``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``, unit ``=`` ``"plot"``, time ``=`` ``"day"``,`\
`                                 design ``=`` ``"repeated"``)``)`\
[`table`](https://rdrr.io/r/base/table.html)`(`[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)``$``.pca_unit_id``)`\
\
`# Scores of observed treatment profiles, not individual replicates.`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` ``m``)`\
[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(`[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``, level ``=`` ``"means"``)``)`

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

## Part I. The choice of active rows defines the question

### Individual observations are not interchangeable with treatment profiles

The motivation for an experimental PCA is often to understand how
treatments modify several measured traits simultaneously. In an
agricultural trial, investigators may want to characterize the
relationships between yield, plant growth, tissue nutrient
concentrations and a physiological indicator. It is tempting to
calculate a PCA on every plot and then another PCA on treatment means,
choosing whichever produces the clearest separation. That approach
confuses two scientific questions. A row-level analysis describes the
variation among measured response vectors. A treatment-profile analysis
describes the variation among the selected summaries of those vectors.
The covariance matrix, the sample size, the weights and the variability
that can appear in the axes all change when the active rows change.

A row-level PCA is unsupervised with respect to the treatment labels. It
may find an important gradient associated with soil heterogeneity, block
effects, measurement time or within-treatment variability. This is
valuable if the purpose is to understand observed variability or
diagnose measurements. A mean-based PCA may be more informative when the
purpose is to summarize the average response profiles of the treatments,
because some within-treatment variation has been removed. However, the
treatment means are estimates and their precision is not identical in
general. A point representing six plots and a point representing one
plot may have the same weight in a mean-based PCA even though their
sampling uncertainty differs. The geometry is descriptive unless
uncertainty is subsequently modeled or estimated using an appropriate
design-aware procedure.

This tutorial concerns the `individual`, `means` and `weighted_means`
levels of
[`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md).
Chapter 15 treats `adjusted_means`, which requires a declared model.
Chapter 17 explains how to project plots and profiles into the same
fitted coordinate system. The distinction between the first three levels
and the adjusted level is important: averaging within treatment does not
adjust for nuisance block effects, spatial gradients or imbalance.
Weighted averaging is not an automatic adjustment for confounding. These
operations produce different summaries of observed data and must be
interpreted in the context of their target populations.

### Notation and exact decomposition in a shared metric

Let $`x_{ig}\in\mathbb R^p`$ be the response vector from observation
$`i`$ in group $`g`$, with $`n_g`$ observations, $`g=1,\ldots,G`$ and
$`N=\sum_g n_g`$. For the moment each row has equal weight. The observed
group mean and the overall row mean are

``` math
m_g=\frac{1}{n_g}\sum_{i=1}^{n_g}x_{ig},\qquad \bar x=\frac{1}{N}\sum_g n_gm_g.
```

Write each centered observation as the sum of its within-group deviation
and its group departure from the overall mean:

``` math
x_{ig}-\bar x=(x_{ig}-m_g)+(m_g-\bar x).
```

Form the total matrix of sums of products

``` math
T=\sum_g\sum_i(x_{ig}-\bar x)(x_{ig}-\bar x)^\top.
```

Substitution of the previous identity gives a within-group part $`W`$
and a between-group part $`B`$, plus two cross-product sums. For each
group, $`\sum_i(x_{ig}-m_g)=0`$, so each cross-product sum vanishes.
Consequently

``` math
T=W+B,\quad W=\sum_g\sum_i(x_{ig}-m_g)(x_{ig}-m_g)^\top,\quad B=\sum_g n_g(m_g-\bar x)(m_g-\bar x)^\top.
```

This is an exact finite-sample identity, not a probability model. It
holds after a common affine transformation applied to every row,
provided the group means and overall mean are calculated in the
transformed space. It does not establish that $`B`$ estimates a
randomized treatment effect; the observed grouping can reflect
confounding, a nuisance factor or an arbitrary classification. In a
complete block design the between-treatment part of a row-level
decomposition also differs conceptually from the residual after fitting
a model with blocks. The within-treatment sum contains variation among
blocks and residual plot variation unless these have been separately
modeled.

Taking traces gives the corresponding scalar inertia decomposition,
$`\operatorname{tr}(T)=\operatorname{tr}(W)+\operatorname{tr}(B)`$. For
any unit direction $`v`$, the projected sum of squares also decomposes
as $`v^\top T v=v^\top Wv+v^\top Bv`$. Thus it is possible to ask how
much of the projected variation along a *fixed* row-level axis is within
and between groups. This is different from asking which axis maximizes
the variance of the group means. The latter maximizes a different
quadratic form. A direction with considerable variation among individual
plots can have almost no variation among treatment means; conversely a
direction that separates treatment profiles may account for a small
fraction of total observed plot variation.

An equally weighted mean-based covariance uses the mean of the profiles
$`\bar m=G^{-1}\sum_gm_g`$ and the matrix

``` math
S_M=\frac{1}{G-1}\sum_g(m_g-\bar m)(m_g-\bar m)^\top.
```

When all groups have equal replication $`n_g=r`$, the unscaled between
matrix is $`B=r(G-1)S_M`$. In that special case the eigenvectors of the
unscaled between matrix and equal-profile covariance agree, up to sign
or rotation in tied eigenspaces. When replication differs, $`B`$ weights
the group means according to $`n_g`$ and centers at the row mean,
whereas $`S_M`$ centers at the equally weighted mean of groups. They
generally differ in both directions and scales. Even in a balanced
design, independently standardizing the row matrix and the mean matrix
changes the metric. The preceding identity does not justify equating
independently standardized means PCA with the between component of a
standardized row-level PCA.

### A hand calculation exposing the difference

Consider two treatments A and B with two-dimensional response vectors.
Let A contain $`(0,0)`$ and $`(0,4)`$, and B contain $`(2,0)`$ and
$`(2,4)`$. The overall mean is $`(1,2)`$. The total centered
cross-products are $`T=\operatorname{diag}(4,16)`$, because the
first-coordinate centered values are $`-1,-1,1,1`$ and the
second-coordinate values are $`-2,2,-2,2`$. The cross-product sum is
zero. The first row-level covariance component is therefore the second
coordinate, with variance $`16/3`$ out of total $`20/3`$, or 80%. But
the mean profiles are $`(0,2)`$ and $`(2,2)`$; their only nonzero
direction is the first coordinate, with sample variance 2. In the mean
geometry all between-profile variance is explained by that direction.

This toy example demonstrates a genuine conflict between two objectives.
The row-level first component describes variation within treatments. The
between-profile first component describes the difference between
observed means. The higher variance fraction of the means is not
evidence of a better model, stronger treatment effect or improved
prediction. It reflects the elimination of variation in the second
coordinate by averaging. Furthermore, the second coordinate is constant
at the mean level. A mean-level standardized PCA on both variables is
undefined, and the current experimental interface rejects nonconstant
failures at the active level. One must investigate the scientific role
of that variable and explicitly decide how to represent the mean
geometry rather than force the fit through a zero-scale column.

A slight modification makes the point without a constant profile column.
Let the B observations instead have second coordinates 0.2 and 4.2. The
mean profiles are now $`(0,2)`$ and $`(2,2.2)`$. There are still only
two means and one nonzero centered direction, regardless of how many
traits are included. A correlation PCA on the two nonconstant means has
perfect sample correlation, since any two nonconstant columns of two
observations are perfectly correlated up to sign. A cumulative fraction
of 100% on PC1 is therefore a rank consequence, not evidence for a
one-dimensional biological mechanism. Reporting the active number of
profiles is indispensable in small treatment experiments.

## Part II. Aggregation, weighting and transformation

The current
[`pca_aggregate()`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)
contract forms observed cells using declared treatment factors and time.
It maintains source membership and provides counts of observations and
independent units. It requires complete responses and at least two
observed cells. Absent cells are not inserted or imputed.
[`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)
fits centered classical PCA to the resulting active matrix. The
`weighted_means` level accepts weights within observed cells; the PCA
itself still assigns equal weight to the resulting profiles. This is not
the same operation as weighted PCA on the original observation rows. In
particular, the number of source rows or the sum of source weights does
not become an active profile weight automatically.

For positive weights $`w_{ig}`$, define normalized within-cell weights
$`a_{ig}=w_{ig}/\sum_iw_{ig}`$. A weighted observed mean is
$`m_g^{(w)}=\sum_i a_{ig}x_{ig}`$. Multiplying every weight in one cell
by the same positive scalar leaves its weighted mean unchanged. This
invariance is a useful unit test for a weighted aggregation routine. It
also explains why the total sum of weights for a treatment does not
automatically determine its weight in the subsequent PCA. The
within-cell weights are chosen to define the profile, not to define the
population over treatment profiles. If the scientific target is a
probability-weighted population of treatments, a different active-row
weighting scheme and justification would be needed.

Weights can have several meanings. A sampling weight might represent the
inverse selection probability of a unit. A measurement-precision weight
might represent inverse variance for measurements of a common target. An
area weight might represent the physical area of a field subregion. A
teaching weight might be chosen only to demonstrate sensitivity. These
interpretations are not interchangeable. If precision differs by
response variable, a single observation weight may not optimally
summarize all traits; a joint model can be needed. Weights must be
positive, finite and correctly keyed to observations or supplied as a
named metadata column. Negative weights would not define a convex mean,
and an unkeyed numeric vector could be misaligned after sorting. The
package validates these contracts, but it does not verify that a chosen
weight represents a scientifically justified sampling or error model.

### Multiple records within a unit and cell

Suppose two plots belong to the same treatment cell. Plot A has two
readings $`x_{A1},x_{A2}`$ and plot B has one reading $`x_{B1}`$.
Equal-row aggregation gives $`(x_{A1}+x_{A2}+x_{B1})/3`$, effectively
giving plot A two-thirds of the weight. Equal-unit aggregation gives
$`[(x_{A1}+x_{A2})/2+x_{B1}]/2`$, giving each plot half the weight. For
values 2, 4 and 10 the equal-row mean is $`16/3\approx5.33`$, while the
equal-unit mean is $`(3+10)/2=6.5`$. Neither is universally superior:
they estimate different targets when the number of readings differs
among units. If readings correspond to physical areas with known unequal
coverage, equal units may not represent the desired area average. If
readings are merely technical replicates, equal rows may unintentionally
favor heavily measured plots.

When several rows belong to the same unit and observed cell, the default
`unit_policy="error"` prompts the user to choose explicitly.
`equal_units` normalizes the weights inside each unit and cell, then
assigns equal weight across units. `equal_rows` normalizes the supplied
weights across rows in the whole cell. When all units have the same
number of readings and weights are equal, the two procedures coincide;
unequal numbers or weights generally produce different summaries. This
decision should be written in the analysis plan before examining the
mean PCA. The group table records both the number of rows and number of
units, and membership records effective weights. Preserve those records
when reporting a profile.

Repeated time introduces an additional distinction.
[`pca_aggregate()`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)
includes declared time in the observed cell grouping. Thus a treatment
observed on five dates can yield five treatment-time profiles, rather
than one average across the experiment. This is appropriate for
displaying a trajectory in profile space. A plot observed at several
times contributes to several cells, so the active means are not
independent estimates. A temporal curve summary such as maximum height,
slope or area under the response curve requires separate construction at
plot level. Averaging across dates without a time model can confound
developmental progression and treatment differences. The profile-level
rank bound and variance fractions describe the particular table
constructed, not a generalized model of plant growth.

### Order of transformation and averaging

In the current experimental interface, observed profile means are formed
on the original response scale, then PCA preprocessing is applied at the
chosen active level. A nonlinear transformation does not generally
commute with averaging. For a concave function $`f`$, Jensen’s
inequality gives $`f(\sum_i a_ix_i)\geq\sum_i a_if(x_i)`$ for
nonnegative weights summing to one. For positive inputs and the
logarithm, the logarithm of an arithmetic mean is at least the
arithmetic mean of logarithms, with equality when all positively
weighted values are equal. The mean on the original scale followed by a
logarithm describes a transformed arithmetic average; the average of
logs corresponds to a geometric mean after inversion. These are
different scientific estimands.

Consider two concentrations 1 and 9. Their arithmetic mean is 5. With
`log1p`, the transformed arithmetic mean is $`\log(6)\approx1.792`$,
while the average of transformed measurements is
$`(\log2+\log10)/2\approx1.498`$. The difference is about 0.294 in
transformed units. Centering and scaling afterward do not restore
equality because the original transformation order differs. For an
affine function $`f(x)=Ax+b`$, equality does hold for normalized
weights. This is why projected centroids in a frozen linear,
affine-preprocessed PCA equal projections of ordinary weighted means, as
developed in chapter 17. In a nonlinear transform, a gap may be expected
rather than a numerical error.

A useful approximation for smooth $`f`$ near the mean $`m`$ is obtained
by a second-order Taylor expansion. With normalized weights and centered
deviations,
$`\sum_i a_if(x_i)\approx f(m)+\frac12f''(m)\sum_i a_i(x_i-m)^2`$. For
`log1p` the second derivative is negative, so larger within-cell
dispersion can increase the gap in transformed means. This approximation
is local and can be inaccurate for highly dispersed or boundary-near
observations. Its pedagogical value is to connect within-cell
variability to the order of aggregation and transformation. When two
treatments have similar arithmetic means but very different variability,
average transformed values may differ materially even if their
transformed arithmetic means are equal.

## Part III. Contrasting cases with independent numerical references

G02 has five treatments in six blocks and four generic unitless
responses. G03 is its connected incomplete subset. Both are synthetic
teaching data. The following numerical values are independent NumPy and
pandas calculations. They verify definitions and illustrate
interpretation; they do not represent the execution of `pcaLab` in R. In
these cases the sign of an eigenvector has been oriented using a
deterministic display convention. The sign of a component in a local R
fit may differ without changing its geometry.

### Case A. Row-level geometry and the between-group component

Use the complete G02 trial with 30 response rows and four active
variables. Fit classical standardized PCA on those rows. The first two
components account for approximately 74.50% of the standardized
row-level inertia. Color the scores by treatment without using those
labels to estimate the axes. Examine the spread of the individual rows,
the overlap of group clouds and the relationship between directions. The
appropriate statement is that these axes summarize total observed
standardized variability, not that they maximize treatment separation.

![Individual geometry with observed group labels. G02: equal-row
standardized PCA; groups are supplementary. Independent Python
reference, not an executed pcaLab result.](figuresR05/v14_01.svg)

Individual geometry with observed group labels. G02: equal-row
standardized PCA; groups are supplementary. Independent Python
reference, not an executed pcaLab result.

Within the same standardized row geometry, decompose total inertia using
the five treatment memberships. The between-group fraction is
approximately 67.67%, while within-group inertia is approximately
32.33%. This partition is algebraically exact for the row geometry and
observed treatment grouping, but it is not the cumulative explained
variance of a mean PCA. It describes how much of the full standardized
row-level sum of squares lies between observed group means when each row
has equal weight. In the balanced design all five groups contain six
rows. No adjustment for blocks is made in this particular within-between
identity.

![Within and between row-level inertia. G02: decomposition in a single
frozen standardized row geometry. Independent Python reference, not an
executed pcaLab result.](figuresR05/v14_05.svg)

Within and between row-level inertia. G02: decomposition in a single
frozen standardized row geometry. Independent Python reference, not an
executed pcaLab result.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G02"``)``; ``cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``, observation_id``=``z``$``observation_id``,`\
`              metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,level``=``"individual"``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)``)``)`\
`Z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``z``[``cols``]``)``)``; ``B`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``,`[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``z``)``)``,`\
`  ``function``(``i``)`` `[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``Z``[``z``$``trt``==``z``$``trt``[``i``]``,,drop``=``FALSE``]``)``)``)`\
`W`` ``<-`` ``Z``-``B`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z``)``-`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``B``)``-`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``)``)``)``<``1e-9``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``within``=`[`sum`](https://rdrr.io/r/base/sum.html)`(``W``^``2``)``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``Z``^``2``)``,between``=`[`sum`](https://rdrr.io/r/base/sum.html)`(``B``^``2``)``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``Z``^``2``)``)``)`

A useful supplementary display is the projected mean of each group in
this row geometry, which is not yet a separate mean PCA. The group
centroid inherits the original row axes and can be plotted with the
individual rows. This makes within-treatment variation visible without
forcing it to contribute to a second independently fitted coordinate
system. If there is a large spread within each group, a mean point by
itself hides that variation. Conversely, if treatment centroids follow a
clear trajectory across a dose gradient, row-level scores can show how
strongly individual plots depart from the profile. Neither observation
should be converted into a test of significance based only on visual
separation or overlap.

### Case B. Equal observed profiles

Compute one arithmetic mean vector for each treatment, retaining all
four response columns. The five profiles have the following
independently computed values in generic units. The displayed values are
rounded for readability; fitting uses the unrounded data.

|     |       V1 |       V2 |       V3 |       V4 |
|:----|---------:|---------:|---------:|---------:|
| T1  | 11.78073 |  5.09982 |  7.59357 | 10.68808 |
| T2  |  7.23521 |  6.76204 | 11.90823 | 10.92610 |
| T3  |  9.09684 | 10.72420 |  9.76128 | 10.68428 |
| T4  |  7.62866 |  4.96820 | 12.79350 | 11.09236 |
| T5  | 11.55196 | 10.35089 |  7.80506 |  8.31870 |

![Equal-profile PCA. G02: five observed means fitted with equal profile
weights. Independent Python reference, not an executed pcaLab
result.](figuresR05/v14_02.svg)

Equal-profile PCA. G02: five observed means fitted with equal profile
weights. Independent Python reference, not an executed pcaLab result.

Fit a new standardized PCA on this five-row table. The first two
components account for approximately 92.37% of its inertia. The rank of
the centered matrix is four, at most $`G-1`$. The independently
standardized means matrix has total sample variance four, just as the
standardized individual matrix does, but the distributions and
denominators differ: the mean matrix describes variation among five
estimates, not among 30 observed plots. Equal active profile weight is
intentional, because the goal is to describe the five treatment
summaries as distinct alternatives. It is not a claim that they have
equal sampling precision.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G02"``)``; ``cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``, observation_id``=``z``$``observation_id``,`\
`              metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`a`` ``<-`` `[`pca_aggregate`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)`(``d``,``g``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,level``=``"means"``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``groups``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``data``$``data``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``a``$``data``$``data``)``==``5L``, `[`qr`](https://rdrr.io/r/base/qr.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``a``$``data``$``data``)``)``$``rank``<=``4L``)`

The generated group identifiers are local to a particular aggregation.
Comparing two separate tables by `Group000001` alone can be wrong if the
input order changes the first encountered cell. Compare treatment and
time labels and use the membership map to trace back to source
observation IDs. A group profile is not an independent raw measurement;
it is a derived quantity. Its provenance includes the rows that
contributed to it, their effective weights and the aggregation policy. A
reproducible report should retain these relations instead of exporting
only the score coordinates.

![Different denominators of explained variance. G02: cumulative variance
in separately standardized geometries. Independent Python reference, not
an executed pcaLab result.](figuresR05/v14_03.svg)

Different denominators of explained variance. G02: cumulative variance
in separately standardized geometries. Independent Python reference, not
an executed pcaLab result.

The scree curves are useful when interpreted within their separate
geometries. They do not define a performance contest in which the curve
with the highest cumulative fraction is preferred. If the scientific
question is to describe observed plot heterogeneity, the row PCA can be
the relevant analysis despite its lower two-dimensional variance
fraction. If the question is to compare the five observed treatment
profiles, the mean PCA directly represents those rows. If the question
is to estimate profiles standardized to a common block distribution,
neither row nor ordinary mean PCA is sufficient: obtain model-adjusted
profiles first. If the question is how stable the estimated profile
geometry is across future blocks, use a justified resampling or
model-based uncertainty analysis, not the scree curve itself.

### Case C. Declared within-cell weights and incomplete incidence

G02 contains positive illustrative weights. They are not estimated
inverse variances and should not be interpreted as more precise plots.
The weighted means differ from the ordinary means; the maximum absolute
difference across all treatment-response entries is about 0.09625
generic units. The following table reports weighted minus unweighted
mean profiles.

|     |      V1 |       V2 |      V3 |       V4 |
|:----|--------:|---------:|--------:|---------:|
| T1  | 0.07422 | -0.07969 | 0.04776 | -0.01278 |
| T2  | 0.06221 | -0.09625 | 0.03600 | -0.02743 |
| T3  | 0.02324 | -0.08855 | 0.01593 |  0.00190 |
| T4  | 0.06964 | -0.08069 | 0.04760 | -0.03202 |
| T5  | 0.05643 | -0.07156 | 0.04673 | -0.01828 |

![Effect of illustrative within-cell weights. G02: weighted minus
ordinary observed means in original generic units. Independent Python
reference, not an executed pcaLab result.](figuresR05/v14_04.svg)

Effect of illustrative within-cell weights. G02: weighted minus ordinary
observed means in original generic units. Independent Python reference,
not an executed pcaLab result.

The weighted-profile PCA accounts for about 92.14% of inertia in the
first two components. This is close to, but not equal to, the ordinary
mean result. The difference is a consequence of the selected weights,
not evidence that one procedure is more accurate. Inspect how the weight
affects each response within each treatment, and ask whether this
reflects the desired measurement target. If the weight had been chosen
after viewing the PCA plot to favor separation, the resulting geometry
would be selected on the response and its apparent interpretation could
be misleading. Weighting needs a justification outside the desired
graphical outcome.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G02"``)``; ``cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,`\
`              metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`a`` ``<-`` `[`pca_aggregate`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)`(``d``,``g``)``; ``w`` ``<-`` `[`pca_aggregate`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)`(``d``,``g``,weights``=``"weight"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``w``$``data``$``data``-``a``$``data``$``data``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``w``$``membership``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,level``=``"weighted_means"``,weights``=``"weight"``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``f``)``)`

Now imagine that the missing cells in G03 correspond to documented plot
losses. The observed means in that dataset summarize different
combinations of blocks. A weighting based on the number of measurements
within a treatment is not a substitute for standardizing all treatments
to a common block distribution. If T1 is observed mainly in blocks where
a response tends to be high, while T2 is observed mainly in low blocks,
the observed means combine treatment and block differences. Chapter 15
demonstrates how an explicit additive model estimates adjusted profiles
under a defined reference grid. There is no general reason for the
ordinary or weighted mean to equal the adjusted mean in an incomplete
design. If no adjustment is made, report the block support for each
profile and describe the interpretation as observed summaries.

## Part IV. Quantitative diagnostics and reporting decisions

### Rank, dimension and the denominator

If $`M`$ is the $`G\times p`$ matrix of profiles and
$`C_G=I_G-\mathbf 1\mathbf 1^\top/G`$ is its centering matrix, the rank
of $`C_GM`$ is at most $`\min(G-1,p)`$. This property follows because
the centering matrix has rank $`G-1`$. Multiplication by an invertible
diagonal scale matrix cannot increase the rank. Thus 20 response traits
measured under three treatment profiles allow at most two nonzero
centered principal components. The first two axes must explain all
nonzero variance, subject to numerical precision, regardless of whether
the underlying biological response is simple. In small profile analyses,
a high cumulative variance fraction can be almost inevitable. Report the
number of active rows and numerical rank together with the cumulative
variance.

An additional concern is instability. A profile matrix with only a few
active rows estimates correlations from very few points. For instance,
five treatment means yield at most four nonzero dimensions, and small
changes in any estimated profile can substantially rotate a component
direction, particularly if eigenvalues are close. If the underlying
row-level experiment has enough independent units, uncertainty about the
derived profiles may be assessed by resampling at the original
experimental level and recomputing means and PCA in each replicate.
Resampling the five mean profiles themselves treats treatment identities
as interchangeable observations and targets a different population of
profiles. It can also omit treatment levels. The appropriate resampling
design must preserve the scientific target and treatment structure.

A standardized mean PCA also may fail if a trait varies within groups
but all group means are identical. The mean-level variance is zero and
the trait cannot be standardized. This is not a numerical deficiency to
repair with a small arbitrary denominator. The trait carries
within-group variation but none among observed profiles. For a study of
mean differences it may contribute no information to the intended
geometry; for the row-level study it remains relevant. Record why a
mean-level active variable is unavailable and consider how to present it
descriptively outside the PCA. If comparisons require the same active
variables across levels, this boundary may prevent a direct comparison
rather than justify silently changing one set.

### Precision of a profile is not its weight in the geometry

Suppose independent observations within group $`g`$ have covariance
$`\Sigma_g`$. The covariance of an unweighted mean under this simple
model is $`\Sigma_g/n_g`$. For weighted observations with independent
common covariance $`\Sigma_g`$ and fixed normalized weights $`a_i`$, the
mean covariance is $`\Sigma_g\sum_i a_i^2`$. The reciprocal
$`n_{\mathrm{eff}}=1/\sum_i a_i^2`$ is an effective count for this
particular independent equal-covariance model, not a replacement for an
experimental design. Equal weights yield $`n_{\mathrm{eff}}=n_g`$;
concentration of weight in a few observations reduces the effective
count. If observations are dependent, the variance includes
cross-covariance terms and cannot be summarized by that formula alone.
For blocked treatment profiles, correlations across means can also
matter because treatments share blocks.

An analyst may be tempted to size score points by the number of
observations and then interpret the size as uncertainty. A count is
useful provenance but is not a confidence interval. Different traits can
have different residual variances, groups may be heterogeneous and
repeated units may contribute several rows. Plot a measure of
variability or uncertainty derived from a justified model or
design-aware resampling procedure if needed. Use captions that
distinguish raw dispersion, centroid uncertainty and geometric score
coordinates. Do not call a cloud around a projected treatment mean a
confidence region unless its construction and assumptions support that
label. Chapter 17 and the later bootstrap chapters develop these
distinctions.

### Comparing analyses in a common reference

Separate PCA fits can use different means, scales and axes. To compare
two geometries, project the same source observations into both frozen
coordinate systems, then compare common-observation score subspaces
rather than subtracting coordinates labeled PC1 directly. Use the same
underlying response and design contracts and a common retained
dimension, checking numerical rank. Sign and rotation conventions are
arbitrary within a subspace. A difference in loading directions can be
meaningful, but raw coordinates across fits are not in a single metric
unless the preprocessing and axes are shared. A useful companion
analysis is to project original plots into the means reference and
project observed centroids into the row reference, keeping each
reference fixed. Chapter 17 explains how these operations are
implemented and how to interpret the results.

## Part V. Five solved exercises

**Exercise 1.** In the hand example with A observations $`(0,0),(0,4)`$
and B observations $`(2,0),(2,4)`$, compute the first row-level variance
fraction and explain why the mean-level first direction differs.

**Solution.** The total centered products are 4 and 16 on the diagonal;
the sample covariance divides each by three. The first eigenvector is
along the second coordinate, and its fraction is $`16/(4+16)=0.8`$. The
mean profiles differ only in the first coordinate, so that is the sole
direction of the between-profile covariance. The row geometry is
dominated by within-treatment dispersion; the mean geometry
intentionally excludes it. A standardized mean PCA on both columns
cannot be performed because the second column has zero mean-level
variance. This example separates a mathematical rank constraint from a
scientifically meaningful choice of active variables.

**Exercise 2.** A trial has 20 traits and four treatment profiles. How
many nonzero components can be retained? If the first three explain 100%
of variance, what can be concluded?

**Solution.** The centered profile matrix has rank at most three. If all
three nonzero dimensions are retained, 100% of the observed profile
variance is necessarily reconstructed up to numerical precision. This
says nothing about a low-dimensional biological model for the original
plot measurements, because there may be substantial within-treatment
variation and the four profiles are estimated. Report the rank and
active row count, and avoid interpreting the inevitable cumulative
fraction as evidence of predictive adequacy. A row-level PCA and a
design-aware bootstrap of estimated profiles address different
questions.

**Exercise 3.** Calculate the ordinary and weighted mean of the three
measurements 2, 5 and 9 with weights 1, 2 and 3. Show the invariance to
multiplying the weights by 10.

**Solution.** The ordinary mean is $`16/3\approx5.333`$. The weighted
mean is $`(2+10+27)/(1+2+3)=39/6=6.5`$. Multiplying each weight by 10
gives numerator 390 and denominator 60, again 6.5. The weighting
emphasizes the higher measurement because it has the larger declared
weight. The result is not automatically more accurate than the ordinary
mean; it depends on why those weights were assigned. The weight
normalization occurs inside the cell. It does not give the resulting
treatment profile a PCA row weight of six or 60.

**Exercise 4.** Two plots in the same cell contribute 2, 4 and 10, with
the first two readings from plot A and the third from plot B. Compute
equal-row and equal-unit averages. Explain which count should be
retained in the metadata.

**Solution.** Equal-row averaging gives $`16/3\approx5.333`$ and
equal-unit averaging gives $`[(2+4)/2+10]/2=6.5`$. The output should
retain both the three measurement rows and the two independent units,
together with the membership and weighting rule. A user should not
report three independent treatment replicates. If the two readings from
A are technical repeats, equal units may represent a plot-level target;
if they represent a different sampling-area weighting, other weights may
be justified. The scientific estimand determines the choice.

**Exercise 5.** For the values 1 and 9, compare the arithmetic mean
followed by `log1p` with the average of transformed values. How does
this affect a centroid projected into a frozen log-transformed geometry?

**Solution.** The arithmetic mean is 5, so its transformed value is
$`\log 6\approx1.79176`$. The average of transformed values is
$`(\log2+\log10)/2\approx1.49787`$. The difference is about 0.29389.
With an affine centering and scaling step after transformation, a
projection of the transformed arithmetic mean need not equal the mean of
projected transformed rows. Jensen’s inequality predicts the direction
of the scalar log gap, but component loadings can have positive and
negative signs, so the direction of the score gap depends on the full
multivariate geometry. Preserve both quantities and interpret the
difference as a consequence of the aggregation order, not automatically
a software error.

## Part VI. Scientific reporting template

A descriptive comparison should identify the source data and design, the
number of observation rows and observed treatment-time cells, the active
variables, the aggregation policy and the exact preprocessing. Report
separate variance fractions for each fitted geometry with their own
denominator. Explain whether weights operate within cells or on active
rows. Provide the observed profiles with membership counts and, where
available, appropriate estimates of uncertainty. If adjusted means are
needed, declare the model and reference grid. Avoid describing a
mean-based plot as a test of treatment separation or a high cumulative
variance fraction as a measure of agronomic importance. The central
result of this chapter is that choosing active rows is an estimand
decision, not a cosmetic plotting option.

## Part VII. Further sensitivity analysis of the observed-profile target

### Distinguishing the weighted between covariance from the equal-profile covariance

The decomposition in Part I uses a row-weighted grand mean and a between
matrix in which every group mean is repeated according to its
replication count. It is possible to define a weighted covariance
directly on the distinct group means that produces the same direction
matrix as this between component. With weights $`\pi_g=n_g/N`$, the
population-normalized weighted covariance is
$`\sum_g\pi_g(m_g-\bar x)(m_g-\bar x)^\top=B/N`$. Dividing by a
different scalar for a sample covariance would alter eigenvalues but not
eigenvectors, assuming the metric is otherwise fixed. In contrast, the
equally weighted profile covariance uses weights $`1/G`$ and a different
center. These two matrices can disagree when replication varies, even if
the observed mean vectors themselves are identical inputs to both. This
operation must not be confused with the `weighted_means` level, which
weights observations *inside* each group before constructing the active
equal-profile PCA.

Suppose a field trial includes many plots of a standard cultivar but
fewer plots of each new genotype. Equal row weighting represents the
empirical frequency of the observed plots. Equal treatment profile
weighting gives every genotype the same role in determining the axes.
The first may be relevant when characterizing the distribution of
measurements across the actual experiment; the second may be relevant
when comparing the candidate genotypes as alternatives. A
high-replication control has greater influence in the row geometry even
if its mean is not unusual. Equal profiles reduce that multiplicity but
do not automatically correct the fact that new genotype means may be
estimated less precisely. A researcher should state both the target
distribution over groups and the uncertainty of the estimates within
groups. Neither active weighting policy solves both questions at once.

### Sensitivity to a single profile and the scientific meaning of a contrast

A practical check in a five-treatment mean analysis is to temporarily
omit one complete profile and examine the geometry of the remaining
four, without treating the omission as the primary analysis. Such an
exercise assesses sensitivity to the representation of the chosen
treatment set; it is not a bootstrap of treatment effects or an estimate
of uncertainty among plots. The centered rank bound falls from four to
three. If a distinct treatment defines a major direction in the full
profile geometry, omission can alter the orientation greatly. This may
be scientifically meaningful: the set of treatments includes a genuinely
unusual intervention. It does not imply that the intervention is an
outlier to be removed. Report the original full fit, the sensitivity
exercise and the changed active set explicitly.

A related issue arises when one wishes to rank treatments by PC1. The
eigenvector sign is arbitrary and the first axis maximizes variance, not
agronomic desirability. A large positive score is not automatically
beneficial. For example, a direction contrasting high biomass with low
nutrient concentration can have opposite interpretations depending on
the agricultural objective. A treatment score can be interpreted in
relation to the loadings and original response values, but a ranking of
agronomic performance requires an explicit decision criterion, such as a
scientifically justified index with defined trade-offs. Do not choose
the sign after inspection and describe it as a validated yield ranking.
If the objective is to identify a Pareto-efficient set of treatments,
examine the original trait trade-offs and uncertainty rather than
collapse them into a PCA axis by default.

### A contrast in the full geometry and its retained projection

For two observed profiles, their standardized difference can be
decomposed into the retained score difference and the discarded
difference. This permits a quantitative check of whether the displayed
plane represents a scientifically relevant treatment contrast. The
overall cumulative explained variance is an average over all profile
deviations and does not guarantee good representation of every pair. In
G02 the five profiles generate ten unordered treatment pairs; a targeted
comparison of one pair may require the third or fourth component even
when the first two explain more than 92% of total profile variance. If
the primary question is the distinction between a control and a
particular dose, examine the full trait contrast and its representation
loss, not just the distance in the plotted plane. This provides a bridge
to the frozen projection analysis in chapter 17.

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
