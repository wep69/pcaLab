# Scientific figures for experimental scores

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
> 0.8.0.9016. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Experimental score graphics: scientific teaching infographic, diagram
and interpretation guide.](figures09D/pcaLab_32.svg)

Experimental score graphics: scientific teaching infographic, diagram
and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

An experimental score plot should communicate whether points are active
or supplementary. For a means PCA, draw replications with distinct
symbols and optionally link them to the corresponding profile by
identifier. A time trajectory should connect observed occasions within
each unit, not join treatment averages from unrelated plots.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on scientific figures for experimental scores;
the integrated workflow is in `v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Experimental score plots: active and supplementary points

The fitted geometry determines the coordinate system. Individual PCA
fits give active observations and supplementary treatment means;
mean-profile fits give active means and supplementary original rows.
Supplementary raw rows in adjusted-mean PCA are not adjusted residuals.
A centroid of projected scores need not equal a projected original-scale
mean under nonlinear preprocessing.

\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``, ncomp ``=`` ``2``)`\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``, legend_position ``=`` ``"bottom"``)`\
[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``m``, view ``=`` ``"combined"``, links ``=`` ``TRUE``, style ``=`` ``style``)`\
[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``i``, region ``=`` ``"hull"``, style ``=`` ``style``)`\
[`pca_plot_experiment_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual ``=`` ``i``, means ``=`` ``m``)``,`\
`  view ``=`` ``"combined"``, style ``=`` ``style``, draw ``=`` ``TRUE``)`

[`pca_experiment_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)
provides keyed tables for audit and later interactive views.
`trajectory = TRUE` requires declared units and ordered time with a
single row per unit/time; missing occasions are not interpolated.
`region = "ellipse"` draws a covariance ellipse with nominal Gaussian
content, not a confidence ellipse for a treatment mean. Rows within a
unit need not be independent. A hull or ellipse is omitted if there are
fewer than three observations or the score coordinates lack
two-dimensional rank; inspect `region_audit`. Separate panels do not
align axes or share a variance denominator. Use
[`pca_compare_levels()`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)
for numerical comparison.

### A small verification: Compare the active rank

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`lab`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``)`\
`# Use the explicit fits in the stored laboratory result; inspect its names first.`\
[`names`](https://rdrr.io/r/base/names.html)`(``lab``)`\
`# Separately inspect the public experimental score plotting recipes below.`

### Applied agronomy exercise

Build individual and means fits on the same experiment, request combined
views and inspect their plot data. Check whether links correspond to the
intended cell. Compare descriptive ellipses with convex hulls and
identify degenerate groups. Use separate panel labels to show each fit’s
explained variance.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Ellipses represent descriptive dispersion, not confidence regions for
treatment means. A common visual style does not make different PCA
coordinates equivalent. Do not draw temporal trajectories without an
ordered time variable and unit identity.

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

#### `pca_experiment_plot_data()`

Prepare experimental PCA plot data using frozen experimental PCA
geometry.

\
[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``fit``, dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1L``, ``2L``)``,`\
`  view ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"active"``, ``"combined"``, ``"observations"``, ``"profiles"``)``,`\
`  profile ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"projected_mean"``, ``"score_centroid"``)``, group ``=`` ``NULL``,`\
`  weights ``=`` ``NULL``, unit_policy ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"error"``, ``"equal_units"``, ``"equal_rows"``)``,`\
`  links ``=`` ``FALSE``, trajectory ``=`` ``FALSE``, region ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"none"``, ``"hull"``, ``"ellipse"``)``,`\
`  mass ``=`` ``0.95``)`

- **fit:** Classical experimental PCA fit.

- **dims:** Two distinct retained component indices.

- **view:** Active rows, combined observations and profiles,
  observations only, or profiles only.

- **profile:** Projected original-scale means (or fitted adjusted
  profiles), or centroids of projected scores.

- **group:** Treatment/time columns; NULL uses treatment factors;
  character(0) pools categories.

- **weights,unit_policy:** Aggregation settings for supplementary
  profiles of individual fits.

- **links:** Connect observations to their displayed profile in combined
  view.

- **trajectory:** Connect successive observed occasions within each
  unit; reject duplicate unit/time.

- **region:** None, convex hull or descriptive covariance ellipse of
  displayed observations.

- **mass:** Nominal Gaussian content for ellipse, not a confidence
  level.

**Returns:** Keyed points, links, trajectories, regions, region audit
and geometry metadata.

No refitting. Raw supplementary observations are not adjusted residuals.
Score centroids need not coincide with projected original-scale means.
Ellipses use sample covariance and a chi-squared quantile with two
degrees of freedom; they are descriptive, not confidence regions, and
require full two-dimensional rank. Trajectories join successive observed
occasions, including across gaps.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``, ncomp ``=`` ``2``)`\
[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``i``, region ``=`` ``"hull"``)``$``region_audit`\
[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``m``, view ``=`` ``"combined"``, links ``=`` ``TRUE``)``$``links`\
[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``i``, view ``=`` ``"profiles"``, profile ``=`` ``"score_centroid"``)``$``points`

#### `pca_plot_experiment()`

Plot experimental PCA scores and profiles using frozen experimental PCA
geometry.

\
[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``fit``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  labels ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"none"``, ``"profiles"``, ``"all"``)``)`

- **fit:** Classical experimental PCA fit.

- **…:** Arguments to pca_experiment_plot_data.

- **style:** Local editorial style.

- **labels:** Label none, profiles, or all points by ID.

**Returns:** A ggplot object with colour for category and shape for
point role.

Uses equal coordinate aspect ratio. Links are graphical associations,
not residuals. Labels may overlap. Regions are descriptive; no
inference.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``, ncomp ``=`` ``2``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``i``, region ``=`` ``"ellipse"``)`\
`  `[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``m``, view ``=`` ``"combined"``, links ``=`` ``TRUE``, labels ``=`` ``"profiles"``)`\
`  `[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``i``, view ``=`` ``"profiles"``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"single_column"``)``)`\
`}`

#### `pca_plot_experiment_compare()`

Compare experimental PCA panels using frozen experimental PCA geometry.

\
[`pca_plot_experiment_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md)`(``fits``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  draw ``=`` ``FALSE``, ncol ``=`` ``2L``)`

- **fits:** Uniquely named list of fits sharing identical source
  contracts.

- **…:** Arguments to pca_plot_experiment, common to all panels.

- **style:** Local editorial style.

- **draw:** Draw panels on current device.

- **ncol:** Number of panel columns.

**Returns:** Named list of ggplot panels (invisible if drawn).

Each panel retains its own axis signs, scale and variance denominator.
Panels are not superimposed or aligned. Use pca_compare_levels for
numerical comparisons.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``, ncomp ``=`` ``2``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_plot_experiment_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual ``=`` ``i``, means ``=`` ``m``)``)`\
`  `[`pca_plot_experiment_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual ``=`` ``i``, means ``=`` ``m``)``, view ``=`` ``"combined"``)`\
`  `[`pca_plot_experiment_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual ``=`` ``i``, means ``=`` ``m``)``, dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``1``)``,`\
`    style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``palette ``=`` ``"grayscale"``)``)`\
`}`

### Local setup for the new R09 laboratory

The following helper loads the registered synthetic datasets from the
installed package and builds a numeric response matrix with original
observation identities. Run the helper once before the new laboratory
recipes. The metadata and response columns are explicitly chosen in each
case; truth labels and supplementary outcomes are not active responses.
Run recipes in chapter order in a clean R session. For a fresh session,
repeat the relevant preceding case setup. No R code is evaluated during
rendering.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`r09_read`` ``<-`` ``function``(``id``)`` ``{`\
`  ``path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``,``"editorial09BR01"``,``"datasets"``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``id``,``".csv"``)``,package``=``"pcaLab"``)`\
`  ``if``(``!`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Install the updated pcaLab source with registered datasets."``)`\
`  ``utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``,stringsAsFactors``=``FALSE``,check.names``=``FALSE``,colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`}`\
`r09_matrix`` ``<-`` ``function``(``d``,``cols``)`` ``{`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``cols`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`names`](https://rdrr.io/r/base/names.html)`(``d``)``)``,``!`[`anyDuplicated`](https://rdrr.io/r/base/duplicated.html)`(``d``$``observation_id``)``)`\
`  ``x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``[``,``cols``,drop``=``FALSE``]``)``; `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` ``d``$``observation_id`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`is.numeric`](https://rdrr.io/r/base/numeric.html)`(``x``)``,`[`all`](https://rdrr.io/r/base/all.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``x``)``)``)``; ``x`\
`}`

**Numerical and graphical provenance.** The independent SVGs have
matching CSV data tables and a reproducible Python generator under
`inst/validation/editorial09BR09`. Figures 33.4 and 33.5 reuse the
stored R08 independent consensus and support matrices. The independently
calculated bootstrap uses full-spectrum optimal assignment and its own
gap definition; its values are not asserted to match the R alignment
engine. References added in this phase are drawn from the package
bibliography, not a new systematic review. All numerical claims describe
synthetic instructional data.

## Expanded scientific tutorial: experimental score graphics (R09)

### From experimental question to graphical estimand

An experimental PCA figure is a representation of a particular matrix,
not a generic representation of the experiment. Start by writing the
scientific question in terms of the rows whose variation will determine
the axes. If the aim is to describe the range of phenotypes across all
plots, the individual observations define the geometry. If the aim is to
compare treatment profiles, treatment means may be the active rows. When
blocks or covariates influence the responses, a model-adjusted profile
may be more appropriate. Neither averaging nor projecting plots into the
space of adjusted profiles performs a test of treatment effects.

Let $`X`$ denote the original response matrix, $`g(i)`$ the treatment of
observation $`i`$, and $`M`$ the matrix of treatment means. In an
individual correlation PCA, standardize the columns of $`X`$ using the
individual sample means and standard deviations; let $`V_X`$ contain the
retained eigenvectors. A supplemental treatment mean is represented by
$`((M-\mu_X)/s_X)V_X`$, with columnwise arithmetic. For a profile PCA,
compute the center, scales and eigenvectors using $`M`$ itself. Then
project the original plots with $`((X-\mu_M)/s_M)V_M`$. The two
expressions involve different scaling and eigenvectors. They are not
interchangeable even when the trial has an equal number of replicates
per treatment.

A two-dimensional figure should therefore name its active rows, the
preprocessing, retained axes, and the fraction of active variance
captured. Use distinct symbols for active profiles and supplementary
observations, rather than distinguishing the two roles solely by color.
A line from a plot to a profile is a relationship established by the
experimental key. It is not a regression line, a residual from a fitted
model, a confidence interval, a temporal movement, or a nearest-neighbor
assignment. The panel caption is an integral part of the statistical
result.

The following laboratory uses the registered R01 synthetic datasets. All
numerical panels labeled independent reference are computed in Python
from the registered files; they are not rendered outputs of pcaLab. The
R recipes reproduce analogous analyses in the installed package and must
be executed locally. Component signs may differ without changing the
scientific geometry. No actual agronomic recommendation follows from the
synthetic values.

### Case A. Balanced complete blocks: show both treatments and plots

**Question.** A collaborator asks for a figure showing differences
between five treatment profiles, but wishes to retain the six individual
plots per treatment. Determine whether the desired figure should be
based on all thirty observations or on the five treatment means. The G02
teaching data contain four generic unitless responses and a treatment
and block identifier. The `weight` column is intentionally not a model
weight. We use equal arithmetic weights because the target is the
average of observed plot responses.

Before plotting, inspect the treatment-by-block table. A complete block
structure supports a comparison of treatment means without a change in
the observed mix of blocks, provided the other assumptions of the
analysis are appropriate. It does not eliminate within-treatment
variation. Fit both geometries. In the observation-based solution, all
thirty rows contribute to the eigenvectors; the five mean profiles are
supplementary. In the means-based solution, only five profiles determine
the axes; the thirty plots are supplementary. A reader who observes a
tighter group in the second panel has not thereby established a smaller
biological variance. The scaling and direction of projection have
changed.

\
`d`` ``<-`` ``r09_read``(``"G02"``)`\
`x`` ``<-`` ``r09_matrix``(``d``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)`\
`obj`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``x``, observation_id``=``d``$``observation_id``,`\
`                metadata``=``d``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`des`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``obj``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``d``$``trt``,``d``$``block``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(``des``)``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``obj``,``des``,level``=``"individual"``,ncomp``=``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``obj``,``des``,level``=``"means"``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``i``,view``=``"combined"``,links``=``TRUE``)`\
`b`` ``<-`` `[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``m``,view``=``"combined"``,links``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``a``$``points``$``role``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``b``$``points``$``role``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``axis_labels``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``b``$``axis_labels``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``i``,view``=``"combined"``,links``=``TRUE``,labels``=``"profiles"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``m``,view``=``"combined"``,links``=``TRUE``,labels``=``"profiles"``)``)`\
` `[`pca_plot_experiment_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``m``)``,view``=``"combined"``,links``=``TRUE``,draw``=``TRUE``)`\
`}`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``m``)``)``)`

![Figure R09-32.1. Same trial, different active
geometry.](figuresR09/R09-32-01.svg)

Figure R09-32.1. Same trial, different active geometry.

*Figure R09-32.1. Same trial, different active geometry. G02 circles are
rows, diamonds are means. Each panel uses its own fitted scaling, axes
and variance denominator. Independent Python reference, not evaluated R
output. Source: companion table `data/R09-32-01.csv` in the R09
validation folder.*

The reference variance fractions for the first two components are 74.50%
and 92.37%, respectively. The higher fraction for the profile solution
is unsurprising in this scenario: aggregation changes the variance
structure, and only five profiles are used. It is not evidence that the
means solution is superior for predicting new plots. The two panels
deliberately retain their own coordinate systems. A consistent treatment
palette and a common symbol convention help comparison, but cannot align
eigenvectors or restore the original variance denominator. Report the
difference in the target before commenting on the plots.

#### A second view of the same observations: hulls versus ellipses

A convex hull contains the observed points and minimizes a convex
enclosure. It is sensitive to extreme points and to group size, and is
not a confidence region. A covariance ellipse uses the sample covariance
within the displayed group, with nominal Gaussian content at the chosen
probability level. The axes of the ellipse depend on the eigenvectors of
the two-dimensional within-group covariance; its radii are proportional
to the square roots of its eigenvalues times the square root of the
chi-square quantile. This is a descriptive distributional region, not an
ellipse for the sampling error of the group centroid. If dependence or
non-Gaussian shape is substantial, even the nominal probability-content
interpretation is only a visual convention.

\
`for``(``reg`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``"hull"``,``"ellipse"``)``)`` ``{`\
`  ``q`` ``<-`` `[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``i``,region``=``reg``,mass``=``.95``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``q``$``region_audit``)`\
`  ``if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``i``,region``=``reg``,mass``=``.95``)``)`\
`}`

![Figure R09-32.2. Observed hulls and descriptive 95%
ellipses.](figuresR09/R09-32-02.svg)

Figure R09-32.2. Observed hulls and descriptive 95% ellipses.

*Figure R09-32.2. Observed hulls and descriptive 95% ellipses. G02
individual scores. Solid hulls; dashed covariance ellipses with nominal
Gaussian content, not confidence regions. Independent Python reference,
not evaluated R output. Source: companion table `data/R09-32-02.csv` in
the R09 validation folder.*

The reference hull areas for the five treatments range from
approximately 0.498 to 0.864 squared score units. These values describe
this specific fitted score plane only. An area ratio is not a variance
ratio for the original multivariate data. A group with only two distinct
points, or three points that are collinear, cannot define a
nondegenerate two-dimensional region. Check the returned audit instead
of silently replacing missing regions with circles of arbitrary radius.
For a manuscript, choose one region type and show individual
observations; the overlay here is instructional. A figure with every
ellipse filled opaquely can conceal replications and suggest mutually
exclusive classifications where none exists.

### Case B. Incomplete blocks: profile adjustment and supplementary observations

**Question.** Five plots are absent from the complete G02 layout. G03
contains the remaining twenty-five rows. A raw mean now averages
different mixes of block conditions. Estimate treatment profiles from an
additive fixed model with a treatment and block effect, then display
observed plots in the fitted profile axes. The target is a marginal mean
over the same six block levels with equal weights, rather than a
prediction for a randomly sampled future block. The fixed model is
appropriate for this demonstration because it is identifiable and the
estimand is explicit; it is not a general model choice for all
agricultural trials.

Inspect the design matrix rank and the support for each treatment. A
missing cell is not a zero yield or a zero-valued response. Filling it
with a treatment average would create an artificial observation. The
marginal mean is a linear combination of estimated model coefficients.
When estimability fails, the correct action is to revisit the design or
report unavailable estimates, not to make a visually plausible centroid.
The R package requires an explicit formula and rejects problematic fits;
examine the model diagnostics before PCA.

\
`d3`` ``<-`` ``r09_read``(``"G03"``)`\
`o3`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``r09_matrix``(``d3``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)``,observation_id``=``d3``$``observation_id``,`\
`               metadata``=``d3``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`g3`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``o3``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``d3``$``trt``,``d3``$``block``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``,quietly``=``TRUE``)``)`` ``{`\
`  ``adj`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o3``,``g3``,level``=``"adjusted_means"``,formula``=``~``trt``+``block``,ncomp``=``2``)`\
`  ``pdat`` ``<-`` `[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``adj``,view``=``"combined"``,links``=``TRUE``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``pdat``$``notes``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``pdat``$``points``)`\
`  ``if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``adj``,view``=``"combined"``,links``=``TRUE``,labels``=``"profiles"``)``)`\
`}`

![Figure R09-32.3. Incomplete blocks: adjusted profiles and raw
projections.](figuresR09/R09-32-03.svg)

Figure R09-32.3. Incomplete blocks: adjusted profiles and raw
projections.

*Figure R09-32.3. Incomplete blocks: adjusted profiles and raw
projections. G03: equal-block marginal means from full-rank additive
fixed model; crosses are raw means projected into adjusted axes.
Independent Python reference, not evaluated R output. Source: companion
table `data/R09-32-03.csv` in the R09 validation folder.*

The reference calculation fits each response using a full-rank additive
design matrix and averages its predictions over the complete block grid.
The projected raw mean and adjusted mean differ by 0.036 to 0.239 score
units in the first two dimensions across the five treatments. T3 has the
largest reference displacement. The crosses in the panel depict
projected unadjusted means; the diamonds are adjusted profiles. The raw
observations themselves have not been adjusted, and their distances to
the fitted profile include block variation and other departures from the
model. A caption such as “residual variability around adjusted
treatments” would therefore be misleading. For model-effect
decomposition and augmented score representations, refer to the ASCA
tutorials, which distinguish reference matrices and residual terms.

If random effects are required, the existing adjusted-means
implementation supports a restricted mixed-model scope, not all
conceivable covariance structures. The model-specific uncertainty of
each estimated mean is also not the uncertainty of the PCA axes; the
latter requires propagating the sampling mechanism through the full
pipeline. Do not add confidence ellipses using unadjusted row covariance
as a substitute. A distinct inferential analysis may be needed for
treatment contrasts, and the exploratory multivariate display should
remain labeled as such.

### Case C. Repeated measurements and nonlinear preprocessing

**Question.** In G06, twelve synthetic plots are measured on five
occasions. A line through all observations belonging to a treatment
would join unrelated experimental units and misrepresent their
histories. Instead draw plot-specific trajectories in a common fitted
geometry, order observed times within each plot and mark the first and
last measured occasions. The PCA itself is descriptive of all sixty
rows. It does not adjust for the repeated-measure dependence or estimate
a treatment-by-time interaction. If the research question is a treatment
effect over time, use a suitable repeated-measures model and treat this
figure as complementary exploration.

\
`d6`` ``<-`` ``r09_read``(``"G06"``)`\
`vs`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``,``"height_cm"``,``"leaf_N_g_kg"``,``"leaf_P_g_kg"``)`\
`o6`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``r09_matrix``(``d6``,``vs``)``,observation_id``=``d6``$``observation_id``,`\
`               metadata``=``d6``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"plot"``,``"day"``)``]``)`\
`g6`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``o6``,``"trt"``,design``=``"repeated"``,unit``=``"plot"``,time``=``"day"``)`\
`f6`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o6``,``g6``,ncomp``=``2``)`\
`q6`` ``<-`` `[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``f6``,view``=``"observations"``,trajectory``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``q6``$``trajectories``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``q6``$``notes``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``q6``$``trajectories``)``==``48L``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``f6``,view``=``"observations"``,trajectory``=``TRUE``)``)`

![Figure R09-32.4. Repeated observations: plot-specific
trajectories.](figuresR09/R09-32-04.svg)

Figure R09-32.4. Repeated observations: plot-specific trajectories.

*Figure R09-32.4. Repeated observations: plot-specific trajectories.
G06, squares mark first occasion and triangles mark last. Lines connect
observed times in the same plot. Independent Python reference, not
evaluated R output. Source: companion table `data/R09-32-04.csv` in the
R09 validation folder.*

There are forty-eight successive observed-time segments, four per plot.
Unequal observation spacing is possible in real longitudinal data; a
line is not evidence of a continuous measured path. If a plot lacks the
intermediate observation at day 40, a line from day 20 to day 60 spans
an unobserved interval. A caption should disclose that convention, or
the analyst should break the line if continuity is not justified. The
API rejects repeated unit/time keys. Resolve duplicate records through a
documented measurement-level decision before calling a trajectory
routine. Never change the identifiers merely to bypass this protection.

The second part of this case concerns a different source of graphical
ambiguity. G01 is a small independent-unit trial with positive
responses. Under an affine preprocessing transformation, the score
centroid of a group equals the projection of its raw arithmetic mean if
weights and grouping are identical. Under `log1p`, the mean of
transformed values need not equal the transformation of the mean. The
log transformation is concave on its valid domain; Jensen’s inequality
makes the difference predictable in transformed coordinates, although
the direction after rotation depends on the loadings. The displayed
score centroids and projected means answer different questions about the
original response profiles.

\
`d1`` ``<-`` ``r09_read``(``"G01"``)`\
`o1`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``r09_matrix``(``d1``,``vs``)``,observation_id``=``d1``$``observation_id``,`\
`               metadata``=``d1``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``)``]``)`\
`g1`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``o1``,``"trt"``)`\
`f1`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o1``,``g1``,transform``=``"log1p"``,ncomp``=``2``)`\
`p`` ``<-`` `[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``f1``,view``=``"combined"``,profile``=``"projected_mean"``)`\
`c`` ``<-`` `[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``f1``,view``=``"combined"``,profile``=``"score_centroid"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``points``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``c``$``points``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``f1``,view``=``"combined"``,profile``=``"projected_mean"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``f1``,view``=``"combined"``,profile``=``"score_centroid"``)``)`\
`}`

![Figure R09-32.5. Nonlinear preprocessing changes the centroid
identity.](figuresR09/R09-32-05.svg)

Figure R09-32.5. Nonlinear preprocessing changes the centroid identity.

*Figure R09-32.5. Nonlinear preprocessing changes the centroid identity.
G01 log1p PCA; diamonds: transformed original means; crosses: means of
transformed projected rows. Connecting lines are differences, not
uncertainty. Independent Python reference, not evaluated R output.
Source: companion table `data/R09-32-05.csv` in the R09 validation
folder.*

The reference displacements are small but nonzero, ranging from
approximately 0.009 to 0.080 score units. The inset displays the
difference vector on a magnified scale. Magnification is explicitly
labeled, so the main panel still communicates the overall geometry. This
example is valuable precisely because a plot alone can hide a
scientifically meaningful difference in definitions. When deciding which
profile to plot, select the definition that corresponds to the estimand
and state it in the caption.

### Five solved exercises

**Exercise 1. Active sample size.** A complete trial has eight
treatments, five plots per treatment, and twelve responses. The first
two individual PCs explain 58% and the first two mean-profile PCs
explain 81%. Which analysis has forty active rows? What is the maximal
rank for the centered means PCA? Can the greater fraction establish
better treatment discrimination?

**Solution.** The individual solution has forty rows. The mean solution
has eight, and its centered rank cannot exceed seven or the number of
nonconstant independent response columns. The fractions refer to
different matrices, so comparing their magnitudes as measures of
inferential performance is invalid. If discrimination is the goal,
design a validation exercise with held-out units or appropriate
inferential contrasts. A plot of eight diamonds and forty supplementary
circles can communicate treatment profiles, provided the caption
specifies that only the diamonds determined the eigenvectors.

**Exercise 2. Affine projection.** Suppose two rows are $`(2,4)`$ and
$`(6,8)`$. With fixed center $`(1,2)`$, scale $`(2,2)`$, and first
direction $`(1,1)/\sqrt{2}`$, calculate the two scores and the projected
mean.

**Solution.** The standardized rows are $`(0.5,1)`$ and $`(2.5,3)`$, so
the scores are $`1.5/\sqrt{2}`$ and $`5.5/\sqrt{2}`$. Their mean is
$`3.5/\sqrt{2}`$. The raw mean is $`(4,6)`$, standardized to
$`(1.5,2)`$, giving the same score. The result follows from linearity of
the fixed affine map and fails in general when nonlinear transformation
is inserted before centering. It also assumes the same group weights are
used in both averages.

**Exercise 3. Degenerate geometry.** A treatment has only three
displayed scores, $`(0,0)`$, $`(1,1)`$ and $`(2,2)`$. Should an ellipse
be drawn? Would jittering the scores solve the statistical issue?

**Solution.** Their centered two-dimensional covariance is rank one; no
nondegenerate ellipse exists. A convex hull has zero area. Jitter may
help display exactly overlapping points when clearly labeled, but it
must not be used to estimate covariance or construct a false region.
Draw the points and report the region as unavailable. Inspect
`region_audit` and the underlying input identities. The remedy is not to
generate unobserved variation.

**Exercise 4. Missing block cell.** In an incomplete-block experiment,
the researcher wants to connect each observed plot to its fitted
treatment marginal mean and label the line a model residual. Is that
correct?

**Solution.** No. The segment in a frozen PCA plane compares a raw
supplementary observation with a projected adjusted profile. The fitted
residual for the plot would be the observed response minus its model
prediction at its actual block and covariate settings, possibly
transformed in a specifically defined reference geometry. The distance
to the marginal profile has a different interpretation. Label the line
as a profile link; use model residuals from the appropriate model for
residual diagnosis.

**Exercise 5. Trajectory audit.** Four plots are each measured at days
0, 20 and 40. One plot is missing its day-20 record. How many
observed-time segments should be plotted if successive observed
occasions are connected? What should happen if a second day-40
measurement is present under the same plot identifier?

**Solution.** The three complete plots contribute six segments, and the
incomplete one contributes one, totaling seven. Its segment spans days 0
to 40 and must not be treated as interpolation or a measured
intermediate state. The duplicate time key must be resolved according to
the measurement design. If the rows are technical replicates, aggregate
only under a justified policy and preserve the raw records. If they are
different experimental units, restore the correct unit identifier rather
than inventing a different time.

### Manuscript workflow and reviewer checks

For submission, retain a data table with observation IDs and group IDs
alongside each plot. Save both the figure and the numerical layer
returned by the corresponding plot-data function. Verify the legend
against a known small dataset: reorder the rows before constructing
metadata and check that each line still connects its correct treatment.
Compare full versus selected components only through a separate
numerical assessment; a two-dimensional projection necessarily omits
variation. Use a consistent palette across separate panels by retaining
the same category order, but do not imply an axis alignment that was
never computed.

A suitable methods statement for Case A is: “We performed centered,
scaled PCA separately on the observation matrix and the treatment-mean
matrix. In each analysis, the other representation was projected into
the frozen coordinate system. Treatment colors were retained across
panels; active and supplementary points were distinguished by symbol.
Regions described observed dispersion, not confidence limits.” Add the
actual response variables, sample sizes and missingness policies from a
real study rather than copying the synthetic details.

A reviewer should be able to reconstruct the score axes from the
reported preprocessing, distinguish descriptive regions from sampling
uncertainty, find the unit of each trajectory, and reproduce the profile
links. The audit must also test failure paths: a constant response, too
few retained dimensions, a duplicate unit/time key, unavailable adjusted
means, and a requested region with zero rank. A successful rendering of
a figure does not establish that its scientific interpretation is
correct.

### Advanced laboratory: reconstruct the visual layers independently

#### Verify the experimental key, not just the row count

A figure can contain the expected number of circles and diamonds yet
connect every circle to the wrong diamond. This error can arise when a
data frame of metadata is joined by row position after sorting the
response matrix. The appropriate test starts with observation
identifiers. Retain a copy of the mapping from each original observation
to its treatment. Then compare every point and every link with the
metadata or with the aggregate mapping. Do not infer the membership of a
point from its color, and do not reconstruct the treatment from a
partial substring of an identifier if a declared treatment column
exists. The latter shortcut often works for instructional names like
T1_P1 and fails for actual accession identifiers.

\
`# Repeat Case A first if opening this block in a new R session.`\
`q`` ``<-`` `[`pca_experiment_plot_data`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)`(``m``,view``=``"combined"``,links``=``TRUE``)`\
`pts`` ``<-`` ``q``$``points`\
`obs`` ``<-`` ``pts``[``pts``$``role``==``"Supplementary observations"``,,drop``=``FALSE``]`\
`pro`` ``<-`` ``pts``[``pts``$``role``==``"Active mean profiles"``,,drop``=``FALSE``]`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``obs``)``==`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``, `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``pro``)``==`[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``d``$``trt``)``)``,`\
`          `[`setequal`](https://rdrr.io/r/base/sets.html)`(``obs``$``id``,``d``$``observation_id``)``, ``!`[`anyDuplicated`](https://rdrr.io/r/base/duplicated.html)`(``pts``$``id``)``)`\
`L`` ``<-`` ``q``$``links`\
`from`` ``<-`` `[`match`](https://rdrr.io/r/base/match.html)`(``L``$``id``,``pts``$``id``)``; ``to`` ``<-`` `[`match`](https://rdrr.io/r/base/match.html)`(``L``$``target_id``,``pts``$``id``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``!`[`anyNA`](https://rdrr.io/r/base/NA.html)`(``from``)``,``!`[`anyNA`](https://rdrr.io/r/base/NA.html)`(``to``)``,`\
`          `[`all`](https://rdrr.io/r/base/all.html)`(``pts``$``cell``[``from``]``==``pts``$``id``[``to``]``)``,`\
`          `[`all`](https://rdrr.io/r/base/all.html)`(``pts``$``category``[``from``]``==``pts``$``category``[``to``]``)``,`\
`          `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``L``$``x``,``pts``$``x``[``from``]``)``)``,`\
`          `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``L``$``xend``,``pts``$``x``[``to``]``)``)``)`

This check deliberately verifies endpoints as well as membership. A link
is a data layer, not a drawing instruction detached from its data. In a
multi-factor experiment the category shown by color can be coarser than
the profile key. For instance, color might identify nitrogen dose while
the active profiles represent nitrogen-by-water combinations. In that
situation matching only the color is insufficient: the `cell` key must
match the target profile’s identity. The role check remains meaningful
in both cases. The actual plot data returned by the installed package
may reveal that a selected grouping is incompatible with the requested
profile view; report the error rather than altering the group variable
silently.

#### Audit scale, signs and coordinates in numerical comparison

A fixed score geometry is determined by the fitted transformation,
center, scale and eigenvectors. When comparing a pcaLab score export
with an independent [`prcomp()`](https://rdrr.io/r/stats/prcomp.html)
result, align the whole axis sign before comparing coordinates. A simple
rule for a well-separated component is to take the sign of the dot
product of the loading vectors. Apply that same sign to all scores and
supplemental points, not just to selected observations. In a
repeated-eigenvalue subspace, individual axis alignment is generally
insufficient. Compare projection matrices or principal angles, then
report the nonidentifiability of individual directions. A plotting
discrepancy caused solely by a sign reversal is not an estimator
failure; a discrepancy caused by a different scale or wrongly joined
rows is material.

\
`X`` ``<-`` ``r09_matrix``(``d``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)`\
`ref`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X``,center``=``TRUE``,scale.``=``TRUE``,rank.``=``2``)`\
`# Compare explained variance under the same full denominator.`\
[`print`](https://rdrr.io/r/base/print.html)`(``ref``$``sdev``^``2``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``ref``$``sdev``^``2``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``i``$``variance_explained``)`\
`# Reconstruct the projected arithmetic means from the reference geometry.`\
`M`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``X``,``d``$``trt``)``/`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``d``$``trt``)``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(`[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``X``,``d``$``trt``)``)``]``)`\
`Mref`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``ref``,``M``)`\
`T`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``ref``,``X``)`\
`cent`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``T``,``d``$``trt``)``/`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``d``$``trt``)``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(`[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``T``,``d``$``trt``)``)``]``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``Mref``)``,`[`unname`](https://rdrr.io/r/base/unname.html)`(``cent``)``,tolerance``=``1e-10``)``)``)`

The direct reference calculation uses an affine transformation, so the
projected mean and centroid coincide to numerical precision. The test is
useful even without pcaLab because it establishes the expected
mathematical identity on a known input. When used for validation,
compare these direct scores with the returned keyed profile table after
alignment and matching IDs. Do not assume that all package output fields
use the same variance normalization as a third-party package without
reading their contracts. The first two reference directions retain the
full sample’s variance denominator. If an implementation instead
normalizes only the selected eigenvalues, the displayed percentages
would not mean the same thing, and a value of 100% in every two-axis
panel would be misleading.

#### What an adjusted-means plot does not display

In Case B, fitting an additive model separately for each response gives
a common target block distribution for each treatment marginal mean.
However, the observed raw points still come from actual blocks. The
model-based profile could be in a region of the score plane containing
few observed points if the target covariate distribution differs from
the observed treatment-specific distribution. This is not necessarily an
error; it reflects the estimand and support. It becomes a concern if the
model extrapolates into combinations unsupported by the data, if the
model is rank-deficient, or if interactions are ignored. A report should
include the design cross-tabulation, the formula, any marginal weights
or reference covariate values, and an assessment of estimability. The
score display is secondary to these decisions.

A useful contrast is between three objects: raw means projected into
adjusted axes, adjusted means determining those axes, and raw
observations projected into adjusted axes. The difference of the first
two compares estimators under a common frozen geometry. The cloud of raw
points depicts individual plot variation expressed in that geometry. A
residual plot would require subtracting fitted values at the observed
design settings, using an appropriate transformation and covariance
reference. Do not collapse these three objects into one legend item
called “adjusted data.” The R09 independent figure has three distinct
symbols specifically to make this distinction visible. The native R plot
uses active adjusted profiles and raw supplemental observations; if
projected raw means are added as a custom layer, calculate them
separately under the same frozen transform, as in the Python script, and
document their definition.

#### Choosing a figure for a scientific objective

If the purpose of the analysis is exploratory screening of genotypes for
variation among individual plants, show all individual rows in their
fitted geometry and perhaps use the supplementary treatment profiles as
a visual summary. If the purpose is comparison of typical treatment
profiles, define the appropriate treatment means or marginal means and
fit the PCA at that level. If the objective is a model-based treatment
effect after accounting for blocks or other factors, an ASCA or
model-adjusted decomposition may be more suitable than a plain means
PCA. The choice between these alternatives is scientific, not an
automatic decision based on which plot separates colors most clearly.

For a trial in multiple environments, it may be useful to project
environment-specific treatment profiles into a common reference
geometry. This requires a clear reference fit and a compatible
transformation; refitting independently within each environment and
connecting points across environments is not a trajectory in a single
coordinate system. Different environments may also have missing
treatments or distinct units. A defensible comparison can use separate
panels with clearly labeled independent geometry, or a frozen reference
fit with identified supplementary profiles and a report of projection
diagnostics. Do not imply that the separation of treatment points in
separately fitted panels measures genotype-by-environment interaction.
That inference requires an appropriate model or validation.

For longitudinal studies, plot units rather than an unqualified pooled
treatment line when the objective is individual trajectories. If a
treatment trajectory is intended to show an average time profile,
calculate it from a defined set of comparable time points and weights. A
mean path may hide opposing individual responses; show individual paths
or their distribution alongside it. If the experiment loses units at
later times, the set of units contributing to each mean may change. The
apparent motion of the treatment average can then partly reflect
attrition rather than a within-unit change. A data table of visit counts
and the missingness pattern belongs beside that plot.

#### Figure export and audit checklist in practice

The local style object specifies intended physical dimensions and raster
resolution; it does not change the numerical coordinates. Use a figure
size that preserves legible symbols and labels after reduction to the
journal column width. At an 85 mm column width, thirty individual point
labels may be illegible even though they fit a screen. Use profile
labels only, preserve plot IDs in the numerical companion table and
provide an interactive version or appendix if individual identities are
necessary. A double-column layout can accommodate side-by-side
geometries; the caption should state explicitly that the axes were
fitted separately. Apply the same point-role legend to both panels and
ensure that a grayscale print still distinguishes circles from diamonds.

\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` ``style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``,legend_position``=``"bottom"``,dpi``=``600``)`\
` ``fig`` ``<-`` `[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``m``,view``=``"combined"``,links``=``TRUE``,labels``=``"profiles"``,style``=``style``)`\
` ``target`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"R09_experimental_scores_"``,fileext``=``".pdf"``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``fig``,``target``,style``=``style``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``target``,style``=``style``)``)`\
` `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``q``$``points``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(`[`tempdir`](https://rdrr.io/r/base/tempfile.html)`(``)``,``"R09_points.csv"``)``,row.names``=``FALSE``)`\
` `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``q``$``links``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(`[`tempdir`](https://rdrr.io/r/base/tempfile.html)`(``)``,``"R09_links.csv"``)``,row.names``=``FALSE``)`\
`}`

A passing file audit does not verify the scientific roles of points,
links, and regions. Conversely, a numerically valid table can be
rendered with misleading axis limits or an unreadable legend. Inspect
both layers. The source figure should retain a vector format when
possible, while an exported raster copy may be necessary for a journal.
Use a fixed aspect ratio when Euclidean geometry is part of the
interpretation. If a panel is stretched disproportionately, its visual
distances and ellipse shapes will be distorted even if the data are
numerically correct. Compare the rendered file with the stored layer
tables, checking identities, axes, and the physical appearance at the
intended publication size.

### Extended methods workshop: selecting the active unit and weights

#### The weight is part of the scientific definition of a profile

In the G02 registry, the additional weight column is an illustrative
positive quantity. Using it changes the treatment profile from an
equally weighted arithmetic mean to a weighted average. If the observed
response vectors for treatment $`g`$ are $`x_i`$ and their weights are
$`w_i`$, its weighted profile is the sum of the weighted vectors divided
by the sum of weights. Multiplying every weight within a treatment by
the same positive constant leaves that treatment profile unchanged. The
subsequent PCA on profiles gives equal weight to each active profile in
the implementation considered here. This is not a weighted PCA in which
a treatment with many observations contributes more heavily to the
spectral decomposition. The two weighting operations are conceptually
distinct and answer different questions.

For example, if each plot has the same area, equal weights describe the
average measured plot. If harvested areas vary and the response is a
yield expressed per unit area, an area-weighted average may instead
target the combined production per unit area, depending on the sampling
design. A precision weight would require a different justification based
on the measurement variance. None of these interpretations follows from
the mere existence of a column named `weight`. A weight may have been
designed for another analysis, may represent a probability sampling
adjustment, or may have no physical meaning at all. The G02 example
explicitly treats its weights as arbitrary positive teaching values. Do
not use them to draw agronomic conclusions about measurement precision.

\
`# Case A data and design.`\
`w`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(``d``$``weight``,``d``$``observation_id``)`\
`wm`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``obj``,``des``,level``=``"weighted_means"``,weights``=``w``,ncomp``=``2``)`\
`wm2`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``obj``,``des``,level``=``"weighted_means"``,weights``=``10``*``w``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``simple``=``m``,weighted``=``wm``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``weighted``=``wm``,scaled_weights``=``wm2``)``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  `[`pca_plot_experiment_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``simple``=``m``,weighted``=``wm``)``,`\
`                              view``=``"combined"``,links``=``TRUE``,draw``=``TRUE``)`\
`}`

This local exercise compares two choices of profile, then tests the
invariance to a common rescaling of weights. Do not assume that the
absolute values of the weights determine the magnitude of the PC scores.
A normalized weighted mean depends on relative weights within the same
aggregation group. The associated PCA still uses the profile matrix and
its fitted center and scales. The comparison of the two weight-scaled
fits should therefore show the same subspace up to numerical precision,
while the comparison of simple and weighted means can show a difference.
Any discrepancy between implementations should be investigated using the
stored aggregate table before interpreting the figure.

A useful hand calculation involves two replicate values of 4 and 8 for a
response. The ordinary mean is 6. With respective weights 1 and 3, the
weighted mean is 7. Changing the weights to 10 and 30 leaves the
weighted mean at 7. But a researcher who actually intends to give the
second replicate three times the influence in an individual-level PCA is
asking a different statistical question: the covariance structure itself
would have to reflect those weights. Aggregating first removes
within-profile variation before estimating the axes. The weighted
profile figure should be labeled according to the operation that was
actually performed.

#### Experimental units with unequal numbers of measurements

An additional ambiguity arises when multiple observations are recorded
from the same experimental unit within an aggregation group. Suppose a
treatment has two plots. Plot A has one measurement of 2, and plot B has
three measurements of 8, 10 and 12. A simple mean across the four
recorded rows is 8. A mean across the two plot-level averages is 6,
because the second plot’s mean is 10 and both plots receive equal
weight. The first quantity describes the average recorded row; the
second describes the average sampled plot. Which is scientifically
appropriate depends on the protocol and target. Treating the four rows
as four independent plots would overrepresent plot B and change the
sampling interpretation.

The package asks the analyst to select a unit policy when repeated
measurements or subsampling create ambiguity. For the G06
repeated-measure dataset, the normal time-specific profile retains
treatment and time in its aggregation key. Since each plot contributes
at most one row at a given occasion, a mean within a treatment-by-time
cell has a different interpretation from a mean over the entire study.
The analyst should avoid averaging across all times without specifying a
longitudinal summary. For a time-integrated physiological outcome, a
scientifically defined area under the response curve might be
appropriate; for a terminal yield, the final occasion might be the
relevant response. A generic average over irregularly spaced visits is
not automatically either of those quantities. Compute the chosen summary
explicitly and document missingness before performing PCA on that
summary.

#### Distinguish group spread from uncertainty of the mean

A common request is to draw “95% confidence ellipses” around treatments
in an exploratory biplot. This wording may refer to at least three
different regions: an observed convex hull, a descriptive
probability-content ellipse for individuals, or a confidence region for
a treatment centroid. Their construction and interpretation differ. The
descriptive covariance ellipse of Case A uses individual-score
covariance and does not divide by the group sample size to estimate the
covariance of a mean. Under independent observations from a multivariate
normal distribution and a fixed known score geometry, the uncertainty of
the mean shrinks with increasing sample size. If the PCA axes are
themselves estimated using the same data, additional uncertainty arises.
If the observations are blocked or repeated, simple independent-row
formulas for the centroid are inappropriate. A region intended for
inference must propagate the appropriate source of variation and state
the conditions under which its coverage has been evaluated.

Imagine the same observed score distribution sampled from four and forty
independent plots. A descriptive dispersion ellipse could have similar
size in the two samples because it summarizes population spread, while a
centroid confidence region would normally be narrower with forty
independent plots, all else equal. A graph labeling descriptive ellipses
as confidence regions would therefore miscommunicate the gain in
precision. Under correlated observations, the effective information may
increase much less than the row count suggests. The current graphical
API intentionally distinguishes these concepts: the region argument
produces an enclosure or descriptive ellipse, not a calibrated
confidence ellipse for a treatment mean. For uncertainty of
contributions or subspaces, use the separate bootstrap machinery with
the appropriate sampling plan.

#### Build a reviewer-ready data package for experimental figures

For each panel, include the original data source and response variable
dictionary, the exact active-row definition, the fitted preprocessing
specification, the retained eigenvalues and variance percentages, the
observation-to-profile mapping, and all coordinates used to draw marks.
For separate geometries, use distinct panel identifiers so a reviewer
can reproduce each set of coordinates from its own fit. The companion
table should not mix scores from different fits without an explicit
geometry column. A reviewer who receives only a CSV with two score
columns and treatment names cannot know whether the axes were fitted to
means or to observations. If the figure involves adjusted profiles,
include the model formula and estimated profile table before PCA. If it
involves a nonlinear transform, state whether a mean was computed before
or after transformation and which of the two profiles was displayed.

For the G02 reference, verify the correspondence between the independent
panel table and the original registry: each panel has thirty observation
IDs and five treatment IDs. The active role differs by panel. For G03,
the numerical table has twenty-five supplementary raw observations, five
active adjusted profiles and five projected raw means. This permits an
independent reviewer to calculate the raw-adjusted displacement for each
treatment without estimating it from the printed panel. For G06, the
path table retains plot identity and day so the line segments can be
reconstructed by sorting within units. For G01, the displacement is
explicitly defined as projected raw mean minus centroid of projected
observations. These data-layer distinctions are as important as the
appearance of the SVG files.

At the analysis stage, decide which visual role is essential and which
can be deferred to a supplement. A figure comparing every treatment’s
weighted and unweighted mean, individual observations, fitted profiles,
hulls and trajectories in one panel is likely to obscure the actual
question. A concise primary figure can show a combined means and
observations view, while a supplementary panel reports alternative
profile definitions, regions or time-specific analyses. The data tables
and scripts make the alternatives reproducible without forcing every
representation into one image. A scientific conclusion should survive
the removal of decorative layers; if the conclusion depends on a
particular palette, label placement or clipping of an extreme
observation, inspect the numerical analysis again.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v08-tours-publication-reporting` and the
integrated tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).
