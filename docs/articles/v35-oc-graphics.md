# Ovalles-Collins graphics and selection trajectories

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

![Ovalles–Collins graphics: scientific teaching infographic, diagram and
interpretation guide.](figures09D/pcaLab_35.svg)

Ovalles–Collins graphics: scientific teaching infographic, diagram and
interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A threshold plot should display a component-specific line, because a
fixed cutoff on correlations translates into different eigenvector or
contribution thresholds for different eigenvalues. A sensitivity
trajectory shows how selection changes as the cutoff increases. A
frequency heatmap represents bootstrap outcomes, not the original
deterministic decision.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on ovalles-collins graphics and selection
trajectories; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Ovalles-Collins graphics: observed selection and bootstrap sensitivity

The original criterion uses the strict absolute eigenvector threshold,
with a default cutoff of 0.50. The package extension permits 0.50–0.70.
The contribution-scale threshold is 100 times the squared eigenvector
threshold. In correlation PCA the equivalent correlation-scale cutoff is
fixed. These are descriptive selection rules, not hypothesis tests.

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, scale``=``TRUE``, ncomp``=``2``)`\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``)`\
[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``, ``"threshold"``, metric``=``"contribution_pct"``, cutoff``=``.60``, style``=``style``)`\
[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``, ``"persistence"``, scope``=``"variable"``)`\
[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``, ``"count"``)`\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``, ``"iid"``, confirm``=``TRUE``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan``, nboot``=``1000``, seed``=``123``)`\
`o`` ``<-`` `[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(`[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``)``, step``=``.01``)`\
[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``o``, ``"frequency"``)`\
[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``o``, ``"trajectory"``, scope``=``"variable"``, rule``=``"any"``)`\
[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``o``, ``"eligibility"``, cutoff``=``.60``)`\
[`pca_plot_oc_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``Observed``=``f``, Bootstrap``=``o``)``, type``=``"margin"``, cutoff``=``.60``)`

The shaded threshold band represents conditional percentile limits of
the threshold itself, not uncertainty of the observed contribution. On
the contribution scale, the endpoints are transformed from the original
threshold percentiles; interpolation means they need not equal newly
computed percentiles of transformed draws. Use
[`pca_plot_variable()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)
for contribution intervals. Open symbols identify insufficient support;
unavailable frequencies are not zero. Bootstrap cutoff-specific plots
require a stored grid value. The step curves display the evaluated grid
rather than exact transition points. Joint summaries use the common
eligible draws of all requested axes. Independent panels do not imply
matched components across fits.

### A small verification: Component-specific threshold

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`lambda`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``2.4``,``.9``,``.5``)`\
`100``*``.5``^``2``/``lambda`

### Applied agronomy exercise

Compare thresholds at 0.50 and 0.70 using the same fitted object.
Display the same decisions in absolute eigenvector and percentage
contribution scales. For bootstrap output, request a cutoff that is
present in the grid and compare the observed decision with the frequency
and the margin interval.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

The interval of a threshold is not an interval of an individual
contribution. Nonlinear transformation of interpolated quantiles may
differ from recomputation on transformed draws. Frequency cells with
insufficient support require visible diagnostics. Do not equate
persistence over cutoffs with sampling stability.

### Worked threshold in three coordinate systems

Suppose a unit eigenvector coefficient equals 0.40 on a component with
eigenvalue 2. The component contribution is 16%, while the absolute
correlation loading in standardized PCA is about 0.5657. At cutoff 0.50
the strict eigenvector threshold is about 0.3536, equivalent to 12.5% on
the contribution scale. At cutoff 0.70 the coefficient threshold is
about 0.4950, equivalent to 24.5%. Thus the variable passes only the
first of the two illustrative cutoffs.

| Cutoff | Absolute eigenvector limit | Contribution limit (%) | Decision     |
|-------:|---------------------------:|-----------------------:|--------------|
|   0.50 |                     0.3536 |                  12.50 | Selected     |
|   0.70 |                     0.4950 |                  24.50 | Not selected |

![Analytically computed contribution thresholds for three positive
eigenvalues.](figures09B/oc-threshold.svg)

Analytically computed contribution thresholds for three positive
eigenvalues.

The curve for each eigenvalue increases with the cutoff. A weak
eigenaxis can have a very high threshold: if the contribution threshold
exceeds 100%, no unit eigenvector coefficient can satisfy it. This is an
algebraic consequence of the rule, not a reason to alter the cutoff
until a variable is selected. The analyst should disclose the range
considered and retain the original continuous margin alongside the
binary selection.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_oc_plot_data()`

Prepare keyed selection, sensitivity and uncertainty tables without
refitting.

\
[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``object``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"threshold"``, ``"margin"``, ``"selection"``,`\
`  ``"persistence"``, ``"trajectory"``, ``"frequency"``, ``"eligibility"``, ``"count"``)``,`\
`  components ``=`` ``NULL``, cutoff ``=`` ``0.50``,`\
`  metric ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"abs_eigenvector"``, ``"contribution_pct"``, ``"abs_correlation"``)``,`\
`  scope ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"axis"``, ``"variable"``)``, rule ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"any"``, ``"all"``)``,`\
`  step ``=`` ``0.01``, max_cells ``=`` ``250000L``)`

- **object:** Classical correlation PCA fit or result of pca_boot_oc().

- **type:** Graphical view. Threshold and margin require axis scope.
  Persistence and count require an original fit; frequency and
  eligibility require bootstrap results.

- **components:** Strictly increasing available axis indices, or NULL
  for all. Joint bootstrap summaries require all axes originally
  requested.

- **cutoff:** Fixed-view cutoff in \[0.50, 0.70\]. Must exactly match a
  stored grid value for bootstrap results.

- **metric:** Threshold display scale: absolute unit eigenvector,
  percent contribution or absolute correlation.

- **scope:** Per-axis or joint variable summary.

- **rule:** Joint selection rule, any or all axes.

- **step:** Grid increment for deterministic sensitivity, ignored for
  bootstrap results.

- **max_cells:** Maximum output rows.

**Returns:** List with data, type, metric, notes, bootstrap flag and
threshold table where applicable.

Original selection uses the strict rule from Ovalles and Collins (1988),
DOI 10.2136/sssaj1988.03615995005200050042x. Threshold limits on the
contribution scale are monotone transformations of the eigenvector
threshold percentiles. With interpolated type-7 quantiles, these
transformed bounds need not equal quantiles recalculated on the
transformed draws. They are not intervals of variable contribution.
Bootstrap original magnitudes are recovered algebraically from stored
original margin and threshold; the stored strict selection is preserved.
Frequencies are conditional on eligible draws and not p-values. Missing
frequencies remain missing; insufficient intervals are suppressed.
Persistence measures continuous interval length, not probability.
Trajectories connect grid decisions by steps, not exact critical
locations between grid points.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``f``,``"threshold"``,metric``=``"contribution_pct"``)`\
[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``f``,``"persistence"``,scope``=``"variable"``)`\
[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``f``,``"trajectory"``,step``=``.05``)`

#### `pca_plot_oc()`

Build scientific plots of deterministic and bootstrap Ovalles-Collins
summaries.

\
[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``object``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"threshold"``, ``"margin"``, ``"selection"``,`\
`  ``"persistence"``, ``"trajectory"``, ``"frequency"``, ``"eligibility"``, ``"count"``)``,`\
`  ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``)`

- **object:** Input accepted by pca_oc_plot_data().

- **type:** Graphical view.

- **…:** Arguments to pca_oc_plot_data().

- **style:** Local editorial style.

**Returns:** A ggplot object.

Threshold plots show original points and threshold lines; shading
denotes threshold uncertainty, not contribution uncertainty. Margin
plots show conditional percentile intervals when eligible. Frequency and
support heatmaps distinguish missing cells from zero values. Open
symbols denote insufficient support. Trajectories show the evaluated
grid only.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`  `[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"threshold"``,cutoff``=``.6``)`\
`  `[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"trajectory"``)`\
`  `[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"persistence"``)`\
`}`

#### `pca_plot_oc_compare()`

Compare original and bootstrap graphics or different PCA levels using
independent panels.

\
[`pca_plot_oc_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md)`(``objects``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  draw ``=`` ``FALSE``, ncol ``=`` ``2L``)`

- **objects:** Uniquely named list of at least two fits or bootstrap
  summaries.

- **…:** Common arguments to pca_plot_oc().

- **style:** Editorial style.

- **draw:** Draw panels on the current device.

- **ncol:** Number of columns.

**Returns:** Named list of ggplots, invisibly if draw is TRUE.

Axes are not automatically matched; their scientific targets and scales
may differ.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`  ``g`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``1``:``100``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`  `[`pca_plot_oc_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``full``=``f``,subset``=``g``)``)`\
`  `[`pca_plot_oc_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``full``=``f``,subset``=``g``)``,type``=``"margin"``)`\
`  `[`pca_plot_oc_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``full``=``f``,subset``=``g``)``,type``=``"persistence"``)`\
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

## Expanded scientific tutorial: Ovalles–Collins graphics (R09)

### Separate a magnitude rule from statistical inference

Ovalles and Collins (1988) proposed a criterion for selecting variables
from the coefficients of principal components in a soil variability
study. In the geometry of centered, standardized classical PCA, the
original cutoff is $`0.5/\sqrt{\lambda_j}`$ for the absolute eigenvector
coefficient of component $`j`$. The pcaLab implementation preserves the
original strict inequality and extends the numerator to a configurable
value between 0.50 and 0.70. The extension is a package design choice,
not a claim that the original article proposed a continuum of cutoffs or
a bootstrap test.

The relationship $`r_{ij}=\sqrt{\lambda_j}v_{ij}`$ makes the rule
equivalent to $`|r_{ij}|>c`$ under the required correlation PCA
geometry. Here $`v_{ij}`$ is the unit eigenvector coefficient and $`c`$
is the selected magnitude cutoff. The threshold in coefficient units
depends on the component eigenvalue. The corresponding threshold in
percentage contribution units is $`100c^2/\lambda_j`$. The cutoff in
absolute correlation units is constant at $`c`$. A graphic must never
draw a coefficient-unit threshold across a chart whose values are
expressed as contributions or correlations. Numerical transformations of
the same rule are useful checks, not independent criteria that should be
combined as three votes.

The interpretation of the rule is descriptive. It does not yield a
p-value, control a false discovery rate, establish the significance of a
variable, or demonstrate that removing a variable preserves predictive
ability. A correlation of a variable with a component containing that
same variable is not an ordinary external predictor-response
correlation. Data-driven selection of components, transformations and
cutoffs can also influence the observed decisions. The rule is useful
for transparent interpretation provided its scale, geometry, sign
convention and sensitivity are reported.

This chapter uses independent numerical references on the G07 synthetic
nutrient dataset and additional local R exercises. The references share
the same sample and iid bootstrap as the variable-graphics chapter, so
they can be compared by variable and component. They are not R execution
results and do not demonstrate the coverage of the package’s intervals.
The implementation restricts the rule to classical correlation PCA with
defined loadings and nonconstant processed variables. If a chosen method
uses different geometry, the analyst must not silently apply these
thresholds to its arbitrary loading-like outputs.

### Case A. Deterministic graphics: show three equivalent units and a signed margin

**Question.** A researcher wants to interpret the first two standardized
principal components of five nutrient concentrations. The yield column
is retained in the dataset for possible supplementary analysis but
excluded from the active PCA. Use the original cutoff and the two more
restrictive values 0.60 and 0.70. The goal is to show which variables
pass the magnitude rule and which decisions depend on the cutoff, not to
diagnose nutrient deficiency.

\
`d`` ``<-`` ``r09_read``(``"G07"``)`\
`vs`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``r09_matrix``(``d``,``vs``)``,scale``=``TRUE``,ncomp``=``3``)`\
`for``(``cut`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``.50``,``.60``,``.70``)``)`` ``{`\
` ``a`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f``,components``=``1``:``2``,cutoff``=``cut``)``$``axis`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``a``$``selected``==``(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``eigenvector``)``>``a``$``eigenvector_threshold``)``)``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``a``$``selected``==``(``a``$``correlation_margin``>``0``)`` ``|`` ``a``$``near_boundary``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``a``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"variable"``,``"component"``,``"eigenvalue"``,``"eigenvector_threshold"``,``"correlation_margin"``,``"selected"``)``]``)`\
` ``if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`   `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"threshold"``,components``=``1``:``2``,cutoff``=``cut``,metric``=``"abs_eigenvector"``)``)`\
`   `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"threshold"``,components``=``1``:``2``,cutoff``=``cut``,metric``=``"contribution_pct"``)``)`\
`   `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"threshold"``,components``=``1``:``2``,cutoff``=``cut``,metric``=``"abs_correlation"``)``)`\
` ``}`\
`}`

![Figure R09-35.1. Ovalles–Collins cutoffs in coefficient
units.](figuresR09/R09-35-01.svg)

Figure R09-35.1. Ovalles–Collins cutoffs in coefficient units.

*Figure R09-35.1. Ovalles–Collins cutoffs in coefficient units. G07
correlation PCA; strict inequality, not a test of significance.
Independent Python reference, not evaluated R output. Source: companion
table `data/R09-35-01.csv` in the R09 validation folder.*

The first two eigenvalues in the reference are about 2.753 and 1.615.
Consequently, the coefficient thresholds differ across axes. At
$`c=0.60`$, the approximate limits are 0.362 and 0.472, respectively. A
coefficient of 0.40 would pass the criterion on the first axis but not
the second, if these were the relevant axis eigenvalues. This example
illustrates why a single horizontal line across coefficient panels would
misstate the original rule. The panels display the absolute coefficient
because sign does not determine selection. Preserve the signed
coefficients in a companion table so interpretation of positive and
negative associations remains possible.

For an editorial figure showing the three cutoffs, use separate line
types, clearly labeled colors, and a legend. The current plotting
interface draws a specified cutoff in a panel; to compare several
values, create separate plots with
[`pca_plot_oc()`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)
or use the returned threshold table to build a custom overlay with a
traceable specification. The independent teaching figure overlays the
three lines directly; it is not a claim that the package has an
undocumented multiple-line argument. Avoid placing threshold lines from
one component into another component’s coordinate scale.

#### Margins make the decision boundary explicit

The correlation-scale margin is $`|r_{ij}|-c`$. A positive value
indicates the rule is passed, a negative value indicates the rule is not
passed, and exactly zero lies on the boundary but is not selected.
Unlike the absolute coefficient margin, this quantity has the same
numerical cutoff scale across axes. It is convenient when comparing
distances from the criterion on different components. The sign of the
margin is not the sign of the loading. A variable with a large negative
loading can have a strongly positive margin.

\
`q`` ``<-`` `[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``f``,``"margin"``,components``=``1``:``2``,cutoff``=``.60``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``q``$``data``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``q``$``notes``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"margin"``,components``=``1``:``2``,cutoff``=``.60``)``)`

![Figure R09-35.2. Selection margins show the distance from the
rule.](figuresR09/R09-35-02.svg)

Figure R09-35.2. Selection margins show the distance from the rule.

*Figure R09-35.2. Selection margins show the distance from the rule.
G07, correlation-scale margin. Positive means selected; equality is not
selected. Independent Python reference, not evaluated R output. Source:
companion table `data/R09-35-02.csv` in the R09 validation folder.*

For example, the independent G07 PC1 margin of N at 0.60 is about 0.226,
whereas that of P is about 0.047. Both pass the deterministic cutoff;
the latter is closer to the boundary. This distinction is lost if the
figure displays only selected and unselected categories. The margin does
not itself account for sampling uncertainty. It is a more informative
descriptive quantity than the binary decision, and becomes especially
valuable when paired with resampling summaries.

### Case B. Sensitivity to the cutoff: preserve the entire path

**Question.** The analyst wishes to justify why a cutoff of 0.60 was
used rather than 0.50 or 0.70. Rather than selecting the value that
produces the preferred narrative, inspect the complete grid of 21 values
spaced by 0.01. The original PCA is held fixed; only the magnitude
requirement changes. If a variable is selected at a higher cutoff it
must also be selected at every lower cutoff, apart from numerical
representation of an exact boundary. The code uses the stored strict
comparison and tolerance solely to flag near-boundary cases.

\
`s`` ``<-`` `[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``f``,components``=``1``:``2``,step``=``.01``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``s``$``axis``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``s``$``variable``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``s``$``overall``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"trajectory"``,components``=``1``:``2``,step``=``.01``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"count"``,components``=``1``:``2``,step``=``.01``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"persistence"``,components``=``1``:``2``,scope``=``"variable"``,rule``=``"any"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"persistence"``,components``=``1``:``2``,scope``=``"variable"``,rule``=``"all"``)``)`\
`}`

![Figure R09-35.3. Selection sensitivity across the cutoff
grid.](figuresR09/R09-35-03.svg)

Figure R09-35.3. Selection sensitivity across the cutoff grid.

*Figure R09-35.3. Selection sensitivity across the cutoff grid. G07
deterministic, blue=selected and gray=not selected. Grid fraction is not
bootstrap stability. Independent Python reference, not evaluated R
output. Source: companion table `data/R09-35-03.csv` in the R09
validation folder.*

Each tile represents a deterministic comparison on the same fitted PCA.
Because the cutoff increases monotonically, a selected tile cannot
appear after a nonselected tile for the same variable and axis. The
heatmap makes persistent and sensitive variables visible without
implying that there is a universal optimal threshold. Report the
complete grid and identify any primary cutoff chosen on scientific
grounds before inspecting results. In a study using the original
article’s rule, 0.50 is the natural primary descriptive threshold; the
extension can be a predeclared sensitivity analysis.

The fraction of evaluated grid values for which a variable is selected
is a discrete summary. It depends on grid spacing, and an exact boundary
value can affect one tile. The continuous persistence over the interval
is the fraction of the interval length for which the rule holds. For an
absolute correlation of 0.63, continuous persistence from 0.50 to 0.70
is $`(0.63-0.50)/(0.70-0.50)=0.65`$. The grid fraction on the 21-value
grid is 13/21 because 0.63 itself does not pass the strict inequality.
These fractions are not bootstrap probabilities, nor do they estimate
the probability that the true population correlation is above the
cutoff. Their meaning is solely sensitivity to a decision convention
within one fitted dataset.

#### Joint decisions across components

A variable can be selected in any retained component or in all retained
components. The “any” rule answers whether at least one displayed
direction meets the magnitude requirement. The “all” rule answers
whether each selected direction meets it. Because the squared
correlations with orthogonal PCs sum to at most one for a standardized
variable, an “all” criterion at a high cutoff across several components
may be mathematically impossible. For three axes at 0.60, the sum of
three squared magnitudes strictly above 0.36 exceeds one. A chart with
no variables satisfying that rule is therefore not necessarily evidence
of a poor PCA. It may be a mathematical consequence of the geometry.

When presenting joint persistence, name the retained set and rule, and
do not combine per-axis frequency summaries by adding them. Joint
selection is evaluated within the same original fit or the same eligible
resampled draw. Replacing a joint rule by the mean of marginal
frequencies would change the target. A component set defined after
looking at the variable ranking can also change the resulting selection.
Record how the retained set was chosen and whether that choice was fixed
or reestimated during the bootstrap.

### Case C. Bootstrap graphics: distinguish threshold, margin, frequency and eligibility

**Question.** The researcher asks how stable the selected variables are
to sampling variation. Use the G07 iid row bootstrap as a teaching
example, refitting the scaling and PCA in each attempt. Align directions
to the reference and assess the eligibility of each direction. In a real
experiment, the sampling plan should represent its units, blocks or
longitudinal dependence; the choice of iid resampling here is justified
only by the synthetic design assumption. For G02, where block-resampling
is an explicitly considered option, use the separate experimental recipe
below instead of treating all rows as independent.

In each eligible draw, use the resampled eigenvalue and resampled
coefficient for the same aligned direction. Equivalently, compare its
absolute resampled correlation with the chosen cutoff. A frequency is
the count of selected eligible draws divided by the count of eligible
draws. The eligible denominator is not necessarily the number of
attempted fits. An axis with low eligibility can show a high conditional
selection frequency; the instability must remain visible. Do not
interpret an ineligible draw as a nonselection. For a joint rule, use
the common eligible set for all relevant components, not different
denominators for different parts of the logical expression.

\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"iid"``,confirm``=``TRUE``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan``,nboot``=``240``,seed``=``35009``)`\
`al`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``,gap_tol``=``.05``,min_similarity``=``.70``)`\
`oc`` ``<-`` `[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``al``,components``=``1``:``2``,step``=``.01``,conf``=``.95``,`\
`                  min_valid``=``100``,min_fraction``=``.80``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``al``$``axis_summary``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``oc``$``axis``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``oc``$``variable``)`\
`positive`` ``<-`` ``oc``$``axis``$``n_eligible``>``0`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``oc``$``axis``$``n_selected``<=``oc``$``axis``$``n_eligible``)``,`\
` `[`all`](https://rdrr.io/r/base/all.html)`(``oc``$``axis``$``n_eligible``<=``oc``$``axis``$``n_attempted``)``,`\
` `[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``oc``$``axis``$``selection_frequency``[``positive``]``-`\
`  ``oc``$``axis``$``n_selected``[``positive``]``/``oc``$``axis``$``n_eligible``[``positive``]``)``<``1e-10``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``oc``,``"threshold"``,components``=``1``:``2``,cutoff``=``.60``,metric``=``"abs_eigenvector"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``oc``,``"trajectory"``,components``=``1``:``2``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``oc``,``"frequency"``,components``=``1``:``2``,cutoff``=``.60``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``oc``,``"eligibility"``,components``=``1``:``2``,cutoff``=``.60``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``oc``,``"margin"``,components``=``1``:``2``,cutoff``=``.60``)``)`\
`}`

![Figure R09-35.4. Bootstrap selection
trajectories.](figuresR09/R09-35-04.svg)

Figure R09-35.4. Bootstrap selection trajectories.

*Figure R09-35.4. Bootstrap selection trajectories. G07 independent
reference; same eligible draws within each component for all cutoffs.
Frequencies are not posterior probabilities. Independent Python
reference, not evaluated R output. Source: companion table
`data/R09-35-04.csv` in the R09 validation folder.*

The independent illustration uses 240 attempted iid draws with
full-spectrum optimal assignment and spectral diagnostics. In that
reference, both first axes have 240 eligible attempts. The frequency
curves are nonincreasing because the eligible draw set is held constant
across cutoffs for a given axis. The exact R results may differ because
the package aligns its own retained directions, uses its own
diagnostics, and uses a different random number generator. These curves
are not p-values, posterior inclusion probabilities or independent
replications of the original experiment. They are conditional sampling
summaries under the declared bootstrap procedure. The same draw-level
values can be used to estimate the empirical margin quantiles at
different cutoffs without independently resampling for each cutoff.

![Figure R09-35.5. Bootstrap margins and
eligibility.](figuresR09/R09-35-05.svg)

Figure R09-35.5. Bootstrap margins and eligibility.

*Figure R09-35.5. Bootstrap margins and eligibility. G07 conditional
pointwise percentile margins at c=.60, eligibility counts in legend. No
inferential calibration. Independent Python reference, not evaluated R
output. Source: companion table `data/R09-35-05.csv` in the R09
validation folder.*

In the independent reference, the PC1 margin for P at 0.60 is
approximately 0.047, with a conditional percentile interval from
approximately -0.292 to 0.174. This shows how a variable may pass the
deterministic criterion while having resampled margins on both sides of
zero. It does not constitute a calibrated two-sided test of the
underlying population association. The interval belongs to the margin,
not the threshold. The threshold itself is random in coefficient units
because eigenvalues vary; in correlation units the cutoff remains fixed.
Shading around a threshold line, when supplied by
[`pca_plot_oc()`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md),
represents conditional threshold uncertainty, not a confidence interval
for every variable’s contribution. A contribution plot from
[`pca_plot_variable()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)
addresses another quantity.

#### Experimental bootstrap and the scope of the inference

\
`d2`` ``<-`` ``r09_read``(``"G02"``)`\
`o`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``r09_matrix``(``d2``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)``,observation_id``=``d2``$``observation_id``,`\
`              metadata``=``d2``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``o``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o``,``g``,level``=``"means"``,ncomp``=``2``)`\
`# Demonstration assumes the blocks are exchangeable sampled units.`\
`bm`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``m``,scheme``=``"block"``,confirm``=``TRUE``)``,nboot``=``240``,seed``=``35010``)`\
`am`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``bm``)`\
`om`` ``<-`` `[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``am``,components``=``1``:``2``,min_valid``=``100``,min_fraction``=``.8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``om``$``axis``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"variable"``,``"component_index"``,``"cutoff"``,``"n_eligible"``,``"n_attempted"``,``"sufficient"``)``]``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``om``,``"frequency"``,cutoff``=``.60``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``om``,``"eligibility"``,cutoff``=``.60``)``)`\
`}`

This recipe is a local exercise, not a reported numerical result. In a
complete block trial, a block-resampling plan keeps all treatment
observations in a drawn block together. Means are recalculated, and the
profile PCA is reestimated. If the actual inferential question is
conditional on fixed blocks, this resampling plan may not be
appropriate. Some draws can be degenerate or have unstable axes; keep
the attempted denominator and inspect failure reasons. A resampled
profile PCA cannot be interpreted as uncertainty for the
individual-observation PCA. Compare the two only after identifying the
distinct targets and using compatible scientific reasoning.

#### Insufficient and missing information

Suppose a draw ledger records 200 attempted fits, 160 valid fits and 90
eligible aligned directions. If 81 of the eligible directions pass the
rule, the conditional frequency is 0.90 and the eligibility fraction is
0.45. With the illustrative thresholds of at least 100 eligible attempts
and at least 80% of all attempts, support is insufficient. The plot
should not present 0.90 as a reliable unconditional selection
probability. Show the observed decision, the conditional frequency with
an insufficient-support status where the API permits it, and the
eligibility fraction. If no eligible draw exists, the frequency is
undefined, not zero. An open symbol or gray cell with a distinct
missing-value indication prevents the reader from confusing these cases.

### Five solved exercises

**Exercise 1. Equivalent thresholds.** An axis has eigenvalue 4 and a
variable has coefficient -0.28. At $`c=0.50`$, calculate the threshold
in coefficient, percent contribution and absolute correlation units.
Does the variable pass?

**Solution.** The coefficient threshold is $`0.50/2=0.25`$. The
contribution threshold is $`100(0.25)^2=6.25\%`$, and the correlation
threshold is 0.50. The observed coefficient magnitude is 0.28,
contribution is 7.84% and absolute correlation is 0.56. Each equivalent
form passes. At $`c=0.60`$ the absolute correlation does not pass; the
coefficient threshold becomes 0.30. The negative loading sign describes
orientation, not failure of the magnitude criterion.

**Exercise 2. Exact boundary.** A variable has absolute correlation
exactly 0.60 and the cutoff is 0.60. A plot rounds both values to two
decimals. What is the decision?

**Solution.** Under the strict mathematical rule equality is not
selected. In floating-point computation a rounded label alone cannot
establish exact equality. Use the stored selection and near-boundary
diagnostic computed from full-precision values; the tolerance does not
change the strict comparison. If displayed precision obscures the
distinction, report more digits or explicitly label the point as near
the boundary.

**Exercise 3. Persistence.** A variable has absolute correlation 0.64.
On a grid from 0.50 to 0.70 in steps of 0.01, how many cutoffs pass
under exact arithmetic? What is its continuous persistence?

**Solution.** Cutoffs 0.50 through 0.63 pass, giving fourteen of
twenty-one grid values, about 0.667. Continuous persistence is
$`(0.64-0.50)/0.20=0.70`$. The distinction reflects the finite grid and
strict inequality. Neither number is an estimate of sampling
probability. Use the trajectory plot if the exact transition is
important.

**Exercise 4. Conditional frequency.** Of 500 attempts, 430 yield a
valid fit, 300 are eligible for PC1, and 255 select the variable.
Calculate selection frequency and eligibility fraction. Does the minimum
fraction 0.80 hold?

**Solution.** Selection frequency is $`255/300=0.85`$. Eligibility is
$`300/500=0.60`$, which fails the 0.80 gate. The frequency is
conditional on the eligible directions and must carry an
insufficient-support indicator under this setting. Reporting
255/500=0.51 instead would mix selection with failed or ineligible
attempts. The correct response is to investigate the axis diagnostics
and report the limitation, not to choose the more appealing denominator.

**Exercise 5. Joint rule.** The absolute correlations on three mutually
orthogonal PCs are claimed to be 0.65, 0.66 and 0.68 for the same
standardized variable. Can those numbers arise from the required
classical correlation PCA geometry?

**Solution.** Their squared sum is $`0.4225+0.4356+0.4624=1.3205`$,
which exceeds one. They cannot all be valid correlations with orthogonal
standardized scores in this geometry. Check whether the quantities are
actually eigenvector coefficients, correlations with nonorthogonal
rotated directions, or values from different fits. A plotting function
cannot repair inconsistent inputs by normalizing them silently. The
audit must establish the metric’s identity before applying the rule.

### Reporting for a scientific manuscript

State that the original Ovalles–Collins rule was used as a descriptive
magnitude criterion and identify any extension of the numerator as an
analysis choice. Report the centered and standardized classical PCA
geometry, retained components, eigenvalues, coefficient definition and
strict comparison. Include the signed loading table for interpretation
and a threshold or margin plot for the actual decision. For sensitivity,
show the cutoff grid and clarify whether the PCA remained fixed. For
bootstrap summaries, specify the resampling unit, number of attempts,
reestimation of preprocessing, alignment procedure, eligibility
requirements, attempted and eligible denominators, and conditional
percentile level. Distinguish these results from significance testing
and acknowledge when coverage calibration is pending.

A figure with only selected variables hides the denominator and
near-boundary cases. Prefer all variables in the relevant component, and
if a large number makes a full panel unreadable, supply the complete
table and explain the display subset. Choose the plotting units before
adding a threshold, and use an accessible color scheme that
distinguishes selection, nonselection, unavailable and insufficient
support. Audit identical decisions across equivalent units and
nonincreasing decisions across cutoffs. The scientific value of the
package is the transparency of the analysis and its sensitivity, not a
claim that this magnitude rule is universally optimal.

### Advanced laboratory: exact decision audits and reproducible graphical units

#### Recover the original decision from independently calculated quantities

The most useful software test for a magnitude-rule graphic is to verify
that the decision is invariant to the units in which it is plotted. In
correlation PCA, use the full-precision eigenvector coefficient, the
eigenvalue of the same axis, and the direct correlation with the score.
Compare the coefficient to the coefficient threshold, the percentage
contribution to its transformed threshold, and the absolute correlation
to the selected cutoff. In exact arithmetic all three comparisons are
equivalent. In floating-point arithmetic a decision near an exact
equality may differ at the last bit if different algebraic paths are
used. The primary rule is the stored strict coefficient comparison; the
near-boundary flag makes numerical sensitivity visible without changing
the documented decision rule.

\
`# G07 fit from Case A.`\
`for``(``cut`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``.50``,``.57``,``.60``,``.70``)``)`` ``{`\
`  ``a`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f``,``1``:``2``,cutoff``=``cut``)``$``axis`\
`  ``v`` ``<-`` `[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``eigenvector``)`\
`  ``d1`` ``<-`` ``v``>``a``$``eigenvector_threshold`\
`  ``d2`` ``<-`` ``a``$``contribution_pct``>``a``$``contribution_threshold_pct`\
`  ``d3`` ``<-`` `[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``correlation_loading``)``>``cut`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(``d1``,``a``$``selected``)``)`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``(``d1``==``d2`` ``&`` ``d1``==``d3``)`` ``|`` ``a``$``near_boundary``)``)`\
`  ``for``(``metric`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``"abs_eigenvector"``,``"contribution_pct"``,``"abs_correlation"``)``)`` ``{`\
`    ``layer`` ``<-`` `[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``f``,``"threshold"``,components``=``1``:``2``,cutoff``=``cut``,metric``=``metric``)`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(``layer``$``thresholds``)`\
`  ``}`\
`}`

A reviewer should be able to reproduce the displayed lines from the
eigenvalue table without relying on a visual estimate of a line’s
position. If a threshold line in coefficient units is placed at 0.60
regardless of eigenvalue, the graphic does not implement the original
rule. If a contribution panel uses a line of 0.60%, the mismatch is even
more substantial. A constant reference contribution of 100 divided by
the number of variables is also not the Ovalles–Collins threshold; it
answers a different descriptive question about equal participation in
the unit direction. If both references are shown, distinguish them
explicitly and report why each is useful. Do not choose whichever line
selects the desired variables after inspecting the results.

A near-zero eigenvalue would make the coefficient threshold large and
the corresponding score variance negligible. For a unit direction, the
magnitude of any coefficient cannot exceed one. If the threshold exceeds
one, no variable can pass the strict rule. If the score variance is zero
or the correlation is undefined, the rule is not a meaningful
calculation for that direction; the API requires valid classical
correlation PCA metrics. This is different from a valid component on
which no variable passes. A figure that paints all invalid values as
unselected hides the distinction between a legitimate negative decision
and a geometry that does not support the criterion. Record the retained
rank and any exclusions before creating the graphic.

#### Reproduce the article’s arithmetic without using its table as a computational oracle

The original paper is already documented in the package’s earlier
bibliographic audit. A useful teaching example is the reported fifth
component for the A horizons, with printed eigenvalue 1.0856. Using the
formula gives a threshold around 0.4799, whereas the printed table lists
0.4605. The earlier audit recorded this discrepancy rather than
modifying the published data. Recalculate the threshold from the printed
eigenvalue and distinguish the independent calculation from the printed
value. The package implements the stated mathematical rule, not a lookup
table of rounded examples. This is an example of scientific
traceability: a reproduced number need not agree with a source’s
numerical table when a documented discrepancy exists.

\
`printed_eigenvalue`` ``<-`` ``1.0856`\
`printed_threshold`` ``<-`` ``.4605`\
`recalculated`` ``<-`` ``.5``/`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``printed_eigenvalue``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``printed_eigenvalue``,``printed_threshold``,``recalculated``,`\
`                 difference``=``recalculated``-``printed_threshold``)``)`

The example does not establish the cause of the discrepancy or the exact
unrounded value used by the authors. It simply demonstrates that the
formula applied to the reported eigenvalue yields a different number. A
package’s validation report should preserve both values and their
provenance, not silently “correct” the source. The original article’s
use of the rule is a scientific reference for the criterion, while the
extensions to varying cutoffs and bootstrap summaries are package-level
methodological choices. This distinction should be retained in any
future paper describing pcaLab.

#### Treat bootstrap draws as paired data across cutoffs

A sensitivity curve is most interpretable when each point on the curve
uses the same resampling attempts and axis-eligibility rule. Generating
a new bootstrap independently for every cutoff adds Monte Carlo
variation and can produce apparent nonmonotonicity even though selection
is monotonic in the underlying rule. With a fixed draw-level array of
magnitudes, the number of selections cannot increase as the cutoff
becomes more restrictive. The original fit is likewise fixed for
deterministic sensitivity. This computational design makes the entire
trajectory auditable rather than treating each plotted value as an
unrelated estimate.

\
`a`` ``<-`` ``oc``$``axis`\
`key`` ``<-`` `[`interaction`](https://rdrr.io/r/base/interaction.html)`(``a``$``variable``,``a``$``component_index``,drop``=``TRUE``)`\
`for``(``z`` ``in`` `[`split`](https://rdrr.io/r/base/split.html)`(``a``,``key``)``)`` ``{`\
` ``z`` ``<-`` ``z``[`[`order`](https://rdrr.io/r/base/order.html)`(``z``$``cutoff``)``,,drop``=``FALSE``]`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``z``$``n_attempted``)``)``==``1L``,`\
`           `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``z``$``n_eligible``)``)``==``1L``,`\
`           `[`all`](https://rdrr.io/r/base/all.html)`(`[`diff`](https://rdrr.io/r/base/diff.html)`(``z``$``n_selected``)``<=``0``)``)`\
`}`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``a``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"variable"``,``"component_index"``,``"cutoff"``,``"n_selected"``,``"n_eligible"``,``"n_attempted"``)``]``)``)`

The eligibility denominator in this exercise is constant over cutoffs
within a given axis because the eligibility decision is based on the
same aligned geometry, not on whether a variable passes the threshold.
This is a crucial distinction. If the analyst defined eligibility by
excluding draws in which the selected variable had a weak loading, the
resulting conditional frequency would be biased by construction toward
selection. Such a procedure would not measure the stability of the
original magnitude rule. Eligibility diagnostics must instead correspond
to whether the requested axis is interpretable and the relevant fit is
valid. If the scientific target changes with the cutoff, document a
different estimand rather than applying the monotonicity check to
incomparable samples.

For a joint rule across two axes, a draw is eligible only when both
relevant directions meet the required conditions. A high marginal
selection frequency on PC1 and a high marginal frequency on PC2 do not
imply that the variable passes both in the same draws. Consider a
variable selected in the first of two eligible draws on PC1 and in the
second draw on PC2. Both marginal frequencies are one half; the joint
“any” frequency is one, while the joint “all” frequency is zero. This
demonstrates why a joint frequency cannot be reconstructed from marginal
means. The package computes joint summaries on common eligible draws and
requires the same original component set for those summaries. If a
different component subset is desired, recompute the joint summary from
the aligned bootstrap rather than relabeling a stored result.

#### Check graphical failure paths intentionally

A figure must fail clearly when a requested cutoff is not present in a
stored bootstrap grid. An analyst who requests 0.605 after calculating
only hundredth-spaced cutoffs might expect interpolation, but
interpolation of a strict binary decision is not a stored numerical
result. The appropriate procedure is to include the requested value when
constructing the bootstrap summary. A custom cutoff grid must be
strictly increasing, within the supported interval, and must include the
endpoints under the package policy. This ensures that a plotted
trajectory corresponds to actual evaluated comparisons. A smooth line
drawn between discrete bootstrap frequencies should not be read as an
additional estimate at every intermediate value.

\
`# Expected errors are captured for local inspection.`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``f``,``"threshold"``,cutoff``=``.45``)``)`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``f``,``"frequency"``)``)`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``oc``,``"threshold"``,cutoff``=``.605``)``)`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``oc``,``"persistence"``)``)`\
`# Recompute from the already aligned draws, not a new bootstrap.`\
`custom`` ``<-`` `[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``al``,components``=``1``:``2``,cutoffs``=`[`c`](https://rdrr.io/r/base/c.html)`(``.55``,``.605``,``.65``)``,`\
`                      min_valid``=``100``,min_fraction``=``.80``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_oc_plot_data`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)`(``custom``,``"frequency"``,cutoff``=``.605``)``$``data``)`

The first error protects the supported range. The second distinguishes a
deterministic fit from a bootstrap summary. The third protects the
actual evaluated grid, and the fourth protects the definition of
deterministic interval persistence. A successful error check is not a
defect if the request is outside the documented contract. During
validation, record the expected class or message of each error and make
sure it arises from the intended guard rather than an unrelated missing
dependency. This prevents a common testing problem in which a test
passes merely because some error occurred, without establishing that the
correct condition was detected.

#### Compare the rule across experimental levels and display a scientific sensitivity panel

Suppose the first component of a treatment-mean PCA has a larger
eigenvalue than the first component of an individual-observation PCA.
Its coefficient threshold at the same cutoff will be smaller. This does
not imply that the criterion is intrinsically more permissive for mean
profiles in scientific terms: both coefficient thresholds correspond to
the same absolute correlation cutoff within their own geometries. The
variable-score correlations may themselves change because the active row
level changes. A comparison must specify whether the researcher is
interested in among-treatment profiles or the total plot-level
variation. A smaller coefficient threshold is a consequence of the
different fitted eigenvalue, not evidence of more reliable variable
selection.

\
`# Reuse the G02 original contracts from the block bootstrap exercise.`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o``,``g``,level``=``"individual"``,ncomp``=``2``)`\
`mm`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o``,``g``,level``=``"means"``,ncomp``=``2``)`\
`for``(``obj`` ``in`` `[`list`](https://rdrr.io/r/base/list.html)`(``i``,``mm``)``)`` ``{`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``obj``,components``=``1``:``2``,cutoff``=``.60``)``$``component``)`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`pca_plot_oc_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``mm``)``,type``=``"threshold"``,cutoff``=``.60``,draw``=``TRUE``)`\
` `[`pca_plot_oc_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``mm``)``,type``=``"trajectory"``,draw``=``TRUE``)`\
`}`

Separate panels are preferable to overlaying coefficients from unrelated
PCA axes as though they were measurements of the same latent direction.
A margin plot on the correlation scale can make the comparison of each
fitted rule more transparent, but it does not solve the underlying axis
correspondence problem. If the goal is to identify variables
consistently associated with a scientifically defined multivariate
structure, compare subspaces and use a predefined joint interpretation.
Avoid claiming that two similarly named axes represent the same trait
merely because both are called PC1. In a manuscript, explicitly
distinguish descriptive selection across fits from bootstrap selection
within a fit.

#### Build a traceable multi-panel figure and archive the decisions

A practical panel sequence begins with the original threshold in
coefficient or correlation units, followed by a margin plot,
deterministic sensitivity, conditional bootstrap frequency and
eligibility. These panels answer complementary questions. The first
shows the rule and observed values. The second shows how far each
observed variable is from the decision boundary. The third shows
sensitivity to the arbitrary cutoff. The fourth adds resampling
variability. The fifth shows the support for that resampling summary.
Omitting the eligibility panel can be misleading precisely when the
interpretation is most uncertain. If a journal permits only one figure,
retain the full data table and provide the companion diagnostics in
supplementary material.

\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` ``style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``,legend_position``=``"bottom"``)`\
` ``panels`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``original``=`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"threshold"``,components``=``1``:``2``,cutoff``=``.60``,style``=``style``)``,`\
`   sensitivity``=`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f``,``"trajectory"``,components``=``1``:``2``,style``=``style``)``,`\
`   margins``=`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``oc``,``"margin"``,cutoff``=``.60``,style``=``style``)``,`\
`   frequency``=`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``oc``,``"frequency"``,cutoff``=``.60``,style``=``style``)``,`\
`   eligibility``=`[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``oc``,``"eligibility"``,cutoff``=``.60``,style``=``style``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``panels``,`[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"R09_oc_panels_"``,fileext``=``".pdf"``)``,style``=``style``,ncol``=``2``)``)`\
` `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``oc``$``axis``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(`[`tempdir`](https://rdrr.io/r/base/tempfile.html)`(``)``,``"R09_OC_axis.csv"``)``,row.names``=``FALSE``)`\
` `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``oc``$``variable``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(`[`tempdir`](https://rdrr.io/r/base/tempfile.html)`(``)``,``"R09_OC_joint.csv"``)``,row.names``=``FALSE``)`\
`}`

For independent review, save the original eigenvalues, signed
coefficients, full cutoff grid, original selected indicators, draw-level
eligibility and counts, margin bounds and threshold bounds. Retain the
numerical precision used in the comparisons. A CSV formatted to two
decimals can obscure a near-boundary decision even if the figure is
aesthetically pleasing. The accompanying Python reference archives the
draw-level absolute correlations and eligibility flags in a compressed
array; this permits recalculation of the plotted trajectories and
margins. The R recipes will produce their own numerical results during
local validation and should be archived separately, rather than
overwriting the independent reference tables.

The methodological limitation is fundamental: a bootstrap selection
frequency is not by itself a calibrated probability of scientific
relevance. It depends on the chosen cutoff, the sampling plan, the
estimator, the retained component set, and the eligibility rule. Report
these design decisions with the figure and evaluate sensitivity to
plausible alternatives. For a high-dimensional analysis or a study with
near-tied eigenvalues, use the diagnostics to determine whether a
named-axis rule is scientifically interpretable at all. A future
benchmark can quantify recovery of known relevant variables, false
positive rates under controlled scenarios, coverage and stability under
dependence. Until that evidence is available, present the magnitude rule
as an auditable exploratory aid rather than a universal selection
method.

### Extended workshop: distinguish threshold variability from variable-selection variability

#### A two-draw calculation with different eigenvalues

Suppose a reference axis has eigenvalue 2.25 and a variable has
coefficient magnitude 0.40. The observed correlation magnitude is 0.60.
Under a cutoff of 0.60, equality lies at the strict boundary. Now
consider two eligible resampled axes. In the first draw the eigenvalue
is 4.00 and the coefficient magnitude is 0.33; in the second the
eigenvalue is 1.44 and the coefficient magnitude is 0.48. The first
threshold in coefficient units is 0.30, while the second is 0.50. The
first draw selects the variable, and the second does not. The
correlation magnitudes are 0.66 and 0.576, with margins 0.06 and -0.024.
The conditional selection frequency in this toy example is one half.

If the analyst incorrectly held the reference coefficient threshold
fixed at 0.40, the decisions would reverse: 0.33 would fail and 0.48
would pass. The aggregate frequency would happen to remain one half,
despite both draw-level decisions being wrong. This example explains why
verifying only the final selection frequency is insufficient to
establish that the bootstrap correctly reestimates the threshold. Audit
the eigenvalue and coefficient from the same draw and compare the actual
decisions within draws. A numerical reference that preserves draw-level
arrays provides stronger evidence than a table of aggregate frequencies
alone. The pcaLab procedure is designed to use the resampled eigenvalues
and aligned coefficients, and the final R validation should confirm this
behavior directly.

\
`x`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``draw``=``1``:``2``,eigenvalue``=`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``1.44``)``,abs_v``=`[`c`](https://rdrr.io/r/base/c.html)`(``.33``,``.48``)``)`\
`x``$``threshold`` ``<-`` ``.60``/`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``x``$``eigenvalue``)`\
`x``$``margin`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``x``$``eigenvalue``)``*``x``$``abs_v``-``.60`\
`x``$``selected`` ``<-`` ``x``$``abs_v``>``x``$``threshold`\
`x``$``wrong_fixed_threshold`` ``<-`` ``x``$``abs_v``>``.40`\
[`print`](https://rdrr.io/r/base/print.html)`(``x``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(``x``$``selected``,`[`c`](https://rdrr.io/r/base/c.html)`(``TRUE``,``FALSE``)``)``,`\
`          `[`identical`](https://rdrr.io/r/base/identical.html)`(``x``$``wrong_fixed_threshold``,`[`c`](https://rdrr.io/r/base/c.html)`(``FALSE``,``TRUE``)``)``)`

A plot of the threshold distribution in coefficient units would
summarize variation of the boundary itself. A plot of the variable’s
coefficient distribution would summarize variation of its location
relative to that boundary. The two are generally dependent because both
arise from the same fitted eigenstructure. The selection margin combines
them within a draw in the scientifically relevant units. Plotting
independent threshold and coefficient interval bands and judging
selection by their overlap is not equivalent to calculating the
distribution of the paired margin. The bootstrap margin figure in Case C
deliberately reports the paired quantity. Keep the distinction explicit
when composing a multi-panel graphic for publication.

#### Record Monte Carlo uncertainty separately from scientific uncertainty

An empirical selection frequency based on a finite number of attempts
has Monte Carlo variability. If the eligible draws could be treated as
independent draws from the same conditional resampling distribution, a
rough simulation-error scale for an estimated frequency $`p`$ based on
$`m`$ eligible draws is $`\sqrt{p(1-p)/m}`$. For example, a frequency of
0.50 based on 100 eligible draws has a simulation-error scale of about
0.05. This is not the standard error of a population-level selection
probability, nor is it a substitute for validating the bootstrap. It
simply provides intuition about why a curve calculated with very few
eligible draws can look irregular or overly discrete. For a given draw
array the frequency remains monotonic across cutoffs, but the entire
empirical curve can vary from one random seed to another.

For a scientific benchmark, increase the number of attempted draws
according to the desired precision and report the actual eligible count.
Do not automatically keep resampling until a preferred count of
successful draws is reached without recording the discarded attempts.
The attempted denominator is part of the eligibility diagnostic, and
failures may be informative about the design or geometry. If many draws
are ineligible because of weak spectral separation, increasing the
number of attempts can improve Monte Carlo precision for the conditional
summary but does not resolve nonidentifiability of the axis. If the
scientific interpretation depends on such an unstable axis, report a
subspace-level assessment or revise the target rather than hiding the
diagnostic. The reference of 240 attempts in this chapter is intended
for teaching and reproducibility, not as a universal recommendation for
publication-quality bootstrap inference.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v08-tours-publication-reporting` and the
integrated tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

The screening rule originates in Ovalles and Collins (1988).

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Ovalles, F. A., & Collins, M. E. (1988). Variability of Northwest
Florida Soils by Principal Component Analysis. *Soil Science Society of
America Journal*, 52, 1430–1435.
[DOI](https://doi.org/10.2136/sssaj1988.03615995005200050042x).
