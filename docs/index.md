# pcaLab

**pcaLab** is an R framework for teaching, fitting, validating,
interpreting, comparing, and reporting **principal component analysis**
and its advanced variants — robust, sparse, kernel, generalized,
compositional, functional, dynamic, multilevel, multiblock, randomized,
and streaming PCA.

[Documentation site](https://wep69.github.io/pcaLab/) · [Function
reference](https://wep69.github.io/pcaLab/reference/) ·
[Articles](https://wep69.github.io/pcaLab/articles/) ·
[Changelog](https://wep69.github.io/pcaLab/news/)

[![GitHub
release](https://img.shields.io/github/v/release/wep69/pcaLab?label=version)](https://github.com/wep69/pcaLab/releases)
· **License:** GPL-3 · **Requires:** R ≥ 4.2 · pure R, no compilation \*
**Checks:** `R CMD check --as-cran` and win-builder (Windows, R 4.6.2):
**0 ERROR, 0 WARNING**, with the 2 expected NOTEs (new submission;
documented PSOCK worker assignments)

------------------------------------------------------------------------

## Why pcaLab

Most PCA tools stop at “run it and plot it”. pcaLab treats a PCA result
as a claim that has to survive scrutiny:

- the **geometry** is exposed (loadings, eigenvalues, scores,
  reconstruction, projection), not hidden;
- **dimensionality** is a model-selection decision with several criteria
  shown side by side, not a single unquestioned rule;
- **inference** is explicit — permutation tests, bootstrap uncertainty,
  subspace stability — and is kept separate from descriptive geometry;
- **advanced families** (robust, sparse, kernel, GLM, functional,
  multilevel…) are not conflated: each engine keeps its own contract and
  diagnostics;
- **reporting** is reproducible: publication figures, tables, and a
  report file from the same fitted object.

------------------------------------------------------------------------

## Installation

pcaLab is distributed as an R source package. Install R ≥ 4.2 first;
nothing needs compiling.

### Recommended: `remotes`

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"remotes"``)`\
`remotes``::``install_github``(``"wep69/pcaLab"``)`

### Other ways to install

**With `pak`** (faster resolver):

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"pak"``)`\
`pak``::`[`pak`](https://pak.r-lib.org/reference/pak.html)`(``"wep69/pcaLab"``)`

**With `devtools`**:

\
`devtools``::`[`install_github`](https://devtools.r-lib.org/reference/install-deprecated.html)`(``"wep69/pcaLab"``)`

**From a release tarball** (pinned version, no git): download
`pcaLab_<version>.tar.gz` from the [Releases
page](https://github.com/wep69/pcaLab/releases) and install it locally:

\
`remotes``::``install_local``(``"path/to/pcaLab_<version>.tar.gz"``)`

**From a local clone**:

``` sh
git clone https://github.com/wep69/pcaLab.git
R CMD INSTALL pcaLab
```

**From a local source directory or tarball** you already have:

\
`remotes``::``install_local``(``"path/to/pcaLab"``)``          ``# directory`\
`remotes``::``install_local``(``"path/to/pcaLab_<version>.tar.gz"``)``  ``# tarball`

**Including the vignettes** (adds build time, gives you the 40 chapters
offline):

\
`remotes``::``install_github``(``"wep69/pcaLab"``, build_vignettes ``=`` ``TRUE``)`

### Optional engines

The classical engine needs nothing beyond R. Advanced engines are
optional and are reported by
[`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md);
install only what you use:

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"ggplot2"``, ``"plotly"``, ``"shiny"``, ``"mclust"``, ``"dbscan"``,`\
`                   ``"e1071"``, ``"cluster"``, ``"emmeans"``, ``"lme4"``, ``"irlba"``,`\
`                   ``"sparsepca"``, ``"rospca"``, ``"cellWise"``, ``"corpcor"``,`\
`                   ``"logisticPCA"``, ``"glmpca"``, ``"tourr"``, ``"MFPCA"``)``)`

------------------------------------------------------------------------

## Five self-contained examples

Every block below is complete: it creates its own data, runs in a few
seconds, and needs only `pcaLab` (plots additionally need `ggplot2`).
Copy any block into a fresh R session.

### 1. Fit a PCA and read the variance

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
\
`ex``  ``<-`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``42``)``   ``# 72 plots x 7 traits, 6 treatments`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``ex``$``data``, scale ``=`` ``TRUE``, ncomp ``=`` ``5``)`\
\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)``   ``# eigenvalues, explained variance, cumulative variance`\
`# component eigenvalue   variance cumulative`\
`#       PC1 4.61358684 0.65908383  0.6590838`\
`#       PC2 1.85951740 0.26564534  0.9247292`\
`#       PC3 0.15780939 0.02254420  0.9472734`

### 2. How many components should be retained?

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
\
`ex``  ``<-`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``42``)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``ex``$``data``, scale ``=`` ``TRUE``, ncomp ``=`` ``5``)`\
\
`sel`` ``<-`` `[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``fit``, methods ``=`` ``"all"``, nperm ``=`` ``99``, nboot ``=`` ``50``, seed ``=`` ``42``)`\
`sel``$``recommendations``   ``# suggested k for each criterion`\
`sel``$``consensus``         ``# transparent summary across criteria`\
`sel``$``caution``           ``# what the consensus does and does not mean`

Nine criteria disagree on purpose — scree suggests 3, most others
suggest 2. `sel$disagreement_range` reports the span, and `pcaLab` never
hides it behind a single number.

### 3. Is the structure real? Permutation inference

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
\
`ex``  ``<-`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``42``)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``ex``$``data``, scale ``=`` ``TRUE``, ncomp ``=`` ``5``)`\
\
`tst`` ``<-`` `[`pca_test`](https://wep69.github.io/pcaLab/reference/pca_test.md)`(``fit``, nperm ``=`` ``199``, variable_tests ``=`` ``FALSE``, seed ``=`` ``42``)`\
`tst``$``global``   ``# Psi and Phi statistics with Monte Carlo p-values`\
`tst``$``axes``     ``# which components carry structure`

[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md)
permutes columns to build the null distribution; p-values use the
`(b + 1)/(B + 1)` convention, so they are never exactly zero.

### 4. How stable is the solution? Bootstrap

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
\
`ex``  ``<-`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``42``)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``ex``$``data``, scale ``=`` ``TRUE``, ncomp ``=`` ``5``)`\
\
`boot`` ``<-`` `[`pca_boot`](https://wep69.github.io/pcaLab/reference/pca_boot.md)`(``fit``, nboot ``=`` ``199``, seed ``=`` ``42``)`\
`boot``$``eigenvalue_ci``   ``# percentile intervals per component`\
`boot``$``sign_stability``  ``# how often each loading keeps its sign`

Bootstrap components are matched and reoriented before being summarized,
so an eigenvector that flips sign does not fake instability. The
documentation states that the intervals are approximations: a
calibration study measured conditional coverage of 0.932–0.985 for a
nominal 95 %.

### 5. A designed experiment: PCA of treatment means

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
\
`ex`` ``<-`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``42``)`\
\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``ex``$``data``,`\
`              observation_id ``=`` ``ex``$``metadata``$``plot``,`\
`              metadata ``=`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id ``=`` ``ex``$``metadata``$``plot``,`\
`                                    treatment ``=`` ``ex``$``metadata``$``treatment``,`\
`                                    block ``=`` ``ex``$``metadata``$``block``)``)`\
`g``     ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"treatment"``, block ``=`` ``"block"``, design ``=`` ``"RCBD"``)`\
`means`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level ``=`` ``"means"``, ncomp ``=`` ``2``)`\
\
[`summary`](https://rdrr.io/r/base/summary.html)`(``means``)`\
[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``means``)``   ``# one score per treatment, not per plot`

The same design object supports `level = "individual"`,
`"weighted_means"` and `"adjusted_means"` (with
`formula = ~ treatment + block`), so the unit of analysis is a declared
decision rather than an accident.

------------------------------------------------------------------------

## What the package covers

| Area | Functions |
|----|----|
| Classical and data contracts | [`pca_fit()`](https://wep69.github.io/pcaLab/reference/pca_fit.md), [`pca_data()`](https://wep69.github.io/pcaLab/reference/pca_data.md), [`pca_validate_data()`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md), [`pca_design()`](https://wep69.github.io/pcaLab/reference/pca_design.md), [`pca_validate_design()`](https://wep69.github.io/pcaLab/reference/pca_validate_design.md) |
| Dimensionality | [`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md) (scree, cumulative, Kaiser, broken-stick, parallel, permutation, RMT, CV, stability, PPCA-BIC) |
| Inference | [`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md), [`pca_associate()`](https://wep69.github.io/pcaLab/reference/pca_associate.md), [`pca_stability()`](https://wep69.github.io/pcaLab/reference/pca_stability.md) |
| Bootstrap | [`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md), [`pca_boot_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md), [`pca_boot_oc()`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md), [`pca_boot_cluster()`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md) |
| Experimental PCA | [`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md), [`pca_aggregate()`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md), [`pca_adjusted_means()`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md), [`pca_asca()`](https://wep69.github.io/pcaLab/reference/pca_asca.md), [`pca_multiblock()`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md) |
| Clustering on scores | [`pca_cluster()`](https://wep69.github.io/pcaLab/reference/pca_cluster.md), [`pca_cluster_hierarchical()`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md), [`pca_cluster_partition()`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md), [`pca_cluster_density()`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md), [`pca_cluster_probabilistic()`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md), [`pca_cluster_fuzzy()`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md) |
| Graphics and export | [`pca_plot()`](https://wep69.github.io/pcaLab/reference/pca_plot.md), [`pca_plot_experiment()`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md), [`pca_plot_3d()`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md), [`pca_export_figure()`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md), [`pca_table()`](https://wep69.github.io/pcaLab/reference/pca_table.md), [`pca_report()`](https://wep69.github.io/pcaLab/reference/pca_report.md) |
| Teaching | `pca_teach_*()`, [`pca_teach_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md), [`pca_explorer_app()`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md), [`pca_tour()`](https://wep69.github.io/pcaLab/reference/pca_tour.md) |

117 exported functions. All engines share one `pca_fit` object, so
downstream code does not change when the engine does.

------------------------------------------------------------------------

## Documentation

- [Documentation site](https://wep69.github.io/pcaLab/) — function
  reference and the 40 articles (vignettes).
- Offline: after `install.packages(...)` with vignettes, use
  `browseVignettes("pcaLab")`.
- Each article states its own conventions: the code is **illustrative**
  and is not evaluated when the site is built; fragments that depend on
  objects defined in the surrounding text are labelled as such.

------------------------------------------------------------------------

## Validation

- 1645 unit tests (0 failures, 3 explicit opt-in skips).
- 117 documented example topics, all running in `R CMD check`.
- Continuous check on Windows with R-release (win-builder) and local
  `R CMD check --as-cran`.
- The remaining NOTEs are documented in `cran-comments.md` and are not
  defects: the new-submission note and the deliberate PSOCK worker
  assignments.

------------------------------------------------------------------------

## Citation

\
[`citation`](https://rdrr.io/r/utils/citation.html)`(``"pcaLab"``)`

Pereira, W. E. (2026). *pcaLab: Teaching, Inference, Robustness, and
Advanced Principal Component Analysis*. R package.

## License

GPL-3. See the [license
file](https://github.com/wep69/pcaLab/blob/main/LICENSE).
