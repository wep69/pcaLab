# Reproducible reports and benchmark evidence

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

![Scientific reports and benchmark evidence: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_39.svg)

Scientific reports and benchmark evidence: scientific teaching
infographic, diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

## Scientific question

A scientific report should be generated from a frozen analysis result,
not from a fresh randomized fit. Record the response variables, design,
preprocessing, method, retained components, seeds, package versions and
warnings. A benchmark should compare like estimands, normalize
convention differences and measure error relative to known truth or an
independent implementation.

## Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on reproducible reports and benchmark
evidence; the integrated workflow is in
`v00-start-here-integrated-workflow`.

## Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

### Snapshot-based scientific and teaching reports (0.8.0)

The advanced reporter consumes an existing fit or the committed Explorer
result. It does not refit models or rerun bootstrap. Reports retain
experimental estimands, stage failures, settings, bootstrap denominators
and session context. Observation-level tables are opt-in; figures and
metadata may still reveal identifiers. Tables are editable in Word;
displayed rows are capped and wide tables split into blocks. Full
selected tables remain in `report$tables`.

\
`a`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``iris``, `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=`[`names`](https://rdrr.io/r/base/names.html)`(``iris``)``[``1``:``4``]``,`\
`                                    ncomp``=``3``, cluster``=``"hclust"``)``)`\
`report`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``a``, title``=``"Iris demonstration"``)`\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``report``, ``"analysis.html"``, interactive``=``TRUE``)`\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``report``, ``"analysis.docx"``)`\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``report``, ``"analysis.pdf"``)`\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``report``, ``"analysis.md"``, figures``=``FALSE``)`

Pandoc is required for HTML and DOCX; PDF also requires a supported
LaTeX engine. The optional interactive HTML widget uses Plotly,
htmlwidgets and base64enc and requires three informative axes. Browser
restrictions may affect iframe/WebGL behavior. If a figure fails, its
error appears in the report ledger. These are not calibrated inferential
reports: review the estimates, exchangeability assumptions and omitted
rows before distribution. The original
[`pca_report()`](https://wep69.github.io/pcaLab/reference/pca_report.md)
remains available. The Explorer Scientific report tab exports the
committed snapshot with these same rules.

## A small verification: Conditional versus joint coverage

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`n`` ``<-`` ``120``; ``emitted`` ``<-`` ``114``; ``covered`` ``<-`` ``113`\
[`c`](https://rdrr.io/r/base/c.html)`(``conditional``=``covered``/``emitted``,joint``=``covered``/``n``,emission``=``emitted``/``n``)`

## Applied agronomy exercise

Generate a text-only report and inspect the complete result tables. If
Pandoc is installed, render HTML and Word; for PDF, confirm that the
selected LaTeX engine exists. Reproduce the 09A pilot from the installed
validation directory, compare eigenvalues with the independent oracle,
and distinguish conditional coverage from the fraction of simulations
that both emit and cover.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

## Interpretation and decision boundary

The independent 09A pilot obtained nonuniform interval coverage; it is
not a validation of R runtime or proof of calibrated uncertainty.
Compare timing on the same machine and record BLAS and worker counts.
Reports may omit displayed rows but must retain complete tables
separately. An omitted identifier column is not anonymization.

## Independent Monte Carlo pilot: reporting and coverage

The 09A pilot used 120 independent Gaussian samples per scenario, 80
observations per sample and 199 bootstrap attempts. The target
contribution concerns the first variable in PC1; the joint target is the
first variable’s communality in PC1–PC2. All results below were computed
in Python, not by running pcaLab. They concern the particular pilot
protocol, not general interval calibration.

| Scenario | Target | Reported | Covered | Conditional coverage (%) | Emitted and covered (%) |
|----|----|---:|---:|---:|---:|
| separated | PC1_PC2_communality_V1 | 120/120 | 113 | 94.17 | 94.17 |
| separated | PC1_contribution_V1 | 120/120 | 108 | 90.00 | 90.00 |
| near_tie | PC1_PC2_communality_V1 | 120/120 | 107 | 89.17 | 89.17 |
| near_tie | PC1_contribution_V1 | 114/120 | 113 | 99.12 | 94.17 |

![Conditional coverage and joint interval emission and coverage in the
09A Python pilot.](figures09B/coverage.svg)

Conditional coverage and joint interval emission and coverage in the 09A
Python pilot.

A near-tie contribution interval was emitted in 114 of 120 simulations.
Of those intervals, 113 covered the target, giving 113/114 = 99.12%
conditional coverage. However, only 113/120 = 94.17% of all simulated
samples both emitted an interval and covered the target. These
quantities must be reported together. A high conditional coverage can
arise because wide intervals are emitted or because the eligibility rule
changes which samples receive intervals. It is not evidence that the
individual eigenaxis is stable.

The observed 89.17% coverage for the near-tie communality illustrates
that even a more stable estimand need not have nominal percentile
coverage. An independent simulation study should increase the number of
samples and reamplings, consider sample size, skewness, dependence,
missingness and block sampling, and quantify the Monte Carlo error of
the estimated coverage. If an interval is not emitted, the failure or
insufficiency remains part of the denominator.

## Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

### `pca_report_data()`

Assemble tables, experimental estimands, available results, stage ledger
and reproduction context without refitting or rerunning bootstrap.
Standalone fits can compute descriptive summaries from stored geometry.

\
[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``object``, title ``=`` ``"Principal component analysis"``,`\
`  profile ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scientific"``, ``"teaching"``)``, include_observations ``=`` ``FALSE``)`

- **object:** A pca_fit or pca_explorer_result from a trusted local
  analysis.

- **title:** Plain-text report title.

- **profile:** Scientific or teaching interpretation notes.

- **include_observations:** Include observation-level tables. Defaults
  to FALSE.

**Returns:** A pca_scientific_report with full selected tables, notes,
fit and figure sources.

Original source data are not explicitly exported as a table.
Observation-level tables are optional; figures, labels and metadata may
still reveal identities. The report object retains fit objects. Stored
legacy inference is not revalidated.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``2``)`\
`a`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``f``)`\
`b`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``f``, profile``=``"teaching"``, include_observations``=``TRUE``)`\
`e`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``iris``, `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=`[`names`](https://rdrr.io/r/base/names.html)`(``iris``)``[``1``:``4``]``)``)`\
`c`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``e``, title``=``"Iris analysis"``)`

### `pca_report_render()`

Render a report without refitting. Uses staging, rejects existing
destinations, records figure failures and checks output structure.

\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``report``, ``file``, figures ``=`` ``TRUE``, interactive ``=`` ``FALSE``,`\
`  max_rows ``=`` ``20L``, digits ``=`` ``5L``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  pdf_engine ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"xelatex"``, ``"pdflatex"``)``)`

- **report:** A pca_scientific_report.

- **file:** New destination ending in html, docx, pdf or md.

- **figures:** Generate figures from existing estimates. Markdown is
  text-only.

- **interactive:** Embed a self-contained Plotly score widget in HTML
  only.

- **max_rows:** Maximum displayed rows per table, from 1 to 1000.

- **digits:** Display precision, 2 to 12 significant digits.

- **style:** Figure editorial settings.

- **pdf_engine:** Installed LaTeX engine: xelatex or pdflatex.

**Returns:** Invisible list containing path, format, byte size, MD5,
figure ledger and embedding status.

HTML and DOCX require rmarkdown and Pandoc; PDF also requires LaTeX.
Interactive HTML requires Plotly, htmlwidgets, base64enc and three
informative components. Use trusted local results. Word tables are
editable; embedded images are not editable statistical objects. Browser
and visual validation remain necessary. Concurrent writers are
unsupported.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, ncomp``=``2``)`\
`a`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``f``)`\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``a``, `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".md"``)``, figures``=``FALSE``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rmarkdown"``, quietly``=``TRUE``)`` ``&&`` ``rmarkdown``::`[`pandoc_available`](https://pkgs.rstudio.com/rmarkdown/reference/pandoc_available.html)`(``)``)`` ``{`\
`  `[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``a``, `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".html"``)``, figures``=``FALSE``)`\
`  `[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``a``, `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".docx"``)``, figures``=``FALSE``)`\
`}`

### `pca_report()`

Generate a reproducible PCA report

\
[`pca_report`](https://wep69.github.io/pcaLab/reference/pca_report.md)`(`\
`  ``fit``,`\
`  file ``=`` ``NULL``,`\
`  include_diagnostics ``=`` ``TRUE``,`\
`  include_variable_table ``=`` ``TRUE``,`\
`  inference ``=`` ``NULL``,`\
`  selection ``=`` ``NULL``,`\
`  bootstrap ``=`` ``NULL`\
`)`

- **fit:** A pca_fit object.

- **file:** Optional output path. Markdown is always supported; .html
  requires rmarkdown.

- **include_diagnostics:** Include diagnostic table.

- **include_variable_table:** Include a variable summary for the first
  component.

- **inference:** Optional result from pca_test().

- **selection:** Optional result from pca_ncomp().

- **bootstrap:** Optional result from pca_boot().

**Returns:** Markdown text invisibly, and optionally a written/rendered
file.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`f`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext ``=`` ``".md"``)`\
[`pca_report`](https://wep69.github.io/pcaLab/reference/pca_report.md)`(``fit``, ``f``)`\
[`writeLines`](https://rdrr.io/r/base/writeLines.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`readLines`](https://rdrr.io/r/base/readLines.html)`(``f``)``, ``6``)``)`

### `pca_table()`

Create publication-ready PCA tables

\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"eigenvalues"``, ``"loadings"``, ``"scores"``, ``"variables"``, ``"diagnostics"``,`\
`    ``"preprocessing"``, ``"ncomp"``, ``"inference_global"``, ``"inference_axes"``,`\
`    ``"bootstrap_eigenvalues"``, ``"associations"``)``,`\
`  component ``=`` ``1L``,`\
`  selection ``=`` ``NULL``,`\
`  inference ``=`` ``NULL``,`\
`  bootstrap ``=`` ``NULL``,`\
`  association ``=`` ``NULL``,`\
`  format ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"data.frame"``, ``"gt"``)`\
`)`

- **fit:** A pca_fit object.

- **type:** “eigenvalues”, “loadings”, “scores”, “variables”,
  “diagnostics”, “preprocessing”, “ncomp”, “inference_global”,
  “inference_axes”, “bootstrap_eigenvalues”, or “associations”.

- **component:** Optional component for variable summaries.

- **selection:** Optional result from pca_ncomp() used by type =
  “ncomp”.

- **inference:** Optional result from pca_test().

- **bootstrap:** Optional result from pca_boot().

- **association:** Optional result from pca_associate().

- **format:** “data.frame” or “gt”.

**Returns:** A data frame or gt table.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(``fit``, type ``=`` ``"eigenvalues"``)`\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(``fit``, type ``=`` ``"variables"``, component ``=`` ``1``)`

### `pca_export_table()`

Export a PCA table

\
[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(``table``, ``filename``, digits ``=`` ``4L``)`

- **table:** A data frame, or an object returned by pca_table(…,
  format=“data.frame”).

- **filename:** Destination. Supported extensions are csv, tsv, md, tex,
  xlsx, html, and docx.

- **digits:** Numeric display precision for text formats.

**Returns:** The output path invisibly.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`f`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext ``=`` ``".csv"``)`\
[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(`[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(``fit``, type ``=`` ``"eigenvalues"``)``, ``f``)`\
`utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``f``)`

### `pca_compare()`

Compare PCA methods on common metrics

\
[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(`\
`  ``fits``,`\
`  methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"classical"``, ``"robust"``, ``"sparse"``, ``"kernel"``)``,`\
`  ncomp ``=`` ``2L``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE`\
`)`

- **fits:** Named list of pca_fit objects, or raw data plus methods.

- **methods:** Methods to fit when fits is raw data.

- **ncomp:** Number of retained components for new fits.

- **center:** Center variables for new fits.

- **scale:** Scale variables for new fits.

**Returns:** Method comparison table plus pairwise subspace-angle
summaries.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`# Compare classical and weighted PCA on common metrics`\
[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(``iris``[``, ``1``:``4``]``, methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"classical"``, ``"weighted"``)``)`

### `pca_capabilities()`

Report optional engine capabilities

\
[`pca_capabilities`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)`(``)`

**Returns:** A data frame describing engines and whether their optional
backend is installed.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_capabilities`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)`(``)`

### `pca_simulate()`

Simulate PCA data with known latent structure and optional contamination

\
[`pca_simulate`](https://wep69.github.io/pcaLab/reference/pca_simulate.md)`(`\
`  n ``=`` ``200L``,`\
`  p ``=`` ``10L``,`\
`  rank ``=`` ``3L``,`\
`  eigenvalues ``=`` ``NULL``,`\
`  noise ``=`` ``0.3``,`\
`  casewise ``=`` ``0``,`\
`  cellwise ``=`` ``0``,`\
`  nonlinear ``=`` ``FALSE``,`\
`  seed ``=`` ``1L`\
`)`

- **n:** Number of observations.

- **p:** Number of variables.

- **rank:** Latent rank.

- **eigenvalues:** Latent signal variances.

- **noise:** Standard deviation of isotropic noise.

- **casewise:** Fraction of rows contaminated.

- **cellwise:** Fraction of individual cells contaminated.

- **nonlinear:** If TRUE, append a curved relationship to the first
  variables.

- **seed:** Random seed.

**Returns:** List with observed data and known truth.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`s`` ``<-`` `[`pca_simulate`](https://wep69.github.io/pcaLab/reference/pca_simulate.md)`(``n ``=`` ``150``, p ``=`` ``8``, rank ``=`` ``3``,`\
`                   eigenvalues ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``6``, ``4``, ``2``)``, noise ``=`` ``0.2``, seed ``=`` ``1``)`\
[`dim`](https://rdrr.io/r/base/dim.html)`(``s``$``data``)`\
`s``$``eigenvalues`\
`# recover the planted subspace with classical PCA`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``s``$``data``, scale ``=`` ``FALSE``)`\
`fit``$``eigenvalues``[``1``:``3``]`

### `pca_example_agronomy()`

This function returns simulated, not empirical, measurements. It is
intended for demonstrations and software tests only.

\
[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``42L``)`

- **seed:** Random seed.

**Returns:** List with numeric traits and supplementary treatment/block
metadata.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`ex`` ``<-`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``1``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``ex``$``data``)`\
[`table`](https://rdrr.io/r/base/table.html)`(``ex``$``metadata``$``treatment``)`

## Separate the analysis snapshot from its report

A scientific report is the communication layer of an analysis, not the
analysis itself. The estimates, preprocessing parameters, experimental
design, resampling attempts, warnings and results should be preserved
before rendering. Otherwise the act of creating a new document can
silently alter the numbers, especially when a model uses stochastic
initialization or bootstrap samples. A snapshot-based report uses the
existing fit and the optional results associated with it. The pcaLab
reporter can assemble descriptive metrics from a stored fit, but it does
not refit the model, rerun clustering or redraw bootstrap samples. The
renderer turns the assembled tables and existing estimates into a
document and, when requested, generates figures from those existing
sources.

A standalone PCA fit and an Explorer analysis object provide different
evidence. The standalone fit records its own geometry and metadata but
does not necessarily carry the original session information or all
optional analyses. The reporter explicitly identifies the session
information for a standalone fit as the assembly environment. It must
not be described as the original analysis environment unless that
information was separately recorded. An Explorer result has committed
settings, stage outcomes and analysis session information. These provide
a stronger record of the original workflow, though they do not eliminate
the need to preserve the source data, version and external dependencies.
When preparing a manuscript, distinguish these two kinds of provenance
in the methods and reproducibility supplement.

The report’s displayed tables can be truncated to a specified maximum
row count and split into column blocks. This is an editorial choice for
readability. It does not remove the omitted rows from the in-memory
report tables. Long cells may also be explicitly marked as truncated. A
report containing only the first twenty bootstrap summaries is not the
full dataset of summaries, and a reviewer should be given the relevant
complete tables separately. When a figure fails, its generation ledger
can retain the failure even if the text report renders successfully.
Successful document creation is therefore not an indication that every
analytical or graphical stage passed.

## Case A. A frozen individual-plot analysis and its report

**Question.** A researcher wishes to produce a reproducible summary of a
constructed randomized block analysis, including PCA, clustering,
experimental metadata and stage diagnostics. The first objective is to
preserve a committed analysis, not to generate a polished document
before checking the estimand. The data are the five-treatment,
five-block teaching laboratory. The analysis level is individual plots.
All 25 observations are retained and the four response traits are
standardized. The clustering is descriptive. The four trait names are
meaningful within the synthetic teaching scenario, but the numerical
results are not evidence from an actual agronomic trial.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``,``"editorial09BR10"``,``"data"``,`\
`                    ``"teaching_lab_balanced.csv"``,package``=``"pcaLab"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`\
`d`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``,check.names``=``FALSE``,colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`vars`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Yield_t_ha"``,``"Height_cm"``,``"Nitrogen_pct"``,``"Phosphorus_pct"``)`\
`settings`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=``vars``,id``=``"observation_id"``,design``=``"RCBD"``,`\
`  treatment``=``"treatment"``,block``=``"block"``,level``=``"individual"``,ncomp``=``3L``,`\
`  scale``=``TRUE``,cluster``=``"hclust"``,cluster_dims``=``3L``,k``=``3L``)`\
`a`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``d``,``settings``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``ledger``)`\
`r`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``a``,title``=``"Constructed RCBD: individual PCA"``,`\
`                     profile``=``"scientific"``,include_observations``=``FALSE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``r``,``"pca_scientific_report"``)``,``r``$``session_role``==``"analysis"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``r``$``tables``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``r``$``notes``)`

Read the stage ledger before discussing the tables. If clustering
failed, the core fit may still be present and valid within its scope,
but the report cannot be described as a completed integrated clustering
analysis. An unavailable optional package should be identified in the
reproduction record. The presence of a report object is not the same as
successful execution of all stages. If the reported variance partition
is not valid for a specialized engine, the report suppresses ordinary
explained-variance interpretation rather than inventing a classical
fraction. That is an important boundary when the package offers numerous
alternative PCA engines with different geometry.

The `include_observations` switch is off by default. This restricts
certain observation-level tables, but the report object still retains
the fit and its sources. The graphical outputs may include point labels
and coordinates, and experimental summaries can contain sensitive group
names. Do not treat this switch as anonymization. For sharing outside a
research group, construct a separately reviewed release dataset and use
only the approved metadata. Review the rendered document and any
interactive HTML for embedded identifiers and data. A private RDS
containing the fit may retain raw or processed information even when it
is not shown in the report.

\
`out`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"pcalab_report_R10_"``)``; `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``out``)`\
`text_manifest`` ``<-`` `[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``r``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out``,``"analysis.md"``)``,figures``=``FALSE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``text_manifest``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rmarkdown"``,quietly``=``TRUE``)`` ``&&`` ``rmarkdown``::`[`pandoc_available`](https://pkgs.rstudio.com/rmarkdown/reference/pandoc_available.html)`(``)``)`` ``{`\
`  ``html_manifest`` ``<-`` `[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``r``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out``,``"analysis.html"``)``,figures``=``FALSE``)`\
`  ``word_manifest`` ``<-`` `[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``r``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out``,``"analysis.docx"``)``,figures``=``FALSE``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``html_manifest``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``word_manifest``)`\
`}`

The Markdown path is text-only. HTML and Word need rmarkdown and a
working Pandoc installation; a PDF additionally requires the selected
LaTeX engine. Interactive HTML requires Plotly, htmlwidgets and
base64enc, and three informative score directions. Do not invoke all
formats indiscriminately in a grading or validation script when
dependencies have not been installed. Record the status of each format
separately. Verify that Word tables remain editable and that figures, if
requested, are embedded images rather than editable statistical objects.
A PDF proof should be reviewed for clipping, table breaks, labels and
missing glyphs. A successful render does not demonstrate that all
formats were rendered or inspected.

### A report can retain a failed optional stage

A useful negative-control exercise is to request an optional workflow
that is unsupported by the current geometry or environment, then inspect
whether the resulting error is represented at the appropriate boundary.
An invalid required fit should fail, whereas an error captured by an
optional stage may allow the core report to proceed. The point is not to
force a particular failure message across every version; it is to ensure
the failure cannot masquerade as a successful analysis. A report should
explicitly state whether a stage was not requested, skipped because a
dependency was absent, failed during computation or completed. Keep
warnings and failure denominators alongside the estimates.

\
`# The report should not change the frozen fit or the committed settings.`\
`old`` ``<-`` `[`serialize`](https://rdrr.io/r/base/serialize.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``a``$``fit``$``eigenvalues``,``a``$``fit``$``scores``,``a``$``settings``)``,``NULL``)`\
`second`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``a``,title``=``"Teaching copy"``,profile``=``"teaching"``)`\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``second``,`[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".md"``)``,figures``=``FALSE``)`\
`new`` ``<-`` `[`serialize`](https://rdrr.io/r/base/serialize.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``a``$``fit``$``eigenvalues``,``a``$``fit``$``scores``,``a``$``settings``)``,``NULL``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(``old``,``new``)``)`\
`# Retain the full selected tables, not just the displayed rows.`\
`for`` ``(``nm`` ``in`` `[`names`](https://rdrr.io/r/base/names.html)`(``r``$``tables``)``)`` ``{`\
`  ``tab`` ``<-`` ``r``$``tables``[[``nm``]``]`\
`  ``if`` ``(`[`is.data.frame`](https://rdrr.io/r/base/as.data.frame.html)`(``tab``)``)`` `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``tab``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``nm``,``".csv"``)``)``,row.names``=``FALSE``)`\
`}`

This is a local proposed acceptance test, not an executed R test. The
serialized fields are checked for unintended modification; a report with
a different title or profile is allowed to differ in presentation. For a
randomized analysis, preserving the original result is especially
important. Do not rely solely on a seed to reconstruct a historical
document after changing R, BLAS, parallel workers or optional engine
versions. Store the original result together with the settings and the
computing environment. A newly reproduced result can then be compared
against the original using scientifically justified tolerances.

## Case B. Numerical benchmark evidence and equivalent estimands

**Question.** A software reviewer wants to assess the accuracy of
ordinary PCA and experimental profile analyses before making any claims
of added scientific value. The package already contains the 09A
independent reference datasets, geometry oracles, clustering results and
a small Monte Carlo pilot. The figures in this chapter reanalyze those
stored outputs. They are not results from a new run of the R package.
The benchmark driver was originally tied to the version 0.8.0.9001, and
its exact version guard prevents direct execution against the later R10
snapshot. A version-adapted copy is provided under the new validation
folder; the original historical script is retained unchanged. The
adapted copy needs to be executed and evaluated locally. A changed
version guard is not evidence that all comparisons pass.

The ordinary PCA numerical benchmark should compare like geometries. For
a centered matrix, sample covariance eigenvalues use the denominator
$`n-1`$. Some external engines use uniform weights summing to one and
effectively compute a denominator of $`n`$. If the same centered and
scaled matrix is supplied to both engines, the eigenvalue scales differ
by $`n/(n-1)`$. The 09A protocol accounts for such convention
differences for the documented comparators. Verify the actual
preprocessing and weighting before applying a correction. Never choose a
scaling factor merely to force agreement. For algorithms that use
different objective functions, comparing the resulting eigenvalues as
though they represent the same quantity is not appropriate.

![Figure R10-39.1. Independent geometry oracles: contrasting
spectra.](figuresR10/R10_39_1.svg)

Figure R10-39.1. Independent geometry oracles: contrasting spectra.

*Figure R10-39.1. Independent geometry oracles: contrasting spectra.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `oracle_geometry.csv` in the
R10 validation data folder.*

The stored geometry oracles include separated eigenvalues, close or
exact ties, an extreme-observation scenario, mixed units and
experimental profiles. When eigenvalues are distinct, signed
eigenvectors may be compared after resolving their arbitrary signs. At
exact ties, individual basis vectors are not unique; compare projectors
or principal angles for the relevant joint subspace. Even with close
eigenvalues, the projector for a well-separated group of axes can be
more reproducible than each individual axis. The benchmark should not
penalize a correct eigensolver for returning a different valid basis at
a tie. Conversely, a good-looking score plot is not a numerical check of
the eigenvalues, score identity or reconstruction error.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`ref`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``,``"benchmark09A"``,``"reference"``,package``=``"pcaLab"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`dir.exists`](https://rdrr.io/r/base/files2.html)`(``ref``)``)`\
`x`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``ref``,``"separated_uv_profiles.csv"``)``,check.names``=``FALSE``)`\
`X`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``x``[``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``]``)``; `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X``)``<-``x``$``profile_id`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``,scale``=``TRUE``,ncomp``=``2``)`\
`p`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X``,center``=``TRUE``,scale.``=``TRUE``)`\
`U`` ``<-`` ``f``$``loadings``[``,``1``:``2``,drop``=``FALSE``]``; ``W`` ``<-`` ``p``$``rotation``[``,``1``:``2``,drop``=``FALSE``]`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``f``$``eigenvalues``[``1``:``2``]``-``p``$``sdev``[``1``:``2``]``^``2``)``)``<``1e-7``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`norm`](https://rdrr.io/r/base/norm.html)`(`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``U``)``-`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``)``,``"F"``)``<``1e-6``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``f``$``scores``-``f``$``processed_data`[`%*%`](https://rdrr.io/r/base/matmult.html)`U``)``)``<``1e-7``)`

These are acceptance criteria based on the original numerical protocol.
A successful comparison in this single controlled example would
establish a limited numerical equivalence, not validate all engines or
statistical inference. Repeat across contrasting cases, including
high-dimensional data, rank deficiency, nearly tied eigenvalues and the
supported preprocessing alternatives. For experimental profile analyses,
compare the actual means or adjusted means before comparing their PCA
geometry. Two incorrectly aggregated datasets may produce similar
variance percentages by coincidence. Check treatment keys, weights,
estimability, block effects and sample sizes. The target should be
defined independently of the software result.

### Clustering metrics need comparable support

The 09A stored clustering examples contain known latent labels for
simulated observations. The reported adjusted Rand index compares
assigned groups with these known labels on the subset of observations
that the method actually grouped. Density methods can assign some
observations to noise. The resulting conditional ARI must therefore be
read together with the coverage fraction. A method that groups only a
small, easily separated subset may have a high conditional ARI without
providing a useful classification for the full dataset. This is
analogous to the distinction between interval coverage conditional on
emission and coverage over all attempted simulation samples. The
denominators must be explicit.

![Figure R10-39.2. Clustering quality must be interpreted with
coverage.](figuresR10/R10_39_2.svg)

Figure R10-39.2. Clustering quality must be interpreted with coverage.

*Figure R10-39.2. Clustering quality must be interpreted with coverage.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `oracle_clustering.csv` in the
R10 validation data folder.*

The independent examples show that the label `well_separated` refers to
the original constructed latent centers, not necessarily to complete
separation after standardization and dimensional reduction. In the
stored result, Ward, k-means and the Gaussian mixture group every
observation, whereas DBSCAN leaves some observations as noise. These
particular configurations are not an exhaustive search of methods and
hyperparameters. Do not infer a universal method ranking or superiority
from the figure. A fair comparison specifies the geometry,
preprocessing, selected axes, hyperparameter selection rule and whether
truth labels were used in tuning. Truth labels should generally be
reserved for evaluation in a simulation rather than leaked into
unsupervised fitting choices.

The number of identified groups is also not sufficient to compare a
mixture model, a fuzzy partition and a density clustering. The methods
have different objectives and interpretations. In a Gaussian mixture,
the number of mixture components may differ from the number of
scientifically meaningful clusters. A density method can find connected
regions with nonconvex shapes. The adjusted Rand index (Hubert and
Arabie, 1985) is invariant to permutation of class labels, which is
useful for comparing partitions, but its interpretation still depends on
which observations participate. A comparative table should preserve the
coverage, chosen number of groups, tuning parameters and uncertainty
about the result. Do not convert noise into a coherent additional
cluster simply to compute a metric.

\
`cl`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``ref``,``"oracle_clustering.csv"``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``cl``$``coverage``,``cl``$``grouped``/``cl``$``n``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cl``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"scenario"``,``"method"``,``"k"``,``"coverage"``,``"ari_grouped"``,``"silhouette"``)``]``)`

This recipe checks the stored independent table. It does not rerun any R
clustering engine. The actual R benchmark must execute the relevant
methods, record failures, and compare each result with the appropriate
reference. If stochastic algorithms use different random initialization
conventions across languages, exact partition equality is not a
universal acceptance criterion. Compare objectives, recovery measures,
reproducibility and performance under declared settings. The underlying
reference code and data remain available for audit.

## Case C. Bootstrap coverage, interval emission and Monte Carlo precision

**Question.** A methodologist wants to decide whether the independent
pilot is sufficient to support a scientific claim about bootstrap
confidence intervals. The original 09A pilot used two Gaussian
correlation scenarios, 120 independently generated datasets per scenario
and 199 resampling attempts per dataset. It targeted the contribution of
V1 to PC1 and the joint communality of V1 over PCs 1 and 2. These are
different estimands with different scales. The eligibility rules screen
unstable axes and insufficient valid draws. The pilot is a useful
methodological demonstration, but it does not calibrate the R
implementation and is not a definitive simulation study. The current
phase reanalyzes its saved summaries and replicate-level interval
endpoints.

Define $`M`$ as the number of independently generated datasets, $`E`$ as
the number for which the procedure emits an interval for the target, and
$`C`$ as the number of emitted intervals covering the known truth. Three
quantities are relevant: emission $`E/M`$, conditional coverage $`C/E`$
when $`E>0`$, and joint emission and coverage $`C/M`$. These obey the
product identity $`C/M=(E/M)(C/E)`$. When every sample emits an
interval, conditional coverage and joint coverage coincide. When
eligibility rules suppress results, the conditional coverage alone may
give a misleading picture of the procedure’s practical behavior.

![Figure R10-39.3. Pilot uncertainty: report all three
denominators.](figuresR10/R10_39_3.svg)

Figure R10-39.3. Pilot uncertainty: report all three denominators.

*Figure R10-39.3. Pilot uncertainty: report all three denominators.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `pilot_summary.csv` in the R10
validation data folder.*

For the near-tie PC1 contribution, the stored pilot emitted 114
intervals from 120 datasets, and 113 of those covered the target.
Conditional coverage is approximately 99.12%, but joint emission and
coverage is 94.17%. The remaining six datasets without an emitted
interval do not have a coverage event. It would be incorrect to describe
the method as producing valid 99% coverage across all datasets. For the
near-tie joint communality target, all 120 intervals were emitted, but
only 107 covered, yielding about 89.17%. This demonstrates that even a
stable joint subspace may have imperfect interval calibration. These
numbers concern the stated synthetic pilot only.

An additional issue is interval width. Very broad intervals may have
high coverage but little scientific utility. Conversely, extremely
narrow intervals may be overconfident. Review coverage and width
together with emission and the target scale. The figure below shows the
stored interval widths among emitted intervals. The contribution and
communality are not on the same scale: contribution is a percentage
while communality is a fraction. Do not directly compare the raw widths
across those two estimands as though they had identical units. Compare
widths within the same target and scenario, or use an explicitly defined
normalization where justified.

![Figure R10-39.4. Pilot interval widths among emitted
intervals.](figuresR10/R10_39_4.svg)

Figure R10-39.4. Pilot interval widths among emitted intervals.

*Figure R10-39.4. Pilot interval widths among emitted intervals.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `pilot_replicates.csv` in the
R10 validation data folder.*

\
`sumtab`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``ref``,``"pilot_summary.csv"``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``sumtab``$``report_rate``*``sumtab``$``conditional_coverage``,`\
`                            ``sumtab``$``reported_and_covered``)``)``)`\
`replicates`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``ref``,``"pilot_replicates.csv"``)``)`\
`replicates``$``width`` ``<-`` ``replicates``$``upper``-``replicates``$``lower`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`aggregate`](https://rdrr.io/r/stats/aggregate.html)`(``width``~``scenario``+``metric``,``replicates``,``median``,na.rm``=``TRUE``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``sumtab``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"scenario"``,``"metric"``,``"replicates"``,``"reported"``,``"covered"``,`\
`               ``"conditional_coverage"``,``"reported_and_covered"``)``]``)`

The approximate Monte Carlo standard error of a proportion based on
$`m`$ independent Bernoulli events is $`\sqrt{\hat p(1-\hat p)/m}`$. For
conditional coverage in the pilot, the denominator is the number of
emitted intervals, not necessarily the number of independent datasets.
This approximation is a descriptive precision measure; near the
boundaries zero and one, a binomial confidence interval may be
preferable. The intervals plotted around conditional coverage in the
independent reference are approximate normal intervals, not calibrated
uncertainty intervals for pcaLab performance. Their purpose is to show
the limited precision of the pilot. A complete simulation report should
use suitable binomial uncertainty estimates and specify whether
inference is conditional on emission.

![Figure R10-39.5. Planning Monte Carlo precision, not bootstrap
B.](figuresR10/R10_39_5.svg)

Figure R10-39.5. Planning Monte Carlo precision, not bootstrap B.

*Figure R10-39.5. Planning Monte Carlo precision, not bootstrap B.
Independent Python reference or reanalysis of stored 09A independent
evidence, not evaluated R output. Source: `mcse_planning.csv` in the R10
validation data folder.*

With nominal coverage 0.95 and 1000 independent datasets, the planning
MCSE is approximately 0.00689, or 0.689 percentage points. With 120
datasets it is approximately 0.0199, nearly two percentage points.
Increasing the number of bootstrap attempts within each dataset reduces
the simulation noise of that dataset’s bootstrap quantiles or selection
frequency. Increasing the number of independent datasets improves the
precision of the estimated operating characteristics. These are separate
simulation budgets, often denoted $`B`$ and $`M`$. A large $`B`$ does
not compensate for an inadequate number of independent simulated
datasets, and a large $`M`$ does not remove errors from poor bootstrap
quantile estimation within each dataset.

### Plan the expanded scientific benchmark

The 09A README proposes larger studies with at least 1000 independent
Monte Carlo samples and at least 999 bootstrap attempts, with new seeds
and contrasting regimes. This is a planning starting point rather than a
universal requirement. Before executing a large study, define the
expected precision of the performance measures, the scenarios, resource
limits, failure policies and comparison methods. Investigate sample
size, number of variables, covariance structure, eigengaps, non-Gaussian
distributions, missingness, casewise contamination, block sampling and
other forms of dependence. For a block experiment, simulate the
experimental design and the unit-level variation explicitly. It is not
sufficient to take an IID Gaussian benchmark and relabel arbitrary rows
as blocks. The resampling scheme must match the intended sampling
population and the design.

For selection criteria, compare the strict Ovalles-Collins magnitude
rule at cutoffs 0.50, 0.60 and 0.70, contributions relative to the
average reference, and other scientifically appropriate criteria. Define
the truth independently, for example through a planted loading structure
or a target correlation magnitude under the generating model. A variable
that has a small true loading may still be important agronomically, so
the simulation’s definition of a true positive is a mathematical target
rather than a universal statement of scientific relevance. Evaluate
false selections, missed selections, stability and dependence on the
threshold. Include near-tied axes, where axis-specific truth becomes
weakly identified. If the target is a joint subspace, use corresponding
joint metrics rather than forcing a component label.

For experimental ASCA, calibrate type I error under an appropriate null
generating mechanism and evaluate power under explicitly stated
alternative effects. Preserve the actual randomization or
exchangeability structure in simulation and permutation. Fixed-effect
permutation, mixed-model descriptive decomposition and independent-plot
analysis are distinct procedures. The current package restricts some
inferential extensions; do not claim calibrated inference for an
unsupported mixed-model or repeated-measure procedure. A review should
identify those limits and distinguish them from tests that have actually
been completed. If a method fails frequently under a scenario, report
the rate and reason rather than discarding those replicates to make the
performance table look better.

### Timing and memory are separate endpoints

The original benchmark protocol includes timing comparisons and parallel
reproducibility checks. Those R timings are not available from the
current environment. The new R10 driver retains the same historical test
logic with the version guard adapted; run it locally before making
performance claims. Record the R version, operating system, processor,
BLAS, thread settings, package versions, worker count and dataset size.
Alternate the order of methods or randomize it according to a declared
scheme to reduce bias from warm-up and caching. Retain individual timing
repetitions rather than only the fastest run. If startup and
serialization dominate the total time at small sample sizes, report that
rather than interpreting a lack of speedup as a flaw in the statistical
method.

Object size is not peak resident memory. Parallel workers may each
allocate copies of data and intermediate results. An external
measurement of process and worker memory is needed for a claim about
peak memory consumption. A memory guard describes a requested bound, not
measured memory. Measure the total process tree when relevant and report
the measurement method. Reproducibility checks should compare the
planned seed streams, attempt ledger, valid draws, summaries and cluster
coassociation, allowing for defensible numeric tolerances where linear
algebra backends differ. Do not treat identical elapsed time or
byte-identical files as necessary conditions of mathematical
equivalence.

## Five solved exercises

**Exercise 1.** A simulation produces 120 datasets, emits 114 intervals
and covers the truth in 113. Calculate emission, conditional coverage
and joint emission and coverage.

**Solution.** Emission is $`114/120=0.95`$. Conditional coverage is
$`113/114\approx0.99123`$. Joint emission and coverage is
$`113/120\approx0.94167`$. Their product identity holds. The conditional
result excludes the six cases with no emitted interval and must not be
reported as unconditional coverage. Report both denominators and the
rule used to decide whether to emit.

**Exercise 2.** How many independent datasets are needed to achieve a
planning Monte Carlo standard error of at most 0.005 at a proportion of
0.95?

**Solution.** Solve $`\sqrt{0.95(0.05)/M}\leq0.005`$. Squaring gives
$`M\geq0.0475/0.000025=1900`$. This is a planning calculation for a
simple independent proportion. If conditional emission is below one, the
number of eligible datasets can be smaller than $`M`$ and a larger
overall simulation may be needed. The number of bootstrap attempts
within each dataset is an additional choice.

**Exercise 3.** Two methods return the same leading two-dimensional
projector at an exact tie but different individual eigenvectors. Is this
a numerical regression?

**Solution.** Not necessarily. At an exact tie, any orthonormal basis of
the tied eigenspace is valid. Compare the joint projector, relevant
eigenvalues, orthogonality and reconstruction identities. Individual
axis-specific quantities may differ because their directions are not
identified. A benchmark that requires a particular arbitrary basis would
reject legitimate implementations. A rotation is not proof of a
scientific difference unless the estimand concerns an identifiable
direction.

**Exercise 4.** A density method groups 100 of 120 simulated rows and
reports an ARI computed only on those rows. Another method groups all
120. Can the ARI values alone determine which method better recovers the
full classification?

**Solution.** No. The density method’s coverage is $`100/120=0.8333`$.
The ARI applies to a different subset than the full-coverage method’s
ARI. Report conditional performance and coverage together, and evaluate
a prespecified full-data loss or a common subset when appropriate. The
treatment of noise is part of the methodological decision. Do not
silently recode all noise as one coherent group.

**Exercise 5.** An HTML report is rendered successfully, but its figure
ledger contains one failed figure. Does the output establish that the
analysis and all graphics are validated?

**Solution.** No. Rendering and analysis are separate stages. Inspect
the figure failure, the analytical stage ledger, dependency availability
and the underlying estimates. The successful document may still be
useful as a partial report, provided its missing figure and scope are
explicit. Re-render only after resolving the figure issue or
intentionally omitting it with a documented rationale. Preserve the
original analysis snapshot so that the correction does not change the
estimates.

## A reproducibility dossier and release decision

A package release intended for a scientific publication should provide
the source archive, version and commit identifier where available, a
documented build and check result, dependency versions, the independent
benchmark scripts and input data, raw simulation ledgers, analysis
scripts, numerical acceptance rules, figures and tables, and a concise
statement of limitations. A reviewer should be able to distinguish
independent reference calculations from results generated by the
package. If an optional engine was unavailable, its validation remains
pending; skipped tests are not passing tests. A manuscript can describe
the implemented workflow and its design before all benchmarks are
complete, but it should not assert superiority, calibrated uncertainty
or speed gains without the corresponding evidence.

The original 09A benchmark driver requires its historical package
version. For the R10 snapshot, use `benchmark_09A_R10.R` in the
installed `validation/editorial09BR10` folder. The driver changes only
the version check and explanatory header from the original. It retains
the existing argument interface, including the pilot limit of at most
120 simulated datasets. An expanded study with more than 120 samples
needs an explicitly revised scenario generator and driver; increasing a
command-line argument beyond its validated range is not an implemented
expansion. The new driver is supplied for local execution, not presented
as a completed benchmark. Start with a smoke run and inspect all results
before allocating a larger budget. Save the exact input and output
paths, session log and ledger. The Windows validation instructions
provide the commands.

The release audit should separately record documentary completeness,
mathematical verification, R runtime tests, rendering and browser
checks, scientific simulation calibration and distribution checks. The
independent reference figures in this chapter support a precise
interpretation of the existing pilot and planning calculations. They do
not demonstrate new pcaLab performance. When the full validation is
complete, use the measured R results to update the report and
publication plan, including negative results and unresolved limitations.

## Advanced benchmark design: separate correctness, operating characteristics and cost

### A hierarchy of acceptance criteria

A scientific software benchmark should not use one omnibus score to
summarize numerical accuracy, inferential calibration and runtime. These
properties answer different questions. A deterministic numerical test
asks whether a known input produces an expected output under a specified
algorithm and convention. For ordinary PCA this includes eigenvalues,
orthonormality, reconstruction and coordinate identities. For
experimental profiles it includes aggregation, adjustment, estimability
and the correct active observations. For clustering it includes the
mapping from input geometry to partition and the validity of computed
metrics. A regression test may compare against stored output or an
independent implementation, provided the comparison respects the
estimand. These tests are the foundation for later scientific
evaluation, but they cannot by themselves establish operating
characteristics over repeated samples.

A simulation study asks how a procedure behaves over data generated from
a known population or experimental mechanism. Its endpoints may include
error rates, bias, interval width, coverage, failure rate, stability and
recovery of a known structure. Unlike a deterministic test, an
individual result can legitimately deviate from the truth. The relevant
quantities are the distribution of such deviations and the precision
with which the study estimates them. A simulation study must record
independent replication, scenario definitions and seeds. Choosing
scenarios after inspecting results can introduce selective reporting.
Exploratory pilot findings are useful for planning, but the confirmatory
simulation plan should be specified before running the expanded
experiment.

A computational benchmark asks how much time and memory a particular
implementation requires under declared conditions. Comparisons should
use the same task, data and relevant accuracy requirements. An algorithm
that returns only two components is not directly comparable in cost to
one that computes and stores the complete spectrum unless that
difference is part of the question. A procedure that refits PCA and
experimental means for every bootstrap sample addresses a different
computational task from a procedure that reuses the original geometry.
Reporting the latter as simply faster without explaining the statistical
distinction would be misleading. If two methods estimate different
targets, their costs can still be compared descriptively, but not as a
speed comparison for an identical task.

### Build an evidence matrix for the release

For each proposed feature, define the statistical target, reference
calculation, numerical or inferential acceptance criterion, expected
failure behavior, test environment and evidence file. Classical PCA
should be compared with a standard SVD or eigensystem on the same
processed matrix. Mean aggregation should be checked against direct
calculations by treatment key. Adjusted means should be compared with a
model specification and common marginal reference distribution.
Clustering metrics should be tested on simple partitions with known
identities and on realistic constructed cases. Bootstrap procedures
should be checked for preservation of sampling units, deterministic seed
streams and correct denominators before their statistical coverage is
evaluated. Graphics should be checked against stored coordinates and
metadata. Report assembly should preserve the original committed
estimates. These distinct checks allow a reviewer to locate the evidence
for each claim.

The 09A original protocol uses reference geometry tolerances such as
relative eigenvalue error of at most $`10^{-7}`$ and projector Frobenius
error of at most $`10^{-6}`$. Those are engineering tolerances for the
controlled examples, not confidence levels or hypothesis tests. A
tolerance for a numerical identity should account for data scale and
conditioning; a fixed absolute tolerance may be inappropriate for a
large covariance spectrum. The test can normalize by an appropriate norm
when comparing quantities with different magnitudes. The treatment of
exact or near ties should be explicit. A difference in an individual
eigenvector at a tie is not necessarily an error, while a large
projector difference for a well-separated subspace merits investigation.

Record the denominator for every performance quantity. For interval
coverage, distinguish the number of generated datasets, valid fits,
eligible targets, emitted intervals and covered intervals. For
clustering, distinguish the original sample, available observations and
grouped observations. For a consensus matrix, distinguish coassignment
from pair availability. For timing, record the number of attempted and
completed repetitions. A method that fails on difficult examples can
appear better if only successful cases are retained. A release dossier
should make this selective support visible. Do not recode an invalid
result as zero unless zero is scientifically the correct value for that
result. Missing and invalid estimates are often meaningful diagnostics.

### Plan a resource-aware validation sequence

Start with an inexpensive deterministic smoke test that verifies data
availability, version compatibility, required dependencies and the
essential geometry. If a smoke test fails, diagnose it before allocating
resources to simulation. Run the full unit test suite and identify
optional engines that were unavailable. Next run the comparative
reference cases and inspect the ledgers. Then execute a pilot simulation
to establish runtime, failure behavior and the plausibility of the
generating mechanisms. The historical driver supplied in this release
supports the original pilot budget; it should not be represented as a
complete expanded scientific benchmark. A larger study needs additional
code, explicit scenarios and a reproducible allocation of random
streams.

Use the pilot to estimate the cost of a larger run and decide whether a
staged design is appropriate. For example, if the initial aim is to
estimate conditional coverage to within about half a percentage point of
Monte Carlo standard error at a true value near 0.95, approximately 1900
eligible independent datasets are required under a simple binomial
approximation. If the emission rate is about 0.8, the total number of
generated datasets must be larger to obtain that eligible count. This
calculation is a planning approximation, not a stopping rule that
guarantees a given confidence interval. The final simulation should
report achieved precision and uncertainty, not only the intended budget.

The bootstrap attempt count should be chosen separately. With $`B=199`$,
an empirical frequency near 0.5 has an approximate Monte Carlo standard
error of $`\sqrt{0.25/199}\approx0.0354`$ even before accounting for
ineligible draws. With $`B=999`$ the corresponding value is about
0.0158. These are idealized independent-draw calculations conditional on
a fitted dataset and do not quantify sampling uncertainty in the
original observations. Percentile interval endpoints depend on the
density near their target quantiles, so a frequency-based standard error
alone is insufficient to choose the bootstrap budget for interval
estimation. Inspect the stability of results across larger attempt
counts and report actual eligible draws.

For scientific publication, the strongest argument for pcaLab is not
that ordinary PCA can reproduce an eigendecomposition, since many
packages already perform that calculation. The differentiating question
is whether its integrated experimental, clustering, interpretation and
uncertainty workflows give transparent, correct and useful results for
the scientific questions they address. Compare the relevant components
with established implementations and show where the integrated workflow
changes the estimand, reveals instability or improves reproducibility.
Avoid claiming novelty for a previously published selection criterion or
standard clustering algorithm. A negative finding, such as unstable
axis-specific selection under near ties, can be a meaningful scientific
result if the conditions and limitations are clearly documented. The
publication claim must follow the actual completed validation rather
than the planned functionality.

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

Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of
Classification*, 2, 193–218. [DOI](https://doi.org/10.1007/BF01908075).
