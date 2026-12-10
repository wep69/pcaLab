# Experimental design, units and exchangeability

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

![Experimental design and exchangeability: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_13.svg)

Experimental design and exchangeability: scientific teaching
infographic, diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

Randomization identifies the experimental unit, not the number of rows
in a spreadsheet. For a split-plot irrigation by cultivar trial,
irrigation is allocated to whole plots and cultivar to subplots.
Repeated leaf measurements within a plot are not independent replicates.
Record treatment factors, blocks, unit identifiers, whole plots and time
according to the actual design; an audit can check consistency but
cannot recover how randomization was performed.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on experimental design, units and
exchangeability; the integrated workflow is in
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

### A small verification: Count units, not measurement rows

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``plot``=``1``:``6``, day``=``1``:``3``)`\
`m``$``trt`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``)``, each``=``3``)``[``m``$``plot``]`\
[`c`](https://rdrr.io/r/base/c.html)`(``rows``=`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``, units``=`[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``m``$``plot``)``)``)`

### Applied agronomy exercise

Build a complete block example and remove one observed cell. Inspect
which parts of the design audit change. Compare the effect of recording
repeated dates with unique plot identifiers versus incorrectly assigning
a new unit identifier on each date. An audit warning should trigger a
review of the experiment, not an automatic repair.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

A valid data contract is necessary but insufficient for valid inference.
Attaching a design after a fit does not retrospectively make row-wise
resampling appropriate. Upgrading a serialized fit preserves estimates
and cannot certify historical computations.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_design()`

Records the experimental structure without fitting a model or
establishing exchangeability. No observations are deleted.

\
[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``data``, ``treatment``, block ``=`` ``NULL``,`\
`  design ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"CRD"``, ``"RCBD"``, ``"factorial"``, ``"split_plot"``, ``"repeated"``, ``"custom"``)``,`\
`  unit ``=`` ``NULL``, time ``=`` ``NULL``, fixed ``=`` ``treatment``, random ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``)``,`\
`  within ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``)``, nested ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``, crossed ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``,`\
`  replicate ``=`` ``NULL``, whole_plot ``=`` ``NULL``, whole_plot_factors ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``x``, ``...``)`

- **data:** A pca_data contract or metadata data frame with unique
  observation_id keys.

- **treatment:** Names of categorical treatment columns; numeric labels
  are treated as levels, not continuous effects.

- **block:** Optional block column.

- **design:** Design label: completely randomized (CRD), randomized
  complete block (RCBD), factorial, split-plot, repeated measures or
  custom.

- **unit:** Optional column with globally unique experimental-unit
  labels (repeated rows of a unit share its label). If absent,
  observation identifiers are assumed to identify units, and this
  assumption is flagged.

- **time:** Optional finite numeric, Date or ordered-factor time column.

- **fixed,random:** Names of disjoint fixed and random factors. Each
  treatment factor must be declared in one of these.

- **within:** Treatment factors permitted to vary within experimental
  units.

- **nested:** Named list mapping globally identified child levels to one
  or more parent columns. Qualify reused child labels by their parents
  before constructing the contract.

- **crossed:** List of character vectors of declared crossed factors.
  Missing observed combinations are flagged.

- **replicate:** Optional replicate label, constant within unit. Labels
  do not establish independence.

- **whole_plot:** Optional globally identified whole-plot column.
  Subplot units must belong to one whole plot.

- **whole_plot_factors:** Treatment factors assigned at whole-plot
  level.

- **x:** A design contract.

- **…:** Unused.

**Returns:** A versioned S3 pca_design object with keyed metadata,
factor declarations, unit identifiers and an audit. Print returns the
object invisibly.

Cell counts are based on observed levels only; entirely absent planned
levels require a separate design manifest. Unit balance is based on
counts of distinct declared units per cell, not numbers of measurements.
Multiple rows at a unit/time/within-treatment occasion are flagged as
potential subsampling or pseudoreplication. Equal counts do not
establish independence, randomization, estimability or orthogonality.
The split-plot contract records whole-plot assignments but does not
select the error stratum or generate permutations. A time-varying
treatment must be declared in within. The contract does not modify the
existing PCA or ASCA engines.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` ``letters``[``1``:``6``]``,`\
`  trt ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, ``3``)``, block ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, each ``=`` ``2``)``)`\
[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``, ``"trt"``, block ``=`` ``"block"``, design ``=`` ``"RCBD"``)`\
\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` ``letters``[``1``:``8``]``,`\
`  plot ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``4``, each ``=`` ``2``)``, trt ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, each ``=`` ``4``)``,`\
`  day ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``30``)``, ``4``)``)`\
[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``, ``"trt"``, unit ``=`` ``"plot"``, time ``=`` ``"day"``, design ``=`` ``"repeated"``)`\
\
`m`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``A ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"low"``, ``"high"``)``, B ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"dry"``, ``"wet"``)``, rep ``=`` ``1``:``2``)`\
`m``$``observation_id`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"p"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``)`\
[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``[``-``1``, ``]``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, design ``=`` ``"factorial"``,`\
`  crossed ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``)``)`

#### `pca_validate_design()`

Rebuilds the contract to detect stale or noncanonical fields and
optionally checks metadata by observation identifier.

\
[`pca_validate_design`](https://wep69.github.io/pcaLab/reference/pca_validate_design.md)`(``object``, data ``=`` ``NULL``)`

- **object:** A pca_design object.

- **data:** Optional keyed metadata or pca_data object to check for
  matching keys and metadata values. Extra metadata columns are allowed.

**Returns:** The unchanged object invisibly; errors on invalid or
incompatible inputs.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` ``letters``[``1``:``4``]``, trt ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``, ``2``)``)`\
`d`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``, ``"trt"``)`\
[`pca_validate_design`](https://wep69.github.io/pcaLab/reference/pca_validate_design.md)`(``d``)`\
[`pca_validate_design`](https://wep69.github.io/pcaLab/reference/pca_validate_design.md)`(``d``, ``m``[``4``:``1``, ``]``)`\
`x`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(`[`matrix`](https://rdrr.io/r/base/matrix.html)`(``1``:``8``, ``4``)``, observation_id ``=`` ``letters``[``1``:``4``]``, metadata ``=`` ``m``)`\
[`pca_validate_design`](https://wep69.github.io/pcaLab/reference/pca_validate_design.md)`(``d``, ``x``)`

#### `pca_design_audit()`

Returns observed cell counts, unit counts, occasion counts, layout
diagnostics and dependence flags. Exchangeability remains unassessed.

\
[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(``object``)`

- **object:** A pca_design object.

**Returns:** A list of audit summaries. row_iid_blocked_by_structure
flags declared dependence or design constraints; even if false, it does
not certify row independence.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` ``letters``[``1``:``6``]``, trt ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``2``, ``3``)``)`\
[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``, ``"trt"``)``)``$``treatment_cells`\
`m``$``block`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, each ``=`` ``2``)`\
[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``[``-``1``, ``]``, ``"trt"``, ``"block"``, ``"RCBD"``)``)``$``block_cells`\
`m``$``plot`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, each ``=`` ``2``)``; ``m``$``trt`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, each ``=`` ``2``)`\
[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``, ``"trt"``, unit ``=`` ``"plot"``)``)``$``potential_pseudoreplication`

#### `pca_attach_design()`

Attach an experimental design to a classical fit without refitting.

\
[`pca_attach_design`](https://wep69.github.io/pcaLab/reference/pca_attach_design.md)`(``fit``, ``design``, data ``=`` ``NULL``)`

- **fit:** A classical pca_fit object.

- **design:** A validated pca_design object.

- **data:** Optional pca_data contract, required if the original fit was
  not constructed from one. The raw matrix must exactly match the stored
  fit.

**Returns:** A copy with keyed contracts attached; no inference is
performed.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt ``=`` ``iris``$``Species``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``, metadata ``=`` ``m``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``d``, ncomp ``=`` ``2``)`\
[`pca_attach_design`](https://wep69.github.io/pcaLab/reference/pca_attach_design.md)`(``f``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``)`\
[`pca_attach_design`](https://wep69.github.io/pcaLab/reference/pca_attach_design.md)`(`[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``d``$``data``, ncomp ``=`` ``2``)``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)``, ``d``)`\
`m`` ``<-`` ``m``[``150``:``1``, ``]``; `[`pca_attach_design`](https://wep69.github.io/pcaLab/reference/pca_attach_design.md)`(``f``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``m``, ``"trt"``)``)`

#### `pca_object_audit()`

Inspect compatibility of a stored PCA fit.

\
[`pca_object_audit`](https://wep69.github.io/pcaLab/reference/pca_object_audit.md)`(``fit``)`

- **fit:** A pca_fit object (including legacy S3 fits).

**Returns:** A list of structural issues, backend callbacks and
migration status.

Structural checks do not establish numerical validity or safe loading of
untrusted serialized objects. Automatic migration is limited to
classical and incremental fits with the known layout; other methods
require review.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_object_audit`](https://wep69.github.io/pcaLab/reference/pca_object_audit.md)`(`[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, ncomp ``=`` ``2``)``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``)``; ``f``$``schema_version`` ``<-`` ``NULL``; ``f``$``version`` ``<-`` ``"0.1.0"`\
[`pca_object_audit`](https://wep69.github.io/pcaLab/reference/pca_object_audit.md)`(``f``)`\
[`pca_object_audit`](https://wep69.github.io/pcaLab/reference/pca_object_audit.md)`(`[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, method ``=`` ``"incremental"``, ncomp ``=`` ``2``)``)`

#### `pca_upgrade_fit()`

Explicitly upgrade the schema of a compatible legacy fit.

\
[`pca_upgrade_fit`](https://wep69.github.io/pcaLab/reference/pca_upgrade_fit.md)`(``fit``)`

- **fit:** A classical or incremental pca_fit object.

**Returns:** A copy with schema metadata added. Numerical fields and
creation version are preserved, including historical inference (not
revalidated).

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, ncomp ``=`` ``2``)`\
[`pca_upgrade_fit`](https://wep69.github.io/pcaLab/reference/pca_upgrade_fit.md)`(``f``)`\
`f``$``schema_version`` ``<-`` ``NULL``; ``f``$``version`` ``<-`` ``"0.1.0"`\
`g`` ``<-`` `[`pca_upgrade_fit`](https://wep69.github.io/pcaLab/reference/pca_upgrade_fit.md)`(``f``)``; `[`identical`](https://rdrr.io/r/base/identical.html)`(``f``$``scores``, ``g``$``scores``)`\
`h`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, method ``=`` ``"incremental"``, ncomp ``=`` ``2``)`\
[`pca_upgrade_fit`](https://wep69.github.io/pcaLab/reference/pca_upgrade_fit.md)`(``h``)`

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

## Part I. Randomization, replication and the object of inference

### The design is the history of the intervention

An experimental design is not simply a grouping variable attached to a
matrix of responses. It specifies the units eligible to receive
treatments, the rule that assigned treatments, the restrictions imposed
on randomization, the measurement process and the scope of the resulting
comparisons. Multivariate observations do not remove these requirements.
A matrix can contain height, yield, nutrient concentrations, water use
and soil characteristics for many plots; principal components summarize
patterns in those observations, but the experimental allocation
determines whether and how treatment comparisons can support scientific
conclusions. The purpose of
[`pca_design()`](https://wep69.github.io/pcaLab/reference/pca_design.md)
is to encode the structure needed to make these distinctions explicit.
The object is a declaration with internal checks, not an independently
verified reconstruction of randomization.

A row is an observed response vector. An experimental unit is the
smallest entity to which a particular treatment is independently
assigned under the protocol. A sampling unit is an entity selected from
a population under a sampling process; it can coincide with the
experimental unit but need not. A measurement unit is the entity on
which an observation is made. For an irrigation experiment, a valve may
control a whole plot, a cultivar may be assigned to subplots within the
irrigated area, and several leaves may be sampled within each subplot.
There is no single number of independent replicates that applies
automatically to all factors. Irrigation has whole-plot replication,
cultivar has subplot replication conditional on the layout, and leaf
readings contribute information about the subplot response. Counting
every leaf as an independent irrigation replicate is pseudoreplication.

The analysis unit and target population must be stated together. A study
of plot-level yield among a finite collection of varieties can treat
varieties as fixed treatment levels, whereas a breeding program
interested in a wider population of genotypes might choose a different
model and target. A block may represent a fixed location on one field or
a sample of blocks from a larger environmental population. Resampling
blocks is motivated by the second interpretation under suitable
exchangeability, not merely by the existence of a column named `block`.
The distinction matters when discussing uncertainty: repeated
measurement of the same collection of blocks does not automatically
quantify variation across new environments. A formal declaration of
fixed and random groups is necessary, but the scientific justification
comes from the study and not from a software default.

The simplest completely randomized design assigns treatment labels to
independent units without restriction, subject to the specified
replication counts. In a randomized complete block design, randomization
occurs within blocks; each block is designed to contain each treatment.
Completeness describes the planned incidence, not necessarily the
observed incidence after crop failure or missing measurements. A
factorial design assigns combinations of factors and allows main effects
and interactions to be defined. A split-plot design adds a hierarchy of
assignment: one factor is allocated to whole plots and another to
subplots. A repeated-measures design adds multiple observations over
time on the same unit. These structures may overlap in a real
experiment. The package’s supported design labels are convenient
contracts, not exhaustive substitutes for a design-specific mixed model
or randomization analysis.

### Matrix representation and exchangeability

Let $`Y`$ be the $`n\times p`$ response matrix. A design matrix $`H`$
encodes the intercept, treatment contrasts and other specified effects.
A simple additive multivariate linear model can be written as

``` math
Y=HB+E,
```

where $`B`$ contains regression coefficients for all responses and $`E`$
is the residual matrix. An ordinary PCA of $`Y`$ ignores $`H`$ in
estimation of its directions. Coloring the resulting scores by treatment
visualizes the observed association with the treatment labels. Fitting a
model to obtain adjusted means or effect matrices changes the operation:
the model estimates specific functions of $`B`$ or decomposes variation
into components defined by $`H`$. The design matrix and the error
structure determine how those estimates may be interpreted. Neither a
projection of observed responses nor a decomposition of fitted values
automatically provides valid hypothesis tests.

For a fixed design, a convenient idealization assumes the rows of $`E`$
are independent with common multivariate covariance $`\Sigma`$. In that
case $`\operatorname{Cov}(\operatorname{vec}(E))=\Sigma\otimes I_n`$
under column-wise vectorization. If residual dependence exists within
blocks or units, a separable illustrative representation is
$`\Sigma\otimes K`$ for a row covariance matrix $`K`$. This
representation is not the only possible dependence model, but it makes
the key point clear: row dependence cannot be inferred from the number
of active columns or the sample covariance of the responses alone. The
same $`n`$ observed response vectors may contain very different amounts
of independent information under different $`K`$.

A collection of random vectors is exchangeable with respect to a set of
permutations if its joint distribution is unchanged by those
permutations. For a permutation matrix $`P`$, the condition is
$`PE\overset{d}=E`$ under the relevant null and conditioning scheme.
Independence and identical distribution imply full exchangeability, but
exchangeability need not imply independence. In a restricted design,
only permutations preserving the randomization strata may be justified.
Even in a complete block design, arbitrary row permutation across blocks
can destroy the nuisance structure. For a randomized label permutation,
the randomization mechanism rather than a generic residual distribution
defines the reference set. Residual permutations after fitting nuisance
effects are a different approximation; their validity depends on the
fitted model, residual exchangeability and the chosen hypothesis.

The distinction between sampling and assignment is central. A
permutation reference distribution asks what statistic could arise under
an appropriate null when assignments or residuals are rearranged
according to a justified rule. A bootstrap reference distribution asks
how a statistic varies under repeated sampling from an empirical
population or a specified model. These operations need not move the same
entities. A block bootstrap may sample whole observed blocks with
replacement when blocks are considered exchangeable draws from a target
population. A treatment randomization test within a block keeps the
block fixed and rearranges the treatment assignments. Using the word
resampling for both methods does not make their targets or assumptions
interchangeable.

## Part II. Encoding the design and auditing its implications

The
[`pca_design()`](https://wep69.github.io/pcaLab/reference/pca_design.md)
interface declares treatment factors, an optional block, unit, time,
fixed and random factor roles, within-unit factors, nesting and crossing
relationships, and whole plots with their associated factors. The data
contract supplies the observation IDs. Several roles must be distinct:
the same column cannot simultaneously identify an observation’s
treatment and its block, or stand for both a plot unit and its time. A
whole-plot factor must be compatible with the treatment factors and
cannot also vary within the lower-level unit in a way that contradicts
the hierarchy. A factorial design requires at least two declared
treatment factors. Repeated and hierarchical designs require explicit
unit identifiers. These checks catch contradictions in the
representation but cannot verify that the recorded treatment actually
followed the protocol.

For example, a field trial may record a `block` label B1 to B6 and a
`trt` label T1 to T5. Use the observation ID as the implicit unit when
each response vector represents one independent plot. If multiple
observations belong to a plot, declare the plot column as the unit
rather than generating a different unit for each row. For a split-plot
design, declare the lower-level `plot` as unit, `whole_plot` as the
whole-plot ID, and the factor assigned at whole-plot level in
`whole_plot_factors`. A treatment column should be constant within a
unit except for explicitly declared within-unit factors. A variable such
as treatment date or sampling time is not automatically a within-unit
treatment; repeated measurement time is represented by the time role.

The audit of a design should be read as a series of questions. How many
observation rows are there? How many distinct units? How many different
treatment combinations and occasions are observed? Are there multiple
rows within the same unit and occasion? Is there a block structure? Does
every whole plot belong to a unique block and have a consistent
whole-plot treatment? Are there missing cells relative to the proposed
complete design? Is row-wise resampling blocked by declared dependence?
A flag describes a formal property of the current representation. It
should prompt the researcher to confirm the underlying protocol, not
mechanically force a change in the data. For example, an incomplete
incidence table can be correct after the loss of plots, and an uneven
number of repeated dates can reflect an actual measurement schedule.
Filling absent experimental cells with invented values is not a repair.

### A worked variance argument for technical replicates

Consider $`m`$ independently randomized plots and $`r`$ laboratory
readings within each plot. A simple random-intercept model for one trait
is $`y_{ij}=\mu+u_i+e_{ij}`$ with independent $`u_i`$ of variance
$`\sigma_u^2`$ and independent $`e_{ij}`$ of variance $`\sigma_e^2`$.
The plot mean has variance $`\sigma_u^2+\sigma_e^2/r`$. The grand mean
over the $`mr`$ measurements has variance

``` math
\operatorname{Var}(\bar y)=\frac{\sigma_u^2}{m}+\frac{\sigma_e^2}{mr}.
```

An incorrect model treating all readings as independent would use
$`(\sigma_u^2+\sigma_e^2)/(mr)`$. Their ratio is $`1+(r-1)\rho`$, with
$`\rho=\sigma_u^2/(\sigma_u^2+\sigma_e^2)`$ the intraclass correlation
in this simple model. This derivation assumes equal numbers of readings,
a common random-intercept variance and independent residual readings. It
is a useful pedagogical argument, not a universal effective sample size
formula for arbitrary multivariate designs. In a repeated time series
with serial residual dependence, the effective information depends also
on the time covariance structure and the estimand.

If $`m=12`$, $`r=5`$ and $`\rho=0.6`$, the design effect for the mean is
$`1+4(0.6)=3.4`$. The naïve variance is too small by a factor of 3.4
under this model, and its standard error is too small by a factor of
$`\sqrt{3.4}\approx1.84`$. This example does not estimate the
correlation in G06; the value 0.6 is chosen for illustration. Its
significance is that a measurement campaign with more repeated readings
can improve precision of plot means while adding no independently
randomized plots. If each plot was treated once, repeated readings
cannot multiply the number of treatment assignments. The package design
contract helps prevent a bootstrap that would artificially treat all
such readings as independent draws.

The multivariate version is more complicated because different traits
may have different intraclass correlations and cross-trait covariances
at each level. A single effective sample size is generally not adequate
for all linear combinations. If $`\Sigma_u`$ and $`\Sigma_e`$ denote the
plot and reading covariance matrices, the covariance of the grand
response mean is $`\Sigma_u/m+\Sigma_e/(mr)`$. The variance along a
direction $`v`$ is the quadratic form of that matrix, and the ratio to
the naïve variance can differ from one principal direction to another.
This explains why design-sensitive uncertainty for PCA is more than a
correction to a nominal row count. Resampling should represent the joint
response vectors at the relevant units and retain their internal
dependence.

## Part III. Three contrasting case studies

The cases use the deterministic synthetic R01 data. Their independent
calculations and diagrams were generated outside R. They are not records
of actual agronomic experiments or a demonstration that a particular
resampling method has calibrated error rates.

### Case A. Complete and incomplete randomized blocks

G02 contains five treatments in six blocks, one response vector in each
treatment/block cell. All 30 observed cells are present. G03 removes
five plots from G02 while retaining all treatment and block labels. It
therefore contains 25 observed cells. The absence of a row means an
absent plot record, not a partially missing response vector. Both
datasets retain four generic, unitless responses, so the plots below
describe a numerical design and do not assign invented agronomic units
to the variables.

![G02: treatment by block incidence. G02: counts in observed
treatment/block cells; white indicates absence. Independent Python
reference, not an executed pcaLab result.](figuresR05/v13_01.svg)

G02: treatment by block incidence. G02: counts in observed
treatment/block cells; white indicates absence. Independent Python
reference, not an executed pcaLab result.

![G03: treatment by block incidence. G03: counts in observed
treatment/block cells; white indicates absence. Independent Python
reference, not an executed pcaLab result.](figuresR05/v13_02.svg)

G03: treatment by block incidence. G03: counts in observed
treatment/block cells; white indicates absence. Independent Python
reference, not an executed pcaLab result.

The first incidence map contains 30 occupied cells. The second has white
cells where an observation is absent. Notice that the white cells do not
automatically imply a disconnected design: a path through the incidence
graph can link all treatments and blocks even when several individual
cells are absent. Chapter 15 shows the design matrix rank for G03 and
for a deliberately disconnected variant. A connected incomplete block
can support additive treatment comparisons under a suitable model,
though the precision differs across treatments. Merely reporting the
average number of replicates obscures this structure. An adjusted
profile is not the same as the arithmetic average of whichever blocks
happened to remain.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`b`` ``<-`` ``get_case``(``"G02"``)``; ``i`` ``<-`` ``get_case``(``"G03"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``, ``"V2"``, ``"V3"``, ``"V4"``)`\
`make_block`` ``<-`` ``function``(``z``)`` ``{`\
`  ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``, observation_id``=``z``$``observation_id``,`\
`                metadata``=``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``, ``"trt"``, ``"block"``, ``"weight"``)``]``)`\
`  ``g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, treatment``=``"trt"``, block``=``"block"``, design``=``"RCBD"``)`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(``data``=``d``, design``=``g``)`\
`}`\
`full`` ``<-`` ``make_block``(``b``)``; ``inc`` ``<-`` ``make_block``(``i``)`\
[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(``full``$``design``)``; `[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(``inc``$``design``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`with`](https://rdrr.io/r/base/with.html)`(``b``, `[`table`](https://rdrr.io/r/base/table.html)`(``block``,``trt``)``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`with`](https://rdrr.io/r/base/with.html)`(``i``, `[`table`](https://rdrr.io/r/base/table.html)`(``block``,``trt``)``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``full``$``data``, ``full``$``design``, ncomp``=``2``)`\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``, scheme``=``"block"``, confirm``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``plan``$``audit``)`

The final line constructs a plan under the explicit hypothetical
assumption that blocks are exchangeable draws from the target
population. It does not assert that actual field blocks are
exchangeable. The design data were created synthetically and no
historical randomization record exists. For a real randomized complete
block trial, the appropriate treatment inference may condition on the
observed blocks and permute labels within each block according to the
assignment procedure. Such a test is different from sampling six blocks
with replacement. The plan is a teaching demonstration of a possible
bootstrap population, not a prescription for every RCBD. With six
observed blocks the empirical reference is small; interval calibration
and sensitivity require examination, and repeated resampling does not
produce additional distinct observed blocks.

Consider why drawing individual rows within a block and treatment
stratum can fail. If each stratum contains a single plot, there is no
nontrivial within-stratum empirical bootstrap. Repeating that row simply
reproduces it; the procedure has no variability for that cell. The
package rejects a stratum with fewer than two sampling units rather than
simulate apparent uncertainty. A whole-block scheme has a different
target: it resamples clusters that carry multiple treatments, preserving
the cross-treatment relationships within each selected block. If a
selected block appears twice, its two copies must receive different
resampled identifiers so that a later fitted model does not mistake them
for one entity. The mapping from copy to original block is retained for
provenance.

For incomplete G03, whole-block resampling can create samples where a
treatment is absent or the incidence becomes disconnected. A downstream
adjusted model may then fail its rank or estimability check. Such
failures are part of the behavior of the chosen procedure and should be
counted. Discarding them without reporting the denominator can make
conditional results appear more precise than the complete resampling
experiment. The later bootstrap chapters distinguish attempted
replicates, valid fits and eligible component axes. This chapter
establishes why design-preserving sampling does not guarantee that every
derived model remains estimable.

### Case B. Split-plot irrigation by cultivar

G05 is a synthetic split-plot layout with four blocks, two water regimes
and three cultivars. Each block contains two whole plots, one for each
water regime, and each whole plot contains three cultivar subplots.
There are eight whole plots and 24 subplots, with one recorded
multivariate response vector for each subplot. The water factor is
constant within a whole plot. The cultivar is assigned at the subplot
level. These are the design properties used by the example; the
independent incidence check confirms the labels, not an actual
historical randomization process.

![Split-plot hierarchy. G05: 8 whole plots, each containing 3 cultivar
subplots. Independent Python reference, not an executed pcaLab
result.](figuresR05/v13_03.svg)

Split-plot hierarchy. G05: 8 whole plots, each containing 3 cultivar
subplots. Independent Python reference, not an executed pcaLab result.

The whole plot is a shared intervention environment. A water treatment
applied to three subplots through the same irrigation unit is not three
independently assigned water treatments. A model for a scalar response
might include a fixed water effect, fixed cultivar effect and
interaction, a block effect and a whole-plot random intercept. In a
classical split-plot ANOVA the whole-plot error stratum supports the
water contrast, and the subplot error stratum supports the cultivar and
interaction comparisons under its assumptions. In a mixed-model
representation, variance components and the chosen covariance structure
determine standard errors. The pcaLab design declaration does not derive
or certify all relevant error strata. In particular, current mixed ASCA
fits allow explicit random intercept groups but do not implement a
mixed-model permutation test.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G05"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``, ``"height_cm"``, ``"leaf_N_g_kg"``, ``"leaf_P_g_kg"``)`\
`m`` ``<-`` ``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``, ``"block"``, ``"water"``, ``"cultivar"``, ``"whole_plot"``, ``"plot"``)``]`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``, observation_id``=``z``$``observation_id``, metadata``=``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, treatment``=`[`c`](https://rdrr.io/r/base/c.html)`(``"water"``,``"cultivar"``)``, block``=``"block"``,`\
`                design``=``"split_plot"``, unit``=``"plot"``, whole_plot``=``"whole_plot"``,`\
`                whole_plot_factors``=``"water"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(``g``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``m``$``whole_plot``)``)``==``8L``, `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``m``$``plot``)``)``==``24L``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,ncomp``=``2``)`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"unit"``,confirm``=``TRUE``)``)`

The deliberate attempted unit-only bootstrap is incompatible with the
declared whole-plot structure and should fail. A whole-plot scheme in
the current implementation stratifies by block and whole-plot treatment.
In this particular layout there is only one whole plot per
block-by-water stratum, so that scheme also encounters a degenerate
stratum. This is a useful boundary case: it is better for the software
to refuse a procedure than to label repeated copies of the single
available unit as evidence of sampling variability. A block bootstrap
could be considered under an exchangeable-block population and would
preserve the whole-plot/subplot relationships. With only four blocks it
has a very limited empirical support. A design-specific parametric or
randomization method may be more appropriate, but it must be validated
separately and cannot be claimed as an implemented pcaLab feature unless
the current API supports it.

For a balanced scalar split-plot trial with $`b=4`$ blocks, $`a=2`$
whole-plot treatment levels and $`c=3`$ subplot treatment levels, the
classical total degrees of freedom are $`bac-1=23`$. The block term has
3, water has 1, and block-by-water whole-plot error has 3. Cultivar has
2, water-by-cultivar has 2, and subplot error has $`a(b-1)(c-1)=12`$.
These sum to 23. This derivation assumes a complete standard balanced
split plot with one subplot per cultivar per whole plot and its
conventional error decomposition. It does not imply that every
multivariate analysis has those same test statistics. It makes clear why
a water effect cannot be assigned the same residual degrees of freedom
as if all subplots were independently irrigated.

A practical audit asks whether the whole-plot ID is unique across
blocks. If the raw file labels whole plots simply `W1` and `W2` within
each block, using those strings as global IDs incorrectly combines
physical areas from different blocks. Construct a stable composite ID
from block and local whole-plot label; retain both original fields.
Similarly, cultivar labels are treatments, not subplot IDs. Confirm that
each lower-level subplot belongs to exactly one whole plot and each
whole plot belongs to exactly one block. The data contract identifies
observations, whereas the design contract records these relationships.
If a whole plot has two different recorded water regimes, the
contradiction should be investigated in the field register before
fitting any model.

### Case C. Repeated measurement on permanent plots

G06 contains 12 synthetic plots observed at five occasions, producing 60
response rows. The treatment labels are constant within plots. The four
active responses include a synthetic yield proxy at each date, plant
height and leaf nutrient concentrations. The yield proxy is not an
actual repeated harvested yield. A line connecting successive readings
is a description of within-plot development, not an independent
replicate. The dataset includes shared plot effects in its construction
but is not asserted to follow a specific AR(1) residual process.

![Repeated measurement schedules. G06: each plotted line is one plot,
not five independent experimental units. Independent Python reference,
not an executed pcaLab result.](figuresR05/v13_04.svg)

Repeated measurement schedules. G06: each plotted line is one plot, not
five independent experimental units. Independent Python reference, not
an executed pcaLab result.

![Rows and relevant randomization units. G02, G05 and G06: counts; the
water-level unit in G05 is the whole plot. Independent Python reference,
not an executed pcaLab result.](figuresR05/v13_05.svg)

Rows and relevant randomization units. G02, G05 and G06: counts; the
water-level unit in G05 is the whole plot. Independent Python reference,
not an executed pcaLab result.

The timeline illustrates why the time column should be declared
explicitly. If the entire dataset is treated as a collection of 60
independent rows, a bootstrap may select day 20 from one plot, day 60
from another, and multiple copies of a single day while omitting other
occasions from the same trajectory. That procedure changes the observed
within-plot dependence and the timing pattern. If the scientific target
concerns treatment-level trajectories for exchangeable plots, the whole
observed trajectory is a natural sampling entity. Sampling whole plots
within treatment strata preserves the observed sequence. It does not
model missing occasions, guarantee independence between plots or
establish a time covariance structure beyond retaining the observed
repeated measurements. The assumptions and limitations must be stated.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``get_case``(``"G06"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``, ``"height_cm"``, ``"leaf_N_g_kg"``, ``"leaf_P_g_kg"``)`\
`m`` ``<-`` ``z``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``, ``"trt"``, ``"plot"``, ``"day"``)``]`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``z``[``cols``]``, observation_id``=``z``$``observation_id``, metadata``=``m``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,treatment``=``"trt"``,design``=``"repeated"``,unit``=``"plot"``,time``=``"day"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(``g``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,``g``,ncomp``=``2``)`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"iid"``,confirm``=``TRUE``)``)`\
`p`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"unit"``,confirm``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``audit``)`

The plan’s confirmation flag records an analyst declaration, not a
statistical test of exchangeability. Here it is explicitly hypothetical,
for a teaching population of exchangeable plots within treatment. The
correct number of independent plots is 12, while the number of distinct
time points is five and the row count is 60. The treatment-by-time
profile aggregation in
[`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)
retains time as a grouping column, so it does not silently average the
dates together. If the objective is instead an area under a development
curve or a trajectory coefficient, compute that summary explicitly at
plot level and create a new contract with one row per plot, preserving
the derivation. The choice depends on the scientific objective, not on
the most convenient shape for PCA.

If two readings at the same time belong to one plot, the design audit
flags multiple rows within a unit and occasion. These could be technical
replicates, multiple leaf subsamples or duplicate imported records. The
appropriate response is different for each. Technical replicates may
improve measurement precision and could be averaged according to a
declared measurement model. Genuine subsamples may require a
hierarchical model or a clearly justified unit-level aggregation.
Duplicate imports should be identified and corrected against source
files. A generic default of equal rows would make plots with more
readings contribute more weight to an aggregated profile. The
`unit_policy` argument requires the user to resolve that choice
explicitly when necessary.

## Part IV. Scientific validity, resampling boundaries and reporting

### When a valid declaration is still insufficient

A design can pass every internal audit and still fail to justify a
treatment test. For example, a farmer might allocate irrigation
systematically to the driest part of each block rather than randomize
it. The resulting labels can satisfy all structural rules, but the
treatment assignment is confounded with soil properties. A valid
`pca_design` object does not correct that confounding. In another trial,
neighboring plots may exchange water through lateral flow, violating
independence even if the assignment was properly randomized. The
response model may need spatial covariance or a definition of
interference. A software flag cannot discover all such physical
interactions from the metadata alone. The scientific report should state
the actual randomization procedure, any deviations and the intended
interpretation.

Random effects also require careful interpretation. Declaring a block as
random describes a modeling intention; it does not establish that the
observed blocks are a representative random sample of all environments.
A random-intercept model assumes a distribution for group-specific
deviations, usually Gaussian for the simple models considered here. A
singular fit may indicate insufficient information for a variance
component, an overparameterized model or an estimate on the boundary. It
should not be silently accepted as a validated adjusted-profile model.
Similarly, a model with a plot random intercept can accommodate some
repeated-measure dependence but does not capture every serial pattern,
heteroscedasticity or treatment-specific trajectory. The current
adjusted means interface accepts random intercept groups and rejects
singular fits; it is not a general repeated-measures covariance modeling
framework.

A fixed treatment factor with several numeric dose levels can be encoded
categorically to estimate separate treatment means, but that does not
represent a quantitative dose-response curve. If a dose-response model
is scientifically important, define the curve and the contrasts in a
dedicated model before using derived estimates in a multivariate
summary. The current adjusted means interface treats declared treatment
and time columns categorically, even if their source values are numeric.
This policy avoids silently imposing linear effects, but limits the
types of scientific questions it answers directly. A regression on dose,
nonlinear optimum estimation or functional trajectory analysis requires
additional methods and should not be represented as already implemented
by this interface.

### A decision protocol for sampling and permutation

Begin with a statement of the null or the target population. If the goal
is descriptive PCA of the observed rows, no inference is implied by the
fit. If the goal is uncertainty about a fitted geometry under sampling
of independent units, identify the empirical units and the strata that
must remain fixed. If the goal is a randomized treatment comparison,
reconstruct the admissible assignments under the experimental design. If
the goal is a model-based hypothesis test, identify nuisance effects and
the assumed residual or random-effect structure. These are separate
decisions. Avoid selecting a permutation or bootstrap scheme merely
because the resulting distribution is narrow or a p-value is small.

For a simple CRD with independent observations and fixed treatment
counts, a stratified bootstrap samples within treatment groups and
preserves their counts; an unrestricted iid bootstrap of rows treats the
marginal group composition as random. These can answer different
questions. For a block design, a block bootstrap can represent variation
among exchangeable blocks; a within-block permutation preserves the
observed block layout. For repeated measurements, sampling entire units
maintains the observed sequences; row permutations typically do not. For
a split plot, a resampling scheme must respect the whole-plot assignment
structure and the lower-level observations carried by each sampled whole
plot. If an implemented scheme cannot represent the intended target or
its strata have inadequate replication, document the limitation and use
a separate validated method rather than force the plan.

Report the exact plan, the number of sampling units, strata and the
sizes of strata, the number of attempted replicates, and any failure of
the reconstructed design or fit. A fixed seed is necessary for
reproducible Monte Carlo results, but does not validate a scientific
assumption. When a selected block or unit appears more than once in a
bootstrap sample, distinguish its resampled ID from its source ID.
Otherwise a model may collapse copies into a single group. The package
implements explicit relabeling in its design-preserving draw. The
mapping is a provenance object; it should be kept with diagnostic
summaries. Do not reinterpret the number of bootstrap replicates as the
number of biological replicates.

### The boundary between an audit and a model check

The design audit verifies identifiers and declared relationships. A
model check asks whether assumptions about residuals, variance structure
and estimability are adequate for the inferential task. Both are needed.
A complete block incidence table does not prove homoscedasticity or
normality. Conversely, a residual plot that looks approximately
symmetric cannot verify that the treatments were randomized correctly.
The two checks concern different sources of validity. The same
distinction applies to a multivariate effect decomposition:
reconstruction closure and orthogonality are algebraic properties, while
calibrated inference depends on a sampling or randomization reference.
Report them separately.

## Part V. Five solved exercises

**Exercise 1.** A trial uses four nitrogen treatments in six blocks,
with three leaves sampled per plot. Assuming one independently assigned
plot per treatment/block cell, how many plots and readings are recorded?
What is the replication unit for the nitrogen contrast?

**Solution.** There are 24 treatment/block plots and 72 leaf readings if
every plot contributes three leaves. The nitrogen assignment occurs at
plot level, so there are 24 experimental units, six per treatment. The
leaves are subsamples. If the leaf responses are used to define a
plot-level multivariate response, their aggregation or hierarchical
modeling should be declared before fitting. Adding three technical
readings to each plot can improve measurement precision, but cannot
create 72 independent treatment assignments. The design should use
distinct observation IDs for readings and a plot ID repeated within each
plot if the subsamples are kept as rows.

**Exercise 2.** In a balanced split plot with four blocks, two
irrigation regimes and three cultivars, give the replication counts for
the two factors and the conventional degrees of freedom for the water
error stratum.

**Solution.** There are eight whole plots, four per water regime, and 24
subplots, each of which receives a cultivar within its whole plot. The
conventional whole-plot error degrees of freedom are $`(4-1)(2-1)=3`$,
not the total residual degrees of freedom of a flat one-way model.
Cultivar and interaction are evaluated at the lower stratum in the
standard balanced design. The precise inferential procedure depends on
the model and actual randomization. The design contract must declare
both levels and the whole-plot factor; representing every subplot as
independently irrigated would misstate the assignment history.

**Exercise 3.** Twelve plots are measured five times. Under the
illustrative equal-correlation model in Part II, let the intraclass
correlation be 0.6. Compute the design effect for the grand mean and
explain why it should not be reported as an estimate from G06.

**Solution.** The design effect is $`1+(5-1)0.6=3.4`$. The equivalent
independent-row count for this particular mean and model is
$`60/3.4\approx17.65`$, which is not a count of independently randomized
plots. The actual number of plots remains 12. The illustrative
correlation is stipulated, not estimated, and different traits and
directions may have different dependence. G06 has a synthetic plot
effect but no claim of this exact residual correlation. The result
demonstrates a mechanism of information loss under dependence; it is not
an estimated correction to apply mechanically to the dataset.

**Exercise 4.** Using G03, construct an incidence table and explain why
five missing cells do not imply that treatment contrasts are
nonestimable. What additional check is needed?

**Solution.** Use `with(get_case("G03"), table(block,trt))`, retaining
all observed block and treatment levels. The five omitted cells can
leave a connected bipartite graph, so an additive treatment-plus-block
model may retain full rank. Construct the fixed model matrix with
`model.matrix(~factor(trt)+factor(block), data=...)` and compare
`qr(H)$rank` with `ncol(H)`. The independent reference in chapter 15
confirms rank 10 for 10 columns in G03. A deliberately disconnected
variant loses one rank. Even with full rank, inspect residual degrees of
freedom and the scientific plausibility of the additive model;
estimability alone is not evidence of adequate precision.

**Exercise 5.** A colleague constructs a unit bootstrap for G05 and
receives an error. Should the error be suppressed? Propose a transparent
response.

**Solution.** No. The declared whole-plot structure means that
independent lower-level unit sampling would break shared whole-plot
dependence. Check whether a whole-plot plan has sufficient units per
stratum; in G05 the block-by-water strata contain one whole plot, so
this scheme is also degenerate under the current implementation.
Consider whether exchangeable block sampling represents the scientific
population, noting the four observed blocks and resulting limitations.
Otherwise seek a design-specific randomization or parametric model
outside the currently validated interface. Record the failure rather
than quietly switch to iid rows. The goal is a valid sampling reference,
not a successful function call at any cost.

## Part VI. Transition to experimental PCA

The design declaration is the foundation for choosing individual,
observed-mean, weighted-mean and adjusted-profile analyses. In each of
those analyses the row geometry differs, while the original
randomization and measurement process must remain traceable. The package
provides explicit audit and design-attachment functions, but a fitted
object created before declaration cannot retrospectively acquire
evidence that its earlier row-wise resampling was valid. Preserve the
source data and design together, report the target of any resampling,
and distinguish descriptive geometry from experimental inference.
Camacho and colleagues’ discussion of designed multivariate data
provides relevant background; the specific implemented contracts and
limitations are documented here and in the accompanying function
manuals.

### An audit of treatment-by-time support

A repeated trial may have every treatment represented at every planned
date even though some individual plots miss an occasion. A
treatment-by-time count alone would conceal the missing plot
trajectories. Inspect the unit-by-time incidence table as well as the
treatment-by-time incidence. An absent observation for a particular unit
may be compatible with a partially observed longitudinal model but
changes simple within-unit averages. The number of observations per unit
should also be included in a report of the within-between decomposition
because the row-expanded between component weights plots by their
observed row counts. When a procedure requires complete response cells,
distinguish completeness of the recorded vectors from completeness of
the intended schedule. Both properties matter, and neither can be
recovered merely by adding missing rows with zero responses. A declared
design retains the information needed to make these decisions before
modeling.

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
