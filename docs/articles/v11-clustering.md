# Clustering on PCA Scores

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

### Visual summary

![Clustering on PCA scores: scientific teaching infographic, diagram and
interpretation guide.](figures09D/pcaLab_11.svg)

Clustering on PCA scores: scientific teaching infographic, diagram and
interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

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

## Part I. Practical clustering foundations

### 1. Why this tutorial exists

PCA reduces high-dimensional data to a small number of principal
components. Once the most informative low-dimensional representation is
available, clustering on those scores reveals structure that
variable-level clustering might obscure.

The central rule is simple:

**Decide the clustering method, the number of clusters, and the degree
of stability before interpreting individual groups.**

This tutorial follows that rule from a basic PCA through k-selection,
multiple-method comparison, bootstrap stability assessment, cluster
boundary computation, custom labelling, and a structured summary.

------------------------------------------------------------------------

### 2. Learning objectives

After working through this tutorial, the reader should be able to:

1.  extract PCA scores and decide how many components to keep;
2.  evaluate the number of clusters using silhouette, Calinski-Harabasz,
    gap statistic, and WSS;
3.  compare k-means, PAM, hierarchical clustering, and MCLUST at a fixed
    k;
4.  perform bootstrap resampling to build a consensus matrix and measure
    membership stability;
5.  compute cluster boundaries using Mahalanobis ellipses, convex hulls,
    or SVM decision surfaces;
6.  generate observation, mean, group, and external custom labels for
    PCA score plots;
7.  produce a compact structured report that integrates evaluation,
    stability, and silhouette;
8.  recognize when cluster boundaries are fragile and report that fact
    clearly.

------------------------------------------------------------------------

### 3. Package map: clustering functions in pcaLab

| Function | Instructional role | Key arguments |
|----|----|----|
| [`pca_cluster_evaluate()`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md) | Evaluate multiple k values across multiple indices | method, k_range, B, dims |
| [`pca_cluster()`](https://wep69.github.io/pcaLab/reference/pca_cluster.md) | Cluster observations using one method at a chosen k | method, k, dims, nstart |
| [`pca_cluster_compare()`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md) | Compare multiple methods at the same k | methods, k, dims |
| [`pca_cluster_stability()`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md) | Bootstrap resampling for consensus matrix and membership stability | method, k, nboot, dims, seed |
| [`pca_cluster_boundary()`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md) | Compute Mahalanobis, convex-hull, or SVM boundaries | method, level, dims |
| [`pca_cluster_labels()`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md) | Generate observation, mean, group, or external labels | type, labels, dims |
| [`pca_cluster_report()`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md) | Compact multi-part summary integrating all components | method, k_range, dims |

The progression is deliberate. The evaluation panel decides k; the
comparison panel decides which method; the stability panel documents how
confident the assignment is; the boundary and label panels prepare the
final figure; the report brings everything together.

Clustering functions that accept a raw numeric matrix operate on the
supplied coordinates; pass a PCA fit when component scores are intended.
All optional backends (cluster, mclust, dbscan, e1071) are guarded with
[`requireNamespace()`](https://rdrr.io/r/base/ns-load.html); missing
packages produce informative errors.

------------------------------------------------------------------------

### 4. The dataset: Fisher’s iris measurements

The iris dataset contains 150 observations of 4 morphological
measurements from 3 species of iris.

| Species    |   n | Sepal.Length | Sepal.Width | Petal.Length | Petal.Width |
|:-----------|----:|-------------:|------------:|-------------:|------------:|
| setosa     |  50 |         5.01 |        3.43 |         1.46 |        0.25 |
| versicolor |  50 |         5.94 |        2.77 |         4.26 |        1.33 |
| virginica  |  50 |         6.59 |        2.97 |         5.55 |        2.03 |

The three species provide known botanical labels for comparison; overlap
in the score plane is possible. For a more challenging case, add noise
or reduce sample size.

------------------------------------------------------------------------

### 5. Step 1: Fit PCA and select the number of components

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``4``)`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)`\
`fit``$``variance_explained``[``1``:``2``]`

Inspect the cumulative standardized variance returned by the fit; do not
infer group recovery from this percentage. The `dims` argument in every
clustering function lets us use any subset.

#### 5.1 How many PCs to retain?

\
`sel`` ``<-`` `[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``fit``, methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"parallel"``, ``"cv"``)``, nperm ``=`` ``49``, seed ``=`` ``1``)`\
`sel``$``recommendations`

Compare the returned recommendations; the criteria answer different
questions and need not agree.

------------------------------------------------------------------------

### 6. Step 2: Evaluate the number of clusters

[`pca_cluster_evaluate()`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)
computes WSS, silhouette, Calinski-Harabasz, and the gap statistic for
each candidate k.

\
`ev`` ``<-`` `[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``fit``, method ``=`` ``"kmeans"``, k_range ``=`` ``2``:``6``, B ``=`` ``499``)`\
`ev`

**Interpretation caution:** The gap statistic and silhouette sometimes
disagree. Disagreement is informative, not a failure. Report both values
and explain why you chose a particular k.

------------------------------------------------------------------------

### 7. Step 3: Cluster the data

[`pca_cluster()`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)
accepts any supported method and returns a structured object that all
downstream functions can consume.

\
`cl`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``fit``, method ``=`` ``"kmeans"``, k ``=`` ``3``, dims ``=`` ``1``:``2``)`\
`cl`

Available methods: kmeans (base R, fast spherical), pam (cluster,
robust), hclust (base R, hierarchical), mclust (model-based), dbscan
(density-based).

Restrict to a subspace of principal components:

\
`cl2`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``fit``, method ``=`` ``"kmeans"``, k ``=`` ``3``, dims ``=`` ``1``:``3``)`\
[`table`](https://rdrr.io/r/base/table.html)`(``cl2``$``cluster``, ``iris``$``Species``)`

------------------------------------------------------------------------

### 8. Step 4: Compare clustering methods

[`pca_cluster_compare()`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)
runs each method and returns a table of internal validation indices plus
the adjusted Rand index between every pair.

\
`cmp`` ``<-`` `[`pca_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)`(``fit``, methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"kmeans"``, ``"pam"``, ``"hclust"``)``, k ``=`` ``3``)`\
`cmp`

The adjusted Rand index measures agreement corrected for chance under
its reference model. A value close to 1 means near-perfect agreement;
near 0 means random overlap.

------------------------------------------------------------------------

### 9. Step 5: Assess bootstrap stability

[`pca_cluster_stability()`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)
resamples fixed input rows, without refitting PCA. For experimental data
use
[`pca_boot_cluster()`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)
after a design-aware PCA bootstrap. The revised consensus denominator
counts jointly grouped rows, not coassignments. Missing or conflicting
labels are unavailable; noise is excluded from grouped-pair
denominators.

\
`st`` ``<-`` `[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``fit``, method ``=`` ``"kmeans"``, k ``=`` ``3``, nboot ``=`` ``19``, seed ``=`` ``1``)`\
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

### 10. Step 6: Compute cluster boundaries

[`pca_cluster_boundary()`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md)
computes one of several options.

**Mahalanobis confidence ellipse (default):**

\
`bd`` ``<-`` `[`pca_cluster_boundary`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md)`(``fit``, ``cl``$``cluster``, method ``=`` ``"ellipse"``, level ``=`` ``0.95``)`\
[`nrow`](https://rdrr.io/r/base/nrow.html)`(``bd``$``boundaries``)`

**Convex hull:**

\
`bd_hull`` ``<-`` `[`pca_cluster_boundary`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md)`(``fit``, ``cl``$``cluster``, method ``=`` ``"convex"``)`\
[`nrow`](https://rdrr.io/r/base/nrow.html)`(``bd_hull``$``boundaries``)`

**SVM decision surface (requires e1071):**

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``bd_svm`` ``<-`` `[`pca_cluster_boundary`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md)`(``fit``, ``cl``$``cluster``, method ``=`` ``"svm"``)`\
`  `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``bd_svm``$``boundaries``)`\
`}`

------------------------------------------------------------------------

### 11. Step 7: Generate observation labels

[`pca_cluster_labels()`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)
provides four modes: group, mean, observation, and external.

\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_cluster_labels`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)`(``fit``, ``cl``$``cluster``, type ``=`` ``"group"``)``, ``10``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_cluster_labels`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)`(``fit``, ``cl``$``cluster``, type ``=`` ``"mean"``)``, ``3``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_cluster_labels`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)`(``fit``, ``cl``$``cluster``, type ``=`` ``"observation"``)``, ``5``)`\
`ext_lab`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``"Setosa"``, ``50``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``"Vers"``, ``50``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``"Virgin"``, ``50``)``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_cluster_labels`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)`(``fit``, ``cl``$``cluster``, type ``=`` ``"external"``, labels ``=`` ``ext_lab``)``, ``5``)`

------------------------------------------------------------------------

### 12. Step 8: Generate the full report

[`pca_cluster_report()`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)
gathers descriptive evaluation, silhouette, coverage and cluster sizes
into a printable summary. Bootstrap stability is a separate descriptive
procedure, pending R validation.

\
`rpt`` ``<-`` `[`pca_cluster_report`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)`(``fit``, method ``=`` ``"kmeans"``, k_range ``=`` ``2``:``3``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``rpt``)`

------------------------------------------------------------------------

### 13. Interpretation safeguards

1.  **PCA orientation is arbitrary.** Cluster boundaries depend on which
    PCs you keep.
2.  **Stability is not validation.** High bootstrap stability does not
    prove that groups exist in the population.
3.  **Silhouette and CH are relative indices.** They rank candidate k
    values, not absolute quality.
4.  **Boundaries are visual aids.** Report the method and level, not
    just the figure.
5.  **Labels are descriptive.** A cluster name based on external biology
    is a hypothesis, not a conclusion.

------------------------------------------------------------------------

### 14. Putting it all together

\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``)`\
`ev`` ``<-`` `[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``fit``, k_range ``=`` ``2``:``5``, B ``=`` ``499``)`\
`cl`` ``<-`` `[`pca_cluster`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)`(``fit``, method ``=`` ``"kmeans"``, k ``=`` ``ev``$``best_k``, dims ``=`` ``1``:``2``)`\
`st`` ``<-`` `[`pca_cluster_stability`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)`(``fit``, method ``=`` ``"kmeans"``, k ``=`` ``ev``$``best_k``, nboot ``=`` ``199``, seed ``=`` ``1``)`\
`bd`` ``<-`` `[`pca_cluster_boundary`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md)`(``fit``, ``cl``$``cluster``, method ``=`` ``"ellipse"``, level ``=`` ``0.95``)`\
`lb`` ``<-`` `[`pca_cluster_labels`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)`(``fit``, ``cl``$``cluster``, type ``=`` ``"group"``)`\
`rpt`` ``<-`` `[`pca_cluster_report`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)`(``fit``, clustering ``=`` ``cl``$``cluster``, k_range ``=`` ``2``:``3``)`\
[`cat`](https://rdrr.io/r/base/cat.html)`(`[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"k = %d | mean silhouette = %.3f | stability = %.3f | PVE = %.1f%%\n"``,`\
`            ``cl``$``k``, `[`mean`](https://rdrr.io/r/base/mean.html)`(``cl``$``silhouette_per_obs``, na.rm ``=`` ``TRUE``)``,`\
`            ``st``$``mean_stability``, `[`sum`](https://rdrr.io/r/base/sum.html)`(``fit``$``variance_explained``[``1``:``2``]``)`` ``*`` ``100``)``)`

------------------------------------------------------------------------

### 15. Notes

- All clustering functions accept either a pca_fit object or a raw
  numeric matrix.
- Optional engines (cluster, mclust, dbscan, e1071) are guarded with
  requireNamespace().
- The dims argument lets you restrict clustering to a chosen subspace.
- Bootstrap cluster stability is not a substitute for replicate study
  design.

### Hierarchical clustering with explicit geometry (development 04A)

Use Ward.D2 with ordinary Euclidean distance, or average (UPGMA),
complete, single and mcquitty with a declared distance. The choice
changes the geometry. No extra scaling is applied. For experimental
fits, cluster either all active rows or the fitted mean profiles.
Supplementary replicate coordinates are not cluster assignments. The
fitted row identifiers and metadata are retained.

\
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

### Partition and density methods (development 04B)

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

### Soft clustering: Gaussian mixtures and fuzzy c-means

These methods operate on the same active rows as hierarchical and
partition clustering. For a PCA of treatment means, the membership
matrix describes the means, not the original replicates. For a PCA of
individual observations, each row refers to its own observation ID. No
supplementary row is classified.

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``g`` ``<-`` `[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``fit``, k ``=`` ``3``, modelNames ``=`` ``"EEE"``)`\
`  `[`head`](https://rdrr.io/r/utils/head.html)`(``g``$``membership``)`\
`  ``g``$``soft_mass`\
`  ``g``$``bic`\
`}`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fz`` ``<-`` `[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``fit``, k ``=`` ``3``, m ``=`` ``2``, seed ``=`` ``17``)`\
`  `[`head`](https://rdrr.io/r/utils/head.html)`(``fz``$``membership_matrix``)`\
`  ``fz``$``fuzzy_indices`\
`  ``fz``$``start_diagnostics`\
`}`

Gaussian posterior probabilities are conditional on the fitted mixture
and its covariance assumptions. Fuzzy membership degrees are relative
geometric assignments, not probabilities. Both have row sums of one;
entropy and the largest-minus-second-largest membership margin describe
assignment ambiguity, not sampling uncertainty. A fitted component may
have positive soft mass but no maximum-membership rows. `model_k` and
`k` record these distinct counts. The fuzzy objective is the sum of
membership-to-the-power-m times squared Euclidean distances; Xie-Beni
divides it by the row count and smallest squared center separation. The
hard partition indices are not soft-model selection criteria. BIC is
comparable only for likelihood fits to the same data and geometry. The
next phase addresses candidate selection, and phase 06D addresses
resampling. Neither is certified by these descriptive metrics.

### Validation and candidate selection (0.4.0 candidate)

Fit candidate configurations on identical input rows and dimensions.
Conditional silhouette and Dunn for density methods must be read with
coverage and common row identity. A small subset of tightly grouped rows
does not automatically constitute a superior solution. BIC and ICL
compare Gaussian mixture models in the same data space; component count
is not necessarily the hard group count. For fuzzy clustering, Xie-Beni
is minimized (with fixed fuzzifier across k). These are descriptive
criteria, not hypothesis tests or bootstrap stability.

\
`grid`` ``<-`` `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``fit``, `[`list`](https://rdrr.io/r/base/list.html)`(`\
`  ward2``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``2``)``,`\
`  ward3``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"hclust"``,k``=``3``)``,`\
`  km3``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"kmeans"``,k``=``3``)``)``, seed``=``7``)`\
`grid``$``evaluation``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"candidate"``,``"k"``,``"silhouette"``,``"ch"``,``"dunn"``,``"davies_bouldin"``)``]`\
`grid``$``agreement`

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`` ``{`\
`  ``d`` ``<-`` `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``fit``, `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    eps03``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.3``,minPts``=``4``)``,`\
`    eps06``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"dbscan"``,eps``=``.6``,minPts``=``4``)``)``)`\
`  ``d``$``evaluation``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"candidate"``,``"k"``,``"coverage"``,``"silhouette"``,``"status"``)``]`\
`}`

Candidate failures and engine warnings remain available. For large
datasets, exact distance-based indices may be unavailable under the
memory budget.

### Scientific figures from stored clustering results (07C)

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

## Part II. Clustering as a distinct statistical objective

### From variance to similarity: what changes when PCA precedes clustering?

PCA and clustering solve different optimization problems. Classical PCA
seeks a low-dimensional orthogonal representation that captures maximum
total scatter in a specified metric. Clustering assigns observations to
groups according to a criterion involving distances, densities,
likelihoods or membership degrees. The leading direction of a PCA can be
determined by a widespread nuisance gradient that is unrelated to the
group structure of interest. Conversely, a low-variance direction can
distinguish groups even though it contributes little to total scatter.
Retaining a large percentage of variance does not guarantee recovery of
relevant groups. A clustering analysis on scores must therefore treat
the retained dimension as part of the clustering specification rather
than a purely preliminary choice.

The distinction is especially important in agricultural applications.
Genotypes may be similar in their overall size and yield but differ in a
nutrient-balance contrast. Sites may share a broad environmental
gradient that dominates PCA while differing in a small set of soil
properties. Experimental treatment labels are known allocations, not
clusters to be estimated. Unsupervised grouping can reveal patterns in
observed responses, but it does not replace statistical testing of
treatment effects. A cluster is a model-based or algorithmic description
of the measured similarity structure. Its scientific interpretation
depends on the variables, preprocessing and sampling process. Even an
internally stable cluster may not correspond to a reproducible genotype
class or ecological type in a new population.

### The metric induced by retained scores

Let $`Z`$ be a centered or standardized $`n\times p`$ matrix and $`V_k`$
a $`p\times k`$ matrix of orthonormal principal directions. The score
matrix is $`T_k=ZV_k`$. For rows $`i`$ and $`j`$ the squared Euclidean
distance between their retained scores is

``` math
d_k^2(i,j)=\sum_{h=1}^{k}[(z_i-z_j)^\top v_h]^2.
```

If all nonzero directions spanning the row space are retained, the score
distance equals the original processed Euclidean distance, up to
numerical tolerance. If only the first $`k`$ directions are retained,
the difference between the full and retained squared distances is the
sum of squared omitted coordinates. Every distance can only decrease or
stay unchanged under an orthogonal projection, but different distances
may decrease by different proportions. The nearest neighbor of a point
can therefore change. A clustering result based on a retained plane can
differ from a full-score result even though PCA itself is a
deterministic orthogonal transformation.

The common practice of scaling the original variables to unit variance
must be distinguished from scaling the retained scores. Standardizing
active variables before PCA gives each nonconstant original column unit
sample variance. Dividing each retained score column by the square root
of its eigenvalue gives whitened coordinates. This changes the distance
metric to a truncated Mahalanobis-like distance,

``` math
d_{\mathrm{white}}^2(i,j)=\sum_{h=1}^k\frac{(t_{ih}-t_{jh})^2}{\lambda_h},
```

for positive eigenvalues. A small but noisy eigenvalue can receive
disproportionate weight. Ordinary Euclidean clustering of unwhitened PCA
scores retains the variance weighting of the orthogonal projection.
Whitening should not be introduced as an unnoticed secondary
preprocessing step, and near-zero eigenvalues must never be inverted
without a justified regularization. The metric and exact component
indices are part of the scientific report.

### Case A. Known synthetic groups and the effect of retaining dimensions

G09 is a constructed dataset with 120 rows, four active generic unitless
measurements and a known class label called `truth`. The labels are only
used to evaluate recovery after fitting, not as active variables or
inputs to the PCA. The independent reference computes a standardized
classical PCA, then clusters the unwhitened scores using several
retained dimensions. The plot of PC1 and PC2 shows that the known labels
do not separate perfectly in this plane. This observation is the
starting point for checking the omitted directions rather than a reason
to relabel observations or tune the view until the groups look better.

![Known synthetic groups in the PC1–PC2 plane. Truth labels displayed
for validation, not used to fit PCA or clusters. Independent Python
reference; not executed in pcaLab.](figuresR04/v11-01.svg)

Known synthetic groups in the PC1–PC2 plane. Truth labels displayed for
validation, not used to fit PCA or clusters. Independent Python
reference; not executed in pcaLab.

The full-score distance equality was verified with maximum absolute
error $`2.66\times10^{-15}`$. This is an independent NumPy result. The
hierarchy calculated with the first two score axes uses SciPy Ward
linkage. Cutting this tree into three groups gives adjusted Rand index
0.542603 against the known generator labels. The figure shows a
truncated dendrogram for legibility, with collapsed leaves representing
sets of observations. The merge heights depend on the Ward convention;
use the matching distance and linkage definition when comparing
software. Do not infer that a displayed branch height is a test
statistic for a biological group.

![Ward hierarchy on the retained plane. Independent SciPy Ward linkage;
tree cut at three groups. Independent Python reference; not executed in
pcaLab.](figuresR04/v11-02.svg)

Ward hierarchy on the retained plane. Independent SciPy Ward linkage;
tree cut at three groups. Independent Python reference; not executed in
pcaLab.

Ward’s minimum-variance criterion can be understood from the increase in
within-group sum of squares when two Euclidean clusters A and B are
merged. With sizes $`n_A,n_B`$ and centroids $`\bar t_A,\bar t_B`$, the
increase is

``` math
\Delta(A,B)=\frac{n_An_B}{n_A+n_B}\|\bar t_A-\bar t_B\|^2.
```

This follows by decomposing each member’s deviation from the merged
centroid into its deviation from its original centroid plus a centroid
shift. The within-group cross-terms sum to zero. The criterion explains
why Ward linkage favors compact groups in Euclidean space. It also
explains why an arbitrary substitution of Manhattan distance into a
minimum-squared-Euclidean-scatter algorithm is not justified. The
package requires Euclidean geometry for Ward and for k-means, while
other hierarchical linkages can use compatible alternative distances. A
comparison of different metric-linkage pairs must describe the metric
for each candidate.

The independent k-means comparison holds the number of groups fixed at
three, uses 20 initializations with a fixed Python seed, and varies only
the number of score dimensions. The known-label recovery and mean
silhouette are as follows.

| Retained dimensions | Adjusted Rand index against known labels | Mean silhouette |
|---:|---:|---:|
| 1 | 0.235238 | 0.594379 |
| 2 | 0.578752 | 0.438240 |
| 3 | 0.810263 | 0.384806 |
| 4 | 1.000000 | 0.374169 |

These are independent scikit-learn results, not pcaLab output. The
silhouette is highest for the one-dimensional solution, yet the
known-group recovery is lowest there. The full four-dimensional solution
perfectly recovers the particular constructed labels, with a lower mean
silhouette. This demonstrates that a higher internal separation index in
a different metric does not guarantee better recovery of a target
grouping. It would be invalid to conclude that four dimensions are
universally best from this single fixture. In real data, truth is
generally unavailable, and a higher-dimensional solution may be driven
by noise or measurement artifacts. Evaluate the proposed rank and
grouping across independently generated or sampled units, not by
selecting a single favorable index.

![Known-label recovery by retained rank. K-means with fixed K=3; ARI is
an external diagnostic only because truth is available. Independent
Python reference; not executed in pcaLab.](figuresR04/v11-03.svg)

Known-label recovery by retained rank. K-means with fixed K=3; ARI is an
external diagnostic only because truth is available. Independent Python
reference; not executed in pcaLab.

\
`g`` ``<-`` ``get_case``(``"G09"``)``; ``z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g``$``x``)`\
`s`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)``; ``T`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``s``$``u``,``2``,``s``$``d``,``"*"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``z``)``)``-`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``T``)``)``)``)``<``1e-8``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``$``x``,center``=``TRUE``,scale``=``TRUE``,ncomp``=``4``)`\
`ward`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f``,k``=``3``,dims``=``1``:``2``,linkage``=``"ward.D2"``)`\
`# R and Python use different initializers; compare objectives and results, not bitwise labels.`\
`fits`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``4``,``function``(``k``)`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f``,k``=``3``,method``=``"kmeans"``,`\
`                        dims``=`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,seed``=``4104``,nstart``=``20``)``)`\
[`lapply`](https://rdrr.io/r/base/lapply.html)`(``fits``,``function``(``a``)`` `[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``$``metrics``)`

For a fair comparison to the Python reference, note that R and
scikit-learn may use different initial centers, algorithms and
convergence settings. There is no requirement that a stochastic k-means
solution must reproduce an exact ARI with the same integer seed across
languages. The deterministic full-score distance identity is a stronger
direct numerical test. For the known synthetic labels, a base-R
contingency table can be used to calculate the adjusted Rand index for
each solution. Do not choose a dimension using truth and then claim the
reported agreement is an independent external validation; reserve a
separate fixture or generation seed for that purpose.

### The mathematical meaning of clustering criteria

K-means minimizes the sum of squared distances between observations and
their assigned cluster means. For fixed labels, the sample mean is the
unique minimizer of the squared Euclidean loss for a nonempty cluster.
For fixed centers, assigning each point to the nearest center minimizes
the loss over assignments. Iterating these two steps can reduce the
objective but may reach a local optimum. Multiple initializations and a
fixed seed help assess computational sensitivity. They do not guarantee
that the algorithm finds the global optimum. An alternative such as PAM
chooses representative observations called medoids and can use another
declared dissimilarity. The medoid is constrained to an observed point,
whereas a centroid can lie at a location where no actual observation
exists. CLARA uses subsets to approximate a medoid analysis for larger
datasets. Record the sampling and evaluation settings before comparing
it with a full PAM fit.

For an observation $`i`$ in cluster A, the silhouette compares its
average dissimilarity $`a_i`$ to the other members of A with the
smallest average dissimilarity $`b_i`$ to any other nonempty cluster.
The usual expression is

``` math
s_i=\frac{b_i-a_i}{\max(a_i,b_i)}.
```

The silhouette is near one when the observation is much closer to its
own group than to the nearest competing group, near zero when the
average distances are similar, and negative when another group is on
average closer. Singleton conventions require care; the customary
silhouette for a singleton is zero rather than one. The method is due to
Rousseeuw ([1987](#ref-Rousseeuw1987)). The mean silhouette can hide a
small set of poorly represented rows or a weak cluster. Inspect the
distribution by group and identify the geometry used to calculate it.
The following independent figure shows the distribution for the two-axis
G09 k-means fit, rather than reporting only its mean.

![Silhouette distribution for the two-axis solution. Individual
silhouette values, not just the mean. Independent Python reference; not
executed in pcaLab.](figuresR04/v11-04.svg)

Silhouette distribution for the two-axis solution. Individual silhouette
values, not just the mean. Independent Python reference; not executed in
pcaLab.

If comparing solutions by an external label, an adjusted Rand index
corrects pair agreement for the expected overlap under a permutation
model with fixed margins ([Hubert and Arabie
1985](#ref-HubertArabie1985)). Let $`n_{ab}`$ be entries of a
contingency table, $`n_{a\cdot}`$ and $`n_{\cdot b}`$ its margins, and
$`n`$ the number of common grouped observations. Define
$`I=\sum_{ab}\binom{n_{ab}}{2}`$, $`A=\sum_a\binom{n_{a\cdot}}2`$,
$`B=\sum_b\binom{n_{\cdot b}}2`$ and $`M=\binom n2`$. Then

``` math
\operatorname{ARI}=\frac{I-AB/M}{(A+B)/2-AB/M}.
```

Handle degenerate denominators explicitly. The value does not depend on
renumbering cluster labels. For example, partitions $`(1,1,2,2)`$ and
$`(7,7,3,3)`$ are identical as partitions. Their labels differ but the
pair relations are the same. An ARI close to zero does not necessarily
mean that every individual was misclassified; it refers to
chance-adjusted agreement of pair relations under the chosen comparison.
When density clustering produces noise labels, restrict the comparison
to the common grouped rows if using that convention, and report how many
observations were included. A high agreement calculated on a small
subset should not be presented as a high agreement for the entire
dataset.

### Case B. Density, noise and coverage

Density clustering answers a different question from a partition with a
fixed number of groups. DBSCAN uses a neighborhood radius and a minimum
count of neighboring observations to identify dense regions and noise
([Ester et al. 1996](#ref-Ester1996)). Its output can include points not
assigned to any cluster. The radius depends on the scale and retained
dimensions of the score metric. An identical numeric radius can have
very different consequences if the same rows are standardized
differently or a score dimension is added. The independent G09 reference
varies the radius from 0.15 to 1.5 in the first two score axes, with a
minimum neighborhood count of five. At the smallest radius, no
observations are assigned to clusters; at the largest, all are assigned.
A fraction of one does not establish that all assigned groups are
meaningful; the radius can connect previously distinct structures.

![Density clustering coverage across radius. Independent DBSCAN; minimum
neighborhood size five; radius in the two-axis score metric. Independent
Python reference; not executed in pcaLab.](figuresR04/v11-05.svg)

Density clustering coverage across radius. Independent DBSCAN; minimum
neighborhood size five; radius in the two-axis score metric. Independent
Python reference; not executed in pcaLab.

\
`g`` ``<-`` ``get_case``(``"G09"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``$``x``,scale``=``TRUE``,ncomp``=``4``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``,quietly``=``TRUE``)``)`` ``{`\
` ``radii`` ``<-`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``.15``,``1.5``,length.out``=``10``)`\
` ``dens`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``radii``,``function``(``eps``)`` `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``f``,method``=``"dbscan"``,`\
`                    eps``=``eps``,minPts``=``5``,dims``=``1``:``2``)``)`\
` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``eps``=``radii``,coverage``=`[`sapply`](https://rdrr.io/r/base/lapply.html)`(``dens``,``function``(``a``)`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``a``$``cluster``>``0``)``)``,`\
`            groups``=`[`sapply`](https://rdrr.io/r/base/lapply.html)`(``dens``,``function``(``a``)`` `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``a``$``cluster``[``a``$``cluster``>``0``]``)``)``)``)`\
`}`

The R density backend may use implementation conventions different from
scikit-learn, particularly at borders and ties. Compare the declared
neighborhood definition rather than assuming identical labels at every
radius. In pcaLab the noise label is zero, while scikit-learn uses minus
one. Do not treat all noise rows as one scientific cluster just because
they share the same numerical label. When comparing density fits, retain
both coverage and cluster count. Compute an internal index only where
its definition is valid. A solution with one cluster or no grouped rows
does not have an ordinary mean silhouette comparable to a multigroup
partition. An undefined result is not zero. A valid analysis of density
may leave a considerable fraction of rows unassigned, and this may be
preferable to forcing all unusual samples into groups. It is a modeling
choice that should be linked to the scientific purpose.

A model-based mixture also differs from density clustering. Conditional
membership probabilities arise from a fitted mixture model and depend on
its likelihood, covariance assumptions and estimated mixture weights. A
fuzzy c-means membership degree comes from minimizing a weighted
distance objective with a fuzziness parameter. Although both can return
values between zero and one with row sums one, their interpretation is
not the same. The maximum posterior probability or maximum fuzzy
membership is not a bootstrap confidence level for the cluster
assignment. It describes the fitted model or optimization on the given
data. Assess sampling stability separately. If a mixture solution has an
empty or poorly identified component, retain the diagnostic instead of
forcing an ordinary hard partition with the requested number of groups.

### Case C. Sampling variability and sensitivity to an extreme observation

The G10 fixture contains an intentionally injected extreme first row.
Fit the full standardized geometry and compare the cluster assignments
with a temporary omission sensitivity fit. Do not permanently remove
that row. This comparison changes two things at once if preprocessing
and PCA are refitted: the geometry and the set of rows. A frozen-space
comparison that omits the row only from the clustering stage helps
separate the second effect from the first. To interpret agreement, match
observations by exact identifier and compare the common rows. The number
of matched rows should be reported rather than inferred from the size of
an output table. If the retained eigenvalues are nearly tied, the basis
can rotate; for unwhitened Euclidean clustering using the entire tied
subspace, that rotation leaves distances invariant. If a rank boundary
splits the tie, the retained geometry can be unstable.

\
`g`` ``<-`` ``get_case``(``"G10"``)``; ``x`` ``<-`` ``g``$``x`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` ``g``$``data``$``observation_id`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``,scale``=``TRUE``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f``,k``=``3``,dims``=``1``:``2``,seed``=``4111``)`\
`f2`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``[``-``1``,,drop``=``FALSE``]``,scale``=``TRUE``,ncomp``=``2``)`\
`b`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f2``,k``=``3``,dims``=``1``:``2``,seed``=``4111``)`\
`# The common row IDs are explicit because both subsets are known here.`\
`common`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)``,`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)``[``-``1``]``)`\
[`table`](https://rdrr.io/r/base/table.html)`(``a``$``cluster``[`[`match`](https://rdrr.io/r/base/match.html)`(``common``,`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)``)``]``,``b``$``cluster``[`[`match`](https://rdrr.io/r/base/match.html)`(``common``,`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)``[``-``1``]``)``]``)`

For an uncertainty analysis with independently sampled units, bootstrap
resampling can assess the frequency with which pairs of observations are
assigned to the same group. For an experimental study, the resampling
unit and design-aware scheme must follow the scientific assumptions. The
package distinguishes a fixed-geometry clustering stability procedure
from the design-aware refitting workflow. These are different sources of
variability. The clusterwise Jaccard approach discussed by Hennig
([2007](#ref-Hennig2007)) measures how an original cluster overlaps the
best matching cluster in a perturbed solution. It can indicate a group
that is repeatedly dissolved or split, but it depends on the mapping and
perturbation procedure. It is not a universal threshold proving the
existence of a population cluster.

For consensus, let $`N_{ij}`$ be the number of replicates in which both
observations are present and have eligible non-noise assignments, and
$`A_{ij}`$ the number of such replicates in which they share a group.
Then $`C_{ij}=A_{ij}/N_{ij}`$ whenever $`N_{ij}>0`$. If a pair has no
eligible support, its consensus value is undefined and must be reported
as missing, not zero. A consensus of one based on one eligible replicate
and a consensus of one based on 200 replicates have different evidential
support. Plot the support matrix alongside the consensus matrix.
Duplicate bootstrap draws and observations not represented in a
replicate require explicit mapping to original IDs; the labels of
clusters can change from replicate to replicate. Pair coassociation
avoids the need to match arbitrary numerical labels across replicates,
but it does not eliminate the need to match observation identities.

### Reporting a defensible grouping analysis

A scientific report should state the processed variables, the retained
score dimensions and whether the scores were whitened, the algorithm and
its tuning settings, the random seed where relevant, and the rule for
determining the number of groups. Report failed candidate configurations
and cases where a metric is undefined. In density clustering report both
coverage and the number of groups, and describe noise without implying
it is one biological class. A scatter plot with ellipses is useful as a
description of group spread, but the ellipses should not be labeled as
confidence regions for scientifically defined populations without a
valid inferential procedure. For mixed memberships, state whether values
are probabilities or fuzzy degrees. For a sensitivity analysis, keep the
original data and define the change made to the fitting procedure. When
an external validation label is available only for a constructed
benchmark, identify it as such. For real genotype characterization,
confirm the stability and scientific usefulness of any proposed grouping
with an appropriate independent collection of observations and domain
evidence. A new label based solely on this algorithm does not establish
a genetic or agronomic category.

### Exercises and solutions

**Exercise 1 (conceptual).** Why can the one-dimensional G09 solution
have the highest silhouette but the lowest known-label recovery among
the four candidates?

**Solution.** The silhouette measures internal dissimilarity in the
chosen projected metric. A lower-dimensional projection can suppress
distances that distinguish the true generating groups and still produce
compact groups under its own metric. ARI uses external known labels and
measures a different criterion. Neither quantity should be substituted
for the other.

**Exercise 2 (conceptual).** Two groups each contain five observations
and their centroids are three units apart in the score metric. Compute
the increase in within-cluster squared scatter when they merge under
Ward’s criterion.

**Solution.** The increase is $`5\times5/(5+5)\times3^2=22.5`$ in
squared score units. This is the Euclidean objective increment, not
necessarily the numerical height displayed by every Ward implementation.

**Exercise 3 (conceptual).** A pair shares a group in 12 replicates and
both members are eligible in 15 of 50 attempted replicates. What should
be reported?

**Solution.** The conditional consensus is 12/15=0.8, support is 15, and
support relative to all attempts is 15/50=0.3. The unconditional
fraction of attempted replicates that coassign the pair is 12/50=0.24.
These denominators answer distinct questions.

**Exercise 4 (computational).** Verify label-invariance of the adjusted
Rand index for two equivalent partitions with different numerical
labels.

**Solution.** Form `tab <- table(c(1,1,2,2),c(7,7,3,3))`. With
`I <- sum(choose(tab,2)); A <- sum(choose(rowSums(tab),2)); B <- sum(choose(colSums(tab),2)); M <- choose(sum(tab),2)`,
evaluate `(I-A*B/M)/((A+B)/2-A*B/M)`. It equals one. The formula uses
pair counts, not direct equality of numeric labels.

**Exercise 5 (computational).** Compare G09 pair distances for ranks two
and four. Which identity should pass regardless of the particular sign
orientation chosen by the SVD?

**Solution.** After the rank recipe, compare
`as.vector(dist(z))^2-as.vector(dist(T[,1:2]))^2` with
`as.vector(dist(T[,3:4]))^2`. They agree to a suitable numerical
tolerance. At full rank the score distances equal the processed
Euclidean distances; at rank two the omitted coordinates account for the
difference.

## Part III. Cluster geometry, uncertainty, and reproducible interpretation

### Choosing whether to whiten the retained scores

Clustering in a principal coordinate system can use the ordinary score
distances or a metric that weights the component differences. The two
choices are not equivalent. In an unweighted Euclidean score geometry,
directions with larger score variances typically contribute more to
pairwise distances. This is consistent with the variance-maximizing
objective of ordinary PCA. A whitening transformation divides each
retained score by the square root of its eigenvalue. For components with
positive eigenvalues the transformed training scores then have unit
sample variance. The resulting squared distance weights each component
by the reciprocal of its eigenvalue. This may make lower-variance
structure more influential, but can also amplify noise in a direction
with a very small eigenvalue. Whitening is not simply a graphical
adjustment: if used before clustering, it changes the objective of the
clustering algorithm.

For a centered full-rank Euclidean representation, whitening all
principal coordinates yields the Mahalanobis metric associated with the
sample covariance. With truncation, it uses the inverse eigenvalues only
on the retained subspace, leaving the omitted directions unrepresented.
If a covariance matrix is singular or ill-conditioned, a direct inverse
is not a defensible default. A regularized metric may be more
appropriate, or the scientifically meaningful subspace may be restricted
before whitening. In the context of G09, known synthetic labels allow
the effect of these choices on group recovery to be evaluated, but in an
observational genotype characterization there may be no known labels.
One should not tune the metric using the labels and then call the
resulting agreement an independent validation. Labels used for tuning
belong to the training procedure, and the final comparison must use
independent data or a clearly described simulation target.

Consider an illustrative pair of score vectors differing by two units in
the first component and one unit in the second. If the respective
eigenvalues are four and one, their ordinary squared distance is five
and their whitened squared distance is two. For another pair differing
by zero units in the first component and two in the second, the ordinary
squared distance is four and the whitened squared distance is also four.
The pair ordering reverses under whitening. There is no contradiction;
the two metrics encode different similarity relationships. This example
also explains why the result of clustering on PCA scores after
standardizing the scores again can differ from clustering on the
original standardized measurements, even if every positive component is
retained. Orthogonal rotation alone preserves Euclidean distances;
dividing each coordinate by its own scale is not an orthogonal rotation.

The following local base-R calculation uses G09, retaining three
positive components. It compares the two geometries and evaluates the
relationship between pair distances without using the known labels for
choosing a metric. The cluster labels may vary across implementations
because of initialization and optimization. The code reports
within-cluster dispersion in each method’s own geometry; those values
are not directly comparable across geometries. If the purpose is
comparison on a common physical or standardized scale, compute the
dispersion of each partition in that common reference separately.

\
`g`` ``<-`` ``get_case``(``"G09"``)`\
`A`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g``$``x``)`\
`S`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``A``)`\
`T`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``S``$``u``[``,``1``:``3``,drop``=``FALSE``]``,``2``,``S``$``d``[``1``:``3``]``,``"*"``)`\
`lam`` ``<-`` ``S``$``d``[``1``:``3``]``^``2``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``A``)``-``1``)`\
`W`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``T``,``2``,`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``lam``)``,``"/"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``W``)``-`[`diag`](https://rdrr.io/r/base/diag.html)`(``3``)``)``)``<``1e-10``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``distance_correlation``=`[`cor`](https://rdrr.io/r/stats/cor.html)`(`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``T``)``)``,`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``W``)``)``)``)``)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``91``)``; ``a`` ``<-`` `[`kmeans`](https://rdrr.io/r/stats/kmeans.html)`(``T``,centers``=``3``,nstart``=``30``)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``91``)``; ``b`` ``<-`` `[`kmeans`](https://rdrr.io/r/stats/kmeans.html)`(``W``,centers``=``3``,nstart``=``30``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``a``$``cluster``,``b``$``cluster``)``)`

### Deriving the increase in within-cluster dispersion under merging

For a group of score vectors with centroid $`\bar t_g`$, its
within-group sum of squares is $`\sum_{i\in g}\|t_i-\bar t_g\|^2`$. If
groups $`A`$ and $`B`$ are merged, the new centroid is the size-weighted
average of the two old centroids. Expanding deviations from the new
centroid around each old centroid gives the exact additional sum of
squares

``` math
\Delta(A,B)=\frac{n_A n_B}{n_A+n_B}\|\bar t_A-\bar t_B\|^2.
```

The cross-terms vanish because the deviations from each old centroid sum
to zero. The identity explains the Ward minimum-variance criterion and
why group sizes matter in hierarchical agglomeration. Two pairs of
clusters with identical centroid separation need not have equal merging
costs. A pair of large groups incurs a greater increase in dispersion
than a pair of small groups at the same separation. It also explains why
a method based on a minimum interpoint distance may connect observations
differently: single linkage is not minimizing the same dispersion
increase. A hierarchy produced by Ward’s algorithm is not guaranteed to
give the globally optimal k-means partition at each possible cut,
because earlier agglomerations are not undone. This difference is useful
when discussing alternative solutions, rather than treating every
disagreement as an error.

For the Euclidean version of Ward’s method, use the distance convention
expected by the implementation. R’s `hclust` with `ward.D2` takes
Euclidean dissimilarities and internally uses the squared-distance
convention required for that method. Pre-squaring an ordinary Euclidean
distance vector would change the input and should not be done simply
because the formula contains squared distances. An arbitrary
non-Euclidean dissimilarity does not automatically admit a centroid
sum-of-squares interpretation. The dendrogram height also depends on the
particular algorithm and convention; it should not be copied into a
paper as the raw increase in within-cluster sum of squares without
verifying the implementation’s scaling.

A small independent verification of the identity uses two groups in the
first two coordinates of G09. The labels in this example specify an
arbitrary temporary partition, not a fitted clustering result. It is an
algebraic check that the change in sum of squares is accounted for by
the centroid difference.

\
`g`` ``<-`` ``get_case``(``"G09"``)``; ``z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g``$``x``)`\
`T`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)``$``u``[``,``1``:``2``,drop``=``FALSE``]`[`%*%`](https://rdrr.io/r/base/matmult.html)[`diag`](https://rdrr.io/r/base/diag.html)`(`[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)``$``d``[``1``:``2``]``)`\
`A`` ``<-`` ``T``[``1``:``12``,,drop``=``FALSE``]``; ``B`` ``<-`` ``T``[``13``:``32``,,drop``=``FALSE``]`\
`ss`` ``<-`` ``function``(``x``)`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``x``,``2``,`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``x``)``,``"-"``)``^``2``)`\
`actual`` ``<-`` ``ss``(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``,``B``)``)``-``ss``(``A``)``-``ss``(``B``)`\
`expected`` ``<-`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``A``)``*`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``B``)``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``A``)``+`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``B``)``)``*`[`sum`](https://rdrr.io/r/base/sum.html)`(``(`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``A``)``-`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``B``)``)``^``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``actual``-``expected``)``<``1e-10``)`

### Stability of clusters is conditional on the resampling target

A bootstrap analysis of clusters can either hold the PCA reference fixed
while resampling observations, or refit the PCA and clustering procedure
in every replicate. These answer different questions. Holding the
representation fixed isolates part of the variation attributable to
clustering; refitting includes uncertainty in preprocessing,
dimensionality if it is reselected, and the principal subspace. If
preprocessing is recomputed in each bootstrap fit, the resulting
coordinates can differ in scale and orientation. Comparing clustering
partitions through common observation identifiers avoids a requirement
that numeric cluster labels or component signs agree. A comparison of
centroids or direction-specific patterns, however, requires a common
metric and appropriate alignment. Repeated copies of the same
observation within a bootstrap sample are not additional independent
evaluation observations; use a defined rule for mapping results to the
original observation identifiers.

For a consensus matrix, each pair can be jointly eligible in a different
number of replicates. A pair that appears together in one replicate and
is always assigned to the same group has an estimated coassociation of
one, but very little support. Another pair with coassociation 0.95 based
on hundreds of jointly eligible replicates provides a different level of
evidence. The support matrix is therefore indispensable. When using
density-based clustering, a pair involving noise may be excluded from
the eligible denominator under the package’s convention. This convention
must be reported: treating all noise points as one cluster would make
unrelated unassigned observations appear associated. An absent pair with
zero eligible replicates has no estimated coassociation and should not
be rendered as zero similarity. Likewise, consensus values with
different supports do not necessarily form a positive semidefinite
kernel or a metric. A second clustering of the consensus matrix is a
separate analysis with its own assumptions and should not be presented
automatically as the original bootstrap result.

An observational study may discover a stable group whose members share a
site or instrument batch rather than a biological characteristic.
Stability does not distinguish measurement artifacts from meaningful
biological structure. Inspect group distributions across known metadata,
but remember that exploratory comparisons with many metadata variables
can yield apparent patterns by chance. A follow-up designed experiment
or an independent collection can evaluate a prespecified biological
interpretation. If clusters are subsequently named according to their
mean yield, this naming is descriptive of the fitted sample. It is not
evidence that cluster membership predicts yield in a future field
season. For that target, freeze a scientifically appropriate
representation and assignment rule, evaluate independent units and
report the rate of unassignable or ambiguous observations. Density-based
procedures may not expose a general new-observation assignment
interface; this limitation should be made explicit rather than treating
a fresh clustering of a new dataset as a prediction of the original
labels.

In a report comparing partitions, include the number of active
observations, the preprocessing, component indices, metric, method,
parameters, number of groups and noise treatment. Where two partitions
are compared on common rows, record the intersection size and the
handling of unassigned observations. The adjusted Rand index is
invariant to relabeling, but its value depends on which observations are
included and on the partitions of those observations. A large agreement
on a small selected subset is not comparable to the same agreement on
the full dataset without disclosing coverage. For experimental designs,
a bootstrap resample of plots may be appropriate for one target and a
resample of blocks for another; neither is universally valid. These
details make the comparison interpretable and reproducible, while
leaving the biological meaning of the groups open to independent
scientific evaluation.

### Assignment uncertainty versus boundary uncertainty

In a Gaussian mixture, a fitted posterior membership probability
describes the conditional allocation of a row under the estimated model
and mixture weights. It is not an interval measuring uncertainty in the
estimated population parameters. For a fuzzy partition, the membership
values solve a different optimization problem and need not have a
probability interpretation at all. In both cases a row with similar
memberships in two groups merits an ambiguous description rather than an
automatic biological label. A bootstrap experiment can examine how the
estimated memberships vary after refitting, but this requires a
correspondence rule for the clusters and an explicit treatment of
missing or split groups. Aligning only by the most frequent label may
hide genuine changes in the partition. For visualization, show the
estimated membership and the assigned group separately, and use a
scientifically justified rule if an uncertain assignment must be
excluded from subsequent decision making. Record the number of excluded
rows, their identifiers and the threshold sensitivity; a threshold
should not be chosen merely to increase the reported agreement with
known labels.

The independent complementary reference for G09 confirms that the three
whitened score columns have an identity sample covariance to numerical
rounding. The Pearson correlation between all pair distances before and
after whitening is approximately 0.99687 for this particular example; a
high global association does not imply identical distances or
partitions. The Ward merging identity gives a dispersion increment of
approximately 2.57972 for the specified two temporary groups, with
agreement to rounding between the centroid expression and direct
calculation. The groups are arbitrary subsets for checking the identity,
not results of a fitted hierarchy.

## References

Ester, Martin, Hans-Peter Kriegel, Jörg Sander, and Xiaowei Xu. 1996. “A
Density-Based Algorithm for Discovering Clusters in Large Spatial
Databases with Noise.” *Proceedings of the Second International
Conference on Knowledge Discovery and Data Mining*, 226–31.

Hennig, Christian. 2007. “Cluster-Wise Assessment of Cluster Stability.”
*Computational Statistics and Data Analysis* 52 (1): 258–71.
<https://doi.org/10.1016/j.csda.2006.11.025>.

Hubert, Lawrence, and Phipps Arabie. 1985. “Comparing Partitions.”
*Journal of Classification* 2: 193–218.
<https://doi.org/10.1007/BF01908075>.

Rousseeuw, Peter J. 1987. “Silhouettes: A Graphical Aid to the
Interpretation and Validation of Cluster Analysis.” *Journal of
Computational and Applied Mathematics* 20: 53–65.
<https://doi.org/10.1016/0377-0427(87)90125-7>.
