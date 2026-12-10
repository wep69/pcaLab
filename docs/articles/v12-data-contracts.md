# Data contracts, identifiers and experimental metadata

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

![Data contracts and metadata: scientific teaching infographic, diagram
and interpretation guide.](figures09D/pcaLab_12.svg)

Data contracts and metadata: scientific teaching infographic, diagram
and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A field trial spreadsheet often contains a plot identifier, treatment,
block, sampling date and numeric responses. Only the responses belong in
the matrix being decomposed. Treat identifiers as strings, even when
they look numeric; a leading zero can distinguish a valid plot
identifier. Keep units and measurement protocols in variable metadata.
An explicit join by identifier prevents a shuffled spreadsheet from
assigning a measured yield to a different treatment.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on data contracts, identifiers and
experimental metadata; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### 8. Audit and preprocess before fitting PCA

#### 8.1 Start with the agronomy example

\
`ex`` ``<-`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``42``)`\
`X`` ``<-`` ``ex``$``data`\
`meta`` ``<-`` ``ex``$``metadata`\
\
[`head`](https://rdrr.io/r/utils/head.html)`(``X``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``meta``)`

#### 8.2 Run the PCA doctor

\
`doc`` ``<-`` `[`pca_doctor`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)`(`\
`  ``X``,`\
`  scale ``=`` ``TRUE``,`\
`  nonlinear_check ``=`` ``TRUE`\
`)`\
\
`doc``$``n`\
`doc``$``p`\
`doc``$``missing_rate`\
`doc``$``mean_abs_correlation`\
`doc``$``max_abs_correlation`\
`doc``$``curvature_score`\
`doc``$``condition_number`\
`doc``$``warnings`\
`doc``$``suggestions`

[`pca_doctor()`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)
is not an automatic method selector. It is a structured warning system.
It checks features such as weak average linear correlation, `p > n`,
missingness, generic influence diagnostics, and simple curvature
evidence.

#### 8.3 Audit variable scales and missingness

\
`prep`` ``<-`` `[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(`\
`  ``X``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  transform ``=`` ``"none"``,`\
`  na_action ``=`` ``"fail"`\
`)`\
\
`prep``$``audit`

The preprocessing audit includes:

| Field           | Meaning                                   |
|-----------------|-------------------------------------------|
| `mean_raw`      | raw variable mean                         |
| `sd_raw`        | raw variable standard deviation           |
| `missing`       | number of missing observations            |
| `unique`        | number of observed unique values          |
| `zero_variance` | whether a variable lacks usable variation |

#### 8.4 Scaling is a scientific choice

The package supports:

\
[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(``X``, scale ``=`` ``FALSE``)`\
[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(``X``, scale ``=`` ``TRUE``)`\
[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(``X``, scale ``=`` ``"uv"``)`\
[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(``X``, scale ``=`` ``"pareto"``)`\
[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(``X``, scale ``=`` ``"range"``)`\
[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(``X``, scale ``=`` ``"vast"``)`

Use the teaching comparison:

\
`scale_demo`` ``<-`` `[`pca_teach_scaling`](https://wep69.github.io/pcaLab/reference/pca_teach_scaling.md)`(``X``)`\
`scale_demo``$``concept`\
`scale_demo``$``steps`

**Interpretation.** In this agronomy dataset, plant height may vary by
tens of centimeters while stomatal conductance varies by fractions of a
unit. Covariance PCA would give much more influence to variables with
larger numerical variance. Unit-variance scaling asks a different
question: what multivariate structure appears when each variable is
first given equal marginal variance?

Neither choice is universally correct.

#### 8.5 Transformations

For appropriate non-negative or strongly skewed data:

\
`# Positive count-like or concentration-like measurements.`\
`Xp`` ``<-`` `[`abs`](https://rdrr.io/r/base/MathFun.html)`(``X``)`` ``+`` ``1`\
\
`prep_log`` ``<-`` `[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(`\
`  ``Xp``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  transform ``=`` ``"log1p"`\
`)`\
\
`prep_sqrt`` ``<-`` `[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(`\
`  ``Xp``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  transform ``=`` ``"sqrt"`\
`)`

Transformations change the geometry of the analysis. They should
therefore be justified and reported.

#### 8.6 Weighted PCA when observations have known unequal importance

Weighted PCA is appropriate when observation weights arise from design,
precision, sampling effort, or another defensible external source. It
should not be used as an undocumented way to suppress observations that
look inconvenient in an initial PCA.

Create a simple precision-weight example in which the first six plots
are assigned lower precision:

\
`w`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``, `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``X``)``)`\
`w``[``1``:``6``]`` ``<-`` ``0.50`\
\
`fit_weighted`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``X``,`\
`  method ``=`` ``"weighted"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``3``,`\
`  weights ``=`` ``w`\
`)`\
\
`fit_weighted`

Variable weights can also be supplied when the scientific analysis
requires a weighted variable metric:

\
`vw`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``, `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``X``)``)`\
[`names`](https://rdrr.io/r/base/names.html)`(``vw``)`` ``<-`` `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``X``)`\
`vw``[``"yield"``]`` ``<-`` ``1.5`\
\
`fit_weighted_var`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``X``,`\
`  method ``=`` ``"weighted"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``3``,`\
`  weights ``=`` ``w``,`\
`  variable_weights ``=`` ``vw`\
`)`

**Interpretation.** Weighting changes the covariance geometry. The
resulting axes answer a weighted-data question and are not
interchangeable with an unweighted PCA. Report the source and meaning of
every weight.

------------------------------------------------------------------------

### A small verification: Identifier alignment

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"p3"``, ``"p1"``, ``"p2"``)``, block ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``1``, ``1``)``)`\
`X`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``4``,``7``,``3``,``1``,``5``)``, ``3``, dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"p1"``,``"p2"``,``"p3"``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``"N"``,``"P"``)``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X``, metadata``=``m``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(`[`as.character`](https://rdrr.io/r/base/character.html)`(``d``$``metadata``$``observation_id``)``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X``)``)``)`

### Applied agronomy exercise

Deliberately reverse the metadata rows while keeping their keys. A valid
contract must recover the same metadata order. Next introduce a
duplicate identifier and check that the constructor rejects it. Finally
introduce one missing measurement and compare keep versus fail policies;
neither policy implies that a missing measurement is zero.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Inspect the audit before fitting. A flagged constant trait cannot carry
standardized variation. A missing value policy is a data contract, not
an imputation model. Record exclusions and transformations separately;
avoid automatically dropping unusual plots.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_data()`

Stores a numeric response matrix and keyed observation and variable
metadata. Metadata are matched by identifier, not by row position. This
contract does not yet define experimental units or exchangeability.

\
[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``data``, observation_id ``=`` ``NULL``, metadata ``=`` ``NULL``,`\
`  variable_metadata ``=`` ``NULL``, missing ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"keep"``, ``"fail"``)``,`\
`  constant ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"flag"``, ``"fail"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``x``, ``...``)`

- **data:** Numeric matrix or data frame, at least two rows and one
  column.

- **observation_id:** Optional unique row identifiers; defaults to row
  names or generated identifiers.

- **metadata:** Optional data frame with key observation_id.

- **variable_metadata:** Optional data frame with key variable_id
  matching the response column names.

- **missing:** Policy “keep” or “fail”; no rows are removed.

- **constant:** Policy “flag” or “fail” for constant variables or
  variables with fewer than two observed values. Entirely missing
  variables are always rejected.

- **x:** A pca_data object.

- **…:** Unused.

**Returns:** A versioned S3 pca_data object with matrix data, aligned
metadata, variable_metadata, policies and diagnostic audit. The print
method returns it invisibly.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``)`\
[`pca_validate_data`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md)`(``d``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``d``, scale ``=`` ``TRUE``, ncomp ``=`` ``2``)`\
\
`X`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``1``:``12``, ``4``, dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``letters``[``1``:``4``]``, `[`c`](https://rdrr.io/r/base/c.html)`(``"N"``, ``"P"``, ``"K"``)``)``)`\
`m`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` `[`rev`](https://rdrr.io/r/base/rev.html)`(``letters``[``1``:``4``]``)``, block ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``2``, ``1``, ``1``)``)`\
[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X``, metadata ``=`` ``m``)``$``metadata`\
\
`X``[``1``, ``1``]`` ``<-`` ``NA_real_`\
[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X``, missing ``=`` ``"keep"``)``$``audit`

#### `pca_validate_data()`

Checks schema, identifiers, metadata alignment, policies, and audit
consistency at the public boundary.

\
[`pca_validate_data`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md)`(``object``)`

- **object:** A pca_data object.

**Returns:** The unchanged object, invisibly; invalid or stale contracts
error.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_validate_data`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md)`(`[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``, ``1``:``4``]``)``)`\
\
`X`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``1``:``8``, ``4``)`\
[`pca_validate_data`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md)`(`[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X``, observation_id ``=`` ``letters``[``1``:``4``]``)``)`\
\
`X``[``1``, ``1``]`` ``<-`` ``NA_real_`\
[`pca_validate_data`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md)`(`[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X``, missing ``=`` ``"keep"``)``)`

#### `pca_doctor()`

Diagnose whether standard PCA assumptions and data geometry are suitable

\
[`pca_doctor`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)`(``data``, scale ``=`` ``TRUE``, nonlinear_check ``=`` ``TRUE``)`

- **data:** Numeric matrix or data frame.

- **scale:** Whether to standardize for the diagnostic PCA.

- **nonlinear_check:** Logical; calculate simple squared-correlation
  curvature diagnostics.

**Returns:** A structured diagnostic object with findings and suggested
PCA families.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_doctor`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)`(``iris``[``, ``1``:``4``]``)`

#### `pca_preprocess()`

Centers, scales, transforms, audits, and optionally retains missing
values.

\
[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(`\
`  ``data``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``FALSE``,`\
`  transform ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"none"``, ``"log1p"``, ``"sqrt"``)``,`\
`  na_action ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"keep"``, ``"omit"``, ``"fail"``)`\
`)`

- **data:** Numeric matrix or data frame, or a validated pca_data
  object.

- **center:** Logical; subtract column means.

- **scale:** Scaling method: FALSE, TRUE, “none”, “uv”, “pareto”,
  “range”, or “vast”.

- **transform:** Optional “none”, “log1p”, or “sqrt” transformation.

- **na_action:** “keep”, “omit”, or “fail”.

**Returns:** A list with processed data and a complete preprocessing
audit.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`prep`` ``<-`` `[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``"uv"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``prep``$``data``)`\
`prep``$``audit`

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

## Part I. From a measurement record to an analytical contract

### A contract is more than a rectangular table

An agricultural experiment produces records at several levels. The plot
is a physical entity, the treatment is an assignment, the sample is a
material removed from that entity, and the laboratory reading is an
observation of a property of the sample. A field notebook often records
all four levels together. A spreadsheet exported by a spectrometer may
contain only the sample and instrument identifiers. Joining these
sources requires a scientific decision about what a row will represent.
Principal component analysis (PCA) is a function of a matrix, and no
mathematical property of its covariance matrix can reveal that the rows
have been associated with the wrong experimental labels. An
excellent-looking ordination is therefore not evidence that the data
pipeline is correct.

In this chapter a contract means a representation of the response matrix
accompanied by explicit identifiers, compatible observation metadata,
variable metadata and policies for missing and constant measurements.
The contract makes inconsistencies detectable before estimation. It does
not certify that the recorded field treatment was actually applied, that
the analytical instrument was calibrated, or that all plots were
independent. The purpose of a contract is to preserve the information
necessary to ask those questions and to reject avoidable ambiguities. A
design contract, developed in chapter 13, adds the relationships among
observations and the experimental units. These two operations must not
be confused. A valid numeric matrix may not correspond to a valid
experimental design, and a correct randomization plan cannot rescue a
matrix whose rows were accidentally reassigned to the wrong plots.

Let the response matrix be $`X\in\mathbb R^{n\times p}`$. Let the vector
$`a=(a_1,\ldots,a_n)`$ contain unique observation identifiers and let
$`b=(b_1,\ldots,b_p)`$ contain unique variable identifiers. The metadata
table $`M`$ contains a key column `observation_id` and one or more
additional fields, while $`D`$ contains a key `variable_id` and
descriptions of the columns. The scientific contract is the ordered
tuple $`(X,a,b,M,D)`$ plus policies that describe which missing values
and constant columns can enter the object. Equality of the number of
rows in two tables is not equality of their keys. A valid join requires
that each identifier in $`a`$ occurs exactly once in $`M`$ and that no
unmatched metadata identifier remains. The same rule applies to $`b`$
and $`D`$. Once this condition holds, reordering metadata is a
deterministic operation.

Suppose $`P`$ is a permutation matrix representing a shuffle of
observations in the metadata file. If $`M`$ is stored as $`PM`$, joining
by row position silently assigns a different treatment to some
observations. The covariance $`X_c^\top X_c/(n-1)`$ is unchanged because
$`X`$ itself is unchanged. Consequently the same eigenvalues and
eigenvectors are obtained, even though the color labels and
treatment-specific summaries are wrong. If the response matrix itself is
shuffled together with its identifiers, a valid row permutation does not
change the covariance either: $`(PX_c)^\top(PX_c)=X_c^\top X_c`$. This
invariance explains why a spectral verification alone cannot detect an
identity mismatch. The invariant we require is not merely spectral
agreement, but agreement of each row’s identifier with its original
measured attributes and experimental assignment.

A good workflow begins with a frozen import of each raw file and a
manifest describing its source and date, then constructs a curated data
object through a script. Keep the raw files unchanged. The curated
object may use shorter standardized names, but the rename table must
retain the original names and units. If a measured quantity changes
units during harmonization, retain the conversion factor, original unit
and output unit. Do not encode such changes only in an abbreviated
header. The goal is for another analyst to reproduce the matrix from the
raw records without relying on a spreadsheet’s current sort order or a
manual recollection of prior edits.

### Observation identity and the analysis unit

Unique observations and independent units answer different questions. A
unique observation identifier distinguishes a row; a plot identifier
groups observations of the same plot. Repeated observations from a plot
should have different observation identifiers and the same plot
identifier. A destructive leaf sample from each plot might have a sample
identifier nested within that plot. If several assay replicates describe
the same leaf extract, the independent unit for treatment comparisons
remains the plot, not the assay. The fact that one can assign unique
strings to every reading does not justify treating those readings as
independent. The
[`pca_data()`](https://wep69.github.io/pcaLab/reference/pca_data.md)
constructor checks identity and alignment; it does not choose how these
measurements should be averaged or modelled.

For a simple randomized field trial with one response vector per plot,
the plot key can serve as the observation key. This convenience breaks
down in longitudinal sampling. For example, if plot P04 is observed on
days 20 and 40, the plot code alone would be a duplicate observation
key. A composite observation identifier such as P04_D20 can be
appropriate if its construction is deterministic and unambiguous. Retain
separate `plot` and `day` columns; extracting them later from a
concatenated key is fragile. If day contains both an actual sampling
date and days after emergence, retain both, with a documented reference
date. A plot may have an event that occurs on a different calendar date
from another plot’s event. Sorting by the calendar date and sorting by
developmental time answer different questions.

The most important distinction is the separation between a unique key
and a scientific label. A treatment may occur on many plots; it is not
an observation identifier. A variable name may contain the word
nitrogen, but nitrogen concentration and applied nitrogen dose have
different roles. Applied dose is an explanatory design factor, whereas a
tissue concentration may be an active response. A treatment numeric code
is not a measured trait. It can be useful in a model, but adding it to
the active PCA matrix imposes an artificial direction corresponding to
the arbitrary code. A change in coding from 1, 2, 3 to 0, 50, 100 can
alter the covariance or correlation structure for no scientific reason
if the variable is included without an explicit rationale.

Likewise, latitude, plot number, block number and date may be valuable
supplementary metadata. Do not include them automatically merely because
an import routine marks them numeric. A plot number is often just a
label. Spatial coordinates describe a location, not necessarily a
response. If one intends a spatial analysis in which coordinates are
active variables, the implied metric and units need separate
justification. Time may be an active dimension in a functional analysis,
but treating calendar-day codes as ordinary traits is a different
operation. Explicit column selection is therefore safer than a predicate
that selects every numeric column.

### Keyed joins as an algebraic operation

Let $`i(a_j)`$ be the unique metadata row index for response key
$`a_j`$. The aligned metadata is defined by $`M^*_j=M_{i(a_j)}`$. This
requires a one-to-one map between the response and metadata keys. A
many-to-one relationship can be legitimate in the raw database, such as
many leaf readings for one plot, but should be resolved through an
explicitly constructed observation-level table before calling
[`pca_data()`](https://wep69.github.io/pcaLab/reference/pca_data.md).
Otherwise a standard relational join may multiply rows. If plot P03 has
two readings and two entries in the plot register, an unconstrained join
yields four combinations. Those four rows are not four measurements.
Counting resulting rows, and checking each source key’s multiplicity,
are essential checks rather than optional housekeeping.

Exact string equality is part of the contract. Leading zeros can carry
meaning: plot 004 is not necessarily the same entity as plot 4. A file
importer that parses plot IDs as integers can collapse distinctions
irreversibly. The original raw identifiers should be read as character
strings. If identifiers are case-insensitive in the field protocol,
harmonization must be declared and audited before joining. Replacing
punctuation or converting everything to lower case can create
collisions. A deterministic transformation should be tested for
injectivity on the observed keys. If it is not injective, the ambiguity
must be resolved using source records; a numerical suffix chosen by
software is not a scientific repair.

An important edge case is a factor’s printed labels versus its internal
integer codes. R stores factors as integer codes with a level
dictionary. Converting a factor with
[`as.numeric()`](https://rdrr.io/r/base/numeric.html) may give codes
rather than the intended value. For a plot identifier this could change
every key. For a measured numeric quantity accidentally imported as a
factor, it could replace concentrations with ranks. Use character
conversion and an explicit numeric parsing step only after inspecting
representative values. A decimal separator in a laboratory export can
likewise turn a numeric string into a missing value if a locale is
assumed incorrectly. A failed parse is a data event requiring a record,
not a reason to overwrite with zero.

### Variable metadata and the geometry of measurement

For each active variable, record a stable `variable_id`, a readable
label, units, measurement method, sampling stage and, where useful, a
detection or quantification limit. These attributes allow a reader to
distinguish agronomic traits from transformed analytical features. For
nutrient concentration, dry-matter basis and fresh-matter basis are not
interchangeable; multiplying by a moisture-dependent conversion changes
the measured quantity. A covariance PCA on such columns depends strongly
on their units. In a standardized PCA, constant positive rescalings are
removed, but differences in measurement basis or nonlinear
transformation do not disappear. Two variables representing the same
substance under different calibrations may not belong together in a
response matrix without a clear purpose.

The distinction between active and supplementary information is equally
important. In a nutrition study, five nutrient concentrations may define
the ordination and yield may be used afterward as a supplementary
variable. This design describes covariation among nutrients
independently of yield. Including yield in the active matrix answers a
different question about joint variation among nutrients and yield. The
supplementary correlation with PC1 is then no longer an external
descriptive association because yield helped determine the axis. This
does not make the joint analysis inherently wrong; it makes the estimand
different. A reproducible report must identify the role assigned to each
variable before drawing substantive conclusions.

A common failure involves duplicated measurement columns. Suppose a
response column is accidentally entered twice under different names. A
covariance PCA on the augmented matrix counts that measurement twice in
the squared Euclidean metric; standardization does not solve the
duplication. If standardized vectors $`z_1,\ldots,z_p`$ define
distances, duplicating $`z_j`$ adds another $`(z_{ij}-z_{kj})^2`$ to
every pairwise squared distance. The duplicate may be biologically
redundant and numerically collinear. A constant column flag would not
detect it because both copies have positive variance. Inspect
correlations, metadata provenance and column hashes or exact equality,
then decide whether duplication is intentional. Correlated but distinct
traits are not necessarily redundant measurements; automatic deletion
based on a correlation threshold is not warranted.

## Part II. Missingness, constants and preprocessing decisions

A missing response value is not the same as a missing plot. If a plot
was measured for height but the nitrogen assay failed, its row exists
with an unavailable response cell. If a plot was never harvested, the
expected experimental cell may be absent entirely. Both patterns can be
consequential for inference, but the appropriate response differs. In
the first case the response matrix may need a model for incomplete
multivariate observations. In the second case an incomplete experimental
design must be examined for connectivity and estimability. The
constructor can keep `NA` values in a data contract or require complete
data; it does not automatically fill a missing treatment combination.
The current experimental PCA interface requires complete active
responses and rejects missing cells rather than silently dropping them.

Missingness is a scientific property, not just a count. Under missing
completely at random, the missing indicator does not depend on the
complete data. Under missing at random, it may depend on observed
information but not the missing value after conditioning. Under missing
not at random, the observation process still depends on the missing
value given available information. These are assumptions about data
generation, not categories that a missingness heatmap can identify
definitively. In an agronomic trial, failure to measure small plants,
loss of plants under severe stress, and a laboratory batch failure can
lead to different patterns. A missed sampling date after a storm may
depend on location and treatment simultaneously. Document such reasons
where available and compare the observed distribution by treatment,
block and time.

For an active response $`j`$, the missing count is
$`m_j=\sum_i I(x_{ij}\text{ is missing})`$. For observation $`i`$ the
row count is $`q_i=\sum_j I(x_{ij}\text{ is missing})`$. Both are
informative. Five missing cells can occur in one row or in five distinct
rows. The number of complete cases depends on $`\sum_i I(q_i=0)`$, not
the total number of missing cells. When an analyst omits all incomplete
rows, the effective design incidence may change. For example, removal of
one treatment’s only observed plot in a particular block creates an
incomplete block even though the original layout was balanced. The
omission may also disconnect the treatment-block incidence graph. A
missing-data decision therefore needs to be rechecked against the design
contract, not made in isolation.

If a variable is constant, centered PCA assigns it zero sample variance.
Unit-variance scaling is undefined because division by zero is
impossible. For a column with fewer than two observed values, the sample
variance cannot be estimated from the observations.
[`pca_data()`](https://wep69.github.io/pcaLab/reference/pca_data.md) has
separate policies to flag or reject such columns, and always rejects an
entirely missing variable. A flagged column is a prompt to examine the
measurement and the planned geometry. A constant value could reflect a
genuine experimental constraint, a sensor stuck at one reading, an
export error or a deliberate control. Deleting it without documentation
loses information about the experimental protocol. Conversely, retaining
it in a scaled fit merely because the constructor allowed a flag is
inappropriate. In the experimental PCA interface all processed active
variables must have positive finite variance.

Consider measurement resolution. A laboratory device might report values
rounded to one decimal place. A trait with very small variation may
appear constant in a subset of observations. Increasing numerical
precision by adding random jitter would invent information. If a
scientifically relevant trait cannot be distinguished at the
instrument’s precision, report that limitation. Another problem is near
constancy: division by a very small sample standard deviation can
amplify measurement noise, even when mathematically defined. Investigate
the scale relative to analytical error and biological differences. If a
trait is included because it is scientifically important, compare scaled
and unscaled analyses and explain why the chosen metric is appropriate
rather than selecting the version that gives a desired cluster
separation.

The sample covariance of a complete, centered numeric matrix is
$`S=X_c^\top X_c/(n-1)`$. In a standardized analysis, $`Z=X_cD_s^{-1}`$
and $`R=Z^\top Z/(n-1)`$, where $`D_s`$ is the diagonal matrix of sample
standard deviations. With complete nonconstant variables,
$`\operatorname{tr}(R)=p`$. This identity is useful in a unit test but
says nothing about correct scientific units, sampling design or the
treatment assignment. In particular, standardizing a numeric treatment
code also yields unit sample variance. The algebra cannot recognize that
it was an inappropriate active variable. Data preparation requires
metadata awareness and an explicit description of the intended metric.

Transformations such as square root or `log1p` have domain conditions
and scientific implications. A square root of a negative measurement is
not real. `log1p(x)` is defined for $`x>-1`$, but a zero offset of one
is not unit invariant and may not correspond to a measurement model. If
concentrations are expressed in g/kg or mg/kg, adding one in either
representation produces different transformed quantities after
conversion. A physically meaningful offset should be defined on a stated
unit scale. Transforming before averaging is not generally equivalent to
averaging before transforming; chapter 14 develops this issue for
treatment means. When projecting future observations, the same
transformation, column order, means and scales must be used. Estimating
preprocessing on the new data changes the reference geometry, so
numerical differences can no longer be attributed solely to the new
samples.

## Part III. Three contrasting case studies with independent references

All datasets used below are the synthetic R01 teaching datasets. G01
contains 24 independent illustrative plots with four active agronomic
responses; G07 contains five nutrient measurements and supplementary
yield for 72 synthetic observations. G02 and G03 contain generic
unitless variables, not measured nitrogen concentrations. The
computations shown here are independent NumPy and pandas reference
calculations, not evaluated output from pcaLab. The original CSV files
are preserved. The R blocks are recipes to execute locally after
installation.

### Case A. A shuffled metadata file in a randomized experiment

Start with G01, retaining the response rows in their original order and
deliberately shuffling the metadata. Use the same set of 24 keys. A
positional join and a keyed join both produce 24 rows, both contain the
same treatment levels, and both have identical marginal treatment
counts. Only the keyed join restores the correct correspondence. Our
independently generated deterministic shuffle (seed 1205 in pandas)
creates 19 incorrect treatment assignments if position alone is used,
whereas the keyed join restores all 24. These figures concern this
particular shuffle, not a universal error rate. In a real trial the
number of mismatches can be unknown if the original key relation was
lost. The demonstration emphasizes why even treatment counts and
apparently balanced replication do not validate the assignment.

![Identifier alignment: keyed versus positional. G01: correct keyed
labels and position-based labels after a deterministic shuffle.
Independent Python reference, not an executed pcaLab
result.](figuresR05/v12_01.svg)

Identifier alignment: keyed versus positional. G01: correct keyed labels
and position-based labels after a deterministic shuffle. Independent
Python reference, not an executed pcaLab result.

The corresponding yield means are as follows. The first column is
computed with the original assignment, the second with the permuted
labels. The maximum absolute difference is 1.15370 synthetic t/ha. The
response values have not changed; only their interpretation has. A
statistical test of the wrong groups would be an analysis of a
fictitious experimental assignment. A loading plot would still look
identical because labels do not enter an unsupervised ordinary PCA. This
is a particularly important failure mode when several collaborators
exchange spreadsheets of field measurements and laboratory measurements
with different sorting conventions.

|     | keyed yield mean | positional yield mean |
|:----|-----------------:|----------------------:|
| T1  |          4.74061 |               5.72889 |
| T2  |          5.85326 |               6.97735 |
| T3  |          6.44689 |               5.48821 |
| T4  |          7.17684 |               6.02315 |

![Yield means after a metadata error. G01: wrong labels change summaries
without changing the response matrix. Independent Python reference, not
an executed pcaLab result.](figuresR05/v12_02.svg)

Yield means after a metadata error. G01: wrong labels change summaries
without changing the response matrix. Independent Python reference, not
an executed pcaLab result.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`g`` ``<-`` ``get_case``(``"G01"``)`\
`xcols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``, ``"height_cm"``, ``"leaf_N_g_kg"``, ``"leaf_P_g_kg"``)`\
`m`` ``<-`` ``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``, ``"trt"``, ``"rep"``)``]`\
`m`` ``<-`` ``m``[`[`rev`](https://rdrr.io/r/base/rev.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``m``)``)``)``, ``]`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``[``xcols``]``, observation_id``=``g``$``observation_id``, metadata``=``m``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(`[`as.character`](https://rdrr.io/r/base/character.html)`(``d``$``metadata``$``trt``)``, `[`as.character`](https://rdrr.io/r/base/character.html)`(``g``$``trt``)``)``)`\
[`pca_validate_data`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md)`(``d``)`

The R shuffle above deliberately reverses row order instead of
reproducing pandas’ random permutation. The invariant tested is the same
exact recovery by key; the mismatch count is not expected to be 19 for
this different shuffle. Before accepting a new data table, compare the
output key set, row count and treatment assignments with the original
field register. If a unique identifier is missing, neither reversing
rows nor guessing an order restores the link. If the response file has a
key but the metadata file uses a different key namespace, obtain a
crosswalk from the source. Keep the crosswalk version and ensure that it
is one-to-one for observation-level joining.

An analyst who receives a plot-level table with treatment, block and
cultivar and an assay-level table with plot, sample and concentration
may legitimately need a many-to-one join. The correct sequence is to
verify uniqueness at plot level, join each assay row to exactly one
plot, create unique sample-level keys, and then decide whether sample
means or a hierarchical model are needed. Do not collapse repeated
assays solely to make the join pass a uniqueness check. The scientific
analysis unit must be declared before aggregation. The resulting data
contract may contain multiple rows per plot with correct unique keys;
chapter 13 shows how to represent that dependence.

### Case B. Missing cells, duplicate keys and constant variables

Create a copy of G01 and introduce five missing response cells in five
distinct observations. The independent demonstration retains 19 complete
rows if listwise deletion is applied. The original data have 24
observations and no missing cells; the modified copy is only a stress
test. A missingness map identifies affected response columns and row
indices, but does not establish why the cells are missing. In a genuine
field dataset, the five missing values could be concentrated within one
treatment, so deleting all incomplete cases would change both the
balance and the representation of treatment variability.

![Injected missing cells. Illustrative copy of G01; five missing
response cells, original CSV unchanged. Independent Python reference,
not an executed pcaLab result.](figuresR05/v12_03.svg)

Injected missing cells. Illustrative copy of G01; five missing response
cells, original CSV unchanged. Independent Python reference, not an
executed pcaLab result.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`g`` ``<-`` ``get_case``(``"G01"``)`\
`xcols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield_t_ha"``, ``"height_cm"``, ``"leaf_N_g_kg"``, ``"leaf_P_g_kg"``)`\
`X`` ``<-`` ``g``[``xcols``]`\
`X``[`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``5``,``12``)``, ``1``]`` ``<-`` ``NA_real_`\
`X``[`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``8``)``, ``3``]`` ``<-`` ``NA_real_`\
`m`` ``<-`` ``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``, ``"trt"``, ``"rep"``)``]`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X``, observation_id``=``g``$``observation_id``, metadata``=``m``, missing``=``"keep"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``d``$``audit``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``d``$``audit``$``missing``)``==``5L``, `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``$``data``)``==``24L``)`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X``, observation_id``=``g``$``observation_id``, metadata``=``m``, missing``=``"fail"``)``)`\
`bad`` ``<-`` ``m``; ``bad``$``observation_id``[``2``]`` ``<-`` ``bad``$``observation_id``[``1``]`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``[``xcols``]``, observation_id``=``g``$``observation_id``, metadata``=``bad``)``)`

The two deliberately invalid constructor calls are wrapped in `try` so
that the demonstration can proceed. During local validation replace the
printed errors by assertions that these objects fail. The absence of
automatic row deletion is a feature: the user must make an explicit
analysis decision. If the objective is to explore incomplete
multivariate responses without aggregating treatment profiles, consult
chapter 05 for methods and limitations. If the objective is an adjusted
treatment profile, a separate justified missing-data model and
uncertainty treatment may be required before constructing complete
profiles. The current experimental interface is not a general
missing-data mixed model.

Next introduce a new column of identical values, for example a
laboratory control reading of 1.0 for all 24 rows. In an unscaled
diagnostic it is legitimate to retain information that the control did
not vary. In an active standardized fit, it is undefined to divide the
centered column by its sample standard deviation, which is zero. The
metadata should mark the control as a diagnostic rather than a response
if that was its scientific role. A similar issue occurs if every sample
falls below the same limit and the analyst substitutes the detection
limit. The resulting constant values are not proof of biological
equality; they describe the resolution and censoring of the measurement
process.

![Column audit before scaling. G01: raw sample standard deviations in
different units; not comparable as scientific effect sizes. Independent
Python reference, not an executed pcaLab result.](figuresR05/v12_05.svg)

Column audit before scaling. G01: raw sample standard deviations in
different units; not comparable as scientific effect sizes. Independent
Python reference, not an executed pcaLab result.

This plot displays raw sample standard deviations in their own units. It
is an audit, not a comparison of biological effect sizes. Height, yield
and tissue nutrient concentrations do not share a common unit. Larger
numerical dispersion is partly a function of reporting units. A
standardized PCA puts nonconstant variables on a common empirical
standard-deviation scale, but may amplify measurement error in
low-dispersion variables. A report should explain the scientific purpose
of standardization rather than mechanically prefer it. Conversely, a
covariance PCA may be sensible when variables have commensurate units
and their absolute variance is meaningful. The two analyses correspond
to different metrics, not two estimates of a single fixed parameter.

### Case C. Active nutrients and supplementary yield

In G07 the five active nutrient columns are N, P, K, Ca and Mg in g/kg,
and yield is a supplementary quantity. The ordinary standardized PCA is
fitted without yield, and the correlation of yield with each score is
computed afterward. Independent absolute correlations are approximately
0.77182 with PC1 and 0.72555 with PC2. These are descriptive
associations in the synthetic data, and axis sign is arbitrary. They are
not validation of a fertilizer recommendation, causal effects, or a
formal test of nutrient adequacy. The five concentrations are not
asserted to form a closed composition; a compositional approach requires
a separately defined whole and a scientific interpretation of relative
information.

![Active nutrients, supplementary yield. G07: color indicates
supplementary yield; yield does not enter fitted axes. Independent
Python reference, not an executed pcaLab result.](figuresR05/v12_04.svg)

Active nutrients, supplementary yield. G07: color indicates
supplementary yield; yield does not enter fitted axes. Independent
Python reference, not an executed pcaLab result.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`g`` ``<-`` ``get_case``(``"G07"``)`\
`xcols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``, ``"P_g_kg"``, ``"K_g_kg"``, ``"Ca_g_kg"``, ``"Mg_g_kg"``)`\
`vm`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``variable_id``=``xcols``, unit``=`[`rep`](https://rdrr.io/r/base/rep.html)`(``"g/kg"``, `[`length`](https://rdrr.io/r/base/length.html)`(``xcols``)``)``)`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``[``xcols``]``, observation_id``=``g``$``observation_id``,`\
`              metadata``=``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``, ``"yield_t_ha"``)``]``,`\
`              variable_metadata``=``vm``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``d``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``2``)`\
`z`` ``<-`` `[`pca_supplementary`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md)`(``f``, variables``=`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``yield``=``g``$``yield_t_ha``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``z``$``variable_correlations``)`

A color gradient gives the viewer information about yield without
altering the axes. If the same yield column were included as active, the
geometry and explained variance would change. An appropriate comparison
would use two independently declared estimands and a common set of
observations, report the two sets of active variables, and examine
whether the scientific question concerns nutrient patterns or joint
nutrient-productivity patterns. Do not call the second analysis an
external validation of the first. Likewise, using yield to choose which
axes or variables to report creates selection effects if subsequent
association is interpreted as confirmatory. Reserve an independent
validation dataset or document the exploratory nature of the selection.

## Part IV. Laboratory notebook and quality controls

### Recoverable and irrecoverable errors

There is a practical difference between a recoverable disorder and a
lost identity. If both files contain complete unique keys, a
deterministic reordering restores correspondence exactly. If the
response rows have no identifiers and only a note that they were
originally sorted in an unspecified way, the relation cannot be
reconstructed from PCA. Statistical similarity cannot substitute for
provenance. For example, choosing a metadata order that maximizes
treatment separation is not a valid recovery method; it uses the
response to manufacture an assignment and creates severe circularity.
The analysis should stop until original records are obtained. Where they
are irretrievably lost, the scope of analysis may have to be reduced to
a label-free descriptive summary, explicitly excluding treatment
interpretation.

The same distinction applies to variable names. A machine export may
contain columns `V1` through `V4` and a separate instrument dictionary.
If the dictionary is unavailable, the variables can be retained as
generic features but cannot be named as particular nutrients. This is
the policy for G02 and G03: the synthetic benchmark uses generic
unitless values. We can use these data to study algebra, weighting and
block connectivity without pretending that V1 is yield or V2 is height.
A reproducible teaching example may attach a hypothetical scientific
scenario, but the numeric results must be identified as generic when
that is their actual provenance.

Keep a provenance log describing every operation that modifies values or
membership. A conversion from mg/kg to g/kg is multiplication by 0.001
and should be recoverable. A replacement of below-detection values with
half a detection limit is a statistical assumption, not a unit
conversion; document the method and consider sensitivity. A row omitted
due to a documented instrument failure is a change in the analytical
population. Record the ID, reason, original value if available,
responsible protocol and the effect on design counts. A diagnosis of an
extreme score alone is not sufficient reason for exclusion. An extreme
point may represent a real treatment response, a rare environmental
condition or an error. A separate assessment of the measurement process
is required.

### A reproducible audit pipeline

A recommended pipeline begins with a read-only raw archive, validates
file encoding and column types, checks observation and variable keys,
and constructs the active response matrix from an explicit schema. The
observation metadata table is built at the same granularity as the
responses. Join source tables with declared cardinalities and check
unmatched keys in both directions. The output object is validated before
each major analysis. Save the data dictionary and the design contract as
companions to the analytical object. Compute summaries by treatment and
block before fitting, not to choose the most favorable method but to
detect implausible combinations, missing cells and inconsistent unit
assignments. Store audit outputs as versioned artifacts. A record of a
passed audit should state which rules were checked; it is not a blanket
guarantee of correctness.

When the analyst creates a subset, verify that the metadata is subset
using the same keys as the matrix. Reusing the entire metadata file for
the reduced matrix should be rejected because the constructor requires
exact key-set equality. Keep a parent-child manifest recording the
source dataset and subset rule. A derived response table is a new data
object; its parent cannot be silently overwritten. This is especially
important in repeated measurements when different subsets are used to
examine a specific date or developmental stage. A baseline dataset at
day zero may contain one row per plot, while the full dataset includes
five dates per plot. They are related but distinct contracts. A frozen
PCA reference fitted to baseline must explicitly use its own
preprocessing when later measurements are projected.

For active columns, record the names and order in the fit, the
transformation, centering, scaling and retained dimensions. A later
application may receive a response matrix with the same columns in a
different order. Some functions require exact names and order, others
match columns by name; consult the actual function contract rather than
assume all engines behave identically. A numerical matrix without
meaningful names is particularly unsafe for prediction because it may
allow a valid matrix multiplication on semantically incorrect inputs. If
the names match but units do not, the algebra also remains valid while
scientific interpretation fails. A variable metadata dictionary is
therefore valuable even if a particular function does not automatically
validate units.

A user-facing report should include a short table showing the number of
raw records, the number of distinct observations, independent units,
active variables, missing response cells, unmatched keys, duplicate keys
and flagged variables. If no exclusions occurred, state this explicitly.
If preprocessing removed or transformed values, distinguish changes
before and after the data contract. A figure caption should identify
whether a point represents an individual observation, plot mean or
treatment profile. A table of scores without observation IDs is hard to
reconcile with the original measurements. The output of an exploratory
analysis should be linked back to the original key through the full
analysis chain.

### Failure-oriented testing and scientific decisions

Tests should include both valid and invalid cases. A test that
constructs a correct contract is useful, but does not show whether the
constructor rejects duplicate keys. Deliberately shuffle metadata;
verify that the aligned table matches the source. Deliberately introduce
a duplicate key; verify an error. Remove a metadata record and test an
unmatched-key failure. Change a variable name and verify that the
variable dictionary no longer matches. Add a constant or missing column
and test the policy. Construct an entirely missing column to verify
rejection. The expected outcome should be defined before executing the
test. A test that simply prints an object and never asserts an invariant
is a demonstration, not a reliable regression test.

A useful positive control is an exact permutation of response rows
together with IDs and metadata. Fit PCA before and after the
permutation, match score rows by key and compare the subspace rather
than require identical signs. The eigenvalues should agree up to
numerical precision for classical centered PCA under unchanged data and
preprocessing. In the absence of ties, scores should match after
aligning signs; for nearly tied eigenvalues, the individual axes may
rotate and a projector comparison is more meaningful. This test
distinguishes key invariance from numerical representation invariance.
If row order changes a stochastic method’s random initialization,
compare under a suitable fixed RNG protocol and acknowledge algorithmic
variability rather than treat every numerical difference as a metadata
defect.

A negative control is a deliberately mismatched labeling that preserves
all marginal counts. The G01 demonstration shows why this is more
informative than a simple missing-key test: the numerical dimensions
remain valid and the PCA axes are unaffected, but the group-level
interpretation changes. A test cannot detect the mismatch if the
metadata itself contains a plausible but factually wrong treatment label
for the correct ID. That issue requires verification against the
original randomized assignment or field register. This distinction is
fundamental when considering automated data quality systems. The
software checks formal consistency; the researcher supplies the evidence
of provenance.

## Part V. Exercises with worked solutions

**Exercise 1.** A response table has four IDs A, B, C and D and a
metadata table has D, C, B and A. Its treatment column is
`control, high, high, control`. Determine the aligned treatment vector
and explain why checking only the number of treatment rows cannot prove
alignment.

**Solution.** Match A to the fourth metadata row, B to the third, C to
the second and D to the first. In this particular symmetric example the
aligned vector is `control, high, high, control`, exactly the same as
the positional vector. This does not mean that position is reliable: the
labels happen to be symmetric under the reversal. Change the second
label to a third treatment and the problem becomes visible. A robust
identity test must compare the identifiers themselves, not merely the
group values, because two distinct observations can share a treatment.
Even a wrong join can leave the treatment vector unchanged while
misassigning another metadata field, such as a block or harvest date.

**Exercise 2.** Suppose a table has 24 rows and four active variables.
Five missing cells lie in three distinct rows. How many complete rows
remain? Can you infer whether the remaining design is balanced?

**Solution.** There are 21 complete rows because listwise deletion
operates on distinct rows rather than cells. The number of affected
cells is five and the number of affected observations is three. Balance
cannot be inferred without their treatment and block identifiers. If all
three rows belong to the same treatment, the remaining sample has
different replication across treatments. If they are in different
blocks, the incidence pattern changes differently. Recalculate the
treatment-by-block count table before any model fit. If the rows were
originally technical replicates, the number of lost independent units
may differ from the number of rows. The missingness mechanism remains an
additional scientific assumption.

**Exercise 3.** A researcher duplicates a standardized nutrient column
under a second name. Does the distance between two observations
necessarily double? What does the duplication do to the geometry?

**Solution.** If the original squared distance is
$`d^2=\sum_j(z_{ij}-z_{kj})^2`$, the duplicate adds precisely one copy
of the squared difference for that column. The new distance is
$`\sqrt{d^2+(z_{ih}-z_{kh})^2}`$, not generally twice the original. If
the two observations differ only along the duplicated variable, their
squared distance doubles and their distance increases by a factor of
$`\sqrt 2`$. The covariance gains a redundant direction and may become
singular. The operation changes the metric even after unit-variance
scaling. Investigate whether the duplication reflects an error or an
intentional weighting of a measured construct before fitting.

**Exercise 4.** Modify the Case A code so that one metadata identifier
is absent and another occurs twice. Predict the result, then verify it
locally. Why is a silent merge inappropriate?

**Solution.** The contract must reject the invalid metadata because its
keys are not unique and do not exactly match the response IDs. One can
construct the negative control with
`bad <- m; bad$observation_id[2] <- bad$observation_id[1]`. Use
`inherits(try(pca_data(g[xcols], observation_id=g$observation_id, metadata=bad), silent=TRUE), "try-error")`
in an assertion. A silent merge can either duplicate an observation or
drop an unmatched row; both change the data and their scientific
interpretation. The valid repair is to retrieve the correct key
relation, not choose an arbitrary row to retain. This is a case where
stopping with a clear error is preferable to a numeric result.

**Exercise 5.** Construct two analyses of G07, one with yield
supplementary and one with yield active. State the different scientific
questions and design a comparison that does not claim causal inference.

**Solution.** In the first analysis define the active columns as the
five nutrient concentrations, fit a standardized PCA and correlate yield
with the resulting scores. This asks how yield is associated with
nutrient variation defined independently of yield. In the second append
yield to the active columns and fit again, asking how the six variables
jointly vary. Record the active column names, the variance denominator
and the retained dimensions for each. Compare the induced score
subspaces on the same 72 observation IDs using centered scores,
acknowledging different geometries. The association of yield with the
second ordination is not independent evidence because yield participates
in constructing the axes. Neither analysis identifies a causal nutrient
effect from observational association. A fertilizer recommendation would
require additional agronomic evidence and appropriate experimental
inference.

## Part VI. Reporting and transition to experimental design

The current pcaLab data contract preserves a numeric matrix,
identifiers, observation metadata, variable metadata, missing and
constant policies and an audit. It rejects invalid keys and an entirely
missing column, while optional policies control handling of partial
missingness and constant values. It does not infer units, determine
exchangeability, impute missing experimental cells, identify a causal
effect or choose a scientifically optimal metric. The next chapter
treats the randomization structure that must be declared separately. In
an actual report, name the import sources, the explicit active
variables, the measurement level and the key relation; state the
missingness policy and report all changes. This is the information
required for an independent researcher to determine whether the
mathematical analysis was applied to the intended scientific records.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see
`v02-classical-preprocessing-interpretation` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).
