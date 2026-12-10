# Hierarchical clustering and geometry of distances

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
> 0.8.0.9015. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Hierarchical clustering: scientific teaching infographic, diagram and
interpretation guide.](figures09D/pcaLab_27.svg)

Hierarchical clustering: scientific teaching infographic, diagram and
interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A dendrogram of plots can reflect grouping in the full standardized
trait space or in retained score coordinates. Specify the space and the
selected axes before choosing a linkage. Ward.D2 uses a variance-related
criterion with Euclidean distances. Average and complete linkage
characterize different aspects of between-group dissimilarity.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on hierarchical clustering and geometry of
distances; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Hierarchical clustering with explicit geometry (development 04A)

Use Ward.D2 with ordinary Euclidean distance, or average (UPGMA),
complete, single and mcquitty with a declared distance. The choice
changes the geometry. No extra scaling is applied. For experimental
fits, cluster either all active rows or the fitted mean profiles.
Supplementary replicate coordinates are not cluster assignments. The
fitted row identifiers and metadata are retained.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`h`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``fit``, k ``=`` ``3``, dims ``=`` ``1``:``2``)`\
`h``$``membership``[``1``:``6``, ``]`\
`h``$``cophenetic_correlation`\
`h2`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``fit``, method ``=`` ``"hclust"``, k ``=`` ``3``,`\
`                  linkage ``=`` ``"average"``, distance ``=`` ``"manhattan"``, dims ``=`` ``1``:``2``)`\
[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``fit``, method ``=`` ``"hclust"``, k_range ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``4``)``, B ``=`` ``0``,`\
`                     linkage ``=`` ``"average"``, distance ``=`` ``"manhattan"``, dims ``=`` ``1``:``2``)`

The stored tree is suitable for dendrograms. A distance workspace guard
limits large allocations approximately; it is not a total process memory
guarantee. WSS and CH are Euclidean criteria; the hierarchical
evaluation omits them for other distances. Gap is optional and
restricted to Euclidean geometry. The revised consensus implementation
is descriptive and pending R validation.

### A small verification: Linkage and cut

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``iris``[``,``1``:``4``]``,scale.``=``TRUE``)``$``x``[``,``1``:``2``]`\
`h`` ``<-`` `[`hclust`](https://rdrr.io/r/stats/hclust.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``z``)``,method``=``"ward.D2"``)`\
[`table`](https://rdrr.io/r/base/table.html)`(`[`cutree`](https://rdrr.io/r/stats/cutree.html)`(``h``,k``=``3``)``)``; `[`table`](https://rdrr.io/r/base/table.html)`(`[`cutree`](https://rdrr.io/r/stats/cutree.html)`(``h``,k``=``2``)``)`

### Applied agronomy exercise

Fit hierarchical candidates in the same score space and compare their
partitions for k equal to two and three. Repeat in the preprocessed
variable space. Examine whether changes reflect dimensionality reduction
or a linkage choice. Label each leaf by the original observation
identifier.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

A dendrogram cut is a modeling choice, not evidence of a discrete
biological population. Regions drawn around groups are descriptive.
Avoid applying Ward criteria to incompatible distances. Never equate
arbitrary group labels across fits.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_cluster()`

Performs clustering on PCA scores (or any numeric matrix) using a
specified method and optional pre-determined k.

Performs clustering on PCA scores (or any numeric matrix) using a
specified method and optional pre-determined k.

\
[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(`\
`  ``x``,`\
`  method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"kmeans"``, ``"pam"``, ``"hclust"``, ``"mclust"``, ``"dbscan"``, ``"clara"``, ``"hdbscan"``, ``"fuzzy"``)``,`\
`  k ``=`` ``NULL``,`\
`  dims ``=`` ``NULL``,`\
`  nstart ``=`` ``25``,`\
`  ``...`\
`)`

- **x:** A pca_fit object or numeric matrix.

- **method:** Clustering method: “kmeans”, “pam”, “hclust”, “mclust”,
  “dbscan”, “clara”, “hdbscan”, or “fuzzy”.

- **k:** Number of clusters. If NULL, a default of 3 is used for
  partition methods. For density methods leave k NULL.

- **dims:** Integer vector of score/component indices to use.

- **nstart:** Number of random starts for k-means.

- **…:** Additional arguments passed to the method.

**Returns:** A pca_cluster object.

A pca_cluster object containing the partition, scores used, and
reference to the PCA fit.

For method=“hclust”, named options are forwarded to
pca_cluster_hierarchical. Default Ward.D2 uses Euclidean distances. A
height cut requires k=NULL. The result includes the tree and fitted row
IDs. For k-means, PAM and CLARA, see pca_cluster_partition. For DBSCAN
and HDBSCAN, see pca_cluster_density; label zero is noise. For Gaussian
mixtures and fuzzy c-means see pca_cluster_probabilistic and
pca_cluster_fuzzy. Soft clustering stability is deferred.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`cl`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``iris``[``, ``1``:``4``]``, method ``=`` ``"kmeans"``, k ``=`` ``3``)`\
`cl`\
[`table`](https://rdrr.io/r/base/table.html)`(``cl``$``cluster``, ``iris``$``Species``)`\
`cl`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``iris``[``, ``1``:``4``]``, method ``=`` ``"hclust"``, k ``=`` ``3``, linkage ``=`` ``"average"``, distance ``=`` ``"manhattan"``)`\
[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``1``, ``5``, ``7``)``, ncol ``=`` ``1``)``, method ``=`` ``"hclust"``, linkage ``=`` ``"single"``, height ``=`` ``2``)`

#### `pca_cluster_hierarchical()`

Agglomerative hierarchical clustering with explicit distance, linkage,
target and cut.

\
[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``x``, k ``=`` ``NULL``, dims ``=`` ``NULL``,`\
`  linkage ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"ward.D2"``, ``"average"``, ``"complete"``, ``"single"``, ``"mcquitty"``)``,`\
`  distance ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"euclidean"``, ``"manhattan"``, ``"maximum"``, ``"canberra"``, ``"minkowski"``)``,`\
`  minkowski_p ``=`` ``2``, height ``=`` ``NULL``, space ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"preprocessed"``)``,`\
`  max_dist_bytes ``=`` ``512`` ``*`` ``1024``^``2``)`

- **x:** A pca_fit object or real numeric matrix/data frame.

- **k:** Number of groups (one through n). Defaults to min(3, n-1) if
  height is absent.

- **dims:** Distinct positive component indices for score space.

- **linkage:** Ward.D2, average (UPGMA), complete, single or mcquitty
  (WPGMA).

- **distance:** Euclidean, Manhattan, maximum, Canberra or Minkowski
  distance.

- **minkowski_p:** Minkowski exponent, at least one (default two).

- **height:** Optional finite nonnegative tree cut height, mutually
  exclusive with k.

- **space:** Scores (or supplied matrix), or the stored preprocessed
  variables of a classical fit.

- **max_dist_bytes:** Approximate workspace budget in bytes, four
  condensed distance vectors; not a guarantee of total process memory.

**Returns:** A pca_cluster object containing a tree, condensed
distances, partition, cut, observation IDs, metadata when available,
silhouette widths and cophenetic correlation.

Ward.D2 requires ordinary Euclidean distances. No extra scaling is
performed. Experimental means and individual observations are separate
targets. Supplementary projections are not assigned to clusters. Ties
can depend on input order. The output is descriptive; silhouettes are NA
if undefined or the optional cluster package is absent. The cophenetic
correlation is NA for constant distances.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, ncomp ``=`` ``2``)`\
[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``, k ``=`` ``3``)`\
[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``iris``[``, ``1``:``4``]``, k ``=`` ``3``,`\
`  linkage ``=`` ``"average"``, distance ``=`` ``"manhattan"``)`\
`z`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``1``, ``5``, ``7``)``, ncol ``=`` ``1``)`\
[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``z``, height ``=`` ``2``, linkage ``=`` ``"single"``)`

#### `pca_cluster_boundary()`

Computes visual cluster boundaries using Mahalanobis ellipses, convex
hulls, or SVM decision surfaces.

Computes visual cluster boundaries using Mahalanobis ellipses, convex
hulls, or SVM decision surfaces.

\
[`pca_cluster_boundary`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md)`(`\
`  ``x``,`\
`  ``clustering``,`\
`  method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"ellipse"``, ``"convex"``, ``"svm"``)``,`\
`  level ``=`` ``0.95``,`\
`  dims ``=`` ``1``:``2``,`\
`  npoints ``=`` ``200`\
`)`

- **x:** A pca_fit object or numeric matrix.

- **clustering:** Integer cluster membership vector.

- **method:** Boundary method: “ellipse”, “convex”, or “svm”.

- **level:** Confidence level for Mahalanobis ellipses (default 0.95).

- **dims:** Integer vector of score/component indices (default 1:2).

- **npoints:** Number of points per ellipse curve.

**Returns:** A pca_cluster_boundary object.

A pca_cluster_boundary object with boundary data.

Label zero denotes noise and is rejected; explicitly subset non-noise
rows before constructing boundaries.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`cl`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``iris``[``, ``1``:``4``]``, method ``=`` ``"kmeans"``, k ``=`` ``3``)`\
`bd`` ``<-`` `[`pca_cluster_boundary`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md)`(``iris``[``, ``1``:``4``]``, ``cl``$``cluster``, method ``=`` ``"ellipse"``)`\
[`nrow`](https://rdrr.io/r/base/nrow.html)`(``bd``$``boundaries``)`

#### `pca_cluster_labels()`

Creates labels for observations based on cluster assignments.

Creates labels for observations based on cluster assignments, either
from observation names, cluster means, group titles, or a custom
external list.

\
[`pca_cluster_labels`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)`(`\
`  ``x``,`\
`  ``clustering``,`\
`  type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"observation"``, ``"mean"``, ``"group"``, ``"external"``)``,`\
`  labels ``=`` ``NULL``,`\
`  dims ``=`` ``NULL`\
`)`

- **x:** A pca_fit object or numeric matrix.

- **clustering:** Integer cluster membership vector.

- **type:** Label type: “observation”, “mean”, “group”, or “external”.

- **labels:** Character vector of custom labels (only used when type =
  “external”).

- **dims:** Integer vector of score/component indices used.

**Returns:** A character vector of labels.

A character vector of labels with one entry per observation.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`cl`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``iris``[``, ``1``:``4``]``, method ``=`` ``"kmeans"``, k ``=`` ``3``)`\
[`pca_cluster_labels`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)`(``iris``[``, ``1``:``4``]``, ``cl``$``cluster``, type ``=`` ``"group"``)`\
[`pca_cluster_labels`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)`(``iris``[``, ``1``:``4``]``, ``cl``$``cluster``, type ``=`` ``"mean"``)`

## Expanded scientific tutorial (R08)

> **Reproducibility.** The new numerical illustrations are independent
> Python references from synthetic teaching data, not executed pcaLab
> results. Run R recipes locally.

Methodological reading: Ward (1963), Murtagh and Legendre (2014) and
Rousseeuw (1987).

\
`read_r08`` ``<-`` ``function``(``id``)`` ``{`\
`  ``path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, ``"datasets"``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(``id``,``".csv"``)``, package``=``"pcaLab"``)`\
`  ``if`` ``(``!`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Install the updated pcaLab source with registered datasets."``)`\
`  ``utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``, stringsAsFactors``=``FALSE``, check.names``=``FALSE``, colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`}`\
`response_r08`` ``<-`` ``function``(``d``)`` ``{`\
`  ``x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``[``,`[`grep`](https://rdrr.io/r/base/grep.html)`(``"^V[0-9]+$"``,`[`names`](https://rdrr.io/r/base/names.html)`(``d``)``)``,drop``=``FALSE``]``)`\
`  `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` ``d``$``observation_id`\
`  ``x`\
`}`

### Geometry before the dendrogram

Hierarchical clustering is a sequence of irreversible decisions about
which two sets of observations are most similar under a declared rule.
It is not an estimator of the number of biological populations without
additional assumptions. In a plant breeding experiment the objects may
be plots, genotype means, adjusted genotype profiles, or variables;
these are different scientific objects even when their names overlap.
Decide first whether the purpose is to describe phenotypic similarity
among genotypes or similarity among realized plots. A plot from a
genotype may be distant from its genotype mean because of local soil
conditions, measurement error, a treatment-by-environment interaction or
within-genotype variation. The hierarchical algorithm cannot distinguish
these causes.

Let $`Z`$ denote the matrix of centered and, if requested, scaled
observations. If $`V_q`$ consists of the first $`q`$ orthonormal
eigenvectors, the score matrix is $`T_q=ZV_q`$. For two rows $`i`$ and
$`j`$, the squared Euclidean distance in this score space is

``` math
d_q(i,j)^2=\sum_{a=1}^{q}(t_{ia}-t_{ja})^2.
```

When every nonzero spectral direction is retained, the orthogonal
projection preserves the pairwise distances among fitted rows. With
truncation, the omitted squared distance is nonnegative. In particular,
a difference in a low-variance direction can disappear from the score
plane. This is why a high cumulative variance fraction is neither
necessary nor sufficient to recover a grouping of scientific interest.
The percentage is calculated from the total inertia, not the conditional
between-group variation. A feature that distinguishes rare accessions
can contribute little total inertia when the remaining samples dominate
the covariance matrix.

Scaling affects the definition of distance before the PCA. If plant
height is expressed in millimeters rather than centimeters, covariance
PCA can change simply because the unit was changed. Correlation PCA
removes that particular linear change of units, provided the
standardization is recomputed consistently. It does not make every
measured trait equally useful, and several strongly correlated traits
can still dominate a direction of variation. A comparison with a reduced
trait set must be documented as a separate analysis rather than a post
hoc improvement chosen because its clusters look attractive.

An orthogonal change of score coordinates preserves Euclidean distance.
Manhattan, maximum and other non-Euclidean distances generally do not
have this invariance. Thus a near-tied pair of components may be
adequately represented as a joint Euclidean subspace while a Manhattan
analysis within that subspace remains sensitive to its orientation.
Standardizing the score columns again would create a different metric:
it changes the relative importance of directions with different
eigenvalues. The package does not silently whiten the scores. A user who
wants whitened geometry must create and document that transformation
deliberately, avoid numerically zero components, and analyze the
resulting matrix as a distinct input.

#### From individual distances to distances between sets

For two nonempty groups $`A`$ and $`B`$, single linkage uses the minimum
cross-group distance, complete linkage uses the maximum, and unweighted
pair group method with arithmetic mean (UPGMA) averages all cross-group
distances. Weighted pair group method with arithmetic mean (WPGMA,
called `mcquitty` in R) averages the two predecessor dissimilarities
with equal weight, irrespective of predecessor size. Although the names
can be confusing, UPGMA weights the predecessor contributions by their
cardinalities when a group is merged; WPGMA weights the predecessors
equally. They agree for equal-sized predecessor groups but can give
different results after unequal merges.

Single linkage can be understood by constructing a graph of edges whose
length does not exceed a threshold. Its groups are the connected
components of this graph. A sequence of intermediate observations can
connect otherwise separated concentrations. This chaining behavior can
be scientifically meaningful if the target is a connected environmental
gradient, but it can be misleading when the purpose is to describe
compact phenotypic types. Complete linkage prevents a large within-group
diameter at a given threshold, at the cost of sensitivity to extreme
pairwise distances. Average linkage compromises between these two
summaries but does not specifically minimize squared distances to
centroids.

#### Ward’s criterion and the meaning of height

For Euclidean coordinates, define within-cluster sum of squares as
$`W(A)=\sum_{i\in A}\|z_i-\bar z_A\|^2`$. The increment of
within-cluster inertia from joining $`A`$ and $`B`$ is

``` math
\Delta(A,B)=W(A\cup B)-W(A)-W(B)=\frac{n_A n_B}{n_A+n_B}\|\bar z_A-\bar z_B\|^2.
```

The identity follows by expanding each squared deviation around its own
group mean; the terms linear in the centered deviations sum to zero.
Ward’s method selects the available merge with smallest increment. It is
greedy: early merges are not reconsidered, so its cut need not minimize
the global partition objective at a given number of clusters. This also
explains why Ward and k-means may disagree at the same number of groups
even though both involve within-group inertia.

The `ward.D2` implementation in
[`stats::hclust`](https://rdrr.io/r/stats/hclust.html) uses ordinary
Euclidean input dissimilarities and performs the appropriate
squared-distance update internally. Supplying already squared Euclidean
distances changes the problem. Ward (1963) and Murtagh and Legendre
(2014) provide the historical and algorithmic basis. The package rejects
Ward.D2 with Manhattan or Canberra distances. For SciPy’s Ward
convention the squared merge height divided by two equals the increment
of within-group sum of squares in the Euclidean example; the same
convention should be checked against the R output rather than inferred
from a dendrogram axis label. Heights from single linkage and Ward are
not commensurable measures of strength of evidence.

#### Reading a tree and choosing a cut

The leaves are input rows, not components or variables unless those were
supplied as rows. The horizontal order of a plotted dendrogram may be
rearranged by rotating its branches without changing the hierarchy. The
vertical distance at a merge is the linkage-specific dissimilarity, not
a probability that the branches are distinct. A cut by height chooses a
resolution in that scale; a cut by k chooses the number of groups.
Cutting at a tied height can produce a different number of groups from a
specified-k cut. Ties also mean that more than one merge is legitimate,
so a row-order perturbation can change the tree without indicating a
coding error.

Cophenetic distance between two observations is the height of their
first common merge. Correlation between the input distances and the
cophenetic distances measures how closely the tree represents the chosen
geometry. It is not a measure of cluster recovery, and a tree with a
high correlation can still isolate one unusual point rather than recover
a scientifically useful partition. Report both the tree-level fidelity
and the cut-level diagnostics. Inspect the sizes, widths and group
profiles before deciding whether a small group has a meaningful
interpretation. A selected cut should not be justified solely by a large
visual gap: the gap is conditional on the linkage, scale and sample.

#### Memory and reproducible implementation

A condensed distance vector contains $`n(n-1)/2`$ entries. An eight-byte
double therefore uses $`4n(n-1)`$ bytes before temporary allocations,
tree structures, scores and plots. The hierarchical wrapper uses an
approximate workspace bound of four condensed vectors. At ten thousand
rows this is already around 1.6 billion bytes for that bound, so a 512
MiB limit correctly rejects the computation. An increase in the limit is
a resource decision, not a statistical remedy. Subsampling, CLARA or an
analysis of genuine treatment profiles may be defensible alternatives,
but the latter changes the unit of analysis. Do not aggregate simply to
circumvent memory constraints without revising the research question.

### Case A. Known generating labels in G09

G09 is the synthetic benchmark fixture containing 120 unitless
four-variable observations and a known generating label. The data file
is registered with a checksum. The label is excluded from the active PCA
and from clustering. It is used only after fitting for an external
comparison. The reference calculation uses sample standard deviations
and two score directions. This intentionally lossy projection is a
useful demonstration that even a dataset generated with distinct groups
need not yield perfect recovery after scaling and truncation. The result
does not establish a limitation of any particular R implementation.

The candidate set has five Euclidean linkages and one average linkage
using Manhattan distance. All are cut at three groups. In the numerical
references, the Ward partition has higher adjusted Rand agreement with
the generating labels than single linkage. Average linkage has the
highest Euclidean cophenetic correlation among these candidates. These
observations address different questions: resemblance of the hierarchy
to distances and recovery of a simulated classification. Neither implies
that average linkage is best in another dataset. In particular, external
labels would not be available in an unsupervised application to a field
survey.

Use the dendrogram with contracted nodes for orientation only. A
contracted node displays the number of observations represented by that
node; it must not be mistaken for a sample identifier. For a full
report, save the full tree and the membership table with identifiers.
When comparing the linkage height profiles, look for changes within one
curve rather than comparing the absolute numerical heights of different
linkages. If a reader needs to reproduce the same cut, give the explicit
method, metric and k in the caption. A caption saying only “hierarchical
cluster analysis of genotypes” would omit the central analytical
choices.

\
`d`` ``<-`` ``read_r08``(``"G09"``)`\
`x`` ``<-`` ``response_r08``(``d``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``, scale``=``TRUE``, ncomp``=``2``)`\
`h`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``, k``=``3``, dims``=``1``:``2``, linkage``=``"ward.D2"``)`\
`ref`` ``<-`` ``stats``::`[`hclust`](https://rdrr.io/r/stats/hclust.html)`(``stats``::`[`dist`](https://rdrr.io/r/stats/dist.html)`(``f``$``scores``[``,``1``:``2``]``)``, method``=``"ward.D2"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``h``$``tree``$``height``)``, `[`unname`](https://rdrr.io/r/base/unname.html)`(``ref``$``height``)``, tolerance``=``1e-10``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(`[`outer`](https://rdrr.io/r/base/outer.html)`(``h``$``cluster``,``h``$``cluster``,``"=="``)``, `[`outer`](https://rdrr.io/r/base/outer.html)`(`[`as.integer`](https://rdrr.io/r/base/integer.html)`(`[`cutree`](https://rdrr.io/r/stats/cutree.html)`(``ref``,k``=``3``)``)``,`[`as.integer`](https://rdrr.io/r/base/integer.html)`(`[`cutree`](https://rdrr.io/r/stats/cutree.html)`(``ref``,k``=``3``)``)``,``"=="``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``h``$``membership``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``h``$``tree``, labels``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``f``$``scores``)``, cex``=``.4``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(``mclust``::`[`adjustedRandIndex`](https://mclust-org.github.io/mclust/reference/adjustedRandIndex.html)`(``h``$``cluster``,``d``$``truth``)``)`

The R block tests the wrapper against the actual R engine on identical
score coordinates, not against a label numbering in the independent
figure. Exact linkage heights should agree because the wrapper passes
the same distances to `hclust`. Python and R may differ under ties;
report whether that changes the partition or merely the ordering. For
numerical comparisons, a co-membership matrix is preferable to comparing
vectors of integer labels.

#### Independent numerical reference

| method             | n   | silhouette | cophenetic | wss   | ch    | ari_truth |
|--------------------|-----|------------|------------|-------|-------|-----------|
| ward/euclidean     | 120 | 0.4291     | 0.6388     | 93.32 | 110.2 | 0.5426    |
| average/euclidean  | 120 | 0.4248     | 0.6634     | 94.87 | 107.4 | 0.5213    |
| complete/euclidean | 120 | 0.3527     | 0.6292     | 113.2 | 80.61 | 0.3338    |
| single/euclidean   | 120 | 0.3024     | 0.5284     | 252.1 | 3.948 | 0.000285  |
| weighted/euclidean | 120 | 0.3617     | 0.6035     | 110.1 | 84.44 | 0.3965    |
| average/cityblock  | 120 | 0.3815     | 0.6257     | NA    | NA    | 0.4629    |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-27.1. Ward hierarchy.](figuresR08/v27_01.svg)

Figure R08-27.1. Ward hierarchy.

*Figure R08-27.1. Independent SciPy dendrogram; contracted nodes show
counts, not individual labels. Independent Python reference on synthetic
teaching data.*

![Figure R08-27.3. Cophenetic fidelity.](figuresR08/v27_03.svg)

Figure R08-27.3. Cophenetic fidelity.

*Figure R08-27.3. Pearson correlation of pairwise input and cophenetic
distances. Independent Python reference on synthetic teaching data.*

![Figure R08-27.5. Merge height profiles.](figuresR08/v27_05.svg)

Figure R08-27.5. Merge height profiles.

*Figure R08-27.5. Heights compare within the same linkage; scales need
not match between linkages. Independent Python reference on synthetic
teaching data.*

### Case B. Extreme observations in G10

G10 has 80 rows of a four-variable covariance-profile fixture with a
deliberately injected observation. It is not a real contaminated field
trial. Do not remove that row merely because it makes a tree look
inconvenient. A legitimate large observation could represent a drought
response, a different soil horizon or a measurement problem; these
alternatives need evidence independent of the plot. The purpose here is
to see how the same extreme configuration affects tree construction and
diagnostics under different linkages.

With a fixed two-axis correlation PCA, the average and single linkage
cuts yield identical summary values in the reference table for several
cut metrics, but this is not proof that their complete trees are
identical. Their cophenetic correlations differ. A compact cut by
complete linkage has a smaller within-group sum of squares than the
average or single cut in this particular sample, while Ward’s greedy
sequence does not reach that value. This is entirely possible: a greedy
merge criterion minimizes the increment at each step rather than
globally optimizing a specified k. Comparing the two trees and the sizes
of the smallest branches clarifies which rows contribute to the
difference. The extreme point may be separated early or late according
to the criterion.

Do not rank algorithms by a single measure chosen after looking at the
results. A cut that isolates a singleton may show a favorable average
silhouette or Davies-Bouldin value because that small group is far from
its neighbors. Inspect group-specific summaries. If the purpose of the
analysis is a shortlist of representative genotypes, a singleton is not
automatically an undesirable result, but the sampling explanation must
be investigated before generalizing from it.

\
`d`` ``<-`` ``read_r08``(``"G10"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``, scale``=``TRUE``,ncomp``=``2``)`\
`fits`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"ward.D2"``,``"average"``,``"complete"``,``"single"``,``"mcquitty"``)``, ``function``(``m``)`\
`  `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,linkage``=``m``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``fits``, ``function``(``a``)`` `[`table`](https://rdrr.io/r/base/table.html)`(``a``$``cluster``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`sapply`](https://rdrr.io/r/base/lapply.html)`(``fits``, ``function``(``a``)`` ``a``$``cophenetic_correlation``)``)`\
`for``(``a`` ``in`` ``fits``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``$``metrics``)`\
`man`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,linkage``=``"average"``,distance``=``"manhattan"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``man``)``$``metrics``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(`[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,linkage``=``"ward.D2"``,distance``=``"manhattan"``)``,silent``=``TRUE``)``,``"try-error"``)``)`

If the analyst adds a sensitivity analysis without the injected point,
keep it separate and identify its rationale before inspection. Refit the
PCA on the reduced sample rather than just removing a point from its
score plot when the intended estimand is the full pipeline. The two
operations answer different questions. A leave-one-out comparison of the
shared observations can be reported as sensitivity to that point, not as
validation of a revised set of labels.

#### Independent numerical reference

| method             | n   | silhouette | cophenetic | wss   | ch    |
|--------------------|-----|------------|------------|-------|-------|
| ward/euclidean     | 80  | 0.3637     | 0.4771     | 109.4 | 48.48 |
| average/euclidean  | 80  | 0.4796     | 0.8239     | 165.8 | 18.89 |
| complete/euclidean | 80  | 0.4252     | 0.6346     | 93.96 | 62.77 |
| single/euclidean   | 80  | 0.4796     | 0.7089     | 165.8 | 18.89 |
| weighted/euclidean | 80  | 0.4185     | 0.7491     | 111.8 | 46.58 |
| average/cityblock  | 80  | 0.454      | 0.8111     | NA    | NA    |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-27.2. Linkage under contamination.](figuresR08/v27_02.svg)

Figure R08-27.2. Linkage under contamination.

*Figure R08-27.2. G10, fixed score plane, three groups; colors are local
labels. Independent Python reference on synthetic teaching data.*

### Case C. Plot-level and treatment-profile clustering in G02

The G02 fixture consists of five treatments observed in six complete
blocks. The four responses are generic, unitless quantities. In the
individual analysis the 30 plots enter the PCA and subsequently the
clustering. In the means analysis the five treatment means enter a new
PCA. These means are not the same as the centroids of the first score
matrix when the preprocessing and eigenvectors are reestimated; even
when projection is linear, the fit changes. In the figure the two panels
therefore have their own coordinate scales and local labels. The number
of groups is deliberately fixed at three to show the consequence of
changing the unit, not to assert that this is an optimal choice.

A five-row dataset split into three groups has limited information for
separation diagnostics, and a singleton contributes zero silhouette
under the usual convention. A large Dunn index can occur because one
within-group diameter is small and the groups are sparse. Do not
directly compare within-group sum of squares across 30 plots and five
means. The denominator, scale estimates and total variance are
different. A useful biological report identifies which treatments
cluster together and then shows the raw observations or supplementary
projected replicates to reveal variability concealed by averaging. The
original treatment means may also conceal block effects. In G03, where
some plots have been removed, a corresponding comparison with adjusted
means would be necessary if the target is a balanced marginal treatment
profile.

\
`d`` ``<-`` ``read_r08``(``"G02"``)``; ``x`` ``<-`` ``response_r08``(``d``)`\
`obj`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``x``, observation_id``=``d``$``observation_id``,`\
`                metadata``=``d``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`des`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``obj``, treatment``=``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`fi`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``obj``,``des``,level``=``"individual"``,ncomp``=``2``)`\
`fm`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``obj``,``des``,level``=``"means"``,ncomp``=``2``)`\
`hi`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``fi``,k``=``3``)``; ``hm`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``fm``,k``=``3``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``hi``$``membership``)``==``30L``,`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``hm``$``membership``)``==``5L``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``hi``$``membership``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``hm``$``membership``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(``fm``)``)`

The replicate projection is not a new partition. If a future application
requires prediction of cluster membership for supplementary plots,
specify a classification rule external to the hierarchy and assess
prediction error on independent data. Assigning each replicate the group
of its treatment is only inheritance of a treatment label and must be
labeled as such. A decision about treatment selection also requires
relevant agronomic outcomes, precision and the original experimental
analysis; hierarchical similarity is not a test of equal treatment
effects.

#### Independent numerical reference

| method           | n   | silhouette | cophenetic | wss   | ch    |
|------------------|-----|------------|------------|-------|-------|
| Individual plots | 30  | 0.491      | 0.7288     | 23.45 | 36.26 |
| Treatment means  | 5   | 0.3319     | 0.6782     | 2.478 | 4.966 |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-27.4. Distinct clustering targets.](figuresR08/v27_04.svg)

Figure R08-27.4. Distinct clustering targets.

*Figure R08-27.4. Separate fitted score spaces; no cross-level label
equivalence. Independent Python reference on synthetic teaching data.*

### Solved exercises

**Exercise 1. Distance retained by PCA.** Two standardized rows differ
by coordinates $`(3,4,12)`$ in a full orthonormal basis. What is the
Euclidean distance when the first two directions are retained? What is
lost, and what claim cannot be made from the reduced plot?

**Solution.** The full squared distance is $`9+16+144=169`$, so the full
distance is 13. The two-axis squared distance is 25 and the plotted
distance is 5. The omitted squared distance is 144, which represents
85.2 percent of this pair’s original squared distance. The fraction is
specific to the pair; it is not the explained variance percentage of the
fitted dataset. The two rows may appear close on the plot even though
they differ substantially in the omitted direction. A statement that
they are similar in all measured traits is therefore unjustified.
Compare pairwise full and reduced distances or show the third axis when
it represents a scientifically important trait contrast.

**Exercise 2. Ward increment.** Group A has two observations with
centroid 1; group B has three with centroid 6. In one Euclidean
dimension, calculate the increase of within-group sum of squares if they
merge. Does the existing within-group scatter enter the increase?

**Solution.** The coefficient is $`2(3)/(2+3)=6/5`$. The centroid
separation is 5 and its square is 25, so the increase is 30. The
existing within-group sums of squares cancel from the increment; they
still contribute to the new total within-group inertia. Under the SciPy
Ward height convention, the height is $`\sqrt{2(30)}\approx7.746`$. This
illustrates why a merge between large groups may have a substantial Ward
height even if their centroid separation is not large. It also explains
why a numerical tree height cannot be interpreted simply as the distance
between centroid coordinates.

**Exercise 3. Average versus weighted predecessor updates.** Suppose A
has two points, B has six, and their average-linkage distances to C are
3 and 7 respectively. Calculate the UPGMA and WPGMA updates after
merging A and B.

**Solution.** The UPGMA update weights by size, giving
$`(2\cdot3+6\cdot7)/8=6`$. WPGMA assigns equal weights to the
predecessor clusters, giving $`(3+7)/2=5`$. If another candidate merge
has dissimilarity 5.5, the two rules can prefer different next merges.
The example assumes the original distances are the appropriate
predecessor dissimilarities for each rule. An identical first merge does
not establish agreement later in the tree. Always record the precise
linkage name rather than simply writing “average method.”

**Exercise 4. Label and tree invariance.** The labels for six
observations under two fitted cuts are $`(1,1,2,2,3,3)`$ and
$`(7,7,4,4,9,9)`$. Are these two cuts different? Could their original
trees differ?

**Solution.** Each unordered pair has the same co-membership decision in
both cuts. Therefore the two partitions are identical, despite different
integer codes, and the adjusted Rand index is one. The trees can still
differ below or above the cut, including the order of within-group
merges or subsequent joins. Compare merge matrices and heights for tree
equivalence after resolving leaf conventions; compare pair membership
for cut equivalence. A report that calculates the percentage of equal
numerical labels without matching them would incorrectly conclude that
no observations agree.

**Exercise 5. Design and memory.** A trial has 50 treatments in eight
blocks and three repeated readings of each plot. The intended target is
treatment response. Would clustering all 1,200 readings solve the same
question as clustering 50 estimated means? Calculate the condensed
distance storage for 1,200 rows and for 50 rows.

**Solution.** There are $`1200\cdot1199/2=719400`$ distances, requiring
5,755,200 bytes at eight bytes per double. For 50 rows there are 1,225
distances, requiring 9,800 bytes. These are the vectors alone, not full
workspace. The reading-level analysis weights repeatedly measured plots
more heavily if readings are not balanced and may emphasize time or
local effects. The treatment-profile analysis instead describes
similarity of treatment response estimates. If the experiment supports a
marginal treatment profile, use the corresponding design-based
adjustment or explicit aggregation policy, retaining time as part of the
profile if scientifically necessary. Neither approach can be chosen on
memory alone. For uncertainty, resample the relevant experimental units
rather than independent readings, using the design-aware bootstrap
tutorial.

### Reporting and extension

A defensible analysis report includes the number and nature of the
objects, the active variables, transformation and scaling, the exact
score indices or preprocessed geometry, the linkage and distance, the
cut rule, group sizes, conditional interpretation of silhouettes and
cophenetic correlation, and a stable mapping to the observation
identifiers. Where there are ties, state whether the row order was
varied. Where the aim is exploratory, explicitly describe the result as
a partition of the measured sample. Where the aim is prediction, define
a separate out-of-sample classification procedure. Where treatments are
assigned within a randomized design, retain the original inferential
model for testing effects.

A reproducible reviewer should be able to reconstruct the same distance
matrix before seeing the groups. Inspect the metadata and confirm that
no treatment or generating-label code entered the numeric response
matrix. Check that distances are finite, that the expected number of
rows was retained and that the cut uses a supported combination. A
complete-case policy must be explicit; silently dropping a missing plot
can change the unit structure. Supplementary observations are useful for
visualization but do not alter the original tree. Record the software
and engine versions and distinguish independent numerical references
from execution of this package.

### Advanced laboratory: audit the distance definition before choosing a hierarchy

#### Reconstruct the geometry from a trait dictionary

Imagine that a breeding team measures yield in tonnes per hectare,
flowering time in days, height in centimeters and leaf nitrogen in grams
per kilogram. A meaningful trait dictionary identifies these units, the
direction of biological preference, whether zero is a possible measured
value, the measurement protocol and the sampling unit. Before
calculating a distance, decide whether the intention is to represent
observed dispersion in the physical units or similarity after assigning
a comparable variance scale to every trait. Do not standardize the
labels, identifiers, block numbers or other metadata as if they were
measurements. The numeric treatment code is not a continuous response.
For a trial with multiple leaves per plot, the plot may be the
experimental unit even though the rows initially represent leaves; an
average or measurement model may be needed before a plot-level
description.

Construct a small example using four traits with different units, and
convert height from centimeters to meters. The following recipe checks
invariance of distances after separate standardizations. It also
deliberately shows how covariance geometry changes under the same
conversion. The row names make the output interpretable even if the
order of rows is altered.

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``4.1``,``52``,``160``,``23``)``,B``=`[`c`](https://rdrr.io/r/base/c.html)`(``4.8``,``57``,``172``,``24``)``,`\
` C``=`[`c`](https://rdrr.io/r/base/c.html)`(``5.2``,``60``,``181``,``27``)``,D``=`[`c`](https://rdrr.io/r/base/c.html)`(``4.4``,``54``,``163``,``26``)``,E``=`[`c`](https://rdrr.io/r/base/c.html)`(``5.1``,``59``,``179``,``25``)``)`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"yield"``,``"flowering"``,``"height"``,``"leafN"``)`\
`y`` ``<-`` ``x``; ``y``[``,``"height"``]`` ``<-`` ``y``[``,``"height"``]``/``100`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``x``)``)``)``,`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``y``)``)``)``,tolerance``=``1e-10``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``x``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``y``)``)`\
`for``(``a`` ``in`` `[`list`](https://rdrr.io/r/base/list.html)`(``x``,``y``)``)`` ``{`\
`  ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``a``,scale``=``TRUE``,ncomp``=``2``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``2``)``$``membership``)`\
`}`

The equality check concerns distances in full standardized space. The
two-axis PCA distance is also invariant to a change of units when the
same standardized matrix is obtained and the retained subspace is
uniquely determined, but numerical ties at the retention boundary
require care. The unscaled covariance distances need not coincide. This
audit is more useful than telling a reader that one method was run on
raw data without describing the units. If an analyst wants certain
traits to carry explicit weights based on scientific importance, those
weights need a rationale independent of the outcome of clustering. The
standard clustering wrapper does not assign special trait weights based
on their role in the experiment. A custom weighted coordinate matrix can
be analyzed separately, but the geometry and transformations then belong
to the user-defined preprocessing.

#### Compare reduced and complete distances rather than only variance percentages

The projection residual for a pair can be calculated directly on the
fitted score matrix when enough positive components are stored. An
assessment of the median or upper quantile of the residual fraction
shows how often important pair differences are lost. The same statistic
can be computed only for between-treatment pairs if the scientific
purpose concerns treatment similarity. That subset must be identified
before inspecting the values, rather than choosing a favorable subset
after seeing the tree. For near-duplicate rows, a ratio with a near-zero
full-distance denominator is unstable; report absolute residual
distances for those pairs. A large proportion of explained variance does
not prevent a few pairwise residuals from being large.

\
`d`` ``<-`` ``read_r08``(``"G09"``)``; ``x`` ``<-`` ``response_r08``(``d``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``,scale``=``TRUE``,ncomp``=``4``)`\
`full`` ``<-`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``x``)``)``)``; ``reduced`` ``<-`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``f``$``scores``[``,``1``:``2``]``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``reduced``<=``full``+``1e-10``)``)`\
`positive`` ``<-`` ``full``>``1e-8`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``1``-``(``reduced``[``positive``]``/``full``[``positive``]``)``^``2``,`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``.25``,``.5``,``.75``,``.95``,``1``)``)``)`\
`a`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,dims``=``1``:``2``)`\
`b`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,space``=``"preprocessed"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``a``$``cluster``,``b``$``cluster``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``a``$``cophenetic_correlation``,``b``$``cophenetic_correlation``)``)`

This comparison does not change the original fit: it compares a cut in a
retained score plane to a cut in the complete preprocessed variable
space. All object identities must match. The change in the contingency
table may reflect the projection, not a difference in linkage. If the
two cuts agree, that is evidence of agreement for the tested sample and
settings only. If they disagree, examine the pairs that changed
membership and the omitted components that contributed to their original
distances. It may be appropriate to retain an additional axis when the
omitted contrast is directly related to a documented research objective,
even if its share of total variance is modest. Avoid selecting the axis
count to maximize agreement with labels that were supposed to be
reserved for external validation.

#### Understand stability of Euclidean distances under spectral rotation

Suppose two retained components describe a subspace whose individual
directions are not stable because the associated eigenvalues are close.
Apply a rotation by an angle of 35 degrees to the score matrix.
Distances between fitted rows are unchanged in exact Euclidean geometry,
so a deterministic Ward tree on the same pair distances should remain
the same apart from ties and numerical precision. A dendrogram of
variables with a non-Euclidean metric can behave differently. The
following exercise demonstrates the invariance without claiming that a
rotated axis is itself a principal component.

\
`d`` ``<-`` ``read_r08``(``"G11"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`t`` ``<-`` ``f``$``scores``; ``ang`` ``<-`` ``35``*``pi``/``180`\
`Q`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``ang``)``,`[`sin`](https://rdrr.io/r/base/Trig.html)`(``ang``)``,``-`[`sin`](https://rdrr.io/r/base/Trig.html)`(``ang``)``,`[`cos`](https://rdrr.io/r/base/Trig.html)`(``ang``)``)``,``2``,``2``)`\
`u`` ``<-`` ``t`[`%*%`](https://rdrr.io/r/base/matmult.html)`Q`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``t``)``)``,`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``u``)``)``,tolerance``=``1e-10``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``t``,method``=``"manhattan"``)``)``-`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``u``,method``=``"manhattan"``)``)``)``)``)`

It is tempting to align every individual component in a bootstrap before
clustering, because such alignment is essential when interpreting signed
loadings. For Euclidean clustering of the full selected subspace, sign
changes or orthogonal reorientations do not need to be corrected for the
distance calculation. Alignment is needed only if axis-specific
interpretations or matching of non-equivalent component sets is
intended. An arbitrary rotation changes the variances attributed to the
displayed axes and the covariance among their scores. It would be
misleading to attach the original eigenvalues to the rotated directions
as if they were still eigenvectors. A rotation can be used for an
invariance diagnostic, not to create a new PCA result without
documentation.

#### Trace the hierarchy to a decision about representative samples

For a researcher who needs to select one representative from each group,
a dendrogram cut alone is insufficient. It supplies group membership but
not a representative rule. The representative might be a medoid
minimizing average within-group distance, the sample with the best
independently defined agronomic outcome, or an observation closest to a
target trait profile. These choices lead to different decisions. An
analyst who selects a representative using the yield outcome, then
reports the representatives as independently high-yielding, has used the
same outcome twice. This is an exploratory selection, not validation. A
subsequent field trial with independently randomized plots can assess
the chosen accessions.

When the target is selection of genotypes, a cut on plot-level scores
may assign different replicates of one genotype to different groups.
That can reveal local variation, but it is not a well-defined genotype
classification unless an aggregation or assignment rule is supplied. If
a group includes several high-yielding plots from one genotype, it does
not contain several independently selected genotypes. In G02, the
treatment-level membership table has only five rows. Link the projected
replicates to their treatment identities, and distinguish the inherited
group label from an independent classification of each plot. If the
report needs one representative per treatment group, use a rule based on
treatment means, document their uncertainty and verify the chosen
treatment in new data.

For a study of soil profiles, the analogous issue is multiple horizons
per site. A tree fitted to horizons describes horizons, and it can
separate surface and subsurface characteristics rather than distinct
sites. A site-level classification requires an explicit site summary or
a model of the multivariate horizon profile. A depth indicator added to
the active numeric matrix changes the distance definition and can
dominate the hierarchy; treating depth as supplementary metadata allows
interpretation after fitting without adding that artificial distance.
The choice depends on the purpose of the analysis, and the same dataset
can legitimately support more than one descriptive hierarchy when the
targets are clearly distinguished.

#### Inspect ties and audit the provenance of a publication figure

A simple synthetic distance matrix can have identical entries,
particularly after rounding measured values. If an analyst rounds
distances before clustering to make a table readable, ties can be
created and merge choices can change. Round only for display. Test
row-order sensitivity by deliberately permuting input rows, rerunning
the same method and comparing co-membership after restoring identity
order. In an untied case, partitions should agree apart from numerical
rounding; in a tied case, more than one valid hierarchy may exist.
Report the presence of ties rather than choosing the input order that
yields a preferred group composition. This is also a useful regression
test for the package’s ID mapping.

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``0``)``,B``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``)``,C``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``)``,D``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``)``,E``=`[`c`](https://rdrr.io/r/base/c.html)`(``5``,``5``)``)`\
`a`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``x``,k``=``3``,linkage``=``"complete"``)`\
`b`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``x``[`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``1``,``3``,``5``)``,``]``,k``=``3``,linkage``=``"complete"``)`\
`q`` ``<-`` ``b``$``cluster``[`[`match`](https://rdrr.io/r/base/match.html)`(``a``$``observation_id``,``b``$``observation_id``)``]`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``a``$``cluster``,``q``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``tree``$``height``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``b``$``tree``$``height``)`

A scientific figure should not rely solely on colors to indicate
branches. A cut line, leaf IDs, group membership table and legend are
complementary. If labels are too dense, show a truncated overview and
make the full tree available as a vector or interactive figure. A
high-resolution raster image does not restore readability if the figure
is reduced to a small printed panel; choose readable label sizes and
provide the underlying data. Use identical metric definitions for
figures intended to compare linkages. A rotated dendrogram is an
alternative display of the same tree only if branch connectivity and
heights remain unchanged. A heatmap beside a dendrogram should disclose
whether the rows and columns were clustered separately and whether the
heatmap is of standardized measurements or score coordinates.

The expected outcome of this laboratory is a record of analytical
decisions, not a single winning linkage. The analyst should archive the
fitted PCA, original geometry, tree and cut membership; the source
dataset and a data dictionary; the R script and session information; and
a note indicating whether the calculation was exploratory, conditional
or externally validated. The independent figures in this chapter show
how to communicate contrasting outcomes, while the R scripts verify the
actual wrapper behavior in the installed package. The distinction
remains essential until the runtime checks are completed.

### Numerical interpretation workshop: linkage fidelity and group recovery

The numerical table accompanying this chapter allows an explicit
comparison that should not be reduced to a single recommended method. In
G09, the cophenetic correlations for Ward and average linkage in
Euclidean geometry are about 0.639 and 0.663, while the external
adjusted Rand values are about 0.543 and 0.521. If the task were to
preserve the overall distances in a hierarchy, the former comparison
would favor average linkage among these candidates; if the task were to
recover the simulation labels at the chosen cut, the latter comparison
would favor Ward. The distinction matters because the cophenetic
correlation uses every pair of input distances, not the grouping at a
selected height. A tree can approximate the distance ordering relatively
well and still make a cut that separates or combines generating groups.
These numerical differences are descriptive of one fixture, and the
external criterion is available only because the label was generated in
a simulation.

Notice also that single linkage in G09 has an adjusted Rand value close
to zero in the retained geometry, despite a positive mean silhouette and
a finite cophenetic correlation. The existence of positive separation
diagnostics is not evidence of external recovery. A connected chain can
leave a large heterogeneous group and several peripheral leaves. Compare
the sizes of groups, the tree branches and the actual contingency table
rather than interpreting the positive silhouette as agreement with a
known reference. In a real dataset without truth, this type of failure
could go unnoticed if only the mean width were reported. A sensitivity
analysis with different linkages and inspection of the original
variables can reveal that the grouping is more dependent on the
algorithm than on a stable underlying pattern.

In G10, the average and single linkage solutions have a relatively
favorable silhouette but much larger WSS than the complete linkage
solution. For a researcher interested in compact groups of phenotypic
profiles, this disagreement prompts an examination of the within-group
distributions. A single outlying profile can make the centroid distance
between an isolated group and a large group very large, improving a
distance-based ratio without reducing the heterogeneity of the remaining
observations. Do not infer that the isolated profile is an invalid
measurement; inspect its identity and the measurement protocol. If the
scientific purpose is to flag unusual observations, the same separation
may be useful. A validation criterion should be chosen in view of that
purpose.

The average linkage candidate using Manhattan distances deliberately
leaves WSS and CH undefined in the reference table. These missing
entries are not inferior scores. They indicate that a Euclidean inertia
measure would not describe the declared Manhattan geometry under the
package contract. The two average-linkage trees use different distance
definitions, so even their cophenetic correlations describe fidelity
relative to different input dissimilarities. This is a comparison of
analytical choices rather than a controlled test of the linkage alone.
When documenting the effect of a metric, hold the linkage constant and
report the metric on every plot and table.

Finally, in G02 the two clustering targets are not interchangeable. The
tree of plots reflects thirty realized rows; the tree of means reflects
five profiles after aggregation and a new PCA. The mean-level Dunn index
can look larger even though the associated silhouette is lower. With
only five objects and three groups, singleton effects and diameter
estimates can dominate. A direct ranking of the two analyses would
answer no coherent scientific question. Instead ask whether the group
interpretation is about plot-level heterogeneity or treatment-level
response, show the replicates in the appropriate geometry, and use a
design-aware uncertainty analysis for the selected target. The numerical
comparison is useful precisely because it demonstrates this distinction
rather than choosing one aggregation as universally better.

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

Ward, J. H. (1963). Hierarchical grouping to optimize an objective
function. *Journal of the American Statistical Association*, 58,
236–244. [DOI](https://doi.org/10.1080/01621459.1963.10500845).

Murtagh, F., & Legendre, P. (2014). Ward’s hierarchical agglomerative
clustering method: which algorithms implement Ward’s criterion? *Journal
of Classification*, 31, 274–295.
[DOI](https://doi.org/10.1007/s00357-014-9161-z).

Rousseeuw, P. J. (1987). Silhouettes: a graphical aid to the
interpretation and validation of cluster analysis. *Journal of
Computational and Applied Mathematics*, 20, 53–65.
[DOI](https://doi.org/10.1016/0377-0427(87)90125-7).
