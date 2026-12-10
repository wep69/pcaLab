# Explorer and interactive agronomy laboratory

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

![Explorer and interactive agronomy laboratory: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_38.svg)

Explorer and interactive agronomy laboratory: scientific teaching
infographic, diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

## Scientific question

An interactive interface should reproduce a declared analysis rather
than hide analytical decisions. The Explorer stores the confirmed
configuration and results; the teaching lab uses deterministic examples
to explore geometry without treating simulated values as empirical
evidence. Students can compare covariance versus correlation PCA and see
how a change in units affects the former.

## Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on explorer and interactive agronomy
laboratory; the integrated workflow is in
`v00-start-here-integrated-workflow`.

## Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

### Advanced interactive laboratory (08B)

Launch
[`pca_teach_lab_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)
for nine teaching tabs and five formative questions with feedback. The
deterministic example contains 25 constructed plots (five treatments in
five blocks) and four traits. Compare `balanced`, `mixed_units` (yield
converted from t/ha to kg/ha), and `outlier` (one injected extreme
measurement, not deleted). The first two processed traits illustrate the
Rayleigh quotient separately from the four-trait PCA. The eigen/SVD tab
also demonstrates an in-plane covariance perturbation with near-tied
leading eigenvalues.

\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``angle``=``90``, rank``=``1``)`\
`a``$``projection`\
`a``$``algebra`\
`a``$``reconstruction``$``errors`\
`b`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"mixed_units"``, standardize``=``FALSE``)`\
`b``$``scaling`\
`m`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``level``=``"means"``, cutoff``=``.65``, nboot``=``50``, seed``=``123``)`\
`m``$``bootstrap_oc``$``axis`\
[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``)`

Students should report the active geometry, processed units, retained
rank and cutoff. Whole-block resampling is a teaching assumption, not
evidence about a real population. The app limits bootstrap to 10–200
attempts, with minimum 10 eligible attempts and 80% eligibility for
conditional intervals. Small counts do not establish inferential
coverage. The bootstrap result is bound to its committed settings;
changed settings require rerunning. The downloadable R script reproduces
the current deterministic calculation, not the bootstrap snapshot.
Optional Plotly 3D requires a browser with WebGL. The original
[`pca_teach_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md)
and scientific
[`pca_explorer_app()`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)
remain available.

## A small verification: Unit-invariance comparison

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"balanced"``,standardize``=``TRUE``)`\
`b`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"mixed_units"``,standardize``=``TRUE``)`\
`a``$``scaling``; ``b``$``scaling`

## Applied agronomy exercise

Run the teaching lab’s balanced and mixed-units scenarios, with and
without standardization. Compare the variance spectrum and rank-one
reconstruction. Then run the Explorer on a small trusted CSV and export
its settings. Reproduce the analysis through the noninteractive API,
inspecting the ledger for optional failures.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

## Interpretation and decision boundary

The interface is designed for local execution; uploaded data and
generated reports may include sensitive identifiers. The teaching
bootstrap is deliberately small. No inference about an actual field
trial follows from synthetic examples. Review the design before enabling
resampling.

## Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

### `pca_explorer_analyze()`

Runs the research workflow independently of Shiny. Core failures stop;
optional stages record errors and warnings.

\
[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``data``, settings ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``)`

- **data:** Data frame; selected responses must be complete finite
  numeric columns (numeric strings accepted).

- **settings:** Named list of Explorer settings. Required: variables
  (response names).

**Returns:** A list with committed settings, source data, fit, optional
results, tables, stage ledger, RNG kind and session information.

Defaults: centered scaled classical PCA, two components, seed 123, no
design, clustering or bootstrap. See the Explorer section of the
integrated workflow vignette for settings. Adjusted means use fixed
treatment-factor interactions and additive block effects, restricted to
independent CRD, RCBD and factorial designs. No arbitrary formulas are
evaluated. Bootstrap requires explicit confirmation.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`a`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``iris``, `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=`[`names`](https://rdrr.io/r/base/names.html)`(``iris``)``[``1``:``4``]``)``)`\
`b`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``iris``, `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=`[`names`](https://rdrr.io/r/base/names.html)`(``iris``)``[``1``:``4``]``, cluster``=``"kmeans"``)``)`\
`c`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``iris``, `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=`[`names`](https://rdrr.io/r/base/names.html)`(``iris``)``[``1``:``4``]``,`\
`  design``=``"CRD"``, treatment``=``"Species"``, level``=``"means"``)``)`

### `pca_explorer_app()`

Local interactive research workflow for PCA, experimental profiles,
clustering, bootstrap and scientific graphics. Not a hardened public
hosting service.

\
[`pca_explorer_app`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)`(``launch.browser ``=`` ``TRUE``, ``...``, run ``=`` ``TRUE``)`

- **launch.browser:** Open a browser when running the app.

- **…:** Arguments passed to shiny::runApp for local use.

- **run:** If FALSE, return a Shiny application object without starting
  a server.

**Returns:** A Shiny application when run is FALSE; otherwise the result
of runApp.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`# Interactive/optional manual example; run deliberately.`\
[`pca_explorer_app`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)`(``)`\
[`pca_explorer_app`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)`(``launch.browser``=``FALSE``)`\
[`pca_explorer_app`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)`(``run``=``FALSE``)`

### `pca_teach_lab_data()`

Constructed agronomy examples for teaching PCA geometry, preprocessing,
rank, experimental profiles, clustering and variable selection.

\
[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``scenario ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"balanced"``, ``"mixed_units"``, ``"outlier"``)``,`\
`  standardize ``=`` ``TRUE``, angle ``=`` ``45``, rank ``=`` ``2L``, cutoff ``=`` ``0.50``, k ``=`` ``3L``,`\
`  level ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"individual"``, ``"means"``)``, nboot ``=`` ``0L``, seed ``=`` ``123L``)`

- **scenario:** Constructed balanced block data, unit conversion, or
  injected extreme yield observation.

- **standardize:** Logical; use correlation rather than covariance PCA.

- **angle:** Projection angle in degrees in the first two processed
  traits.

- **rank:** Reconstruction rank from 1 to 4.

- **cutoff:** Ovalles-Collins cutoff from 0.50 to 0.70.

- **k:** Number of Ward groups from 2 to 4, using PC1 and PC2.

- **level:** Individual plots or treatment means for the active analysis
  and bootstrap.

- **nboot:** Zero or 10 to 200 bootstrap attempts.

- **seed:** Integer bootstrap seed.

**Returns:** A list of data, design, individual and mean fits, active
fit, planar projection, algebra, reconstruction, scaling comparison,
clustering, optional OC and bootstrap results, and settings.

No empirical claims or automatic exclusions. Whole-block bootstrap
illustrates an assumed exchangeable-block population; small attempt
counts do not establish calibrated inference. OC requires standardized
PCA. Scaling comparison uses individual plot data, even when the active
geometry is means.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``angle``=``90``, rank``=``1``)`\
`a``$``projection``$``variance`\
`b`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"mixed_units"``, standardize``=``FALSE``, rank``=``2``)`\
`b``$``scaling`\
`c`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"outlier"``, cutoff``=``.65``, k``=``4``)`\
`c``$``reconstruction``$``rows`

### `pca_teach_lab_app()`

Nine teaching tabs, constructed agronomy data, interactive projection
and reconstruction, experimental PCA, clustering, variable selection,
block bootstrap, optional 3D, and exercises with feedback. Requires
shiny and ggplot2. The original teaching app and Explorer remain
unchanged.

\
[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``launch.browser ``=`` ``TRUE``, ``...``, run ``=`` ``TRUE``)`

- **launch.browser:** Open a browser when running the application.

- **…:** Arguments passed to shiny::runApp.

- **run:** Return a Shiny application object without launching the
  server if FALSE.

**Returns:** A Shiny application when run is FALSE; otherwise the result
of runApp.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`# Interactive/optional manual example; run deliberately.`\
[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``)`\
[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``launch.browser``=``FALSE``)`\
[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``run``=``FALSE``)`

### `pca_teach_app()`

The application connects geometric rotation, projected variance,
eigenvalues/eigenvectors, scores, loadings, dimensionality selection,
and low-rank reconstruction. It uses only synthetic demonstration data
and is intended for teaching rather than inferential analysis.

\
[`pca_teach_app`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md)`(``launch.browser ``=`` ``TRUE``, ``...``)`

- **launch.browser:** Passed to shiny::runApp().

- **…:** Additional arguments passed to shiny::runApp().

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`# Interactive/optional manual example; run deliberately.`\
[`pca_teach_app`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md)`(``launch.browser ``=`` ``FALSE``)`

## Two applications, two scientific purposes

An interactive interface can be useful for research when it makes a
statistical workflow easier to inspect and reproduce. It becomes risky
when important analytical decisions are hidden in reactive expressions
or when changing an input silently invalidates the provenance of the
displayed result. The pcaLab Explorer is a research interface to the
public analysis functions. Its core can be called without a browser
using
[`pca_explorer_analyze()`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md).
The advanced teaching laboratory is a separate application that uses
constructed deterministic data and exposes geometric concepts. It is not
an empirical crop experiment. The original teaching app also remains
available. These interfaces have related but distinct purposes, and a
reviewer should not treat the classroom outputs as research evidence.

The analysis object returned by the Explorer contains source data,
committed settings, the fitted PCA, optional clustering and bootstrap
objects, tables, a stage ledger, package version, RNG kind and session
information. In the interface, the current draft settings are not
necessarily the settings used by the displayed result. Changing a
control does not automatically replace a fitted model. After the user
explicitly runs an analysis, a successful result becomes the committed
snapshot. Changing the source or beginning a new run clears the previous
committed object. A failed required fit cannot produce a new successful
snapshot. Optional stages can fail while the core fit remains available.
The ledger records these outcomes, which must be inspected before
interpreting a table or exporting a report.

For teaching, the deterministic data generator deliberately provides a
small experiment with five treatments and five blocks, one constructed
observation per treatment-block cell. The four columns represent yield,
height, nitrogen concentration and phosphorus concentration. These names
make the exercises concrete, but the numerical relationships are imposed
by formulas rather than observed in a field. The lab also provides a
unit-conversion scenario and a scenario with an injected extreme yield
measurement. No observation is removed in the latter scenario. The
examples are intended to show how scientific choices alter the geometry.
They do not justify applying the same treatment ranking to an actual
trial or interpreting the simulated response as evidence of fertilizer
efficacy.

### Data roles and measurement scale

A correct interactive analysis starts with the design of the data table.
Each row must have a well-defined observation identity. The selected
response columns should represent the intended quantitative variables.
Treatment, block, repeated-unit, time and other identifiers are metadata
unless the investigator explicitly defines a different scientifically
justified role. Numeric identifiers are especially dangerous because
they may appear eligible as quantitative responses. Including a numeric
plot code in a PCA can introduce an artificial gradient. The interface
requires explicit response selection and disjoint metadata roles, but a
technically numeric column can still be scientifically inappropriate.
The data dictionary and experimental protocol remain essential.

The Explorer core accepts complete finite numeric responses, including
character strings that can be converted to numeric values. It rejects
missing or nonfinite selected responses and invalid metadata selections.
It is not a comprehensive importer for all laboratory file types. The
app accepts CSV with declared separators and decimal conventions, and
built-in examples. For Excel input, first export an appropriately
reviewed CSV, or prepare the data in R before using the core API. Keep
identifiers as text so leading zeros are not lost. Inspect decimal
conversion and ensure that an apparent thousand separator is not
incorrectly interpreted as a decimal separator. A conversion error can
drastically change the covariance matrix even when the resulting value
is finite.

The Explorer defaults to classical centered scaled PCA with two
components and no clustering or bootstrap. The selected number of
components must respect the active data geometry. For experiments, the
core requires classical PCA. Adjusted means in the interface use
restricted fixed-effect formulations for independent CRD, RCBD or
factorial designs, with additive block terms and full interactions among
the selected treatment factors. More complex mixed models or
repeated-measure adjusted means require the appropriate direct R API. A
graphical interface should not be used to bypass these restrictions.
When a requested workflow is not supported, document the limitation and
use a scientifically valid alternative, rather than silently
approximating the model.

## Case A. Reproduce an individual-plot Explorer analysis without Shiny

**Question.** A graduate student wants to confirm that an Explorer run
on a randomized complete block design corresponds to the same public
functions that would be used in a script. Begin with the deterministic
teaching data and choose the individual-plot analysis level. The student
should not confuse the 25 rows with 25 independent treatment replicates:
the five block labels identify the design. The PCA itself describes
total observed variation. Inference requires further assumptions about
the experimental units and resampling of dependence during resampling.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`lab`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"balanced"``, nboot``=``0``)`\
`path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``,``"editorial09BR10"``,``"data"``,`\
`                    ``"teaching_lab_balanced.csv"``,package``=``"pcaLab"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`\
`d`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``,check.names``=``FALSE``,colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`vars`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Yield_t_ha"``,``"Height_cm"``,``"Nitrogen_pct"``,``"Phosphorus_pct"``)`\
`s`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=``vars``,id``=``"observation_id"``,design``=``"RCBD"``,`\
`          treatment``=``"treatment"``,block``=``"block"``,level``=``"individual"``,`\
`          ncomp``=``3L``,scale``=``TRUE``,cluster``=``"hclust"``,cluster_dims``=``3L``,k``=``3L``)`\
`a`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``d``,``s``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``ledger``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``settings``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``tables``$``design_summary``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``a``,``"pca_explorer_result"``)``,`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``a``$``fit``$``scores``)``==``25L``)`

Run this recipe and compare the fitted eigenvalues against the first
three values from the teaching lab. The lab uses four components, and
the Explorer retains three. Compare the retained spectrum and projectors
rather than the full object, which legitimately contains different
metadata and settings. Depending on the implementation, signs of
eigenvectors may differ. The projection matrix removes the arbitrary
sign convention, and the score reconstruction identity provides a
further check. Do not require the full arrays or file hashes to be
identical if the retained dimensionality or object metadata differ. The
relevant equivalence is the same statistical geometry for the selected
subspace under the same preprocessing.

\
`f`` ``<-`` ``lab``$``individual`\
`U`` ``<-`` ``f``$``loadings``[``,``1``:``3``,drop``=``FALSE``]``; ``W`` ``<-`` ``a``$``fit``$``loadings``[``,``1``:``3``,drop``=``FALSE``]`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``f``$``eigenvalues``[``1``:``3``]``)``,`\
`                            `[`unname`](https://rdrr.io/r/base/unname.html)`(``a``$``fit``$``eigenvalues``[``1``:``3``]``)``,tolerance``=``1e-8``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``U``)``-`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``)``)``)``<``1e-7``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``tables``$``stage_ledger``)`

The independent CSV is produced from the same algebraic data formulas,
with floating-point values stored as decimal text. A tolerance rather
than a bitwise equality is appropriate for this comparison. These are
proposed local acceptance tests, not results observed in R. The
source-data identities should be identical. In an actual research
workflow, keep the original data file and record a checksum before
importing it. The exported reproduction bundle contains a snapshot of
the analysis data and settings, which may differ from the original file
after decimal normalization or selection of a built-in example. Store
both when necessary to reconstruct the complete processing history.

### Variance and units in the teaching laboratory

Multiplying yield by one thousand changes its original unit from tonnes
per hectare to kilograms per hectare. In covariance PCA, that
transformation changes the relative weighting of yield compared with the
other columns. Its variance is multiplied by one million and covariances
involving yield by one thousand. The eigenvectors and explained variance
fractions can change considerably. Correlation PCA divides each centered
variable by its sample standard deviation; a positive unit conversion
cancels in this operation. Consequently the correlation matrix, its
eigenvalues and the subspace are unchanged, up to floating-point error
and eigenvector sign choices. This property assumes a linear positive
change of units and the same data and preprocessing. It does not imply
invariance to nonlinear transformations or altered observations.

![Figure R10-38.1. Unit conversion affects covariance but not
correlation PCA.](figuresR10/R10_38_1.svg)

Figure R10-38.1. Unit conversion affects covariance but not correlation
PCA.

*Figure R10-38.1. Unit conversion affects covariance but not correlation
PCA. Independent Python reference or reanalysis of stored 09A
independent evidence, not evaluated R output. Source: `lab_spectra.csv`
in the R10 validation data folder.*

For the independent deterministic values, the fraction of covariance
variance in PC1 changes from approximately 0.981373 to 0.999982 when
yield is converted to kilograms. The latter almost complete dominance is
a consequence of scale, not evidence that yield is biologically
responsible for almost all multivariate variation. The correlation
spectra coincide for the two versions. In a scientific paper, report the
chosen scaling and justify it based on the scientific estimand.
Covariance PCA may be appropriate when all variables share comparable
units and absolute variability matters, whereas correlation PCA treats
their standardized variances equally. Neither choice is universally
best.

## Case B. Teach the Rayleigh quotient, reconstruction and near ties

**Question.** An instructor wants to show that PCA finds directions of
large projected variance and constructs a low-rank approximation. Start
with the first two processed variables of the teaching data. A unit
direction in that plane is $`v(\theta)=(\cos\theta,\sin\theta)^\top`$.
The variance of the projected scores is $`v(\theta)^\top S_2v(\theta)`$,
where $`S_2`$ is the sample covariance of the two processed columns. The
maximum over all unit directions is the largest eigenvalue of $`S_2`$.
This is an illustration of the variational property, not the first
eigenvalue of the full four-dimensional covariance matrix. The maximum
in a constrained two-variable plane cannot exceed the full-space
maximum.

![Figure R10-38.2. Rayleigh variance in the first two processed
variables.](figuresR10/R10_38_2.svg)

Figure R10-38.2. Rayleigh variance in the first two processed variables.

*Figure R10-38.2. Rayleigh variance in the first two processed
variables. Independent Python reference or reanalysis of stored 09A
independent evidence, not evaluated R output. Source:
`lab_projection.csv` in the R10 validation data folder.*

The curve is evaluated at integer angles from zero to 180 degrees;
opposite directions give the same variance. An angle slider samples the
curve at the selected angle. The optimum on a discrete grid may be
slightly below the continuous maximum. The lab returns both the
empirical variance of the projected scores and the Rayleigh quotient,
which must agree within numerical precision. The independent Python
figure calculates the same quadratic form from the constructed data and
makes the distinction between the balanced and injected-outlier
scenarios visible.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``angle``=``45``,rank``=``2``,nboot``=``0``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``z``$``projection``$``variance``,``z``$``projection``$``rayleigh``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(``z``$``projection``$``curve``$``variance``)``<=``z``$``projection``$``maximum``+``1e-8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``z``$``algebra``$``eigen_residual``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``z``$``algebra``$``score_residual``)`

In the full processed data space, the truncated singular value
decomposition minimizes the sum of squared reconstruction errors over
rank-$`K`$ approximations of the centered matrix. The reconstructed
matrix is $`ZV_KV_K^\top`$. The residual sum of squares equals the sum
of squared omitted singular values. Increasing $`K`$ can only reduce or
leave unchanged the reconstruction error on the same fitted data. This
property does not imply that increasing rank improves out-of-sample
prediction. It is a training reconstruction criterion. The omitted
directions can contain either noise or scientifically meaningful
structure. Model selection should use a criterion appropriate to the
research goal and respect dependence in validation splits.

![Figure R10-38.3. Optimal reconstruction error decreases with
rank.](figuresR10/R10_38_3.svg)

Figure R10-38.3. Optimal reconstruction error decreases with rank.

*Figure R10-38.3. Optimal reconstruction error decreases with rank.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `lab_reconstruction.csv` in
the R10 validation data folder.*

\
`err`` ``<-`` ``z``$``reconstruction``$``errors`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`diff`](https://rdrr.io/r/base/diff.html)`(``err``$``rmse``)``<=``1e-10``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``err``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``ggplot2``::`[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``err``,``ggplot2``::`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``rank``,``rmse``)``)``+`\
`          ``ggplot2``::`[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``)``+``ggplot2``::`[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(``)``)`\
`}`

The reconstruction error is measured on the processed scale. If original
traits have very different units, adding their squared raw residuals may
be difficult to interpret. Report the scale, and if original-scale
accuracy is needed, examine per-variable residuals after valid inverse
preprocessing. A low score-space or processed-matrix error is not an
agronomic measurement accuracy guarantee. The calculation also differs
from a prediction error on held-out data; no observations were excluded
from this training reconstruction exercise.

### Extreme observations are retained, not silently removed

The lab’s outlier scenario adds 30 units to the first constructed yield
observation. It keeps every row in the analysis and records the injected
observation in metadata. An extreme value can have a strong influence on
the mean, standard deviation and covariance, changing the leading
eigenvectors. Standardization does not make ordinary PCA resistant to
influential observations. A low residual for an extreme point does not
prove that it is harmless: the fit may have rotated towards that point,
allowing it to be reconstructed well while altering the geometry of
other observations. Review score distances, reconstruction residuals,
provenance and appropriate sensitivity analyses together.

![Figure R10-38.4. Injected extreme row remains in the
analysis.](figuresR10/R10_38_4.svg)

Figure R10-38.4. Injected extreme row remains in the analysis.

*Figure R10-38.4. Injected extreme row remains in the analysis.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `lab_residuals.csv` in the R10
validation data folder.*

\
`b`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"balanced"``,rank``=``2``)`\
`o`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"outlier"``,rank``=``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``b``$``fit``$``scores``)``==`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``o``$``fit``$``scores``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``o``$``reconstruction``$``rows``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``balanced``=``b``$``fit``,outlier``=``o``$``fit``)``)``)`

The final comparison is a sensitivity exercise on constructed inputs. It
does not estimate the bias of the ordinary PCA for a real population. If
a real value is suspicious, first examine measurement records and
data-entry procedures. A verified transcription error should be
corrected with an audit trail; an authentic extreme observation may
represent important biology. If robust methods are appropriate, specify
the objective and verify the engine and its limitations. Do not choose a
method merely because it produces a visually convenient cloud or a
desired classification. Report both the data decision and the effect on
conclusions.

The final geometric demonstration concerns near-equal eigenvalues.
Consider a covariance matrix with diagonal entries $`1+g`$, $`1`$ and
$`0.2`$, and introduce a symmetric off-diagonal perturbation
$`\epsilon`$ in its first two rows and columns. The first
two-dimensional eigenspace remains exactly the coordinate plane, but the
individual leading direction rotates by half the angle whose tangent is
$`2\epsilon/g`$. When the gap $`g`$ is small, modest perturbations can
produce large direction changes. With gap 0.02 and perturbation 0.05,
the rotation is approximately 39.35 degrees. The projector onto the
first two coordinates remains unchanged. This is a deterministic matrix
example, not an empirical distribution of angle errors.

![Figure R10-38.5. Near ties amplify directional
sensitivity.](figuresR10/R10_38_5.svg)

Figure R10-38.5. Near ties amplify directional sensitivity.

*Figure R10-38.5. Near ties amplify directional sensitivity. Independent
Python reference or reanalysis of stored 09A independent evidence, not
evaluated R output. Source: `lab_tied_axes.csv` in the R10 validation
data folder.*

The lesson is that the stability of an individual component is not
synonymous with the stability of a set of components. In the teaching
lab, students should first inspect the eigenvalue spectrum and then
compare individual axes and subspace measures. The appropriate
scientific interpretation may concern a joint trait subspace instead of
a named PC1. A bootstrap alignment algorithm cannot manufacture
identifiability for nearly tied directions. Its diagnostic flags should
therefore remain visible in the interactive interface and in reports.
See the alignment and bootstrap vignettes for the statistical context of
the eligibility rules.

## Case C. Experimental means, explicit resampling and interactive reproducibility

**Question.** A student wants to explore treatment profiles and assess
the sensitivity of variable selection. Change the committed analysis
level to means and compare the fit with the individual analysis in Case
A. Use the same source data, response columns and declared design. The
new fit is now based on five treatment profiles. The individual and mean
PC spaces are not interchangeable, because their covariance matrices and
preprocessing are computed on different active rows. The profile-level
spectrum can explain a different proportion of variance without
indicating that one analysis is generally better. The two estimands
answer different scientific questions.

\
`s2`` ``<-`` ``s``; ``s2``$``level`` ``<-`` ``"means"``; ``s2``$``ncomp`` ``<-`` ``2L``; ``s2``$``cluster_dims`` ``<-`` ``2L`\
`m`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``d``,``s2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``$``fit``$``scores``)``==``5L``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``m``$``tables``$``experimental_scores``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``m``$``ledger``)`

For a demonstration of resampling by blocks, the user must explicitly
confirm the exchangeability assumption. The following teaching-only
recipe uses 50 attempts and a smaller minimum count than would normally
be appropriate for final research conclusions. If a sampled block
configuration is degenerate, the resulting failure is counted rather
than hidden. The bootstrap uses the source experimental contract and
recalculates the fit at the requested analysis level. Resampling
individual profiles independently would have a different target and
could destroy the experimental dependence. A genuine trial requires a
defensible resampling plan based on the design and population to which
inference is intended.

\
`s3`` ``<-`` ``s2``; ``s3``$``bootstrap`` ``<-`` ``TRUE``; ``s3``$``scheme`` ``<-`` ``"block"`\
`s3``$``confirm`` ``<-`` ``TRUE``; ``s3``$``nboot`` ``<-`` ``50L``; ``s3``$``min_valid`` ``<-`` ``20L`\
`s3``$``min_fraction`` ``<-`` ``.8``; ``s3``$``seed`` ``<-`` ``123L``; ``s3``$``workers`` ``<-`` ``1L`\
`s3``$``cutoff`` ``<-`` ``.65`\
`mb`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``d``,``s3``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``mb``$``ledger``)`\
`if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``mb``$``bootstrap``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(``mb``$``bootstrap``$``ledger``)`\
`if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``mb``$``bootstrap_oc``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``mb``$``bootstrap_oc``$``axis``)``)`

A successful optional stage is not proof of calibrated interval
coverage. Inspect the number of valid attempts, the alignment status,
per-axis eligibility and frequency denominators. A frequency of passing
the Ovalles-Collins criterion is not a p-value. It describes sensitivity
of a selection rule under the chosen resampling and alignment procedure.
If no result is emitted, show the reason instead of interpreting a
missing value as zero relevance. At 50 attempts the Monte Carlo
variability of a frequency near one half can be substantial. This is a
classroom budget, not a recommended final inferential budget.

### Browser workflow and reproducibility bundle

Construct the two local apps without starting a server to check whether
the optional packages are available. The following blocks are not
executed in this documentation. Start one app at a time and stop it
before launching the next. Use a local loopback host for ordinary
teaching and analysis. The app is not a hardened public hosting service.
Do not expose confidential uploaded data on a public network merely for
convenience. In the Explorer, select the built-in dataset or upload a
reviewed CSV, assign response and metadata roles, then run the analysis.
Change a draft control and observe the indicator that draft settings
differ from committed results. Re-run only when you intend to create a
new snapshot.

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"shiny"``,quietly``=``TRUE``)`` ``&&`\
`    `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``app1`` ``<-`` `[`pca_explorer_app`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)`(``run``=``FALSE``)`\
`  ``app2`` ``<-`` `[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``run``=``FALSE``)`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``app1``,``"shiny.appobj"``)``,`[`inherits`](https://rdrr.io/r/base/class.html)`(``app2``,``"shiny.appobj"``)``)`\
`  ``# For manual local use, run one of these separately:`\
`  ``# pca_explorer_app(host="127.0.0.1")`\
`  ``# pca_teach_lab_app(host="127.0.0.1")`\
`}`

The Reproducibility tab offers a trusted local RDS containing the data
and settings, a reproduction script, and the session information. The
RDS is not an anonymized release file. Keep the source data, exported
script, version and checksums together in a controlled directory. When
reproducing the result, restore the recorded RNG kind and call the same
public analysis core. Compare the estimates, row identities and stage
outcomes, allowing for timings and platform-specific metadata. Do not
expect elapsed times to match. If a version differs, treat that as a new
reproducibility condition and record the discrepancy. A malicious or
untrusted RDS should not be used as an analysis input.

\
`local_file`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".rds"``)`\
[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``data``=``a``$``source``,settings``=``a``$``settings``,version``=``a``$``version``,`\
`             rng_kind``=``a``$``rng_kind``)``,``local_file``)`\
`z`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``local_file``)`` ``# trusted file created immediately above`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`as.character`](https://rdrr.io/r/base/character.html)`(`[`packageVersion`](https://rdrr.io/r/utils/packageDescription.html)`(``"pcaLab"``)``)``==``z``$``version``)`\
[`do.call`](https://rdrr.io/r/base/do.call.html)`(``RNGkind``,`[`as.list`](https://rdrr.io/r/base/list.html)`(``z``$``rng_kind``)``)`\
`a2`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``z``$``data``,``z``$``settings``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``a``$``fit``$``eigenvalues``,``a2``$``fit``$``eigenvalues``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a2``$``ledger``)`

Compare stage names and statuses separately from timing. For randomized
engines, a fixed seed is necessary but may not guarantee bitwise
equality across different R versions, parallel backends and linear
algebra libraries. Appropriate numerical acceptance criteria should be
linked to the estimand. Keep warnings rather than filtering them out of
the analysis record. If a clustering result is missing because an
optional dependency was absent, that stage has not passed; the PCA may
still have completed successfully.

## Five solved exercises

**Exercise 1.** A CSV contains columns named plot, treatment, block,
yield and nitrogen. The plot number is an integer and the block label
can also be converted to an integer. Which columns should enter the
response matrix for a PCA of agronomic measurements?

**Solution.** Select yield and nitrogen as the active responses,
provided those are the scientific targets. Use plot as a unique identity
and treatment and block as metadata. A numeric identifier does not
represent a quantitative biological trait. Including it can introduce
arbitrary structure into the covariance matrix. Record the units and
preprocessing of the two true responses. A centered two-variable
analysis cannot support three informative axes.

**Exercise 2.** Why does converting yield from tonnes per hectare to
kilograms per hectare leave correlation PCA unchanged but alter
covariance PCA?

**Solution.** Let the converted variable be $`y'=1000y`$. Its centered
values and sample standard deviation both multiply by one thousand.
Their ratio is unchanged. Therefore the standardized column remains the
same and the sample correlation matrix is invariant. In covariance PCA
the yield variance multiplies by one million and the associated
covariances by one thousand. Unless the original geometry is specially
structured, the eigensystem changes. The independent spectrum figure
shows the effect for the constructed example.

**Exercise 3.** For a two-variable standardized covariance matrix with
correlation 0.6, compute the Rayleigh quotient in direction
$`(1,1)/\sqrt{2}`$ and in direction $`(1,-1)/\sqrt{2}`$.

**Solution.** The covariance matrix has diagonal entries one and
off-diagonal entries 0.6. The variance in the first direction is
$`(1+1+2(0.6))/2=1.6`$. The second is $`(1+1-2(0.6))/2=0.4`$. The first
direction is a maximum and the second a minimum over unit vectors. The
sum of the two eigenvalues is the total standardized variance of two.
The result concerns the chosen plane, not the entire covariance matrix
of a larger dataset.

**Exercise 4.** The user changes the number of clusters from three to
four in the Explorer but does not run a new analysis. The old partition
remains displayed. Which result should be exported?

**Solution.** The currently committed snapshot remains the scientific
source of the displayed result. Exporting it should preserve the
three-cluster settings. If four clusters are intended, explicitly run
the analysis again and verify the new committed settings and stage
ledger. Draft controls are not evidence that a new estimate has been
produced. If the new analysis fails, inspect the failure and do not
describe the result as a successful four-cluster analysis.

**Exercise 5.** A teaching bootstrap produces a selection frequency of
0.8 among eligible attempts. Does this establish an 80% probability that
the trait is truly important?

**Solution.** No. The frequency concerns a specified criterion, dataset,
resampling plan and alignment eligibility rule. It is an empirical
fraction among a documented set of eligible attempts, not a posterior
probability or a test of significance. Report the denominator, failures,
cutoff and uncertainty about the target direction. In a classroom
demonstration with few attempts, the simulation variability is
especially important. Agronomic importance also requires substantive
evidence about the trait, not merely a loading magnitude.

## Assessment and transfer to an actual research project

Students should be able to explain the distinction between the analysis
unit and the graphical display, reproduce a committed analysis with the
R core, identify an inappropriate input role, predict the consequences
of a unit conversion, and diagnose a failure in a resampling stage. Ask
each student to provide the chosen data dictionary, a short methods
statement, a snapshot and its reproduction script, a variance or
reconstruction diagnostic, and a paragraph explaining why the results
are descriptive. Instructors should evaluate whether the student can
distinguish a mathematical identity from an observed R result. The
figures and reference tables in this chapter are independent numerical
illustrations. They do not replace local execution or the scientific
review of a genuine dataset.

For a research project, replace the constructed data only after
reviewing the experimental protocol, unit definitions, missing
observations, scale and possible dependence. A complete analysis may
require a mixed model, a more complex resampling scheme, an alternative
PCA estimator or inference methods outside the Explorer’s supported
scope. Use the interactive interface for the workflows it supports and
the direct R API for others. Archive both the scientific specification
and the software evidence. Reproducibility is not just clicking the same
buttons; it is preserving the information needed to recreate the
estimand and identify changes in the computing environment.

## Advanced laboratory: audit an analysis before and after the user interface

### Input errors as useful negative controls

An interactive application is often evaluated with screenshots of a
successful workflow. For scientific software, the unsuccessful workflows
are equally important. They show whether unsupported choices are
rejected before a misleading result is produced. A dataset with
duplicate observation IDs, a requested component count that exceeds the
centered rank, a response selected simultaneously as metadata, or an
unconfirmed bootstrap scheme should not create a plausible-looking but
invalid output. The Explorer validates many of these conditions through
the same core used by scripts. Testing that core is an efficient first
step before testing the application interface itself. The latter still
needs local reactive and browser validation.

A robust audit of the input contract begins with the successful
configuration in Case A and modifies exactly one field at a time.
Preserve the baseline configuration separately. This makes the reason
for rejection identifiable. If several fields are invalid at once, an
error can arise for the wrong reason and conceal a defect in the
validation of another field. For example, requesting three axes from a
rank-two dataset should fail even when all response and metadata roles
are correct. A bootstrap request without exchangeability confirmation
should fail before any resampling occurs. An invalid response column
should not be silently converted to missing values and dropped. These
cases concern the declared scope of the current interface, not all
possible analytical procedures in R.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``,``"editorial09BR10"``,``"data"``,`\
`                    ``"teaching_lab_balanced.csv"``,package``=``"pcaLab"``)`\
`d`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``,check.names``=``FALSE``)`\
`vars`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Yield_t_ha"``,``"Height_cm"``,``"Nitrogen_pct"``,``"Phosphorus_pct"``)`\
`base`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=``vars``,id``=``"observation_id"``,design``=``"RCBD"``,`\
`             treatment``=``"treatment"``,block``=``"block"``,ncomp``=``3L``)`\
`valid`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``d``,``base``)`\
`# Three independent deliberate invalid requests.`\
`invalid_role`` ``<-`` ``base``; ``invalid_role``$``variables`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``vars``,``"block"``)`\
`invalid_rank`` ``<-`` ``base``; ``invalid_rank``$``ncomp`` ``<-`` ``5L`\
`unconfirmed`` ``<-`` ``base``; ``unconfirmed``$``bootstrap`` ``<-`` ``TRUE`\
`errors`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``invalid_role``,``invalid_rank``,``unconfirmed``)``,``function``(``s``)`\
`  `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``d``,``s``)``,error``=``identity``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``errors``,``inherits``,`[`logical`](https://rdrr.io/r/base/logical.html)`(``1``)``,``"error"``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``errors``,``conditionMessage``,`[`character`](https://rdrr.io/r/base/character.html)`(``1``)``)``)`

The third case must be rejected because the default `confirm` is false;
it should not be interpreted as automatically authorizing IID resampling
in a block design. A documented refusal to analyze an unsupported
experimental structure is a scientific safeguard, not an inconvenience
to be removed by setting `confirm=TRUE` indiscriminately. The
confirmation switch records a user decision; it does not prove that the
decision is scientifically appropriate. Before confirming an
experimental bootstrap, identify the population of blocks or units from
which resampling is justified. If the blocks are fixed conditions and
the target is conditional on those specific blocks, resampling them as
though exchangeable random units may target a different population. In
such cases a model-based or randomization-based procedure may be more
appropriate. The interface does not determine this automatically.

### Compare individual, arithmetic and adjusted profiles under a connected incomplete design

The deterministic teaching lab is balanced. Real field trials may lose
plots, leaving an incomplete block-by-treatment table. The original
benchmark09A folder contains a separate constructed connected incomplete
design. That dataset is useful for illustrating why arithmetic means can
differ from means adjusted for block effects. In a balanced additive
block model, the simple treatment means and equally weighted marginal
means are equivalent under the usual conditions. In an incomplete
design, treatment observations may be concentrated in blocks with
systematically different response levels. The simple means then reflect
both treatment and block composition. A fitted additive model can
estimate treatment means over a common block reference distribution when
those means are estimable. This is a different target from the empirical
arithmetic mean and must be described as such.

\
`ref`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``,``"benchmark09A"``,``"reference"``,package``=``"pcaLab"``)`\
`u`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``ref``,``"unbalanced_design.csv"``)``,check.names``=``FALSE``)`\
`vars2`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)`\
`q`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=``vars2``,id``=``"observation_id"``,design``=``"RCBD"``,`\
`          treatment``=``"trt"``,block``=``"block"``,level``=``"means"``,ncomp``=``2L``)`\
`raw`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``u``,``q``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``,quietly``=``TRUE``)``)`` ``{`\
`  ``q2`` ``<-`` ``q``; ``q2``$``level`` ``<-`` ``"adjusted_means"`\
`  ``adj`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``u``,``q2``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``adj``$``ledger``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``raw``$``tables``$``experimental_scores``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``adj``$``tables``$``experimental_scores``)`\
`}`

The constructed incomplete dataset has 25 observations from five
treatments and six blocks according to the 09A reference protocol. The
adjusted means in this example use an additive fixed-effect model, not a
random intercept model. The direct R API offers further options for
supported model structures, and the Explorer deliberately restricts the
complexity of its formula generation. The resulting score coordinates
need not match those of arithmetic means, even if the same treatment IDs
appear in both outputs. Before comparing PCA results, compare the actual
profile values in their original measurement units, check the design and
estimability diagnostics, and verify that the treatment keys are
aligned. This is essential because distinct profile matrices can have
similar eigenvalue spectra. A comparison of explained variance alone
cannot establish that adjustment was performed correctly.

The local validation folder includes the stored 09A reference profiles
for the incomplete design. A reviewer can use those values to assess
whether the adjusted mean calculation matches the independently
specified equal-block reference. Do not compare raw and adjusted scores
coordinate by coordinate unless both are expressed in a common fitted
geometry. Each independently fitted PCA has its own centering, scaling
and eigenvectors. To make a direct visual comparison, choose one fit as
a reference and project the other profiles using its preprocessing and
loadings where the API supports this operation. The choice of reference
should be documented and scientifically motivated. It is not valid to
combine the coordinates from separate fits in a single scatter plot
without such a mapping.

### A classroom plan that links geometry with interpretation

A productive class can begin with an unscaled two-variable projection
exercise. Ask students to predict the variance-maximizing direction
before moving the angle slider. Then compare the projection variance at
the predicted angle with the computed Rayleigh quotient. The goal is to
understand why a direction with large spread is selected, not simply to
identify the maximum on a graph. Next change the measurement units while
preserving the underlying observations. Students should explain why
covariance PCA responds to the numerical unit change and why
standardization removes that positive linear rescaling. This sequence
makes the meaning of the preprocessing choice concrete before students
encounter a complex multivariate workflow.

The next activity uses the four-variable reconstruction example. Have
students choose a rank, inspect the processed reconstruction error and
then increase the rank. They should be able to predict the
non-increasing training error and explain why this does not imply
improved out-of-sample prediction. Introduce the injected extreme
observation and repeat the exercise without removing it. Ask students to
examine changes in the whole geometry, not only the residual of the
extreme row. A student who sees a small residual for that row may
incorrectly conclude that it is not influential. Show how the fitted
direction can move towards an extreme point and thereby change the
errors for other rows. Discuss the difference between measurement
verification, sensitivity analysis and unjustified deletion.

After those geometric concepts, introduce the individual and mean fits.
Ask students to identify which observations are active in each fit, how
the sample covariance denominator changes, and whether block variation
remains in the active data. The mean-level PCA has fewer rows and a
different estimand; it is not a compressed version of the individual fit
with exactly the same axes. Display the corresponding supplementary
projections in a common reference geometry, and let students describe
what the plot does and does not show. For inference, ask them to propose
an appropriate experimental analysis separately from the PCA
visualization. The assessment should reward an explicit statement of
limitations, not a visually attractive treatment separation.

Finally, demonstrate the bootstrap selection frequency with a small
teaching budget. Ask students to list the attempted, successful and
eligible reamplings and to calculate a frequency manually from a small
subset of the ledger. Compare a frequency using the eligible denominator
with one incorrectly treating failed attempts as nonselections. The two
numbers answer different questions. Students should understand why an
individual axis may fail eligibility while a joint subspace remains
interpretable. The tied-eigenvalue example provides the mathematical
motivation. At this stage the aim is to learn the meaning of uncertainty
diagnostics, not to perform a definitive scientific simulation with only
a few dozen attempts.

### An assessment rubric based on observable evidence

A submitted lab should provide a data dictionary and declared
experimental unit, a record of the response and metadata selections, the
settings used in the committed run, the core result or a suitable
approved reproduction artifact, and an interpretation supported by a
specific table or graphic. It should also include at least one
intentional negative control and explain why the rejection is desirable.
For the reconstruction activity, evaluate the reasoning about training
error and rank. For the unit-conversion activity, evaluate the
explanation of variance scaling, not whether the student memorized a
particular eigenvalue. For the experimental profiles, evaluate the
distinction between estimands and the correctness of supplementary
projection. For bootstrap, evaluate the denominator, assumptions and
interpretation of eligibility. A correct numerical output with a false
inferential claim is not a successful solution.

When grading reproducibility, compare the declared settings with the
actual stored snapshot and inspect the stage ledger. A screenshot of the
dashboard is not sufficient because it may omit settings, warnings or
failed optional stages. A script and local data snapshot make the result
easier to verify, but also create a responsibility to protect
confidential input. In a course, distribute deterministic examples and
use anonymous student identifiers. In a research collaboration, agree on
what can be shared and maintain the complete private analysis
separately. The same principles apply to exported Word, HTML and CSV
files. A good interface reduces friction in reproducibility; it does not
transfer responsibility for scientific interpretation from the analyst
to the software.

### A structured interface review before deployment in a course

Before using the applications in a scheduled laboratory class, perform a
short manual review on the same computer and browser that students will
use. First construct the app without opening a server, confirming the
availability of Shiny and the graphical dependencies. Then start it
locally and load a built-in example. Check that the displayed row and
column counts correspond to the chosen source. Assign the response and
metadata roles explicitly and execute the required fit. Record whether
optional stages are absent, completed, failed or accompanied by
warnings. Open the results table and compare the displayed entries with
the full CSV export. Change a draft setting without rerunning and verify
that the interface warns of a mismatch with the committed analysis. Next
rerun with a valid configuration and verify that the new snapshot
replaces the old one. Change the source and confirm that stale results
are no longer available. These are interface-level tests; the core API
tests do not substitute for them.

For the teaching application, compare the unit-conversion scenario, the
projection angle control and reconstruction rank against the independent
CSV tables supplied with this chapter. Ask a student to predict the
result before observing the graphical update. If Plotly is unavailable
or WebGL does not render, use the static equal-unit panels rather than
presenting a failed widget as a statistical error. Verify the course
files on an offline computer if the class does not have reliable network
access. Keep a text-based worksheet so that a browser problem does not
prevent students from completing the geometric reasoning. The
independently generated HTML widget is a supplementary browser
illustration, not a working copy of the Shiny server. It cannot perform
new analyses or replace the Explorer. This distinction matters when
distributing course materials: a static reading edition and a local
application have different computing requirements. Record which
environment was tested, and do not claim that the application has been
validated on all platforms before completing the planned runtime checks.

The final review should include a trusted reproduction bundle from a
valid analysis, the script generated by the interface, and the session
information. Re-run the script in a separate clean R process and compare
the estimates and stage statuses. If the browser download succeeds but
the script fails in the clean process, the reproducibility criterion has
not been met. Keep that failure and diagnose the missing dependency or
inconsistent configuration before the class. The same workflow applies
to a research collaborator who needs to reproduce an analysis outside
the original interactive session.

## Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v10-teaching-lab-course-sequence` and the
integrated tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

## References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).
