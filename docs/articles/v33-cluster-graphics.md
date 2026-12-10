# Cluster figures, membership and consensus maps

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

![Cluster figures and consensus maps: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_33.svg)

Cluster figures and consensus maps: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A convincing clustering report includes more than a colored score plot.
A dendrogram shows linkage geometry, a silhouette plot summarizes
within-versus-between distances and a membership heatmap can expose
uncertain assignments. Consensus and support maps must be interpreted
together because missing pairwise support differs from zero
coassociation.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on cluster figures, membership and consensus
maps; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Scientific figures from stored clustering results (07C)

The following workflow does not refit the PCA or the partition. Display
axes are positions within the clustering matrix; a two-dimensional view
may omit axes used by the clustering engine. Grey crosses denote noise,
and arithmetic centers are not medoids or Gaussian mixture parameters.
Regions describe dispersion, not confidence in treatment means. Compare
panels independently; colours do not imply matching labels across
different fits or levels.

\
`z`` ``<-`` ``iris``[`[`seq`](https://rdrr.io/r/base/seq.html)`(``1``, ``150``, by ``=`` ``5``)``, ``1``:``4``]`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``z``, ncomp ``=`` ``3``)`\
`a`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``, k ``=`` ``3``, dims ``=`` ``1``:``3``)`\
`b`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``, k ``=`` ``2``, linkage ``=`` ``"average"``)`\
`p`` ``<-`` `[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``a``, region ``=`` ``"hull"``)`\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``a``, ``"dendrogram"``, labels ``=`` ``TRUE``)`\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``a``, ``"distance"``, order ``=`` ``"tree"``)`\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``a``, ``"silhouette"``)`\
[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``Ward ``=`` ``a``, Average ``=`` ``b``)``)`

Consensus heatmaps preserve unsupported entries as missing, and support
heatmaps show the jointly grouped denominator. Plot membership for
mixtures or fuzzy clustering only after fitting the corresponding
engine. Posterior membership, fuzzy degrees and bootstrap stability are
distinct quantities.

\
`s`` ``<-`` `[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``f``, method ``=`` ``"hclust"``, k ``=`` ``3``, nboot ``=`` ``200``, seed ``=`` ``1``)`\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``s``, ``"consensus"``)`\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``s``, ``"support"``)`\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``s``, ``"jaccard"``)`\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``s``, ``"agreement"``, metric ``=`` ``"ari"``)`\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``s``, ``"noise"``)`

### A small verification: Missing is not zero

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`m`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``,``NA``,``0``,``1``,``.5``,``NA``,``.5``,``1``)``,``3``)`\
[`which`](https://rdrr.io/r/base/which.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``m``)``,arr.ind``=``TRUE``)``; `[`which`](https://rdrr.io/r/base/which.html)`(``m``==``0``,arr.ind``=``TRUE``)`

### Applied agronomy exercise

Generate a score plot, distance map and silhouette from a stored
hierarchy. Next generate consensus and support maps from a small
resampling example. Compare row labels and tree order. Use the optional
soft-clustering examples to inspect ambiguity and distinguish the noise
color from valid groups.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Plotting must not refit or alter the original clustering. Centers drawn
in displayed coordinates need not be medoids or Gaussian parameters.
Group colors across panels are not evidence of correspondence. Avoid
interpreting unavailable heatmap cells as dissimilarity one.

### Worked coassociation and support example

Consider four observations and three bootstrap attempts. The labels are
arbitrary within each attempt; zero denotes noise and an unavailable
label is missing.

| Observation | Attempt 1 | Attempt 2 | Attempt 3 |
|-------------|----------:|----------:|----------:|
| A           |         1 |         1 |         2 |
| B           |         1 |         2 |         2 |
| C           |         2 |         2 |         1 |
| D           |         0 |         1 |        NA |

![Independent arithmetic example: numerator and denominator in each
cell.](figures09B/coassociation.svg)

Independent arithmetic example: numerator and denominator in each cell.

A and B are together in two of three jointly grouped attempts, giving
2/3. D is jointly grouped with A only in the second attempt. D’s absence
in attempt three and noise in attempt one do not count as evidence of
disagreement. The denominator for D–A is therefore one, and the reported
fraction has much less support than the A–B fraction. Report a support
map and use a predeclared minimum pair count. When a pair has no jointly
grouped attempts, the result must be missing rather than a forced zero.

For bootstrap partitions with repeated copies, reduce each attempt to
one label per original identifier only when the copies agree; otherwise
leave the assignment indeterminate. A coassociation matrix is invariant
to label renumbering within attempts. It is not a conventional
covariance or correlation matrix, and a dissimilarity derived from it
may not satisfy every metric property. The consensus tree is a
descriptive summary constructed only with sufficient pair support.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_cluster_plot_data()`

Prepare explicit, keyed coordinates and diagnostics from existing
results without performing new PCA or clustering.

\
[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(``object``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"dendrogram"``, ``"distance"``,`\
`  ``"silhouette"``, ``"membership"``, ``"ambiguity"``, ``"outlier"``, ``"consensus"``, ``"support"``,`\
`  ``"jaccard"``, ``"agreement"``, ``"stability"``, ``"noise"``, ``"evaluation"``)``,`\
`  dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1L``, ``2L``)``, region ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"none"``, ``"hull"``, ``"ellipse"``)``, mass ``=`` ``.95``,`\
`  order ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"input"``, ``"cluster"``, ``"tree"``)``, metric ``=`` ``"silhouette"``,`\
`  max_cells ``=`` ``250000L``, max_dist_bytes ``=`` ``512`` ``*`` ``1024``^``2``)`

- **object:** A fitted pca_cluster, a consensus/stability result, or a
  candidate evaluation/grid/comparison result, depending on type.

- **type:** View to prepare. Scores, distance, silhouette, membership,
  ambiguity and outlier use fitted cluster objects; consensus, support,
  Jaccard, agreement, stability and noise use bootstrap consensus
  results. Dendrogram accepts either with a stored tree. Evaluation uses
  a candidate table.

- **dims:** Two distinct positions in the actual clustered matrix, not
  indices in the original full PCA.

- **region:** None, convex hull or descriptive covariance ellipse for
  grouped rows only.

- **mass:** Nominal Gaussian content of an ellipse, not a confidence
  level.

- **order:** Ordering for square heatmaps; cluster requires reference
  labels, tree requires a stored tree.

- **metric:** Numeric candidate metric for evaluation; ari, vi or
  coverage for agreement (default ari when omitted).

- **max_cells:** Maximum number of heatmap cells.

- **max_dist_bytes:** Approximate distance workspace budget.

**Returns:** A list containing type, data, notes and view-specific
coordinates, labels or audit fields.

Noise has label zero and is excluded from centers, hulls and ellipses.
The score plot is a two-column view of the fitted geometry, not
necessarily its entire dimensionality. Centers are arithmetic centers of
displayed grouped rows, not engine medoids or mixture parameters. Stored
silhouette widths are not recalculated. Unsupported consensus entries
remain NA. No assignment is made to supplementary observations. A
reference-free consensus has no reference Jaccard or cluster ordering.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` ``iris``[`[`seq`](https://rdrr.io/r/base/seq.html)`(``1``, ``150``, by ``=`` ``5``)``, ``1``:``4``]`\
`cl`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``z``, k ``=`` ``3``)`\
[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(``cl``, region ``=`` ``"hull"``)`\
[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(``cl``, type ``=`` ``"dendrogram"``)`\
`p`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``,``1``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``NA``,``2``)``)`\
[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(`[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``p``)``, type ``=`` ``"consensus"``)`

#### `pca_plot_cluster()`

Build ggplot2 clustering diagnostics from stored estimates.

\
[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``object``, type ``=`` ``"scores"``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``,`\
`  labels ``=`` ``FALSE``, centers ``=`` ``TRUE``)`

- **object:** Stored result compatible with the selected view.

- **type:** View as in pca_cluster_plot_data.

- **…:** Arguments to pca_cluster_plot_data.

- **style:** Local editorial style.

- **labels:** Show row labels in scores, tree or heatmap views.

- **centers:** Show arithmetic centers of grouped rows in the score
  view.

**Returns:** A ggplot object.

Noise is grey with a separate symbol. Regions are descriptive. Missing
consensus entries are grey, not zero. Candidate metrics are shown
separately, without universal rankings. No inference or refitting.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``cl`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``iris``[`[`seq`](https://rdrr.io/r/base/seq.html)`(``1``,``150``,by``=``5``)``,``1``:``4``]``, k``=``3``)`\
`  `[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``cl``, region``=``"ellipse"``)`\
`  `[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``cl``, ``"dendrogram"``)`\
`  `[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(`[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``2``)``)``)``, ``"support"``)`\
`}`

#### `pca_plot_cluster_compare()`

Compare stored clustering results in separate panels, including distinct
experimental levels.

\
[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(``objects``, ``...``, style ``=`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``)``, draw ``=`` ``FALSE``,`\
`  ncol ``=`` ``2L``)`

- **objects:** Uniquely named list of at least two compatible clustering
  results.

- **…:** Common arguments to pca_plot_cluster.

- **style:** Local editorial style.

- **draw:** Draw a grid of panels on the current device.

- **ncol:** Number of columns in the drawn layout.

**Returns:** Named list of ggplot objects; invisible when draw is TRUE.

No common geometry or label matching is imposed. Cluster colours do not
imply cross-panel correspondence. Numerical comparison of partitions
requires a common set of row identities.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``z`` ``<-`` ``iris``[`[`seq`](https://rdrr.io/r/base/seq.html)`(``1``,``150``,by``=``5``)``,``1``:``4``]`\
`  ``a`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``z``,k``=``2``)`\
`  ``b`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``z``,k``=``3``,linkage``=``"average"``)`\
`  `[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``two``=``a``,three``=``b``)``)`\
`  `[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``two``=``a``,three``=``b``)``,type``=``"dendrogram"``)`\
`  `[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``two``=``a``,three``=``b``)``,type``=``"distance"``,order``=``"tree"``)`\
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

## Expanded scientific tutorial: clustering graphics and consensus (R09)

### Design the display around a stored partition

Cluster visualization is often treated as decoration after an analysis,
but several decisions in the visualization can change the scientific
message. A cluster can be defined in the space of standardized original
variables, in a selected score space, or in another explicitly defined
geometry. A two-dimensional figure might display only two of the
dimensions used in fitting. The distances in that figure are not
necessarily the distances optimized by the clustering algorithm. Do not
refit a clustering just to make a two-dimensional picture look cleaner.
Instead, use the labels from the stored fit, state the dimensions used
in fitting and plotting, and show supplementary diagnostics in the
appropriate geometry.

For centered classical PCA, if all directions of nonzero variance are
retained, Euclidean distances between standardized rows equal distances
between their full score vectors. Retaining only a subset removes the
squared distances contributed by the omitted directions. Suppose two
plots have the same first two scores but differ greatly on PC3. They
overlap in the figure, yet may be far apart in the three-dimensional
space used to cluster them. Conversely, clusters fitted using the first
two axes can appear separated by construction while not representing the
full standardized response matrix. The objective of the analysis should
determine the retained geometry, not the attractiveness of the plot.

Treat labels as nominal. Cluster 1 in a Ward partition need not
correspond to cluster 1 in a partition obtained with k-means, or to a
treatment called T1. Retain stable row identifiers, and compare
partitions with label-invariant statistics such as adjusted Rand index
(Hubert and Arabie, 1985). When displaying two candidate solutions side
by side, either use separately labeled palettes or explicitly document
how categories were matched. Color matching cannot manufacture a
correspondence between partitions with different numbers of groups.
Never sort a label vector independently of its identity vector.

The reference panels in this tutorial are based on the synthetic G09 and
G10 datasets registered in R01, or the stored independent bootstrap
results from R08. The CSV companion files retain the values actually
drawn. The R examples use the package’s stored-object plotting
interface; they are not executed in this reading edition. The
independent numerical references demonstrate the meaning of graphical
layers but are not evidence that optional clustering engines produce
identical results in R.

### Case A. Known synthetic structure, unknown fitted labels

**Question.** G09 contains 120 observations, four generic unitless
responses and a simulation truth label. Fit a PCA on the four responses,
retain two components, and cluster the scores using Ward.D2 and three
groups. The truth labels are excluded from PCA and clustering. They can
be used later to evaluate recovery, but they are not available in most
real-world genotype or soil analyses. In the first panel, identify
groups by fitted labels, not by truth. The Ward method is used with
Euclidean distances, consistent with its variance-based objective.

\
`d`` ``<-`` ``r09_read``(``"G09"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``r09_matrix``(``d``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)``,scale``=``TRUE``,ncomp``=``2``)`\
`cl`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,dims``=``1``:``2``,linkage``=``"ward.D2"``)`\
`q`` ``<-`` `[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(``cl``,type``=``"scores"``,region``=``"hull"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``q``$``notes``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``cl``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``cl``,``"scores"``,region``=``"hull"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``cl``,``"dendrogram"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``cl``,``"distance"``,order``=``"tree"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``cl``,``"silhouette"``)``)`\
`}`

![Figure R09-33.1. Ward groups in the fitted score
space.](figuresR09/R09-33-01.svg)

Figure R09-33.1. Ward groups in the fitted score space.

*Figure R09-33.1. Ward groups in the fitted score space. G09
standardized PCA, Ward clustering on PC1–PC2, k=3; hulls are
descriptive. Independent Python reference, not evaluated R output.
Source: companion table `data/R09-33-01.csv` in the R09 validation
folder.*

Each group in the independent reference is represented by observed rows,
a convex hull and an arithmetic center in the displayed plane. The hull
is an enclosure, not a fitted decision region. A newly observed genotype
located inside the hull is not automatically assigned to that group:
Ward clustering does not, by itself, define a general predictive
classifier for unseen data. If a prediction rule is needed, specify an
out-of-sample procedure and assess it separately. The displayed center
is a visual summary and does not turn the hierarchical method into
k-means.

#### Why silhouette widths belong beside the score plot

For observation $`i`$, let $`a_i`$ be its mean dissimilarity to other
members of its assigned cluster and $`b_i`$ the smallest mean
dissimilarity to another cluster. The silhouette width is
$`(b_i-a_i)/\max(a_i,b_i)`$ when defined. Values near one indicate a
point is much closer, on average, to its own group than to the nearest
alternative group. A negative value indicates the alternative average
distance is smaller. Singleton conventions and degenerate distances
require care. The widths are computed in the fitted metric, not from the
printed positions of pixels. This graphic was proposed by Rousseeuw
(1987) as a diagnostic of clustering validity and interpretation; it is
not a significance test.

![Figure R09-33.2. Silhouettes expose ambiguous
observations.](figuresR09/R09-33-02.svg)

Figure R09-33.2. Silhouettes expose ambiguous observations.

*Figure R09-33.2. Silhouettes expose ambiguous observations. G09, same
Ward result and same Euclidean metric. A negative width is a diagnostic,
not automatic exclusion. Independent Python reference, not evaluated R
output. Source: companion table `data/R09-33-02.csv` in the R09
validation folder.*

The independent Ward partition has mean silhouette approximately 0.429,
and three rows have negative widths. The scatterplot therefore does not
support a claim of perfect separation. Inspect the individual row
identities and identify which alternative cluster is close. A negative
silhouette can arise because the algorithm optimizes a different
criterion from silhouette, because the chosen number of groups is
unhelpful, or because a real continuum is being discretized. It is not a
reason to delete a plot. Re-running the analysis without such rows would
change the target and inflate the apparent separation unless a
scientifically justified exclusion was documented before evaluating the
result.

Use a silhouette plot with the same category labels as the score plot.
Within each cluster, order the widths and show a global reference line.
If the number of observations is small, label individual rows. In a
large dataset, provide a table of the least well represented rows with
their IDs and fit diagnostics. If clustering was performed on more
dimensions than are displayed, report that fact in both captions. A
dendrogram is complementary: it describes the hierarchical merging of
objects, and the branch heights have meaning under the chosen linkage.
The horizontal order of leaves is not an original measurement axis and
can change under equivalent tree rotations.

#### Compare candidate methods without comparing colors

\
`a`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,linkage``=``"average"``)`\
`w`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f``,k``=``3``,method``=``"kmeans"``,seed``=``33009``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``w``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``Ward``=``cl``,Average``=``a``,Kmeans``=``w``)``,type``=``"scores"``,draw``=``TRUE``)`\
`}`

Interpret differences between the displayed partitions by following the
same row IDs. With the same PCA scores, geometries can be directly
compared in the plane, though label assignments can differ. If candidate
methods use different distance metrics, compare their respective
silhouettes only with an explicit description of those metrics. A single
ranking of methods based on several incomparable quantities is not
justified. Use candidate-specific diagnostics and a scientific
objective, as developed in vignette 30.

### Case B. Density grouping: noise is a visible result, not a hidden exclusion

**Question.** G10 contains synthetic profiles including an extreme
observation. Fit a common standardized PCA, then compare two DBSCAN
settings using the same two-dimensional score matrix and `minPts=5`. A
smaller radius can leave many rows unassigned. A larger radius may
absorb more rows, change the partition, or merge groups. The number of
clusters alone is inadequate to compare the results. Coverage, the
fraction of original rows assigned to non-noise groups, is central to
interpretation.

\
`z`` ``<-`` ``r09_read``(``"G10"``)`\
`f10`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``r09_matrix``(``z``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)``,scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`` ``{`\
` ``ds`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``.35``,``.65``)``,``function``(``e``)`` `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``f10``,eps``=``e``,minPts``=``5``)``)`\
` `[`names`](https://rdrr.io/r/base/names.html)`(``ds``)`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"eps_035"``,``"eps_065"``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``ds``,``function``(``x``)`` `[`table`](https://rdrr.io/r/base/table.html)`(``x``$``cluster``)``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``ds``,``pca_cluster_validate``)``)`\
` ``if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`   `[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(``ds``,type``=``"scores"``,draw``=``TRUE``)`\
`   ``for``(``x`` ``in`` ``ds``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``x``,``"silhouette"``)``)`\
` ``}`\
`}`

![Figure R09-33.3. Density labels change with neighbourhood
radius.](figuresR09/R09-33-03.svg)

Figure R09-33.3. Density labels change with neighbourhood radius.

*Figure R09-33.3. Density labels change with neighbourhood radius. G10,
same PCA coordinates and min_samples=5. Noise shown by crosses; cluster
label 0 in CSV denotes noise. Independent Python reference, not
evaluated R output. Source: companion table `data/R09-33-03.csv` in the
R09 validation folder.*

The independent Python DBSCAN calculations assign 35.0% and 86.25% of
the eighty rows at the two radii, respectively; both settings detect two
non-noise groups. Thus equal group counts hide a large change in the
population represented. The crosses correspond to noise, not missing
data or confirmed measurement errors. They remain in the figure and in
the data ledger. Group numbers are nominal and can depend on
implementation and traversal order. Refit decisions should not be based
on whichever color is most attractive.

Silhouette summaries for density clustering are conditional on grouped
observations. A method may achieve a high silhouette by leaving
difficult rows as noise. This is not necessarily inappropriate: if the
scientific objective is to identify a set of dense core profiles,
excluding unassigned profiles from an internal cohesion diagnostic is
defensible. But if the scientific objective is a complete classification
of every cultivar, a method with low coverage may be inadequate. Report
the target and the unassigned fraction. A high conditional silhouette
and low coverage cannot be interpreted as a high-quality assignment for
the whole sample.

A density cluster often has a nonconvex shape. A convex hull can span
gaps in the data and include points that are not density-connected to
the group. A descriptive ellipse can be particularly misleading for
elongated or crescent-shaped structures. Prefer the observed points,
noise symbols, and if needed a separately justified visualization of the
neighborhood graph. Do not use a hull as the boundary of the DBSCAN
classifier. The package supports descriptive score regions, but the
scientific decision to draw them remains with the analyst.

For Gaussian mixtures, the maximum conditional posterior classification
probability and its complement can highlight ambiguous assignments. The
probability is conditional on the fitted mixture model and parameter
estimates; it is not a bootstrap stability measure. For fuzzy c-means,
the normalized membership vector has a different mathematical meaning
and should not be called a posterior probability. A membership heatmap
should label the type of membership, show the full row identity order,
and use a fixed scale from zero to one. If a row’s highest membership is
low, retain the ambiguity rather than forcing a statement that it is a
definitive group member.

\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` ``{`\
`  ``g`` ``<-`` `[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``f``,k``=``3``)`\
`  ``if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``g``,``"membership"``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``g``,``"ambiguity"``)``)`\
`  ``}`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``,quietly``=``TRUE``)``)`` ``{`\
`  ``u`` ``<-`` `[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``f``,k``=``3``,seed``=``33009``)`\
`  ``if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``u``,``"membership"``)``)`\
`}`

### Case C. Bootstrap consensus: display support beside coassociation

**Question.** A candidate clustering on G09 appears plausible, but the
researcher wishes to evaluate its stability when the PCA is estimated
again in each bootstrap sample. The independent R08 demonstration
includes 80 attempts with original identities reconciled across
resampled copies. The coassociation of two original rows is the number
of jointly grouped attempts in which they share a label divided by the
number of attempts in which both are grouped. The denominator does not
include rows absent from the resample, conflicting duplicate
assignments, or ungrouped noise. Coassociation is invariant to
permutations of cluster names within a draw. It is a conditional
descriptive frequency, not a probability that a true biological group
exists.

The support matrix records the denominator before minimum-support
filtering. If the minimum count is five, a pair with support two is
unavailable even if its two available assignments agree. A pair with
support 30 and zero joint assignments has an observed coassociation of
zero. These are different statements. The visual scale and missing-value
color should distinguish them. In a two-panel display, use exactly the
same row order in both matrices and avoid changing the order to maximize
apparent block structure in only one of them.

\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"iid"``,confirm``=``TRUE``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan``,nboot``=``80``,seed``=``31008``)`\
`refit`` ``<-`` `[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``,method``=``"kmeans"``,k``=``3``,seed``=``31008``,min_pair_count``=``5``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``refit``$``ledger``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``refit``$``jaccard_summary``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``refit``$``agreement``$``ari``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``refit``$``coassigned_counts``<=``refit``$``grouped_counts``)``,`\
`          `[`all`](https://rdrr.io/r/base/all.html)`(``refit``$``grouped_counts``<=``refit``$``available_counts``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``refit``,``"consensus"``,order``=``"input"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``refit``,``"support"``,order``=``"input"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``refit``,``"jaccard"``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``refit``,``"agreement"``,metric``=``"ari"``)``)`\
`}`

![Figure R09-33.4. Refitted bootstrap:
coassociation.](figuresR09/R09-33-04.svg)

Figure R09-33.4. Refitted bootstrap: coassociation.

*Figure R09-33.4. Refitted bootstrap: coassociation. G09 independent R08
reference, 80 attempted draws. Identical row order for both matrices;
ordering uses known simulation labels only. Independent Python
reference, not evaluated R output. Source: companion table
`data/R09-33-04.csv` in the R09 validation folder.*

![Figure R09-33.5. Refitted bootstrap: pair
support.](figuresR09/R09-33-05.svg)

Figure R09-33.5. Refitted bootstrap: pair support.

*Figure R09-33.5. Refitted bootstrap: pair support. G09 independent R08
reference, 80 attempted draws. Identical row order for both matrices;
ordering uses known simulation labels only. Independent Python
reference, not evaluated R output. Source: companion table
`data/R09-33-05.csv` in the R09 validation folder.*

For the independent G09 refit reference, off-diagonal support ranges
from 17 to 48 attempts out of 80. The coassociation range is zero to
one. A value of one supported by seventeen jointly grouped attempts is
less extensively sampled than a value of one supported by forty-eight,
even though both take the same color on the consensus scale. Both panels
are ordered by the known synthetic truth solely for teaching. In real
unsupervised data, input order, a predeclared experimental factor order,
or an explicitly computed tree order may be preferable. The companion
support table uses the same order as the consensus table; it can be
audited by row identifiers. Since no real truth labels exist in a
typical unsupervised study, do not order by a hypothesized biological
classification and subsequently treat the visually coherent blocks as
independent confirmation of that classification.

#### Why fixed-space and refitted bootstraps should not be pooled

When a bootstrap operates on fixed PC scores, it assesses sampling
variability of clustering conditional on a fitted PCA geometry. When the
data are resampled, scaling reestimated, PCA refitted and clustering
repeated, the target is variability of the full pipeline. Changes in the
retained subspace can alter distances even if the true generating groups
are well separated in the full variable space. R08 reports an
independently calculated difference in mean ARI for the two procedures
on G09. It is a property of the synthetic scenario and implemented
reference procedure, not a general ordering theorem. Present the two
sets of results in separate panels and name their targets.

In experimental settings, resampling complete blocks or experimental
units may be required. Independently resampling repeated measurements as
if each were an independent experimental unit can generate an artificial
precision and may destroy the design. Use the explicit bootstrap plan
and assess whether its exchangeability assumptions correspond to the
sampling question. For clusterings of treatment means, the identities
represented in the consensus matrix are treatment profiles; original
plot IDs belong to the resampling ledger. Do not put both levels into
the same square matrix as if they were comparable objects.

### Five solved exercises

**Exercise 1. Omitted axes.** Two observations have equal PC1 and PC2
scores, while their PC3 scores differ by three. What distance is visible
in the two-dimensional panel? What is their Euclidean distance in a
three-component clustering space if other retained dimensions coincide?

**Solution.** The displayed distance is zero, while the
three-dimensional distance is three. The overlap does not show that the
stored clustering was wrong. If PC3 was used to fit the groups, explain
the omitted dimension, provide a projection using PC3 or an interactive
view, and evaluate silhouette widths in the original fitting geometry.

**Exercise 2. Silhouette calculation.** A row has mean distance 1.2 to
members of its own cluster and mean distances 0.9 and 2.0 to the two
alternative groups. Find its silhouette and explain its meaning.

**Solution.** The nearest alternative mean is 0.9, so the silhouette is
$`(0.9-1.2)/1.2=-0.25`$. The row is on average closer to an alternative
cluster. This diagnostic invites investigation; it does not establish an
erroneous observation or justify reassignment without considering the
objective of the fitted algorithm.

**Exercise 3. Coverage and selection.** Two density settings group 28
and 69 of 80 original rows. Their conditional silhouettes are 0.65 and
0.50. Which is universally better?

**Solution.** Neither. Coverage is 35% and 86.25%. The first describes a
smaller set of assigned rows with higher conditional cohesion and
separation. If the intended target is a complete classification, it
leaves many rows unresolved. If the goal is identification of dense
cores, it may be useful. Both coverage and silhouette should be shown
together, with the fitting parameters and noise retained in the score
panel.

**Exercise 4. Pair support.** For a pair of rows, there are 100
attempts; both appear in 42, both have valid non-noise labels in 30, and
they coassign in 18. Calculate coassociation and explain what to display
if the minimum support is 35.

**Solution.** Conditional coassociation is $`18/30=0.60`$. The support
count is 30. Because 30 is below 35, display the consensus value as
unavailable and preserve the support count in the support panel.
Dividing by 100 would answer a different question; dividing by 42 would
treat unavailable or ungrouped cases as evidence against coassociation.
Neither substitutes for the documented conditional quantity.

**Exercise 5. Label switching and support.** In three draws, A and B
receive labels (1,1), (2,2) and (1,0), where zero is noise. Compute
their coassociation. Does changing label 2 to label 7 in the second draw
affect it?

**Solution.** The first two draws are jointly grouped and coassigned;
the third is excluded from the grouped-pair denominator. Coassociation
is 2/2=1, with support two. Changing the nominal label in one draw
leaves the result unchanged. This small example illustrates why
coassociation can avoid label matching for pairwise summaries and why a
support matrix remains necessary. With a minimum of three, the consensus
cell would be unavailable.

### Editorial and reproducibility review

Save the stored candidate partition before constructing any graphic.
Export a table of IDs, labels, fitting coordinates, plotted coordinates,
and coverage. A diagnostic panel should never silently recompute a
clustering using a new seed. If labels are aligned for visual
convenience, retain the original label mapping. For consensus figures,
save the attempted resampling ledger, presence and availability counts,
grouped counts and coassignment counts; preserve unavailable entries in
the CSV rather than converting them to zeros. A complete methods caption
includes the active row level, distance, linkage or algorithm, retained
dimensions, selection of parameters, number of attempts, reestimation
policy, minimum support, and handling of noise. A plot and its data
table together make an exploratory conclusion inspectable.

The reference panels are linked to Rousseeuw’s silhouette diagnostics
and the cluster-wise stability perspective of Hennig (2007). The
appropriate claim for these examples is that the graphics reveal
differences between candidate partitions, conditioning sets and support.
They do not establish the number of biological groups in a real
agricultural population. In a field study, repeat the analysis under
plausible preprocessing choices and independently validate the groups
against data or outcomes not used to create them. A scientific reviewer
should be able to distinguish that external evidence from internal
cluster criteria.

### Advanced laboratory: compare graphical summaries with exact partition arithmetic

#### A small pair-count ledger

Before working with hundreds of profiles, test the consensus display on
a partition matrix small enough to inspect by hand. Each row represents
an original identity and each column an attempted resample. Positive
integer labels represent assigned groups, zero is noise, and missing
values indicate unavailable labels. Presence is a separate logical
matrix because an original observation can be sampled yet have an
unavailable reconciled label. A correct display distinguishes the three
situations rather than treating every missing label as absence or noise.

\
`P`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``,``NA``)``, B``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``2``,``1``)``,`\
`           C``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``2``,``1``,``2``)``, D``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``,``NA``,``2``)``, E``=`[`c`](https://rdrr.io/r/base/c.html)`(``NA``,``0``,``NA``,``0``)``)`\
`present`` ``<-`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``P``)`\
`present``[``"A"``,``4``]`` ``<-`` ``TRUE`\
`out`` ``<-`` `[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``P``,present``=``present``,`\
`                              reference``=`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``1``,C``=``2``,D``=``2``,E``=``0``)``,min_pair_count``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``out``$``present_counts``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``out``$``available_counts``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``out``$``grouped_counts``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``out``$``coassigned_counts``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``out``$``consensus_matrix``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``out``$``coassigned_counts``<=``out``$``grouped_counts``)``,`\
` `[`all`](https://rdrr.io/r/base/all.html)`(``out``$``grouped_counts``<=``out``$``available_counts``)``,`\
` `[`all`](https://rdrr.io/r/base/all.html)`(``out``$``available_counts``<=``out``$``present_counts``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``out``,``"consensus"``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``out``,``"support"``)``)`\
`}`

For A and B, both are present in four attempts, both have available
labels in three, and both are assigned to non-noise groups in those
three. They share a group in attempts one and three, so their
conditional coassociation is two thirds. A and D share a non-noise
assignment only when both are grouped in attempt two; their denominator
is one. At minimum support two, their consensus is unavailable even
though that one assignment agrees. E is never assigned a positive label,
so no coassociation involving E is estimable. This exercise makes it
possible to inspect the exact color/status of an unsupported tile and to
distinguish it from a supported zero. It is a more informative software
regression example than a large attractive heatmap without known
expected cells.

A diagonal consensus entry is one only for an identity with sufficient
jointly grouped support with itself. It is not automatically one for a
row that is never observed or never assigned. A support panel may show a
larger diagonal count than most off-diagonal counts because the same
original row need only be present once in a draw for its diagonal pair.
This difference is mathematically expected and should not be removed by
overwriting the diagonal. If the matrix is used to construct a
dendrogram of consensus dissimilarities, missing pairwise entries may
prevent a complete distance representation. The package checks
availability rather than filling unsupported cells with convenient
distances. Never treat the color assigned to missing values as a
numerical distance.

#### Compare orders with identity-preserving indexing

A distance matrix, coassociation matrix or support matrix contains one
row and column for each identity. Reordering is a simultaneous
permutation of both dimensions; it does not alter the underlying
pairwise quantity. With an input order, the matrix reflects the sequence
of observations in the original object. With a reference-cluster order,
blocks can be easier to inspect, but the ordering itself uses fitted
labels. With a tree order, adjacent leaves are organized by the stored
tree, which may suggest additional structure. None of these orders
constitutes evidence independent of the clustering used to obtain it.
Keep the same order across companion panels and record the order vector
in the output.

\
`if``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``refit``$``reference``)``)`` ``{`\
` ``C1`` ``<-`` `[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(``refit``,``"consensus"``,order``=``"cluster"``)`\
` ``S1`` ``<-`` `[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(``refit``,``"support"``,order``=``"cluster"``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``C1``$``data``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``S1``$``data``)``)`\
`}`\
`# Direct identity-indexed comparison of matrices`\
`ids`` ``<-`` ``refit``$``observation_id`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``refit``$``consensus_matrix``)``,``ids``)``,`\
`          `[`identical`](https://rdrr.io/r/base/identical.html)`(`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``refit``$``consensus_matrix``)``,``ids``)``,`\
`          `[`identical`](https://rdrr.io/r/base/identical.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``refit``$``grouped_counts``)``,``ids``)``)`

A useful audit is to deliberately shuffle the original matrix order and
then restore it by identifier before making the comparison. If a
procedure compares two matrices using numeric positions without
verifying names, it can appear to disagree even when every pairwise
value matches. Conversely, agreement of aggregate summaries such as the
mean of all matrix entries cannot establish correct identity
reconciliation. A scientific comparison must check matched pairs. For
large matrices, export the full identity order and a long-format table
of selected diagnostic pairs or a documented matrix file. Avoid
converting all large square matrices to long form without estimating
memory usage: a dataset of 10,000 observations entails 100 million cells
per matrix, before copies and graphics objects.

#### Interpret trees, distance heatmaps and cluster summaries together

A Ward tree on Euclidean scores reflects the increase in within-cluster
sum of squares associated with merging groups, according to the
implementation’s height convention. A complete-linkage tree reflects the
largest pairwise dissimilarity between groups, while single linkage uses
the smallest. The vertical distance between two branches in these
distinct trees should not be interpreted as an identical quantity. If a
manuscript compares Ward and average linkage, label each algorithm,
dissimilarity and cutoff rule. A horizontal line indicating the chosen
cut height helps identify the partition only when the height is the
actual rule used. If the fit was cut by a fixed number of groups, do not
fabricate a numeric height from the position of plotted branches. Branch
heights and membership are available in the stored object.

Distance heatmaps are often more interpretable when rows and columns are
ordered by the same stored tree as the accompanying dendrogram. The
color scale must represent distance units and not coassociation
fractions. Because values are nonnegative, a sequential scale is
appropriate. For pairwise signed correlations a diverging scale centered
at zero would instead be appropriate. Do not use a diverging palette for
nonnegative distances simply because the palette is familiar. If two
distance panels use different metrics or normalization, a common color
legend can imply a comparability that does not exist. Either retain
separate labeled scales or justify a common transformation and preserve
the original quantities in a table.

A profile plot summarizes characteristics of the fitted groups in the
original measurement units or standardized units. Group means calculated
from rows already used to form the partition are descriptive, not
independent evidence that those characteristics differ. A cluster chosen
for high yield and height will tend to exhibit different yield and
height means by construction. Formal group comparisons on the same
variables used to choose the groups require careful consideration of
selection effects; simple post-clustering p-values should not be
presented as confirmatory evidence. External outcomes, held-out samples
or a separately justified inferential design may be better validation
targets. In a crop improvement study, retain the difference between a
statistical cluster and a breeding recommendation based on independent
performance.

#### Compare clustering on treatment means with clustering on plots

For experimental data, an important design choice is whether the active
objects are treatments or individual plots. If groups are fitted to
treatment means, every mean has a cluster label. Supplementary original
plots can be colored according to their treatment’s cluster as a display
of inherited labels. This is not the same as predicting each plot’s
membership from its own score coordinates. A figure that labels
supplemental plots with their treatment cluster should explain this
inheritance. Conversely, fitting clusters to all plots can assign
replicates of a treatment to different groups; a treatment-level modal
label would then be a derived summary with ties and uncertainty, not the
original fitted partition.

\
`d2`` ``<-`` ``r09_read``(``"G02"``)`\
`o`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``r09_matrix``(``d2``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)``,observation_id``=``d2``$``observation_id``,`\
`              metadata``=``d2``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``o``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`fi`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o``,``g``,ncomp``=``2``)`\
`fm`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``o``,``g``,level``=``"means"``,ncomp``=``2``)`\
`ci`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``fi``,k``=``3``)`\
`cm`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``fm``,k``=``3``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``ci``$``cluster``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``cm``$``cluster``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`\
` `[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``plots``=``ci``,means``=``cm``)``,type``=``"scores"``,draw``=``TRUE``)`

The independent active objects are different here, so a partition
agreement statistic cannot directly compare the thirty plot labels with
the five treatment labels. A scientifically meaningful comparison could
aggregate the plot partition by an explicitly defined treatment-level
rule, or compare the treatment partition with a derived coassignment
pattern among original observations under the mean-level assignment.
Those derived quantities require their own denominators and handling of
ambiguous cases. Do not create an apparent one-to-one identity mapping
between treatment and plot objects. The existing score comparison panels
deliberately describe separate fitted objects; the reader should see
their different sample sizes and geometries.

#### Local export and diagnostic failure checks

For a publication, construct a score plot and at least one diagnostic
panel from the same stored object. Export the plot specification and
source table. For a consensus plot, also export the support data. A
reproducible report can retain the cluster fit as an RDS file, an
explicit random seed, a CSV of labels, and the plotting script. The RDS
file is useful for reconstructing the plot within the same compatible
package version; the CSV permits independent inspection of identities
and labels. The package’s vector and raster export functions are
intended to support the editorial workflow, but they do not establish
that a cluster partition is scientifically valid. Test failure modes
separately: asking for a score view of a consensus object rather than
its reference fit, requesting a distance matrix outside the allowed
memory budget, and trying to use a tree order when the tree is
unavailable.

\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
`  ``style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``,legend_position``=``"bottom"``)`\
`  ``panels`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``consensus``=`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``refit``,``"consensus"``,style``=``style``)``,`\
`                 support``=`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``refit``,``"support"``,style``=``style``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``panels``,`[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"R09_consensus_support_"``,fileext``=``".pdf"``)``,style``=``style``)``)`\
`  `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``refit``$``consensus_matrix``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(`[`tempdir`](https://rdrr.io/r/base/tempfile.html)`(``)``,``"R09_consensus.csv"``)``)`\
`  `[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``refit``$``grouped_counts``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(`[`tempdir`](https://rdrr.io/r/base/tempfile.html)`(``)``,``"R09_support.csv"``)``)`\
`}`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(``refit``,``"scores"``)``)`\
[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_cluster_plot_data`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)`(``cl``,``"distance"``,max_cells``=``2L``)``)`

This laboratory emphasizes the separation between computational failure
and scientific ambiguity. A deliberate error in a validation example is
an expected outcome if it protects the documented contract. In contrast,
an available figure with a poorly supported interpretation is a
scientific concern even when the function returns successfully. During
the final R validation, distinguish those outcomes in the test ledger. A
successful `R CMD check` is necessary for distribution but does not
certify the clustering conclusions or the choice of design-aware
resampling.

### Extended methods workshop: visual diagnostics for difficult partitions

#### Compare partitions in an explicitly defined dimension

The retained score dimension is part of a clustering model. One
defensible sensitivity study fits several candidate partitions over a
predeclared set of dimensions while keeping the data, preprocessing and
clustering algorithm fixed. If group labels change substantially between
two and three components, the analyst should examine the additional
direction and the scientific meaning of that variation. Selecting a
dimension solely because the resulting two-dimensional figure appears
clean would use the display as an unvalidated model selection criterion.
Internal validity indices can complement the assessment but should be
interpreted in the geometry in which they were calculated. A dimension
with greater explained variance need not improve recovery of
scientifically relevant clusters, because directions with small variance
can contain group-discriminating structure.

\
`# G09 dataset, with the truth column retained only for evaluation.`\
`ff`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``r09_matrix``(``d``,`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)``)``,scale``=``TRUE``,ncomp``=``4``)`\
`fits`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``2``:``4``,``function``(``k``)`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``ff``,k``=``3``,dims``=`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)``)`\
[`names`](https://rdrr.io/r/base/names.html)`(``fits``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"PC1_to_PC"``,``2``:``4``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``fits``,``pca_cluster_validate``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``,quietly``=``TRUE``)``)`` ``{`\
` `[`pca_plot_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)`(``fits``,type``=``"scores"``,dims``=``1``:``2``,draw``=``TRUE``)`\
` ``for``(``x`` ``in`` ``fits``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``x``,``"silhouette"``)``)`\
`}`

All score panels in this recipe display the first two coordinates of the
same fitted PCA, but the stored labels were derived from different
retained dimensions. The figure reveals how the same point locations can
acquire different labels when the fitting geometry changes. The
silhouettes must be calculated from the respective stored clustering
geometry, not from the displayed plane. Use the same observation IDs
across the comparisons. If two candidate methods have identical labels
up to a permutation, a label-invariant comparison should indicate
agreement even when the palettes differ. A difference in group numbers
is not itself a difference in partition quality. A meaningful comparison
preserves the actual fit parameters, assignment coverage, and the
intended clustering target.

#### Show disagreement without imposing a nominal color correspondence

Consider two partitions of six identities. The first divides them into
{A,B,C} and {D,E,F}. The second divides them into {A,B}, {C,D}, and
{E,F}. The two solutions agree that A and B should be together and that
E and F should be together, but disagree about several pairs. No
relabeling can make the partitions identical because the second has
three groups rather than two. A transition table with original
identities and a contingency matrix is a better representation than
painting both partitions with identical group colors and implying that
group one means the same thing in both. For a pairwise agreement
statistic, compare unordered pairs, not the literal numeric labels. If
either solution contains noise, first define whether noise is excluded,
treated as a distinct category, or reported through a separate coverage
quantity. These choices change the target of comparison.

\
`a`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``1``,C``=``1``,D``=``2``,E``=``2``,F``=``2``)`\
`b`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``1``,C``=``2``,D``=``2``,E``=``3``,F``=``3``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``a``,``b``)``)`\
`pa`` ``<-`` `[`outer`](https://rdrr.io/r/base/outer.html)`(``a``,``a``,``"=="``)``; ``pb`` ``<-`` `[`outer`](https://rdrr.io/r/base/outer.html)`(``b``,``b``,``"=="``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`mean`](https://rdrr.io/r/base/mean.html)`(``pa``[`[`lower.tri`](https://rdrr.io/r/base/lower.tri.html)`(``pa``)``]``==``pb``[`[`lower.tri`](https://rdrr.io/r/base/lower.tri.html)`(``pb``)``]``)``)`\
`# This is the unadjusted Rand agreement, not adjusted Rand index.`

There are fifteen unordered pairs among six observations. Both
partitions have A–B and E–F as shared within-group pairs. The first has
six within-group pairs, and the second has three; the union of
within-group pairs has seven. Therefore eight pairs are separated in
both, and the total agreement is ten of fifteen pairs. The unadjusted
Rand agreement is two thirds. This does not correct for agreement
expected under a null model of random partitions. Adjusted Rand index
applies that correction and may be negative when agreement is below its
expected level. A plot of the contingency table or a flow between groups
can illustrate correspondence, but the visual width of a flow is a count
of identities, not a probabilistic transition over time. Report the
comparison statistic with its definition, not just the name Rand.

#### Choose a readable representation for a large matrix

A full coassociation heatmap with thousands of rows may be impractical
even if sufficient memory exists to compute it. At a limited physical
figure width, individual cells become too small to identify. One option
is to show a predeclared subset of diagnostic identities alongside a
summary of support and within-reference-cluster coassociation. Another
is to display a block-level average computed from the full supported
pair table, with the number of contributing pairs and an explicit
weighting convention. A pair-weighted average differs from an average of
group means when cluster sizes vary. Neither summary should be presented
as the original identity-level matrix. The full numerical matrix or a
reproducible computation should remain available to reviewers. Do not
downsample the plotted matrix only to suppress ambiguous rows or make
diagonal blocks appear more coherent.

The `max_cells` and distance-memory parameters are safeguards, not
statistical tuning parameters. Increasing them to accommodate a larger
dataset changes the memory requirements but should not change the
underlying estimate if the calculation is otherwise identical. If the
requested figure exceeds the available budget, choose a scientifically
meaningful alternative, such as a documented subset, rather than
silently computing a different clustering. For density methods, report
the fraction assigned to groups before choosing any representative
subset. For a high-dimensional dataset, the computational burden of the
original distance matrix may dominate the graphical step. A reproducible
manuscript should disclose when a plotting limit prevents a full visual
representation, rather than implying that an omitted diagnostic was
evaluated successfully.

#### A final audit of bootstrap comparison panels

When comparing the fixed-geometry and refitted-bootstrap reference
tables from R08, use the same attempt identifiers only to organize the
records, not to imply identical random draws across implementations. The
stored Python procedures and any new R run may use different random
number streams and different exact engine behavior. Compare
deterministic invariants such as symmetry, count inequalities and
handling of missing support first. For numerical agreement of stochastic
summaries, define a suitable repeated-simulation comparison and
tolerance, rather than expecting equality of one realization. The
separate panel showing pair support is indispensable: a bright consensus
block may be supported by relatively few jointly grouped attempts, and
the row-specific availability may be associated with noise or duplicate
conflicts. A high average stability of the whole partition does not rule
out a small unstable group. Report cluster-wise stability, uncertainty
and coverage together; this is the principal scientific value of the
combined visualization.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v11-clustering` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Rousseeuw, P. J. (1987). Silhouettes: A graphical aid to the
interpretation and validation of cluster analysis. *Journal of
Computational and Applied Mathematics*, 20, 53–65.
[DOI](https://doi.org/10.1016/0377-0427(87)90125-7).

Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of
Classification*, 2, 193–218. [DOI](https://doi.org/10.1007/BF01908075).

Hennig, C. (2007). Cluster-wise assessment of cluster stability.
*Computational Statistics & Data Analysis*, 52, 258–271.
[DOI](https://doi.org/10.1016/j.csda.2006.11.025).
