# Bootstrap clustering stability and coassociation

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

![Bootstrap clustering and coassociation: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_31.svg)

Bootstrap clustering and coassociation: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A fixed-geometry bootstrap asks how clustering changes when rows are
resampled in a given score space. Reestimating PCA and clustering asks
how the entire pipeline changes. These estimands differ. For a pair of
original observations, the coassociation denominator is the number of
attempts in which both are present and grouped, not the number of times
they share a label.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on bootstrap clustering stability and
coassociation; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### 9. Step 5: Assess bootstrap stability

[`pca_cluster_stability()`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)
resamples fixed input rows, without refitting PCA. For experimental data
use
[`pca_boot_cluster()`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)
after a design-aware PCA bootstrap. The revised consensus denominator
counts jointly grouped rows, not coassignments. Missing or conflicting
labels are unavailable; noise is excluded from grouped-pair
denominators.

\
`st`` ``<-`` `[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``iris``[``, ``1``:``4``]``, method ``=`` ``"kmeans"``, k ``=`` ``3``, nboot ``=`` ``19``, seed ``=`` ``1``)`\
`st`\
`st``$``jaccard_summary`

Report pair counts, coverage and failure rates alongside agreement.
Membership stability is the pooled coassociation with other members of
the reference group, conditional on joint grouping; singleton reference
groups have no estimate. No universal numerical cutoffs are assumed. The
historical `cophenetic_correlation` field measures correlation of
original Euclidean distances with supported consensus dissimilarities,
not the cophenetic correlation of a tree.

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, ncomp``=``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,nboot``=``5``,seed``=``1``)`\
`r`` ``<-`` `[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``,``"hclust"``,k``=``3``,seed``=``2``)`\
`r``$``agreement`

For mean profiles, repeat the same design-aware procedure for each
fitted level. Compare summaries descriptively, not individual entries of
consensus matrices with different observation identities. R execution
and calibration remain pending.

------------------------------------------------------------------------

### A small verification: Coassociation denominator

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`p`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``)``,B``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``2``)``)`\
`a`` ``<-`` `[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``p``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``consensus_matrix``[``1``,``2``]``-``2``/``3``)``<``1e-12``)`

### Applied agronomy exercise

For three attempts, let two observations be grouped together twice and
separately once; their coassociation is 2/3. Remove one observation in
the third attempt and the denominator becomes two. Replace an assignment
by noise and inspect the grouped support. Compare the resulting
consensus tree only when all off-diagonal pairs have support.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Duplicate copies that disagree must not be assigned an arbitrary last
label. Unavailable pairs stay missing, not zero. Jaccard, ARI and
variation of information have different denominators and
interpretations. Consensus describes stability under the specified
resampling scheme, not proof of real clusters.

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

#### `pca_boot_cluster()`

Cluster stability after design-aware PCA refitting.

\
[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``boot``, method ``=`` ``"kmeans"``, k ``=`` ``NULL``, dims ``=`` ``NULL``,`\
`  space ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"preprocessed"``)``, seed ``=`` ``NULL``, min_pair_count ``=`` ``1L``,`\
`  max_consensus_bytes ``=`` ``512`` ``*`` ``1024``^``2``, ``...``, control ``=`` ``NULL``)`

- **boot:** A pca_design_bootstrap from pca_boot_design.

- **method:** Clustering method accepted by pca_cluster.

- **k:** Fixed number of groups; omit for density or height cuts.

- **dims:** Selected spectral-order score indices.

- **space:** Scores or preprocessed variables (requires keep_fits=TRUE).

- **seed:** Optional local RNG seed for clustering starts.

- **min_pair_count:** Minimum jointly grouped attempts for consensus.

- **max_consensus_bytes:** Approximate workspace budget.

- **…:** Named clustering options, fixed across attempts.

- **control:** Optional execution settings from pca_boot_control; use a
  named argument after ….

**Returns:** A pca_cluster_stability with conditional consensus and
per-attempt ledger.

Sequential execution is the default. Use an explicit execution control
for local PSOCK workers, batch sizing, and approximate task-result
storage limits. See pca_boot_control. Uses raw spectral-order scores,
not matched axes, and recalculated PCA geometry. Non-Euclidean metrics
or axis-dependent covariance models may be sensitive to rotations. For
repeated copies with conflicting labels, membership is unknown. Failed
PCA or clustering draws are not retried. Presence counts refer to
successful clustering attempts. Jaccard and ARI/VI are descriptive; no
out-of-bag prediction or prediction strength is computed.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,ncomp``=``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,nboot``=``5``,seed``=``1``)`\
[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``,``"kmeans"``,k``=``3``,seed``=``2``)``$``jaccard_summary`\
[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``,``"hclust"``,k``=``3``,linkage``=``"average"``)``$``agreement`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`\
`  `[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``,``"dbscan"``,eps``=``.5``,minPts``=``4``)``$``ledger`

#### `pca_cluster_consensus()`

Pairwise consensus from bootstrap hard partitions.

\
[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``partitions``, reference ``=`` ``NULL``, present ``=`` ``NULL``,`\
`  min_pair_count ``=`` ``1L``, max_consensus_bytes ``=`` ``512`` ``*`` ``1024``^``2``)`

- **partitions:** Numeric matrix of nonnegative integer labels (rows are
  original IDs, columns attempts). Zero is noise; NA is unavailable.

- **reference:** Optional vector of original nonnegative integer labels
  in row order.

- **present:** Optional logical matrix recording sampling presence,
  including conflicts.

- **min_pair_count:** Minimum jointly grouped attempts for a reported
  consensus entry.

- **max_consensus_bytes:** Approximate workspace budget, not a process
  memory guarantee.

**Returns:** Consensus, pair denominators, coverage, agreement, group
Jaccard and optional average-linkage tree.

Coassociation is conditional on both observations being grouped in the
same attempt. Never jointly grouped pairs remain NA. Jaccard includes
noise as nonmembership on available rows; ARI and VI (natural
logarithms) condition on jointly grouped rows. No label matching is
needed for coassociation. The tree is returned only with complete
supported off-diagonal dissimilarities. These are descriptive
diagnostics, not confidence probabilities.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`p`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``2``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``NA``,``2``)``)``; `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``p``)`` ``<-`` ``letters``[``1``:``3``]`\
[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``p``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``)``)``$``consensus_matrix`\
[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``,``2``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``NA``)``)``)``$``grouped_counts`\
[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``NA``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``NA``,``1``)``)``)``$``tree`

#### `pca_cluster_stability()`

Conditional clustering stability on fixed input geometry.

\
[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``x``, method ``=`` ``"kmeans"``, k ``=`` ``NULL``, dims ``=`` ``NULL``,`\
`  nboot ``=`` ``999``, seed ``=`` ``NULL``, ``...``, control ``=`` ``NULL``)`

- **x:** A nonexperimental PCA fit or numeric matrix.

- **method:** Clustering method.

- **k:** Fixed number of groups; omit for density or height cuts.

- **dims:** Selected dimensions.

- **nboot:** Number of iid row bootstrap attempts.

- **seed:** Optional local RNG seed.

- **…:** Named engine options, plus space, min_pair_count and
  max_consensus_bytes.

- **control:** Optional execution settings from pca_boot_control; use a
  named argument after ….

**Returns:** A pca_cluster_stability object. Experimental fits require
pca_boot_cluster.

Sequential execution is the default. Use an explicit execution control
for local PSOCK workers, batch sizing, and approximate task-result
storage limits. See pca_boot_control. Resamples rows of fixed geometry,
not the original PCA pipeline. The historical cophenetic_correlation
field is a correlation of original Euclidean distances and supported
consensus dissimilarities, not a tree cophenetic coefficient. Undefined
pairs and singleton peer stability are NA. Use pca_boot_cluster for
design-aware refits.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``iris``[``,``1``:``4``]``,k``=``3``,nboot``=``5``,seed``=``1``)`\
[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``iris``[``,``1``:``4``]``,method``=``"hclust"``,k``=``2``,nboot``=``5``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`\
`  `[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``iris``[``,``1``:``4``]``,method``=``"dbscan"``,eps``=``.5``,nboot``=``5``)`

## Expanded scientific tutorial (R08)

> **Reproducibility.** The new numerical illustrations are independent
> Python references from synthetic teaching data, not executed pcaLab
> results. Run R recipes locally.

Methodological reading: Hennig (2007), Hubert and Arabie (1985) and
Meilă (2007).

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

### Resampling stability depends on what is refitted

Stability asks whether a specified analysis procedure produces similar
groups when the data are perturbed in a way that reflects an intended
sampling process. It does not ask whether the groups are true
populations. Even a rigid procedure that partitions a continuous
gradient can return stable groups. Conversely, two biologically
meaningful groups may be difficult to recover in a small noisy sample.
The distinction is central to agronomy, where treatments and blocks are
known design factors, while clusters are exploratory summaries of
multivariate profiles. A stable cluster of estimated treatment means is
not a test of equality of treatment effects or a substitute for the
experimental model.

A PCA-based clustering pipeline has multiple sources of variability. The
original rows may change, their sample means and scales may change,
eigenvectors and retained spectral subspaces may change, and the
clustering algorithm may have random starts or other sensitivity. The
package supplies two different workflows. `pca_cluster_stability`
resamples the rows of a fixed geometry, holding an existing PCA’s
preprocessing and components fixed. This is a conditional analysis of
the clustering step. `pca_boot_cluster` consumes the results of
`pca_boot_design`, which rebuilds the PCA in each valid resample. For
experimental fits, the latter is the appropriate starting interface
because the resampling plan can preserve experimental units. These
workflows must be named explicitly in reports; a single phrase such as
“bootstrap PCA clustering” is insufficient to distinguish them.

In the fixed-geometry analysis, a row sampled twice has exactly the same
stored coordinates both times. The clustering is fitted to the sampled
rows, including repeated copies; it is not fitted to the unique rows
with equal weights. In the refitting analysis, both copies of an
observation also enter the new centering and scaling, and the estimated
covariance and eigenvectors can change. The components used for
clustering are the specified spectral-order directions from each
resampled fit. Matching signs is unnecessary for Euclidean pair
distances; an orthogonal rotation of the entire retained subspace leaves
those distances unchanged. However, the retained subspace can move, and
distances on selected axes can change. Manhattan distances and
constrained orientation-dependent mixture models are sensitive even to
some rotations inside a subspace. These effects must be distinguished
from label permutation of the resulting clusters.

#### Sampling units and design-aware profiles

In a completely randomized trial with independent plots, a row bootstrap
may be defensible for a specific population target. In a randomized
complete block design, a block can represent a sampling unit if the
blocks are treated as exchangeable draws from an appropriate population.
Resampling individual plots can break the structure of within-block
contrasts. If the intended inference is conditional on fixed blocks, a
whole-block pairs bootstrap is not automatically valid. The user must
state the sampling target and choose a plan consistent with it. In a
repeated-measures experiment, resample whole experimental units with all
their repeated observations when the intended model treats independent
units as the source of variation. A naive row bootstrap can break the
within-unit dependence. For a split-plot design, the resampling unit
must respect the relevant stratum; whole-plot resampling does not in
itself validate inference about all subplots and interactions.

When the fit is on treatment means, the objects assigned to clusters are
treatment profiles, not the sampled plots. The appropriate refitting
workflow resamples the original experimental units, recalculates each
mean or adjusted profile, recalculates preprocessing and PCA, and
clusters the resulting profiles. Resampling the five estimated means
directly would instead perturb the set of treatment identities, not
their estimation variability. In an unbalanced experiment, a draw may
omit a required treatment level or produce a nonestimable marginal mean.
Such a failed draw must be registered. The current package does not
silently replace failed attempts with additional successful draws. A
large failure fraction is a scientific limitation, not a cosmetic
inconvenience to hide by reporting only successful replicates.

For a balanced complete-block fixture, every sampled block contains
every treatment. Therefore all treatment-profile identities recur in
every successful bootstrap attempt, although the profile values differ.
This is fundamentally different from a row bootstrap of individual
plots, where a given original row may be absent. When comparing
consensus across levels, use summaries appropriate to each level rather
than subtracting consensus matrices whose rows represent different
scientific objects. The output identifiers are part of the inferential
contract. Preserve their mapping when joining metadata, and never
reorder an assignment vector by visual cluster colors.

#### The four pairwise counts

For bootstrap attempt b, let $`P_{ib}`$ indicate that original
observation i was present in the sampled data, $`A_{ib}`$ indicate that
an unambiguous label is available, and $`G_{ib}`$ indicate that an
available label is positive. Label zero denotes noise and is not a
positive group. Missing means unavailable, including absence, failed
attempt or conflicting labels among duplicate copies. Then for a pair
i,j the sampled support is $`N^P_{ij}=\sum_bP_{ib}P_{jb}`$, available
support is $`N^A_{ij}=\sum_bA_{ib}A_{jb}`$, and grouped support is
$`N^G_{ij}=\sum_bG_{ib}G_{jb}`$. The numerator of coassociation is

``` math
N^C_{ij}=\sum_bG_{ib}G_{jb}\,\mathbf{1}\{L_{ib}=L_{jb}\}.
```

The four counts satisfy $`0\leq N^C\leq N^G\leq N^A\leq N^P`$ entrywise.
The reported consensus entry is $`C_{ij}=N^C_{ij}/N^G_{ij}`$ only when
the grouped count reaches the specified `min_pair_count`. A pair with no
joint positive assignment is not known to be in different groups; its
consensus is missing. This denominator is central to the updated
implementation. Dividing by the total number of attempts confounds
absence, noise and disagreement. Dividing by the number of attempts in
which either observation appears is also wrong. Coassociation counts are
invariant to arbitrary relabeling within each attempt because only
equality of positive labels matters.

A row sampled more than once can have multiple candidate labels,
especially for algorithms with ties or density border cases. The package
reduces these to a single original-row label only when every copy
agrees. If they conflict, the original row remains sampled but its label
is unavailable. This preserves the distinction between presence and
assignment. Choosing the last label or a random label would change
consensus in a manner not justified by the data. An important diagnostic
is the number of conflicts by attempt; a high conflict rate may indicate
ambiguity or a method-specific tie problem. The same principle applies
when mapping treatment profiles by stable treatment and time keys. An
ambiguous key should lead to a recorded failure rather than a guessed
row match.

#### Why support is not the number of attempted bootstraps

For an iid row bootstrap of n draws from n original rows, the
probability that row i occurs at least once is $`1-(1-1/n)^n`$. For two
distinct rows, the inclusion-exclusion probability that both occur is
$`1-2(1-1/n)^n+(1-2/n)^n`$, approximately $`(1-e^{-1})^2\approx0.40`$ at
large n. Thus even with complete hard assignments, a typical pair may
have around 40 percent of B attempts as support. Noise and conflicts can
reduce grouped support further. For B=80, a pair support of around 32 is
therefore plausible in the iid illustration. The actual count varies by
pair, and one cannot infer it from B alone.

The diagonal of a supported consensus matrix is one by construction,
because a row is coassigned with itself whenever grouped. If a row never
attains the minimum grouped support, its diagonal is missing. This is
not a correlation matrix: pair-specific denominators need not produce a
positive semidefinite matrix, and $`1-C`$ need not satisfy metric
axioms. The package constructs an average-linkage consensus tree only
when all off-diagonal entries are finite after applying the minimum
support rule. This is a descriptive hierarchy of the available pair
summaries. It is not a Ward analysis and cannot be used to make ordinary
Euclidean inertia claims. The historical `cophenetic_correlation` field
of the stability object refers to the correlation between original
Euclidean distances and supported consensus dissimilarities, not to the
cophenetic correlation of a fitted tree.

#### Agreement of partitions and stability of specific groups

Global agreement measures such as adjusted Rand and variation of
information compare a bootstrap partition to the reference on jointly
grouped rows. They therefore have an eligibility denominator different
from the Jaccard summary. For each reference group, take its members
with available labels in a bootstrap attempt. Compare that reference
subset with each positive candidate cluster using the Jaccard ratio of
intersection size to union size, then retain the best match. Noise
labels enter the available set as nonmembers of positive candidate
groups. If no reference member has an available label, the group has no
eligible estimate in that attempt. If reference members are available
but all are labeled noise, the best positive overlap is zero. Hennig
(2007) emphasizes cluster-wise stability because global summaries can
conceal dissolution of a small group.

For a particular row, the package’s membership stability is a pooled
coassociation fraction with other reference-group peers whose support
meets the minimum. It sums coassigned counts and divides by the sum of
grouped counts. This is not necessarily the arithmetic mean of pairwise
consensus entries because pairs with different denominators contribute
different weights. A singleton reference group has no other peer, so its
membership stability is undefined. Report the reference group sizes and
the eligible attempt count with the Jaccard mean. A universal numerical
cutoff for stable clusters is not justified by the current
implementation. Values depend on the method, sampling plan, sample size,
support rule and complexity of the underlying pattern.

#### Computational design and precision

Choose B before the analysis and preserve the attempted-draw ledger. In
a teaching run 80 draws suffice to illustrate the matrix denominators;
they are not enough for a precise scientific stability estimate for
every pair. A binomial-style Monte Carlo standard error conditional on
eligible independent draws can help explain simulation noise, but it is
not a confidence interval for the existence of a biological group.
Bootstrap attempts share the original dataset and their target is the
resampling distribution of an algorithm. Increasing B reduces Monte
Carlo error but cannot repair an inappropriate sampling scheme, unstable
design adjustment or small original sample. For large n, storing several
dense n-by-n count and consensus matrices requires quadratic memory, and
retaining each draw and partition adds further cost. The package
provides approximate budgets and optional PSOCK execution; they do not
guarantee total process memory limits. A local benchmark should compare
identical seeds and attempt maps across workers, with status and
failures included.

### Case A. Fixed versus refitted PCA in G09

G09 supplies 120 independent synthetic profiles with four unitless
variables. Both reference workflows use the same two-axis correlation
PCA geometry for the original fit and a three-group k-means partition.
They then use the same seeded iid row sampling maps for 80 attempts. The
first keeps the original score coordinates fixed; the second recomputes
sample standard deviations, centered matrix and two score directions for
each draw. K-means is refitted in both. The Python reference is
independent of the R engine and uses multiple starts. It maps duplicate
copies back to original identities only when labels agree. A minimum
pair count of five is applied in both displays.

The reference mean ARI against the original fitted partition is
approximately 0.952 for fixed geometry and 0.669 for the refit
procedure. Mean best Jaccard is about 0.969 and 0.770 respectively.
These values are not comparisons with the generating labels. They
quantify stability relative to the fitted reference under two specific
perturbation mechanisms. The fixed-geometry result is more stable in
this illustration, suggesting that reestimating the PCA contributes
appreciable variation. A general claim that refitting always decreases
stability is not warranted; it could improve separation in some draws or
datasets. Both analyses have the same observed pair-support minimum and
median because the sampling maps coincide and no rows are rejected or
conflicts encountered. This isolates the interpretation of the changed
geometry.

The consensus heatmaps show coassociation among original rows, with each
entry conditional on joint grouping. To compare with the pair-support
plot, locate the same matrix cell; a high fraction with lower support is
more uncertain numerically than a high fraction with many eligible
attempts. The ordering follows the source fixture, not a post hoc
consensus tree. A heatmap ordered by fitted group is useful for visual
inspection but can exaggerate apparent block structure if row ordering
is chosen from the same matrix. Retain the original order in the archive
and document any reordered display.

\
`d`` ``<-`` ``read_r08``(``"G09"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`fixed`` ``<-`` `[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``f``,method``=``"kmeans"``,k``=``3``,nboot``=``80``,seed``=``31008``,min_pair_count``=``5``)`\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"iid"``,confirm``=``TRUE``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan``,nboot``=``80``,seed``=``31008``)`\
`refit`` ``<-`` `[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``,method``=``"kmeans"``,k``=``3``,seed``=``31008``,min_pair_count``=``5``)`\
`for``(``a`` ``in`` `[`list`](https://rdrr.io/r/base/list.html)`(``fixed``,``refit``)``)`` ``{`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``ledger``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``jaccard_summary``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``a``$``agreement``$``ari``)``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``a``$``coassigned_counts``<=``a``$``grouped_counts``)``,`[`all`](https://rdrr.io/r/base/all.html)`(``a``$``grouped_counts``<=``a``$``available_counts``)``)`\
`}`

The two R workflows use the same numerical seed in this recipe, but they
need not generate exactly identical sampling maps because their
implementation and random-number consumption may differ. The Python
comparison explicitly shares maps. If exact map matching is required for
a local paired comparison, save the sampling indices or maps and
reconstruct the conditional fits manually using those maps. Do not claim
paired R sampling equivalence solely from seed equality. Use a small
initial run and confirm the ledger and mapping before increasing the
number of attempts.

#### Independent numerical reference

| method | attempts | failed | conflicts | pair_support_min | fraction_pairs_supported | mean_ari | mean_jaccard | mean_coverage |
|----|----|----|----|----|----|----|----|----|
| fixed | 80 | 0 | 0 | 17 | 1 | 0.9518 | 0.969 | 1 |
| refit | 80 | 0 | 0 | 17 | 1 | 0.6686 | 0.7698 | 1 |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-31.1. Fixed geometry and PCA
refitting.](figuresR08/v31_01.svg)

Figure R08-31.1. Fixed geometry and PCA refitting.

*Figure R08-31.1. G09, independent row bootstrap, 80 attempts each, min
pair count 5. Independent Python reference on synthetic teaching data.*

![Figure R08-31.2. Pair eligibility counts.](figuresR08/v31_02.svg)

Figure R08-31.2. Pair eligibility counts.

*Figure R08-31.2. Support differs by pair even for complete data.
Independent Python reference on synthetic teaching data.*

### Case B. Whole-block bootstrap of treatment means in G02

G02 contains five treatments and six complete blocks. The reference
analysis computes the mean profile for each treatment, fits a new
two-axis correlation PCA and obtains three Ward groups. In each of 80
draws it samples six whole blocks with replacement, retains all rows
belonging to the selected blocks, recomputes the five means and refits
the PCA and Ward clustering. This workflow targets variability of
treatment profiles under an exchangeable-block sampling interpretation.
It does not estimate the sampling distribution conditional on the six
fixed blocks and should not be applied to a real experiment without
justifying the resampling assumption.

Every successful block sample contains all five treatments. The support
matrix therefore has 80 eligible attempts for every pair in this
reference run. The consensus heatmap is only five by five, because the
objects are treatment means. It should not be compared entrywise with a
30 by 30 plot-level consensus. The mean reference ARI is about 0.961 and
the mean best Jaccard about 0.986 in this synthetic example. With so few
treatment profiles and a fixed number of groups, high stability can
partly reflect limited possibilities for the algorithm. This is not
evidence that three agronomic populations exist. The original treatment
responses and uncertainty of the estimated means must be considered
before a scientific classification is proposed.

\
`d`` ``<-`` ``read_r08``(``"G02"``)``; ``obj`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``response_r08``(``d``)``,observation_id``=``d``$``observation_id``,`\
` metadata``=``d``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`des`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``obj``,treatment``=``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``obj``,``des``,level``=``"means"``,ncomp``=``2``)`\
`plan`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"block"``,confirm``=``TRUE``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan``,nboot``=``80``,seed``=``31009``)`\
`a`` ``<-`` `[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``,method``=``"hclust"``,k``=``3``,seed``=``31009``,min_pair_count``=``5``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``ledger``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``grouped_counts``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``jaccard_summary``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``a``$``consensus_matrix``)``==``5L``)`

For unbalanced G03, some whole-block bootstrap samples could omit a
treatment or leave an adjusted effect nonestimable. The package should
record these failures. The analyst should inspect whether the failure
frequency depends on sparse treatments and whether conditional summaries
omit difficult cases. A different resampling plan may be needed, but it
must be scientifically justified. Do not change the scheme merely to
produce a more stable heatmap. The reference here uses arithmetic means
and complete blocks; the more complex adjusted-mean case requires local
model-engine validation. Its stability cannot be inferred from this
example.

#### Independent numerical reference

| method | attempts | failed | conflicts | pair_support_min | fraction_pairs_supported | mean_ari | mean_jaccard | mean_coverage |
|----|----|----|----|----|----|----|----|----|
| block means | 80 | 0 | 0 | 80 | 1 | 0.9605 | 0.9861 | 1 |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-31.3. Whole-block resampling.](figuresR08/v31_03.svg)

Figure R08-31.3. Whole-block resampling.

*Figure R08-31.3. G02: five treatment profiles reconstructed from
resampled blocks. Independent Python reference on synthetic teaching
data.*

![Figure R08-31.4. Groupwise Jaccard.](figuresR08/v31_04.svg)

Figure R08-31.4. Groupwise Jaccard.

*Figure R08-31.4. Group identities are local to the case; not directly
matched across cases. Independent Python reference on synthetic teaching
data.*

### Case C. Density noise and uneven support in G10

The G10 fixture includes an injected extreme observation. The reference
fit uses correlation PCA with two axes and DBSCAN with epsilon 0.6 and
minPts=5. Each iid resample recomputes the PCA and the density
partition. Noise labels are retained as zero, while rows absent from a
draw or conflicting across copies are unavailable. Positive labels alone
contribute to grouped support and coassociation. In the independent run,
mean coverage is approximately 0.768 among available labels. About 88.8
percent of distinct pairs have grouped support of at least five, leaving
the others missing. The minimum pair support is zero, although the
median is 19 and the maximum is 45. Mean ARI relative to the original
positive-label partition is only about 0.328, conditional on common
grouped rows. These values summarize a deliberately difficult density
configuration, not calibrated inferential probabilities.

The noise-rich heatmaps demonstrate why a blank entry is different from
a value of zero. Blank means insufficient joint positive support; zero
means adequate support but never coassigned. If the minimum pair count
is changed, the fraction of reported pairs changes, but no additional
data are created. A fully supported consensus tree is not available for
this independent result at minimum five, because some pairs are
unsupported. The correct behavior is to report the incomplete matrix and
its support rather than impute zeros to force a dendrogram. For a field
application, inspect which original rows are rarely grouped and whether
they correspond to particular measurement conditions. No spatial or
agronomic cause can be assigned in this synthetic fixture.

\
`d`` ``<-`` ``read_r08``(``"G10"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`` ``{`\
` ``b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,scheme``=``"iid"``,confirm``=``TRUE``)``,nboot``=``80``,seed``=``31008``)`\
` ``a`` ``<-`` `[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b``,method``=``"dbscan"``,eps``=``.6``,minPts``=``5``,seed``=``31008``,min_pair_count``=``5``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``ledger``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``agreement``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``jaccard_summary``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``a``$``noise_fraction``)``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`mean`](https://rdrr.io/r/base/mean.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``a``$``consensus_matrix``[`[`lower.tri`](https://rdrr.io/r/base/lower.tri.html)`(``a``$``consensus_matrix``)``]``)``)``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``a``$``consensus_matrix``[``a``$``grouped_counts``<``5``]``)``)``)`\
` ``if``(`[`any`](https://rdrr.io/r/base/any.html)`(``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``a``$``consensus_matrix``[`[`lower.tri`](https://rdrr.io/r/base/lower.tri.html)`(``a``$``consensus_matrix``)``]``)``)``)`` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``a``$``tree``)``)`\
`}`

This R recipe is intentionally not evaluated during document rendering.
The expected identities are deterministic contract checks, but the exact
numerical results depend on R engine behavior and sampling maps. For
real analyses increase B after a pilot, inspect the failure and conflict
counts and assess sensitivity to the neighborhood radius and retained
axes. If a candidate’s coassociation is high only on the subset that
almost always remains grouped, report that conditioning rather than
describing the full dataset as stable.

#### Independent numerical reference

| method | attempts | failed | conflicts | pair_support_min | fraction_pairs_supported | mean_ari | mean_jaccard | mean_coverage |
|----|----|----|----|----|----|----|----|----|
| refit | 80 | 0 | 0 | 0 | 0.888 | 0.3275 | 0.4943 | 0.7676 |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-31.5. Noise-rich consensus.](figuresR08/v31_05.svg)

Figure R08-31.5. Noise-rich consensus.

*Figure R08-31.5. G10: undefined cells remain blank, not zero; density
labels mapped back to sampled IDs. Independent Python reference on
synthetic teaching data.*

### Solved exercises

**Exercise 1. Exact denominator.** Let rows A, B, C, D have labels
across three attempts as A=(1,1,2), B=(1,2,2), C=(2,2,1), D=(0,1,NA).
Find the coassociation of A and B, and A and D.

**Solution.** A and B are jointly grouped in all three attempts and
together in attempts one and three, giving 2/3. A and D are jointly
grouped only in the second attempt and together then, giving one with
support one. Noise in the first attempt and absence in the third do not
contribute to the grouped denominator. Under a minimum support of two, A
and D is missing rather than one. This contrast shows why a consensus
matrix must be read alongside its support matrix.

**Exercise 2. Duplicate conflict.** An observation appears three times
in a resample with labels 2,2,3. Its partner appears once with label 2.
How does this attempt enter pair counts?

**Solution.** Both original rows are present, so the sampled pair count
increases by one. The first original row has conflicting assignments and
its label is unavailable. Thus the jointly available, grouped and
coassigned counts do not increase. Selecting the majority label would
define a different mapping policy; the package deliberately avoids it.
Retain the conflict in the ledger rather than treating it as a negative
agreement. If all three copies had label 2, the pair would contribute
one to each count, not three, because the consensus estimand concerns
pairs of original identities.

**Exercise 3. Jaccard.** A reference group has available rows A,B,C,D in
one attempt. The candidate groups are {A,B,E} and {C,F}; D is labeled
noise. Calculate best Jaccard.

**Solution.** For the first candidate the intersection is {A,B}, size
two, and union {A,B,C,D,E}, size five, giving 0.4. The second has
intersection {C}, size one, and union {A,B,C,D,F}, size five, giving
0.2. The best value is 0.4. D is available but noise and therefore
remains in the reference subset, lowering overlap. If D had been absent,
the first union would have size four and the ratio would be 0.5.
Availability and noise are distinct states.

**Exercise 4. Pair support.** For n=100 iid rows and B=200 attempts with
complete grouping and no conflicts, approximate the expected number of
attempts in which two given rows both occur.

**Solution.** The joint inclusion probability is
$`1-2(99/100)^{100}+(98/100)^{100}`$, approximately 0.401. The expected
count is about 80, not 200. Actual counts fluctuate. If a pair is
grouped in only 40 of those jointly sampled attempts due to noise, the
coassociation denominator is 40. A conditional estimate based on 40
observations has greater Monte Carlo variation than one based on 80,
even if both fractions are numerically equal. This is one reason to
report support and to increase attempts for precise pair-level
summaries.

**Exercise 5. Pooled peer stability.** A row has two eligible reference
peers. Their coassigned counts and grouped counts are (9,10) and (2,20).
Compare the mean pairwise consensus with the pooled estimate.

**Solution.** The pairwise fractions are 0.9 and 0.1; their unweighted
mean is 0.5. The pooled estimate is $`(9+2)/(10+20)=11/30\approx0.367`$.
The package uses the pooled count definition for membership stability.
It weights the more frequently eligible pair more heavily. Neither
quantity is a posterior membership probability. A singleton group has no
peer and the estimate is undefined. A scientific report should state
which definition is used.

### Exact local contract check

\
`p`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``)``,B``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``2``)``,C``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``2``,``1``)``,D``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``,``NA``)``)`\
`a`` ``<-`` `[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``p``,reference``=`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``1``,C``=``2``,D``=``0``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``a``$``consensus_matrix``[``"A"``,``"B"``]``)``,``2``/``3``)``)``,`\
` ``a``$``grouped_counts``[``"A"``,``"D"``]``==``1``,``a``$``consensus_matrix``[``"A"``,``"D"``]``==``1``)`\
`b`` ``<-`` `[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``p``,reference``=`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``1``,C``=``2``,D``=``0``)``,min_pair_count``=``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``b``$``consensus_matrix``[``"A"``,``"D"``]``)``,`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``b``$``tree``)``)`

### Scientific reporting and release boundaries

State the original fit and geometry, unit of resampling, number of
attempts, seed and execution controls, whether PCA was refitted, whether
group count and parameters were fixed, and how duplicate copies were
mapped. For every attempt report success or failure, sampled identities
and conflicts when available. Report positive assignment coverage, pair
counts, fraction of supported entries, group-wise Jaccard with eligible
attempts, and ARI or VI with their common-row denominators. Do not
report a consensus tree if its off-diagonal support is incomplete. Do
not convert stability into a hypothesis test or posterior probability of
true cluster membership. The current implementation does not compute
out-of-bag prediction strength or a bootstrap distribution of matched
soft membership vectors. Validation of R engines, parallel
reproducibility, and calibration under multiple synthetic sampling
scenarios remain part of the local scientific validation phase.

### Advanced laboratory: verify pair support and sampling assumptions independently

#### Separate a missing pair from a supported disagreement

Construct a deliberately small partition ledger with six original
identities and four attempted draws. Include a positive label, a noise
label, an absent row and a row marked present but with no unambiguous
assignment. The package accepts a separate logical presence matrix; by
default it uses availability as presence, which is adequate only if
unavailable sampled rows do not need to be distinguished. An explicit
presence matrix is essential when duplicate conflicts are recorded.
Check all four count matrices independently. The following R recipe
illustrates the distinction between sampled and available support
without relying on a random clustering engine.

\
`p`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``,``NA``)``,B``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``2``,``1``)``,C``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``2``,``1``,``2``)``,`\
` D``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``,``NA``,``2``)``,E``=`[`c`](https://rdrr.io/r/base/c.html)`(``NA``,``0``,``NA``,``0``)``,F``=`[`c`](https://rdrr.io/r/base/c.html)`(``NA``,``NA``,``1``,``NA``)``)`\
`present`` ``<-`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``p``)``; ``present``[``"A"``,``4``]`` ``<-`` ``TRUE`` ``# sampled but conflicting copies`\
`z`` ``<-`` `[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``p``,present``=``present``,min_pair_count``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``z``$``present_counts``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``z``$``available_counts``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``z``$``grouped_counts``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``z``$``coassigned_counts``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``z``$``consensus_matrix``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``z``$``coassigned_counts``<=``z``$``grouped_counts``)``,`[`all`](https://rdrr.io/r/base/all.html)`(``z``$``grouped_counts``<=``z``$``available_counts``)``,`\
` `[`all`](https://rdrr.io/r/base/all.html)`(``z``$``available_counts``<=``z``$``present_counts``)``,`[`all`](https://rdrr.io/r/base/all.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``z``$``consensus_matrix``[``z``$``grouped_counts``<``2``]``)``)``)`

The example shows that the A-B sampled support can exceed its available
support because A was present with conflicting assignments in attempt
four. E may be available as noise but never contributes positive grouped
support. F appears only once as a positive row, so most of its pairs
cannot meet a minimum count of two. A consensus tree cannot be
constructed for the complete set without making assumptions about
missing pair dissimilarities. This is the expected descriptive result,
not a plotting error. The count inequalities also provide a strong
regression test: if a coassigned count exceeds grouped support, the
numerator has been computed incorrectly. If grouped support exceeds
available support, the eligibility policy is inconsistent. If a
consensus fraction falls outside zero to one, there is a denominator or
counting error. These checks do not require any assumption about the
biological validity of clusters.

#### Derive the inclusion probability rather than guessing a denominator

In an iid bootstrap, the probability of missing a particular original
row in one draw is $`1-1/n`$. In n independent draws this becomes
$`(1-1/n)^n`$. For two distinct rows, the probability of missing both is
$`(1-2/n)^n`$. Applying inclusion-exclusion to the complement events
yields the joint inclusion formula given earlier. This formula helps
distinguish the original sample size from the number of bootstrap
attempts. If the original sample is small, the exact probability can
differ from the large-n approximation. A researcher can compute the
expected joint support under the intended bootstrap before running it,
using that value to decide whether a minimum support threshold is
realistic.

\
`n`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``,``20``,``80``,``120``,``1000``)``; ``B`` ``<-`` ``80`\
`joint`` ``<-`` ``1``-``2``*``(``1``-``1``/``n``)``^``n``+``(``1``-``2``/``n``)``^``n`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``n``,``joint``,expected_support``=``B``*``joint``)``)`

The expected support assumes independent iid attempts and complete
assignment whenever both observations are sampled. It does not apply
directly to whole-block resampling or a density method with noise. In a
complete-block sample of treatment means, all treatment identities may
remain present in every successful draw, so the inclusion probability at
that profile level is one. In a plot-level block bootstrap, two plots
from the same block have coupled inclusion events; two plots from
different blocks do not have the same pair inclusion probability. For a
repeated-measures experiment, observations from the same unit recur
together when units are resampled as wholes. These dependencies affect
which entries of a support map are precise. A design-aware analysis must
therefore report support rather than using an iid expected value as a
replacement for actual counts.

#### Decide what randomness belongs in the procedure

A clustering algorithm with random initialization introduces
computational variability in addition to sampling variability. If every
bootstrap draw uses the same initialization rule but a draw-specific
seed, the stability summary includes whatever local-optimum variation
remains under that rule. This may be appropriate when the goal is to
characterize the full analysis pipeline. If the aim is to isolate
changes in data geometry from changes due to optimization, use a
sufficiently thorough deterministic or multistart fitting strategy and
separately quantify seed sensitivity on a fixed dataset. The two aims
should not be conflated. A fixed random seed for every fit does not
guarantee the same initialization in terms of original row identities,
because row counts and duplicates can change between draws. The package
records attempt seeds and rejects some row-indexed initialization
options in bootstrap clustering to avoid invalid references to sample
positions.

For parallel execution, the intended reproducibility contract is that
attempt-specific seeds and sampling maps do not depend on the number of
workers or batching. Local PSOCK workers need access to the installed
package and optional engines. The serial and parallel results should be
compared on the same attempt ledgers, including failed draws and
conflict counts, rather than only comparing final summary means.
Differences can arise from engine versions, numerical libraries, tie
behavior or uncontrolled random state. The current development phase
supplies instructions for those checks but does not execute R. If a
serial and parallel comparison fails, record which attempt first differs
and whether its input map, engine seed or numerical result differs; do
not replace the failure with a broad claim of reproducibility.

#### Use group-wise diagnostics to plan a follow-up experiment

A plant breeding researcher may observe that one fitted group has stable
coassociation, while another group frequently dissolves into several
candidate groups. The unstable group can be scientifically interesting
rather than undesirable: its response may be heterogeneous across
environments or treatment profiles may have large estimation error.
Inspect the original response profiles and the design metadata. A small
group may have fewer eligible attempts because its members are
frequently rejected as noise; a large group may have high global
agreement while a rare subgroup changes substantially. Report Jaccard by
group and coverage by observation, not only a single average across all
groups. A mean Jaccard across eligible attempts gives equal weight to
those attempts, but the eligible sample size may differ by group. The
package records this count in its summary. A global mean across
reference groups is a descriptive aggregation and should be labeled as
such.

When designing a follow-up trial, the original exploratory clusters may
be used to choose diverse representatives, but treatment assignments and
replication should be planned independently of the fitted groups. If the
aim is to test whether representatives differ in yield or another
response, use the experimental model appropriate to the new trial. Do
not use the bootstrap coassociation probability as a p value for the
null hypothesis of equal means. If the same response variables
determined the cluster membership, a conventional comparison of those
variables across the fitted groups is partly circular. A more
informative strategy is to collect independent phenotypic or
environmental data and assess whether the exploratory grouping has a
replicable biological interpretation. The group stability diagnostics
help prioritize questions, not establish confirmatory treatment
differences.

#### Archive the ledger, not only the consensus figure

A published heatmap is a compressed representation of an entire
resampling workflow. A reproducible archive should contain the original
IDs, the reference labels, the attempted-draw count and status, mapping
of original rows to sampled copies, conflict information, and the
matrices of sampled, available, grouped and coassigned counts. Store the
chosen minimum pair support and the policy for noise. A consensus matrix
alone does not permit reconstruction of its denominator or distinguish a
fraction of one from a single eligible attempt versus a fraction of one
from many attempts. If the display reorders rows by a tree, record the
permutation and retain the original identity order. If there is
insufficient support to fit a tree, use a clearly marked incomplete
heatmap with a separate support map. Do not fill missing cells with zero
or with an interpolated value for cosmetic purposes.

The numerical reference archive for this tutorial supplies the
independent partition matrices and support matrices for the three
synthetic cases, including two G09 pipelines. These are teaching outputs
from Python, not serialized R objects. The reproducibility script
regenerates the reference sampling maps from fixed random seeds and the
registered source datasets. A local R validation should save the actual
R objects and
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) alongside
the output. For scientific analyses, retain an immutable input copy and
checksum, the package version, the optional engine versions, the
analysis code and the chosen sampling plan. Changes to sample
membership, preprocessing or candidate settings should create a
separately identified run rather than overwrite the previous result.
This is particularly important when a reviewer requests an alternative
bootstrap scheme or a sensitivity analysis with a larger number of
attempts. The new run answers a related but potentially different
question, and its results must remain traceable.

### Numerical interpretation workshop: why equal support can coexist with different stability

The two G09 independent bootstrap workflows share exactly the same
original-row sampling maps. Both have a minimum observed off-diagonal
support of 17, a median of 32 and a maximum of 48 out of 80 attempts.
Yet their mean reference ARI and mean Jaccard differ. This is a
particularly useful experimental comparison because the change cannot be
attributed to different inclusion maps or to noise rejection in these
reference calculations. Instead, the new preprocessing and spectral
geometry introduce another source of variability into the refitted
pipeline. For a real dataset, one should also investigate optimization
variability by repeating the clustering on a fixed geometry under
different seeds. Do not infer from one comparison that geometry
refitting is always destabilizing. The example demonstrates that the
estimand matters and that a conditional result should not be marketed as
a full-pipeline stability estimate.

The G02 block-means reference has full support at all five profile
identities in all 80 draws. This is not a consequence of more precise
estimation of every treatment effect, but a property of the complete
block sampling structure and successful aggregation. The G10 density
reference, by contrast, has pairs with zero grouped support even though
the row sampling procedure is iid. Noise and the positive-label
eligibility criterion are responsible for this reduction. Comparing
these matrices without the count and coverage summaries would conceal
essential differences in their denominators. The three cases therefore
serve complementary teaching purposes: fixed versus reestimated
geometry, design-aware profile reconstruction and incomplete support
under density rejection. None is a calibrated confidence procedure for
the existence of clusters.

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

Hennig, C. (2007). Cluster-wise assessment of cluster stability.
*Computational Statistics & Data Analysis*, 52, 258–271.
[DOI](https://doi.org/10.1016/j.csda.2006.11.025).

Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of
Classification*, 2, 193–218. [DOI](https://doi.org/10.1007/BF01908075).

Meilă, M. (2007). Comparing clusterings: an information based distance.
*Journal of Multivariate Analysis*, 98, 873–895.
[DOI](https://doi.org/10.1016/j.jmva.2006.11.013).
