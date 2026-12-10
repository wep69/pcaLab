# Frozen projections, centroids and comparable levels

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

![Frozen projections and centroids: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_17.svg)

Frozen projections and centroids: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A useful experimental figure can display observations as supplementary
points in a space fitted to treatment means. Project the raw responses
using exactly the training transformation, center, scale and loadings.
Re-estimating those quantities from the supplementary rows would produce
another coordinate system. A centroid in score space equals the
projected raw arithmetic mean only under the appropriate affine
transformation.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on frozen projections, centroids and
comparable levels; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Frozen projections and common-observation comparisons (03E)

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

### A small verification: Frozen linear projections

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`X`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``iris``[``,``1``:``4``]``)``; ``p`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X``,scale.``=``TRUE``)`\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``X``[``1``:``3``,``]``,center``=``p``$``center``,scale``=``p``$``scale``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``z`[`%*%`](https://rdrr.io/r/base/matmult.html)`p``$``rotation``)``,`[`unname`](https://rdrr.io/r/base/unname.html)`(``p``$``x``[``1``:``3``,``]``)``)``)``)`

### Applied agronomy exercise

Fit both individual and means PCA, project the original replications
into the means space, and compare projected centroids with active mean
coordinates. Repeat with a permitted nonlinear transformation; explain
why averaging and transformation do not commute. Check that the original
eigenvalues have not changed.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Compare fits on common observation identifiers and compatible
geometries. Do not align rows by their positions after sorting.
Separately fitted components need not have the same directions.
Supplementary points contribute no variance to the active PCA.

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

#### `pca_project_replicates()`

Project original observations into a fitted mean-profile PCA.

\
[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(``fit``, ncomp ``=`` ``fit``$``ncomp``)`

- **fit:** Experimental PCA at means, weighted_means or adjusted_means
  level.

- **ncomp:** Number of retained components to project.

**Returns:** A list with supplementary scores, active profiles, source
membership, weighted projected score centroids (unadjusted fits only),
and geometry metadata.

The preprocessing and axes are frozen. Raw repetitions are not adjusted
residuals. For nonlinear transformations the average of projected scores
need not equal the projection of the original-scale mean. No inference.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(`[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``)``)``$``observations``)`\
`w`` ``<-`` ``stats``::`[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``iris``)``)``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``)`\
[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(`[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"weighted_means"``,`\
`weights ``=`` ``w``)``, ncomp ``=`` ``1``)``$``score_centroids`\
[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(`[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``,`\
`transform ``=`` ``"log1p"``)``)``$``score_centroids`

#### `pca_project_centroids()`

Project treatment centroids into an individual-observation PCA.

\
[`pca_project_centroids`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)`(``fit``, weights ``=`` ``NULL``,`\
`  unit_policy ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"error"``, ``"equal_units"``, ``"equal_rows"``)``, ncomp ``=`` ``fit``$``ncomp``)`

- **fit:** Experimental PCA at individual level.

- **weights:** Optional within-cell weights; see pca_aggregate.

- **unit_policy:** Handling of repeated rows within unit and cell; see
  pca_aggregate.

- **ncomp:** Number of retained components to project.

**Returns:** Active observation scores, supplementary profile scores and
weighted score centroids, membership and geometry metadata.

Means are formed on the original response scale. Score centroids are
computed separately with the same effective weights. They coincide with
projected means only for affine preprocessing (up to rounding).

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
[`pca_project_centroids`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)`(`[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)``)``$``profiles`\
`w`` ``<-`` ``stats``::`[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``iris``)``)``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``)`\
[`pca_project_centroids`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)`(`[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)``, weights ``=`` ``w``)``$``profiles`\
[`pca_project_centroids`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)`(`[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, transform ``=`` ``"sqrt"``)``,`\
`ncomp ``=`` ``1``)``$``score_centroids`

#### `pca_compare_levels()`

Compare experimental PCA levels on common source observations.

\
[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(``fits``, ncomp ``=`` ``NULL``, tol ``=`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``.Machine``$``double.eps``)``)`

- **fits:** Named list of at least two classical experimental PCA fits.

- **ncomp:** Common number of retained components (default: minimum
  retained).

- **tol:** Relative singular-value tolerance for score rank checks.

**Returns:** Fit summaries, pairwise principal angles in degrees, mean
squared canonical cosine (subspace overlap), and absolute
score-correlation matrices.

Fits must share identical original data and design contracts. All
original observations are projected into each frozen geometry, then
scores are centered for comparison. Different preprocessing is allowed:
comparison concerns induced score subspaces on these rows, not raw
loading directions. The overlap is sign- and rotation-invariant within
the selected spaces; a near-tied truncation boundary is flagged as
potentially unstable. Fit-specific explained variance has different
denominators and is not a performance ranking. This is descriptive, not
a hypothesis test or out-of-sample validation.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp ``=`` ``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``, ncomp ``=`` ``2``)`\
[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual ``=`` ``i``, means ``=`` ``m``)``)``$``pairs`\
`w`` ``<-`` ``stats``::`[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``iris``)``)``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``)`\
`b`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"weighted_means"``, weights ``=`` ``w``, ncomp ``=`` ``2``)`\
[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``means ``=`` ``m``, weighted ``=`` ``b``)``, ncomp ``=`` ``1``)``$``angles`\
[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``raw ``=`` ``i``, transformed ``=`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``,`\
`transform ``=`` ``"log1p"``, ncomp ``=`` ``2``)``)``)``$``score_correlations`

#### `pca_supplementary()`

Project supplementary observations or variables without refitting PCA

\
[`pca_supplementary`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md)`(``fit``, observations ``=`` ``NULL``, variables ``=`` ``NULL``)`

- **fit:** A linear pca_fit object.

- **observations:** Optional new observations with original variables.

- **variables:** Optional matrix of supplementary variables measured on
  the original observations.

**Returns:** Supplementary scores and/or correlations.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``2``)`\
`sup`` ``<-`` `[`pca_supplementary`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md)`(``fit``,`\
`        observations ``=`` ``iris``[``1``:``3``, ``1``:``4``]``,`\
`        variables ``=`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``ratio ``=`` ``iris``$``Petal.Length`` ``/`` ``iris``$``Petal.Width``)``)`\
`sup``$``observation_scores`\
`sup``$``variable_correlations`

#### `pca_group()`

PCA itself remains unsupervised; group labels are used only after
fitting.

\
[`pca_group`](https://wep69.github.io/pcaLab/reference/pca_group.md)`(`\
`  ``fit``,`\
`  ``group``,`\
`  dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`  region ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"mean_chisq"``, ``"data_chisq"``, ``"bootstrap"``, ``"circle_chisq"``, ``"none"``)``,`\
`  level ``=`` ``0.95``,`\
`  nboot ``=`` ``999L``,`\
`  npoints ``=`` ``200L``,`\
`  seed ``=`` ``NULL`\
`)`

- **fit:** A pca_fit object.

- **group:** Group/treatment label with one value per fitted
  observation.

- **dims:** Two principal-component indices.

- **region:** “mean_chisq”, “data_chisq”, “bootstrap”, “circle_chisq”,
  or “none”.

- **level:** Confidence/content level.

- **nboot:** Bootstrap replicates for centroid regions.

- **npoints:** Number of points per region curve.

- **seed:** Optional seed.

**Returns:** Group centroids, sizes, and region coordinates.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`grp`` ``<-`` `[`pca_group`](https://wep69.github.io/pcaLab/reference/pca_group.md)`(``fit``, ``iris``$``Species``, region ``=`` ``"data_chisq"``)`\
`grp``$``centroids`\
[`head`](https://rdrr.io/r/utils/head.html)`(``grp``$``regions``)`\
`# group labels remain supplementary to the unsupervised fit`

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

## Part I. Frozen geometry and the meaning of a supplementary observation

A useful agricultural ordination often needs to display objects that did
not participate in estimating its directions. For example, a breeder may
fit a PCA to treatment profiles and then want to visualize the
individual plots around those profiles. A researcher monitoring
development over time may fit the reference on baseline observations and
project subsequent measurements into the same axes. A nutrient study may
use active chemical measurements to define the geometry and examine a
supplementary yield variable afterward. These are not all the same task,
but they share a principle: the reference fit remains unchanged when
supplementary information is added. This chapter explains the
consequences of this principle for comparison, centroid interpretation,
nonlinear transformations and uncertainty.

Fitting a classical PCA defines a preprocessing operation and a set of
orthonormal directions. For an active reference matrix
$`X\in\mathbb R^{n\times p}`$, let $`\mu`$ be its vector of column means
and $`D_s`$ the diagonal scale matrix, with positive scales. For the
affine preprocessing considered first,
$`Z=(X-\mathbf 1\mu^\top)D_s^{-1}`$. Let $`V_k`$ be the $`p\times k`$
matrix of retained eigenvectors, with $`V_k^\top V_k=I_k`$. The active
score matrix is $`T=ZV_k`$. For a new row vector $`x^\top`$, the
supplementary score is

``` math
t^\top=(x^\top-\mu^\top)D_s^{-1}V_k.
```

All quantities on the right except the new response vector are obtained
from the original reference fit. The new point is not used to recompute
the mean, scale or eigenvectors. In particular, it does not change the
eigenvalues or the fraction of active variance explained. A
supplementary point may lie far outside the range of active scores; this
is not by itself an error, because the coordinate system is not refitted
to enclose it. It is a signal to examine whether the new observation is
within the scientific support of the reference and whether the retained
subspace describes it adequately.

The term prediction can be ambiguous here. A supplementary score is a
deterministic projection conditional on a fitted reference, not
necessarily a prediction of a future biological response. If all
response variables of a new observation are already known, its score is
computed from those measurements. Predicting an unmeasured yield from
nutrient scores would require a separate predictive model, trained and
evaluated with an appropriate sampling design. A good reconstruction or
a visually coherent projection does not validate such a model. Likewise,
projecting a new field measurement into a reference geometry does not
establish that its treatment effect has been estimated causally.

### Projection, reconstruction and discarded information

For a supplementary preprocessed row $`z^\top`$, the orthogonal
projector onto the retained variable subspace is $`P=V_kV_k^\top`$. Its
reconstruction in that subspace is $`z^\top P=t^\top V_k^\top`$. The
residual is $`e^\top=z^\top(I-P)`$. Because $`P`$ is symmetric and
idempotent, the reconstructed and residual vectors are orthogonal. Thus
$`\|z\|^2=\|t\|^2+\|e\|^2`$. The residual squared norm is often denoted
$`Q=\|e\|^2`$; it measures how much of this new row’s standardized
deviation from the reference center lies outside the retained subspace.
This is a descriptive diagnostic. A threshold derived for active
training observations may not have a validated reference distribution
for new dependent, transformed or heterogeneously sampled observations.
Do not automatically call a point anomalous merely because its Q is
large.

If $`x_a,x_b`$ are two observations processed by the same affine map,
their standardized difference is $`d=(x_a-x_b)D_s^{-1}`$. The squared
distance in the retained score space is $`\|dV_k\|^2`$, and the full
standardized squared distance equals $`\|dV_k\|^2+\|d(I-P)\|^2`$. The
retained score distance cannot exceed the full distance because the
discarded term is nonnegative. Equality holds exactly when the
difference lies in the retained subspace. This provides a quantitative
measure of how much separation a two-dimensional plot loses for specific
pairs. A large distance in the plot is real in the chosen metric, but a
small plotted distance need not mean the observations are similar across
all active variables. They may differ primarily in discarded directions.

Consider a simple three-variable standardized reference with retained
directions equal to the first two coordinate axes. Supplementary points
$`(1,2,0)`$ and $`(1,2,5)`$ have identical two-dimensional scores but a
full standardized distance of five. Their projected distance is zero,
and the entire difference lies along the third discarded direction. An
investigator who examines only PC1 and PC2 might label the points
identical. A reconstruction diagnostic or a table of original
standardized values would reveal the difference. This example is
intentionally simple; the same identity holds for arbitrary orthonormal
directions after rotation. The figure’s explained variance is a global
average over active observations and does not guarantee a high
representation quality for every supplementary pair.

### Why a frozen reference is essential for trajectories

A sequence of independent PCAs fitted at each sampling occasion can
describe the covariance structure of the observations at each date. It
cannot automatically provide a coordinate system for a trajectory. The
centering, scales and directions may all change between fits. PC1 at day
20 and PC1 at day 80 are labels for different maximizers, not a common
measurement unit. Even a sign alignment based on correlations does not
remove the effect of changed preprocessing or changes in the underlying
subspace. A line connecting those separately fitted scores can suggest
movement that is partly a result of changes in the coordinate system.

A frozen reference addresses a different question: how do later
measurements appear relative to a specified baseline geometry? Fit the
PCA on baseline observations only, preserve preprocessing and
directions, and project subsequent observations. Link repeated points by
the true plot identifiers and sort by the recorded time. The resulting
trajectory describes movement in a stable reference coordinate system.
It does not make repeated observations independent. If a later
developmental stage introduces a new direction of variability not
represented by the baseline, the reconstruction residual may increase.
This is useful evidence of a limitation of the baseline representation,
not a reason to silently refit the axes and still call the result a
frozen trajectory. A complementary analysis can estimate a new geometry
for later stages, with its own stated estimand and comparison procedure.

## Part II. Means, score centroids and transformation order

### The affine centroid identity

Let a treatment cell contain original response rows $`x_i^\top`$ with
nonnegative normalized weights $`a_i`$ summing to one. Its weighted mean
is $`m^\top=\sum_i a_i x_i^\top`$. Let the frozen score map be
$`F(x)=(x-\mu)^\top D_s^{-1}V_k`$ in a consistent row-vector notation.
The weighted mean of supplementary scores is

``` math
\sum_i a_i F(x_i)=\left(\sum_i a_ix_i-\mu\right)^\top D_s^{-1}V_k=F(m).
```

The centering term commutes with averaging because the weights sum to
one. Scaling and projection are linear. The identity holds for ordinary
means, positive normalized within-cell weights and equal-unit effective
weights, provided that the same weights define both the original-scale
mean and the score centroid. It is independent of the number of retained
components and does not require the mean to be an active row. It also
holds for any common affine preprocessing, not only unit-variance
scaling. This is an algebraic consistency check for supplementary
projection routines.

For a mean-based PCA, the active rows are the observed treatment/time
profiles. Project their contributing source observations into the frozen
profile geometry. The weighted score centroid of those projected
observations coincides with the active profile score under affine
preprocessing. For an individual-observation PCA, project the
original-scale observed profile into the frozen individual geometry. It
coincides with the effective-weight centroid of the relevant active
observation scores under the same condition. The two operations are
useful complements, but the individual and mean references generally use
different preprocessing and directions. Their centroid coordinates
should not be subtracted from each other as though they were in one
coordinate system. Instead, inspect each reference separately or compare
common-observation score subspaces as described below.

An adjusted mean is different. A model-adjusted profile $`\widehat m_g`$
represents a prediction over a declared reference grid. The ordinary
observed mean $`m_g`$ represents the actual observed mixture of nuisance
conditions. Even if preprocessing is affine, the weighted centroid of
projected raw observations corresponds to the observed mean under those
weights, not necessarily the adjusted profile. The difference
$`F(m_g)-F(\widehat m_g)`$ represents a projection of their difference
in the common reference, which can be meaningful descriptively. It is
not an error of the projection routine. In the adjusted level,
[`pca_project_replicates()`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)
intentionally does not return the unadjusted score-centroid identity as
though it were an adjusted centroid. Raw projected repetitions are not
model-adjusted residuals.

### Nonlinear transformations and the Jensen gap

When preprocessing applies a coordinatewise nonlinear function $`g`$
before centering and scaling, the score map is
$`F_g(x)=(g(x)-\mu_g)^\top D_g^{-1}V_k`$. The score centroid and
projected original-scale mean differ by

``` math
\sum_i a_iF_g(x_i)-F_g(m)=\left(\sum_i a_i g(x_i)-g(m)\right)^\top D_g^{-1}V_k.
```

This expression identifies the source of the discrepancy. The centering
cancels exactly, and the bracket is a vector of transformation-order
differences. For a concave increasing function such as the square root
on nonnegative inputs or `log1p` on its valid domain, each coordinate of
the weighted transformed mean is no greater than the transform of the
weighted original mean. This does not determine the signs of the score
differences because the component directions can contain positive and
negative coefficients. It also does not determine their magnitude
without considering scales and loadings.

Take one response with two values 1 and 9. The arithmetic mean is 5, so
the `log1p` transformed mean is $`\log 6\approx1.79176`$. The mean of
transformed values is $`(\log2+\log10)/2\approx1.49787`$. The difference
is approximately -0.29389 before scaling and projection. With a positive
unit loading and scale one, the corresponding score gap has the same
sign; with a negative loading, the sign reverses. In a multivariate
system contributions from different variables combine, and a large
scalar gap can be attenuated in the displayed subspace if it aligns
mainly with discarded directions. A nonzero discrepancy is therefore
expected in general, and its absence for one displayed component would
not prove that the transformation commutes with averaging in every
variable.

The practical decision concerns the scientific estimand. If a treatment
profile is meant to represent the original-scale arithmetic average,
form that average and then apply the declared transformation, as the
current experimental interface does. If the target is a geometric mean,
or an average on a scientifically justified transformed scale, construct
that target explicitly using an appropriate model or preprocessing
pipeline. Do not silently change the aggregation order merely to force
projected centroids to coincide. The current implementation preserves
both quantities for the ordinary and weighted observed levels so that
the distinction can be examined. The scientific report should state the
order of aggregation and transformation and distinguish the two centroid
definitions where they differ.

## Part III. Comparing fits in a common observation space

The loading spaces of two PCA fits describe directions in their
respective processed variable metrics. If the fits use the same variable
set but different scales, a direct comparison of loading vectors can be
difficult to interpret. The
[`pca_compare_levels()`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)
contract takes a different approach: it requires identical original data
and design contracts, projects the same original observations into each
frozen geometry, centers the resulting score matrices and compares their
column spaces on the common observation rows. This is an
observation-space comparison of induced score subspaces, not a claim
that the raw loading directions are identical or that the two fits have
equal prediction quality.

Let $`T_A,T_B\in\mathbb R^{n\times k}`$ be the centered score matrices
for the same original observation IDs and a common retained dimension.
If both have full column rank $`k`$, find orthonormal bases $`Q_A,Q_B`$
for their column spaces, for example by QR or SVD. Compute the singular
values $`\sigma_j`$ of $`Q_A^\top Q_B`$. Since both bases have
orthonormal columns, the singular values lie between zero and one up to
numerical precision. The principal angles are
$`\theta_j=\arccos(\sigma_j)`$. Small angles indicate that the
corresponding directions in observation space are close. An overlap
summary is the mean squared canonical cosine $`k^{-1}\sum_j\sigma_j^2`$.
It equals one if the spaces coincide and zero if they are mutually
orthogonal, when the dimensions and ambient space permit that
configuration.

These quantities do not depend on the sign convention of individual axes
or on orthogonal rotations inside the retained subspaces. To verify
this, replace $`Q_A`$ by $`Q_A R_A`$ and $`Q_B`$ by $`Q_B R_B`$ for
orthogonal $`k\times k`$ matrices. The cross-product becomes
$`R_A^\top(Q_A^\top Q_B)R_B`$, whose singular values are unchanged. More
generally, full-rank changes of basis within the same score column
spaces also leave the principal angles unchanged after
orthonormalization. This makes principal angles useful when components
are close in eigenvalue and axis alignment is unstable. Absolute score
correlations are also useful for a component-by-component description,
but they depend on the chosen bases and can look different when the same
subspace is rotated. Use both types of information for their respective
purposes rather than assume that a single axis correlation measures all
geometric similarity.

A related projector identity helps interpret overlap. If
$`P_A=Q_AQ_A^\top`$ and $`P_B=Q_BQ_B^\top`$, then
$`\operatorname{tr}(P_AP_B)=\|Q_A^\top Q_B\|_F^2=\sum_j\sigma_j^2`$.
Since $`\|P_A\|_F^2=\|P_B\|_F^2=k`$, the squared Frobenius distance
between projectors is $`2k-2\sum_j\sigma_j^2`$. For equal retained
dimensions, the mean squared canonical cosine is therefore directly
related to the normalized projector distance. The largest principal
angle can reveal a poorly represented direction even if average overlap
is high. Reporting both is preferable to a single summary. If either
score matrix is rank deficient at the requested dimension, the
corresponding full-dimension comparison is not identified; the
implementation checks numerical rank and a tolerance before
interpretation.

This comparison requires that all rows correspond to the same source
observations. If one fit comes from G02 and another from its incomplete
subset G03, their source contracts differ. It is not valid to pass them
directly to a function that requires identical original data and design.
An external comparison might project a declared common set of rows into
independently fitted references, provided the response columns and units
are compatible, but the target and source relations must be documented.
The package’s strict contract prevents a silent match based on row
positions or incompatible datasets. It also flags near ties at the
retained boundary because stability of the subspace can itself be
questionable when an omitted eigenvalue is close to the last retained
one.

## Part IV. Three contrasting cases with independent numerical references

The following examples use synthetic R01 teaching datasets. All computed
values and new SVGs are independent NumPy/SciPy reference calculations;
the R examples are local recipes and were not executed. Independent
eigenvector signs use a deterministic convention and may differ from the
R fit. Compare invariant quantities or aligned coordinates, not raw
signs.

### Case A. Replicates projected into an observed means reference

G02 contains 30 rows, five treatment profiles and four generic unitless
responses. Compute the arithmetic treatment means, fit standardized
classical PCA to those five profiles and retain two components. Freeze
the profile means, scales and loadings. Project all 30 source rows into
this geometry without changing the reference. The independent
calculation gives a maximum absolute coordinate difference of
approximately $`6.66\times10^{-16}`$ between the active treatment
profiles and the corresponding ordinary projected score centroids. This
is rounding-scale error, consistent with the affine identity. The result
concerns these definitions and this data, not a general test of all
projection methods or preprocessing options in R.

![Replicates projected into the mean reference. G02: hollow points are
supplementary original plots; filled points are active means.
Independent Python reference, not an executed pcaLab
result.](figuresR05/v17_01.svg)

Replicates projected into the mean reference. G02: hollow points are
supplementary original plots; filled points are active means.
Independent Python reference, not an executed pcaLab result.

The filled points are the active profiles, whereas hollow points
represent supplementary source observations. The supplementary rows can
extend beyond the active profile cloud because the active geometry was
estimated from treatment averages rather than individual plot
deviations. Their dispersion is not added to the active explained
variance. A treatment with a tight observed profile centroid may still
contain substantial within-treatment variability. The displayed spread
is descriptive variation of projected observations, not a confidence
interval for the estimated mean. It can help identify how representative
a profile is of its contributing rows, but inference requires the
experimental design and an appropriate uncertainty model.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G02"``)``; ``cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,`\
`              metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,level``=``"means"``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(``f``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``profiles``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``a``$``observations``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``score_centroids``)`

Before comparing the projected centroids with active profiles, match the
returned rows using their group keys and inspect the score column names.
The group IDs are local to the same aggregation and should be
interpreted with the treatment labels and membership records. A useful
local regression check is to save the fit’s eigenvalues and active score
matrix before projection, call the projection function, and confirm that
the stored reference quantities are unchanged afterward. This is a test
of the frozen-geometry contract. It is also useful to reproduce the
matrix calculation independently from the recorded preprocessing and
loading matrices. Avoid accidentally applying the reference
transformation twice to rows that are already processed.

Now fit the same mean profiles after applying `log1p` preprocessing, and
project the original rows into that transformed reference. The
independently calculated maximum Euclidean gap between an active
profile’s two-component score and the centroid of its projected
transformed source rows is approximately 0.09363. The gap is not caused
by an eigenvector sign mismatch, because both points are in the same
frozen reference. The following table lists the signed component gaps
using the independent display convention.

|     |  PC1 gap |  PC2 gap |
|:----|---------:|---------:|
| T1  |  0.00716 | -0.09335 |
| T2  |  0.02883 | -0.03586 |
| T3  |  0.00533 | -0.00402 |
| T4  |  0.03121 | -0.05709 |
| T5  | -0.03017 | -0.00150 |

![Nonlinear transformation and centroid discrepancy. G02 log1p: lines
connect active transformed means to average projected transformed rows.
Independent Python reference, not an executed pcaLab
result.](figuresR05/v17_02.svg)

Nonlinear transformation and centroid discrepancy. G02 log1p: lines
connect active transformed means to average projected transformed rows.
Independent Python reference, not an executed pcaLab result.

A line joins each projected original-scale mean and the weighted mean of
projected transformed observations. Its length measures the discrepancy
in the displayed two-dimensional log-reference geometry. The magnitude
differs among treatments because their within-treatment distributions
and the loadings differ. Do not interpret it as a treatment-effect
standard error. It is a deterministic consequence of defining the mean
on the original scale and transforming afterward. If the question is
whether the original-scale mean is representative of the transformed row
distribution, the gap is informative. If the desired target is the mean
of log-transformed values, define that as a separate analysis rather
than silently change the profile definition.

### Case B. Centroids projected into an individual reference and comparison of levels

Fit standardized PCA directly to the 30 individual G02 rows. Its
reference center, scales and loading directions need not equal those of
the five-profile fit. Project the five original-scale observed treatment
means into this frozen individual geometry. The affine centroid identity
again holds to numerical precision in the independent calculation. The
resulting plot shows active rows and supplementary treatment centroids.
It differs from Case A because the axes were estimated from individual
variation, including within-treatment spread.

![Individual reference with supplementary centroids. G02: points are
active plots, crosses are projected original-scale means. Independent
Python reference, not an executed pcaLab result.](figuresR05/v17_03.svg)

Individual reference with supplementary centroids. G02: points are
active plots, crosses are projected original-scale means. Independent
Python reference, not an executed pcaLab result.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G02"``)``; ``cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``,observation_id``=``z``$``observation_id``,`\
`              metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``,``"weight"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,level``=``"individual"``,ncomp``=``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,level``=``"means"``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_project_centroids`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)`(``i``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``profiles``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``score_centroids``)`\
`c`` ``<-`` `[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``m``)``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``c``$``pairs``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``c``$``angles``)`

The independent observation-space comparison uses all 30 source rows
projected into each frozen geometry, then centers the two score matrices
and calculates their principal angles. The maximum angle is about 7.82
degrees and the mean squared canonical cosine is approximately 0.99073.
In this particular G02 case the two retained score subspaces are close,
despite their different explained-variance denominators and
preprocessing. This does not mean that the numerical score coordinates
are interchangeable or that mean PCA is a better estimator. The
comparison is in the space induced by the same original observations,
and is descriptive. Other datasets, imbalance, nonlinear transformations
or nearly tied truncation boundaries may produce substantially different
overlaps.

A meaningful sensitivity analysis can add the weighted-mean level using
the declared G02 illustrative weights, keeping the source contract
unchanged. Compare the two score spaces rather than choose the one with
a larger cumulative variance fraction. If an adjusted-mean level is
included using the fixed additive model, its raw supplementary rows
remain unadjusted source measurements. A gap between their observed
centroids and the adjusted active points is expected when the reference
grid differs from the observed block mixture. Do not compare G02 and G03
through
[`pca_compare_levels()`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)
directly, because the original source rows and design contracts differ.
Instead, compare levels within G03 on its own common source data. This
distinction prevents an apparently convenient comparison from being
based on mismatched observation identities.

### Case C. Later measurements projected into a baseline reference

G06 contains 12 plots observed on five occasions. Fit a standardized PCA
to the 12 day-zero rows only, using the four measured synthetic response
variables, and retain two directions. Freeze the baseline means, scales
and loadings. Project all observations, including 48 later supplementary
rows, into this reference. Link the five measurements within each plot
by their plot identifier. The resulting trajectories describe change
relative to the baseline coordinate system; they do not represent
independently fitted axes at each date. The independent projection
produces the following occasion means of the two scores and squared
residual norm. Signed scores depend on the chosen orientation of the
baseline directions.

| day |      PC1 |      PC2 |       Q |
|----:|---------:|---------:|--------:|
|   0 | -0.00000 | -0.00000 | 0.09742 |
|  20 | -0.15437 |  0.61038 | 0.19835 |
|  40 | -0.09720 |  1.84559 | 0.19114 |
|  60 | -0.09740 |  3.03604 | 0.36099 |
|  80 | -0.04799 |  3.93868 | 0.24382 |

![Frozen day-zero trajectory. G06: day-zero PCA; later observations
projected without refitting. Independent Python reference, not an
executed pcaLab result.](figuresR05/v17_04.svg)

Frozen day-zero trajectory. G06: day-zero PCA; later observations
projected without refitting. Independent Python reference, not an
executed pcaLab result.

![Reconstruction loss by occasion. G06: two-axis day-zero geometry;
individual plot losses shown. Independent Python reference, not an
executed pcaLab result.](figuresR05/v17_05.svg)

Reconstruction loss by occasion. G06: two-axis day-zero geometry;
individual plot losses shown. Independent Python reference, not an
executed pcaLab result.

The mean squared residual in the two-axis baseline geometry is about
0.09742 on day zero and 0.24382 on the final occasion. These are
descriptive summaries in the frozen standardized metric. The increase
does not establish statistically significant temporal drift or
deterioration in prediction accuracy. The active baseline observations
were used to choose the axes, so their reconstruction loss is an
in-sample quantity. Later observations may contain variation that was
not represented in the baseline, and their distribution may shift
because of biological development. A separate longitudinal model or a
held-out validation design would be needed for inferential conclusions.
A useful report shows both score trajectories and reconstruction
diagnostics rather than assuming that two coordinates represent all
developmental change.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G06"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``,``"height_cm"``,``"leaf_N_g_kg"``,``"leaf_P_g_kg"``)`\
`base`` ``<-`` ``z``[``z``$``day``==`[`min`](https://rdrr.io/r/base/Extremes.html)`(``z``$``day``)``,``]`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``base``[``cols``]``,observation_id``=``base``$``observation_id``,`\
`              metadata``=``base``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"plot"``,``"day"``)``]``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``d``,center``=``TRUE``,scale``=``TRUE``,ncomp``=``2``)`\
`s`` ``<-`` `[`pca_supplementary`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md)`(``f``,observations``=``z``[``cols``]``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``s``$``observation_scores``)``)`

For a complete plot-level trajectory, retain the source observation IDs
and the associated time and plot labels in an explicitly keyed table. Do
not join supplementary scores to the full metadata by an assumed order
if the function or preprocessing can change row membership. In the
current example the data are complete and the response order is
explicitly chosen. A field application may contain missing cells or
incompatible measurement units at later dates; those conditions require
a documented projection policy. Do not replace missing responses with
the baseline mean by default unless the analysis method and intended
uncertainty interpretation justify that completion. If baseline scaling
is scientifically inappropriate for later developmental stages, report
that limitation and present a complementary analysis rather than
redefine the frozen reference silently.

## Part V. Supplementary variables, group displays and uncertainty

A supplementary variable is measured on the active observations but is
not used to estimate the PCA axes. Its sample correlation with a score
direction describes association with the fitted component. In
standardized linear PCA with positive eigenvalue $`\lambda_h`$, the
correlation of an active variable $`j`$ with its own component is
$`\sqrt{\lambda_h}v_{jh}`$ under the usual sample covariance convention.
A supplementary variable does not have an eigenvector coefficient in the
active loading matrix; its correlation with the score is calculated
directly. It is therefore inappropriate to interpret its squared
correlation as the same normalized contribution to an active component
as the active loading coefficient squared. The active contributions sum
to 100% over active variables, not over active and supplementary
variables combined.

Grouping labels are similarly supplementary to an ordinary unsupervised
PCA. They allow score plots and centroids to be summarized by treatment,
cultivar or sampling condition after the fit.
[`pca_group()`](https://wep69.github.io/pcaLab/reference/pca_group.md)
offers several descriptive or inferentially motivated region types, with
assumptions that must be reviewed. A data region describes dispersion of
observations; a mean region aims to represent uncertainty of a centroid
under its assumptions; a bootstrap region depends on the resampling
design. These are not interchangeable. In particular, a row bootstrap of
a group with repeated measures or whole-plot dependence may not reflect
the experimental unit. The design-aware resampling interface is the more
relevant starting point when such structure is declared, and its
calibration must still be assessed. Do not label an arbitrary plotted
ellipse a 95% treatment confidence region unless the exact construction
and assumptions support that claim.

A frozen projection is conditional on estimated reference parameters. If
the goal is to quantify uncertainty of a future score including
uncertainty in those parameters, resampling only the future observation
or projecting it repeatedly into the unchanged fit does not capture
reference-estimation variability. A suitable procedure would resample
the original training units, refit preprocessing and PCA, align
reference subspaces and project the supplementary observation in each
valid replicate. Near-tied eigenvalues can make individual-axis scores
unstable even when the retained subspace is stable. The appropriate
target may be a subspace-invariant quantity such as distance or
reconstruction rather than an interval for a signed axis. The later
bootstrap chapters discuss alignment and eligibility; this chapter
establishes the distinction between conditional projection and
unconditional uncertainty.

## Part VI. Five solved exercises

**Exercise 1.** Let a frozen affine score map use any centering vector
and scale matrix. Show that the equally weighted projected centroid of
three observations equals the score of their arithmetic mean.

**Solution.** The score of each row is its centered and scaled vector
multiplied by the retained loading matrix. Summing three scores and
dividing by three gives the average of the rows minus the same reference
center, followed by the common scale and loading operations. The
centering vector appears three times and its normalized sum is itself.
Thus the operations commute with averaging. The result requires the same
map and normalized weights. It does not hold when each row is projected
into a separately fitted reference. The identity is a useful local test
of the ordinary or weighted observed-profile projection routines.

**Exercise 2.** Two standardized supplementary observations differ only
in a discarded direction by five units. What is their two-dimensional
score distance and what is their full standardized distance?

**Solution.** If the difference is orthogonal to the retained subspace,
the projected difference is zero, so the score distance is zero. The
full standardized distance is five. The discarded squared distance is 25
and the retained squared distance is zero. Therefore an identical
position in a two-dimensional score plot does not imply identical
multivariate responses. Check residual information and the original
variables, particularly if the scientific comparison depends on a trait
poorly represented by the retained axes.

**Exercise 3.** A profile is the original-scale mean of values 1 and 9
and the reference uses `log1p`. Calculate the transformed mean and mean
of transformed values, and explain the sign of the difference before
projection.

**Solution.** The original mean is 5 and its transform is
$`\log6\approx1.79176`$. The mean of transforms is approximately
1.49787, giving a difference (mean of transformed values minus
transformation of the mean) of approximately -0.29389. The logarithm is
concave on its domain, so the weighted average of logs does not exceed
the log of the weighted average. After centering, scaling and
multivariate projection, the gap can have either sign on a component
because the loadings combine several coordinates. Do not force the
projected centroid to equal the active transformed mean by silently
changing the aggregation definition.

**Exercise 4.** Two centered score spaces have canonical cosines 1 and
0.8. Calculate the principal angles and mean squared canonical cosine.
What does the comparison tell you?

**Solution.** The first angle is zero and the second is
$`\arccos(0.8)\approx36.87^\circ`$. The average squared cosine is
$`(1^2+0.8^2)/2=0.82`$. One direction is shared exactly, while the other
differs substantially. This describes the relationship of two retained
score subspaces on the same observations. It does not establish that one
fit predicts better or that its scientific estimand is preferable. A
rotation of axes inside either space does not change the principal
angles. Report both the largest angle and overlap rather than interpret
a single pairwise axis correlation as the entire comparison.

**Exercise 5.** A monitoring study fits a separate PCA at each date,
then connects the score of a plot across dates. What is the main
interpretive problem and how can the analysis be repaired?

**Solution.** Independently fitted references can have different
centers, scales, directions and sign conventions. Their scores are not
coordinates in one fixed metric. The line can reflect both biological
change and a change in coordinate system. Fit a reference to a declared
baseline or training population, freeze its preprocessing and
directions, and project every later measurement into that reference.
Join scores by plot and time identifiers, retain dependence information,
and report reconstruction diagnostics for later observations. A separate
sequence of date-specific PCAs can still be useful for studying changing
covariance, but it must be labeled as a different analysis with an
appropriate subspace comparison rather than presented as a single frozen
trajectory.

## Part VII. A concise protocol for scientific reporting

Identify which rows and variables are active, which are supplementary,
the reference fitting population and the preprocessing parameters.
Report whether profile means were observed, weighted or adjusted, and
preserve their membership and effective weights. State that projecting
new observations does not change the active eigenvalues. For trajectory
plots, connect only measurements from the same unit and use one declared
reference; report residual diagnostics. For comparisons between separate
levels, use common source observations and an invariant score-subspace
comparison, noting the different estimands and variance denominators.
Distinguish group dispersion, centroid uncertainty and projection
residuals. Finally, make clear whether any inferential procedure has
been validated, or whether the figures are descriptive and conditional
on the reference fit.

## Part VIII. Additional diagnostics for transferring a reference

### Reference support in the original variable space

When new observations are projected into a baseline geometry, compare
their original measurements and transformed standardized coordinates
with the active reference range. A new point may have a large score
because it lies far along a well-represented reference direction, or a
large reconstruction residual because it differs in a discarded
direction. These are different mechanisms. In the first case its
position may be an extrapolation along an observed pattern; in the
second case the pattern itself is poorly represented by the retained
reference. A combination of score distance and residual distance is more
informative than either one alone. Neither diagnostic identifies whether
the observation is erroneous or biologically unusual without further
investigation. In a longitudinal study the expected developmental trend
may move measurements outside the original range, so a large distance is
not automatically an anomaly.

For classical active PCA with positive eigenvalues, a scaled
score-distance summary can be defined as
$`\sum_{h=1}^k t_h^2/\lambda_h`$. This quantity contrasts large scores
relative to the variation along each active axis. The unscaled squared
score norm instead measures distance in the retained standardized
variable geometry. These metrics can order points differently when
eigenvalues differ strongly. A cutoff derived from a particular training
distribution requires its own assumptions, and the use of baseline
estimates for new observations changes the sampling problem. In G06,
later observations are measurements of the same plots used at day zero.
They are not independent validation units. A claim about generalization
to new plots would require withholding entire plots or using an external
experimental population. A time-forward comparison on the same plots
answers a different conditional question about temporal transfer.

### A reproducible distinction between display alignment and scientific alignment

For a single frozen reference, choose a deterministic sign convention
for presentation if desired, for example orienting each direction so
that its largest absolute loading is positive. Apply the same sign to
all scores and loadings belonging to that reference. If the displayed
axes are rotated to make a plot easier to read, the score and loading
transformations must remain compatible, and the new axes should not be
labeled as the original eigenvectors with their original individual
eigenvalues unless that interpretation remains valid. Within a repeated
or nearly tied eigenspace, multiple bases may span the same plane. An
orthogonal rotation preserves distances in the plane but redistributes
coordinates among axes. Component-specific contributions and
correlations may therefore change even though the retained projection is
unchanged. For comparisons of geometries report the invariant subspace
quantities, and for component-specific interpretation acknowledge the
basis convention and stability.

### A transfer check for revised measurement protocols

Suppose a laboratory changes its analytical method during a monitoring
program. The column names and units remain the same, but the calibration
may differ. A frozen PCA will project the new numbers without knowing
about the method change. The apparent trajectory may partly reflect the
calibration difference. Before transfer, establish whether measurements
are comparable using calibration records or a bridge sample measured by
both methods. If a conversion is justified, document it and its
uncertainty, and retain the original values. The reference definition
includes the measurement protocol as well as centering and scaling. A
data contract can verify column names and identifiers, but only the
scientific provenance establishes that a variable measured at a later
date represents the same quantity. This is why reference transfer should
be treated as a documented analytical operation rather than a convenient
plotting command.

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
