# Design-aware bootstrap plans and sampling maps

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
> 0.8.0.9014. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Design-aware bootstrap plans: scientific teaching infographic, diagram
and interpretation guide.](figures09D/pcaLab_23.svg)

Design-aware bootstrap plans: scientific teaching infographic, diagram
and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

An appropriate resampling scheme depends on the population of units and
the experiment. In a block trial, resampling entire blocks can preserve
within-block relationships if exchangeable blocks are the scientific
sampling model. For repeated observations, resampling whole units
preserves dependent measurements. The original design alone does not
establish exchangeability; the analyst must explicitly confirm it.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on design-aware bootstrap plans and sampling
maps; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Design-aware case bootstrap (06A)

Use
[`pca_boot_plan()`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)
to choose the sampling unit explicitly, then
[`pca_boot_sample()`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)
to inspect a single sample and
[`pca_boot_design()`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)
to refit. The legacy
[`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md) is
not a substitute for this workflow: it resamples processed rows and does
not support experimental fits. The new workflow refits preprocessing and
any treatment means on the original scale, and returns raw, unaligned
axes, not confidence intervals.

\
`f06`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, scale ``=`` ``TRUE``, ncomp ``=`` ``2``)`\
`plan06`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f06``, ``"iid"``, confirm ``=`` ``TRUE``)`\
`b06`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan06``, nboot ``=`` ``5``, seed ``=`` ``11``)`\
`b06``$``ledger`

For independently sampled repeated-measurement units, choose `unit`; all
visits of each sampled unit are retained and duplicate units get
distinct new IDs. For exchangeable sampled blocks, choose `block`; all
rows of each block travel together. For independently sampled whole
plots within block and whole-plot factor strata, use `whole_plot`. A
stratum with only one sampling unit is rejected. A conventional RCBD
with one plot per treatment/block cannot use a within-block unit
bootstrap; a block bootstrap requires a defensible population of
exchangeable blocks. These are case bootstrap schemes, not randomization
tests or a general solution for crossed random effects. Adjusted means
are recomputed using the original model specification and the resampled
reference grid. Singular or nonestimable draws fail; no failed draw is
retried. Alignment, near-tied subspace diagnostics and intervals are
separate steps.

#### Batched and parallel design bootstrap

The default remains sequential. For an installed package, local PSOCK
processes can be used on Windows, Linux or macOS. Refit and clustering
seeds are indexed by attempt, not by worker. The same seed, RNG kind,
data, engine configuration and numerical environment are needed for
reproducible comparisons. Do not assume bitwise equality across
platforms. Infrastructure errors stop the call rather than silently
rerunning it.

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, scale``=``TRUE``, ncomp``=``2``)`\
`p`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``, ``"iid"``, confirm``=``TRUE``)`\
`ctl`` ``<-`` `[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``workers``=``2``, batch_size``=``20``,`\
`                        keep_projections``=``FALSE``,`\
`                        max_result_bytes``=``256``*``1024``^``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``p``, nboot``=``200``, seed``=``123``, control``=``ctl``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``, control``=``ctl``)`\
`cl`` ``<-`` `[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``, method``=``"kmeans"``, k``=``3``, seed``=``456``, control``=``ctl``)`\
`b``$``execution`\
`a``$``execution`\
`cl``$``execution`\
[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a``, min_valid``=``100``)``$``axis`

Compact alignment removes rotated subspace scores and loadings only,
leaving the matched axes, rotations and diagnostic information required
by the variable summaries. The raw bootstrap scores and maps are kept
for cluster analysis. `keep_fits=TRUE` is needed for clustering in
preprocessed variable space. Batching limits temporary returned results,
not the total size of the final object. The task-result budget is an
approximate cumulative storage check, not a guarantee about RAM. Each
worker may hold a copy of the input; start with one or two workers. The
consensus matrices still have quadratic storage in the number of active
observations. Thread environment hints are not a substitute for checking
the BLAS configuration. Run the supplied benchmark in the target
installation before selecting the number of processes.

### A small verification: One attempt map

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)`\
`a`` ``<-`` `[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(``plan``,seed``=``9``)``; ``b`` ``<-`` `[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(``plan``,seed``=``9``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(``a``$``map``,``b``$``map``)``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``a``$``map``)`

### Applied agronomy exercise

Inspect one bootstrap sample map and verify the original identifiers,
copied unit identifiers and rows. Draw the same attempt with the same
seed twice. Fit both sequentially and with two PSOCK workers on a local
installation, comparing the ordered ledger and eigenvalues rather than
wall-clock time alone.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Every attempt is counted; failed draws are not replaced until the
desired valid count is reached. Recompute aggregation, transformation,
centering and scaling in each draw. The memory budget is approximate and
PSOCK processes may duplicate data. For unsupported designs, stop and
specify a suitable method.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_boot_plan()`

Define an explicit case-bootstrap plan for classical PCA.

\
[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``fit``, ``scheme``, confirm ``=`` ``FALSE``)`

- **fit:** Centered classical PCA or pca_experiment fit.

- **scheme:** Explicit sampling scheme: iid, stratified, unit, block,
  whole_plot.

- **confirm:** TRUE only after reviewing exchangeability of sampling
  units.

**Returns:** A pca_boot_plan with source fit, sampling groups, strata
and assumptions.

iid samples rows without design dependence; stratified samples
single-row units within treatment cells; unit samples entire units
within between-treatment and block strata; block samples entire blocks
without stratification; whole_plot samples entire whole plots within
block and whole-plot treatment strata. At least two sampling units per
stratum are required. Fixed block strata with one unit per treatment
cannot use unit sampling. Block sampling targets a population of
exchangeable blocks, not conditional inference for fixed blocks.
Arbitrary crossed random effects and unsupported nesting are rejected.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``2``)`\
[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``, ``"iid"``, confirm``=``TRUE``)``$``audit`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``, metadata``=`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``,trt``=``iris``$``Species``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``,level``=``"means"``,ncomp``=``1``)`\
[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"stratified"``,confirm``=``TRUE``)``$``audit`\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=``LETTERS``[``1``:``3``]``,block``=``1``:``4``)``; ``m``$``observation_id`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"p"``,``1``:``12``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=``1``:``12``,z``=`[`sin`](https://rdrr.io/r/base/Trig.html)`(``1``:``12``)``)``,observation_id``=``m``$``observation_id``,metadata``=``m``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,``"block"``,``"RCBD"``)``,ncomp``=``1``)`\
[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"block"``,confirm``=``TRUE``)``$``audit`

#### `pca_boot_sample()`

Draw one design-preserving bootstrap sample.

\
[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(``plan``, seed ``=`` ``NULL``)`

- **plan:** A plan from pca_boot_plan.

- **seed:** Optional nonnegative integer seed; restores caller RNG state
  when supplied.

**Returns:** Original-scale sampled data, reconstructed design, and
source mapping.

Repeated units and lower-level entities receive new identifiers in each
independent sampled copy; all rows of a sampled entity are retained.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,ncomp``=``2``)`\
[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,seed``=``1``)``$``map`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``,metadata``=`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``,trt``=``iris``$``Species``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``,ncomp``=``2``)`\
[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"stratified"``,``TRUE``)``,seed``=``2``)``$``data``$``metadata`\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``day``=``1``:``3``,plot``=``1``:``6``)``; ``m``$``trt`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``LETTERS``[``1``:``2``]``,each``=``3``)``,each``=``3``)`\
`m``$``observation_id`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"p"``,``1``:``18``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=``1``:``18``,z``=`[`sin`](https://rdrr.io/r/base/Trig.html)`(``1``:``18``)``)``,observation_id``=``m``$``observation_id``,metadata``=``m``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,unit``=``"plot"``,time``=``"day"``,design``=``"repeated"``)``,ncomp``=``1``)`\
[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"unit"``,``TRUE``)``,seed``=``3``)``$``design``$``audit``$``n_units`

#### `pca_boot_design()`

Refit PCA under a design-preserving case bootstrap.

\
[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan``, nboot ``=`` ``999L``, seed ``=`` ``NULL``, keep_fits ``=`` ``FALSE``,`\
`  control ``=`` ``NULL``)`

- **plan:** A validated pca_boot_plan.

- **nboot:** Number of attempted samples (no replacement of failed
  attempts).

- **seed:** Optional nonnegative integer seed.

- **keep_fits:** Keep complete successful fits in addition to compact
  geometry.

- **control:** Optional execution settings from pca_boot_control.

**Returns:** List of unaligned draws, per-attempt status, sampling maps
and settings.

Sequential execution is the default. Use an explicit execution control
for local PSOCK workers, batch sizing, and approximate task-result
storage limits. See pca_boot_control. Refits original-scale aggregation,
model means, preprocessing and PCA. Failed or warning-producing draws
are retained in the ledger, not retried. Eigenvalues, loadings,
correlations and scores are in raw draw-specific order. No confidence
intervals or component matching are calculated here. Full fits can be
large; use small nboot during exploratory checks. The bootstrap is
conditional on the specified empirical sampling scheme, not a
randomization test.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,nboot``=``5``,seed``=``1``)``$``ledger`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``,metadata``=`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``,trt``=``iris``$``Species``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``,level``=``"means"``,ncomp``=``1``)`\
[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"stratified"``,``TRUE``)``,nboot``=``5``,seed``=``2``)``$``n_valid`\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=``LETTERS``[``1``:``3``]``,block``=``1``:``4``)``; ``m``$``observation_id`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"p"``,``1``:``12``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``y``=``1``:``12``,z``=`[`sin`](https://rdrr.io/r/base/Trig.html)`(``1``:``12``)``)``,observation_id``=``m``$``observation_id``,metadata``=``m``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``,``"block"``,``"RCBD"``)``,ncomp``=``1``)`\
[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"block"``,``TRUE``)``,nboot``=``5``,seed``=``3``)``$``ledger`

#### `pca_boot_control()`

Configure batched bootstrap execution without changing the statistical
estimator.

\
[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``workers ``=`` ``1L``, batch_size ``=`` ``32L``,`\
`  max_result_bytes ``=`` ``Inf``, keep_projections ``=`` ``TRUE``)`

- **workers:** Positive integer number of local R processes; one is
  sequential.

- **batch_size:** Maximum number of attempts transferred per batch.

- **max_result_bytes:** Approximate cumulative task-result budget in
  bytes (Inf disables).

- **keep_projections:** Retain rotated scores and loadings for each
  aligned subspace.

**Returns:** A pca_boot_control object for design refits, alignment and
clustering.

PSOCK uses an installed copy of the same package version and local
library paths. Attempt seeds are assigned before dispatch. There is no
automatic retry or fallback on infrastructure errors. The budget is a
sum of object.size estimates, not a peak-memory limit; workers duplicate
shared input. The compact alignment option retains axes, rotations,
covariance and subspace diagnostics, but drops redundant rotated
score/loading matrices. Worker thread environment hints may not control
all BLAS implementations. Results are intended to agree within numeric
tolerance under the same R version, packages, RNG kind and numerical
libraries; cross-platform bitwise equality is not promised. Box-Muller
normal RNG is not supported in these workflows. Workers must be named
explicitly after the dots in clustering calls.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``)`\
[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``workers``=``2``, batch_size``=``20``)`\
[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``keep_projections``=``FALSE``, max_result_bytes``=``128``*``1024``^``2``)`

## Expanded scientific tutorial (R07)

> **Reproducibility.** New figures and numerical tables are independent
> Python reference calculations on synthetic teaching data or explicitly
> constructed examples. R recipes are supplied for local validation and
> have not been executed.

\
`read_r07`` ``<-`` ``function``(``id``)`` ``{`\
`  ``path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, ``"datasets"``,`\
`                      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``id``, ``".csv"``)``, package``=``"pcaLab"``)`\
`  ``if`` ``(``!`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Teaching dataset not found; install the updated pcaLab source."``)`\
`  ``utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``, stringsAsFactors``=``FALSE``, check.names``=``FALSE``,`\
`                  colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`}`

### From a row matrix to a sampling experiment

PCA is deterministic once the active numerical matrix and its
preprocessing have been fixed. Its sampling uncertainty, by contrast,
concerns the variation of that matrix under a scientifically specified
process. In an agronomic trial, a laboratory technician may produce
multiple measurements from a soil sample, multiple samples from one
plot, or observations at successive phenological stages. Repeating a
measurement need not create another independently sampled plot. Treating
the resulting rectangular data table as an IID sample confuses the
representation of the data with the process that generated it. The first
decision in this chapter is therefore the unit that can travel
independently into a hypothetical replication of the study.

Write the entire analytical pipeline as $`\widehat\theta=F(D;g,k)`$,
where $`D`$ is the original-scale data together with identifiers, $`g`$
is the declared design and processing policy, and $`k`$ is a fixed
number of retained components. The function $`F`$ includes the operation
that builds profiles, a transformation if needed, the calculation of
centers and scales, and spectral decomposition. In a classical
correlation PCA of treatment means, for example, the rows supplied to
the eigendecomposition are not the sampling units. They are estimated
summaries of the sampling units. The bootstrap approximates the
variability of $`F(D^*;g^*,k)`$ under a particular resampling law. The
starred design contains copied identifiers, not a new treatment
assignment generated by an experimenter. This is why the sampling map
deserves as much attention as the eigenvalue table.

A statistical population is not necessarily all fields in a region. For
a small field trial it might be the population of comparable blocks at a
particular site under a specified season and cultivation protocol. For a
repeated-measures study it might be comparable plots followed through
the same observation schedule. In a study of fixed genotypes it could be
independently sampled plots within each genotype, conditional on the
genotype set. Each choice changes the uncertainty statement. A
resampling method that treats sites, blocks, or genotypes as random
cannot be justified solely by their presence as columns in the
spreadsheet. A set of fixed sites deliberately selected to contrast soil
types may not approximate an exchangeable sample of sites from a region.
Inference about the region would require an additional sampling model.

The contrast with a randomization test is fundamental. A randomization
test conditions on the responses or residual structure specified under
its null and samples treatment assignments from the allowed
randomization distribution. A case bootstrap samples observed response
vectors with replacement from empirical sampling units. The first
generates a reference distribution for a null statistic; the second
approximates variation of an estimator under a sampling model. A block
bootstrap that retains the original treatment label cannot be
reinterpreted as permuting treatments within blocks. Conversely, a valid
permutation for a treatment effect does not supply a sampling confidence
interval for an eigenvector. Field and Welsh (2007) show why the
theoretical validity of clustered-data bootstrap methods depends on the
underlying model; the implementations below are explicit empirical case
schemes rather than a universal clustered inference solution.

#### Learning the resampling law through multiplicities

Let $`U_1,\dots,U_m`$ be independent comparable sampling entities, with
each entity a list of original row indices and their attached
covariates. A draw selects $`m`$ indices independently and uniformly
with replacement. The multiplicities $`N_1,\dots,N_m`$ have a
multinomial distribution with total $`m`$ and cell probabilities
$`1/m`$. The expectation of each multiplicity is one, its variance is
$`1-1/m`$, and the covariance between different multiplicities is
$`-1/m`$. It follows that the sum of the multiplicities is fixed,
although their individual values fluctuate. The repeated entities are
not an error: the empirical distribution places probability mass on
observed entities and no mass on unobserved ones. Duplicating an entity
is how this distribution represents variability in the sample
composition.

If the data consist of scalar independent measurements, the resampled
sample mean is $`\bar y^*=m^{-1}\sum_i N_i y_i`$. Conditional on the
observed values, its expectation is $`\bar y`$ and its variance is
$`m^{-2}\sum_i(y_i-\bar y)^2`$, equivalently $`(m-1)s^2/m^2`$ with the
ordinary sample variance. This is an exact finite-empirical-distribution
calculation. It is not an assertion that the bootstrap variance is
exactly the population sampling variance for every finite sample. For
multivariate observations the same expression yields a covariance matrix
proportional to the empirical sample covariance. For a nonlinear
functional such as the ordered first eigenvector, the distribution
cannot be obtained simply by replacing the scalar mean with the
eigenvector in this identity. Each draw must refit the estimator.

The probability that one source entity is absent is $`(1-1/m)^m`$. By
linearity of expectation the expected number of distinct source entities
in a draw is $`m[1-(1-1/m)^m]`$. When $`m=6`$ this is approximately
3.991. Thus, even with six sampled block copies, the number of different
source blocks is usually nearer four. The independent G02 illustration
uses 999 attempts and gives an average of 3.986. This calculation helps
explain why a small trial may produce unstable spectra even if its
original matrix was full rank. Increasing the number of attempts reduces
Monte Carlo error, but it does not make the empirical block population
richer.

![Distribution of distinct source blocks. 999 independent NumPy draws of
six source blocks, with replacement.](figuresR07/v23_01.svg)

Distribution of distinct source blocks. 999 independent NumPy draws of
six source blocks, with replacement.

In a stratified bootstrap, this law is applied separately to each
stratum. If stratum $`h`$ contains $`m_h`$ sampling entities, each
attempt contains exactly $`m_h`$ selected copies from that stratum. This
preserves the observed cell counts, but only for the level declared as
the stratum. It conditions on those counts; it does not estimate
variation in treatment allocation proportions. For treatments
deliberately chosen in a controlled experiment, this often matches the
scientific question. For an observational study of the distribution of
crop varieties in a region, preserving the number in every variety would
instead condition away part of the population variation.

#### Hierarchy, sample size and the target mean

Consider a conceptual repeated-measures model
$`Y_{it}=\mu_t+B_i+E_{it}`$, where $`B_i`$ is a plot effect of variance
$`\sigma_B^2`$ and errors at the same plot may have additional
correlation. With independent errors of variance $`\sigma_E^2`$ and
equal numbers of visits $`q`$, the mean across $`m`$ plots and $`q`$
visits has variance $`\sigma_B^2/m+\sigma_E^2/(mq)`$. The naive
row-independent variance model would instead give
$`(\sigma_B^2+\sigma_E^2)/(mq)`$. Their difference is
$`(q-1)\sigma_B^2/(mq)`$. Positive plot heterogeneity is not divided by
the number of visits as though each visit were an independent plot.
Writing the intraclass correlation as
$`\rho=\sigma_B^2/(\sigma_B^2+\sigma_E^2)`$ gives the familiar
multiplier $`1+(q-1)\rho`$ for this simplified scalar mean. This
derivation assumes the specified additive model; it is not a universal
effective sample size formula for PCA, which depends on the joint
covariance and the sampling target.

In unbalanced longitudinal data, the mean over all records differs from
the mean of plot means. The former weights a plot according to its
observed visits, the latter gives each plot equal total weight. If
visits are missing because of crop failure, the difference can be
scientifically important. A unit bootstrap preserves each observed visit
pattern, but it does not repair informative missingness. When defining
an estimand, state whether an observation-level average, a unit-level
average, a common-occasion profile, or a model-estimated trajectory is
needed. In PCA the distinction appears not only in a scalar mean but
also in the covariance matrix between the response variables and the
geometry of profiles. A repeated plot with many measurements can
dominate row-level covariance; treating it as a cluster for resampling
does not automatically remove that dominance in the estimator itself.

#### What is fixed and what is refitted

A classical bootstrap fit in this module holds the response column
identities, transformation rule, analysis level, model formula if
present, and retained dimension fixed. Centers, scales, means and
adjusted means are estimated again from the resampled original-scale
records. The resampled profile geometry may change when the treatment
profiles change. In particular, taking the observed standardized
treatment profiles, drawing their rows, and running a new SVD is not the
same analysis: this would resample treatments instead of plots and would
omit the error in constructing those profiles. For a fixed collection of
varieties, all varieties may be retained in each attempt while their
underlying plot observations change. If a draw loses a required
treatment/time cell, the refit must not silently replace its profile
with a zero or a mean from another treatment.

A useful contrast is projection onto a frozen observed PCA. If $`Z^*`$
is constructed by applying reference centers and scales to new
observations, then $`T^*=Z^*V`$ measures uncertainty or variation
conditional on an established coordinate system. Refitting PCA
calculates $`V^*`$ and generally a different centering and scale. Both
are scientifically meaningful but they answer different questions. For
monitoring a reference crop population over time, fixed projections may
be precisely the desired target. For uncertainty in a variable’s
contribution to a sample-estimated PC, refitting is essential. The
original treatment effect and nuisance variation can also be represented
differently under a model-based parametric bootstrap; that method is not
implemented by this case-resampling API and should not be claimed in a
paper using it.

### Case A. Balanced and incomplete block experiments

The G02 table contains five treatment profiles, six blocks and four
generic unitless responses. It is a synthetic complete block trial with
one record for each treatment-by-block cell. G03 intentionally omits
five records. Its first five blocks each lack a different treatment; the
sixth has all five. These omissions are known features of the
constructed example, not decisions to discard unusual field
observations. The two datasets allow the reader to reason about sampling
support before performing any eigendecomposition.

In G02 each block includes all five treatments. If six exchangeable
source blocks are sampled, then every attempt contains 30 rows and six
newly labeled block copies. If the same block is drawn twice, its two
copies must receive different block identities. The observations in each
copy retain the original within-block associations between treatments. A
model with a block effect then treats the copies as separate sampled
blocks rather than merging them into a single fixed label with twice the
usual number of observations. The number of distinct source blocks,
however, remains recorded in the sampling map.

In G03, each selected copy contains four or five records. A draw can
therefore have between 24 and 30 records. The independent experiment
observed a range of 24–29 in 999 attempts. The absence of a 30-row draw
is not a contradiction: it requires all six sampled blocks to be the
complete block, an event with probability $`(1/6)^6`$. Likewise, if all
six draws are the same incomplete block, one treatment disappears. The
five disjoint events of selecting only B1, only B2, and so forth through
B5 have total probability $`5/6^6`$, about 0.000107. Under the stated
G03 incidence structure, selecting any two different source blocks
includes all five treatments and provides overlap sufficient for the
additive treatment/block design graph to be connected. The probability
of full support is thus very high but not exactly one. The finite pilot
had full support and full additive rank in every attempt; it does not
prove that all possible attempts succeed.

![Number of rows under block-copy sampling of
G03.](figuresR07/v23_02.svg)

Number of rows under block-copy sampling of G03.

![Original treatment support and additive-design rank, G03. Independent
diagnostic, not a pcaLab refit.](figuresR07/v23_03.svg)

Original treatment support and additive-design rank, G03. Independent
diagnostic, not a pcaLab refit.

The additive model has an intercept, four treatment contrast columns and
five contrasts for the six distinct block copies, for a target rank of
ten. Full rank of this explicit matrix is a necessary check for the
chosen adjusted-means model; it does not ensure numerical stability of
every subsequent covariance calculation. A fitted profile can still
become constant or have insufficient rank for the specified number of
components. A robust analysis plan must count these cases as failed
attempts when the contract requires rejection. The source-code rule
retains each attempt in the ledger. It does not draw until it
accumulates a desired number of valid fits. This matters in G03 because
draws losing treatments are precisely those in which the resampling law
reveals a weakness of support.

For teaching, begin with G02 and the `individual` analysis level. Run
one map, inspect the source labels, and verify that the same source
block carries the complete treatment set in every copy. Then change the
level to `means`, which produces a profile for each of the five
treatments. Finally, use the incomplete dataset and `adjusted_means`
with an explicit additive model. The latter requires the appropriate
optional model backend. The example code below leaves the adjustment
optional and does not pretend that a successful
[`try()`](https://rdrr.io/r/base/try.html) is a scientifically valid
estimate. The analyst must inspect the result, including the model
formula and margin policy from which treatment profiles are derived.

\
`g`` ``<-`` ``read_r07``(``"G02"``)`\
`x`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)``]``,`\
`              observation_id``=``g``$``observation_id``, metadata``=``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`d`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``x``, treatment``=``"trt"``, block``=``"block"``, design``=``"RCBD"``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``x``,``d``,level``=``"means"``,scale``=``TRUE``,ncomp``=``2``)`\
`p`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"block"``,confirm``=``TRUE``)`\
`s`` ``<-`` `[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(``p``,seed``=``2301``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``s``$``map``)``==``30L``, `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``s``$``map``$``sampling_copy``)``)``==``6L``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``s``$``map``$``sampling_copy``)``==``5L``)``,`\
`          ``!`[`anyDuplicated`](https://rdrr.io/r/base/duplicated.html)`(``s``$``map``$``observation_id``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``audit``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``s``$``map``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``p``,nboot``=``49``,seed``=``2302``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``b``$``ledger``)``==``49L``,``b``$``n_valid``==`[`sum`](https://rdrr.io/r/base/sum.html)`(``b``$``ledger``$``status``==``"valid"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``b``$``ledger``$``status``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``b``$``ledger``$``reason``[``b``$``ledger``$``status``!=``"valid"``]``)`

#### Model-based interpretation of the incomplete block result

Imagine a researcher who claims that treatment T1 is comparatively rich
in two nutrients after inspecting a PCA of unadjusted means. If T1 is
absent from a block with systematically high responses, its crude mean
can be smaller even if the additive treatment effect is identical.
Adjusted means based on a suitable model remove the particular nuisance
contribution associated with the represented blocks, subject to the
model assumptions and estimability. Recomputing them in every resample
propagates variation in the estimation of those block effects. In a
complete balanced block experiment the difference between adjusted and
simple means may vanish under an additive model with equal marginal
weights, but the methods remain different statistical procedures when
balance fails. No bootstrap alignment can fix a biased target created by
inappropriate aggregation.

For a conditional question about a fixed set of six blocks, drawing
whole blocks is not automatically the right law: the sampling model is
exchangeable blocks, not conditioning on their exact identities.
Sampling plots within every block-by-treatment combination also fails
when there is exactly one plot in each cell. A degeneracy rejection is
valuable here; it says that the desired empirical variation is not
available within those strata. One might instead need residual or
model-based simulation preserving the actual layout, an analysis under
the randomization design, or a different inference goal. These
alternatives require new methodology and validation. The design-aware
case bootstrap is not to be presented as a replacement for all of them.

### Case B. Repeated measurements of crop growth

The G06 synthetic data consist of 12 plots, four per treatment, with
five visits for each plot. The data record 60 rows of four agronomic
responses. The scientific contrast is between variation in longitudinal
trajectories of independently sampled plots and variation among
individual records. The unit bootstrap stratifies the plot sampling by
treatment when that is the between-unit factor; a selected plot carries
its entire observed sequence. A repeated copy gets a new plot identifier
while preserving its time labels and measurement values. The example
does not assume temporal independence of the five visits.

![Distributions of the scalar mean yield under stratified unit sampling
and row IID. The latter is a deliberately inappropriate contrast for
this longitudinal structure.](figuresR07/v23_04.svg)

Distributions of the scalar mean yield under stratified unit sampling
and row IID. The latter is a deliberately inappropriate contrast for
this longitudinal structure.

For the chosen scalar average over the equally observed visits, the
empirical standard deviations across the 999 attempts were 0.158634 t/ha
for stratified plot sampling and 0.156384 t/ha for unstratified row IID.
These particular values are close. That is not evidence that row
resampling is legitimate. Two factors change at once: dependence within
plots is preserved in one scheme, and treatment proportions are fixed in
that scheme but not in the other. Variation across treatment means
contributes to the unstratified row law. It is possible for one effect
to offset the other in a particular dataset. A useful classroom
extension is to compare stratified rows with stratified plots and then
separately change the treatment-count policy. Keep the target mean
identical and record both design changes. Neither comparison directly
estimates PCA uncertainty until the full PCA is refitted in the draws.

![One source plot and an overlapping duplicate copy. A new identifier is
needed even when the trajectory values are
identical.](figuresR07/v23_05.svg)

One source plot and an overlapping duplicate copy. A new identifier is
needed even when the trajectory values are identical.

In this experiment the independently sampled unit is the plot. If all
five visits are taken as independent active rows, the PCA itself is a
description of the combined variation across plots and time; a bootstrap
of units can express uncertainty for that row-level estimator under the
specified unit law. If the scientific target is between-plot
heterogeneity at a fixed phenological stage, instead construct that
profile before PCA or use a structured method. Do not change from one
target to another simply because it yields a narrower interval. The
design-aware bootstrap supports a fixed classical PCA geometry;
structured-effect fits require a separate method. Refer to chapters 13
and 16 for design and effect decomposition before attempting a combined
longitudinal model.

\
`g`` ``<-`` ``read_r07``(``"G06"``)`\
`x`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``,``"height_cm"``,``"leaf_N_g_kg"``,``"leaf_P_g_kg"``)``]``,`\
`              observation_id``=``g``$``observation_id``, metadata``=``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"plot"``,``"day"``)``]``)`\
`d`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``x``,``"trt"``,design``=``"repeated"``,unit``=``"plot"``,time``=``"day"``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``x``,``d``,level``=``"individual"``,ncomp``=``2``,scale``=``TRUE``)`\
`wrong`` ``<-`` `[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,confirm``=``TRUE``)``,silent``=``TRUE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``wrong``,``"try-error"``)``)`\
`p`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"unit"``,confirm``=``TRUE``)`\
`s`` ``<-`` `[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(``p``,seed``=``2303``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``s``$``map``)``==``60L``, `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``s``$``map``$``sampling_copy``)``)``==``12L``,`\
`          `[`all`](https://rdrr.io/r/base/all.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``s``$``map``$``sampling_copy``)``==``5L``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``s``$``data``$``metadata``$``plot``,``s``$``data``$``metadata``$``day``)``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``p``,``49``,seed``=``2304``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``b``$``ledger``)`

Inspect the table of plot copy and occasion. Each new plot should
contain each intended visit once, even if its source plot was selected
more than once. Do not compare values row by row with the original input
order because the resampled sequence is a list of copied units. Join
using `source_observation_id` or `source_row` and independently verify
the identifier correspondence. These keys also matter if one wishes to
examine an influential plot. A bootstrap replicate is not an anonymized
independent field observation; it is a rearrangement of the data under a
specified law. Keep its provenance intact to avoid inadvertently
reporting it as a new measurement.

### Case C. Split plots and an intentionally rejected plan

In the G05 teaching experiment, the water regime is assigned to the
whole plot and cultivar to its subplots. Each block contains a whole
plot for each water regime. Each whole plot contains three cultivar
subplots. The eight whole plots are not 24 independent water-regime
replicates. Sampling the subplots alone would break the dependence among
the three cultivar observations that share a water assignment. Sampling
whole plots within block and water strata would be structurally
appropriate only if there were independent replicated whole plots within
each such stratum. Here there is exactly one, so resampling one of one
merely returns the same whole plot. The code rejects this degenerate
scheme rather than emitting an apparent zero uncertainty for the water
factor.

A block bootstrap of the entire three-by-two arrangement can be
considered if the blocks are defensibly exchangeable sampled entities.
It preserves each water/cultivar combination within a block copy, and
duplicate whole plots and subplots receive fresh identifiers. This
remains a conditional description of how the chosen classical PCA
estimator varies under resampling blocks. It does not create a separate
split-plot hypothesis test for the water or cultivar effects. Such a
test would require an appropriate error structure and null resampling
scheme. A fixed-block experiment may need something different again.

The negative test is as important as a positive example. When a software
function stops with a diagnostic about a degenerate stratum, the student
should verify the incidence matrix and then explain why the error is
scientifically appropriate. One must not remove the block or water
metadata from the design to circumvent the diagnostic. Doing so changes
the scientific sampling law. Similarly, it is not acceptable to multiply
the data by copying an identical whole plot in the original dataset to
make the reported unit count two. Replication is a property of the
experimental design and the independent sampling process, not of the
number of copied rows. If genuinely independent replicate whole plots
exist, their identities should be available in field records before the
analysis starts.

\
`g`` ``<-`` ``read_r07``(``"G05"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``g``)``)`\
`# Construct distinct IDs from the declared block, water and cultivar layout.`\
`g``$``wp_copy`` ``<-`` `[`interaction`](https://rdrr.io/r/base/interaction.html)`(``g``$``block``,``g``$``water``,drop``=``TRUE``)`\
`g``$``subplot_copy`` ``<-`` `[`interaction`](https://rdrr.io/r/base/interaction.html)`(``g``$``block``,``g``$``water``,``g``$``cultivar``,drop``=``TRUE``)`\
`x`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``,``"height_cm"``,``"leaf_N_g_kg"``,``"leaf_P_g_kg"``)``]``,`\
`              observation_id``=``g``$``observation_id``, metadata``=``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"block"``,``"water"``,``"cultivar"``,``"wp_copy"``,``"subplot_copy"``)``]``)`\
`d`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``x``,`[`c`](https://rdrr.io/r/base/c.html)`(``"water"``,``"cultivar"``)``,block``=``"block"``,design``=``"split_plot"``,`\
`                unit``=``"subplot_copy"``,whole_plot``=``"wp_copy"``,whole_plot_factors``=``"water"``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``x``,``d``,level``=``"individual"``,ncomp``=``2``)`\
`wrong`` ``<-`` `[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"whole_plot"``,confirm``=``TRUE``)``,silent``=``TRUE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``wrong``,``"try-error"``)``)`\
`p`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"block"``,confirm``=``TRUE``)`\
`s`` ``<-`` `[`pca_boot_sample`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)`(``p``,seed``=``2305``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``s``$``map``)``==``24L``,`[`all`](https://rdrr.io/r/base/all.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``s``$``map``$``sampling_copy``)``==``6L``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``s``$``design``$``audit``)`

#### Failure accounting as a research outcome

The attempt ledger is a scientific artifact. Suppose 999 draws are
requested and 45 fail at model refitting, another 14 are geometrically
valid but cannot be matched under the intended rules, and 200 more have
an ambiguous first eigenaxis. The remaining 740 draws are not simply an
ordinary bootstrap sample of size 740 from the original empirical law.
They are the subset satisfying a sequence of selection criteria. If the
rejected cases correspond to unusual treatment profiles or a loss of
rank, this conditional distribution may be appreciably different from
the distribution one would obtain if the statistic were always defined.
The ratio of 740 to 999 is part of the result. Preserve the separate
counts and failure causes for readers who need to interpret the
percentile summaries in chapter 25. The numerical illustration here is
hypothetical, not a result of G02 or G03.

An error can occur before a sample map is formed, after a map is formed
but before an eigendecomposition succeeds, or during later alignment. A
useful diagnostic is to inspect the distribution of draw sizes and
original unit counts among failures, rather than pooling all failures
into one category. When a warning from a backend is treated as a failed
refit, the ledger records the reason. This conservative policy is
preferable to silently accepting a questionable result, but it may
suppress useful information in a case where the warning is harmless. The
correct follow-up is to diagnose the backend and document its status,
not to remove the warning handler or declare all warning draws valid. A
different policy would require a change of method and independent
validation.

A computational infrastructure failure is not a failed biological
resampling draw. A disconnected worker, absent package version, or
exceeded task-result budget can interrupt the execution rather than
returning a complete ledger. Such an interrupted run does not justify
treating every missing attempt as a statistical failure. Save the
intended seed and run configuration, correct the infrastructure, and
repeat the complete planned experiment with the same settings. When
comparing sequential and parallel execution, distinguish equal random
streams, equal attempt statuses, and numerically equivalent fitted
results. Small differences caused by BLAS or floating-point
implementations may be acceptable under a predetermined numerical
tolerance; an unexplained difference in sampled units or failure
statuses is a different problem.

#### A production plan for resampling in agricultural research

Before the final analysis, freeze the design audit and an input-data
checksum. Identify the group of fields, farms, seasons, blocks or plants
from which exchangeability is assumed. State the level of the classical
PCA and justify scaling in light of the agronomic responses. Specify the
fixed dimension and distinguish it from a model selection procedure that
is itself rerun inside a resample. A trial with five treatment means
cannot identify five independent centered directions; the rank limit of
four remains even if a large number of bootstrap attempts is requested.
For small strata, inspect the empirical support. A larger attempt count
improves simulation accuracy only if the bootstrap is informative in the
first place.

Set the seed and plan the attempt count before looking at selection
frequencies. A short smoke test of 49 draws can detect incorrectly named
variables, a missing dependency, an incompatible design, or an oversized
result object. It cannot establish reliable percentile limits under the
default requirement of at least 100 eligible draws. A final count should
be chosen in relation to the smallest eligible fraction anticipated and
the desired precision of tail quantiles. For example, if only half the
attempts can identify a target, requesting 200 attempts may leave fewer
than 100 valid values in a substantial fraction of repetitions. Simply
increasing the number of attempts will not solve an identifiability
problem that arises from a near tie in the reference spectrum.

Parallelism is an implementation choice, not a new statistical
procedure. The package preassigns attempt seeds and uses an explicit
worker configuration. To check reproducibility, compare one and two
local processes with the same RNG kind and seed, on the same R
installation. Test the sampled identifiers before examining fitted
quantities. Record elapsed time and object size separately; the sum of
task-result sizes is not peak memory, and multiple workers may each hold
input objects. Do not retain complete fits when only the summary
geometry is required, but understand that certain later procedures may
need full fitted objects. The choice of whether to keep projected
subspaces should also be recorded because it changes the contents of the
resulting object, not the statistical sampling law.

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`p`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,confirm``=``TRUE``)`\
`a`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``p``,``19``,seed``=``2310``,control``=`[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``workers``=``1``)``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``p``,``19``,seed``=``2310``,control``=`[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``workers``=``1``,batch_size``=``5``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(``a``$``ledger``,``b``$``ledger``)``,`[`identical`](https://rdrr.io/r/base/identical.html)`(``a``$``maps``,``b``$``maps``)``)`\
`# Optional separately on a validated installed package:`\
`# c <- pca_boot_design(p,19,seed=2310,control=pca_boot_control(workers=2))`\
`# Compare maps and ledger before comparing eigenvalues with all.equal().`

The small examples must be reported as demonstrations, not definitive
inferential runs. The code is written for local execution, with
`confirm=TRUE` indicating a hypothetical sampling assumption appropriate
to the synthetic exercise. For real data the same argument should not be
copied without a substantive justification. If the analyst lacks the
field protocol, block membership records, or information about missing
plots, the appropriate action may be to report descriptive PCA only
until those records have been recovered. This is a more informative
result than an interval with an unjustified sampling denominator.

#### A distinct problem: unequal cluster sizes and observational weights

An analyst comparing farms may observe several soil samples in a large
farm and only one or two in a small farm. The case bootstrap of farms
draws the complete observed collection from each selected farm. A
row-based estimator of the covariance of all soil samples then weights
large sampled collections more strongly than small ones. In contrast, a
covariance of farm-average profiles gives every farm one active row.
Neither weighting convention is automatically correct. The first
describes a population of sampled measurements under a size-weighted
law; the second is more directly concerned with heterogeneity between
farms. If farm size and soil properties are associated, these two
population targets can differ substantially. The analyst must define the
scientific estimand before choosing the bootstrap scheme, and the
original sampling design may itself require weights or a survey method
not covered by this implementation.

For an arithmetic mean over records with unequal cluster sizes $`q_i`$,
the resampled mean is a ratio of random totals,
$`\sum_i N_i q_i\bar y_i/\sum_i N_iq_i`$. It is not the simple average
of the sampled cluster means. Its conditional expectation is generally
not exactly the observed ratio because the denominator fluctuates with
the multiplicities. For covariance PCA the issue is even more involved:
the means, cross products and scale estimates are all nonlinear
functions of the sample composition. Therefore one should not calculate
independent intervals for a matrix of farm means and substitute them
into an observed correlation matrix. The full estimator must be
recomputed from the copied records under its declared weighting and
aggregation rule. In pcaLab, the `weighted_means` level propagates the
original observation weights to their sampled copies, which is different
from an implementation that re-estimates inverse-variance weights from a
new model at each draw. If the latter is the scientific target, a
different pipeline and its validation are necessary.

For data collected by multiple teams, a laboratory batch or instrument
may induce correlated errors across otherwise distinct plots. If these
technical clusters cross the field blocks or treatments, resampling
whole field units alone may fail to represent the measurement process.
Do not force the design into a supported nesting pattern by relabeling
crossed entities. Identify the hierarchy that belongs to the sampling
problem, evaluate whether the estimator needs to propagate both levels
of uncertainty, and document unsupported dependencies. A useful data
contract includes provenance for calibration and technical replicates
even when those fields are supplementary rather than active PCA columns.
The analysis can then be revised when a suitable multilevel measurement
model becomes available.

Finally, distinguish weights used to build a treatment profile from
weights used to define a sampling law. A copied observation may inherit
its original analytical weight while all eligible sampling units in a
stratum are drawn uniformly. A probability-proportional-to-size sampling
design would require its own selection probabilities and variance
estimation strategy. The existence of a weights argument in the profile
estimator is not evidence that a complex survey bootstrap is
implemented. Report the empirical law accurately and avoid transferring
confidence claims from a simple case bootstrap to a stratified
unequal-probability design.

### Exercises with worked solutions

**Exercise 1.** Six exchangeable blocks are resampled six times with
replacement. Find the expected number of distinct source blocks and the
probability that block B1 is never selected. Explain why six sampled
copies do not imply six distinct blocks.

**Solution.** The probability that B1 is absent is $`(5/6)^6`$,
approximately 0.3349. Each block’s indicator of presence has expectation
$`1-(5/6)^6`$. Summing the six expectations gives 3.990612. The total
multiplicity is always six, but several copies can come from the same
source block. A duplicated source block is not another independent
observation in the original field study. The map must preserve both the
source and new identities.

**Exercise 2.** A study includes eight plots, each observed on five
dates. Under a simple random-intercept model, the plot effect variance
is 4 and the independent error variance is 1. Compare the variance of
the grand mean with the row-independent approximation.

**Solution.** The first term is $`4/8=0.5`$ and the second is
$`1/40=0.025`$, giving 0.525. The row-independent approximation uses
$`5/40=0.125`$. Their ratio is 4.2, equal to $`1+(5-1)0.8`$. The
discrepancy stems from the shared plot effect. This example does not
imply that all multivariate metrics have the same inflation factor;
different directions can have different within- and between-unit
covariance.

**Exercise 3.** A G03 draw contains six copies of B1 and no other source
block. Does the sampled block factor have six levels? Is the T1
treatment profile estimable by the original full treatment model?

**Solution.** The copied block IDs are six distinct levels, because each
copy is relabeled. The T1 treatment is absent in B1 and therefore absent
in the draw. Relabeling does not create missing treatment observations.
The original target cannot be estimated for the full treatment set; the
analysis must retain the failed attempt. All five analogous
incomplete-block-only events occur with total probability $`5/6^6`$
under uniform block resampling.

**Exercise 4.** In the split-plot example, one whole plot exists in each
block-by-water stratum. A colleague suggests setting the stratum to
water alone. Why is that not an equivalent correction of the error?

**Solution.** It would allow whole plots from different blocks to be
drawn together independently and alter how block-level dependence is
preserved. The target changes from conditional within-block empirical
sampling to a different law. A block-copy scheme preserves block
relationships if a population of exchangeable blocks is defensible; a
model-based method might be needed for a fixed-block target. Neither
follows automatically from changing a grouping variable to make an error
disappear.

**Exercise 5.** A final analysis requests 500 attempts, 485 refits
succeed, 480 alignments succeed and 385 first axes are eligible. The
interval requires at least 100 values and an eligible fraction of 0.8 of
attempts. Should the interval be reported under that rule?

**Solution.** The eligible count is 385, but the fraction of all
attempts is 0.77, below 0.8. The interval is suppressed even though the
fraction among aligned draws is about 0.8021 and the count exceeds 100.
This is precisely why the denominator must be fixed at all attempts for
the sufficiency decision. The analyst should report the descriptive
summaries and the failure and ambiguity counts, then consider whether a
stable subspace answers the scientific question better than the axis.

### Reporting checklist for this chapter

The methods section should specify the sampling entities and their
strata, the population to which resampling refers, the fixed model and
processing decisions, the number of attempted draws, the handling of
failed refits, the seed and computational environment, and any optional
dependency used in adjusted means. The results section should report
both the valid fraction and the eligibility relevant to the target
statistic. Report the number of unique source units only as a diagnostic
of the empirical law; do not add it to the number of copied units or
imply it is the number of independent replicated field trials. A
supplementary sampling-map example can communicate the hierarchy much
more clearly than a verbal claim that a bootstrap was design-aware.
Continue to chapter 24 for alignment, chapter 25 for conditional
variable summaries and chapter 26 for selection frequency. The original
empirical dataset remains the evidential basis; the resamples only
express variation under the stated law.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see
`v03-dimension-inference-bootstrap-stability` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Field, C. A., & Welsh, A. H. (2007). Bootstrapping clustered data.
*Journal of the Royal Statistical Society: Series B*, 69(3), 369–390.
[DOI](https://doi.org/10.1111/j.1467-9868.2007.00593.x).
