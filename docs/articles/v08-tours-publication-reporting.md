# Exploration and Communication: Tours, Publication-Ready Figures, Tables, and Reproducible Reports

> **Execution status.** This is an instructional source for pcaLab
> 0.8.0.9010. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial.

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

Run this initialization once in a clean local R session before following
the examples.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`

## Exploration and Communication: Tours, Publication-Ready Figures, Tables, and Reproducible Reports

**Package:** `pcaLab`\
**Target version:** `0.8.0.9009` (source candidate; R execution pending)
**Role in the vignette system:** Exploratory projection beyond a single
PCA plane and the complete communication layer for figures, tables,
exports, and reproducible reports.

> This source is intentionally instructional. It is not precompiled
> here. Code that requires an optional backend is guarded in the
> examples or should be run only after
> [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)
> confirms availability.

### Visual summary

![Exploration and reproducible communication: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_08.svg)

Exploration and reproducible communication: scientific teaching
infographic, diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Learning objectives

The reader will learn to:

1.  understand why PCA provides only one variance-maximizing projection
    among many possible views;
2.  use local, grand, guided, radial, and history tours appropriately;
3.  compare projection histories without converting exploratory
    animation into inferential evidence;
4.  create scree, score, loading, correlation-circle, contribution,
    cos², diagnostic, inference, stability, trajectory, eigenfunction,
    reconstruction, and 3D figures;
5.  export PDF/SVG vector graphics and high-resolution TIFF/PNG files;
6.  produce publication-ready eigenvalue, loading, score, variable,
    diagnostic, preprocessing, dimensionality, inferential, bootstrap,
    and association tables;
7.  export tables in reproducible machine-readable and document-ready
    formats;
8.  generate a structured analysis report with
    [`pca_report()`](https://wep69.github.io/pcaLab/reference/pca_report.md).

### Scope and relationship to the other vignettes

This vignette is intentionally focused. It develops the topics below in
depth and avoids reproducing material assigned to other blocks.

**Developed here:** Exploratory projection beyond a single PCA plane and
the complete communication layer for figures, tables, exports, and
reproducible reports.

**Not developed here:** Method choice and failure modes are deliberately
reserved for the final decision-oriented vignette.

### R04 data registry

Run the following once before the new recipes. All R chunks remain
unevaluated in this reading edition. Historical recipes retained below
may require additional setup or optional dependencies.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`root`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, package``=``"pcaLab"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``root``)``)`\
`registry`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``,``"dataset_registry.csv"``)``, stringsAsFactors``=``FALSE``)`\
`get_case`` ``<-`` ``function``(``id``)`` ``{`\
`  ``r`` ``<-`` ``registry``[``registry``$``dataset``==``id``,,drop``=``FALSE``]`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``r``)``==``1L``)`\
`  ``d`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``,``"datasets"``,``r``$``file``)``,stringsAsFactors``=``FALSE``)`\
`  ``vars`` ``<-`` `[`strsplit`](https://rdrr.io/r/base/strsplit.html)`(``r``$``response_columns``,``";"``,fixed``=``TRUE``)``[[``1L``]``]`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(``data``=``d``, x``=`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``[``,``vars``,drop``=``FALSE``]``)``, registry``=``r``)`\
`}`

## Part I. Touring and exploratory projection

### 42. PCA gives one variance-maximizing view; tours explore alternatives

A two-dimensional PCA plot is only one projection of a high-dimensional
cloud.

[`pca_tour()`](https://wep69.github.io/pcaLab/reference/pca_tour.md)
uses the fitted PCA loading plane as the starting basis.

#### 42.1 Local tour

A local tour explores nearby rotations and asks whether the visible PCA
structure persists under small perturbations.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(`\
`    ``fit``,`\
`    type ``=`` ``"local"``,`\
`    dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`    group ``=`` ``meta``$``treatment``,`\
`    angle ``=`` ``pi`` ``/`` ``10``,`\
`    max_frames ``=`` ``60`\
`  ``)`\
`}`

#### 42.2 Grand tour

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(`\
`    ``fit``,`\
`    type ``=`` ``"grand"``,`\
`    dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`    group ``=`` ``meta``$``treatment``,`\
`    max_frames ``=`` ``60`\
`  ``)`\
`}`

#### 42.3 Guided tour

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(`\
`    ``fit``,`\
`    type ``=`` ``"guided"``,`\
`    dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`    group ``=`` ``meta``$``treatment``,`\
`    max_frames ``=`` ``60`\
`  ``)`\
`}`

#### 42.4 Radial tour

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(`\
`    ``fit``,`\
`    type ``=`` ``"radial"``,`\
`    dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`    variable ``=`` ``1``,`\
`    max_frames ``=`` ``60`\
`  ``)`\
`}`

#### 42.5 Save a tour history

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``tour_history`` ``<-`` `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(`\
`    ``fit``,`\
`    type ``=`` ``"history"``,`\
`    dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`    max_frames ``=`` ``40``,`\
`    save_history ``=`` ``TRUE`\
`  ``)`\
`}`

#### 42.6 Export GIF when supported

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`\
`  `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)`` ``&&`\
`  `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"gifski"``, quietly ``=`` ``TRUE``)`\
`)`` ``{`\
`  `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(`\
`    ``fit``,`\
`    type ``=`` ``"local"``,`\
`    dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`    group ``=`` ``meta``$``treatment``,`\
`    gif_file ``=`` ``"pca_local_tour.gif"``,`\
`    max_frames ``=`` ``50`\
`  ``)`\
`}`

#### 42.7 Compare projection histories

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``tour_cmp`` ``<-`` `[`pca_tour_compare`](https://wep69.github.io/pcaLab/reference/pca_tour_compare.md)`(`\
`    ``fit``,`\
`    dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``,`\
`    max_bases ``=`` ``50``,`\
`    angle ``=`` ``pi`` ``/`` ``8`\
`  ``)`\
\
`  `[`names`](https://rdrr.io/r/base/names.html)`(``tour_cmp``)`\
`}`

#### Interpretation

Tours are not decorative animation. They answer a useful diagnostic
question:

**Is the visually compelling pattern in the PCA plane stable, or does
another nearby projection reveal a substantially different structure?**

A grand or guided tour can also reveal clustering or nonlinear structure
that variance-maximizing PCA does not emphasize.

------------------------------------------------------------------------

## Part II. Publication-ready figures and tables

### 43. Figure gallery

The main static figure types are:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`# Component spectrum.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"scree"``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"cumulative"``)`\
\
`# Observations.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"scores"``, dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"scores"``, dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``3``)``, group ``=`` ``meta``$``treatment``)`\
\
`# Variables.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"loadings"``, component ``=`` ``1``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"correlation_circle"``, dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"contributions"``, component ``=`` ``1``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"cos2"``, component ``=`` ``1``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"biplot"``, dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``)`\
\
`# Diagnostics.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"diagnostics"``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"reconstruction"``)`\
\
`# Inference and stability.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"bootstrap_loadings"``, component ``=`` ``1``, bootstrap ``=`` ``boot``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"eigen_ci"``, bootstrap ``=`` ``boot``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"inference_axes"``, inference ``=`` ``ptest``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"dimension_selection"``, selection ``=`` ``selection``)`

For functional PCA:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit_fpca``, ``"eigenfunctions"``)`

For dynamic PCA:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit_dyn``, ``"trajectory"``)`

#### 43.1 Interactive three-dimensional score plot

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``p3`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`    ``fit``,`\
`    type ``=`` ``"scores3d"``,`\
`    dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``3``)``,`\
`    group ``=`` ``meta``$``treatment`\
`  ``)`\
\
`  ``p3`\
`}`

#### 43.2 Export publication figures

Vector PDF:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_export_plot`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)`(`\
`  ``p_scores_grouped``,`\
`  ``"pca_scores.pdf"``,`\
`  width ``=`` ``7``,`\
`  height ``=`` ``5``,`\
`  dpi ``=`` ``600`\
`)`

Vector SVG:

\
[`pca_export_plot`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)`(`\
`  ``p_biplot``,`\
`  ``"pca_biplot.svg"``,`\
`  width ``=`` ``7``,`\
`  height ``=`` ``5``,`\
`  dpi ``=`` ``600`\
`)`

High-resolution TIFF:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_export_plot`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)`(`\
`  ``p_diag``,`\
`  ``"pca_diagnostics.tiff"``,`\
`  width ``=`` ``7``,`\
`  height ``=`` ``5``,`\
`  dpi ``=`` ``600`\
`)`

High-resolution PNG:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_export_plot`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)`(`\
`  ``p_scree``,`\
`  ``"pca_scree.png"``,`\
`  width ``=`` ``7``,`\
`  height ``=`` ``5``,`\
`  dpi ``=`` ``600`\
`)`

#### Figure principles

1.  Label axes with the component and explained variance when the engine
    defines ordinary variance partition.
2.  Show observed scores when possible.
3.  Distinguish supplementary group information from model-fitting
    information.
4.  Use color together with shape where group identification matters.
5.  Use accessible palettes and readable symbols.
6.  Avoid implying statistical significance from visual separation
    alone.
7.  Report the preprocessing used to obtain the plotted coordinates.
8.  Avoid showing only PC1-PC2 if important structure is retained in
    later axes.
9.  For robust fits, show diagnostic distance maps in addition to
    ordinary score plots.
10. For bootstrap inference, show uncertainty rather than only point
    loadings.
11. Use vector formats for line art whenever the journal accepts them.
12. Use 600-dpi raster output when raster submission is required.

------------------------------------------------------------------------

### 44. Publication-ready tables

#### 44.1 Eigenvalues

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_eigen`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"eigenvalues"`\
`)`\
\
`tab_eigen`

#### 44.2 Loadings

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_loadings`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"loadings"`\
`)`

#### 44.3 Scores

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_scores`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"scores"`\
`)`

#### 44.4 Variable metrics

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_var`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"variables"``,`\
`  component ``=`` ``1`\
`)`

#### 44.5 Diagnostics

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_diag`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"diagnostics"`\
`)`

#### 44.6 Preprocessing audit

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_prep`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"preprocessing"`\
`)`

#### 44.7 Dimensionality-selection table

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_ncomp`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"ncomp"``,`\
`  selection ``=`` ``selection`\
`)`

#### 44.8 Inferential tables

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_global`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"inference_global"``,`\
`  inference ``=`` ``ptest`\
`)`\
\
`tab_axes`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"inference_axes"``,`\
`  inference ``=`` ``ptest`\
`)`

#### 44.9 Bootstrap eigenvalues

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_boot`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"bootstrap_eigenvalues"``,`\
`  bootstrap ``=`` ``boot`\
`)`

#### 44.10 Association table

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`tab_assoc`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"associations"``,`\
`  inference ``=`` ``ptest``,`\
`  bootstrap ``=`` ``boot``,`\
`  association ``=`` ``assoc`\
`)`

#### 44.11 `gt` tables

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"gt"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``gt_eigen`` ``<-`` `[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`    ``fit``,`\
`    type ``=`` ``"eigenvalues"``,`\
`    format ``=`` ``"gt"`\
`  ``)`\
\
`  ``gt_eigen`\
`}`

#### 44.12 Export formats

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(``tab_eigen``, ``"pca_eigenvalues.csv"``)`\
[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(``tab_eigen``, ``"pca_eigenvalues.tsv"``)`\
[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(``tab_eigen``, ``"pca_eigenvalues.md"``)`\
[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(``tab_eigen``, ``"pca_eigenvalues.tex"``)`

If optional backends are installed:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"openxlsx"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(``tab_eigen``, ``"pca_eigenvalues.xlsx"``)`\
`}`\
\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"gt"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(``tab_eigen``, ``"pca_eigenvalues.html"``)`\
`}`\
\
`if`` ``(`\
`  `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"officer"``, quietly ``=`` ``TRUE``)`` ``&&`\
`  `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"flextable"``, quietly ``=`` ``TRUE``)`\
`)`` ``{`\
`  `[`pca_export_table`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)`(``tab_eigen``, ``"pca_eigenvalues.docx"``)`\
`}`

------------------------------------------------------------------------

### 45. Generate a reproducible PCA report

Markdown output is always supported:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_report`](https://wep69.github.io/pcaLab/reference/pca_report.md)`(`\
`  ``fit``,`\
`  file ``=`` ``"agronomy_pca_report.md"``,`\
`  inference ``=`` ``ptest``,`\
`  selection ``=`` ``selection``,`\
`  bootstrap ``=`` ``boot`\
`)`

HTML is available when `rmarkdown` is installed:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rmarkdown"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_report`](https://wep69.github.io/pcaLab/reference/pca_report.md)`(`\
`    ``fit``,`\
`    file ``=`` ``"agronomy_pca_report.html"``,`\
`    inference ``=`` ``ptest``,`\
`    selection ``=`` ``selection``,`\
`    bootstrap ``=`` ``boot`\
`  ``)`\
`}`

The report records:

- PCA method and engine;
- observations and variables;
- retained components;
- centering and scaling;
- component spectrum;
- variable interpretation;
- observation diagnostics;
- optional permutation inference;
- optional component-number selection;
- optional bootstrap uncertainty;
- interpretation safeguards appropriate to the fitted geometry.

------------------------------------------------------------------------

### Where to continue

Continue to `09-method-choice-limitations-validation.Rmd` before
finalizing a scientific analysis or package validation.

### Reproducibility note

The examples use package-generated or explicitly simulated teaching
data. They demonstrate workflow and interpretation, not empirical
evidence. For stochastic procedures, set and report a seed. For optional
engines, record backend versions with
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) and preserve
the preprocessing specification used to create the fitted object.

### Editorial presets (0.6.0.9001)

A local style separates presentation choices from the statistical fit.
The single-column preset uses 85 by 65 mm and 9 pt text; the
double-column preset uses 180 by 120 mm and 11 pt. Both suggest 600 dpi
for raster figures. The presentation preset uses a 16:9 canvas and 16 pt
text. These are starting points, not requirements imposed by a journal.
Check final-size legibility, colour discrimination, and the installed
font.

\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"single_column"``, legend_position ``=`` ``"bottom"``)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"scores"``, group ``=`` ``iris``$``Species``, style ``=`` ``style``)`\
[`pca_export_plot`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)`(``p``, ``"scores.png"``, width ``=`` ``style``$``width_in``,`\
`                height ``=`` ``style``$``height_in``, dpi ``=`` ``style``$``dpi``)`\
`# Same style and group universe for the existing interactive view:`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, ``"scores3d"``, dims ``=`` ``1``:``3``, group ``=`` ``iris``$``Species``, style ``=`` ``style``)`

For related figures, create a named colour map once from the complete
ordered category universe, or retain that universe in a factor. Use
distinct shapes and direct labels, not colour alone. More than eight
categories require additional visual separation; the HCL fallback is not
guaranteed to distinguish all groups. The new categorical palette
darkens three of the legacy colours to improve contrast against white;
this is not a certification of colour-vision accessibility. Grayscale is
useful for print but may still require labels or facets.

[`pca_style_plot()`](https://wep69.github.io/pcaLab/reference/pca_style_plot.md)
applies a local theme to existing ggplot objects or a layout to Plotly
objects. The default preserves existing colour and fill scales; supply
explicit discrete categories only when every observed category is
included. The Plotly layout does not recolour existing traces or impose
physical dimensions. A vector device is independent of raster dpi. The
current release still requires local rendering and export validation.

### Experimental score plots: active and supplementary points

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

### Variable contributions and conditional bootstrap intervals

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

### Ovalles-Collins graphics: observed selection and bootstrap sensitivity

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

### Audited publication export (07G)

The legacy
[`pca_export_plot()`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)
remains unchanged. For reproducible physical dimensions, use
[`pca_export_figure()`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)
and retain its manifest. Use the same style at plot construction and
export: the exporter does not restyle figures. PDF and SVG are
vector-capable containers, not guarantees of all-vector content. The
raster pixel budget limits requested dimensions, not actual memory. HTML
export uses Pandoc and can still contain user-supplied external URLs;
test offline in a browser. Export static projections instead of treating
WebGL screenshots as vector figures.

\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
`p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f``, ``"scores"``, style``=``style``)`\
[`dir.create`](https://rdrr.io/r/base/files2.html)`(``"figures"``, showWarnings``=``FALSE``)`\
`manifest`` ``<-`` `[`pca_export_batch`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``"scores.pdf"``=``p``, ``"scores.png"``=``p``)``,`\
`                             ``"figures"``, style``=``style``)`\
`manifest``$``ledger`\
`manifest``$``manifest`\
[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``"figures/scores.png"``, ``style``)`

Review labels, font substitution, clipping, uncertainty, contrast in
grayscale and simulated colour-vision deficiencies, axis proportions and
source identities manually. A header check is not a complete image
decoder, measured DPI, accessibility certification or font audit. Re-run
the installed gallery script in
`system.file("validation", "gallery_07G.R", package="pcaLab")` for local
rendering and preserve its logs.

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

## Part III. The graphical estimand and reproducible communication

### A figure is a measurement of an analysis, not an independent result

A projection figure can help the reader understand a multivariate
dataset, but its interpretation depends on the fitted coordinate system,
the data represented, and the display decisions. A plot of PC1 against
PC2 for an individual-level PCA is not interchangeable with a plot of
treatment means fitted in their own standardized coordinate system. The
two graphs may share axis names yet describe different matrices. An
experimental label can be a supplementary annotation without being an
input to the fitting objective. A large separation between two treatment
colors in a descriptive score plot is not a significance test. The
figure caption should identify which observations are active and which
are projected, whether centroids are computed in the individual metric
or are active profiles, and how the response columns were transformed.

The communication goal determines the figure. An analyst investigating
the sensitivity of a conclusion may need many exploratory plots with
different projection directions. A reader evaluating a published claim
needs a small set of prespecified, clearly labeled figures linked to
tables. A teacher may prefer an animation with a continuously rotating
basis and a low-dimensional example for which the geometric identity can
be verified by hand. These purposes do not require identical visual
designs. Exploratory selection must not be hidden, however. A guided
projection deliberately seeks a feature such as separation or
low-density structure, so its apparent structure may be stronger than
that of an arbitrary projection. A conclusion obtained after searching
many views should be described as exploratory and evaluated
independently where possible.

The foundational treatment of PCA in Bro and Smilde
([2014](#ref-BroSmilde2014)) is helpful because it connects the
geometric representation with interpretation of measurements. In an
orthogonal projection, the coordinates are not a drawing convenience;
they are the coefficients of the original observations relative to
chosen directions. This provides a quantitative basis for reviewing
figure choices. Throughout this chapter the independent SVG figures
illustrate the actual computed geometry of synthetic data, rather than
images produced by executing the R package. The code recipes use the
package’s public figure and report APIs and remain pending local
validation.

### Deriving the effect of changing the displayed plane

Let $`Z`$ be the processed observation matrix and $`A`$ a $`p\times 2`$
orthonormal basis, so $`A^\top A=I_2`$. The plotted coordinates are
$`T_A=ZA`$. The squared distance between rows $`i`$ and $`j`$ in this
view is

``` math
d_A^2(i,j)=(z_i-z_j)^\top AA^\top(z_i-z_j).
```

The matrix $`AA^\top`$ is the orthogonal projector onto the plane. Since
the complementary projector $`I-AA^\top`$ is positive semidefinite,

``` math
\|z_i-z_j\|^2=d_A^2(i,j)+\|(z_i-z_j)(I-AA^\top)\|^2.
```

The displayed distance cannot exceed the full Euclidean distance in the
same processed metric. Equality holds exactly when the difference lies
in the displayed plane. This is a local property of a pair of
observations, not just a global variance criterion. A plot may preserve
a large fraction of overall scatter yet compress a particular pair
substantially. If the two points happen to lie almost on top of one
another in PC1 and PC2, they may still differ on PC3 or later axes.
Conversely, if two points are far apart in an equal-aspect projection,
they are at least that far apart in the full Euclidean score metric.
This inference fails if the plotted coordinates have been rescaled
differently for visual display, such as stretching one axis to fill a
square panel.

For an ordinary covariance matrix $`S`$, the total projected sample
variance is $`\operatorname{tr}(A^\top SA)`$. The principal
two-dimensional plane maximizes this trace over orthonormal bases, by
the variational characterization of the leading eigenvalues. A tour
explores other planes without claiming to maximize the same variance
criterion. If the starting basis is $`V_{1:2}`$, a local rotation can
test whether a visible pattern persists under nearby viewing directions.
A radial tour restricts the variation of a basis through a designated
variable. A guided tour optimizes its own projection index, not
necessarily the PCA trace. An orthogonal rotation within the same plane
can change the orientation of an image but does not change pair
distances. A rotation out of the plane can change which differences are
visible. Distinguish the two operations when comparing figures.

One quantitative comparison uses the principal angles between the
columns of two bases. If the singular values of $`A^\top B`$ are
$`s_h`$, the angles are $`\arccos(s_h)`$. They measure the relative
orientation of subspaces, independent of the labels, ordering and sign
of the coordinate axes within each basis. The squared Frobenius distance
between projectors is $`2\sum_h\sin^2(\theta_h)`$ for planes of equal
dimension. These quantities can be stored with a tour history and used
to choose representative snapshots without pretending that visual
continuity establishes a sampling confidence interval. The saved history
is a record of projection bases chosen by an algorithm, not a set of
bootstrap draws from a population.

### Case A. Two frozen views of the same block-design data

G02 is a synthetic complete block design with 30 rows and four generic
unitless responses. Fit the standardized individual matrix, retaining at
least three informative axes. The independent reference plots use the
same fitted basis for both views: PC1 against PC2 and PC1 against PC3.
The treatment labels are displayed as supplementary categories, not
included as active numeric variables. A color category should identify
the same treatment in both figures; a change in palette can falsely
suggest changed membership. The plots are not estimates of treatment
effects because block adjustment and formal model inference have not
been performed in this descriptive example.

![PC1–PC2 reference plane. G02 individual standardized responses;
treatment labels supplementary. Independent Python reference; not
executed in pcaLab.](figuresR04/v08-01.svg)

PC1–PC2 reference plane. G02 individual standardized responses;
treatment labels supplementary. Independent Python reference; not
executed in pcaLab.

![PC1–PC3 alternative plane. Same frozen coordinate system; no refit or
test. Independent Python reference; not executed in
pcaLab.](figuresR04/v08-02.svg)

PC1–PC3 alternative plane. Same frozen coordinate system; no refit or
test. Independent Python reference; not executed in pcaLab.

In evaluating these views, compare the coordinates of individual units
and the degree of overlap, but do not pick whichever plane most visibly
separates the treatments and interpret that separation as independent
evidence. If a treatment claim is the scientific objective, specify a
multivariate model appropriate to the block design and choose a valid
inferential procedure. If the objective is exploration, record the
displayed planes and state which were examined. Two views are most
useful when they answer different geometric questions while sharing a
frozen fit. Refitting after selecting fewer columns or after dropping
observations can create another geometry and requires explicit labeling.

\
`g`` ``<-`` ``get_case``(``"G02"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``$``x``,center``=``TRUE``,scale``=``TRUE``,ncomp``=``3``)`\
`style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``,legend_position``=``"bottom"``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``p1`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f``,type``=``"scores"``,dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``,group``=``g``$``data``$``trt``,style``=``style``)`\
`  ``p2`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f``,type``=``"scores"``,dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``)``,group``=``g``$``data``$``trt``,style``=``style``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``p1``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``p2``)`\
`  ``d3`` ``<-`` `[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f``,type``=``"scores"``,group``=``g``$``data``$``trt``,dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``)`\
`  ``panels`` ``<-`` `[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(``d3``,style``=``style``)`\
`  `[`names`](https://rdrr.io/r/base/names.html)`(``panels``)`\
`}`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"tourr"``,quietly``=``TRUE``)``)`` ``{`\
`  `[`set.seed`](https://rdrr.io/r/base/Random.html)`(``4108``)`\
`  ``h`` ``<-`` `[`pca_tour`](https://wep69.github.io/pcaLab/reference/pca_tour.md)`(``f``,type``=``"local"``,dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``,group``=``g``$``data``$``trt``,`\
`                max_frames``=``10``,save_history``=``TRUE``)`\
`  `[`str`](https://rdrr.io/r/utils/str.html)`(``h``,max.level``=``1``)`\
`}`

For a local tour, the package delegates the projection path to the
optional tourr engine. Check its availability and report its version.
Saved bases can be reused without requiring an animation server or video
format. A browser-based plot is useful for rotating a three-dimensional
scatter, but two-dimensional perspective can obscure distances. Preserve
an equal-aspect static alternative and label the axes with their actual
component indices. In a means PCA with three centered profiles, there
cannot be three informative dimensions. The three-dimensional plotting
interface rejects numerically null axes instead of fabricating a third
dimension. When only two positive eigenvalues exist, use a
two-dimensional display.

### Case B. Biplot factorization and the omitted relation between variables

A conventional biplot is a factorization, not a generic instruction to
overlay any loading matrix on any score scatter. For centered data with
singular value decomposition $`Z=UDV^\top`$, define a rank-$`k`$
approximation $`Z_k=U_kD_kV_k^\top`$. For a scalar $`a`$ between zero
and one, let $`A=U_kD_k^a`$ and $`B=V_kD_k^{1-a}`$. Then $`AB^\top=Z_k`$
because the diagonal powers multiply to $`D_k`$. Different values of
$`a`$ allocate singular-value scaling between row and variable
coordinates. This is a useful way to explain the family of biplot
displays associated with Gabriel ([1971](#ref-Gabriel1971)). The row and
variable points in a biplot are different kinds of objects; their cross
inner products approximate entries of the processed data. Distance
between a row point and a variable point is not a meaningful distance
between two observations.

The pcaLab three-dimensional biplot uses ordinary score coordinates and
coefficient vectors with an explicit visual multiplier. If the vectors
are drawn at $`m v_j`$ rather than $`v_j`$, the cross inner product must
be divided by $`m`$ to recover the corresponding rank-three
approximation. A multiplier used to improve visibility is not a
transformation of the scientific data or a method for increasing
explained variance. It should be stated in the caption. A correlation
circle is a separate display. In a standardized classical PCA the vector
for variable $`j`$ has coordinates $`r_{jh}=\sqrt{\lambda_h}v_{jh}`$ for
the selected axes. Its squared length equals the fraction of that
variable’s variance represented by those axes. A short arrow may
indicate poor representation rather than a physiologically unimportant
variable. An eigenvector coefficient arrow, a correlation arrow and a
contribution percentage are different quantities and need different
legends.

G07 has five active synthetic nutrient concentrations and a
supplementary yield column excluded from the fit. The independent
correlation circle uses PC1 and PC2, which together account for 87.3646
percent of the standardized scatter. A separate distance comparison uses
every unordered pair of observations. The mean ratio of their two-axis
distance to their full distance is approximately 0.8680. These numbers
are not interchangeable: the first is an aggregate variance fraction,
whereas the second averages ratios of distances over pairs. Some pairs
have much more compression than the mean. The scatter of all pairs is
deliberately shown rather than a single summary value.

![Correlation circle, not score-space arrows. Correlations of active
nutrients with standardized PCA scores. Independent Python reference;
not executed in pcaLab.](figuresR04/v08-03.svg)

Correlation circle, not score-space arrows. Correlations of active
nutrients with standardized PCA scores. Independent Python reference;
not executed in pcaLab.

![Distances omitted by the displayed plane. All pairs in G07; diagonal
is equality of full and displayed distances. Independent Python
reference; not executed in pcaLab.](figuresR04/v08-04.svg)

Distances omitted by the displayed plane. All pairs in G07; diagonal is
equality of full and displayed distances. Independent Python reference;
not executed in pcaLab.

\
`g`` ``<-`` ``get_case``(``"G07"``)``; ``z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g``$``x``)`\
`s`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)``; ``T`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``s``$``u``,``2``,``s``$``d``,``"*"``)`\
`r`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``s``$``v``,``2``,``s``$``d``/`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``z``)``-``1``)``,``"*"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`cor`](https://rdrr.io/r/stats/cor.html)`(``z``,``T``)``)``-``r``)``)``<``1e-8``)`\
`d_all`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``z``)``)``; ``d_2`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``T``[``,``1``:``2``]``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``d_2``<=``d_all``+``1e-10``)``)`\
[`mean`](https://rdrr.io/r/base/mean.html)`(``d_2``/``d_all``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``$``x``,scale``=``TRUE``,ncomp``=``3``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f``,type``=``"scores"``)`

A scientific caption should say which variables are active and which
supplementary, and distinguish the PC1 and PC2 variance fractions from a
statement about a particular response. If a figure includes
supplementary yield arrows or associations, report how these are
calculated, and do not interpret them as contributions to the PCA
objective. The correlation circle may omit aspects of the correlation
structure because later components are not shown. A figure that makes an
angle between two arrows visually small need not establish a high
original correlation when the arrow lengths are small. Include a table
of the original or reconstructed correlations when that relationship is
central to the scientific claim.

### Case C. Publication export and the report as an immutable snapshot

Scientific communication often requires the same figure in several
formats. A vector format can preserve lines, curves and text, whereas a
raster format fixes a pixel grid. However, a PDF or SVG may contain
raster layers, so the filename extension alone does not establish that
every element is vector. Fonts, symbols, line weights and transparency
can change during export or conversion. A figure that looks legible on a
wide screen may become unreadable when reduced to a journal’s
single-column width. Choose physical dimensions and a font size before
drawing, and inspect the exported figure at those dimensions. In pcaLab
the editorial presets provide configurable width, height, resolution and
palette; they do not replace the specific journal’s instructions.

For a raster figure of width $`w`$ and height $`h`$ in millimeters, at
resolution $`d`$ dots per inch, the nominal pixel counts are
approximately

``` math
N_x=\operatorname{round}(wd/25.4),\qquad N_y=\operatorname{round}(hd/25.4).
```

At 180 by 120 mm and 600 dpi this gives 4252 by 2835 pixels, or
12,054,420 pixels. The uncompressed pixel buffer for four bytes per
pixel would already require about 48.2 million bytes, before graphics
device overhead and intermediate copies. Compressed file size can be
much smaller and depends on image content, so it is not a measure of
peak memory use. At fixed physical size, doubling dpi approximately
quadruples the pixel count. The export module includes a configurable
pixel limit; passing this limit does not establish a universal memory
guarantee.

![Raster size at fixed physical dimensions. Calculated from 180 × 120
mm; not a measured file size or memory use. Independent Python
reference; not executed in pcaLab.](figuresR04/v08-05.svg)

Raster size at fixed physical dimensions. Calculated from 180 × 120 mm;
not a measured file size or memory use. Independent Python reference;
not executed in pcaLab.

The following example uses a temporary directory to avoid overwriting
any research files. It exports a stored plot and checks the manifest.
The file signature and raster dimensions are useful objective checks. A
complete audit also requires viewing the plot, checking its text at
final size and verifying the journal’s requirements. HTML export for
interactive figures requires additional dependencies, and a plot’s
embedded external links may compromise offline use or data
confidentiality. Inspect the output rather than treating the manifest as
a complete accessibility or privacy certificate.

\
`g`` ``<-`` ``get_case``(``"G07"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``$``x``,scale``=``TRUE``,ncomp``=``3``)`\
`dir`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"pcalab-figures-"``)``; `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``dir``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``st`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``,dpi``=``600``)`\
`  ``p`` ``<-`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f``,``"scores"``,style``=``st``)`\
`  ``target`` ``<-`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``dir``,``"scores.png"``)`\
`  ``manifest`` ``<-`` `[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``p``,``target``,style``=``st``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``manifest``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``target``,style``=``st``)``)`\
`}`\
`rpt`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``f``,title``=``"Synthetic nutrient PCA"``,profile``=``"scientific"``)`\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``rpt``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``dir``,``"analysis.md"``)``,figures``=``FALSE``)`

The snapshot reporting approach is important because a stochastic
analysis can produce different results if rerun when a button is
clicked. A report should describe the already confirmed settings and
fitted results. The `pca_report_data` and `pca_report_render` interface
assembles tables and metadata from an existing object and produces the
requested representation. A table truncated for presentation is not the
full numerical result. Preserve the complete table separately and
describe the truncation rule. A failed optional analysis should remain
visible as a failure record, not disappear from the report. Similarly,
omitting individual observations by default does not anonymize a
dataset; identifiers or locations may still appear in figures, labels
and metadata.

### A review checklist for figures and tables

Start with provenance: the source fit and all preprocessing decisions
should be recoverable. Verify that the displayed row keys are present in
the fit or explicitly supplied as supplementary rows. Match the active
variable names to the fit and check their order. Confirm that PC labels
correspond to retained indices and that the stated variance fractions
refer to the actual model. If a plot uses standardized values, say so
instead of attaching original physical units to those coordinates. If a
map between coordinate systems was used, record the scaling and
centering constants. For grouping plots, use the same colors and symbols
across panels and avoid relying only on color. Check that marker shapes
and line styles remain distinguishable in grayscale. If the figure uses
bootstrap intervals, explain the denominator and eligible replicates. A
region showing the spread of observations is not a confidence interval
for a treatment centroid. A hull depends strongly on the most extreme
points and sample size.

The review should also consider accessibility. Use a descriptive title
and alternative text, distinguish categories by symbols or line styles
as well as hue, and avoid tiny tick labels. Supply the key numerical
conclusion in text or a table. Where a tour or 3D widget is offered,
include a static alternative that exposes important coordinate
projections. Archive the actual export and its generation script,
including the package version and seeds. Keep the stored fit or a
sufficient reproducibility record so a reviewer can reconcile the exact
values in the figure with the tables. These measures establish
traceability but do not transform an exploratory association into a
causal or inferential result.

### Exercises and solutions

**Exercise 1 (conceptual).** A reader sees two points overlap in PC1 and
PC2. Must their four-variable standardized vectors be identical?

**Solution.** No. Their difference can lie in the complementary space.
The squared full distance equals the squared projected distance plus the
omitted squared distance. A second frozen view or the original full
distance is needed.

**Exercise 2 (conceptual).** A biplot multiplies each variable vector by
three. What happens to the row-variable cross inner products?

**Solution.** They are multiplied by three; divide by that factor to
recover the approximation in the original factorization. The multiplier
does not change the fitted eigenvalues or the underlying contribution of
a variable.

**Exercise 3 (conceptual).** Is a hull drawn around treatment
observations a 95% confidence region for the treatment mean?

**Solution.** No. It describes the convex envelope of the observed
coordinates. Its size depends on the sample and extreme points. Mean
uncertainty requires a valid sampling or experimental model and an
appropriate estimator.

**Exercise 4 (computational).** Calculate the nominal raster size for a
single-column figure of 85 by 65 mm at 600 dpi.

**Solution.** `round(c(85,65)/25.4*600)` gives 2008 by 1535 pixels. The
number of pixels is 3,082,280. The actual device may round differently
by a pixel; inspect the exported raster dimensions.

**Exercise 5 (computational).** In the G07 reference, compare the
pair-distance identity at rank two with that at full rank.

**Solution.** Use `max(abs(as.vector(dist(z))-as.vector(dist(T))))`
after the biplot example; it should be close to zero. At rank two,
`d_all^2-d_2^2` equals the squared distance in the remaining score
columns. The identity depends on preserving the full orthogonal score
metric.

## Part IV. Graphical comparisons that preserve scientific identity

### Projection histories and the cost of looking at many directions

A tour is a sequence of low-dimensional orthogonal projections. Its
purpose is to allow the analyst to inspect features that are not
prominent in the first variance-maximizing plane. For example,
measurements of several soil properties may contain a narrow direction
separating samples from two different soil horizons. The first principal
plane may instead emphasize a moisture gradient that is unrelated to
those horizons. A tour can reveal the narrow direction, but finding a
separation after inspecting many projections is an exploratory
observation. It does not establish a test of the horizon effect. The
search has selected a view conditional on the observed data. A guided
tour deliberately optimizes an index, which makes this selection even
more explicit. If class labels were used to choose the view, the
displayed separation cannot be treated as independent confirmation of
those labels.

For a two-dimensional projection let $`Q`$ be a matrix with two
orthonormal columns. The displayed coordinates of centered data $`Z`$
are $`ZQ`$. A second basis $`QR`$, where $`R`$ is a two-dimensional
orthogonal matrix, displays the same subspace with axes rotated or
reflected. The two views have identical Euclidean distances between
corresponding projected observations. A projection path should
distinguish movement of the subspace from changes of basis within that
subspace. If consecutive frames simply rotate the current plane, the
animation may appear highly dynamic without revealing any new
information. A useful check is the distance between the projection
matrices $`QQ^\top`$ for successive frames. This is unaffected by the
arbitrary choice of basis inside a plane. An animation index and frame
rate describe the display procedure, not the rate at which biological
processes occur.

Temporal trajectories are different from tours. In a trajectory graph,
the time ordering belongs to the observations, and the projection is
ideally fixed. In a tour, the observations are held fixed while the
projection changes. Combining both forms of movement without clear
visual encoding can make a static dataset appear to evolve in time. In a
repeated-measurement experiment such as G06, construct the score
trajectory using the stored unit identifier and actual occasion, not
adjacency of rows. A line connecting the final point of one plot to the
initial point of another would be a fabricated path. If an occasion is
missing, connecting the preceding and following measurements
interpolates visually across the gap; it does not supply the missing
observation. Label gaps and avoid implying that the trajectory was
observed continuously.

The appropriate final figure after a tour is often a static projection
chosen for a specific descriptive question, accompanied by the
projection coefficients, the search criterion if used, and a note that
it was selected exploratorily. A validation sample can be projected onto
the frozen direction to determine whether a visible pattern persists.
This is different from starting a fresh tour on the new sample and
selecting a different favorable view. The latter may be informative for
discovery, but does not validate the originally chosen direction. A
publication figure can provide a complementary panel showing a
prespecified reference plane, so readers can distinguish a selected view
from the conventional first two components.

### Evaluating distortion for pairs rather than only total variance

For a full orthonormal score system, the squared distance of
observations $`i`$ and $`j`$ equals the sum of squared differences of
their scores. A two-axis plot retains only the contributions from the
selected axes. The variance percentage describes the global sum of
squares represented by the selected coordinates; it does not guarantee
preservation of the distances of individual pairs. Define the retained
squared-distance fraction for a distinct pair as

``` math
f_{ij}=\frac{\sum_{h\in A}(t_{ih}-t_{jh})^2}{\sum_{h=1}^r(t_{ih}-t_{jh})^2},
```

where $`A`$ denotes the displayed axes and $`r`$ denotes the numerical
rank. This fraction lies between zero and one. Coincident observations
have an undefined fraction because their denominator is zero, and should
be reported separately. A global pairwise squared-distance weighted
average equals the proportion of total centered sum of squares in the
selected axes. An unweighted median of the pair fractions answers a
different question: it describes the typical pair, not the contribution
of far-apart pairs to the total dispersion. If two treatment profiles
lie close to one another, a small omitted coordinate can be important
for their relative position even when the global plot captures most of
the variance.

The synthetic nutrient dataset G07 supplies a useful audit because its
first two components explain a large proportion of the standardized
variance. A reader can compare the minimum, median and maximum retained
pair fraction, then inspect the pair with the lowest fraction in a
complementary plane. The pair must be identified by its stored row
identifiers before reviewing the second plot. The calculation below uses
base R to establish the geometry independently. Its weighted average
should agree with the cumulative variance of the first two components;
its unweighted median need not. The selection of the least represented
pair is a diagnostic of graphical omission and should not be interpreted
as evidence that either member is an outlier.

\
`g`` ``<-`` ``get_case``(``"G07"``)`\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g``$``x``)`\
`T`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)``$``u`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`diag`](https://rdrr.io/r/base/diag.html)`(`[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)``$``d``)`\
`full`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``T``)``)``^``2`\
`shown`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``T``[``,``1``:``2``,drop``=``FALSE``]``)``)``^``2`\
`valid`` ``<-`` ``full`` ``>`` ``1e-12`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``shown``[``valid``]``/``full``[``valid``]``,`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``.25``,``.5``,``.75``,``1``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``shown``)``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``full``)``-`[`sum`](https://rdrr.io/r/base/sum.html)`(``T``[``,``1``:``2``]``^``2``)``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``T``^``2``)``)``<``1e-10``)`\
`D`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``T``)``)``; ``D2`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``T``[``,``1``:``2``,drop``=``FALSE``]``)``)`\
`F`` ``<-`` ``D2``^``2``/``D``^``2``; `[`diag`](https://rdrr.io/r/base/diag.html)`(``F``)`` ``<-`` ``NA_real_``; ``F``[``D``<``1e-6``]`` ``<-`` ``NA_real_`\
`pair`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``F``==`[`min`](https://rdrr.io/r/base/Extremes.html)`(``F``,na.rm``=``TRUE``)``,arr.ind``=``TRUE``)``[``1``,``]`\
[`print`](https://rdrr.io/r/base/print.html)`(``g``$``data``$``observation_id``[``pair``]``)`

This diagnostic differs from a stress measure in multidimensional
scaling, which typically assesses a collection of distances after an
embedding or transformation. Here the projection is fixed and the
omitted coordinates provide an exact accounting of squared distance. A
three-dimensional view adds a third coordinate but still does not
necessarily preserve all distances. Complementary orthogonal projections
of the same three-dimensional coordinates make it possible to inspect
apparent overlap without changing the coordinate definition. If the
active observations and supplementary means are projected using
different fit parameters, however, neither a pair fraction nor an
equal-scale axis can make them geometrically comparable. Always check
the common reference before combining them in one panel.

### Using visual encodings without adding an unsupported inference

The size of a point, an ellipse surrounding a group, and a color
gradient have statistical semantics only when their quantities are
defined. An ellipse drawn from the covariance of individual scores may
describe their dispersion; it is not automatically a confidence region
for a population centroid. A confidence region for the centroid depends
on sampling assumptions, covariance estimation and sample size, and in
designed experiments may depend on the independent unit and adjustment
model. A convex hull encloses the observed points in a plane; it is
sensitive to a single extreme point and does not estimate a population
support region without additional assumptions. If group sizes differ,
larger groups have more chances to contain extremes. Comparing their
hull areas as if both were estimates with the same sampling distribution
is misleading.

A simple geometric calculation clarifies the difference between a data
ellipse and an uncertainty ellipse. Under an idealized independent
bivariate Gaussian model with known covariance $`\Sigma`$, the
covariance of a sample mean of $`m`$ observations is $`\Sigma/m`$. A
fixed probability contour for the sample mean therefore scales the
semiaxis lengths of the corresponding individual contour by
$`1/\sqrt{m}`$. For unequal group sizes, the two contours have different
relationships to the underlying dispersion. When covariance is estimated
or the design is dependent, the reference quantile and the effective
precision require further consideration. In a block design with adjusted
means, the full uncertainty of the mean profiles may include
correlations among treatment estimates. A graphic of replicate
dispersion cannot replace that uncertainty calculation. Distinguish an
ellipse based on observed scores, a model-based uncertainty region and a
schematic guide in the caption.

Similar discipline applies to color. A categorical palette encodes group
labels; it should not make ordered claims about categories unless the
order is scientific. A sequential palette encodes increasing magnitude,
and a diverging palette is useful for signed coefficients around a
meaningful zero. A probability of cluster membership and a bootstrap
frequency of selection both range from zero to one, but they are
different quantities. A common color scale is not evidence that the
values have the same inferential meaning. When showing bootstrap
variable contributions, include the eligibility denominator and mark
unavailable intervals. Plotting an unavailable value at zero or
assigning it the color of zero would falsely suggest evidence of no
contribution. For a threshold-based criterion such as Ovalles-Collins,
include the threshold for the corresponding component and cutoff; do not
use a common vertical line when the threshold differs by eigenvalue.

In many journals the graphics are reproduced in grayscale or at
substantially reduced size. Distinguish active and supplementary points
by shape or fill as well as color. Keep labels sufficiently large at the
actual target dimensions, not just on a large screen. When a group
legend is separated from a figure by a page break, repeat essential
semantics in the caption. An interactive plot can encode identifiers in
hover text, but a static export should retain enough information to make
the scientific comparison understandable without hovering. At the same
time, disclosing individual identifiers in an HTML report may be
inappropriate for sensitive datasets. Omitting individual tables does
not automatically anonymize a report that includes hover labels,
configuration metadata or filenames. The author must review the
document’s contents before sharing it.

### Numerical precision, rounding, and the integrity of a figure archive

Tables are sometimes reconstructed by manually reading points from a
figure or copying rounded numbers from a report. Both operations can
destroy precision and create inconsistencies when results are
subsequently used as inputs. For instance, a contribution value rounded
to one decimal place may appear equal to an Ovalles-Collins limit even
when its full-precision value lies slightly above that limit. Selection
should be computed from the full-precision stored result before
rounding. The table can show the selected state and its margin so
readers understand the decision; the formatted value should not be
re-used to recompute it. Similarly, cumulative variance should be
calculated from the unrounded eigenvalues, rather than by adding the
displayed percentages one at a time. A last displayed cumulative
percentage of 99.9 or 100.1 after summing rounded entries does not
necessarily indicate a numerical defect in the original result.

A reproducible figure archive can contain three complementary objects:
the unrounded table used to generate the figure, the graphics source or
script, and the final rendered file with its intended physical
dimensions. Record the configuration of the analysis that produced the
table, the version of the package, and relevant device settings. A file
hash establishes that the archived bytes have not changed; it does not
establish that the figure is scientifically correct. The manifest should
describe the format, dimensions and any failures in the export process.
Do not overwrite the only archived file when updating a style setting.
An export that fails should remain distinguishable from an earlier file
with the same name, otherwise the report could link to a stale figure
while claiming to contain a newly computed result.

When choosing a raster device, calculate the expected pixel dimensions
from the final print width and height and the requested dots per inch. A
publication figure made at a larger physical size and subsequently
reduced may have adequate effective resolution but text and line weights
may become too small. PDF and SVG can store vector content, although
embedded raster images can still be present. Word documents may
rasterize or rescale figures during conversion, depending on the
workflow. The package’s graphical audit checks aspects of file structure
and dimensions; it is not a substitute for opening the final artifact
and checking that the legend, math symbols and tick labels remain
readable. The same principle applies to HTML: a self-contained HTML
document should be tested with the network disconnected, since embedded
widgets or externally specified fonts may still reference remote
resources. A text-only Markdown report is useful when readers need a
portable record of the tables without graphics, but it should not be
mistaken for a complete reproduction of an interactive view.

Finally, the reporting module consumes a result snapshot rather than
recomputing the analysis. This is desirable because changing the number
of bootstrap attempts or seed during document generation could silently
change uncertainty summaries. If a subsequent diagnostic changes the
analysis configuration, create a new snapshot and report rather than
editing the old results in place. Every omitted figure, truncated table
or unavailable optional dependency should be discoverable from the
report’s audit trail. A reviewer ought to be able to move from a
displayed number to the complete table, from that table to the stored
result, and from the stored result to the analysis inputs and settings.
This traceability is more important than the visual complexity of the
document. A concise figure with an explicit estimand and accessible
legend can be scientifically preferable to a dense interactive dashboard
whose data transformations and analysis state cannot be reconstructed.

The independent complementary calculations for G07 illustrate the
practical value of the pair audit. The distance-weighted retained
squared-distance fraction is approximately 87.36 percent, agreeing with
the cumulative variance. The median pair fraction is approximately 87.20
percent, but the minimum is only 0.184 percent. Thus the two-dimensional
plot can represent a particular pair extremely poorly despite capturing
most of the total variation. The minimum identifies an omitted-distance
diagnostic, not a statistically significant biological contrast. The
full distribution of pair fractions is available in the reference
ledger.

## References

Bro, Rasmus, and Age K. Smilde. 2014. “Principal Component Analysis.”
*Analytical Methods* 6 (9): 2812–31.
<https://doi.org/10.1039/C3AY41907J>.

Gabriel, K. Ruben. 1971. “The Biplot Graphic Display of Matrices with
Application to Principal Component Analysis.” *Biometrika* 58 (3):
453–67. <https://doi.org/10.1093/biomet/58.3.453>.
