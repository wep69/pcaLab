# Interactive three-dimensional PCA and projections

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
> 0.8.0.9017. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Interactive three-dimensional PCA: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_36.svg)

Interactive three-dimensional PCA: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

## Scientific question

Three-dimensional graphics allow exploration of structures obscured by a
single planar view. They require three numerically informative
directions. A centered PCA of three treatment means has maximum rank two
and cannot support a meaningful third axis. A biplot vector multiplier
affects appearance, not the underlying estimator.

## Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on interactive three-dimensional pca and
projections; the integrated workflow is in
`v00-start-here-integrated-workflow`.

## Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

### Interactive 3D and orthogonal publication panels (07F)

Three-dimensional figures are useful for exploring the first three
positive PCs, but rotation and perspective can hide overlap. Use the
three orthogonal projections for publication alongside the interactive
display. The new API uses frozen coordinates, not new PCA fits. Select
three distinct positive axes. In particular, a centered PCA of three
treatment means has at most two positive components; a genuine 3D
mean-profile geometry needs at least four profiles and sufficient rank.

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
`d3`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``, group``=``iris``$``Species``)`\
[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``d3``, alpha``=``.75``)`\
`panels`` ``<-`` `[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``d3``)`\
`panels``$``axis1_axis3`\
[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``f``, ``"biplot"``, vector_scale``=``3``, labels``=``TRUE``)`\
[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``f``, ``"loadings"``, metric``=``"correlation_loading"``)`\
`cl`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``, k``=``3``)`\
[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``cl``, ``"clusters"``)`

For experimental fits with three positive axes, use
`type="experimental"`, `view="combined"` and `links=TRUE` to show
original observations and profiles on the same frozen geometry. Use
`type="trajectory"`, `view="observations"` for repeated measures with
declared unit and time. The paths join observed occasions only. When
plotting stored clustering, the axes refer to columns of the actual
clustered input; assignments can depend on additional dimensions. Noise
remains explicitly marked, and soft memberships appear in hover text.
These are not uncertainty probabilities from bootstrap. Biplot rays are
scaled eigenvectors; the multiplier is recorded and is not a correlation
loading. All static panels use the same coordinates as the corresponding
interactive object.

## A small verification: Check three informative eigenvalues

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`X`` ``<-`` `[`aggregate`](https://rdrr.io/r/stats/aggregate.html)`(``iris``[``,``1``:``4``]``,`[`list`](https://rdrr.io/r/base/list.html)`(``iris``$``Species``)``,``mean``)``[``,``-``1``]`\
`p`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X``,scale.``=``TRUE``)`\
[`sum`](https://rdrr.io/r/base/sum.html)`(``p``$``sdev`` ``>`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``p``$``sdev``)``*`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``.Machine``$``double.eps``)``)`

## Applied agronomy exercise

Use a classical fit with three positive eigenvalues and produce scores,
biplot and loadings views. Compare the three planar projections with the
same stored coordinates. Attempt the same operation on a rank-two mean
fit and inspect the expected error. Compare data-proportional versus
cubic presentation aspects.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

## Interpretation and decision boundary

Interactive rendering depends on a browser and WebGL. Use static
projections for publication, including axis units and variance
percentages. Do not interpret a rotated screen image as a change in the
fitted PCA. Inspect hover text for accidental disclosure of identifiers.

## Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

### `pca_3d_data()`

Prepare coordinates, point roles, keyed segments and labels for
interactive or static graphics without refitting.

\
[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``object``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"experimental"``, ``"biplot"``,`\
`  ``"clusters"``, ``"trajectory"``, ``"loadings"``)``, dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1L``, ``2L``, ``3L``)``,`\
`  group ``=`` ``NULL``, view ``=`` ``"combined"``, profile ``=`` ``"projected_mean"``,`\
`  weights ``=`` ``NULL``, unit_policy ``=`` ``"error"``, links ``=`` ``FALSE``,`\
`  metric ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"correlation_loading"``, ``"eigenvector"``, ``"contribution_pct"``)``,`\
`  vector_scale ``=`` ``1``, max_points ``=`` ``20000L``)`

- **object:** Centered classical PCA fit, experimental PCA fit, or
  stored clustering result for clusters.

- **type:** One of the six graphical families.

- **dims:** Three distinct retained PC indices; for clusters, positions
  in the actual clustering matrix.

- **group:** For scores and biplot, one category per active row in
  stored order (names, if supplied, must match row IDs). For
  experimental and trajectory, treatment/time columns as in
  pca_experiment_plot_data().

- **view,profile,weights,unit_policy,links:** Experimental projection
  options as in pca_experiment_plot_data(). Use view=“observations” for
  trajectories without profiles.

- **metric:** Variable coordinate metric for loadings.

- **vector_scale:** Positive explicit visual multiplier of eigenvector
  rays for biplot.

- **max_points:** Maximum number of displayed points, checked before
  plotting.

**Returns:** A pca_3d_data list with points, segments, categories, axis
labels, dimensions, geometry, notes and metric metadata.

Classical fit views reject numerically null axes; three mean profiles
cannot define three positive centered PCs. Cluster coordinates are the
actual clustered columns, not necessarily PCA axes; labels are fitted in
the full clustering geometry. Noise is distinct from a group; posterior
probabilities, fuzzy degrees and density strengths are descriptive.
Experimental observations and profiles retain their active or
supplementary roles. Trajectories join observed times within units only.
Biplot uses scores and scaled unit eigenvectors: the score-ray inner
product divided by vector_scale reconstructs the selected processed
subspace. Rays are not correlation loadings. For loadings, undefined
correlations are rejected; percentages are nonnegative coordinates, not
signed rays. No inference.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``3``)`\
[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,group``=``iris``$``Species``)`\
[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,``"biplot"``,vector_scale``=``3``)`\
`cl`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``)`\
[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``cl``,``"clusters"``)`

### `pca_plot_3d()`

Use Plotly scatter3d traces, category colours, point roles, hover and
segmented paths on frozen coordinates.

\
[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``object``, type ``=`` ``"scores"``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  alpha ``=`` ``.8``, labels ``=`` ``FALSE``, aspect ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"data"``, ``"cube"``)``)`

- **object:** Input for pca_3d_data() or a prepared pca_3d_data object.

- **type:** Graphical family; ignored for prepared data.

- **…:** Arguments for data preparation; omit with prepared data.

- **style:** Local editorial style.

- **alpha:** Scalar marker opacity in (0,1\].

- **labels:** Show point labels in addition to hover details.

- **aspect:** Data-proportional or cube display. Cube mode does not
  preserve distance proportions.

**Returns:** A Plotly object.

Rotate and zoom using Plotly controls. Legend toggles traces, not data
or clustering. No selection-based refitting. WebGL is required for
interactive rendering. The static counterpart uses orthogonal
projections, not a screenshot.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``,quietly``=``TRUE``)``)`` ``{`\
`  ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``3``)`\
`  `[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``f``,group``=``iris``$``Species``)`\
`  `[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``f``,``"biplot"``,vector_scale``=``3``)`\
`  `[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``f``,``"loadings"``,metric``=``"contribution_pct"``,labels``=``TRUE``)`\
`}`

### `pca_plot_3d_static()`

Project the same 3D points and segments onto the three coordinate planes
with equal axis units. No refitting.

\
[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``object``, type ``=`` ``"scores"``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  labels ``=`` ``FALSE``, draw ``=`` ``FALSE``)`

- **object:** Input for pca_3d_data() or prepared 3D plot data.

- **type:** Graphical family; ignored for prepared data.

- **…:** Arguments for data preparation; omit with prepared data.

- **style:** Local editorial style.

- **labels:** Show point labels.

- **draw:** Draw the three panels on the current device.

**Returns:** Named list of three ggplot objects, invisibly when
draw=TRUE.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``3``)`\
`  `[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``f``,group``=``iris``$``Species``)`\
`  `[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``f``,``"biplot"``,vector_scale``=``3``)`\
`  `[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``f``,``"loadings"``,metric``=``"correlation_loading"``)`\
`}`

## A laboratory of frozen three-dimensional geometry

A three-dimensional score plot is a view of a fitted coordinate system,
not a second statistical analysis. The most important object to save is
therefore the table of coordinates and their identities, not a
screenshot. In this laboratory, the three selected score columns retain
their original scaling, including their different variances. Their axes
are not rescaled to have unit variance by the act of rotating the
figure. This distinction matters when the scientist wants to compare the
Euclidean distances among genotypes, the positions of treatment means,
or the directions of the agronomic traits. The camera changes what the
observer sees; it does not change which observations contributed to the
fitted covariance matrix. An apparently separated cluster in one view
can overlap another cluster when viewed from a different angle.

The independent illustrations use the deterministic five-treatment,
five-block agronomy laboratory defined in `R/teach-lab.R`. The values
are calculated independently from the formula in that source, not
extracted from a running Shiny application. The four responses are
yield, height, nitrogen concentration and phosphorus concentration. They
deliberately vary on different original scales. In the standardized
individual analysis all 25 rows enter the fit. The fifth treatment is
not a replicate of the first, and the five block labels identify a
possible source of dependence. These plots are descriptive; they cannot
establish treatment significance. The companion CSV files identify the
25 rows and include the full score table. The Python sign convention can
differ from the R sign convention, so compare distances and
reconstructed matrices rather than insisting on identical signs.

For a centered processed matrix $`Z`$, write its singular value
decomposition as $`Z=UDV^\top`$. The ordinary scores are $`T=ZV=UD`$.
The eigenvalues of the sample covariance of $`Z`$ are $`d_j^2/(n-1)`$.
If the three selected axes are indexed by a set $`J`$, then the
displayed coordinates are the rows of $`T_J`$. For two observations
$`a`$ and $`b`$, the squared distance in the displayed subspace is
$`\sum_{j\in J}(t_{aj}-t_{bj})^2`$. This is bounded above by the squared
distance in the full processed space, because the remaining squared
coordinate differences are nonnegative. That property only holds for a
common orthonormal geometry. It is not a justification for comparing
arbitrary distances across separately standardized fits.

The selected triple need not be the first three axes. Axes 1, 3 and 4
could be displayed when an investigator wants to examine a particular
contrast, provided all are retained and informative. The accompanying
caption should name the axes explicitly and give their individual
variance percentages using the original denominator. Rescaling the
displayed percentages to sum to one hundred would be misleading unless
the denominator is explicitly described as the variance in the displayed
subspace. When the omitted dimensions contain an agronomically important
contrast, even a high cumulative variance percentage cannot prove that
the view preserves treatment discrimination.

![Figure R10-36.1. Three score directions (display aspect
adjusted).](figuresR10/R10_36_1.svg)

Figure R10-36.1. Three score directions (display aspect adjusted).

*Figure R10-36.1. Three score directions (display aspect adjusted).
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `scores.csv` in the R10
validation data folder.*

The static perspective illustration adjusts the display aspect for
legibility; use its orthogonal companion or the interactive data-aspect
setting for distance interpretation. The independent score table yields
about 99.43% cumulative variance for the first three axes. That value is
a feature of the constructed example. It is not an expected performance
of the package or a general argument for retaining three axes. If the
investigator has selected two components through cross-validation, using
a third merely to make the graph attractive can change the substantive
interpretation. A reasonable exploratory workflow shows the third axis
as a supplementary view while keeping the selected inferential or
predictive dimension unchanged. Explain this distinction in the caption
and in the analysis log.

### Three projection planes are a scientific companion, not a decoration

The static panels report PC1 against PC2, PC1 against PC3, and PC2
against PC3. A planar distance may be zero even if the corresponding
three-dimensional distance is positive. Two points with equal first and
second coordinates but different third coordinates coincide in the first
panel. The other two panels reveal the difference. Conversely, a
perspective camera can superimpose points that are far apart. The
orthogonal panels avoid perspective foreshortening and make the
component units explicit. They still cannot replace a quantitative
distance table when there are many overlapping points.

![Figure R10-36.2. Orthogonal panels of the same
coordinates.](figuresR10/R10_36_2.svg)

Figure R10-36.2. Orthogonal panels of the same coordinates.

*Figure R10-36.2. Orthogonal panels of the same coordinates. Independent
Python reference or reanalysis of stored 09A independent evidence, not
evaluated R output. Source: `scores.csv` in the R10 validation data
folder.*

Use the same limits or a common unit aspect when comparing distances
across panels. Equal axis units mean that one coordinate unit has the
same physical length along both axes; they do not mean that the ranges
must be identical. The panel with the smaller vertical variance may be
narrow. Making it visually square by stretching the vertical direction
will change the apparent angle and shape of the point cloud. For an
exploratory dashboard a cube aspect can be useful for seeing a weak
direction, but a distance-based interpretation must refer to the stored
data coordinates. If a screenshot is included in a presentation, specify
the aspect setting and provide the equal-unit panels in the
supplementary file.

An interactive trace can use an opacity setting to reduce occlusion, but
opacity is not a confidence level. In a dense cloud, rendering order,
lighting and overlapping markers affect perceived density. Use a
numerical count or density estimate for such conclusions. Likewise a
legend toggle removes traces from the current view without removing
their observations from the model. The fit remains unchanged. A student
who hides an outlying treatment and observes a more compact cloud has
not refitted an outlier-free model. That would require an explicit,
justified new analysis with its own provenance, never an invisible
graphical operation.

### Local execution and identity contract

The following examples deliberately separate coordinate preparation,
rendering and export. Run each named case in a clean R session with the
installed version 0.8.0.9017. The data source is the deterministic
teaching module. The independent HTML demonstration
`interactive/frozen_scores_3d.html` in the R10 documentation bundle
contains Plotly.js and the independent Python coordinates. It is a
browser illustration, not the result of executing the following R code.
Its data and cube aspect buttons are provided to demonstrate the
difference visually.

## Case A. Individual plots in a randomized complete block design

**Question.** A breeding researcher wishes to describe multivariate
phenotypes of five treatments without discarding the variability among
plots. The researcher also wishes to show treatment labels and identify
individual plots in an interactive view. The unit of analysis is the
plot, with treatment and block as metadata. The plot points represent
total observed variation; they do not isolate the treatment effect. The
five treatment profiles are not used to fit this individual geometry.
This is an important first case because users often ask for a
three-dimensional figure of a treatment experiment while inadvertently
supplying only the means.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"balanced"``, standardize``=``TRUE``, nboot``=``0``)`\
`f`` ``<-`` ``a``$``individual`\
`D`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``, type``=``"experimental"``, dims``=``1``:``3``,`\
`                 view``=``"combined"``, links``=``TRUE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``D``,``"pca_3d_data"``)``,`\
`          ``!`[`anyDuplicated`](https://rdrr.io/r/base/duplicated.html)`(``D``$``points``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"role"``,``"id"``)``]``)``,`\
`          `[`all`](https://rdrr.io/r/base/all.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``D``$``points``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``,``"y"``,``"z"``)``]``)``)``)``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``D``$``points``)``; `[`head`](https://rdrr.io/r/utils/head.html)`(``D``$``segments``)``; ``D``$``notes`

The returned object has a point table, axis labels, geometry description
and segments if the view provides them. The combination of point role
and identifier is the key: the identifier by itself may be used in more
than one role. Validate unique keys before joining the table with an
agronomic spreadsheet. Avoid a positional join when the spreadsheet has
been sorted by yield or treatment. Use the treatment membership from the
stored experimental metadata, not a newly sorted vector. In a
publication distinguish the active plot points from supplementary
profiles using symbol and legend, even when they share a treatment
color. Supplementary means are not extra observations in the sample
size.

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``,quietly``=``TRUE``)``)`` ``{`\
`  ``p`` ``<-`` `[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``D``, aspect``=``"data"``, alpha``=``.7``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``p``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``D``, aspect``=``"cube"``, alpha``=``.7``)``)`\
`}`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``panels`` ``<-`` `[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``D``)`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``panels``)``,`\
`    `[`c`](https://rdrr.io/r/base/c.html)`(``"axis1_axis2"``,``"axis1_axis3"``,``"axis2_axis3"``)``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``panels``$``axis1_axis3``)`\
`}`

The independent centroid figure below is the mean of the observation
scores within each treatment. Because preprocessing here is affine,
projecting a raw treatment mean with the same centering and scaling
gives the same result. Do not generalize that equality to nonlinear
transformations. For example, the logarithm of a mean is not generally
the mean of logarithms. The package exposes the distinction between
profile construction and coordinate averaging. The desired profile
should correspond to the scientific question: the projection of a
representative raw trait vector, or the center of the observed point
cloud. Record the profile option rather than using the two
interchangeably.

![Figure R10-36.3. Supplementary group centroids on observation
geometry.](figuresR10/R10_36_3.svg)

Figure R10-36.3. Supplementary group centroids on observation geometry.

*Figure R10-36.3. Supplementary group centroids on observation geometry.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `scores.csv; centroids.csv` in
the R10 validation data folder.*

The connecting segments show displacement in the fitted geometry. They
are not residuals from a randomized block analysis or confidence bounds.
If one treatment has greater within-group dispersion, the display can
motivate a heterogeneity investigation, but it does not by itself test
whether the variability differs. An adjusted treatment mean may lie away
from the arithmetic score centroid in an unbalanced block design. A
combined display must state which profile is used and which fit supplies
the geometry. Mixing coordinates from independently standardized
individual and mean fits is not a combined display in a common
coordinate system.

**Interpretation and reporting.** A suitable caption is: “Individual
plot scores from centered and unit-variance PCA of four constructed
traits, with supplementary treatment profiles on the same fitted axes.
Lines connect observations to their corresponding displayed profile;
colors and shapes identify treatments. The third dimension is
exploratory.” Replace “constructed” only when a genuine experimental
dataset and its provenance are available. The caption deliberately omits
claims about significant differences. In a real randomized block design,
use appropriate experimental inference (such as a validated ASCA or
trait-specific model) rather than interpreting visual group separation
as treatment significance.

## Case B. Means, rank and biplot reconstruction

**Question.** A breeder wants a compact figure of five treatment means,
with repetitions projected afterwards for interpretation. The fit is now
performed on five profiles, each with equal weight in the classical PCA.
Centering imposes a linear dependency among rows. With three profiles
there are at most two nonzero singular values, even if there are ten
traits. For five profiles there can be up to four. The number of
variables alone cannot establish three-dimensional eligibility. The rank
may be lower than that maximum when the profiles are collinear or
otherwise redundant. Check the effective rank from the actual fit.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``level``=``"means"``, standardize``=``TRUE``)`\
`f`` ``<-`` ``a``$``means`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``f``$``ncomp``>=``3L``)`\
`d`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``, ``"biplot"``, dims``=``1``:``3``, vector_scale``=``3``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``d``$``vector_scale``==``3``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``d``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``d``)``$``axis1_axis2``)`

The biplot uses score coordinates and eigenvector rays. For a positive
multiplier $`q`$, a variable ray is $`qv_{j,J}`$. The inner product of
the observation coordinates with that displayed ray, divided by $`q`$,
equals the selected-subspace reconstruction of processed trait $`j`$.
Scaling the rays by three makes them easier to see but does not triple
their contribution, correlation or biological importance. If the
multiplier is not recorded, the reader cannot recover the intended
reconstruction relationship from the graph. A long arrow in a plotted
biplot does not automatically mean a large correlation: the displayed
ray depends on the biplot convention. The separate correlation-loading
view is better for interpreting standardized associations.

![Figure R10-36.4. Ray scaling changes the drawing, not the
reconstruction.](figuresR10/R10_36_4.svg)

Figure R10-36.4. Ray scaling changes the drawing, not the
reconstruction.

*Figure R10-36.4. Ray scaling changes the drawing, not the
reconstruction. Independent Python reference or reanalysis of stored 09A
independent evidence, not evaluated R output. Source:
`scores.csv; loadings.csv` in the R10 validation data folder.*

For a centered, scaled ordinary PCA the correlation of variable $`j`$
with PC $`k`$ is $`r_{jk}=\sqrt{\lambda_k}v_{jk}`$. In the covariance
version it must additionally be divided by the processed variable
standard deviation. The eigenvector coordinates and correlation
coordinates therefore use different scales. The contribution percentage
is $`100v_{jk}^2`$, which removes sign. The loadings mode can display
each of these quantities by name. Do not overlay a contribution
percentage as if it were a signed correlation ray. If a variable is
constant, the correlation is undefined; the package rejects that
representation rather than creating a false zero direction.

\
`J`` ``<-`` ``1``:``3`\
`V`` ``<-`` ``f``$``loadings``[``,``J``,drop``=``FALSE``]``; ``S`` ``<-`` ``f``$``scores``[``,``J``,drop``=``FALSE``]`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``S`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``3``*``V``)``/``3``,``S`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``V``)``)``)``)`\
`cor_view`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,``"loadings"``,dims``=``J``,metric``=``"correlation_loading"``)`\
`pc_view`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,``"loadings"``,dims``=``J``,metric``=``"contribution_pct"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``pc_view``$``points``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``,``"y"``,``"z"``)``]``)``>=``0``)``)`

![Figure R10-36.5. Centered profile PCA has rank at most n −
1.](figuresR10/R10_36_5.svg)

Figure R10-36.5. Centered profile PCA has rank at most n − 1.

*Figure R10-36.5. Centered profile PCA has rank at most n − 1.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `profile_rank.csv` in the R10
validation data folder.*

The third eigenvalue for the first three constructed profiles is about
$`3.43\times10^{-30}`$ in the independent SVD. This is numerical
roundoff, not an informative component. For all five profiles the
independent third eigenvalue is approximately 0.02284 in correlation
geometry. Although positive, that direction accounts for a small
fraction of the total variance. There is no universal minimum eigenvalue
for exploratory display, but near-zero axes and very close eigenvalues
require particular care. A weak third component may show a meaningful
trait contrast or sampling instability; the graph cannot distinguish
these possibilities by itself.

\
`X`` ``<-`` `[`aggregate`](https://rdrr.io/r/stats/aggregate.html)`(``iris``[``,``1``:``4``]``, `[`list`](https://rdrr.io/r/base/list.html)`(``iris``$``Species``)``, ``mean``)``[``,``-``1``]`\
`base`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X``, center``=``TRUE``, scale.``=``TRUE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``base``$``sdev`` ``>`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``base``$``sdev``)``*`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``.Machine``$``double.eps``)``)``<=``2``)`\
`# Deliberate invalid request: third positive centered axis cannot exist.`\
[`try`](https://rdrr.io/r/base/try.html)`(``{`` ``bad`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``,scale``=``TRUE``,ncomp``=``3``)`\
`      `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``bad``,dims``=``1``:``3``)`` ``}``)`

Do not generate a constant zero third coordinate and then label it as a
meaningful PC. A two-dimensional plot with the true rank is the
appropriate alternative. Nor should independent jitter be interpreted as
the missing dimension. Jitter may be used to reveal overplotting in a
clearly labeled graphic, but never as a substitute for a statistical
direction. The same reasoning applies when an algorithm rejects an
unavailable PC because the user retained only two components. Refit only
when there is a scientific reason to change the dimension and explicitly
record the new result.

## Case C. Cluster assignments fitted in a higher-dimensional space

**Question.** An analyst fits Ward clustering in four score dimensions
and wants a three-dimensional display. The classification was defined by
the full four-dimensional geometry, while the figure shows only three
columns. Points that appear close in the display may be assigned
differently because of the fourth coordinate. This case also applies
when clustering occurs in the processed trait space rather than in a
score space. In the latter situation, the selected coordinate columns
are traits, not principal components. Read the `axis_labels` and
`geometry` fields; do not rename them all PC1, PC2 and PC3.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``standardize``=``TRUE``)`\
`f`` ``<-`` ``a``$``individual`\
`cl`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,dims``=``1``:``4``)`\
`D3`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``cl``,``"clusters"``,dims``=``1``:``3``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``D3``$``geometry``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``D3``$``axis_labels``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``D3``$``notes``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``D3``)``)`

In a mixture model a posterior class probability is conditional on the
fitted parameters and assumptions. In a fuzzy solution a membership
coefficient expresses relative affinity under the chosen objective. In
density clustering, membership strength is yet another quantity. None is
an empirical probability that the observation will keep its cluster
under a design-aware bootstrap. The hover text labels these meanings
separately. A common presentation error is to shade points by membership
and describe that shading as confidence. A defensible caption identifies
the actual measure, its model and its scale. With DBSCAN, the noise
points must remain distinct from the identified groups; they are not an
additional compact cluster. A visually attractive group with low
coverage may describe only a fraction of the dataset.

For repeated measurements, use `type="trajectory"` only when the fitted
experimental object includes declared unit and time information. The
lines connect observed occasions within the same unit, not adjacent rows
across different units. They do not imply continuous observations
between times or interpolation of an unmeasured trajectory. If time is
irregular, line length in PC coordinates is displacement, not a rate
unless divided by the corresponding time interval. A single path per
treatment that averages across changing units can confound longitudinal
variation and changes in sample composition. Retain the unit key and the
observation times when interpreting trajectories.

### A practical review of the browser artifact

Inspect the offline widget before sharing. Open it in a modern browser
with local WebGL available. Rotate until each of the three directions is
visible, zoom, toggle a treatment trace and compare the visible
coordinates on hover with the companion `scores.csv`. Then select cube
aspect and ask whether the numeric values change. They should not. A
failed WebGL context, blocked script or browser sandbox is a rendering
failure, not a statistical failure. Record the environment and use the
static orthogonal panels as the fallback. Never claim that all browsers
have been tested merely because the self-contained file was successfully
written.

\
`# Use a fresh directory to avoid overwriting existing evidence.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``,quietly``=``TRUE``)`` ``&&`\
`    `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"htmlwidgets"``,quietly``=``TRUE``)`` ``&&`\
`    `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rmarkdown"``,quietly``=``TRUE``)`` ``&&`\
`    ``rmarkdown``::`[`pandoc_available`](https://pkgs.rstudio.com/rmarkdown/reference/pandoc_available.html)`(``)``)`` ``{`\
`  ``p`` ``<-`` `[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``D3``,aspect``=``"data"``)`\
`  ``path`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".html"``)`\
`  ``manifest`` ``<-`` `[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``p``,``path``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``manifest``)`\
`}`

The HTML may expose all embedded point identifiers and numeric
coordinates even if the user never hovers over those points. Hiding a
trace or removing visible labels is not redaction. In sensitive
experiments, create a separately approved release dataset with
pseudonymous identifiers and no confidential metadata; regenerate the
graphic from that approved object. Check the HTML source and the actual
browser view. The `max_points` guard is a point count bound, not a
guarantee of browser performance. Large labels, numerous segments and
multiple traces can consume substantial memory even when the point count
is modest. If subsampling becomes necessary, preserve the analysis fit,
document the display selection rule and keep the complete coordinate
table under appropriate access controls.

## Five solved exercises

**Exercise 1.** Three treatment mean profiles each contain 12 traits. A
colleague asks for three informative axes and argues that the number of
traits permits them. What is the maximum centered rank? What is the
appropriate representation?

**Solution.** Centering imposes a sum-to-zero constraint on each column.
Therefore the row space has dimension at most $`3-1=2`$, independently
of the number of traits. A third singular value must be zero up to
numerical roundoff. Use the two informative axes, after checking actual
rank, and explain why three-dimensional rendering is not appropriate.
The independent rank figure provides a numerical example of this
constraint. Adding original repetitions changes the analysis unit and
cannot be treated as a purely graphical remedy.

**Exercise 2.** Two score rows are $`(1,2,0)`$ and $`(1,2,4)`$.
Calculate the distance in the PC1-PC2 panel and the three-dimensional
distance. Would assigning them to different clusters be incompatible
with the panel?

**Solution.** The first two coordinate differences are zero, so the
planar distance is zero. The third difference is four, so the full
displayed distance is four. Different cluster assignments are entirely
possible. A cluster algorithm may also use further coordinates not
displayed. A projection is not an injective map for general point clouds
and cannot by itself invalidate a partition.

**Exercise 3.** A processed observation has scores $`(2,-1,0.5)`$ and a
variable has eigenvector entries $`(0.4,0.1,-0.2)`$. Its ray is
displayed with multiplier three. Calculate the reconstructed
contribution of these axes and the displayed inner product.

**Solution.** The processed reconstruction is
$`2(0.4)-0.1-0.5(0.2)=0.6`$. Multiplication of the ray by three produces
$`(1.2,0.3,-0.6)`$ and the inner product becomes 1.8. Divide by the
recorded multiplier to recover 0.6. Neither 1.8 nor 0.6 is a correlation
coefficient. The latter is a reconstructed processed measurement on the
selected subspace.

**Exercise 4.** A bootstrap analyst obtains almost identical
two-dimensional subspaces but individual PC1 and PC2 directions switch
between fits. Is it appropriate to align a rotated two-dimensional basis
and call the resulting axes independent principal components?

**Solution.** No. The aligned basis may be appropriate for comparing the
joint subspace, but an arbitrary rotation of two unequal-eigenvalue
directions does not preserve diagonal score covariance. If the
eigenvalues tie, the directions are not uniquely identifiable. Report
principal angles or projector distances for the joint subspace and be
cautious about axis-specific estimates. Rotating a camera is unrelated
to the statistical alignment of eigenvectors.

**Exercise 5.** A figure was clustered on four PCs, visualized on three,
and then exported with a cube aspect. A reviewer asks for evidence that
group distances are preserved. Which checks are sufficient?

**Solution.** Retain the full input distance table or recompute it from
the four stored columns and confirm the original assignments are
unchanged. Compare it with distances in the three selected columns and
quantify the lost fourth-coordinate contribution. The square root of the
sum of squared coordinate differences gives the correct distance in each
geometry. The cube screen distances are not a measure of either. Provide
equal-unit orthogonal projections and, if relevant, a separate
validation of the clustering in the full fitted input. The figure alone
cannot certify the distance claim.

## Review worksheet for scientific use

Before exporting the final artwork, retain a small metadata sheet with
the fit version, data checksum, analysis level, transformation, scaling
method, retained dimension, displayed indices, role of each point,
grouping source, coordinate columns and plot aspect. Include the biplot
multiplier when it is used. Keep the coordinates and the graph together.
A second analyst should be able to regenerate the static projections
without fitting a new PCA. The point count, category labels and segment
endpoints should agree with the stored data. For a trajectory display,
join the endpoints to the unit and time metadata and check that they
represent observed pairs within units. For a mean display, check that
the profiles correspond to the intended group definitions and are not
counted twice.

Record a failed validation instead of forcing an inappropriate graph. A
rejected rank, unsupported engine, missing optional dependency or
ambiguous identifier is a useful indication that the requested view is
not supported under the given conditions. In that situation, the
appropriate action is to inspect the underlying object or use a simpler
supported figure. The coordinate-preparation API deliberately supports a
restricted set of geometries, so an advanced estimator whose loadings do
not obey classical identities must not be coerced into a classical
biplot by copying fields. The teaching examples concern centered
classical PCA and stored clustering inputs, not every method exposed by
pcaLab.

Finally, separate numerical correctness from presentation quality. The
independent reference figures establish specific algebraic relationships
for deterministic data. The native R graphics need their own runtime
checks, including coordinate correspondence, Plotly trace content, font
rendering and exported files. A visually correct Python illustration is
not a pass for a native R plotting function. The R10 validation script
and the Windows instructions identify these as separate gates.

## Advanced laboratory: prove and audit the coordinate relationships

### Reconstruct selected trait values from the frozen biplot

The biplot identity deserves a separate audit because plotting software
can legitimately choose several scaling conventions. Suppose an
investigator exports a table of observation coordinates, a table of
variable rays and a multiplier. These three objects are enough to
compute a selected-rank approximation to the processed matrix for the
convention used in
[`pca_3d_data()`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md).
They are not enough to recover the original measurements unless the
centering and scaling parameters are also retained. If the
transformation was nonlinear, reconstruction on the original scale
additionally requires the correct inverse transformation, where
available. For example, a log transformation changes the meaning of a
Euclidean residual. A difference of one on the log scale represents a
multiplicative change on the original scale, not one original
measurement unit. An exported score table without the preprocessing
contract therefore cannot be interpreted as a complete copy of the
observations.

A useful engineering test begins with the independent or native fitted
score matrix and selects the same indices in both matrices. Let
$`A=T_J`$ and $`B=qV_J`$. The product $`AB^\top/q`$ is the orthogonal
projection of the processed data onto the selected directions. For a
full retained orthonormal basis the product reconstructs the entire
processed matrix, up to numerical error. For a selected triple it
reconstructs only the portion of the data in that triple. It is possible
to measure the lost information without using the original trait labels
in the figure by computing the Frobenius norm of the residual matrix.
That calculation is a matrix reconstruction criterion, not a statistical
confidence measure.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``)``$``individual`\
`J`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1L``,``3L``,``4L``)``; ``q`` ``<-`` ``2.5`\
`bp`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,``"biplot"``,dims``=``J``,vector_scale``=``q``)`\
`active`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``bp``$``points``, ``role``==``"Active rows"``)`\
`vr`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``bp``$``points``, ``role``==``"Variable"``)`\
`active`` ``<-`` ``active``[`[`match`](https://rdrr.io/r/base/match.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``f``$``scores``)``,``active``$``id``)``,``]`\
`vr`` ``<-`` ``vr``[`[`match`](https://rdrr.io/r/base/match.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``f``$``loadings``)``,``vr``$``id``)``,``]`\
`A`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``active``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``,``"y"``,``"z"``)``]``)`\
`B`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``vr``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``,``"y"``,``"z"``)``]``)`\
`expected`` ``<-`` ``f``$``scores``[``,``J``,drop``=``FALSE``]`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``f``$``loadings``[``,``J``,drop``=``FALSE``]``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``A``)``)``,`[`all`](https://rdrr.io/r/base/all.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``B``)``)``,`\
`          `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``A`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``B``)``/``q``-``expected``)``)``<``1e-8``)`

The unusual index set in this example is intentional. It verifies that
the graphic does not silently substitute consecutive axes or reorder
them according to variance. The recorded axis labels must follow the
requested index order. When a researcher changes the order of axes, the
camera may produce a different visual arrangement even when the selected
set of axes remains the same. The distance calculation is invariant to a
permutation of those columns, whereas the interpretation of a horizontal
or vertical coordinate changes. Inspect both the coordinate table and
the labels. A plot with correct numeric coordinates and incorrect axis
labels is a scientific reporting error, even if the underlying estimator
is correct.

### A distance-loss audit for the displayed subspace

A simple diagnostic measures the information lost when a
four-dimensional standardized score geometry is displayed on three axes.
For each pair of observations calculate the full squared distance and
the displayed squared distance. The difference equals the sum of squared
differences on the omitted axes. Because this identity is exact for
orthonormal scores, it provides a valuable test of a graphical data
preparation function. It also supports a practical scientific question:
which pairs are most affected by the omission? A global fraction of
variance explained summarizes all observations, but it does not
guarantee that every important pair is faithfully represented. A pair
differing almost entirely along an omitted weak component could be
indistinguishable in the displayed subspace despite a very high global
variance fraction.

\
`S`` ``<-`` ``f``$``scores`\
`full`` ``<-`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``S``)``)``^``2`\
`shown`` ``<-`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``S``[``,``1``:``3``,drop``=``FALSE``]``)``)``^``2`\
`omitted`` ``<-`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``S``[``,``4``,drop``=``FALSE``]``)``)``^``2`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``full``-``shown``-``omitted``)``)``<``1e-8``)`\
`ratio`` ``<-`` `[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(``full``>``0``,``shown``/``full``,``NA_real_``)`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``ratio``)`

The ratio is undefined for identical observations in the full coordinate
space; replacing that undefined quantity with zero would incorrectly
suggest complete loss of information. Preserve missing values and report
their meaning. The diagnostic can be stratified by pairs within the same
treatment and pairs from different treatments, using metadata joined by
observation IDs. Such a comparison remains descriptive. The number of
pairs is not the number of independent experimental units: each
observation participates in several pairs. Do not calculate a
conventional independent-sample test of the pair ratios without
accounting for this dependence. The primary objective is to determine
whether the plotted subspace represents the contrasts the figure
purports to communicate.

A subtle issue arises for a mean-level fit with supplementary
observations. The variance percentages in the axis labels describe the
active treatment profiles. The supplementary observations can have a
larger spread than those profiles, because they were not used to fit the
geometry. It would be incorrect to compute the percentage of total
observation variability from the active eigenvalues. If the investigator
wants to quantify how the mean fit represents supplementary plots,
compute reconstruction error or distance retention on the separately
projected observations. Explain that their variance is measured relative
to a geometry fitted on means, not the fraction of inertia in the fitted
profiles. The same distinction applies to supplementary variables, which
are correlated with scores but do not contribute to the fitted
eigenvectors.

### Compare nonconsecutive and reordered axes without refitting

A graphical view may legitimately use the indices 3, 1 and 2 for a
presentation when the scientist wants a particular weak direction on the
horizontal axis. In that case, reorder the stored coordinate columns and
labels together. The selected subspace is the same as for 1, 2 and 3;
distances and reconstruction are invariant to a common permutation. This
is a useful diagnostic for verifying interactive controls. It tests not
merely whether a plot is created but whether an axis selection changes
the correct data fields. The following local recipe compares the
coordinate tables rather than raster screenshots, whose pixel appearance
can differ because of the camera and layout.

\
`a1`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``1L``,``2L``,``3L``)``)`\
`a2`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``3L``,``1L``,``2L``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(``a1``$``points``$``id``,``a2``$``points``$``id``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``a1``$``points``$``z``,``a2``$``points``$``x``)``)``,`\
`          `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``a1``$``points``$``x``,``a2``$``points``$``y``)``)``,`\
`          `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``a1``$``points``$``y``,``a2``$``points``$``z``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(``a1``$``axis_labels``[`[`c`](https://rdrr.io/r/base/c.html)`(``3``,``1``,``2``)``]``,``a2``$``axis_labels``)``)`

When a prepared coordinate object is passed to
[`pca_plot_3d()`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md),
it should not accept new geometry arguments through the renderer.
Prepare a new object when changing indices, profile or variable metric.
This separation supports reproducibility by preventing a plot from
retaining an ambiguous mixture of old and new settings. The scientist
may still adjust opacity, labels, visual style or camera aspect. Those
decisions do not change the prepared point table. If a user expects a
plot to recompute PCA when changing a graphical setting, the
documentation should explain that the statistical fit and graphical
preparation are deliberately distinct operations.

### Experimental trajectories as a separate estimand

A repeated-measures experiment introduces two different notions of
similarity: similarity among units at a given observed time and
similarity of the paths followed by those units. A static score plot
that ignores time may show several measurements from the same unit as
separate points. This is a legitimate description of total observed
variation, but it does not represent independent sampling. A trajectory
connects the measurements belonging to a single unit in temporal order.
The position and displacement are expressed in the common fitted
coordinate system. Fitting a separate PCA for each time and connecting
the resulting coordinates would be misleading unless the geometries were
explicitly brought into a comparable reference system. Signs, scale,
rotation and the covariance structure can differ among independent fits.

For a real longitudinal agronomy trial, first identify the unit
receiving the treatment, the times of observation and the response
measurements. A plant measured at five dates contributes five
observations but one experimental unit for a treatment applied to that
plant. The trajectory should respect the unit key. If a plot receives a
treatment and several plants within it are repeatedly measured, the
design may have further hierarchical levels. The simple trajectory
display does not resolve the inferential consequences of that hierarchy.
A plot is useful for exploring observed dynamics, and appropriate mixed
models or design-aware resampling are required for inferential claims.

The segment table should be checked for endpoint identities, time
ordering and consistency of coordinates. If a time point is missing, a
line joining two observed occasions does not imply an observation at the
intermediate occasion. A trajectory plot may still be informative when
the visits are irregular, provided the caption describes the observed
times and the reader can distinguish gaps. Do not describe the length of
a trajectory as a rate of change unless the time interval is
incorporated. If time is the target, consider complementary panels of PC
scores versus time with unit-specific paths and an explicit model for
uncertainty. The three-dimensional geometry alone cannot estimate a
temporal trend.

### Interpret the display’s boundaries

A high-quality three-dimensional supplement can make exploratory
relationships easier to inspect, but the scientific conclusion should
survive an alternative presentation. For a manuscript that argues two
treatments differ in multivariate profile, show the relevant descriptive
contrasts in equal-unit static panels and provide the experimental
analysis used for inference. For a manuscript that argues a trait is
associated with a direction, show the signed correlation loading or
relevant contribution with appropriate uncertainty, rather than relying
only on the direction of a scaled biplot ray. For a manuscript that
argues a cluster is stable, show the resampling support and stability
estimates, not merely compact colored clouds. Each claim has an
appropriate numerical evidence object independent of the perspective
rendering.

For the specific teaching scores in this chapter, the independent data
and interactive HTML support three different checks: the existence of
informative axes, the projection of observations into a common subspace
and the difference between camera aspect settings. They do not assess
how every browser handles the native R widget, how Shiny reacts to
complex input, or how often a three-dimensional solution is stable under
resampling. Those are distinct validation tasks. Keeping the scope
explicit makes the tutorial useful to a reviewer who wants to reproduce
the mathematics without assuming that a static figure certifies an
entire software stack.

**Further reading.** The distinction between scores, loadings and the
reconstruction product follows the classical PCA geometry described by
Jolliffe and Cadima (2016). The original biplot interpretation is
discussed by Gabriel (1971). The latter is particularly relevant when a
graphical convention redistributes singular values between row and
column coordinates. The convention in the present package is the
explicitly recorded score and scaled-eigenvector product, not an
assertion that all biplot implementations use identical coordinates.

### Optional exercise: a precise coordinate export for a collaborator

When a collaborator does not use R, export the prepared point and
segment tables as well as the static figures. The axis labels, chosen
indices, point roles and geometry identifier should accompany the
coordinate files. A CSV alone does not communicate whether a row is an
observation, a treatment profile or a scaled variable vector. Likewise,
the first three numeric columns of a cluster input are not necessarily
the first three PCs. Preserve the semantic fields as well as the numeric
values. A collaborator can use another renderer to reproduce the graphic
without recreating the fit. If the independent renderer requires
different naming conventions, document the mapping instead of replacing
the original identifiers. The following recipe saves the explicitly
keyed data to a fresh temporary directory. For an actual collaboration,
use an approved persistent destination and review the content before
distribution.

\
`folder`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"pcalab_coordinates_"``)``; `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``folder``)`\
[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``bp``$``points``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``folder``,``"points.csv"``)``,row.names``=``FALSE``)`\
`if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``bp``$``segments``)``)`\
`  `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``bp``$``segments``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``folder``,``"segments.csv"``)``,row.names``=``FALSE``)`\
[`writeLines`](https://rdrr.io/r/base/writeLines.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``bp``$``geometry``,``bp``$``axis_labels``,``bp``$``notes``)``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``folder``,``"geometry.txt"``)``)`

For scientific review, include an additional manifest recording the
source fit and preprocessing. A successful import into another plotting
library is not a validation of the PCA engine, but it helps verify that
the figure is independent of one particular graphics device. If the
collaborator changes the ray multiplier, the reconstructed projection
should still be invariant after dividing by the new multiplier. If they
change the visible subset, disclose the selection without describing it
as a refit. These small checks strengthen the reproducibility of a
three-dimensional figure without creating unnecessary duplication of
statistical software.

## Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v08-tours-publication-reporting` and the
integrated tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

## References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Gabriel, K. R. (1971). The biplot graphic display of matrices with
application to principal component analysis. *Biometrika*, 58(3),
453–467. [DOI](https://doi.org/10.1093/biomet/58.3.453).
