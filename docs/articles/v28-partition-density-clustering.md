# Partition and density clustering with noise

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

![Partition and density clustering: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_28.svg)

Partition and density clustering: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

K-means minimizes squared Euclidean distances to centers, PAM chooses
observed representatives and CLARA approximates medoid clustering by
sampling. Density methods identify neighborhoods of sufficient
concentration and may label observations as noise. These objectives can
yield different structures even in the same data geometry.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on partition and density clustering with
noise; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Partition and density methods (development 04B)

Choose k-means for squared Euclidean loss, PAM for representative
observed medoids, or CLARA for sampling-based medoid clustering of
larger datasets. Use DBSCAN when a radius and minimum neighborhood size
are meaningful, and HDBSCAN to explore a density hierarchy. Neither
density method requires k. Use the same frozen geometry when comparing
methods; Manhattan distance is available for PAM and CLARA only in this
interface. Active mean profiles and individual rows are different
targets; fitted row IDs and experimental metadata are retained.
Supplementary projections do not acquire membership automatically.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`p`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``fit``, k ``=`` ``3``, dims ``=`` ``1``:``2``, seed ``=`` ``17``)`\
`p``$``membership``[``1``:``6``, ``]`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"cluster"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``m`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``fit``, ``3``, ``"pam"``, dims ``=`` ``1``:``2``, metric ``=`` ``"manhattan"``)`\
`  ``large`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``fit``, ``3``, ``"clara"``, seed ``=`` ``17``, silhouette ``=`` ``FALSE``)`\
`}`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``z`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``0``:``4``/``20``, ``0``)``, `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``3`` ``+`` ``0``:``4``/``20``, ``3``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``10``, ``10``)``)`\
`  ``d`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``z``, method ``=`` ``"dbscan"``, eps ``=`` ``0.3``, minPts ``=`` ``3``)`\
`  ``d``$``membership`\
`  ``d``$``coverage`\
`  ``h`` ``<-`` `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``z``, ``"hdbscan"``, minPts ``=`` ``3``)`\
`  ``h``$``membership`\
`}`

Label 0 means noise, not an additional group. Noise is excluded from
silhouettes; report coverage and the evaluated denominator, not just
conditional silhouette. A high silhouette among a small fraction of rows
is not necessarily desirable. The HDBSCAN membership strength is not a
calibrated probability of a true group. For large data, skip exact
silhouettes or keep the memory budget explicit. Coverage-aware
comparisons are available; density bootstrap consensus conditions on
jointly grouped observations.

### A small verification: An extreme point and center shift

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`x`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``4``,``30``)`\
[`c`](https://rdrr.io/r/base/c.html)`(``mean``=`[`mean`](https://rdrr.io/r/base/mean.html)`(``x``)``,median``=`[`median`](https://rdrr.io/r/stats/median.html)`(``x``)``)`

### Applied agronomy exercise

Compare K-means and PAM on a two-dimensional score matrix with a
deliberately extreme point. Then vary DBSCAN eps and minimum
neighborhood size. Record the fraction of observations assigned to
groups as well as any conditional silhouette score. Try a configuration
where all observations are noise and inspect the diagnostic.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Do not treat noise as an ordinary cluster in agreement metrics. Density
parameters are meaningful only relative to the scaling and distance
used. A high silhouette among a small subset is not necessarily a better
result than reasonable coverage of the dataset.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_cluster_partition()`

Fit a hard partition to the supplied matrix or the active rows of a PCA
fit.

\
[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``x``, k ``=`` ``3L``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"kmeans"``, ``"pam"``, ``"clara"``)``,`\
`    dims ``=`` ``NULL``, metric ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"euclidean"``, ``"manhattan"``)``,`\
`    space ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"preprocessed"``)``, nstart ``=`` ``25L``, seed ``=`` ``NULL``,`\
`    silhouette ``=`` ``TRUE``, max_dist_bytes ``=`` ``512`` ``*`` ``1024``^``2``, ``...``)`

- **x:** A pca_fit or numeric matrix/data frame.

- **k:** Requested number of groups, less than the row count.

- **method:** K-means, PAM or CLARA.

- **dims:** Distinct positive component indices.

- **metric:** Euclidean or Manhattan; k-means requires Euclidean.

- **space:** Scores or stored preprocessed classical PCA variables.

- **nstart:** Number of random starts for k-means.

- **seed:** Optional local seed, restoring the caller’s RNG state.

- **silhouette:** Whether to compute exact silhouettes when feasible.

- **max_dist_bytes:** Approximate four-vector distance workspace budget.

- **…:** Named engine options: k-means algorithm, iter.max, trace; PAM
  medoids, do.swap, trace.lev, variant, pamonce; CLARA samples,
  sampsize, trace, pamLike, correct.d.

**Returns:** A pca_cluster object with keyed membership, geometry,
engine and diagnostics.

No additional scaling. CLARA uses R’s RNG and defaults to five samples,
with pamLike and correct.d enabled. K-means defaults to 100 iterations.
The engine result and active row metadata are retained. The budget is
not a total memory bound. Exact silhouette may be omitted for large
inputs, with status recorded. Euclidean WSS and CH are not reported for
Manhattan geometry. Engine warnings remain visible. Supplementary rows
are not assigned. Results are descriptive.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``iris``[``, ``1``:``4``]``, k ``=`` ``3``, seed ``=`` ``7``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"cluster"``, quietly ``=`` ``TRUE``)``)`\
`  `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``iris``[``, ``1``:``4``]``, ``3``, ``"pam"``, metric ``=`` ``"manhattan"``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"cluster"``, quietly ``=`` ``TRUE``)``)`\
`  `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``iris``[``, ``1``:``4``]``, ``3``, ``"clara"``, seed ``=`` ``7``, samples ``=`` ``8``)`

#### `pca_cluster_density()`

Detect density-based groups in the active input geometry using optional
package dbscan.

\
[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``x``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"dbscan"``, ``"hdbscan"``)``, eps ``=`` ``NULL``,`\
`    minPts ``=`` ``5L``, dims ``=`` ``NULL``, space ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"preprocessed"``)``,`\
`    borderPoints ``=`` ``TRUE``, silhouette ``=`` ``TRUE``, max_dist_bytes ``=`` ``512`` ``*`` ``1024``^``2``)`

- **x:** A pca_fit or numeric matrix/data frame.

- **method:** DBSCAN or HDBSCAN.

- **eps:** Positive finite radius, required only for DBSCAN.

- **minPts:** Minimum points parameter, including the point itself.

- **dims:** Distinct positive component indices.

- **space:** Scores or stored preprocessed classical PCA variables.

- **borderPoints:** Include DBSCAN border points; FALSE requests
  DBSCAN\*. Omit for HDBSCAN.

- **silhouette:** Compute exact silhouette for non-noise rows when
  feasible.

- **max_dist_bytes:** Approximate distance workspace budget; not a total
  memory bound.

**Returns:** A pca_cluster object with engine, keyed membership, number
of groups, noise count, coverage and diagnostic status.

Euclidean distances only. The detected k excludes label zero (noise).
Noise has NA silhouette; conditional silhouette must be interpreted
together with coverage. All-noise and one-group results are valid but
silhouettes are undefined. HDBSCAN membership strength is not a
calibrated posterior probability. No extra scaling or supplementary
assignment. A conservative memory guard is applied to HDBSCAN. Results
are descriptive.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``z`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``0``:``4``/``20``, ``0``)``, `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``3`` ``+`` ``0``:``4``/``20``, ``3``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``10``, ``10``)``)`\
`  `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``z``, eps ``=`` ``0.3``, minPts ``=`` ``3``)`\
`  `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``z``, eps ``=`` ``0.001``, minPts ``=`` ``3``)`\
`  `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``z``, method ``=`` ``"hdbscan"``, minPts ``=`` ``3``)`\
`}`

## Expanded scientific tutorial (R08)

> **Reproducibility.** The new numerical illustrations are independent
> Python references from synthetic teaching data, not executed pcaLab
> results. Run R recipes locally.

Methodological reading: Ester et al. (1996), Campello et al. (2013) and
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

### Different objectives, not interchangeable algorithms

A partitioning procedure assigns each active row to one of a specified
number of groups. A density-based procedure can return no groups, one
group or several groups, and can leave observations unassigned. The
distinction matters in agricultural applications. If the purpose is to
select a fixed number of representative germplasm accessions, a medoid
partition directly supplies candidate representatives. If the purpose is
to detect concentrations of similar soil profiles and mark isolated
profiles for follow-up, a density-based analysis may be more
appropriate. A noise label is an algorithmic decision under a particular
metric and neighborhood radius; it is not evidence of an erroneous
observation. There is no requirement that every research question be
converted into a fixed-k partition.

For any classical PCA fit, the active score rows are the units to be
clustered. Supplementary observations that were projected into those
coordinates are not assigned by these methods. The number of retained
components and preprocessing determine the distance geometry before the
algorithm is chosen. A two-dimensional plot can display the first two
coordinates of a four-component clustering, but cannot portray the
complete geometry. In that situation the analyst should label the figure
as a projection of the fitted partition and report all axes used.
Distinct groups may overlap visually in a projection, or an apparently
clear boundary may be absent in the complete score space.

#### K-means: inertia minimization

For a partition $`C_1,\dots,C_k`$ of the active rows $`z_i`$, k-means
minimizes the squared Euclidean objective

``` math
W=\sum_{g=1}^k\sum_{i\in C_g}\|z_i-\bar z_g\|^2.
```

The best center of a nonempty group under this loss is its arithmetic
mean. To see this, replace an arbitrary center $`a`$ by
$`\bar z_g+(a-\bar z_g)`$, expand the squares and sum. The cross term
vanishes and the remaining additional loss is $`n_g\|a-\bar z_g\|^2`$.
Alternating updates of assignments and centers can reach a local
optimum; the R engine may use a different update scheme such as
Hartigan-Wong. Multiple starts reduce sensitivity to a single
initialization but do not guarantee a global optimum. The seed, number
of starts, maximum iterations and algorithm must be recorded. The
package rejects a nonzero `ifault` returned by the engine rather than
silently treating the fit as reliable.

The k-means objective decreases as the globally optimal k increases
until each distinct row can be its own group. Hence small WSS alone
cannot select k. The elbow is a descriptive pattern, sensitive to scale
and to the candidate range. Internal diagnostics and a scientifically
defensible resolution are needed. The objective penalizes squared
deviations and therefore gives large residual distances substantial
influence. It tends to prefer approximately compact groups in Euclidean
coordinates, even when the generating process is a continuum or the true
shapes are elongated. Interpreting its centers as population types
requires additional evidence.

#### Medoid partitioning and large samples

A medoid is an actual observed row selected as a representative. With a
dissimilarity $`d`$, the objective is to minimize the sum of distances
from rows to their nearest selected medoid. Unlike the arithmetic mean,
the representative retains a measured identity. A selected genotype or
soil sample can be revisited, whereas a centroid may describe a
combination of traits that no individual possesses. PAM searches a space
of medoid configurations, typically using a build and swap procedure. An
exact search through all combinations is possible only for small
datasets; the independent reference used here implements deterministic
greedy addition followed by best swaps, not the internal
[`cluster::pam`](https://rdrr.io/pkg/cluster/man/pam.html)
implementation. Ties and initialization can produce alternate solutions.

The wrapper supports Euclidean and Manhattan geometry for PAM and CLARA;
no additional scaling is applied. Manhattan medoids can be useful if
absolute coordinate differences are the scientific definition of
dissimilarity, but the choice is not an automatic treatment for
outliers. With PCA scores, Manhattan distances are sensitive to
arbitrary orthogonal rotations of a near-tied spectral subspace. When
the metric matters more than the direction labels, Euclidean geometry
may be preferable. Compare different distance definitions explicitly and
do not report Euclidean CH or WSS as measures of a Manhattan fit under
the current validation contract.

CLARA reduces the cost of searching medoids by fitting on subsamples and
assessing candidate medoids against the full data. This is a
computational strategy, not a justification for ignoring rare
observations. If a rare genotype cluster is absent from a subsample, it
may not be represented by a medoid. Increase the number of samples or
sample size only with an explicit computational budget. Record the
sample settings, seed, resulting representatives and full-data
objective. The approximation can produce a different result from full
PAM; compare objectives and identities on a tractable subset before
assuming equivalence. The package’s memory guard is approximate and
cannot account for every engine allocation.

#### Density connectivity and the meaning of noise

DBSCAN defines a neighborhood around each point using radius
$`\varepsilon`$. Under the convention used here, a core point has at
least `minPts` points in the neighborhood including itself. Two core
points can be connected through a path of core neighbors. Border points
may be assigned to a nearby core cluster; points not reachable from a
core cluster are noise. A border point adjacent to multiple components
can have an ambiguous assignment that depends on traversal order. The
option `borderPoints=FALSE` requests the DBSCAN\* convention, which
excludes border points from groups. For the standard DBSCAN wrapper,
epsilon must be strictly positive and finite, minPts is at least two,
and the geometry is Euclidean. The number of groups is detected rather
than supplied. Ester et al. (1996) provide the original
density-connectivity formulation.

HDBSCAN constructs a hierarchy using a density-related distance,
commonly introduced through mutual reachability. If core distance is
defined by a specified neighborhood order, the mutual reachability
distance between two points is the maximum of their two core distances
and their ordinary separation. Sparse links are thereby made longer
relative to dense links. A hierarchical density procedure summarizes
groups at different density levels rather than imposing one fixed global
epsilon. Campello et al. (2013) provide a foundational treatment. The R
wrapper here accepts `minPts` and does not accept an epsilon or explicit
DBSCAN border option for HDBSCAN. Its membership-strength and outlier
quantities should be interpreted according to the engine, not as
calibrated probabilities of biological group membership.

Density estimates become sensitive to dimension and local sample size.
In a large-dimensional score space, neighborhoods can be sparse, and a
radius appropriate for a two-dimensional projection may not be suitable
after adding components. Dimensionality reduction can improve local
geometry when discarded components are dominated by noise; it can also
remove a scientifically relevant direction. The choice must precede
interpretation of density or noise. A scale change applied to all
coordinates multiplies the radius needed for identical neighborhoods by
the same scale factor. Reestimating the relative scales of individual
variables changes neighborhoods nonuniformly, so no single rescaling of
epsilon is generally sufficient.

#### Coverage is part of validation

For density methods the fraction of grouped rows is a separate quantity
from the silhouette computed on those rows. If only a small subset of
well separated cores is assigned, its conditional silhouette can be high
even while most data remain unassigned. Conversely, a candidate that
assigns almost every observation to one connected group has high
coverage and no meaningful silhouette. The package does not treat label
zero as another ordinary group. A zero or missing metric must not be
recoded as poor performance without recording the reason. Distinguish
zero, which may be a valid value, from undefined because the number of
eligible groups is insufficient.

### Case A. Fixed-k candidates in G09

Use the registered synthetic four-variable G09 fixture. Standardize the
active variables, retaining two score axes. The 120 generating labels
are held out until the external recovery comparison. Compare k-means and
a medoid-swap reference for k from two to six. Both procedures assign
all rows, but their objectives are different. In the numerical table the
WSS column for medoids evaluates squared distances to group means after
obtaining the medoid partition; it is not the sum of distances minimized
by the medoid algorithm. Comparing their WSS is useful only as a common
descriptive diagnostic.

At three groups, both methods give nearly identical mean silhouettes in
the reference calculation. The adjusted Rand agreements with the known
labels differ slightly. Increasing k reduces WSS but can decrease
recovery of the generating labels. This shows why an elbow, a silhouette
peak and an external recovery criterion can disagree. Even the best
agreement in this particular two-axis demonstration is far from perfect,
which is a reminder that standardization and projection can obscure
generating structure. The fixture name must not be used as proof that
clusters in the transformed score plane are perfectly separated.

The two scatter panels use independent integer label codes. They are not
matched by color. To compare assignments, construct an identity-keyed
contingency table or an ARI. To compare centers, first identify matched
groups if such a matching is sensible. A medoid has an observation
identity; a center can be mapped back to an original trait profile only
with the corresponding preprocessing inverse and with an account of
omitted components. Do not claim that an inverse-transformed centroid is
a sampled genotype.

\
`d`` ``<-`` ``read_r08``(``"G09"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``, scale``=``TRUE``,ncomp``=``2``)`\
`for``(``k`` ``in`` ``2``:``6``)`` ``{`\
`  ``a`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f``, k``=``k``,method``=``"kmeans"``,seed``=``17``,nstart``=``30``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``$``metrics``)`\
`  ``if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"cluster"``,quietly``=``TRUE``)``)`` ``{`\
`    ``b`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f``,k``=``k``,method``=``"pam"``,seed``=``17``)`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``b``)``$``metrics``)`\
`  ``}`\
`  ``if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(``mclust``::`[`adjustedRandIndex`](https://mclust-org.github.io/mclust/reference/adjustedRandIndex.html)`(``d``$``truth``,``a``$``cluster``)``)`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"cluster"``,quietly``=``TRUE``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f``,k``=``3``,method``=``"clara"``,samples``=``10``,sampsize``=``50``,seed``=``17``)``)`

The independent engine uses different numerical update rules from R;
equality of all final partitions is not required. Test deterministically
that repeated calls with the same R seed and configuration return the
same co-membership on the same version, and compare the result against a
direct call to the corresponding engine. A useful report includes both
the objective and the observed variation across starts rather than
presenting the best run as a proof of optimality.

#### Independent numerical reference

| method     | k   | grouped | coverage | silhouette | wss   | ari_truth |
|------------|-----|---------|----------|------------|-------|-----------|
| kmeans k=2 | 2   | 120     | 1        | 0.3722     | 162.8 | 0.3165    |
| medoid k=2 | 2   | 120     | 1        | 0.3694     | 163.6 | 0.2867    |
| kmeans k=3 | 3   | 120     | 1        | 0.4382     | 90.99 | 0.5788    |
| medoid k=3 | 3   | 120     | 1        | 0.4379     | 91.06 | 0.5985    |
| kmeans k=4 | 4   | 120     | 1        | 0.4007     | 69.94 | 0.4298    |
| medoid k=4 | 4   | 120     | 1        | 0.4051     | 70.83 | 0.4316    |
| kmeans k=5 | 5   | 120     | 1        | 0.3716     | 57.73 | 0.4085    |
| medoid k=5 | 5   | 120     | 1        | 0.3892     | 58.35 | 0.3775    |
| kmeans k=6 | 6   | 120     | 1        | 0.3725     | 48.71 | 0.3266    |
| medoid k=6 | 6   | 120     | 1        | 0.3704     | 48.72 | 0.3303    |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-28.1. Partition candidate curves.](figuresR08/v28_01.svg)

Figure R08-28.1. Partition candidate curves.

*Figure R08-28.1. Medoid partitions evaluated with common Euclidean
criteria, not their own objective. Independent Python reference on
synthetic teaching data.*

![Figure R08-28.2. Centroid and medoid
partitions.](figuresR08/v28_02.svg)

Figure R08-28.2. Centroid and medoid partitions.

*Figure R08-28.2. Same geometry, three groups; independent algorithms.
Independent Python reference on synthetic teaching data.*

### Case B. Density noise and the injected observation in G10

Keep all 80 rows of G10. Fit the two-axis PCA once and vary epsilon
across the fixed grid in the accompanying table, with `minPts=5`. At the
smallest radius tested no observations are grouped. At radius 0.30,
three groups are detected but only 21 rows are grouped; the conditional
silhouette is around 0.546. At radius 0.60, 66 rows are grouped in two
groups with a lower conditional silhouette. At radius 0.90 the groups
connect into a single cluster with 76 grouped observations, so the
conditional silhouette is undefined. These are independent Python
results, not package output. They are not evidence for a unique optimum;
the preferred operating point depends on whether unassigned profiles are
acceptable and what density structure is scientifically plausible.

The score panels show how the same data look under two neighborhood
choices. An analyst concerned with anomalous samples may prefer to leave
sparse profiles unassigned; an analyst required to classify every soil
profile might prefer a different method or an explicitly documented
reject option. Do not select the radius by maximizing conditional
silhouette and then report a full-sample classification. The denominator
changes with radius, and a candidate can improve the metric by rejecting
difficult observations. In a real survey, map the unassigned sample
identifiers back to their sampling locations only if spatial metadata
are available. The G10 fixture has no spatial coordinates or real
geographic interpretation.

\
`d`` ``<-`` ``read_r08``(``"G10"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``, scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`` ``{`\
` ``for``(``e`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``.15``,``.3``,``.45``,``.6``,``.9``,``1.2``,``1.8``,``2.4``)``)`` ``{`\
`   ``a`` ``<-`` `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``f``,method``=``"dbscan"``,eps``=``e``,minPts``=``5``)`\
`   `[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``a``$``cluster``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``$``metrics``)`\
`   `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``a``$``cluster``>=``0``)``,`[`sum`](https://rdrr.io/r/base/sum.html)`(``a``$``cluster``==``0``)``+`[`sum`](https://rdrr.io/r/base/sum.html)`(``a``$``cluster``>``0``)``==`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``f``$``scores``)``)`\
` ``}`\
` ``h`` ``<-`` `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``f``,method``=``"hdbscan"``,minPts``=``5``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``h``)``$``metrics``)`\
`}`

HDBSCAN is included as an R recipe, but the independent numeric table
has no HDBSCAN output. Its results require the local `dbscan` engine. Do
not substitute a DBSCAN result under the HDBSCAN name. Compare the two
methods by coverage, number of groups and actual membership on common
eligible rows. When a result has all noise, preserve it as a valid
descriptive outcome rather than an exception merely because a group plot
is empty.

#### Independent numerical reference

| method          | k   | grouped | coverage | silhouette |
|-----------------|-----|---------|----------|------------|
| DBSCAN eps=0.15 | 0   | 0       | 0        | NA         |
| DBSCAN eps=0.3  | 3   | 21      | 0.2625   | 0.546      |
| DBSCAN eps=0.45 | 2   | 47      | 0.5875   | 0.3622     |
| DBSCAN eps=0.6  | 2   | 66      | 0.825    | 0.3987     |
| DBSCAN eps=0.9  | 1   | 76      | 0.95     | NA         |
| DBSCAN eps=1.2  | 1   | 79      | 0.9875   | NA         |
| DBSCAN eps=1.8  | 1   | 79      | 0.9875   | NA         |
| DBSCAN eps=2.4  | 1   | 79      | 0.9875   | NA         |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-28.3. Density sensitivity.](figuresR08/v28_03.svg)

Figure R08-28.3. Density sensitivity.

*Figure R08-28.3. Noise excluded from silhouette; undefined metrics
shown as gaps. Independent Python reference on synthetic teaching data.*

![Figure R08-28.4. Noise and neighborhoods.](figuresR08/v28_04.svg)

Figure R08-28.4. Noise and neighborhoods.

*Figure R08-28.4. G10: same minPts=5, different radii. Independent
Python reference on synthetic teaching data.*

### Case C. High-dimensional sensitivity in G12

G12 has 32 observations and 80 active variables, simulated from a small
latent structure with noise. The centered matrix has rank at most 31,
irrespective of the number of original columns. A standard correlation
PCA can have up to that many nonzero components. The reference fits
k-means at three groups using q equal to 2, 4, 8, 16 and 30. Because
each successive analysis includes more coordinates from the same fitted
basis, squared pair distances cannot decrease. The median distance
increases substantially from two to four axes, then changes only
slightly as more low-variance directions are added. The silhouette
declines from its two-axis value, showing that the notion of compactness
changes as the geometry changes.

This result is not a license to choose two axes whenever their
silhouette is larger. A biological contrast could be carried by the
third axis, and the fixture has no known cluster truth against which
this particular selection can be validated. The dimensionality choice
should consider independent retention criteria, stability,
interpretability and the intended loss function. The R workflow stores
the fitted scores and selects explicit `dims`; compare the number of
active components to numerical rank before choosing a range. With only
32 rows, a density neighborhood parameter also needs careful
interpretation, because even several neighbors represent a large
fraction of the sample.

\
`d`` ``<-`` ``read_r08``(``"G12"``)``; ``x`` ``<-`` ``response_r08``(``d``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``,scale``=``TRUE``,ncomp``=``30``)`\
`for``(``q`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``,``4``,``8``,``16``,``30``)``)`` ``{`\
` ``a`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f``,k``=``3``,dims``=`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``q``)``,seed``=``17``,nstart``=``30``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``$``metrics``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`median`](https://rdrr.io/r/stats/median.html)`(``stats``::`[`dist`](https://rdrr.io/r/stats/dist.html)`(``f``$``scores``[``,`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``q``)``,drop``=``FALSE``]``)``)``)`\
`}`

A further extension is to hold q fixed while changing the active
variables, using the same intended scientific contrast. For predictive
use, fit scaling and PCA on training observations and project new rows
without recomputing the geometry. These clustering wrappers do not
supply a validated out-of-sample classifier for each method. A
nearest-center rule for k-means may be defined separately, but density
and hierarchical clustering require a clearly stated prediction rule or
reject mechanism. Reassessing the model on the same data is not an
external predictive validation.

#### Independent numerical reference

| method | k   | grouped | coverage | silhouette | wss   | median_distance |
|--------|-----|---------|----------|------------|-------|-----------------|
| q=2    | 3   | 32      | 1        | 0.3403     | 746.4 | 8.959           |
| q=4    | 3   | 32      | 1        | 0.2599     | 1351  | 11.28           |
| q=8    | 3   | 32      | 1        | 0.2596     | 1352  | 11.28           |
| q=16   | 3   | 32      | 1        | 0.2593     | 1353  | 11.29           |
| q=30   | 3   | 32      | 1        | 0.2591     | 1354  | 11.29           |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-28.5. High-dimensional sensitivity.](figuresR08/v28_05.svg)

Figure R08-28.5. High-dimensional sensitivity.

*Figure R08-28.5. 32 observations, 80 variables; q varies within
centered rank bound. Independent Python reference on synthetic teaching
data.*

### Solved exercises

**Exercise 1. Centroid and medoid.** For observations 0, 1, 2, 12, find
the best one-center squared-loss solution and an absolute-distance
medoid. Explain how the extreme changes each.

**Solution.** The arithmetic mean is $`15/4=3.75`$. Its squared loss is
$`14.0625+7.5625+3.0625+68.0625=92.75`$. The sums of absolute distances
at observed representatives 0, 1, 2 and 12 are 15, 13, 13 and 33. Either
1 or 2 is a medoid under a tied absolute-distance objective. Neither
equals the mean. Removing 12 changes the mean to 1 and the unique
absolute-distance medoid to 1, but removal is not justified by the
calculation itself. The example demonstrates sensitivity to loss, not a
universal superiority of medoids.

**Exercise 2. Neighborhood counting.** In one dimension let positions be
0, 0.1, 0.2, 0.5 and 2.0, with epsilon 0.21 and minPts 3 including self.
Identify cores, borders and noise.

**Solution.** The first three points all have each other within 0.21, so
each has three neighbors including itself and is a core. The point 0.5
is 0.3 away from its nearest core, so it is not a border point under
this radius. The point 2.0 is also isolated. There is one detected group
and two noise points. Coverage is 3/5 or 0.6. Silhouette is undefined
because there is only one positive group, not because its quality is
zero. A code that treated the two isolated points as a second group
would produce a meaningless separation diagnostic.

**Exercise 3. Coverage trade-off.** Candidate A assigns 20 of 100 rows
and has conditional silhouette 0.80. Candidate B assigns 90 rows and has
conditional silhouette 0.45. Can A be declared better?

**Solution.** A evaluates 20 percent of the sample, while B evaluates 90
percent. The two silhouettes summarize different sets of rows. A may
identify particularly dense cores but rejects 80 rows; B may accommodate
more realistic boundary profiles. A comparison requires a decision
criterion for rejection and possibly a matched-row diagnostic. If the
scientific goal is screening rather than full classification, a reject
option can be valuable, but it is necessary to report the rejected rows
and investigate their relevance. A higher conditional silhouette alone
does not establish superiority.

**Exercise 4. Score rescaling.** Multiply all score coordinates by
three. What happens to k-means WSS, the optimal labels, and a DBSCAN
radius that reproduces the same neighborhoods?

**Solution.** Each squared distance is multiplied by nine, so every
candidate partition has nine times its former WSS. Its global minimizers
are unchanged, apart from algorithmic ties or numerical effects. DBSCAN
needs radius three times the original, while minPts is unchanged. The
scaled neighborhood graph is identical in exact arithmetic. Multiplying
each coordinate by a different factor does not permit this simple
adjustment; it changes direction-specific distances. This is why
numerical radius values should be interpreted in the reported score
geometry, not transferred blindly across analyses.

**Exercise 5. CLARA and rare profiles.** Suppose 5 of 1,000 rows form a
small distinctive group. A simple random subsample of 50 without
replacement is drawn. Write the probability that it contains no rare row
and explain its practical implication.

**Solution.** The probability is $`\binom{995}{50}/\binom{1000}{50}`$,
approximately 0.77. A single sample can therefore omit the rare group
quite often. Several independent subsamples lower the chance of missing
it every time, but do not guarantee that a medoid is ultimately assigned
to it. The full objective might favor representing the much larger
group. Record sample settings and inspect rare profiles separately; a
computational approximation may be unsuitable if preservation of rare
types is central to the question.

### A transparent decision protocol

Choose an algorithm by its intended role: means for a squared-distance
summary, medoids for representatives, density for connected regions and
explicit unassigned rows. Declare the geometry, determine the units and
decide how to handle multiple readings or missing cells. Then set a
manageable candidate grid with an explicit reason for each range.
Evaluate all candidates, including failures and undefined metrics.
Compare fixed-k partitions by agreement and group summaries; compare
density candidates using both coverage and conditional quality. Do not
use a global ranking that treats all metrics as interchangeable. Report
seed and initialization settings, and describe any optional backend
failures. Finally, assess resampling stability under an appropriate
design, not just whether the fitted algorithm converged.

### Advanced laboratory: choose a partition method under explicit constraints

#### A finite medoid search as a reference calculation

For a small sample it is possible to enumerate every set of candidate
medoids and verify the best objective directly. This gives a stronger
teaching check than merely comparing two approximate algorithms. Use a
one-dimensional or two-dimensional collection of profiles whose distinct
coordinates can be inspected manually. A medoid objective with Euclidean
distances uses ordinary rather than squared distances; a k-means
objective uses squared distances to arithmetic centers. The exact
minimum for one need not be the minimum for the other, even if both
procedures return the same number of groups. The following R recipe
calculates a finite medoid search independently from the package
wrapper. It records the best candidate sets and does not assume a unique
solution when the objective is tied.

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``0``)``,B``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``)``,C``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``)``,D``=`[`c`](https://rdrr.io/r/base/c.html)`(``5``,``5``)``,E``=`[`c`](https://rdrr.io/r/base/c.html)`(``5``,``6``)``,F``=`[`c`](https://rdrr.io/r/base/c.html)`(``9``,``2``)``)`\
`d`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``x``)``)``; ``pairs`` ``<-`` `[`combn`](https://rdrr.io/r/utils/combn.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``,``2``)`\
`loss`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``pairs``,``2``,``function``(``j``)`[`sum`](https://rdrr.io/r/base/sum.html)`(`[`apply`](https://rdrr.io/r/base/apply.html)`(``d``[``,``j``,drop``=``FALSE``]``,``1``,``min``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``pairs``[``,`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``loss``-`[`min`](https://rdrr.io/r/base/Extremes.html)`(``loss``)``)``<``1e-10``,drop``=``FALSE``]``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`min`](https://rdrr.io/r/base/Extremes.html)`(``loss``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"cluster"``,quietly``=``TRUE``)``)`` ``{`\
` ``a`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``x``,k``=``2``,method``=``"pam"``,seed``=``7``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``membership``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``engine``)`\
`}`

The finite search is small only because the example has six rows and two
representatives. For n=1000 and k=5 the number of candidate subsets is
enormous, making exhaustive search impractical. The package
appropriately delegates large problems to dedicated engines. This finite
search is a reference for understanding the objective and testing small
configurations, not a replacement for efficient algorithms. If a direct
engine does not attain the finite optimum, check the search options and
initialization before calling the wrapper incorrect. If it does attain
the optimum, that does not establish global optimality for every other
dataset. For ties, compare the objective, not a single medoid identity
asserted as the only valid result.

A real germplasm application may require the representative to be a
genotype with sufficient seed for a subsequent experiment. This is an
additional constraint outside the current medoid objective. Do not
remove unavailable genotypes from the analysis without recording the
target population change. One approach is to retain all profiles when
fitting groups, then choose a feasible representative within each group
according to a documented criterion. Another is to specify a restricted
optimization problem from the start. These decisions affect
interpretation: the selected accession may no longer be the mathematical
medoid. In a publication, state whether a representative was chosen by
clustering geometry or by a practical eligibility rule.

#### Initialization sensitivity and the difference between a reproducible run and a stable solution

A deterministic seed makes one computational result reproducible under
the same engine and environment. It does not imply that other seeds
yield equivalent partitions. In a difficult sample, a set of
single-start runs may return several local optima with different
memberships. Recording the objective of each run provides an empirical
view of that optimization variability. Multiple-start k-means chooses
the best available run, while a separate sensitivity analysis compares
solutions across seeds. The latter is not a bootstrap, because the
observations have not been resampled. Keep optimization variability
separate from sampling variability in the report.

\
`d`` ``<-`` ``read_r08``(``"G11"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`sol`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``15``,``function``(``s``)`[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f``,k``=``3``,seed``=``s``,nstart``=``1``)``,error``=``identity``)``)`\
`ok`` ``<-`` ``!`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``sol``,``inherits``,`[`logical`](https://rdrr.io/r/base/logical.html)`(``1``)``,``"error"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`which`](https://rdrr.io/r/base/which.html)`(``!``ok``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``sol``[``ok``]``,``function``(``a``)`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``$``metrics``$``wss``,`[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)``)``)`\
`if``(`[`sum`](https://rdrr.io/r/base/sum.html)`(``ok``)``>``1`` ``&&`` `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` ``{`\
` ``a`` ``<-`` ``sol``[``ok``]``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`sapply`](https://rdrr.io/r/base/lapply.html)`(``a``,``function``(``b``)``mclust``::`[`adjustedRandIndex`](https://mclust-org.github.io/mclust/reference/adjustedRandIndex.html)`(``a``[[``1``]``]``$``cluster``,``b``$``cluster``)``)``)`\
`}`

A low within-group sum of squares may have only a negligible improvement
relative to another run but assign different boundary observations. Both
the objective and membership changes are relevant. If a run is flagged
by the engine for nonconvergence, it should be recorded as failed, not
quietly omitted from a denominator. A large number of starts can
increase computation but does not automatically correct poor
preprocessing or an inappropriate number of groups. In the teaching
environment, use modest sample sizes and a fixed configuration first;
increase the number of starts in a separate benchmark. For a large real
dataset, record wall time and memory under a controlled machine
configuration, rather than comparing time measured in a different
execution environment. The Python reference figures in this chapter do
not supply R timing measurements.

#### Density radius as a scientific measurement scale

An epsilon neighborhood is a statement about proximity in the chosen
coordinate units. It is not a universal number for the package. When
using standardized original variables, a distance of one may be
interpreted in relation to a standard-deviation scale, but its meaning
also depends on the number of active variables and their correlations.
When using PCA scores, variance is concentrated in the leading
directions; epsilon refers to the retained score geometry. A diagnostic
plot of the distance to a specified nearest neighbor can guide a
candidate range. It is not a formal estimator that guarantees a correct
density threshold. The reference neighborhood parameter should match the
self-inclusion convention of minPts. In a full distance matrix, sorting
each row includes a zero distance to the row itself, so the minPts-th
entry gives the radius needed to contain minPts rows, assuming the usual
counting convention.

\
`d`` ``<-`` ``read_r08``(``"G10"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`D`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``f``$``scores``)``)``; ``kth`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``D``,``1``,``function``(``v``)`[`sort`](https://rdrr.io/r/base/sort.html)`(``v``)``[``5L``]``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(`[`sort`](https://rdrr.io/r/base/sort.html)`(``kth``)``,type``=``"l"``,xlab``=``"Ordered observation"``,ylab``=``"Radius for five rows including self"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``kth``,`[`c`](https://rdrr.io/r/base/c.html)`(``.1``,``.25``,``.5``,``.75``,``.9``)``)``)`

A change in epsilon may cause two groups to connect through one
additional core edge, so the number of groups need not vary smoothly. At
very small radii the data may be entirely noise, while large radii can
yield a single connected component. A reader should be able to see these
endpoints in the candidate grid. If a paper reports only the radius that
produced a desired number of groups, it hides the sensitivity of the
conclusion. If a minimum required coverage is scientifically mandated,
predeclare that constraint, then compare only candidates meeting it. The
resulting selection is conditional on the constraint, not a general
estimate of the number of underlying populations.

For HDBSCAN, the mutual reachability concept provides a hierarchy over
local density. Different regions of a trait space may have different
sampling intensities. This makes a fixed radius challenging when sparse
but biologically meaningful groups coexist with dense common groups.
HDBSCAN can be a useful sensitivity analysis in this setting, but a rare
group can still be classified as noise if it does not meet the size and
density criteria. The package records positive labels and noise
fraction; its internal optional engine outputs may contain further
membership-strength quantities. These quantities are conditional on the
fitted hierarchy and should not be reported as posterior probabilities
of a class. Compare the reported labels and inspect the unassigned rows
rather than inferring a universal advantage from the method’s name. No
HDBSCAN engine was executed in the independent Python reference of this
tutorial.

#### Large p, small n and dimensionality diagnostics

When the number of variables exceeds the number of rows, the covariance
matrix of centered data is singular. Ordinary SVD can still provide the
nonzero score directions. Retaining every nominal component would
include zero or near-zero spectral directions, which do not add
meaningful distance in the fitted sample. For the G12 fixture, 32 rows
imply a maximum centered rank of 31. A fitted q=30 solution is therefore
within the structural rank bound, but the final directions can be
numerically very small. Clustering at q=2 and q=30 compares different
geometric representations. The median distance curve in the reference
shows the contribution of additional directions to pairwise distances. A
small increase after q=4 suggests that the remaining dimensions add
little distance on average for this fixture, not necessarily for every
pair.

When comparing several q values, use one full fitted basis or a
consistently refitted basis with the same preprocessing. The nesting of
pairwise distances holds for a single ordered orthonormal basis. If the
PCA is randomized, sparse or independently refitted with different
settings, the spaces may not be exactly nested. Check rank and
projection accuracy. Do not automatically whiten the scores because
whitening gives equal variance to directions, potentially magnifying
noise in small eigenvalue directions. When rare biological signals might
reside in low-variance directions, use domain knowledge and an
independently motivated dimension analysis to examine them, not a
silhouette maximum alone. If the chosen axes are optimized using
generating labels, those labels can no longer serve as independent
external validation for that selection.

A useful diagnostic is the coefficient of variation of pairwise
distances, which describes relative dispersion of the distances rather
than cluster separation. In some high-dimensional settings distances
become increasingly similar; the observed curve depends on correlation
and signal structure. The reference table shows that relative distance
dispersion decreases when going from two to four axes in G12, then
changes little as additional directions are retained. This does not
establish a high-dimensional asymptotic theorem from a sample of 32
observations. The example encourages reporting the actual geometry
rather than assuming that all high-dimensional matrices exhibit the same
behavior. If density clustering is planned, examine neighborhood
distances for each q rather than transferring epsilon unchanged.

#### Decision worksheet for an actual experiment

Suppose an experiment evaluates drought responses for 18 varieties
across three environments and four blocks per environment. A researcher
intends to propose five groups for selecting entries for a follow-up
trial. Decide whether the relevant object is a variety, a
variety-by-environment profile, or a plot. A variety-level target may
require adjusted means and explicit treatment of environment effects and
interactions. If the scientific question is response consistency across
environments, averaging over environment can hide the contrasts of
interest. A matrix of separate environment-specific summaries could
represent that target, but its variables and weighting scheme must be
described. Plot-level clustering may instead reveal environmental
heterogeneity and should not be described as a variety classification
without a mapping rule.

If the practical decision requires selecting five actual
representatives, a five-medoid solution is more directly aligned than a
density analysis that returns an arbitrary number of groups and
unassigned observations. K-means can still summarize the main directions
but its centroids are not actual entries. A density analysis can
complement the selection by identifying unusual profiles that should not
be overlooked. If a rare response is essential for breeding objectives,
a fixed-k objective dominated by common responses may fail to allocate a
representative to the rare set. Inspect the original agronomic
measurements before deciding which entries should proceed. The selected
traits, thresholds and group counts are part of a decision process, not
a proof of an optimal breeding strategy.

Plan a reproducible report with two sections. The first describes the
geometry and candidate constraints, including why the chosen unit
represents the biological target. The second describes the candidate
outputs, warnings, coverage and interpretation limits. Include any
alternative analyses that were planned before inspecting the results. Do
not erase a low-coverage density fit, a failed PAM budget check or a
poor local optimum from the record. These outcomes are part of the
computational evidence. A subsequent validation trial should be planned
independently of the exploratory grouping, using appropriate
experimental replication and predefined agronomic outcomes. The
clustering package is a tool for multivariate description; it does not
replace the trial design or its inferential analysis.

### Numerical interpretation workshop: competing objectives and rejection decisions

The G09 reference table records a WSS of approximately 163 for k-means
at two groups and 91 at three groups. At six groups it is below 49. If
one selected k only by the smallest WSS, the largest tested k would be
preferred. The silhouette and the external ARI instead have their
largest k-means values at three among the tested candidates. This
provides a concrete example of why a monotone objective must be balanced
by a complexity or separation criterion. The existence of a generating
label permits an external evaluation here; it is not available for most
field applications. It would also be inappropriate to use the generating
labels to choose the retained axes or k and then call the resulting ARI
an unbiased performance estimate. A later benchmark should separate
selection and evaluation scenarios.

The medoid-swap solution at three groups has nearly the same silhouette
as k-means but a slightly different ARI. These partitions need not be
identical, even when their Euclidean WSS values are close. WSS is
computed for the medoid partition around group means, so the near
equality does not establish equivalence of their optimization
objectives. For a selection program, inspect the selected medoid
identities. An arithmetic centroid could suggest a useful target profile
but may not be an available genotype. The different decisions are
meaningful even if the common validation metrics look similar. The
independent medoid algorithm performs a greedy build and deterministic
best swaps; its results are not a benchmark of the runtime or exact
internal procedure of
[`cluster::pam`](https://rdrr.io/pkg/cluster/man/pam.html).

The G10 radius grid includes an all-noise result at 0.15. Treat it as a
legitimate returned partition if the engine successfully ran; it simply
contains no detected positive groups. At 0.30, the detected groups cover
just over a quarter of the observations. At 0.45 the coverage increases
to about 59 percent and the number of groups decreases from three to
two. These changes illustrate the connectivity mechanism: expanding
neighborhoods can admit previously unassigned observations and connect
clusters. The number of groups is not constrained to increase or
decrease monotonically over the entire range because new core groups can
appear before merging. The reference grid is therefore useful as a
sensitivity analysis rather than as a search for a prescribed k.

Suppose a decision rule requires at least two groups and at least 80
percent coverage. Of the displayed G10 radii, 0.60 satisfies those
particular constraints, while 0.90 and higher have only one group. The
choice of constraints is illustrative; they are not recommendations for
a real soil survey or a universal package default. A different
investigation that prioritizes identification of sparse anomalous
profiles might allow lower coverage. If a team cannot agree on the
purpose of rejection, presenting several candidates with their coverage
and actual labels is more transparent than selecting the largest
conditional silhouette. This also avoids a situation where an algorithm
appears better by declining to classify difficult cases.

The G12 sensitivity results provide another warning about transferring
parameters. The median Euclidean distance grows from about 8.96 with two
score directions to 11.28 with four. Subsequent directions add
relatively little to the median distance for this particular
latent-structure fixture. The relative dispersion of the distances also
declines. A neighborhood radius calibrated in the two-dimensional plane
could be too small in the expanded geometry, even if the original
observations have not changed. A useful next analysis would inspect the
distributions of nearest-neighbor distances for each retained dimension
and choose candidate radii in those coordinate units. It would be
invalid to carry over the G10 radius grid without checking this scale.
G12 has no known cluster labels, and the decline in silhouette does not
prove that four or more directions are irrelevant. The purpose of the
figure is to make the geometric consequences of dimensionality visible,
allowing the scientific question to guide the choice rather than the
apparent separation alone.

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

Ester, M., Kriegel, H.-P., Sander, J., & Xu, X. (1996). A density-based
algorithm for discovering clusters in large spatial databases with
noise. *KDD-96*, 226–231.

Campello, R. J. G. B., Moulavi, D., & Sander, J. (2013). Density-based
clustering based on hierarchical density estimates. *Advances in
Knowledge Discovery and Data Mining*, 160–172.
[DOI](https://doi.org/10.1007/978-3-642-37456-2_14).

Rousseeuw, P. J. (1987). Silhouettes: a graphical aid to the
interpretation and validation of cluster analysis. *Journal of
Computational and Applied Mathematics*, 20, 53–65.
[DOI](https://doi.org/10.1016/0377-0427(87)90125-7).
