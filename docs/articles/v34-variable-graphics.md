# Contribution, communality and ranking figures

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

![Contribution and ranking figures: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_34.svg)

Contribution and ranking figures: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A contribution plot can use an ordered dot chart rather than a bar chart
to make comparison and uncertainty legible. For a single component,
contributions sum to 100%. A leading spectral prefix aggregates
component geometry using explicitly defined weights; communality instead
measures the fraction of a variable’s standardized variance represented.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on contribution, communality and ranking
figures; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Variable contributions and conditional bootstrap intervals

Use
[`pca_variable_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)
to retain numeric coordinates, and
[`pca_plot_variable()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)
to produce a publication figure. Individual-axis contributions are
squared unit eigenvector coefficients times 100. Leading-subspace
contributions weight those squared coefficients by their eigenvalues. A
subspace panel labelled PC1-PC3 always denotes the spectral prefix, not
arbitrary matched or rotated axes. Correlations and cos2 answer distinct
questions from contribution.

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``)`\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``, ``"dot"``, style``=``style``)`\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``, ``"pareto"``, components``=``1``, style``=``style``)`\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``, ``"heatmap"``, metric``=``"cos2"``, style``=``style``)`\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``, scope``=``"subspace"``, components``=``2``:``3``, style``=``style``)`\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``, ``"redundancy"``, threshold``=``.9``, style``=``style``)`\
\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``, ``"iid"``, ``TRUE``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan``, ``1000``, seed``=``123``)``)`\
`m`` ``<-`` `[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a``)`\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``m``, ``"dot"``, style``=``style``)`\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``m``, ``"eligibility"``, style``=``style``)`\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``m``, scope``=``"subspace"``, components``=``3``, style``=``style``)`

Intervals are conditional, pointwise percentile summaries. An open point
denotes insufficient eligible attempts; no missing interval is replaced
by zero. The eligibility map shows eligible attempts divided by all
attempts. Heatmaps and Pareto curves show observed values, not
uncertainty intervals. The rank and redundancy graphics are descriptive,
and the consensus view accepts a named list of compatible fits. For
comparisons across experimental levels use
[`pca_plot_variable_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable_compare.md);
independent panels do not imply axis correspondence. Check labels and
physical dimensions on the intended output device.

### A small verification: Cumulative contribution

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`v`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``N``=``36``,P``=``27``,K``=``20``,Ca``=``11``,Mg``=``6``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``v``)``==``100``)`\
[`cumsum`](https://rdrr.io/r/base/cumsum.html)`(`[`sort`](https://rdrr.io/r/base/sort.html)`(``v``,decreasing``=``TRUE``)``)`

### Applied agronomy exercise

Plot the observed contributions and then the conditional bootstrap
intervals for the same axes. Inspect which points lack limits due to
eligibility. Compare a Pareto plot with a heatmap across components;
check the cumulative sum and verify that no marginal limits were added
together to create a cumulative interval.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Do not mix proportion and percent units. A ranked plot loses sign
information; a signed loading plot is needed for directional
interpretation. Different levels of PCA have different active variance
structures. The absence of an interval is a diagnostic, not zero
uncertainty.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_variable_plot_data()`

Prepare keyed data for static figures of variable metrics, uncertainty
and descriptive selection.

\
[`pca_variable_plot_data`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)`(``object``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"dot"``, ``"heatmap"``, ``"pareto"``, ``"rank"``,`\
`  ``"redundancy"``, ``"consensus"``, ``"eligibility"``)``, metric ``=`` ``NULL``,`\
`  scope ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"axis"``, ``"subspace"``)``, components ``=`` ``NULL``,`\
`  criterion ``=`` ``"contribution"``, threshold ``=`` ``.90``, max_cells ``=`` ``250000L``)`

- **object:** Centered classical PCA fit, output of
  pca_boot_variable_metrics(), or named list of fits for consensus.

- **type:** Dot, heatmap, Pareto, rank, redundancy, consensus or
  bootstrap eligibility view.

- **metric:** Axis: eigenvector, covariance_loading,
  correlation_loading, cos2 or contribution_pct. Subspace:
  captured_variance, communality, subspace_contribution_pct or
  mean_axis_contribution_pct. NULL selects percent contribution.

- **scope:** Individual axes or leading spectral subspaces.

- **components:** Strictly increasing available indices. NULL selects
  all. For rank and redundancy these are the selected axes; subspace
  graphics use prefixes 1:k.

- **criterion:** Ranking criterion for rank and redundancy.

- **threshold:** Minimum absolute correlation for redundancy grouping.

- **max_cells:** Maximum displayed rows or matrix cells.

**Returns:** A list containing keyed data, metric, scope, notes and
view-specific diagnostics.

For bootstrap summaries the point is the original estimate; limits are
conditional pointwise percentile intervals. Insufficient eligible draws
suppress intervals but not the reference estimates. Heatmaps and Pareto
display original estimates only. The eligibility view uses the fraction
of all attempts, not a probability of significance. Rank, redundancy and
consensus are descriptive and use original fits. No axes are matched
across fits.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``2``)`\
[`pca_variable_plot_data`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)`(``f``, ``"pareto"``, components``=``1``)`\
[`pca_variable_plot_data`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)`(``f``, ``"heatmap"``, metric``=``"cos2"``)`\
[`pca_variable_plot_data`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)`(``f``, ``"redundancy"``, threshold``=``.8``)`

#### `pca_plot_variable()`

Construct ggplot figures for PCA variable metrics and conditional
bootstrap intervals.

\
[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``object``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"dot"``, ``"heatmap"``, ``"pareto"``, ``"rank"``,`\
`  ``"redundancy"``, ``"consensus"``, ``"eligibility"``)``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``)`

- **object:** Input accepted by pca_variable_plot_data().

- **type:** Graphical view.

- **…:** Arguments passed to pca_variable_plot_data().

- **style:** Local editorial style.

**Returns:** A ggplot object.

Dot plots show original estimates with eligible percentile intervals,
and open symbols for insufficient bootstrap draws. Missing estimates are
not zero. Heatmaps and Pareto show original estimates only. The
cumulative Pareto line has no bootstrap interval. See
pca_variable_plot_data() for numerical data.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`  ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``2``)`\
`  `[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"dot"``)`\
`  `[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"pareto"``,components``=``1``)`\
`  `[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"heatmap"``,metric``=``"correlation_loading"``)`\
`}`

#### `pca_plot_variable_compare()`

Compare figures across distinct PCA fits or bootstrap summaries.

\
[`pca_plot_variable_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_variable_compare.md)`(``objects``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  draw ``=`` ``FALSE``, ncol ``=`` ``2L``)`

- **objects:** Uniquely named list of at least two fits or bootstrap
  summaries.

- **…:** Common arguments passed to pca_plot_variable().

- **style:** Local editorial style.

- **draw:** Draw a grid of panels on the current device.

- **ncol:** Number of panel columns.

**Returns:** Named list of ggplots; invisible when draw is TRUE.

Separate panels retain their own scales and geometry. No component
matching or inference across fits is performed.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`  ``a`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`  ``b`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``FALSE``,ncomp``=``2``)`\
`  `[`pca_plot_variable_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_variable_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``scaled``=``a``,raw``=``b``)``)`\
`  `[`pca_plot_variable_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_variable_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``scaled``=``a``,raw``=``b``)``,type``=``"heatmap"``,metric``=``"cos2"``)`\
`  `[`pca_plot_variable_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_variable_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``scaled``=``a``,raw``=``b``)``,scope``=``"subspace"``,components``=``2``)`\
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

## Expanded scientific tutorial: variable graphics and uncertainty (R09)

### Define the quantity before choosing a graphical encoding

The phrase “importance of a variable in PCA” can refer to several
different quantities. The coefficient of a unit eigenvector determines
how a processed variable enters the linear combination. A correlation
loading measures the association of a variable with a score. A
contribution percentage expresses the squared coefficient as a fraction
of the unit eigenvector norm. A squared correlation measures how well
the component represents the variable. A communality describes the
representation of a variable by a selected subspace. These quantities
are related in classical correlation PCA, but their scales and
interpretations differ. A figure that labels all of them simply as
“loadings” is ambiguous.

Let the centered, standardized response matrix be $`Z`$, let $`v_j`$ be
a unit eigenvector for component $`j`$, and let $`\lambda_j`$ be the
corresponding eigenvalue of the sample correlation matrix. The score is
$`t_j=Zv_j`$. Since $`Z^TZ/(n-1)=R`$, the covariance between
standardized variable $`i`$ and $`t_j`$ equals $`\lambda_j v_{ij}`$,
while the standard deviation of $`t_j`$ is $`\sqrt{\lambda_j}`$. Thus
the correlation is $`r_{ij}=\sqrt{\lambda_j}v_{ij}`$. The variable’s
percentage contribution to the unit direction is $`100v_{ij}^2`$. Its
squared correlation with the component is $`\lambda_jv_{ij}^2`$. All
contributions to the same axis sum to 100 percent; squared correlations
across axes sum to one for a standardized variable when the entire
nonzero subspace is used. These statements depend on the geometry and
cannot be transferred without modification to arbitrary sparse,
nonlinear or weighted methods.

In covariance PCA, the processed variables have different standard
deviations. Their correlations with scores are obtained by dividing the
covariance loading by the processed variable’s standard deviation.
Variables on a larger numerical scale may dominate the decomposition
even if their scientific relevance is not larger. A variable’s original
units should appear in the analysis documentation even when the figure
uses dimensionless standardized values. Centering and scaling are
substantive decisions about the geometry; they are not styling options.

Use the metric labels from
[`pca_variable_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)
and retain its returned table. The plotting functions should not create
new estimates. The examples below use registered synthetic teaching data
and separately computed numerical references. R examples are
intentionally unevaluated. Jolliffe and Cadima (2016) provide background
for the classical PCA geometry; Fisher et al. (2016) discuss bootstrap
PCA and efficient computation. The illustrations here use a small
independent reference implementation, not that article’s fast algorithm
or the package runtime.

### Case A. Nutrient profiles: compare signed loadings, contributions and communalities

**Question.** In G07, seventy-two synthetic profiles contain N, P, K, Ca
and Mg concentrations in g/kg; yield is a supplementary outcome,
excluded from active PCA. We wish to identify which variables contribute
to the first component and how well each variable is represented by two
components. This question is not equivalent to asking which nutrients
are limiting yield. A covariance or correlation structure does not by
itself establish nutrient sufficiency or an optimal fertilizer dose. The
nutrient variables are treated as generic concentrations for the purpose
of the tutorial, not a closed composition. If compositional closure is
scientifically relevant, an appropriate logratio analysis should be
considered separately.

\
`d`` ``<-`` ``r09_read``(``"G07"``)`\
`vs`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``r09_matrix``(``d``,``vs``)``,scale``=``TRUE``,ncomp``=``3``)`\
`m`` ``<-`` `[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f``,components``=``1``:``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``m``$``axis``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``m``$``variable``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`aggregate`](https://rdrr.io/r/stats/aggregate.html)`(``contribution_pct``~``component_index``,``m``$``axis``,``sum``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"dot"``,metric``=``"eigenvector"``,components``=``1``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"dot"``,metric``=``"correlation_loading"``,components``=``1``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"pareto"``,components``=``1``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"heatmap"``,metric``=``"communality"``,scope``=``"subspace"``,components``=``1``:``2``)``)`\
`}`

![Figure R09-34.1. Signed coefficients are not
correlations.](figuresR09/R09-34-01.svg)

Figure R09-34.1. Signed coefficients are not correlations.

*Figure R09-34.1. Signed coefficients are not correlations. G07
correlation PCA, PC1, sign chosen by largest coefficient. Correlations
equal coefficients times square root of eigenvalue. Independent Python
reference, not evaluated R output. Source: companion table
`data/R09-34-01.csv` in the R09 validation folder.*

The reference PC1 eigenvalue is approximately 2.753. Its correlations
are therefore larger in magnitude than the coefficients by a factor of
about 1.659. This is not an increase in variable importance caused by a
new model: the same component is being expressed on two different
scales. The plot deliberately uses a symmetric horizontal scale from
minus one to one for each panel. In applications with negative
coefficients, a diverging encoding must center on zero. A component’s
overall sign is arbitrary; if the numerical direction changes sign
between R and Python, all signed coefficients and scores may reverse.
Compare after orienting the complete component consistently, rather than
changing the sign of individual variables.

The contribution percentages remove sign. They can be displayed as a
ranked dot plot, a bar chart with an equal-share reference, or a Pareto
chart. For five variables, the equal-share line is at 20%. This is a
descriptive benchmark, not a sampling-based cutoff. A value just above
the line is not statistically significant, and a value just below it is
not evidence that the variable is scientifically irrelevant. Variables
may be essential to interpretation even if they explain little of the
major variation in a particular sample.

![Figure R09-34.2. Ranked contribution and cumulative
share.](figuresR09/R09-34-02.svg)

Figure R09-34.2. Ranked contribution and cumulative share.

*Figure R09-34.2. Ranked contribution and cumulative share. G07 PC1.
Equal-share reference is descriptive; cumulative line uses the right
axis. Independent Python reference, not evaluated R output. Source:
companion table `data/R09-34-02.csv` in the R09 validation folder.*

In this reference, K and N contribute more than the equal-share
benchmark to PC1. The cumulative curve reaches 100% by construction. A
cumulative contribution chart answers how the observed unit direction is
distributed among variables; it is not the cumulative variance explained
by successive components. The right axis refers to cumulative variable
contribution to PC1, not total variance in the original data.
Distinguish this graphic from a scree plot. If the study presents many
variables, use a horizontal ranked display with readable names and
retain the complete table; avoid selecting only a visually attractive
subset while omitting the rest of the denominator.

![Figure R09-34.3. Communality of the first two
components.](figuresR09/R09-34-03.svg)

Figure R09-34.3. Communality of the first two components.

*Figure R09-34.3. Communality of the first two components. G07
correlation PCA; each stack is variable-specific, not a share of total
PC variance. Independent Python reference, not evaluated R output.
Source: companion table `data/R09-34-03.csv` in the R09 validation
folder.*

The two-axis communality is a different perspective: for each variable,
add its squared correlation with PC1 and PC2. In the reference, the
second component adds substantially to the representation of P and Mg,
even though their PC1 contribution is relatively small. This is why a
single-axis importance ranking is insufficient when the scientific
question concerns a multidimensional structure. A value near one
indicates the retained linear subspace represents a large fraction of
that variable’s processed variance. It says nothing about causal
relevance to yield. If a variable is nearly constant, its correlation
loading may be undefined; do not replace it with zero, which would imply
a defined but absent relationship.

#### Use explicit rankings and scopes

\
`for``(``crit`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``"contribution"``,``"communality"``,``"mean_contribution"``,``"persistence"``,``"consensus"``)``)`` ``{`\
` ``r`` ``<-`` `[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f``,components``=``1``:``2``,criterion``=``crit``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``r``$``ranking``)`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"rank"``,criterion``=``"communality"``,components``=``1``:``2``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"dot"``,scope``=``"subspace"``,components``=``2``,metric``=``"subspace_contribution_pct"``)``)`\
`}`

Axis scope treats each retained direction individually. Subspace scope
in the plotting API treats each specified index as the end of a
cumulative leading subspace. For example, the index 3 denotes the first
three components rather than the single third direction. To compare a
nonconsecutive subset such as PC1 and PC3, extract the underlying metric
table with the explicitly selected components rather than relabeling a
cumulative panel. The weight assigned to each direction in a subspace
ranking changes the estimand: a simple average of squared coefficients
gives equal weight to each retained axis, whereas eigenvalue-weighted
contribution emphasizes axes that explain more variance. In correlation
PCA the latter is proportional to communality; combining both as if they
were independent votes would overweight the same information. The
package’s consensus ranking should therefore be interpreted as a defined
descriptive aggregation, not a formal evidence combination.

### Case B. Show uncertainty without hiding axis instability

**Question.** A collaborator wishes to show uncertainty for the nutrient
contribution rankings. We assume independent synthetic rows for G07
solely for this demonstration. Draw rows with replacement, recalculate
scaling and PCA in each attempt, align directions to the reference fit,
and summarize only eligible attempts for each axis. In a blocked or
longitudinal experiment, independent-row resampling would not generally
be justified. The plan must reflect the mechanism generating the data
and the inferential target.

An axis can reverse sign arbitrarily. When eigenvalues are well
separated, correspondence by loading similarity and sign alignment is a
useful computational step. When eigenvalues are close, nearby directions
can rotate substantially even if their joint subspace is stable. Forcing
every resampled direction to match a named reference direction can
create artificially narrow or misleading axis-specific summaries. The
pcaLab alignment module reports diagnostics of spectral separation and
similarity. The eligibility thresholds are configurable methodological
choices, not calibrated statistical tests. A subspace view can be
preferable when individual axes cannot be identified reliably.

\
`# G07 rows are independent only for this synthetic exercise.`\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"iid"``,confirm``=``TRUE``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan``,nboot``=``240``,seed``=``35009``)`\
`al`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``,gap_tol``=``.05``,min_similarity``=``.70``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``al``$``axis_summary``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``al``$``subspace_summary``)`\
`u`` ``<-`` `[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``al``,components``=``1``:``2``,conf``=``.95``,`\
`                              min_valid``=``100``,min_fraction``=``.8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``u``$``axis``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``u``$``subspace``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``u``,``"dot"``,components``=``1``:``2``,metric``=``"contribution_pct"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``u``,``"eligibility"``,components``=``1``:``2``,metric``=``"contribution_pct"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``u``,``"dot"``,scope``=``"subspace"``,components``=``2``,metric``=``"communality"``)``)`\
`}`

![Figure R09-34.4. Conditional bootstrap contribution
intervals.](figuresR09/R09-34-04.svg)

Figure R09-34.4. Conditional bootstrap contribution intervals.

*Figure R09-34.4. Conditional bootstrap contribution intervals. G07, 240
iid draws, independent full-spectrum assignment, sign alignment,
relative gap \>=.05 and similarity \>=.70. Pointwise percentile
intervals only; not calibrated. Independent Python reference, not
evaluated R output. Source: companion table `data/R09-34-04.csv` in the
R09 validation folder.*

The independent reference uses 240 iid draws with full-spectrum global
assignment, sign alignment, a minimum relative gap of 0.05 and loading
similarity of at least 0.70. Both of the first two reference axes have
240 eligible draws in this specific demonstration. This does not
validate the behavior of the package, which uses its own retained-axis
alignment and diagnostics. The two implementations need not give
identical eligibility or intervals. The point estimates in the figure
are the original-sample contributions; the horizontal intervals are
conditional percentile summaries of the resampled contributions. They
are not standard errors, simultaneous confidence bands, or calibrated
guarantees of nominal coverage. The order of variables is maintained
across panels to help the reader follow identities.

An interval for a contribution may be wide even when the point estimate
is high. Because contributions are nonnegative and constrained to sum to
100%, their sampling distributions are dependent and often asymmetric.
Independent marginal percentile intervals need not sum to 100%, and
overlapping intervals do not provide a formal test of a difference
between variable contributions. If the scientific objective is to
compare two variables, analyze the distribution of their paired
contribution difference using the same eligible draws and consider the
appropriate inferential validation. Do not add the marginal interval
widths or calculate a difference by pretending the bootstrap values were
independently sampled.

A common publication error is to plot an unavailable interval as a
zero-width line at the point estimate. This creates the impression of
certainty exactly where the resampling diagnostics indicate insufficient
support. Keep the original point estimate visible, but distinguish it
with an open symbol or explicit status; show the attempted and eligible
counts in a companion panel. Suppose an axis has 120 attempted draws,
100 successful fits and 67 eligible aligned directions. The eligibility
fraction is 67/120, not 67/100. Under the illustrative settings of at
least 100 eligible and 80% of attempts, no interval should be presented
as sufficient. Changing the threshold after observing the figure would
compromise the interpretation. If a relaxed diagnostic is explored,
present it as a sensitivity analysis rather than replacing the primary
setting.

#### A deliberately unstable geometry for local validation

Construct a matrix whose first two population directions have equal
eigenvalues in a deterministic sample. A bootstrap can still produce
separated sample eigenvalues, but the original axis-specific reference
is not uniquely determined. Assess the returned axis diagnostics before
attempting a contribution plot. The appropriate scientific claim
concerns the leading subspace if the subspace itself is identifiable
relative to the remaining spectrum. It does not concern an arbitrary
orientation within the tied pair.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``34009``)`\
`Q`` ``<-`` `[`qr.Q`](https://rdrr.io/r/base/qraux.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``,``40``)``,`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``120``)``,``40``,``3``)``)``)``)``[``,``2``:``4``]`\
`Z`` ``<-`` ``Q`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`diag`](https://rdrr.io/r/base/diag.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``2``,``.5``)``)`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``Z``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"Trait"``,``1``:``3``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``Z``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"U"``,`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z``)``)``)`\
`# Use covariance PCA to preserve the engineered tied eigenvalues.`\
`ft`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``Z``,scale``=``FALSE``,ncomp``=``3``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``ft``$``eigenvalues``)`\
`# This example is for inspecting spectral diagnostics, not Ovalles-Collins.`

For a production analysis, predefine the number of attempted draws and
the eligibility rule, retain seeds and diagnostics, and evaluate
interval coverage through simulation under realistic designs. A single
teaching dataset with high eligibility cannot establish that a 95%
interval covers the population contribution 95% of the time. The more
general scientific validation remains part of phase 10.

### Case C. Soil variables: redundancy is not the same as irrelevance

**Question.** G08 contains eighty synthetic soil profiles with clay,
organic carbon, pH, cation exchange capacity and bulk density. The
analyst wants to simplify a multivariate interpretation without
automatically removing measurements. A correlation heatmap ordered by
hierarchical grouping can reveal sets of strongly associated variables,
including negative relationships. Use a signed color scale so the
direction of association remains visible even when grouping uses the
absolute correlation.

\
`s`` ``<-`` ``r09_read``(``"G08"``)`\
`vs2`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"clay_pct"``,``"organic_C_g_kg"``,``"pH"``,``"CEC_cmolc_kg"``,``"bulk_density_g_cm3"``)`\
`f8`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``r09_matrix``(``s``,``vs2``)``,scale``=``TRUE``,ncomp``=``3``)`\
`for``(``t`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``.80``,``.90``,``.95``)``)`` ``{`\
` ``rr`` ``<-`` `[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``f8``,components``=``1``:``2``,threshold``=``t``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``rr``$``membership``)`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f8``,``"redundancy"``,components``=``1``:``2``,threshold``=``.90``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f8``,``"rank"``,criterion``=``"contribution"``,components``=``1``:``2``)``)`\
`}`

![Figure R09-34.5. Redundancy is not identical to
importance.](figuresR09/R09-34-05.svg)

Figure R09-34.5. Redundancy is not identical to importance.

*Figure R09-34.5. Redundancy is not identical to importance. G08 signed
correlations ordered by complete linkage on 1 − \|r\|; no variables
excluded. Independent Python reference, not evaluated R output. Source:
companion table `data/R09-34-05.csv` in the R09 validation folder.*

Complete linkage on the dissimilarity $`1-|r|`$ can define groups at a
threshold where every within-group pair meets the chosen minimum
absolute correlation, subject to numerical boundary conventions. The
signed correlations are still displayed, because a strong negative
relationship can have a different scientific meaning from a positive
one. The presence of a correlation group does not imply that all
variables are interchangeable. A low-cost field measure and a costly
laboratory measure may capture related but distinct aspects of soil
function. Decisions about representatives require the measurement
purpose, reliability, cost, and mechanistic knowledge. The package
provides a suggested representative according to a ranking criterion; it
does not remove variables automatically.

A heatmap can be misleading when a large number of variables is
reordered to produce visually prominent blocks. Record the ordering
algorithm and keep original variable names in the data table. When
comparing two experiments, do not independently reorder both matrices
and then infer change from the visual pattern without matching variable
identities. If soil samples are spatially dependent, observed
correlations describe the sampled records; uncertainty and
generalization require an appropriate spatial analysis. This vignette
does not infer spatial structure or a causal effect of any soil
property.

### Five solved exercises

**Exercise 1. Interpret a coefficient.** A standardized PCA axis has
eigenvalue 2.25 and one variable has eigenvector coefficient -0.40. Find
the correlation loading, contribution and squared correlation.

**Solution.** The correlation is $`1.5(-0.40)=-0.60`$. Contribution is
$`100(0.40)^2=16\%`$. Squared correlation is $`0.36`$. The negative sign
denotes direction relative to the chosen axis orientation; the
contribution is nonnegative. The component represents 36% of the
variable’s standardized variance, not 16%. These two percentages answer
different questions. The calculation requires the correlation PCA
geometry.

**Exercise 2. Equal-share reference.** Twenty variables contribute to
PC1. A variable’s contribution is 6%. What is the equal-share reference
and can the observed excess be called significant?

**Solution.** The reference is 100/20=5%. The observed contribution is
one percentage point above that line. This is descriptive, not a p-value
or calibrated selection rule. To quantify uncertainty, use a justified
resampling or inferential procedure with an explicit estimand, and
report its assumptions and limitations. Do not replace a scientific
interpretation by a universal threshold on contribution.

**Exercise 3. Communality and ranking.** A variable has correlations 0.6
and -0.7 with the first two orthogonal standardized PCA scores.
Calculate its two-axis communality. If another variable has correlation
0.8 with PC1 and zero with PC2, which is better represented by the
two-axis subspace?

**Solution.** The first communality is $`0.36+0.49=0.85`$. The second is
$`0.64`$. The first is better represented by the two-dimensional
subspace even though its first-axis association is smaller in magnitude.
No conclusion about predictive relevance follows without external
evidence. A plot of first-axis contribution alone would omit this
distinction.

**Exercise 4. Eligibility gate.** A bootstrap has 250 attempts, 235
successful fits and 180 eligible aligned PC2 directions. Minimum
eligible count is 100, and minimum fraction is 0.80. What should the
graphic show?

**Solution.** There are enough draws by count, but the eligible fraction
is 180/250=0.72, below the required 0.80. The summary is insufficient
under the specified gate. The observed contribution can still be
displayed, with an explicit insufficient-support indication and no
interval presented as available. The fraction conditional on successful
fits, 180/235, is not the gate’s denominator. Report both kinds of
diagnostic if useful, but do not exchange them.

**Exercise 5. Redundancy.** A and B correlate at -0.96, B and C at 0.94,
and A and C at -0.70. Can all three belong to one complete-linkage group
requiring absolute correlation at least 0.90?

**Solution.** No. The A–C pair fails the threshold, regardless of the
other two relationships. Complete linkage considers the largest
dissimilarity between groups, so the three-variable cluster cannot
satisfy the stated pairwise requirement. The appropriate representative,
if any, still requires a scientific decision. Preserve the signed
correlations and show how the grouping was obtained.

### Reporting and reproducibility review

Provide the observed contribution and correlation tables with the
manuscript. The plot must identify the scope, metric, retained
components, scaling, variable units in the source data, and denominator.
Bootstrap intervals require the resampling unit, number of attempted
draws, alignment method, eligibility rule, number of eligible draws,
nominal interval level and distinction between pointwise and
simultaneous inference. For redundancy plots report whether ordering is
based on absolute or signed correlation and whether the variables were
actually removed. If a variable was excluded for missingness or zero
variance, document that decision before the analysis. The phase 10
validation should compare the plot data with independently calculated
metrics and verify that unavailable intervals, ties, and degenerate axes
are correctly represented. All graphics are exploratory unless a
separate, validated inferential procedure supports a stronger statement.

### Advanced laboratory: audit a variable graphic from its numerical contract

#### Derive the percent identities in the original matrix

The most direct validation of a contribution graphic is to reconstruct
its source metric from a small, independently computed decomposition. In
correlation PCA, standardized data have unit sample variance per column.
The retained eigenvectors are orthonormal, and each eigenvalue equals
the variance of its score. Verify those conditions before comparing
loadings. In a numerical reference calculated with SVD, eigenvalues are
squared singular values divided by the residual sample degrees of
freedom. The orientation of each vector is arbitrary; square-based
measures do not require sign alignment, but signed correlation and
coefficient panels do. This distinction is particularly important for a
regression test comparing two numerical engines.

\
`# Run the G07 setup in Case A first.`\
`X`` ``<-`` ``r09_matrix``(``d``,``vs``)`\
`Z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``X``)`\
`p`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X``,center``=``TRUE``,scale.``=``TRUE``)`\
`L`` ``<-`` ``p``$``rotation`\
`lambda`` ``<-`` ``p``$``sdev``^``2`\
`rho`` ``<-`` `[`cor`](https://rdrr.io/r/stats/cor.html)`(``Z``,``p``$``x``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``L``)``)``,`[`diag`](https://rdrr.io/r/base/diag.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``L``)``)``,tolerance``=``1e-10``)``)``,`\
` `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``rho``)``,`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``L``,``2``,`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``lambda``)``,``"*"``)``)``,tolerance``=``1e-10``)``)``)`\
`C`` ``<-`` ``100``*``L``^``2`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``C``)``-``100``)``<``1e-8``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``rho``[``,``1``:``2``,drop``=``FALSE``]``^``2``)``)`\
`q`` ``<-`` `[`pca_variable_plot_data`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)`(``f``,``"dot"``,metric``=``"contribution_pct"``,components``=``1``:``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``q``$``data``)`

This direct calculation checks three things independently:
orthonormality of the directions, equality of direct correlations and
correlations computed from loadings, and the 100% contribution identity.
In a comparison with pcaLab, align the rows of the rotation matrix by
variable name and the axes by their spectral identity. In a
well-separated setting, the eigenvector signs can be aligned by a
dot-product rule. Do not compare a signed vector from one engine with
its negative and interpret the discrepancy as numerical failure. For the
percentage table, compare only corresponding variable and component IDs,
and use a tolerance appropriate to the floating-point computation. The
purpose of the comparison is to test numerical quantities, not to force
two visualizations to have identical styling.

A more demanding regression example is a data matrix with more variables
than observations. The number of nonzero components is limited by the
centered rank. Some directions can have numerically zero eigenvalues and
cannot support the correlation formula after dividing by a zero score
standard deviation. The plotting interface should not silently normalize
meaningless directions to produce a 100% contribution chart. A coherent
analysis reports which directions are retained and why. When a variable
is constant, the corresponding correlation is undefined even though a
covariance loading may be zero. Distinguishing undefined from zero is
essential in a heatmap: the latter is a mathematical value, the former
is an unavailable quantity. Use a distinct missing-value color and
explain the status.

#### Compare standardized and unscaled geometries on a common dataset

The same physical variable can be recorded in different units. Consider
changing leaf nitrogen from g/kg to mg/kg by multiplying the column by
1,000. In a correlation PCA with explicit scaling, the standardized
column is unchanged apart from floating-point arithmetic. The unit
change should not change the score geometry or contributions. In an
unscaled covariance PCA, it can substantially change the relative
variances and thus the fitted directions. This is a useful pedagogical
contrast: it shows why preprocessing must be reported as part of a
contribution figure, rather than only the name of the statistical
method.

\
`X2`` ``<-`` ``X``; ``X2``[``,``"N_g_kg"``]`` ``<-`` ``1000``*``X2``[``,``"N_g_kg"``]`\
`a`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X``,center``=``TRUE``,scale.``=``TRUE``)`\
`b`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X2``,center``=``TRUE``,scale.``=``TRUE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``a``$``sdev``)``,`[`unname`](https://rdrr.io/r/base/unname.html)`(``b``$``sdev``)``,tolerance``=``1e-8``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X``,center``=``TRUE``,scale.``=``FALSE``)``$``sdev``^``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X2``,center``=``TRUE``,scale.``=``FALSE``)``$``sdev``^``2``)`\
`fc`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``,scale``=``FALSE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``fc``,``"dot"``,metric``=``"covariance_loading"``,components``=``1``:``2``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``fc``,``"dot"``,metric``=``"correlation_loading"``,components``=``1``:``2``)``)`\
`}`

The temporary matrix deliberately retains the same column name to test
the mathematical effect of the unit change. In a real dataset, update
the unit metadata and variable documentation as well; never retain an
incorrect unit label in a published figure. A covariance loading has the
units of the corresponding processed variable multiplied by a
standardized score relationship, whereas a correlation loading is
dimensionless. Plotting covariance loadings of variables with very
different units on one common axis can be difficult to interpret. That
is a scientific reason to prefer an explicitly chosen metric, not a
reason to silently rescale the plotted values while retaining the
original label. If unequal units are essential to the model, document
the geometry and select a display that supports the intended
interpretation.

#### Why a stable subspace can have unstable individual directions

Consider a two-dimensional eigenspace with equal eigenvalues. Rotating
its orthonormal basis changes the contribution of each variable to
either named direction, but the orthogonal projection onto the
two-dimensional space remains the same. For a variable represented
entirely within that subspace, the sum of its squared projections onto
any orthonormal basis of the space is invariant. In a near-tied
empirical problem, an analogous practical distinction applies:
individual loadings can vary considerably across resamples even when the
leading subspace is estimated consistently. This is why an interval for
a particular component may be unavailable while a joint subspace summary
is scientifically defensible.

\
`V`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``3``)``[``,``1``:``2``,drop``=``FALSE``]`\
`angle`` ``<-`` ``pi``/``4`\
`A`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``angle``)``,`[`sin`](https://rdrr.io/r/base/Trig.html)`(``angle``)``,``-`[`sin`](https://rdrr.io/r/base/Trig.html)`(``angle``)``,`[`cos`](https://rdrr.io/r/base/Trig.html)`(``angle``)``)``,``2``,``2``)`\
`W`` ``<-`` ``V`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``A`\
[`print`](https://rdrr.io/r/base/print.html)`(``100``*``V``^``2``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``100``*``W``^``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``V`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``V``)``,``W`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``W``)``,tolerance``=``1e-12``)``)``,`\
`          `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``V``^``2``)``,`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``W``^``2``)``,tolerance``=``1e-12``)``)``)`

In this exact example, the first variable contributes 100% to the first
original basis vector and zero to the second. After a 45-degree
rotation, it contributes 50% to each. No underlying two-dimensional
subspace has changed. A graph that ranks that variable first on the
first basis vector before rotation and tied after rotation is correctly
reporting a basis-specific quantity, but that quantity is not uniquely
determined by the tied eigenspace. The projection matrix and joint
squared projection remain the same. If the scientific aim is
interpretation of a common multivariate signal, a subspace contribution
view can be more appropriate than forcing a named PC1 or PC2
interpretation.

#### Compare rankings across levels without pretending they estimate the same axes

A treatment-mean PCA may place greater emphasis on variables whose means
differ between treatments. An individual-level PCA may emphasize
variables with large within-treatment variation or measurement
variability. Both can be relevant, but their first principal components
are not guaranteed to represent the same direction. A simple comparison
of two ranked PC1 contribution charts can conflate a change in axis
orientation with a change in relative importance. The package provides a
descriptive cross-fit consensus ranking for compatible experimental
contracts; it does not establish inferential equivalence of the
underlying components. For axis-specific comparison, assess the relation
of the subspaces or directions first.

\
`d2`` ``<-`` ``r09_read``(``"G02"``)`\
`o`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``r09_matrix``(``d2``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)``,observation_id``=``d2``$``observation_id``,`\
`              metadata``=``d2``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``o``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o``,``g``,ncomp``=``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o``,``g``,level``=``"means"``,ncomp``=``2``)`\
`co`` ``<-`` `[`pca_variable_consensus`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``m``)``,components``=``1``:``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``co``$``ranking``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``co``$``detail``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`pca_plot_variable_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_variable_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``m``)``,type``=``"dot"``,components``=``1``:``2``,draw``=``TRUE``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``m``)``,``"consensus"``,components``=``1``:``2``)``)`\
`}`

This example keeps the original experimental data and design contracts
identical across fits, so differences can be interpreted with respect to
the active level. It does not treat the two fitted objects as
independent evidence. The relative rank of a variable is ordinal; equal
rank differences do not necessarily imply equal differences in
contribution magnitude. Report both rank and metric where space allows.
If ranks are tied, preserve the average-rank convention rather than
assigning arbitrary superiority to the variable appearing first
alphabetically. In cross-fit consensus, the weights used to combine
ranks are a documented descriptive choice; a reader may wish to evaluate
sensitivity to that choice.

#### Publication figure assembly and audit

For a manuscript with two leading components, a useful panel sequence is
signed correlation loadings, contribution percentages, two-axis
communalities, and bootstrap contribution intervals with eligibility. A
single correlation circle can be helpful for geometry but may hide
labels when variables are numerous. A ranked dot plot is often more
readable for reporting exact contributions. Keep the order of variables
fixed when comparing different metrics, or explicitly note that the
ranking within each panel is independent. In a forest plot, ordering by
the original estimate is defensible if the same order is used for
intervals; ordering by each resample separately would represent a
different statistic. The numerical companion file should include all
variables even if a subset is displayed to fit the journal page.

\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` ``style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``,legend_position``=``"bottom"``)`\
` ``figs`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``signed``=`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"dot"``,metric``=``"correlation_loading"``,style``=``style``)``,`\
`              contribution``=`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f``,``"dot"``,metric``=``"contribution_pct"``,style``=``style``)``,`\
`              uncertainty``=`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``u``,``"dot"``,metric``=``"contribution_pct"``,style``=``style``)``,`\
`              eligibility``=`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``u``,``"eligibility"``,metric``=``"contribution_pct"``,style``=``style``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``figs``,`[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"R09_variables_"``,fileext``=``".pdf"``)``,style``=``style``)``)`\
` `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``u``$``axis``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(`[`tempdir`](https://rdrr.io/r/base/tempfile.html)`(``)``,``"R09_bootstrap_metrics.csv"``)``,row.names``=``FALSE``)`\
`}`

The audit should verify that the signed scale includes zero, that
percentages are not mixed with fractions, that unsupported intervals
remain unavailable, and that the figure caption states the metric rather
than merely calling it a loading. Export data in machine-readable form.
A screenshot of the forest plot cannot establish the eligible
denominator or the numerical accuracy of the interval. The underlying R
execution and graphics device tests must be performed on the installed
package. If optional graphics libraries are unavailable, the data-layer
functions still permit independent numerical review; record the missing
rendering capability rather than declaring the entire graphical workflow
validated.

### Extended methods workshop: use contribution figures as scientific evidence, not variable-selection certificates

#### Paired uncertainty for a contrast between variables

A researcher may ask whether K contributes more to the first component
than N. The observed percentage difference is easy to calculate.
However, a bootstrap contrast between the two variables should be
constructed on the same resampled and aligned axes. The separate
contribution intervals are dependent because all squared coefficients
sum to one on every eligible draw. An interval obtained by subtracting
endpoints from unrelated marginal intervals does not estimate the
empirical distribution of the paired difference. A useful independent
calculation retains a variable-by-draw contribution array and computes
the difference within each eligible draw. The draw-level reference in
this phase permits exactly that calculation without changing the
original fitted estimates.

In the independent G07 reference, both first axes satisfy the chosen
eligibility conditions in all 240 attempts. The array
`G07_bootstrap_reference.npz` stores contributions, absolute
correlations and eligibility. Load the array with NumPy, use the
first-axis eligibility flag, and extract the K and N positions in the
explicit variable order N, P, K, Ca, Mg. Calculate the difference for
each eligible attempt. If the difference distribution crosses zero, it
shows the observed rank can reverse under the resampling procedure. Even
if it does not cross zero, the nominal interval has not been calibrated
as a formal test. This is an exploratory comparison of two contributions
under a specified sample-based bootstrap, not evidence about the
biological superiority of one nutrient.

The same idea can be used for a ranking stability display. For each
eligible draw, rank the variables by their contribution to a specified
axis, using a consistent policy for ties. The fraction of draws in which
a variable ranks first differs from its selection frequency under a
fixed magnitude criterion. A variable with a stable second rank may
never be selected as first but can have a large and scientifically
interpretable contribution. A chart that labels first-rank frequency as
an inclusion probability would confuse two different estimands. The
current package’s documented rank graphics are deterministic; the paired
draw-level reference is an independent teaching extension, not a claim
that a new rank-bootstrap estimator was implemented in this editorial
phase.

#### Interpret contribution percentages when the number of variables changes

The equal-share reference depends on the number of variables included in
the fitted unit direction. With five variables it is 20%, while with
twenty variables it is 5%. If a researcher adds fifteen highly
correlated variables and recalculates PCA, the eigenvectors and their
contributions may change substantially. The contribution of a previously
measured variable can decline simply because the fitted space now
contains more representations of related information. Comparing its
contribution to the old 20% line would use the wrong denominator. The
analysis has changed, not just the graphic. A fair comparison should
report the active variable set and the scientific rationale for its
inclusion. If additional variables are supplementary rather than active,
they should not be counted in the contribution denominator.

Consider two identical standardized columns. Their shared direction can
be represented by equal coefficients in a leading component, while a
contrast between them contributes no sample variance. If one duplicate
is removed, the contribution of the retained measurement can increase in
the newly estimated direction. This does not establish that the retained
measurement has become more important biologically. It reflects the
change in dimension and redundancy. The redundancy module can flag
strongly associated variables and suggest representatives, but the
analyst must consider measurement cost, precision, biological
distinctions, and the intended use. Do not treat a change in percentage
contribution after feature removal as an independent validation of the
removal decision.

This issue is particularly relevant when comparing datasets from
different experiments with partially overlapping trait lists. One
experiment may measure several closely related indices of the same
physiological process, while another measures only one. A direct
comparison of contribution percentages may give the more densely
measured process greater aggregate weight. A scientifically defensible
analysis might define a common active trait set, use a carefully
justified weighting strategy, or compare explicitly defined groups of
variables under an appropriate method. The current classical
contribution interface should not be extended by silently summing
percentages over arbitrary groups without documenting the definition and
the denominator. If a grouped contribution is used, retain the
constituent variables and their individual percentages in the companion
data table.

#### High-dimensional display choices and their consequences

The G12 teaching dataset contains 80 generic response columns. A
complete heatmap of correlation loadings or contributions can be more
informative than dozens of individual bar charts, provided the color
scale, ordering and missing-value handling are explicit. If a figure
contains the ten largest contributions per axis, the subset is chosen
from the original fitted results. Its contribution percentages must
retain the denominator of the complete 80-variable direction.
Renormalizing the selected ten percentages to sum to 100 would change
the displayed quantity into a conditional share within the displayed
subset. That may be a valid separately defined statistic, but it is not
the original percentage contribution. A reader should be able to recover
the total share represented by the displayed variables and the omitted
share from the full table.

\
`h`` ``<-`` ``r09_read``(``"G12"``)`\
`cols`` ``<-`` `[`grep`](https://rdrr.io/r/base/grep.html)`(``"^V[0-9]+$"``,`[`names`](https://rdrr.io/r/base/names.html)`(``h``)``,value``=``TRUE``)`\
`fh`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``r09_matrix``(``h``,``cols``)``,scale``=``TRUE``,ncomp``=``3``)`\
`layer`` ``<-`` `[`pca_variable_plot_data`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)`(``fh``,``"dot"``,components``=``1``:``3``,metric``=``"contribution_pct"``)`\
`by_axis`` ``<-`` `[`split`](https://rdrr.io/r/base/split.html)`(``layer``$``data``,``layer``$``data``$``index``)`\
`for``(``z`` ``in`` ``by_axis``)`` ``{`\
` ``z`` ``<-`` ``z``[`[`order`](https://rdrr.io/r/base/order.html)`(``-``z``$``value``,``z``$``variable``)``,,drop``=``FALSE``]`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``z``,``10``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``displayed``=`[`sum`](https://rdrr.io/r/base/sum.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``z``$``value``,``10``)``)``,omitted``=`[`sum`](https://rdrr.io/r/base/sum.html)`(`[`tail`](https://rdrr.io/r/utils/head.html)`(``z``$``value``,``-``10``)``)``)``)`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``fh``,``"heatmap"``,components``=``1``:``3``,metric``=``"correlation_loading"``)``)`

In this local exercise, the complete table is calculated first, then
ordered and inspected by axis. It is not necessary to create a new PCA
using only the ten largest contributors to display their shares. If a
reduced-variable analysis is scientifically desired, fit it separately
and compare it with the original using validation appropriate to the
intended purpose. A retained component from the reduced fit is not
identical to the original component by name alone. If predictive
performance is part of the justification, variable selection must be
incorporated within the training procedure rather than performed on the
entire dataset before evaluating held-out observations. This tutorial
does not implement a predictive variable-selection benchmark; that is a
distinct task.

#### Choose the correct graphical scale for different metrics

Signed coefficients and signed correlation loadings require a visual
reference at zero. A diverging color palette for a heatmap should have a
center at zero, with the two sides of equal magnitude represented
symmetrically. Contribution percentages and communalities are
nonnegative; a sequential palette is more natural. A correlation loading
belongs to the range minus one to one when defined, while a communality
in standardized PCA lies between zero and one for a valid selected
orthogonal subspace. A contribution percentage can reach 100 for a
single variable on a direction but typically lies well below that value
in a multivariate dataset. Fixing the horizontal scale at zero to 100
supports direct comparison of components but may make subtle differences
difficult to see when there are many variables. A zoomed panel can aid
inspection if the restricted range is explicitly labeled and the full
table is available. A bar chart with a truncated baseline is especially
problematic because it exaggerates apparent length differences.

Intervals for bounded quantities should remain in their admissible range
under the percentile calculation on valid draw-level values. An interval
for a signed coefficient should not be clipped merely because an analyst
expects it to remain positive. If a direction is aligned globally and a
particular variable changes sign across eligible draws, the sign change
can be an important result. Conversely, a sign change caused by failing
to align an entire direction is a numerical artifact. These two
situations are distinguished by reviewing the loading-vector
correspondence and the draw diagnostics. Plotting only absolute
coefficients may conceal genuine changes in orientation of individual
associations, although it is appropriate when the scientific rule
explicitly uses magnitude. Retain a signed table even when the primary
contribution figure is unsigned.

#### Audit the contribution and uncertainty records together

A complete graphical record contains both the observed metric and its
sampling summary. For every bootstrap axis and variable, retain the
component identity, point estimate, interval bounds, eligibility count,
attempted count and sufficient-support flag. Verify that intervals are
ordered when available; an original estimate need not be within the
empirical percentile interval in every finite-sample case. Do not reject
a result merely because a percentile interval excludes the original
estimate, since that can reflect bias or the conditional draw
distribution. Instead, review the bootstrap procedure, draw count,
alignment diagnostics and coverage evidence. For a subspace, preserve
its specific leading dimension and the spectral boundary diagnostic.
Comparing an individual-axis interval with a cumulative-subspace
interval as if they estimated the same quantity is not meaningful.

These checks protect scientific interpretability independently of the
rendering engine. During local validation, compare the native plotting
data with direct numerical references and exercise both supported and
deliberately unsupported requests. Review the appearance at the intended
publication size, but treat visual inspection as complementary to the
numerical checks. The R09 figures and their companion files provide
transparent instructional examples; calibration of interval coverage and
the execution of the actual R engine are still required before claiming
validated inferential performance.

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

Fisher, A., Caffo, B., Schwartz, B., & Zipunnikov, V. (2016). Fast,
exact bootstrap principal component analysis for p \> 1 million.
*Journal of the American Statistical Association*, 111, 846–860.
[DOI](https://doi.org/10.1080/01621459.2015.1062383).
