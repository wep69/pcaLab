# Cluster validation and candidate comparison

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

![Cluster validation and comparison: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_30.svg)

Cluster validation and comparison: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A group solution can be evaluated by compactness, separation and
agreement with another solution. Within-cluster sum of squares is
meaningful for particular distance geometry and decreases with k;
silhouette relates cohesion and separation. Adjusted Rand is invariant
to labels and corrects for chance under its reference model.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on cluster validation and candidate
comparison; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Validation and candidate selection (0.4.0 candidate)

Fit candidate configurations on identical input rows and dimensions.
Conditional silhouette and Dunn for density methods must be read with
coverage and common row identity. A small subset of tightly grouped rows
does not automatically constitute a superior solution. BIC and ICL
compare Gaussian mixture models in the same data space; component count
is not necessarily the hard group count. For fuzzy clustering, Xie-Beni
is minimized (with fixed fuzzifier across k). These are descriptive
criteria, not hypothesis tests or bootstrap stability.

\
`grid`` ``<-`` `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``iris``[``,``1``:``4``]``, `[`list`](https://rdrr.io/r/base/list.html)`(`\
`  ward2``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``2``)``,`\
`  ward3``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``3``)``,`\
`  km3``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``3``)``)``, seed``=``7``)`\
`grid``$``evaluation``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"candidate"``,``"k"``,``"silhouette"``,``"ch"``,``"dunn"``,``"davies_bouldin"``)``]`\
`grid``$``agreement`

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`` ``{`\
`  ``d`` ``<-`` `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``iris``[``,``1``:``4``]``, `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    eps03``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.3``,minPts``=``4``)``,`\
`    eps06``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.6``,minPts``=``4``)``)``)`\
`  ``d``$``evaluation``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"candidate"``,``"k"``,``"coverage"``,``"silhouette"``,``"status"``)``]`\
`}`

Candidate failures and engine warnings remain available. For large
datasets, exact distance-based indices may be unavailable under the
memory budget.

### A small verification: Coverage is not silhouette

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`assigned`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``,``2``,``0``,``0``,``NA``)`\
[`mean`](https://rdrr.io/r/base/mean.html)`(``assigned``[``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``assigned``)``]``>``0``)`

### Applied agronomy exercise

Evaluate a predeclared set of Ward and K-means candidates at k from two
to four on a common geometry. Add a density candidate and examine its
grouped fraction separately. Compare agreement using jointly grouped
rows and record the number of common observations. Avoid selecting a
method by a single scalar ranking.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Metrics that condition on assigned observations cannot fairly compare
candidates with very different coverage without reporting that coverage.
A failed candidate belongs in the evaluation ledger. Internal validation
cannot establish external agronomic usefulness; independent field
validation is needed.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_cluster_validate()`

Validate a fitted clustering.

\
[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``clustering``, max_dist_bytes ``=`` ``512`` ``*`` ``1024``^``2``)`

- **clustering:** A fitted pca_cluster object.

- **max_dist_bytes:** Approximate distance workspace budget in bytes.

**Returns:** List containing metrics, per-row silhouette, observation
identifiers and grouped mask.

Dunn uses minimum intergroup distance divided by maximum intragroup
diameter. Davies-Bouldin uses mean Euclidean centroid distances. WSS, CH
and Davies-Bouldin are omitted for density methods and non-Euclidean
distances. Noise label zero is excluded from silhouette and Dunn.
Undefined metrics are NA. BIC and ICL use the maximization convention
for Gaussian mixtures. Fuzzy indices describe membership degrees, not
probabilities.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(`[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``iris``[``,``1``:``4``]``, k``=``3``)``)``$``metrics`\
[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(`[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``iris``[``,``1``:``4``]``, k``=``3``,`\
`  linkage``=``"average"``, distance``=``"manhattan"``)``)``$``metrics`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``, quietly``=``TRUE``)``)`\
`  `[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(`[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``iris``[``,``1``:``4``]``, eps``=``.4``)``)``$``metrics`

#### `pca_cluster_grid()`

Evaluate named clustering candidates.

\
[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``x``, ``candidates``, dims ``=`` ``NULL``, space ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"preprocessed"``)``, seed ``=`` ``NULL``, max_dist_bytes ``=`` ``512`` ``*`` ``1024``^``2``)`

- **x:** A pca_fit or numeric matrix/data frame.

- **candidates:** Uniquely named list of argument lists for pca_cluster.
  Supply method and k, or density parameters; common options belong to
  the grid.

- **dims:** Selected PC indices.

- **space:** Scores or preprocessed variables.

- **seed:** Optional local RNG seed.

- **max_dist_bytes:** Approximate distance workspace budget per
  candidate.

**Returns:** List with evaluation table, fitted candidates, warnings,
errors, pairwise agreement and row identities.

Each candidate is fitted once. Failures are retained. Density silhouette
and Dunn are conditional on grouped rows; coverage must be considered.
Rand and ARI are computed on jointly grouped rows, with common coverage
and comparability flags. No universal ranking across methods or
inference is claimed.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``iris``[``,``1``:``4``]``, `[`list`](https://rdrr.io/r/base/list.html)`(``a``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``2``)``,`\
`  b``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``3``)``)``, seed``=``7``)``$``evaluation`\
[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``iris``[``,``1``:``4``]``, `[`list`](https://rdrr.io/r/base/list.html)`(``a``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``2``)``,`\
`  b``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``3``,linkage``=``"average"``)``)``)``$``agreement`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``, quietly``=``TRUE``)``)`\
`  `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``iris``[``,``1``:``4``]``, `[`list`](https://rdrr.io/r/base/list.html)`(``a``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.3``)``,`\
`    b``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.6``)``)``)``$``evaluation`

#### `pca_cluster_evaluate()`

Evaluate clustering across candidate values of k.

\
[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``x``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"kmeans"``, ``"pam"``, ``"hclust"``, ``"mclust"``)``, k_range ``=`` ``2``:``10``, nstart ``=`` ``25``, B ``=`` ``999``, dims ``=`` ``NULL``, ``...``)`

- **x:** A pca_fit or numeric matrix.

- **method:** kmeans, pam, hclust, mclust, clara or fuzzy.

- **k_range:** Candidate integers. One is allowed for mixtures only.

- **nstart:** Random starts for k-means and fuzzy c-means.

- **B:** Gap reference simulations; zero disables gap.

- **dims:** Selected PC indices.

- **…:** Named engine options and common space, seed and max_dist_bytes.

**Returns:** A pca_cluster_evaluate object with evaluation table, fits,
recommendations, gap status and errors.

BIC and ICL are maximized for Gaussian mixtures. Xie-Beni is minimized
for fuzzy clustering. Gap is available for Euclidean k-means, PAM and
hierarchy without fixed medoids. It simulates all k from one through the
maximum candidate; reported gap rows follow requested k. best_k uses the
in-range gap recommendation or silhouette (CH if unavailable) for hard
methods, BIC for mixtures, and Xie-Beni for fuzzy. Selection uses
unrounded values. Use pca_cluster_grid for density.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``iris``[``,``1``:``4``]``, k_range``=``2``:``4``, B``=``0``, seed``=``7``)`\
[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``iris``[``,``1``:``4``]``, method``=``"hclust"``, k_range``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``4``)``, B``=``0``,`\
`  linkage``=``"complete"``,distance``=``"manhattan"``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`\
`  `[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``iris``[``,``1``:``4``]``, method``=``"mclust"``, k_range``=``1``:``3``,B``=``0``)`

#### `pca_cluster_compare()`

Compare clustering methods in a common input space.

\
[`pca_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)`(``x``, methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"kmeans"``, ``"pam"``, ``"hclust"``)``, k ``=`` ``NULL``, dims ``=`` ``NULL``, nstart ``=`` ``25``, indices ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"silhouette"``, ``"ch"``, ``"wss"``)``, ``...``)`

- **x:** A pca_fit or numeric matrix.

- **methods:** Distinct supported method names.

- **k:** Fixed k for non-density candidates; density methods detect k.

- **dims:** Selected PC indices.

- **nstart:** Random starts for k-means and fuzzy c-means.

- **indices:** Metric names, including dunn, davies_bouldin, bic, icl
  and fuzzy indices. BIC is an alias for bic.

- **…:** Common space, seed, max_dist_bytes, named options or
  method_options (named list of per-method argument lists).

**Returns:** A pca_cluster_compare object with comparison, fits, errors
and pairwise Rand/ARI.

Pairwise agreement uses jointly grouped observations and reports common
coverage. No overall ranking across geometries or noise coverages is
imposed.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)`(``iris``[``,``1``:``4``]``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"kmeans"``,``"hclust"``)``, k``=``3``, seed``=``7``)`\
[`pca_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)`(``iris``[``,``1``:``4``]``, methods``=``"hclust"``, k``=``2``, indices``=`[`c`](https://rdrr.io/r/base/c.html)`(``"dunn"``,``"davies_bouldin"``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`\
`  `[`pca_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)`(``iris``[``,``1``:``4``]``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"kmeans"``,``"dbscan"``)``,`\
`    method_options``=`[`list`](https://rdrr.io/r/base/list.html)`(``dbscan``=`[`list`](https://rdrr.io/r/base/list.html)`(``eps``=``.4``,minPts``=``4``)``)``)`

#### `pca_cluster_report()`

Generate a descriptive clustering report.

\
[`pca_cluster_report`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)`(``x``, clustering ``=`` ``NULL``, method ``=`` ``"kmeans"``, k_range ``=`` ``2``:``8``, dims ``=`` ``NULL``, k_eval_only ``=`` ``FALSE``, ``...``)`

- **x:** A pca_fit or numeric matrix.

- **clustering:** Optional fitted pca_cluster or legacy complete label
  vector.

- **method:** Clustering method.

- **k_range:** Candidate k values.

- **dims:** Selected PC indices.

- **k_eval_only:** Legacy logical flag adding an evaluation note.

- **…:** Engine options and common B, space, seed and max_dist_bytes.

**Returns:** A pca_cluster_report with evaluation and descriptive
validation.

Without a supplied fit, fixed-k methods report the selected candidate.
Supplied fitted objects and density methods do not run a k search. A
legacy label vector is accepted for complete default-geometry partitions
only. No bootstrap stability is claimed.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_cluster_report`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)`(``iris``[``,``1``:``4``]``, k_range``=``2``:``3``, B``=``0``, seed``=``7``)`\
[`pca_cluster_report`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)`(``iris``[``,``1``:``4``]``, method``=``"hclust"``, k_range``=``2``:``4``, B``=``0``,`\
`  distance``=``"manhattan"``,linkage``=``"complete"``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`\
`  `[`pca_cluster_report`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)`(``iris``[``,``1``:``4``]``,method``=``"dbscan"``,eps``=``.4``,minPts``=``4``)`

## Expanded scientific tutorial (R08)

> **Reproducibility.** The new numerical illustrations are independent
> Python references from synthetic teaching data, not executed pcaLab
> results. Run R recipes locally.

Methodological reading: Rousseeuw (1987), Hubert and Arabie (1985),
Tibshirani et al. (2001) and Meilă (2007).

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

### Validation is a question, not a single number

Cluster validation has several distinct purposes. Internal validation
summarizes geometry of the fitted partition, external validation
compares with an independently defined partition or known simulation
labels, stability evaluates sensitivity to perturbations or resampling,
and predictive validation evaluates a specified rule on new
observations. These are not interchangeable. In a soil characterization
exercise, a partition with large silhouette may be useful for describing
the measured data. It does not necessarily reproduce a soil taxonomy,
nor does it imply that a classifier would assign future soil samples
correctly. In a plant breeding program, group recovery in a simulation
with known labels provides a useful calibration scenario but does not
supply external ground truth in a field trial. The intended decision
should determine the validation target.

The package validation layer operates on fitted clustering objects and a
common geometry when comparing candidates. This is essential: a method
fitted to standardized plot-level scores must not be ranked directly
against another fitted to adjusted treatment means using its WSS. An
internal index can be calculated for each separately, but its value
depends on the sample, number of rows, scale and geometry. In a
comparison grid, declare common inputs, selected axes, metric
conventions, candidate settings and an explicit policy for noise. Keep
warnings and errors. A failed candidate is not equivalent to a valid
candidate with a low score. A metric may be undefined even when the
engine returned a valid partition, for example when all rows belong to
one positive group.

#### Silhouette, local separation and the singleton convention

For observation i in a positive cluster with at least two members, let
a(i) be the mean distance to other members of its own group. Let b(i) be
the minimum, across other groups, of the mean distance to the members of
that group. The silhouette width is

``` math
s(i)=\frac{b(i)-a(i)}{\max\{a(i),b(i)\}}.
```

If a and b are positive, the ratio lies between -1 and one. Positive
values indicate smaller average within-group distance than nearest
competing group distance. Negative values indicate a row is, on average,
closer to another group. A singleton is assigned zero by the usual
convention, and a partition with one group or as many groups as rows has
no defined ordinary silhouette. The package uses the optional `cluster`
engine and provides missing values when the calculation cannot be made.
A negative width does not prove a misclassification, because the fitted
procedure may optimize an objective other than this local mean-distance
criterion. It does identify a useful case for further examination.
Rousseeuw (1987) introduced the silhouette representation.

An overall mean can conceal a small unstable group. Inspect individual
widths and group-specific summaries alongside the group counts. A high
average on a small set of density cores can conceal substantial noise.
For density methods exclude zero labels from the distance evaluation;
report the number of grouped rows and the coverage. In a common-row
comparison between two candidates, the subset may be smaller still; name
it explicitly. Never replace excluded or undefined widths with zero when
computing the mean. A zero width is a valid numerical value under the
singleton convention or equal separation, not a missing code.

#### Within and between sum of squares

For a complete Euclidean partition, let $`\bar z`$ be the grand mean and
$`\bar z_g`$ the group mean. Total inertia decomposes into

``` math
T=\sum_i\|z_i-\bar z\|^2=W+B,
```

where W is the within-group sum of squares and
$`B=\sum_g n_g\|\bar z_g-\bar z\|^2`$. The Calinski-Harabasz index is

``` math
CH=\frac{B/(k-1)}{W/(n-k)},
```

when the denominators are defined. It rewards between-group separation
relative to within-group dispersion with a degrees-of-freedom
adjustment. It resembles an F ratio but should not be reported as an F
statistic or p value for an unsupervised partition selected from the
same data. The partition is itself chosen using the observations, so the
usual ANOVA reference distribution is not justified. The package reports
WSS and CH for complete Euclidean candidates, not as metrics for
Manhattan geometry or density fits with an explicit rejection option.

WSS is necessarily nonincreasing with k at the global optimum of
squared-distance partitioning; it is unsuitable as a sole selector
because it favors larger k. Local search results need not obey
monotonicity if some runs fail to find comparable optima. CH can favor a
different resolution from silhouette because it weights groups and
squared dispersion differently. Compare the two rather than declaring
one universally more correct. For G10, an extreme row can dominate
squared inertia and change the preferred resolution under CH. This is a
scientific reason to investigate group structure and influence, not an
automatic instruction to remove the observation.

#### Dunn and Davies-Bouldin indices

The classical Dunn index uses the smallest cross-group pair distance
divided by the largest within-group diameter. It is particularly
sensitive to a single boundary pair or an extreme row that enlarges a
diameter. If all within-group diameters are zero, the denominator is
undefined. The package uses the input metric for Dunn when the distance
computation is feasible. For a density fit, the numerator and
denominator use only positive labels, and coverage remains essential.
Davies-Bouldin uses for each group the largest ratio of the sum of two
mean radial scatters to the distance between their centroids, then
averages over groups. Smaller values correspond to more compact groups
relative to centroid separation. Coincident centroids make this
calculation ill-defined. It is an Euclidean centroid-based diagnostic in
this package.

The indices weight features differently. Dunn uses extreme pairwise
distances, silhouette uses average distances to groups, CH uses squared
distances to centroids and degrees of freedom, and Davies-Bouldin
averages worst centroid-pair ratios across groups. A compact singleton
contributes differently to each. Even when values can be computed, they
need not lead to the same choice. The point of the candidate table is to
expose these differences. Do not normalize the metrics and average them
into an undocumented composite score. If a composite is essential for a
specific decision, predeclare its weights, transformations and handling
of undefined values and assess sensitivity to those choices.

#### Gap statistic and model-based criteria

The Gap statistic compares log within-group dispersion in the observed
data with an expected log dispersion under a reference distribution.
With B simulated reference datasets, let
$`Gap(k)=\overline{\log W_k^*}-\log W_k`$. The usual one-standard-error
rule selects the smallest candidate k satisfying
$`Gap(k)\geq Gap(k+1)-s_{k+1}`$, using the Monte Carlo standard error
convention that includes the factor $`\sqrt{1+1/B}`$. Tibshirani,
Walther and Hastie (2001) introduced this approach. A reference
distribution is a modeling choice. A uniform distribution in a bounding
box after a rotation is not the same null as a continuous gradient with
spatial dependence. The package uses the appropriate R helper and rule
for compatible fixed-k Euclidean methods. It does not turn the Gap
statistic into a p value for the existence of biological clusters.

BIC and ICL summarize fitted Gaussian mixture models, not arbitrary hard
partitions. The maximizing BIC convention is used here; ICL adds a
penalty related to classification uncertainty, so a good density
representation with overlapping components can be less attractive for a
hard classification. The two criteria can select different component
counts. Fuzzy partition coefficient, entropy and Xie-Beni are tied to
the fuzzy model and its fuzzifier. A candidate grid may contain hard,
density and soft methods, but columns that are not defined for a method
remain missing. The user should not compare BIC to a fuzzy coefficient
or choose an overall winner from ranks of incommensurable metrics.

#### Comparing partitions without matching numerical labels

Let $`n_{gh}`$ be a contingency table of two partitions on the same n
rows. Define $`A=\sum_g\binom{n_{g+}}2`$, $`B=\sum_h\binom{n_{+h}}2`$,
and $`C=\sum_{g,h}\binom{n_{gh}}2`$. With $`M=\binom n2`$, the adjusted
Rand index under the usual fixed-marginal chance model is

``` math
ARI=\frac{C-AB/M}{(A+B)/2-AB/M}.
```

The value is invariant to permutation of group labels, equals one for
identical nondegenerate partitions, and can be negative for agreement
below the chance baseline. In degenerate cases the package uses the
explicit convention in its comparison code. Hubert and Arabie (1985)
provide the adjusted partition comparison. The unadjusted Rand index
measures pair agreement without that correction and is not a substitute.
With a large number of pairs separated in both partitions, the
unadjusted score can look high despite weak agreement about positive
groups.

Variation of information is $`VI=H(U)+H(V)-2I(U;V)`$, where the
entropies and mutual information are computed from the same contingency
proportions using natural logarithms here. It is a distance on
partitions of the same set; zero denotes identical partitions up to
labels. If two partitions have different eligibility sets, calculating
it on their intersection is a conditional diagnostic rather than a
metric over the original complete datasets. The same caution applies to
ARI. The package compares positive labels on common eligible rows,
reports the number of common rows and coverage, and does not claim that
high agreement on a tiny intersection establishes whole-sample
equivalence.

### Case A. Known generating labels in G09

G09 contains 120 synthetic unitless profiles with a generating label. It
is appropriate for an external validation demonstration because labels
were generated separately and excluded from active PCA and candidate
fitting. This case uses standardized two-axis scores, and compares
k-means at k from two to five, Ward and average linkage at three, and
DBSCAN at three radii. The independent reference table includes ARI
against the known label vector only where appropriate; density ARI is
conditional on the positive rows. It is crucial that the generating
labels are not used to select the axes or to initialize groups before
assessing recovery. Doing so would bias the evaluation toward that
synthetic truth.

K-means at three groups has ARI about 0.579 and silhouette about 0.438.
Ward at three has slightly lower agreement in this reference. DBSCAN
with radius 0.3 has a larger conditional silhouette but assigns only 52
of 120 observations to six groups, and its ARI on those rows is about
0.335. This is a direct demonstration of why the two axes of the
validation plot require coverage information. DBSCAN with larger radii
detects one positive group; silhouette is undefined. A high silhouette
conditional on rejection is not directly comparable to a complete
partition. The original objective and the decision to permit rejection
determine which candidate can address the research question.

The contingency figure for k-means k=3 illustrates the permutation
invariance of pair-based criteria. If colors in the fitted score plot
are permuted, the contingency columns move but the sum of within-cell
pairs does not change. Even when fitted group counts coincide with the
generating count, labels may cross group boundaries. Use the table
rather than equating the number of groups with successful recovery. A
report should state the simulation case, sample size, preprocessing,
axes, candidate grid, number of attempts and scoring policy. It should
not claim that the same k will generalize to a different distribution or
a real crop trial.

\
`d`` ``<-`` ``read_r08``(``"G09"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`candidates`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``k2``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``2``)``,k3``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``3``)``,`\
` k4``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``4``)``,k5``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``5``)``,`\
` ward``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``3``,linkage``=``"ward.D2"``)``,avg``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``3``,linkage``=``"average"``)``,`\
` d03``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.3``,minPts``=``5``)``,d06``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.6``,minPts``=``5``)``,`\
` d12``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``1.2``,minPts``=``5``)``)`\
`g`` ``<-`` `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``f``,``candidates``,seed``=``17``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``g``$``evaluation``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``g``$``agreement``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``g``$``errors``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` ``{`\
` ``for``(``a`` ``in`` ``g``$``fits``)`` ``{`\
`  ``j`` ``<-`` ``a``$``cluster``>``0`\
`  ``if``(`[`sum`](https://rdrr.io/r/base/sum.html)`(``j``)``>=``2``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``coverage``=`[`mean`](https://rdrr.io/r/base/mean.html)`(``j``)``,ARI``=``mclust``::`[`adjustedRandIndex`](https://mclust-org.github.io/mclust/reference/adjustedRandIndex.html)`(``d``$``truth``[``j``]``,``a``$``cluster``[``j``]``)``)``)`\
` ``}`\
`}`

Use the candidate table to identify genuinely successful fits before
evaluating scores. The optional DBSCAN backend may be absent; the grid
records failures. Do not treat an unavailable backend as a zero
silhouette. For the fixed-k candidates, the R implementation can be
compared with direct
[`stats::kmeans`](https://rdrr.io/r/stats/kmeans.html) or
[`stats::hclust`](https://rdrr.io/r/stats/hclust.html) on identical
stored scores and settings. The synthetic generating labels are external
to the fit, but not an independent validation sample. An honest
performance claim would require many generated datasets and uncertainty
summaries, not a single fixture.

#### Independent numerical reference

| method    | k   | coverage | silhouette | ch    | dunn    | ari_truth |
|-----------|-----|----------|------------|-------|---------|-----------|
| kmeans2   | 2   | 1        | 0.3722     | 77.09 | 0.03126 | 0.3165    |
| kmeans3   | 3   | 1        | 0.4382     | 114.5 | 0.0957  | 0.5788    |
| kmeans4   | 4   | 1        | 0.4007     | 110.1 | 0.04323 | 0.4298    |
| kmeans5   | 5   | 1        | 0.3716     | 105.2 | 0.08946 | 0.4085    |
| Ward3     | 3   | 1        | 0.4291     | 110.2 | 0.1126  | 0.5426    |
| average3  | 3   | 1        | 0.4248     | 107.4 | 0.1046  | 0.5213    |
| DBSCAN0.3 | 6   | 0.4333   | 0.6927     | NA    | 0.603   | 0.3349    |
| DBSCAN0.6 | 1   | 0.9417   | NA         | NA    | NA      | 0         |
| DBSCAN1.2 | 1   | 1        | NA         | NA    | NA      | 0         |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-30.1. External versus internal
criteria.](figuresR08/v30_01.svg)

Figure R08-30.1. External versus internal criteria.

*Figure R08-30.1. ARI uses generating labels only for synthetic G09;
coverage accompanies density metrics. Independent Python reference on
synthetic teaching data.*

![Figure R08-30.2. Contingency table.](figuresR08/v30_02.svg)

Figure R08-30.2. Contingency table.

*Figure R08-30.2. Permutation of fitted labels changes columns, not ARI.
Independent Python reference on synthetic teaching data.*

### Case B. Noise and changing eligibility in G10

G10 has no generating cluster labels. It includes an injected extreme
observation, but that fact does not define the correct partition for the
remaining rows. The internal criteria can be used to examine the fitted
geometric structure only. Compare complete k-means and hierarchical fits
with density candidates under the same two-axis geometry. At radius 0.3
DBSCAN has conditional silhouette about 0.546 but coverage 0.2625; at
radius 0.6 the coverage is 0.825 and the conditional silhouette about
0.399. At radius 1.2 almost all rows are grouped but there is only one
positive group, so the silhouette is undefined. The coverage and
conditional quality figure is a companion to the partition plot, not a
replacement for reporting membership.

Among the complete candidates, the average linkage at three groups has a
higher silhouette than k-means at three in this sample, while its CH is
much smaller. The measures evaluate distinct properties. An extreme
point forming a small separate group can make a favorable distance ratio
while leaving a large heterogeneous cluster. Examine the group sizes and
per-observation widths. If a researcher needs compact groups with every
row assigned, density candidates with low coverage may be outside the
admissible set; if the goal is to identify reliable dense cores, their
reject option can be desirable. Choose the admissible set before ranking
any candidates.

\
`d`` ``<-`` ``read_r08``(``"G10"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`g`` ``<-`` `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``f``,`[`list`](https://rdrr.io/r/base/list.html)`(``k3``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``3``)``,`\
` avg``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``3``,linkage``=``"average"``)``,`\
` d03``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.3``,minPts``=``5``)``,d06``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.6``,minPts``=``5``)``,`\
` d12``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``1.2``,minPts``=``5``)``)``,seed``=``17``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``g``$``evaluation``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``g``$``agreement``)`\
`for``(``a`` ``in`` ``g``$``fits``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``a``$``cluster``)``)`

If agreement is calculated between the two density candidates, use only
the same positive rows in both. Record how many observations were
removed from the comparison due to noise or missing assignment. An
agreement of one on ten jointly grouped rows does not imply that 80 rows
were classified consistently. The pairwise candidate table is useful
because it exposes both agreement and support. For a real agronomic
decision, investigate the identities of rows repeatedly rejected, check
measurement quality, and retain the complete sample unless a documented
exclusion policy and independent evidence justify otherwise.

#### Independent numerical reference

| method    | k   | coverage | silhouette | ch    | dunn    |
|-----------|-----|----------|------------|-------|---------|
| kmeans2   | 2   | 1        | 0.4117     | 56.17 | 0.04209 |
| kmeans3   | 3   | 1        | 0.4308     | 64.39 | 0.08984 |
| kmeans4   | 4   | 1        | 0.3411     | 69.22 | 0.06338 |
| kmeans5   | 5   | 1        | 0.335      | 68.77 | 0.06364 |
| Ward3     | 3   | 1        | 0.3637     | 48.48 | 0.07837 |
| average3  | 3   | 1        | 0.4796     | 18.89 | 0.2088  |
| DBSCAN0.3 | 3   | 0.2625   | 0.546      | NA    | 0.3176  |
| DBSCAN0.6 | 2   | 0.825    | 0.3987     | NA    | 0.08    |
| DBSCAN1.2 | 1   | 0.9875   | NA         | NA    | NA      |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-30.3. Coverage and silhouette.](figuresR08/v30_03.svg)

Figure R08-30.3. Coverage and silhouette.

*Figure R08-30.3. No ordinary cluster assigned to noise; undefined
values omitted. Independent Python reference on synthetic teaching
data.*

### Case C. Candidate disagreement without cluster truth in G11

The G11 covariance-profile fixture has no discrete generating labels. It
can therefore demonstrate how internal metrics favor different
resolutions even when no known answer is available. Use the two-axis
correlation scores and examine k-means k=2,3,4,5, plus Ward and average
linkage at k=3. In the independent reference, silhouette is greatest at
four among the k-means candidates, whereas CH is slightly greater at
five. The relative differences are small and do not establish that
either is a true number of populations. WSS declines as the group count
increases. This is precisely the setting where an automatic rule based
on one maximum can produce an apparently decisive answer to an
ill-defined scientific question.

The candidate agreement map compares complete partitions on identical
rows. It is invariant to the numerical codes of the groups. If the
analyst wants to compare a three-group solution with a four-group
solution, a many-to-one contingency summary may reveal that one method
subdivides a particular group while preserving most of the others. ARI
alone does not reveal which group split or merged. Inspect the
contingency table and original measurements, and decide if the finer
partition adds meaningful information. A near-tied spectral structure in
the underlying covariance fixture also motivates testing alternative
retained subspaces, but correlation scaling can change the spectral gap.
Do not assert an eigengap property without calculating it in the fitted
geometry.

\
`d`` ``<-`` ``read_r08``(``"G11"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``f``,method``=``"kmeans"``,k_range``=``2``:``5``,B``=``0``,seed``=``17``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"cluster"``,quietly``=``TRUE``)``)`` ``{`\
`  ``b`` ``<-`` `[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``f``,method``=``"kmeans"``,k_range``=``2``:``5``,B``=``50``,seed``=``17``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``b``)`\
`}`\
`g`` ``<-`` `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``f``,`[`list`](https://rdrr.io/r/base/list.html)`(``k3``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``3``)``,`\
` k4``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``4``)``,ward``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``3``)``)``,seed``=``17``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``g``$``evaluation``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``g``$``agreement``)`

The Gap calculation in the second block is a local R exercise and no
independent Gap results are provided here. Use the recorded random seed,
reference simulation count and rule. Increase B to assess Monte Carlo
variability when using it for a real analysis. A stable decision across
several metrics and plausible geometries can be informative, but
stability is still not proof of discrete latent populations. When
clusters are used in downstream tests, selection from the same outcome
data can induce circularity. A confirmatory analysis should use
independent data or an appropriate post-selection strategy.

#### Independent numerical reference

| method    | k   | coverage | silhouette | ch    | dunn    |
|-----------|-----|----------|------------|-------|---------|
| kmeans2   | 2   | 1        | 0.3128     | 39.95 | 0.05418 |
| kmeans3   | 3   | 1        | 0.3361     | 47.63 | 0.07098 |
| kmeans4   | 4   | 1        | 0.352      | 48.03 | 0.04189 |
| kmeans5   | 5   | 1        | 0.3413     | 48.83 | 0.05945 |
| Ward3     | 3   | 1        | 0.3029     | 34.47 | 0.06476 |
| average3  | 3   | 1        | 0.2946     | 19.46 | 0.1327  |
| DBSCAN0.3 | 1   | 0.0625   | NA         | NA    | NA      |
| DBSCAN0.6 | 3   | 0.6875   | 0.233      | NA    | 0.07819 |
| DBSCAN1.2 | 1   | 0.9625   | NA         | NA    | NA      |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-30.4. Criteria disagreement.](figuresR08/v30_04.svg)

Figure R08-30.4. Criteria disagreement.

*Figure R08-30.4. No generating cluster truth is available for this
covariance fixture. Independent Python reference on synthetic teaching
data.*

![Figure R08-30.5. Agreement among candidates.](figuresR08/v30_05.svg)

Figure R08-30.5. Agreement among candidates.

*Figure R08-30.5. Agreement is symmetric and invariant to label
renumbering. Independent Python reference on synthetic teaching data.*

### Solved exercises

**Exercise 1. Silhouette.** A plot has mean distance 2 to other members
of its own group and mean distances 5 and 3 to two other groups.
Calculate its width.

**Solution.** The nearest alternative by mean distance has b=3, not 5.
The width is $`(3-2)/3=1/3`$. If its own mean distance were 4 with
alternatives unchanged, the width would be $`(3-4)/4=-0.25`$. A negative
value is a flag to inspect this plot, not automatically an error in
assignment. The fitted algorithm may use a different objective; a
legitimate boundary profile can have negative width.

**Exercise 2. CH and WSS.** Suppose n=20, k=3, within sum of squares 12
and total sum of squares 60. Compute CH.

**Solution.** Between inertia is 48. The numerator is 48/2=24 and
denominator 12/17, so CH is 34. This is not an F test with 2 and 17
degrees of freedom because group membership was estimated from the data.
If n or k changes, CH changes even if a raw ratio B/W remains the same.
Report its definition and sample geometry.

**Exercise 3. ARI by pairs.** Compare partitions A=(1,1,2,2) and
B=(1,2,1,2).

**Solution.** The 2 by 2 contingency table has all four cells equal to
one. Thus C=0, the row and column pair totals are both 2, and M=6. The
expected common positive pairs under the fixed-marginal model are 4/6.
The denominator is 2-4/6=4/3. The ARI is $`(-2/3)/(4/3)=-0.5`$. The
negative value is valid. Renaming B’s labels cannot change these counts.
Agreement is not the fraction of identical integer labels.

**Exercise 4. VI and a subdivision.** Partition A has two equally sized
groups and partition B splits each into two equally sized subgroups,
with no crossing. Find VI.

**Solution.** A has entropy $`\log2`$, B has entropy $`\log4`$, and
knowing B determines A. Mutual information is therefore $`\log2`$. VI is
$`\log4-\log2=\log2`$, approximately 0.693 natural units. The partitions
are not identical even though B perfectly refines A. This illustrates
why a comparison can detect changes in resolution without interpreting
them as misclassification. It is only defined here on the same original
rows.

**Exercise 5. Gap rule.** For k=1,2,3 the observed Gap values are 0.10,
0.50, 0.54 and the standard errors for k=2 and 3 are 0.06 and 0.08.
Which k is selected by the smallest-k one-SE rule?

**Solution.** For k=1 compare 0.10 with $`0.50-0.06=0.44`$; the
criterion fails. For k=2 compare 0.50 with $`0.54-0.08=0.46`$; it
succeeds, so k=2 is selected. The maximum Gap itself occurs at k=3, but
the rule intentionally favors the simpler adequate resolution under this
reference. It does not supply a p value and its result depends on the
null simulation and Monte Carlo settings.

### Publication and verification protocol

Report the candidate grid before presenting any chosen partition, and
retain the engine errors, warnings and undefined metric reasons. State
the unit of analysis, row identity policy, scale, retained components,
method and parameters. For every density solution, report total rows,
grouped rows, noise count and conditional criteria. For partition
comparisons, report common eligible rows and whether the external
reference is known generating truth, independent classification or
another fitted partition. The latter is agreement, not accuracy. For
mixtures and fuzzy fits, distinguish model-based and geometric indices
from the hard-partition criteria. A validation script should compare the
package’s calculations with direct formulas on a small known partition,
check invariance to relabeling, and verify that missing or noise rows do
not enter inappropriate metrics. The resampling extension in tutorial 31
addresses stability, not predictive validation. Use repeated independent
simulations for general claims of recovery, and report uncertainty in
estimated performance rather than relying on a single benchmark figure.

### Advanced laboratory: independently reconstruct the metrics and their eligibility

#### A common-partition audit using elementary arithmetic

For a small set of coordinates and a fixed partition, internal
validation can be checked without fitting any clustering algorithm. The
purpose is to separate the arithmetic of a diagnostic from the procedure
that produced the labels. If the package wrapper returns a different
value, compare the exact metric definition, singleton convention, row
order and distance scale. In particular, some implementations of Dunn
use centroid distances or average cross-group distances instead of the
minimum pairwise distance; numerical differences may reflect a different
definition rather than an error. The package uses minimum cross-group
pair distance and maximum within-group diameter. The following direct
calculation verifies the Euclidean variance decomposition and
conditional validity of the ratios on a small fit.

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``0``)``,B``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``)``,C``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``)``,D``=`[`c`](https://rdrr.io/r/base/c.html)`(``5``,``5``)``,E``=`[`c`](https://rdrr.io/r/base/c.html)`(``5``,``6``)``,F``=`[`c`](https://rdrr.io/r/base/c.html)`(``6``,``5``)``)`\
`a`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``x``,k``=``2``)`\
`g`` ``<-`` ``a``$``cluster``; ``z`` ``<-`` ``a``$``scores``; ``n`` ``<-`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``z``)``; ``k`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``g``)``)`\
`W`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(`[`split`](https://rdrr.io/r/base/split.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n``)``,``g``)``,``function``(``j``)`[`sum`](https://rdrr.io/r/base/sum.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``z``[``j``,,drop``=``FALSE``]``,``2``,`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``z``[``j``,,drop``=``FALSE``]``)``,``"-"``)``^``2``)``,`[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)``)``)`\
`T`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``z``,``2``,`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``z``)``,``"-"``)``^``2``)``; ``B`` ``<-`` ``T``-``W`\
`CH`` ``<-`` ``(``B``/``(``k``-``1``)``)``/``(``W``/``(``n``-``k``)``)``; ``m`` ``<-`` `[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``$``metrics`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``m``$``wss``)``,``W``)``)``,`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``m``$``ch``)``,``CH``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``W``=``W``,B``=``B``,T``=``T``,CH``=``CH``)``)`

The audit uses the actual returned labels, not a presumed partition. It
is possible to know the correct arithmetic even if the hierarchical
method changes the cut because of a tie. The same idea can be extended
to Dunn by constructing a full distance matrix, splitting rows by group
and comparing minimum cross distances with maximum within diameters. For
Davies-Bouldin, compute each centroid and the mean ordinary distance of
its members to that centroid; compare ratios for every pair of
centroids, take the maximum for each group and average these maxima.
These steps clarify why a large diameter or a close pair of centroids
can have distinct impacts. They also expose whether the wrapper treats a
singleton as a group with zero radial scatter rather than discarding it.

A direct silhouette reference needs a convention for groups with one
member and a clear definition of which rows participate. For a complete
Euclidean partition with at least two groups and fewer groups than rows,
[`cluster::silhouette`](https://rdrr.io/pkg/cluster/man/silhouette.html)
supplies a comparator. For a density partition, first retain only rows
with positive labels and calculate distances in the same coordinate
space. An analyst should not compute a full distance matrix including
noise and then take the mean of widths after the fact, because including
noise as a group changes the competing group distance for every positive
row. The eligibility restriction must occur before the silhouette
calculation. In the returned per-observation vector, map the resulting
positive-row values back to the original order, leaving noise missing.
This is a valuable regression test independent of how the density
algorithm finds its labels.

#### Compare on a common set of identities, not row positions

Two candidate partitions may be presented in different row orders,
especially when one result is sorted by group for a figure. Compare
labels only after aligning by the stable observation identifier. If a
row is missing from one fit because an upstream preprocessing policy
removed it, the complete-case sets differ. One may calculate a
descriptive comparison on their intersection, but the two fitted
geometries may themselves have been reestimated on different data. State
these differences rather than assuming the resulting agreement is an
isolated method comparison. The package grid prevents changing the
common input geometry across candidates; comparisons across
independently fitted PCA objects require a different audit.

Consider a field trial with duplicate treatment labels and unique plot
IDs. Matching by treatment name is insufficient, because several plots
share that name. An accidental many-to-many join can replicate rows and
change the pair counts used by ARI. Check uniqueness before joining. If
the desired comparison is at treatment level, construct the
treatment-level summaries first, then compare the five or ten
treatment-profile IDs. Do not average cluster integers across
replicates, because integer labels are nominal and
permutation-dependent. A treatment with replicates in two groups has a
distribution of labels, not a numerical average that represents an
intermediate group. For a treatment-level partition, cluster the
intended treatment profiles or define a documented aggregation of
memberships. Both approaches require a clear interpretation of
group-level uncertainty.

\
`a`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``id``=``letters``[``1``:``6``]``,label``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``,``2``,``0``,``3``)``)`\
`b`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``id``=`[`c`](https://rdrr.io/r/base/c.html)`(``"f"``,``"d"``,``"c"``,``"b"``,``"a"``,``"g"``)``,label``=`[`c`](https://rdrr.io/r/base/c.html)`(``8``,``7``,``7``,``9``,``9``,``8``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``!`[`anyDuplicated`](https://rdrr.io/r/base/duplicated.html)`(``a``$``id``)``,``!`[`anyDuplicated`](https://rdrr.io/r/base/duplicated.html)`(``b``$``id``)``)`\
`j`` ``<-`` `[`merge`](https://rdrr.io/r/base/merge.html)`(``a``,``b``,by``=``"id"``,suffixes``=`[`c`](https://rdrr.io/r/base/c.html)`(``"_a"``,``"_b"``)``)`\
`positive`` ``<-`` ``j``$``label_a``>``0`` ``&`` ``j``$``label_b``>``0`\
[`print`](https://rdrr.io/r/base/print.html)`(``j``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``j``$``label_a``[``positive``]``,``j``$``label_b``[``positive``]``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``mclust``::`[`adjustedRandIndex`](https://mclust-org.github.io/mclust/reference/adjustedRandIndex.html)`(``j``$``label_a``[``positive``]``,``j``$``label_b``[``positive``]``)``)`

This constructed example deliberately changes row order and includes an
identity present in only one partition. Agreement is calculated only for
common rows with positive labels. The output should accompany the full
numbers of eligible and noneligible identities. If common-row coverage
is very low, refrain from interpreting agreement as whole-sample
consistency. For a benchmark, the denominator for external accuracy
should be specified separately: scoring only accepted predictions can be
useful when there is a reject option, but it must be accompanied by the
rejection rate. This is similar to assessing a classifier that abstains
on ambiguous profiles. Internal and external comparisons should not
silently use different eligibility policies under a common heading of
performance.

#### Quantify candidate selection instability with a predeclared rule

A validation grid contains several candidate methods and k values. If
the analyst inspects all the indices and chooses whichever one favors
the desired group count, the resulting explanation is circular. A
predeclared rule can make the decision auditable, even when the purpose
is descriptive. For example, specify that candidates must assign every
row, that two to six groups are practically interpretable, that no group
should contain fewer than a scientifically justified number of distinct
units, and that silhouette is the primary internal criterion with CH
used only as a sensitivity check. These conditions must be related to
the scientific decision, not invented after seeing the table. If the
goal is to identify dense cores rather than classify all rows, a minimum
coverage rule may replace the full-assignment condition. A density
solution with one group is not automatically a computational failure,
but it is outside a decision rule requiring several groups.

When the index curves are flat near the maximum, selecting a unique k
can exaggerate the evidence. Report competing resolutions and group
profiles. A difference of 0.002 in mean silhouette is a descriptive
difference; without a sampling analysis it is not statistically
significant. If multiple random starts give different partitions at
essentially the same objective, compare membership and boundary rows. A
bootstrap stability analysis can examine variability under an intended
sampling design, but reselecting k in every draw is a different pipeline
from holding the original k fixed. The current stability workflows use
fixed method settings across attempts. To study selection instability of
k, implement an explicitly documented outer resampling procedure that
evaluates the candidate grid in each draw and records the selected k,
failures and ties. Do not claim that the existing hard-label consensus
automatically includes model selection uncertainty when the count was
fixed.

#### Build a benchmark that supports a methodological claim

A single fixture is a useful regression check, not a comprehensive
benchmark. A scientific comparison should vary the number of variables,
sample size, degree of group overlap, imbalance, outlier contamination,
dependence structure and spectral separation. Include a continuum with
no discrete groups, because an algorithm that always returns a requested
k can appear successful when evaluated only on cases with known discrete
populations. In truth-known simulations, define the external recovery
metric before fitting. When the group count is not known, assess
recovery of the count as well as membership. In density methods, record
coverage and external agreement on positive rows; consider a
prespecified scoring rule for rejected observations if the goal requires
complete classification. Record parameter tuning policies and apply
comparable computational budgets.

The data-generating labels should remain unavailable during
preprocessing and tuning unless an explicitly supervised benchmark is
intended. If the same labels select q and evaluate ARI, the assessment
is optimistic. Separate tuning scenarios from held-out evaluation
scenarios or use an appropriately nested design. When comparing methods
on the same synthetic replicate, use paired differences of performance
metrics and summarize uncertainty across replicates. Do not treat every
pair of observations within one dataset as an independent replicate of a
method comparison. Pairwise scores share observations and are strongly
dependent. The simulation replicate is the natural unit for uncertainty
about average performance across the specified generator. Report
failures, time and memory alongside successful metrics, with clear
denominators. A method that fails on difficult cases may look superior
if only its successful runs are averaged.

The G09, G10 and G11 tables in this chapter are intentionally limited to
one realization per registered case. Their numerical outputs are
independent Python references, not measurements of pcaLab’s runtime or a
validated comparative performance study. The 09A benchmark protocol in
the package contains the broader validation agenda; execution in R
remains a release requirement. Any claim about superiority over another
R package should be postponed until direct comparable runs and
uncertainty summaries are available. The same caution applies to
optional engines: a comparison of a wrapper with its delegated engine
primarily checks argument forwarding and result contracts, not a new
clustering algorithm.

### Numerical interpretation workshop: criteria on incompatible denominators

In G09, k-means at three groups has the largest silhouette and external
ARI among the complete k-means candidates tested. The Ward cut at three
has a slightly smaller silhouette and different WSS. These are useful
descriptive comparisons because both candidates operate on the same
active score matrix and assign all 120 rows. The external ARI compares
with the known generating labels, but the fact that k=3 is favored in
this fixture does not validate the same selection rule in a continuum or
in a design with unequal group sizes. For a benchmark intended to
support a methodological claim, repeat the comparison across many
independent simulated datasets, record failure rates and calculate
uncertainty in differences using the simulation dataset as the unit. The
independent values in this vignette are not sufficient for that
inference.

The DBSCAN radius 0.3 in G09 yields silhouette about 0.693, higher than
any complete candidate in the table, but it groups only 52 of 120 rows.
Its external ARI conditional on those positive rows is lower than the
complete k-means ARI in this example. The two ARIs are not directly
comparable estimates of full-sample recovery because they use different
rows. A matched comparison could calculate both candidates’ ARI on the
52 rows assigned by DBSCAN, but that would still be conditional on a
subset selected by one candidate. It would answer how the methods
compare on that subset, not how the complete classification performs on
all 120 rows. This distinction is especially important when a rejection
option is used in applied studies. An analyst must state whether the
target includes all objects or only confidently assigned profiles.

For G10, among the complete candidates, average linkage has a higher
silhouette than k-means at k=3, while its CH is substantially lower. A
compact extreme or singleton can change nearest-group distances and
centroid ratios, even when the largest cluster is heterogeneous. A lower
CH indicates a different ratio of between to within inertia after
adjustment for k and n. Neither value is a p value; the partition was
selected using the same observations. Examine cluster sizes, per-group
widths and the original responses. A scientist who wants to represent a
rare profile may regard a singleton as an important outcome, whereas a
scientist who needs groups with sufficient replication for follow-up
might exclude singleton solutions by a predefined practical constraint.
This is an example of a decision criterion informed by the scientific
question rather than by metric maximization alone.

G11 exhibits different preferred k values for silhouette and CH among
the tested k-means candidates. Their maxima are close to neighboring
values, so a uniquely selected number of clusters could exaggerate the
evidence. The agreement heatmap provides a separate view of whether
partitions change substantially between candidates. Even a low variation
of the internal scores can accompany a substantial change in individual
assignments. Review the contingency table and identify whether a
candidate subdivides one group or reorganizes several groups. If the
underlying covariance fixture represents a continuous process rather
than discrete populations, the partition may still be useful for
summarization, but it should be described as a chosen resolution of that
continuum. The internal scores have no direct interpretation as an
estimate of the probability that a true population count equals k. This
final example reinforces the need to report competing metrics, their
eligibility and the scientific purpose, rather than manufacture a
universal ranking across methods.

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

Rousseeuw, P. J. (1987). Silhouettes: a graphical aid to the
interpretation and validation of cluster analysis. *Journal of
Computational and Applied Mathematics*, 20, 53–65.
[DOI](https://doi.org/10.1016/0377-0427(87)90125-7).

Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of
Classification*, 2, 193–218. [DOI](https://doi.org/10.1007/BF01908075).

Tibshirani, R., Walther, G., & Hastie, T. (2001). Estimating the number
of clusters in a data set via the gap statistic. *Journal of the Royal
Statistical Society: Series B*, 63, 411–423.
[DOI](https://doi.org/10.1111/1467-9868.00293).

Meilă, M. (2007). Comparing clusterings: an information based distance.
*Journal of Multivariate Analysis*, 98, 873–895.
[DOI](https://doi.org/10.1016/j.jmva.2006.11.013).
