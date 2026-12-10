# Beyond Ordinary Euclidean PCA: Kernel, Nonlinear, Logistic, GLM, Compositional, Functional, Dynamic, and Multilevel PCA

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

## Beyond Ordinary Euclidean PCA: Kernel, Nonlinear, Logistic, GLM, Compositional, Functional, Dynamic, and Multilevel PCA

**Package:** `pcaLab`\
**Target version:** `0.8.0.9009` (source candidate; R execution pending)
**Role in the vignette system:** Methods required when the structure is
curved, the response is discrete, the variables are compositional,
observations are functions, time ordering matters, or repeated
measurements mix within- and between-unit variation.

> This source is intentionally instructional. It is not precompiled
> here. Code that requires an optional backend is guarded in the
> examples or should be run only after
> [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)
> confirms availability.

### Visual summary

![Beyond ordinary Euclidean PCA: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_06.svg)

Beyond ordinary Euclidean PCA: scientific teaching infographic, diagram
and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Learning objectives

The reader will learn to:

1.  recognize when linear covariance PCA is inadequate;
2.  fit and interpret kernel PCA without pretending kernel axes have
    ordinary-variable PVE semantics;
3.  understand the role and limitations of inverse nonlinear PCA;
4.  use logistic PCA for binary matrices;
5.  use GLM-PCA for count-like exponential-family data;
6.  use log-ratio geometry for compositional data and handle zeros
    explicitly;
7.  treat curves as functional observations with FPCA;
8.  represent lagged multivariate processes with dynamic PCA;
9.  separate within-unit and between-unit covariance with multilevel
    PCA;
10. avoid transferring ordinary-Gaussian PCA diagnostics and rank rules
    to incompatible geometries.

### Scope and relationship to the other vignettes

This vignette is intentionally focused. It develops the topics below in
depth and avoids reproducing material assigned to other blocks.

**Developed here:** Methods required when the structure is curved, the
response is discrete, the variables are compositional, observations are
functions, time ordering matters, or repeated measurements mix within-
and between-unit variation.

**Not developed here:** Designed multivariate experiments, multiblock
integration, and streaming updates are handled in
`07-structured-experimental-streaming-pca.Rmd`.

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

## Part I. Nonlinear and generalized component methods

### 28. Kernel PCA: when the important structure is curved

Create a nonlinear simulation:

\
`sim_nonlin`` ``<-`` `[`pca_simulate`](https://wep69.github.io/pcaLab/reference/pca_simulate.md)`(`\
`  n ``=`` ``220``,`\
`  p ``=`` ``8``,`\
`  rank ``=`` ``2``,`\
`  noise ``=`` ``0.25``,`\
`  nonlinear ``=`` ``TRUE``,`\
`  seed ``=`` ``4001`\
`)`\
\
`Xnl`` ``<-`` ``sim_nonlin``$``data`

Classical PCA:

\
`fit_nl_linear`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``Xnl``,`\
`  method ``=`` ``"classical"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``3`\
`)`\
\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit_nl_linear``, type ``=`` ``"scores"``)`

RBF kernel PCA:

\
`fit_kpca`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``Xnl``,`\
`  method ``=`` ``"kernel"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``3``,`\
`  kernel ``=`` ``"rbf"`\
`)`\
\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``fit_kpca``,`\
`  type ``=`` ``"scores"``,`\
`  dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)`\
`)`

Polynomial kernel:

\
`fit_kpoly`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``Xnl``,`\
`  method ``=`` ``"kernel"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``3``,`\
`  kernel ``=`` ``"poly"``,`\
`  degree ``=`` ``2`\
`)`

#### Interpretation

Kernel PCA searches for linear structure in an implicit feature space,
which becomes nonlinear structure in the original measurement space.

Do not interpret kernel components using ordinary original-variable
loading arrows unless the engine explicitly defines an appropriate
pre-image or variable map. `pcaLab` therefore blocks ordinary loading
interpretations when they are not defined.

For kernel PCA, ordinary Gaussian covariance-PCA explained-variance
rules should also be used only when the engine exposes a valid
corresponding quantity.

------------------------------------------------------------------------

### 29. Inverse nonlinear PCA

When `pcaMethods` is available:

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"pcaMethods"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fit_nlpca`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`    ``Xnl``,`\
`    method ``=`` ``"nlpca"``,`\
`    center ``=`` ``TRUE``,`\
`    scale ``=`` ``TRUE``,`\
`    ncomp ``=`` ``2`\
`  ``)`\
\
`  ``fit_nlpca`\
`}`

#### Interpretation

Nonlinear PCA is not one uniquely defined method. Different algorithms
optimize different objectives. When reporting an NLPCA result, always
state the backend and optimization model rather than simply writing
“nonlinear PCA was used.”

------------------------------------------------------------------------

### 30. Logistic PCA for binary agronomic indicators

Suppose each plot is scored for presence or absence of 12 symptoms or
morphological states.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``4002``)`\
`n_bin`` ``<-`` ``120`\
`latent_bin`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_bin``)`\
\
`prob_bin`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(`\
`  `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``12``)``,`\
`  ``function``(``j``)`` ``{`\
`    `[`plogis`](https://rdrr.io/r/stats/Logistic.html)`(`\
`      ``-``0.5`` ``+`\
`      `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``1``, ``-``1.2``, ``1.2``)`` ``*`` ``latent_bin`` ``+`\
`      `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_bin``, sd ``=`` ``0.15``)`\
`    ``)`\
`  ``}`\
`)`\
\
`Xbin`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`  `[`rbinom`](https://rdrr.io/r/stats/Binomial.html)`(``n_bin`` ``*`` ``12``, ``1``, `[`as.vector`](https://rdrr.io/r/base/vector.html)`(``prob_bin``)``)``,`\
`  nrow ``=`` ``n_bin``,`\
`  ncol ``=`` ``12`\
`)`\
\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``Xbin``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"symptom_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``12``)``)`

Fit logistic PCA:

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"logisticPCA"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fit_logistic`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`    ``Xbin``,`\
`    method ``=`` ``"logistic"``,`\
`    ncomp ``=`` ``2``,`\
`    m ``=`` ``4`\
`  ``)`\
\
`  ``fit_logistic`\
`  `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit_logistic``, type ``=`` ``"scores"``)`\
`}`

Engine-specific rank selection:

\
`if`` ``(`[`exists`](https://rdrr.io/r/base/exists.html)`(``"fit_logistic"``)``)`` ``{`\
`  ``select_logistic`` ``<-`` `[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(`\
`    ``fit_logistic``,`\
`    methods ``=`` ``"engine_cv"``,`\
`    cv_folds ``=`` ``5``,`\
`    seed ``=`` ``4002`\
`  ``)`\
\
`  ``select_logistic``$``recommendations`\
`}`

#### Interpretation

Logistic PCA minimizes binomial-deviance-type loss in natural-parameter
geometry. The score variances stored for convenience must not be
interpreted as ordinary Gaussian PCA explained variance.

This is why `pcaLab` uses engine-specific validation instead of
automatically applying Kaiser, broken-stick, or Marchenko-Pastur rules
to logistic PCA.

------------------------------------------------------------------------

### 31. GLM-PCA for count-like multivariate data

Generate non-negative counts representing, for example, insect taxa
sampled from plots:

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``4003``)`\
`n_count`` ``<-`` ``100`\
`p_count`` ``<-`` ``16`\
`z_count`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_count``)`\
\
`eta`` ``<-`` `[`outer`](https://rdrr.io/r/base/outer.html)`(``z_count``, `[`seq`](https://rdrr.io/r/base/seq.html)`(``-``0.8``, ``0.8``, length.out ``=`` ``p_count``)``)`\
`eta`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``eta``, ``2``, `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``p_count``, ``0.5``, ``2.0``)``, ``"+"``)`\
`mu`` ``<-`` `[`exp`](https://rdrr.io/r/base/Log.html)`(``eta``)`\
\
`Xcount`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`  `[`rpois`](https://rdrr.io/r/stats/Poisson.html)`(``n_count`` ``*`` ``p_count``, lambda ``=`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(``mu``)``)``,`\
`  nrow ``=`` ``n_count``,`\
`  ncol ``=`` ``p_count`\
`)`\
\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``Xcount``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"taxon_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``p_count``)``)`

Poisson GLM-PCA:

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"glmpca"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fit_glmpca`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`    ``Xcount``,`\
`    method ``=`` ``"glmpca"``,`\
`    ncomp ``=`` ``2``,`\
`    fam ``=`` ``"poi"`\
`  ``)`\
\
`  ``fit_glmpca`\
`  `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit_glmpca``, type ``=`` ``"scores"``)`\
`}`

#### Interpretation

GLM-PCA works in exponential-family likelihood/deviance geometry.
Ordinary Gaussian PCA eigenvalue thresholds are not automatically valid.

For candidate ranks, use likelihood, deviance, predictive validation, or
method-specific criteria supported by the backend.

------------------------------------------------------------------------

## Part II. Data geometries that require specialized PCA

### 32. Compositional PCA: fractions are not ordinary Euclidean variables

Suppose a plant tissue sample is partitioned among six nutrient or
biochemical fractions that form a composition.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``5001``)`\
`comp_raw`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`  `[`rgamma`](https://rdrr.io/r/stats/GammaDist.html)`(``90`` ``*`` ``6``, shape ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``3``, ``4``, ``5``, ``2``, ``3``, ``4``)``, each ``=`` ``90``)``)``,`\
`  nrow ``=`` ``90``,`\
`  ncol ``=`` ``6`\
`)`\
\
`comp`` ``<-`` ``comp_raw`` ``/`` `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``comp_raw``)`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``comp``)`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"N"``, ``"P"``, ``"K"``, ``"Ca"``, ``"Mg"``, ``"other"``)`\
\
[`head`](https://rdrr.io/r/utils/head.html)`(``comp``)`\
[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``comp``)``[``1``:``5``]`

ILR PCA:

\
`fit_comp`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``comp``,`\
`  method ``=`` ``"compositional"``,`\
`  coordinate ``=`` ``"ilr"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``FALSE``,`\
`  ncomp ``=`` ``3`\
`)`\
\
`fit_comp`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit_comp``, type ``=`` ``"scores"``)`

Inspect part-level loading representation:

\
`fit_comp``$``extra``$``part_loadings`

CLR alternative:

\
`fit_comp_clr`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``comp``,`\
`  method ``=`` ``"compositional"``,`\
`  coordinate ``=`` ``"clr"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``FALSE``,`\
`  ncomp ``=`` ``3`\
`)`

#### 32.1 Zeros require explicit treatment

\
`comp_zero`` ``<-`` ``comp`\
`comp_zero``[``1``, ``1``]`` ``<-`` ``0`\
\
`# This will fail unless a pseudocount is supplied.`\
[`try`](https://rdrr.io/r/base/try.html)`(`\
`  `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`    ``comp_zero``,`\
`    method ``=`` ``"compositional"``,`\
`    coordinate ``=`` ``"ilr"`\
`  ``)`\
`)`

If a pseudocount has a scientific justification:

\
`fit_comp_pc`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``comp_zero``,`\
`  method ``=`` ``"compositional"``,`\
`  coordinate ``=`` ``"ilr"``,`\
`  pseudocount ``=`` ``1e-4``,`\
`  ncomp ``=`` ``3`\
`)`

#### Interpretation

Compositions carry relative information. Increasing one part necessarily
changes the relative shares of the others. Log-ratio coordinates respect
that geometry better than direct Euclidean PCA of raw percentages.

The pseudocount is part of the statistical model and must be reported.

------------------------------------------------------------------------

### 33. Functional PCA for spectral or growth curves

Construct smooth reflectance-like curves over wavelengths:

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``5002``)`\
`n_curve`` ``<-`` ``70`\
`wave`` ``<-`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``450``, ``900``, length.out ``=`` ``120``)`\
\
`curve_mat`` ``<-`` `[`t`](https://rdrr.io/r/base/t.html)`(`\
`  `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n_curve``)``,`\
`    ``function``(``i``)`` ``{`\
`      ``a1`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``1``, ``0.30``, ``0.04``)`\
`      ``a2`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``1``, ``0.18``, ``0.03``)`\
`      ``base`` ``<-`` ``0.15`` ``+`` ``0.00025`` ``*`` ``(``wave`` ``-`` ``450``)`\
`      ``peak1`` ``<-`` ``a1`` ``*`` `[`exp`](https://rdrr.io/r/base/Log.html)`(``-``0.5`` ``*`` ``(``(``wave`` ``-`` ``550``)`` ``/`` ``35``)``^``2``)`\
`      ``peak2`` ``<-`` ``a2`` ``*`` `[`exp`](https://rdrr.io/r/base/Log.html)`(``-``0.5`` ``*`` ``(``(``wave`` ``-`` ``720``)`` ``/`` ``55``)``^``2``)`\
`      ``base`` ``+`` ``peak1`` ``-`` ``peak2`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``wave``)``, sd ``=`` ``0.008``)`\
`    ``}``,`\
`    `[`numeric`](https://rdrr.io/r/base/numeric.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``wave``)``)`\
`  ``)`\
`)`\
\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``curve_mat``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"wl_"``, `[`round`](https://rdrr.io/r/base/Round.html)`(``wave``)``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``curve_mat``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"plot_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n_curve``)``)`

Dense-grid FPCA:

\
`fit_fpca`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``curve_mat``,`\
`  method ``=`` ``"functional"``,`\
`  grid ``=`` ``wave``,`\
`  smooth ``=`` ``TRUE``,`\
`  ncomp ``=`` ``4`\
`)`\
\
`fit_fpca`

Plot eigenfunctions:

\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``fit_fpca``,`\
`  type ``=`` ``"eigenfunctions"`\
`)`

Scores:

\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``fit_fpca``,`\
`  type ``=`` ``"scores"``,`\
`  dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)`\
`)`

#### Interpretation

Functional PCA treats each row as a curve rather than treating every
wavelength as an unrelated variable. The eigenfunctions describe
dominant modes of curve variation over the functional domain.

Inspect where an eigenfunction is positive or negative over wavelength,
but remember that the entire eigenfunction can be multiplied by -1
without changing the component.

------------------------------------------------------------------------

### 34. Dynamic PCA for lagged multivariate processes

Generate a daily environmental-physiology series:

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``5003``)`\
`ntime`` ``<-`` ``240`\
`tt`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``ntime``)`\
\
`Xtime`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  temperature ``=`` ``24`` ``+`` ``4`` ``*`` `[`sin`](https://rdrr.io/r/base/Trig.html)`(``2`` ``*`` ``pi`` ``*`` ``tt`` ``/`` ``30``)`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``ntime``, ``0``, ``0.8``)``,`\
`  vapor_deficit ``=`` ``1.4`` ``+`` ``0.5`` ``*`` `[`sin`](https://rdrr.io/r/base/Trig.html)`(``2`` ``*`` ``pi`` ``*`` ``(``tt`` ``-`` ``2``)`` ``/`` ``30``)`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``ntime``, ``0``, ``0.12``)``,`\
`  soil_moisture ``=`` ``0.28`` ``-`` ``0.04`` ``*`` `[`sin`](https://rdrr.io/r/base/Trig.html)`(``2`` ``*`` ``pi`` ``*`` ``(``tt`` ``-`` ``6``)`` ``/`` ``30``)`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``ntime``, ``0``, ``0.015``)``,`\
`  photosynthesis ``=`` ``18`` ``+`` ``2.0`` ``*`` `[`sin`](https://rdrr.io/r/base/Trig.html)`(``2`` ``*`` ``pi`` ``*`` ``(``tt`` ``-`` ``1``)`` ``/`` ``30``)`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``ntime``, ``0``, ``0.7``)`\
`)`

Dynamic PCA with lags 1, 2, and 3:

\
`fit_dyn`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``Xtime``,`\
`  method ``=`` ``"dynamic"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``4``,`\
`  lags ``=`` ``1``:``3``,`\
`  include_current ``=`` ``TRUE`\
`)`\
\
`fit_dyn`

Plot score trajectory:

\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``fit_dyn``,`\
`  type ``=`` ``"trajectory"``,`\
`  dims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)`\
`)`

Inspect lagged loadings:

\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit_dyn``,`\
`  type ``=`` ``"loadings"`\
`)`

#### Interpretation

A dynamic PCA component can combine current and lagged variables. For
example, a component may reflect high current temperature together with
high previous-day vapor deficit and delayed photosynthetic response.

Do not interpret lagged loadings as causal effects. They describe
covariance structure in a lag-embedded matrix.

------------------------------------------------------------------------

### 35. Multilevel PCA for repeated observations

Suppose 30 plants are measured on four occasions for five physiological
variables.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``5004``)`\
`subject`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"plant_"``, ``1``:``30``)``, each ``=`` ``4``)``)`\
`time_ml`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``:``3``, times ``=`` ``30``)`\
\
`between`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``, ``0``, ``1``)`\
`between_rep`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``between``, each ``=`` ``4``)`\
`within`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``time_ml``)``[``, ``1``]`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``time_ml``)``, ``0``, ``0.4``)`\
\
`Xml`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  height ``=`` ``100`` ``+`` ``10`` ``*`` ``between_rep`` ``+`` ``6`` ``*`` ``within`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``120``, ``0``, ``2``)``,`\
`  leaf_area ``=`` ``35`` ``+`` ``4`` ``*`` ``between_rep`` ``+`` ``5`` ``*`` ``within`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``120``, ``0``, ``1.5``)``,`\
`  chlorophyll ``=`` ``42`` ``+`` ``3`` ``*`` ``between_rep`` ``-`` ``2`` ``*`` ``within`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``120``, ``0``, ``1``)``,`\
`  photosynthesis ``=`` ``18`` ``+`` ``2`` ``*`` ``between_rep`` ``+`` ``1.8`` ``*`` ``within`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``120``, ``0``, ``0.8``)``,`\
`  conductance ``=`` ``0.35`` ``+`` ``0.03`` ``*`` ``between_rep`` ``-`` ``0.04`` ``*`` ``within`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``120``, ``0``, ``0.015``)`\
`)`

Within-subject PCA:

\
`fit_within`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``Xml``,`\
`  method ``=`` ``"multilevel"``,`\
`  subject ``=`` ``subject``,`\
`  level ``=`` ``"within"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``3`\
`)`

Between-subject PCA:

\
`fit_between`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`\
`  ``Xml``,`\
`  method ``=`` ``"multilevel"``,`\
`  subject ``=`` ``subject``,`\
`  level ``=`` ``"between"``,`\
`  center ``=`` ``TRUE``,`\
`  scale ``=`` ``TRUE``,`\
`  ncomp ``=`` ``3`\
`)`

Compare loadings:

\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(``fit_within``, type ``=`` ``"loadings"``)`\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(``fit_between``, type ``=`` ``"loadings"``)`

#### Interpretation

A variable relationship can differ between levels.

For example, plants that are taller on average may also have greater
mean leaf area between subjects, while within a given plant the
short-term change in chlorophyll may oppose the time trend in leaf area.

Ordinary PCA on all rows mixes those two covariance sources.

------------------------------------------------------------------------

### 62. Using ordinary PCA on binary or count matrices without thinking about geometry

Consider:

\
[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``method ``=`` ``"logistic"``)`\
[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``method ``=`` ``"glmpca"``)`

Do not automatically transfer Gaussian eigenvalue rules to generalized
PCA.

------------------------------------------------------------------------

### 63. Using ordinary PCA directly on compositions

Use:

\
[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``method ``=`` ``"compositional"``)`

and report the log-ratio coordinate system and any zero replacement.

------------------------------------------------------------------------

### 64. Treating time-lagged observations as independent columns without documenting the lag embedding

Use:

\
[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``method ``=`` ``"dynamic"``)`

and report `lags`, `include_current`, scaling, and the interpretation of
lagged variables.

------------------------------------------------------------------------

### 65. Mixing within-subject and between-subject covariance

Use:

\
[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``method ``=`` ``"multilevel"``, level ``=`` ``"within"``)`\
[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``method ``=`` ``"multilevel"``, level ``=`` ``"between"``)`

when repeated measures create distinct covariance levels.

------------------------------------------------------------------------

### Where to continue

Continue to `07-structured-experimental-streaming-pca.Rmd` for ASCA,
multiblock integration, and incremental PCA.

### Reproducibility note

The examples use package-generated or explicitly simulated teaching
data. They demonstrate workflow and interpretation, not empirical
evidence. For stochastic procedures, set and report a seed. For optional
engines, record backend versions with
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) and preserve
the preprocessing specification used to create the fitted object.

## Part III. Choosing a geometry before choosing a component method

### A common language for incompatible objectives

The word component has several meanings in this chapter. In a linear
covariance analysis it refers to an orthogonal direction in a vector
space with a specified inner product. In kernel PCA it refers to a
direction in a feature space induced by a kernel. In a generalized
linear component model the low-dimensional structure acts on a natural
parameter, for example the log odds of disease incidence. For functional
data an eigenfunction is a direction in a function space. These
constructions are related through low-dimensional representations, not
through a common definition of explained variance.

An agricultural research team can encounter all of these objects in the
same experiment. A spectral reflectance instrument returns a dense grid
of values; a disease assessment records presence or absence; an insect
survey returns counts; and a phenology record contains observations
repeated over time. If each table is forced into a standard covariance
PCA, the geometry is easy to compute, but it may not respect the
measurement mechanism. Conversely, using an advanced component engine
when ordinary PCA already addresses the problem can make validation
unnecessarily difficult. The useful starting question is what
constitutes a scientifically meaningful difference between two
observations.

Define the data representation before fitting. Let $`x_i`$ denote a
plot-level record, and let $`g(x_i)`$ be the representation in which
distances or losses are to be assessed. For a classical standardized
fit, $`g(x_i)=D^{-1}(x_i-\bar x)`$ with diagonal positive scale matrix
$`D`$. A log-ratio model uses a map that removes common proportional
scaling. A feature map $`\phi(x_i)`$ need not be known in coordinates if
its inner product is available. A generalized linear model does not
require the same squared Euclidean loss; it can compare observed
responses against predicted means using deviance. The question of what
has been preserved by a rank-two representation must be answered in the
space where it was defined.

This perspective is consistent with the discussion of PCA as a family of
related representations in Jolliffe and Cadima
([2016](#ref-JolliffeCadima2016)). In the package, method-specific
contracts constrain what can be interpreted. Check the engine name, the
retained dimensions, the preprocessing description and whether a
complete variance partition is defined before using generic tables or
graphs. A numerical value that has the appearance of an eigenvalue is
not sufficient evidence that a classical scree threshold is meaningful.

### Derivation of centered kernel coordinates

For a positive semidefinite kernel
$`k(x,y)=\langle\phi(x),\phi(y)\rangle`$, form the training Gram matrix
$`K_{ij}=k(x_i,x_j)`$. Write $`H=I_n-\mathbf 1\mathbf 1^\top/n`$. The
matrix of inner products between centered feature vectors is

``` math
K_c=HKH.
```

This follows by expanding the inner product between
$`\phi(x_i)-\bar\phi`$ and $`\phi(x_j)-\bar\phi`$. The first subtraction
removes the average over one feature vector, the second removes the
average over the other, and the final term restores the grand average.
In particular $`K_c\mathbf 1=0`$. Double centering is necessary even
when the original measurements were centered before applying a nonlinear
kernel. Centering input coordinates and centering mapped features are
different operations.

Suppose $`K_c u_h=\eta_hu_h`$ with $`u_h^\top u_h=1`$ and $`\eta_h>0`$.
The corresponding unit feature-space direction is

``` math
v_h=\eta_h^{-1/2}\sum_{i=1}^n u_{ih}(\phi(x_i)-\bar\phi).
```

Taking its squared norm gives $`u_h^\top K_cu_h/\eta_h=1`$. The vector
of training scores is $`K_cu_h/\sqrt{\eta_h}=\sqrt{\eta_h}u_h`$. With
sample normalization, the feature covariance eigenvalue is
$`\eta_h/(n-1)`$. These are the conventions of the internal kernel
engine of pcaLab. The derivation of nonlinear component analysis as a
kernel eigenproblem is treated by Scholkopf et al.
([1998](#ref-Scholkopf1998)).

For a new observation $`x_*`$, calculate $`k_{*i}=k(x_*,x_i)`$. Center
against the stored training feature mean, not against a batch of new
observations. The centered row is

``` math
k_{*i}^{c}=k_{*i}-\frac1n\sum_j k_{ji}-\frac1n\sum_j k_{*j}+\frac1{n^2}\sum_{j,l}k_{jl}.
```

The new coordinate is $`t_{*h}=\sum_i k_{*i}^{c}u_{ih}/\sqrt{\eta_h}`$.
This recipe yields identical coordinates for a new row whether it is
supplied alone or in a batch, up to numerical tolerance. Recomputing the
kernel mean using the combined training and test rows would produce a
different fitted representation. A pre-image in original measurement
space generally does not have a unique solution. The current internal
engine has no ordinary variable loading matrix. Therefore loading signs,
classical contributions and a conventional correlation circle should not
be manufactured from the dual coefficients.

The RBF kernel in the implementation is $`\exp(-\sigma\|x-y\|^2)`$. A
common alternative notation writes $`\exp(-\|x-y\|^2/(2\ell^2))`$ with
length scale $`\ell`$. Thus $`\sigma=1/(2\ell^2)`$. Reporting only a
number called bandwidth without identifying the parameterization is
ambiguous. If sigma is omitted, the internal implementation sets it from
the median positive training pair distance. A very small sigma makes
similarities almost constant, so after centering the Gram matrix can
have very small nonzero eigenvalues. A very large sigma makes distinct
training observations nearly orthogonal, which can allocate variation
across many weakly identified feature directions. Neither extreme
establishes scientific usefulness. Evaluate a grid fixed before
inspecting labels and consider sensitivity to variable scaling. For very
large samples, forming and decomposing the dense Gram matrix can be
expensive; do not describe this engine as a scalable approximation
without a measured benchmark.

### Case A. A closed curve and the meaning of kernel variance

The first independent reference uses 90 equally spaced angles
$`\theta_i=2\pi(i-1)/90`$, with measurements
$`(\cos\theta_i,\sin\theta_i,0.4\cos(2\theta_i))`$. They are
dimensionless constructed values, not observed plant phenotypes. With
sigma 0.5, the first two eigenvalues of the centered Gram matrix explain
70.9943 percent of its positive feature-space scatter (round-off in the
remaining spectrum is negligible). The smallest computed eigenvalue is
approximately minus $`3.5\times10^{-15}`$, a numerical artifact rather
than a materially negative eigenvalue. The plotted coordinates are not
ordinary-variable scores; the color encodes the known generating angle
only for illustration. Since the structure is cyclic, one should not
assume that a single monotone latent axis suffices. A two-dimensional
display can preserve ordering around a loop without providing an
interpretable scalar physiological gradient.

![RBF kernel coordinates. A deterministic closed curve, RBF sigma=0.5;
coordinates are feature-space scores. Independent Python reference; not
executed in pcaLab.](figuresR04/v06-01.svg)

RBF kernel coordinates. A deterministic closed curve, RBF sigma=0.5;
coordinates are feature-space scores. Independent Python reference; not
executed in pcaLab.

The following R recipe constructs the same matrix and verifies the
training centering identity independently with base R. The separate
fitted engine uses explicitly unscaled input so the sigma parameter is
comparable to the reference. The expected numerical check is a
comparison of feature eigenvalues, not of individual signed
eigenvectors; the first two directions may rotate when their eigenvalues
are tied.

\
`theta`` ``<-`` ``2``*``pi``*``(``0``:``89``)``/``90`\
`x_curve`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``theta``)``, `[`sin`](https://rdrr.io/r/base/Trig.html)`(``theta``)``, ``.4``*`[`cos`](https://rdrr.io/r/base/Trig.html)`(``2``*``theta``)``)`\
`K`` ``<-`` `[`exp`](https://rdrr.io/r/base/Log.html)`(``-``.5``*`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``x_curve``)``)``^``2``)`\
`H`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``90``)``-`[`matrix`](https://rdrr.io/r/base/matrix.html)`(``1``/``90``,``90``,``90``)`\
`Kc`` ``<-`` ``H`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``K`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``H`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``Kc``)``)``)`` ``<`` ``1e-10``)`\
`e`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``Kc``, symmetric``=``TRUE``, only.values``=``TRUE``)``$``values`\
[`sum`](https://rdrr.io/r/base/sum.html)`(``e``[``1``:``2``]``)``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``e``)`\
`f_curve`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x_curve``, method``=``"kernel"``, kernel``=``"rbf"``, sigma``=``.5``,`\
`                   center``=``FALSE``, scale``=``FALSE``, ncomp``=``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``f_curve``$``eigenvalues``)``,``e``[``1``:``2``]``/``89``,`\
`                           tolerance``=``1e-8``)``)``)`

The scientific use of a kernel embedding requires more than an
attractive arrangement of points. In a remote sensing application, an
embedding could be tested against a held-out region or season, with all
transformations estimated from training samples. One could assess
neighborhood recovery or a downstream prediction loss defined before
fitting. Labels should not be used to select the kernel and then
described as independent corroboration. If two methods do not provide a
common prediction map, a direct comparison of their feature-space
variance fractions is meaningless. Record when a candidate is ineligible
for the planned validation rather than substituting an unrelated
statistic.

### Case B. Binary and count loss on the response scale

A disease incidence vector contains zeros and ones. Using a Euclidean
reconstruction can generate negative fitted incidence or values
exceeding one. In a Bernoulli latent model the conditional mean is
instead $`p_{ij}=\{1+\exp(-\eta_{ij})\}^{-1}`$. One possible low-rank
natural-parameter model is $`\eta_{ij}=\mu_j+a_i^\top b_j`$. This
equation describes a model family, not an assertion that every logistic
PCA engine optimizes exactly the same parameterization. A binomial
deviance calculation with binary observations is

``` math
D_B=-2\sum_{i,j}\{x_{ij}\log p_{ij}+(1-x_{ij})\log(1-p_{ij})\},
```

where a zero times a logarithm is interpreted by continuity. For four
entries $`(1,0,1,0)`$ and fitted probabilities $`(.8,.2,.6,.4)`$, the
deviance is $`-2\log(.8\times.8\times.6\times.6)`$, approximately 2.936.
Replacing the fit by a constant probability 0.5 gives $`-8\log(.5)`$,
approximately 5.545. The smaller deviance describes improved agreement
for those four entries, not a test of a population treatment effect. If
the same entries were used to choose the rank, report this as training
deviance. A separate set of observations is needed for prospective
evaluation. Calibration is important as well: an apparently good
separation in latent space does not establish that a predicted
probability of disease is well calibrated.

A count response requires a different representation. A Poisson model
uses $`\mu_{ij}=\exp(\eta_{ij})`$ and loss

``` math
D_P=2\sum_{i,j}\{x_{ij}\log(x_{ij}/\mu_{ij})-(x_{ij}-\mu_{ij})\}.
```

The term containing the logarithm is zero when the count is zero. If
counts are collected for different observation efforts, a log effort
offset may be needed: a trap left for twice as long is expected to catch
more insects even if the rate is unchanged. Raw counts and rates answer
different questions. For Poisson observations, the variance equals the
mean conditional on the model. Overdispersion, excess zeros and
between-plot heterogeneity can contradict this assumption. A negative
binomial candidate may address overdispersion but cannot automatically
correct an incorrect sampling unit or an unrecorded offset. Explicitly
justify the family and retain the backend’s convergence and deviance
messages.

The package logistic engine delegates to logisticPCA and stores its
loading and score quantities directly. Its score variances are
descriptive, not an ordinary covariance partition. The GLM-PCA wrapper
transposes the observation-by-variable matrix for its backend and
restores the output orientation. It deliberately stops direct
factor-score projection of arbitrary new rows. This is an important
restriction: a pipeline that needs prospective coordinates cannot
silently refit a GLM-PCA with the test rows and claim an out-of-sample
result. A suitable latent-score estimation procedure must be specified
separately. The guarded examples earlier in the chapter demonstrate
fitting; they do not prove that predictive validation is available for
every engine.

\
`y`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``,``1``,``0``)``; ``pr`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``.8``,``.2``,``.6``,``.4``)`\
`bernoulli_deviance`` ``<-`` ``function``(``y``,``p``)`` ``-``2``*`[`sum`](https://rdrr.io/r/base/sum.html)`(`[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(``y``==``1``,`[`log`](https://rdrr.io/r/base/Log.html)`(``p``)``,`[`log1p`](https://rdrr.io/r/base/Log.html)`(``-``p``)``)``)`\
`bernoulli_deviance``(``y``,``pr``)`\
`bernoulli_deviance``(``y``,`[`rep`](https://rdrr.io/r/base/rep.html)`(``.5``,``4``)``)`\
`z`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``,``4``,``7``)``; ``mu`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``.5``,``1``,``3``,``6``)`\
`terms`` ``<-`` ``mu``-``z`\
`idx`` ``<-`` ``z``>``0`\
`terms``[``idx``]`` ``<-`` ``terms``[``idx``]``+``z``[``idx``]``*`[`log`](https://rdrr.io/r/base/Log.html)`(``z``[``idx``]``/``mu``[``idx``]``)`\
`2``*`[`sum`](https://rdrr.io/r/base/sum.html)`(``terms``)`

A defensible agricultural application could study joint symptom patterns
across plots while maintaining a separate disease severity response. If
severity is ordinal rather than binary, reducing it to presence versus
absence discards information and changes the question. Specify the
threshold and explain its biological meaning. The same caution applies
when insect counts are converted to presence or absence to simplify a
model: rare taxa are downweighted in one sense, but abundance
differences are then unavailable. Use the actual support of the measured
outcome, not the numerical storage type, to choose the model. For
example a column of integer-coded cultivar labels is categorical
metadata, not a count response.

### Case C. Relative nutrients, trajectories and curves

#### Log-ratio geometry and closure

A composition is a vector of positive parts whose relevant information
is relative. Multiplying all parts in a row by the same positive
constant does not change that information. Aitchison’s log-contrast
approach addresses this geometry ([Aitchison 1983](#ref-Aitchison1983)).
For $`p`$ parts, define the geometric mean $`g(x)=(\prod_j x_j)^{1/p}`$.
The centered log-ratio is

``` math
\operatorname{clr}(x)_j=\log(x_j/g(x)),\qquad \sum_j\operatorname{clr}(x)_j=0.
```

The clr vector lies in a $`(p-1)`$-dimensional subspace. Let $`Q`$ have
$`p-1`$ orthonormal columns spanning the orthogonal complement of the
vector of ones. The isometric log-ratio coordinates are
$`Q^\top\operatorname{clr}(x)`$. Then for any two compositions $`x,y`$,

``` math
\|Q^\top[\operatorname{clr}(x)-\operatorname{clr}(y)]\|^2=\|\operatorname{clr}(x)-\operatorname{clr}(y)\|^2.
```

The equality follows because the clr difference belongs to the column
space of $`Q`$. It establishes why unscaled ILR and CLR analysis can
preserve the same relative geometry. The axes need not agree
individually in their original coordinate representations. Scaling each
ILR coordinate to unit variance, however, changes the metric and can
make conclusions depend on the chosen basis. In pcaLab the compositional
fit supports a Helmert-based ILR representation or CLR, caps the
meaningful CLR rank at $`p-1`$, and requires explicit handling of zero
parts. A pseudocount added on the original measurement scale before
closure has a different relative impact on rows with different totals.
It is not a neutral device. A nondetect, a sampling zero and a
structural zero should not be treated as interchangeable just to make
logarithms finite.

The independent example G07 closes five measured nutrients to a sum of
one purely to illustrate log-ratio distances. It does not establish that
those five nutrients form an exhaustive plant-tissue composition. The
closed-share Euclidean distances and clr distances are not the same
metric. The numerical clr rank is four and ILR preserves the clr pair
distances within $`3.4\times10^{-16}`$ in this example. A researcher
interested in absolute nutrient concentrations should keep the original
concentrations and use a suitable standardization instead of closure. If
total nutrient quantity is scientifically relevant, a separate total or
scale measure may be retained as supplementary information rather than
lost inadvertently.

![Log-ratio distance versus closed-share distance. Constructed closure
of five measured nutrients, used only to illustrate ratios; not a claim
of exhaustive composition. Independent Python reference; not executed in
pcaLab.](figuresR04/v06-02.svg)

Log-ratio distance versus closed-share distance. Constructed closure of
five measured nutrients, used only to illustrate ratios; not a claim of
exhaustive composition. Independent Python reference; not executed in
pcaLab.

\
`case`` ``<-`` ``get_case``(``"G07"``)``; ``x`` ``<-`` ``case``$``x`\
`closed`` ``<-`` ``x``/`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``x``)`\
`logx`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``closed``)``; ``clr`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``logx``,``1``,`[`rowMeans`](https://rdrr.io/r/base/colSums.html)`(``logx``)``,``"-"``)`\
`Q`` ``<-`` `[`qr.Q`](https://rdrr.io/r/base/qraux.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(`[`contr.helmert`](https://rdrr.io/r/stats/contrast.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``x``)``)``)``)`\
`ilr`` ``<-`` ``clr`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``Q`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``clr``)``)``-`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``ilr``)``)``)``)``<``1e-10``)`\
`f_rel`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``closed``,method``=``"compositional"``,coordinate``=``"ilr"``,`\
`                 center``=``TRUE``,scale``=``FALSE``,ncomp``=``3``)`

#### The repeated-measurement decomposition

In G06, a plot is observed at five occasions. Let $`x_{it}`$ be a vector
at occasion $`t`$ on plot $`i`$, and $`\bar x_i`$ the plot mean. A
common-metric within-plot deviation is $`w_{it}=x_{it}-\bar x_i`$. A
between-plot deviation is $`b_i=\bar x_i-\bar x`$. Expanding the
cross-product of the sum gives

``` math
\sum_{i,t}(x_{it}-\bar x)(x_{it}-\bar x)^\top =\sum_{i,t}w_{it}w_{it}^\top+\sum_i n_i b_ib_i^\top.
```

The cross-terms vanish because the within-plot deviations sum to zero
for each plot. The equality holds on a common fixed scale, before
independently standardizing the within and between matrices. On the
globally standardized G06 metric, the within scatter accounts for
31.6327 percent of total scatter and the replicated between scatter
68.3673 percent. These percentages describe synthetic measurements, not
an estimate of population variance components. The `multilevel` engine
in this package constructs a row for every original observation for the
between representation. A plot observed more often therefore receives
more row weight in the between analysis. An equal-weight PCA of plot
means is a separate estimand. Neither describes a covariance model for
repeated residuals.

![Within and between plot scatter. Common standardized G06 metric.
Repeated observations are not independent plots. Independent Python
reference; not executed in pcaLab.](figuresR04/v06-03.svg)

Within and between plot scatter. Common standardized G06 metric.
Repeated observations are not independent plots. Independent Python
reference; not executed in pcaLab.

The time axis is a second structure. In a dynamic PCA the lag-embedded
row at occasion $`t`$ can be written
$`(x_t^\top,x_{t-1}^\top,\ldots,x_{t-L}^\top)^\top`$. For contiguous
observations on a single trajectory, the first $`L`$ rows are
unavailable as full lag histories. In the current package implementation
the lag engine works on the supplied ordered matrix; it does not group
by plot or inspect sampling times. Concatenating the last observation of
one plot with the first observation of another creates an artificial
transition. Sorting all rows by day also mixes plot histories. Build lag
vectors separately within each unit, verify time spacing, and retain the
target observation ID. A lag of one record need not correspond to a
common number of days when the sampling schedule is irregular. If the
goal is forecasting, split the raw time series before constructing
training and test features, and ensure that no future measurement enters
a training lag vector. Overlapping windows make random row-level
validation particularly misleading.

![One plot through time. Observed order for one synthetic plot; no
cross-plot lag pairs. Independent Python reference; not executed in
pcaLab.](figuresR04/v06-04.svg)

One plot through time. Observed order for one synthetic plot; no
cross-plot lag pairs. Independent Python reference; not executed in
pcaLab.

\
`g`` ``<-`` ``get_case``(``"G06"``)`\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g``$``x``)`\
`m`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``z``,``g``$``data``$``plot``)``/`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``g``$``data``$``plot``)``)`\
`b`` ``<-`` ``m``[`[`match`](https://rdrr.io/r/base/match.html)`(``g``$``data``$``plot``,`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``m``)``)``,,drop``=``FALSE``]`\
`w`` ``<-`` ``z``-``b`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``z``^``2``)``,`[`sum`](https://rdrr.io/r/base/sum.html)`(``w``^``2``)``+`[`sum`](https://rdrr.io/r/base/sum.html)`(``b``^``2``)``)``)``)`\
[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``$``x``,method``=``"multilevel"``,subject``=``g``$``data``$``plot``,level``=``"within"``,ncomp``=``2``)`\
`first`` ``<-`` ``g``$``data``$``plot``==``g``$``data``$``plot``[``1``]`\
`ord`` ``<-`` `[`order`](https://rdrr.io/r/base/order.html)`(``g``$``data``$``day``[``first``]``)`\
`x_one`` ``<-`` ``g``$``x``[``first``,,drop``=``FALSE``]``[``ord``,,drop``=``FALSE``]`\
[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x_one``,method``=``"dynamic"``,lags``=``1``,include_current``=``TRUE``,ncomp``=``2``)`

#### Functional metric on an irregular grid

A curve is not a collection of independent variables. An inner product
between functions on a domain is the integral of their product. On a
discrete grid $`t_1<\cdots<t_p`$, trapezoidal quadrature approximates
the integral with positive weights $`w_j`$. For a matrix $`F`$ with one
curve per row, the transformed matrix $`F W^{1/2}`$ represents the
weighted inner product, where $`W=\operatorname{diag}(w_j)`$. If
ordinary eigenvectors of the weighted matrix are columns of $`V`$,
eigenfunctions on the grid are columns of $`W^{-1/2}V`$. They satisfy
$`\Phi^\top W\Phi=I`$. This interpretation applies directly to the
centered, unscaled dense-grid implementation. If pointwise scaling is
requested, its additional metric must be described; the unscaled
eigenfunction normalization cannot simply be assumed for the original
curves.

For grid $`(0,1,2,4,7)`$ the trapezoid weights are
$`(0.5,1,1.5,2.5,1.5)`$ and sum to seven. The following independent
figure uses eight constructed curves with those coordinates,
demonstrating weighted eigenfunctions. A curve measured densely over one
interval should not dominate a functional fit merely because that
interval has more measurement points. Smoothing can help when there is
measurement noise, but its degree changes the covariance geometry;
select the smoothing specification in the training data when the
objective is prediction. The dense-grid method requires a common
strictly increasing grid; different grids, irregular missing segments
and multivariate functional domains require additional modeling. The
optional MFPCA backend is not the same as the internal dense-grid
construction and its ordinary variance partition is not assumed by the
wrapper.

![Functional principal directions. Constructed curves on an irregular
grid; trapezoidal metric, no pointwise standardization. Independent
Python reference; not executed in pcaLab.](figuresR04/v06-05.svg)

Functional principal directions. Constructed curves on an irregular
grid; trapezoidal metric, no pointwise standardization. Independent
Python reference; not executed in pcaLab.

\
`grid`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``,``2``,``4``,``7``)`\
`F`` ``<-`` `[`outer`](https://rdrr.io/r/base/outer.html)`(`[`sin`](https://rdrr.io/r/base/Trig.html)`(``(``1``:``8``)``*``.3``)``,``grid``)``+`[`outer`](https://rdrr.io/r/base/outer.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``1``:``8``)``,`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``grid``)``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``F``,method``=``"functional"``,grid``=``grid``,smooth``=``FALSE``,scale``=``FALSE``,ncomp``=``2``)`\
`phi`` ``<-`` ``f``$``extra``$``eigenfunctions`\
`W`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``f``$``extra``$``quadrature_weights``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``phi``,``W`[`%*%`](https://rdrr.io/r/base/matmult.html)`phi``)``)``,`[`diag`](https://rdrr.io/r/base/diag.html)`(``2``)``,tolerance``=``1e-8``)``)``)`

### Method-specific checks and reporting

For a classical input, report the variables and scaling; for a kernel
input, also report the kernel type and parameter; for a composition,
state the parts, zero handling and coordinate system; for functional
data, state the domain, grid, quadrature and smoothing; for lag data,
identify the unit and time indexing; for a generalized model, identify
the response support, family, offsets and loss. A single generic table
containing a column named percent explained cannot replace these
descriptions. Retained components may have different meanings, even when
the row identifiers and number of axes agree.

A plausible scientific report might state that an RBF embedding
described nonlinear similarities in a specified transformed space, with
a stated fraction of centered kernel scatter represented. It should not
claim that the same fraction of original nutrient variance was
explained. A report on binary data might present fitted probability
calibration and deviance for a declared evaluation set, not a
broken-stick eigenvalue threshold. For compositional samples report
relative balances, without assigning a causal interpretation to a
part-level contrast. For repeated trajectories distinguish plot means
and deviations from an inferential mixed model. The plots support
description; formal claims about designed effects require a compatible
model and resampling plan.

### Exercises and solutions

**Exercise 1 (conceptual).** Why can the linear kernel reproduce
ordinary PCA score geometry while the RBF kernel cannot generally be
interpreted by original-variable arrows?

**Solution.** With a linear kernel and centered data, the Gram matrix is
$`ZZ^\top`$. The nonzero singular directions correspond to the same
scores as a decomposition of $`Z^\top Z`$. For an RBF kernel, feature
coordinates are implicit and nonlinear; the dual eigenvectors index
training observations rather than original variables. The dual
coefficients cannot be relabeled as original-variable loadings.

**Exercise 2 (conceptual).** A disease dataset has fitted probabilities
0.9 for every observed positive case and 0.1 for every observed negative
case. Can a good training deviance alone establish calibrated risk?

**Solution.** No. Calibration concerns the relationship between assigned
probabilities and observed frequencies in suitable evaluation data.
Training probabilities may be overly extreme because the latent
dimensions were selected to fit the same sample. Preserve a separate
validation set at the independent-unit level.

**Exercise 3 (conceptual).** A tissue vector is $`(2,3,5)`$ and another
is $`(20,30,50)`$. What is their clr distance?

**Solution.** Zero. Both have identical ratios; multiplying all parts by
ten adds the same logarithmic constant, which disappears after
subtracting the log geometric mean. A concentration analysis could still
find a large absolute difference, so closure must follow the scientific
question.

**Exercise 4 (computational).** Verify that the within and between
cross-product matrices in G06 sum to the total cross-product, not only
that the traces agree.

**Solution.** Run the repeated example and evaluate
`max(abs(crossprod(z)-crossprod(w)-crossprod(b)))`. The cross-terms
vanish by the group-centering identity. If the result is not close to
zero, inspect the matching of plot IDs and the scaling used in each
matrix.

**Exercise 5 (computational).** Refit the irregular-grid example with
the first two grid points reversed, keeping the curve columns in the
same order. Should the engine accept this grid?

**Solution.** No. A strictly increasing grid is required. Confirm with
`try(pca_fit(F,method="functional",grid=grid[c(2,1,3,4,5)],ncomp=2))`.
Reordering a valid grid requires reordering the measurement columns
consistently. The exercise illustrates a data-contract failure, not a
reason to discard a curve.

## Part IV. Extending component reasoning to new observations and non-Euclidean targets

### Kernel components outside the training sample

A training score plot alone does not establish that a nonlinear
representation is useful for new measurements. A practically important
example is a sensor calibration experiment: spectral measurements from a
set of leaves are used to construct coordinates, and a second set of
leaves arrives later. The question is how to place the second set into
the first coordinate system without using their outcomes or changing the
calibration geometry. With ordinary PCA the answer is multiplication by
the stored loading matrix after applying the training transformation.
With kernel PCA the answer requires an additional centering calculation
in feature space. This calculation can be performed even when no
explicit finite vector of features has been constructed. It depends on
the training Gram matrix and the cross-kernel evaluated between the new
rows and the training rows.

Let the training feature vectors be $`\phi(x_i)`$, their mean be
$`\bar\phi`$, and $`k(x,y)=\langle\phi(x),\phi(y)\rangle`$. For a new
row $`x_*`$, its centered cross-kernel with training row $`i`$ is

``` math
k_c(x_*,x_i)=k(x_*,x_i)-\frac1n\sum_j k(x_*,x_j)-\frac1n\sum_j k(x_j,x_i)+\frac1{n^2}\sum_{j,l}k(x_j,x_l).
```

The second term depends on the new row; the third and fourth terms are
training constants. No mean taken over a batch of new observations
appears. This point matters if a field technician receives one leaf at a
time. The placement of the first leaf must not change simply because
another leaf was subsequently measured. If a centered Gram matrix has an
eigenpair $`(\theta_h,u_h)`$ with positive eigenvalue and unit
eigenvector, the normalized feature direction is a linear combination of
centered training feature vectors, with coefficients
$`u_{ih}/\sqrt{\theta_h}`$. Consequently the new coordinate is the
centered cross-kernel row multiplied by that coefficient vector. In the
training sample this produces $`\sqrt{\theta_h}u_h`$. The sample
variance of this coordinate is $`\theta_h/(n-1)`$, not the raw Gram
eigenvalue. This explains the normalization stored by the internal
kernel engine.

The following self-contained experiment compares two implementations of
that centering operation. It uses a small subset of the synthetic
nutrient data, and it deliberately takes a single new row. A larger
batch can be passed through exactly the same transformation. The code is
a base-R reference and an independent comparison against the package;
the latter remains to be executed locally. The stored feature
coefficients are represented in the training observation basis, not as
loadings for the five nutrients.

\
`X`` ``<-`` ``get_case``(``"G07"``)``$``x`\
`train`` ``<-`` ``X``[``1``:``60``, , drop``=``FALSE``]`\
`new`` ``<-`` ``X``[``61``:``72``, , drop``=``FALSE``]`\
`mu`` ``<-`` `[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``train``)``; ``ss`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``train``, ``2``, ``sd``)`\
`A`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``train``, center``=``mu``, scale``=``ss``)`\
`B`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``new``, center``=``mu``, scale``=``ss``)`\
`rbf`` ``<-`` ``function``(``a``,``b``,``gamma``)`` `[`exp`](https://rdrr.io/r/base/Log.html)`(``-``gamma``*`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(`[`outer`](https://rdrr.io/r/base/outer.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``a``^``2``)``,`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``b``^``2``)``,``"+"``)``-``2``*``a`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``b``)``,``0``)``)`\
`gamma`` ``<-`` ``0.3`\
`K`` ``<-`` ``rbf``(``A``,``A``,``gamma``)``; ``Kn`` ``<-`` ``rbf``(``B``,``A``,``gamma``)`\
`H`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``A``)``)``-``1``/`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``A``)`\
`Kc`` ``<-`` ``H`[`%*%`](https://rdrr.io/r/base/matmult.html)`K`[`%*%`](https://rdrr.io/r/base/matmult.html)`H`\
`E`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``Kc``,symmetric``=``TRUE``)`\
`alpha`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``E``$``vectors``[``,``1``:``2``,drop``=``FALSE``]``,``2``,`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``E``$``values``[``1``:``2``]``)``,``"/"``)`\
`center_cross`` ``<-`` ``function``(``x``)`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``x``,``2``,`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``K``)``,``"-"``)``,``1``,`[`rowMeans`](https://rdrr.io/r/base/colSums.html)`(``x``)``,``"-"``)``+`[`mean`](https://rdrr.io/r/base/mean.html)`(``K``)`\
`Tnew`` ``<-`` ``center_cross``(``Kn``)`[`%*%`](https://rdrr.io/r/base/matmult.html)`alpha`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``center_cross``(``K``)``-``Kc``)``)`` ``<`` ``1e-10``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``center_cross``(``Kn``[``1``,,drop``=``FALSE``]``)`[`%*%`](https://rdrr.io/r/base/matmult.html)`alpha``-``Tnew``[``1``,,drop``=``FALSE``]``)``)`` ``<`` ``1e-10``)`

Notice that the scaling constants are fixed before constructing either
kernel. An apparent improvement obtained by standardizing all leaves
together would depend on information from the evaluation batch. If the
later leaves are intended to represent another farm, that farm’s mean
and variance should not enter the reference model unless the scientific
procedure explicitly includes a domain adaptation step. In that case the
adaptation needs its own evaluation data. The distinction is especially
relevant in phenotyping studies with dates or environments that differ
substantially in temperature, growth stage or measurement instrument.
Holding out random rows from each environment does not test transfer to
a new environment.

For the Gaussian radial kernel, pcaLab uses the convention
$`\exp(-\sigma\|x-y\|^2)`$; the parameter named `sigma` is therefore an
inverse squared distance coefficient in this implementation. A very
small coefficient makes almost all similarities close to one, and after
centering the leading part of the kernel approaches the linear
inner-product geometry. A very large coefficient makes distinct training
observations nearly orthogonal in feature space. With distinct rows, the
centered Gram matrix then approaches the centering matrix itself. Its
positive eigenvalues are nearly equal, so many directions are available
but individual leading directions become unstable. A visually attractive
score plot at either extreme does not establish the biological relevance
of the chosen bandwidth. A calibration study should specify a loss on
independently reserved data, or a reproducible unsupervised stability
criterion tied to the scientific task, and tune the coefficient within
the training portion. A feature-space percentage is conditional on the
chosen kernel; it is not a basis for comparing ordinary PCA with
different kernels on their original-variable variance.

### What can and cannot be reconstructed in nonlinear feature space

A feature-space projection need not correspond to any observed or
physically possible response vector. In ordinary linear PCA, adding the
mean to a linear combination of loading vectors gives a point in the
original Euclidean response space. In a kernel representation, the
projection gives a weighted combination of feature vectors. It may not
belong to the image of the mapping from input space to feature space.
Finding an input vector whose features approximate that combination is
called a pre-image problem. Even when a solution exists it may not be
unique. For example, the map that retains only the square of a signed
quantity gives the same feature value for both signs. If the sign
corresponds to a gain versus a loss of soil moisture, selecting one
inverse arbitrarily would produce a different scientific conclusion.

The inverse nonlinear method must be judged by its reconstruction
criterion, input constraints, and performance on measurements not used
to train the inverse. When a fitted decoder returns a vector of
predicted leaf concentrations, verify positivity, plausible units, and
any mass-balance constraints before interpreting the reconstruction. A
low squared error in standardized coordinates does not ensure every
response is accurate in its original units. It is useful to report
response-specific errors and the distribution of reconstruction errors
over entire leaves, not only a single averaged loss. A researcher
interested in prediction of an independent yield response should add a
predictive model and validate that model separately; component scores
themselves are not estimates of yield effects. A reconstruction pipeline
and a predictive pipeline can favor different representations of the
same spectral curve.

An important diagnostic is the distance of a new feature vector from the
reference mean. For a kernel with self-value $`k(x_*,x_*)`$, that
squared distance is $`k(x_*,x_*)-2\bar k_*+\bar K`$. Subtracting the sum
of squared retained feature coordinates gives its squared feature
residual. This quantity is nonnegative for an exact orthogonal
projection in a positive semidefinite feature space, up to numerical
roundoff. It is not an original-scale residual and cannot be reported as
a concentration error. It can flag unfamiliar patterns in the feature
metric, but a threshold estimated on training observations is not
automatically a calibrated threshold for a new instrument or farm. One
possible sensitivity analysis is to repeat the construction over
independently sampled training units and report the variability of the
residual ranks. The purpose is to test whether a warning is dependent on
a particular fitted reference, not to declare that an unusual plant
measurement is invalid.

### Discrete responses: exposure, prediction, and identifiability

Consider recording the number of germinated seeds from a tray. A count
of ten is not equally informative when twelve seeds were planted and
when one hundred seeds were planted. A model for counts of occurrences
during equal observation periods may use a Poisson likelihood, whereas
germination counts with a known number of opportunities have a binomial
sampling structure. Reducing each observation to a binary indicator of
any germination would change the estimand again. Therefore the choice of
a generalized component model must begin with the observation process. A
count matrix constructed from sweep-net samples of different durations
is similarly incomplete without its effort information. An apparent
latent dimension might primarily encode duration rather than differences
in insect abundance.

For independent Bernoulli outcomes with logit natural parameter
$`\eta_{ij}`$, the negative log-likelihood per cell is
$`\log(1+\exp(\eta_{ij}))-y_{ij}\eta_{ij}`$. For Poisson counts with log
mean $`\eta_{ij}`$ it is
$`\exp(\eta_{ij})-y_{ij}\eta_{ij}+\log(y_{ij}!)`$. The curvature with
respect to the natural parameter is different: $`\pi(1-\pi)`$ in the
Bernoulli model and $`\mu`$ in the Poisson model. Thus the natural
parameter error and the probability or count error are not generally
proportional. For a binary observation of one, predicted probabilities
of 0.9 and 0.5 give negative log-likelihoods of approximately 0.105 and
0.693; the latter is worse by about 0.588 despite both predictions
potentially sharing the same hard label under a threshold rule. This
illustrates why classification accuracy alone is a poor criterion for
selecting a low-dimensional probability representation.

For a Poisson mean with known exposure $`e_i`$, one scientific model
writes $`\eta_{ij}=\log(e_i)+a_j+\sum_h t_{ih}v_{jh}`$. The log exposure
is a fixed offset, not a free component. The same latent natural
parameters may imply different expected counts at different exposure
levels. This equation defines a conceptual model; do not assume every
backend invoked by pcaLab implements offsets in this exact form. Check
the backend argument contract and verify that a known offset is used
before analyzing unequal effort. If not supported, a different method
may be required. Treating counts divided by exposure as observations in
an ordinary component fit is a different approximation, with
heteroskedastic errors whose precision depends on exposure. The student
should be able to articulate that difference before comparing plots.

Latent natural parameter factorizations have nonuniqueness beyond a sign
ambiguity. For any invertible matrix $`A`$, the product $`TV^\top`$
equals $`(TA)(VA^{-\top})^\top`$. Without constraints, axes and
individual coefficients cannot be interpreted uniquely even if the
natural parameter matrix is well estimated. Many algorithms impose
orthogonality, regularization, or scaling conventions; those conventions
are part of the model. For comparisons, examine the common predicted
means or probabilities, the evaluation loss, or a scientifically defined
latent subspace if its metric is justified. Do not infer ordinary
percent contributions from an arbitrary factorization. The package
exposes the backend object and the component coordinates, but the
presence of numerical columns named as scores and loadings does not by
itself establish the classical PCA decomposition of variance. As already
noted, the current GLM-PCA engine does not implement projection of new
arbitrary observations. A held-out-entry likelihood experiment requires
an explicitly supported fitting procedure that leaves those entries out,
or a separate latent-score estimation algorithm; the example here does
not claim that such a workflow is available through the current
interface.

### Sensitivity of relative measurements to measurement limits

Suppose three measured fractions are all positive except that one
element is reported as zero because the analytical instrument cannot
quantify values below a limit. Adding the same constant to every part is
one way to create positive values, but it changes the ratios of the
positive parts as well. Consider illustrative compositions $`(0,2,8)`$
and $`(0.1,2,8)`$ in common measurement units. Adding 0.01 versus 0.1 to
the first vector changes the first-to-second log-ratio by a large
amount. In contrast, the ratio of the two abundant parts changes
relatively little. This difference is a predictable consequence of
taking logarithms near zero. The choice of replacement therefore affects
more than numerical feasibility; it can dominate the first component if
zeros are common. The package’s pseudocount rule adds the constant to
the entire matrix when any zero is encountered in the relevant
transformation call. It is not a model of the measurement process. Also,
because prediction applies the zero-triggered addition to the new data
matrix, a prediction batch that includes a zero can transform its
positive-only rows differently from a batch without a zero. For
scientific deployment, define and apply an explicit externally
consistent replacement protocol, record its units, and pass positive
compositions. Do not interpret this batch-dependent implementation
detail as a general property of log-ratio geometry.

The replacement sensitivity can be assessed through the Euclidean
distance of centered log-ratio vectors after each candidate replacement.
The following calculation makes the zero-to-positive contrast
transparent. No analytical detection limit is inferred from this
artificial example. A laboratory study needs its own measurement
information. Structural zeros, representing a genuinely absent part
rather than an unmeasured concentration, are not resolved simply by
choosing a smaller constant.

\
`X0`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``2``,``8``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``.1``,``2``,``8``)``)`\
`clr`` ``<-`` ``function``(``x``)`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`log`](https://rdrr.io/r/base/Log.html)`(``x``)``,``1``,`[`rowMeans`](https://rdrr.io/r/base/colSums.html)`(`[`log`](https://rdrr.io/r/base/Log.html)`(``x``)``)``,``"-"``)`\
`for`` ``(``delta`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``.01``,``.1``,``.5``)``)`` ``{`\
`  ``Z`` ``<-`` ``clr``(``X0``+``delta``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``delta``=``delta``,logratio``=`[`log`](https://rdrr.io/r/base/Log.html)`(``(``X0``[``1``,``1``]``+``delta``)``/``(``X0``[``1``,``2``]``+``delta``)``)``,distance``=`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``Z``)``)``)``)`\
`}`

Relative and absolute concentration questions must be distinguished. The
nutrient dataset G07 includes five active concentrations in common
mass-per-mass units and a supplementary yield response. Artificially
closing the five nutrients to their measured sum is suitable for
demonstrating a relative composition, but it is not a complete
representation of leaf dry mass. If total measured nutrient
concentration is itself informative about dilution or nutrient
accumulation, closure discards it. A separate analysis of total
concentration alongside log-ratio contrasts may be appropriate, with
interpretation conditional on the measurement protocol. In compositional
PCA, orthonormal log-ratio coordinates with no further coordinate-wise
rescaling preserve the Aitchison metric. Standardizing each ILR
coordinate separately changes the metric and can make results depend on
the selected balance basis. A rotated balance basis is otherwise an
orthonormal change of coordinates, so the full pairwise distances and
component subspace expressed in a common part-log-ratio space can be
compared. This is why the `scale` argument must be a scientific decision
rather than a default copied from ordinary correlation PCA.

### Curves and lags: define the observation before fitting

Functional PCA is appropriate when each row is a curve measured over a
shared physical domain, for example reflectance over wavelength. A set
of leaves sampled at different growth stages may also yield curves, but
these need alignment if the domain represents chronological time. A
component describing a shift in peak time can be confounded with the
average amplitude if a peak moves horizontally. Aligning curves by
phenological stage may make biological stages comparable, but removes
some timing information. It is therefore inappropriate if the target is
the timing difference itself. Specify whether amplitude, timing, or both
are part of the target before choosing registration or smoothing. The
dense-grid engine uses trapezoidal-like weights and maps loading
coordinates back by dividing by square roots of those weights. The
straightforward quadrature interpretation assumes no additional variable
scaling. With scale enabled, the metric changes and the returned
grid-scale vectors need careful interpretation rather than being treated
automatically as unit-normalized continuous eigenfunctions.

For the irregular grid $`(0,1,4)`$, the trapezoidal weights are
$`(0.5,2,1.5)`$. A curve difference with values $`(1,0,0)`$ has squared
discretized distance 0.5, whereas $`(0,1,0)`$ has distance 2. Treating
all grid points equally would assign both distance one. That would
overrepresent the first region relative to its domain length. Dense
measurements at one end of a spectral range should not receive
additional total influence solely because the instrument samples that
region at smaller intervals, unless this is part of the specified
metric. Quadrature approximates an integral but does not remove noise;
smoothing must be chosen without using the final evaluation curves to
optimize a predictive criterion.

Dynamic PCA instead constructs a new row for each admissible time index,
containing the current vector and selected previous vectors. If the rows
represent successive records from multiple plots, concatenating them
creates artificial links at plot boundaries. The current dynamic engine
takes a single ordered matrix and embeds lags by row positions. It does
not infer plot boundaries or physical times. For G06, construct each
plot’s admissible lagged rows separately and preserve the target time
index, or fit a suitable analysis separately by plot with enough
observations. A lag of one represents one row interval; only regularly
spaced times make it a fixed physical interval. Validation should
reserve later intervals or entire series, depending on the scientific
target, and prevent training windows from overlapping evaluation windows
when such overlap would reveal target information. Repeated observations
from one plot are not independent merely because the expanded matrix has
more columns.

Finally, distinguish a row-weighted between-plot decomposition from an
equal-plot analysis. In the current multilevel implementation, the
between component repeats each subject mean for every observation of
that subject. Thus a plot measured ten times contributes twice as many
rows as a plot measured five times. The repeated G06 measurements are
balanced, but an incomplete longitudinal record would change this
weighting. If the target is a typical plot rather than a typical
recorded occasion, form one profile per plot and select the metric on
those profiles. A shared centering and scaling convention is required
for an exact decomposition of total variability; independently
standardizing the within and between matrices produces useful but
different geometries. Document the number of observations per plot, the
intended weighting, and the missing-occasion mechanism before comparing
the two spectra. The component method must respect the experimental
unit, not just the storage layout of the data matrix.

The independent R04 complementary reference script confirms that the
training and cross-kernel centering formulas agree to within
approximately nine times ten to the power minus sixteen in G07. The
single-row and batch projections agree to rounding in the same
experiment. For the zero illustration, the distances between the two
replaced compositions are approximately 1.958, 0.566 and 0.149 at
replacement constants 0.01, 0.1 and 0.5. These are independent numerical
checks, not observed results from a fitted pcaLab engine.

## References

Aitchison, John. 1983. “Principal Component Analysis of Compositional
Data.” *Biometrika* 70 (1): 57–65.
<https://doi.org/10.1093/biomet/70.1.57>.

Jolliffe, Ian T., and Jorge Cadima. 2016. “Principal Component Analysis:
A Review and Recent Developments.” *Philosophical Transactions of the
Royal Society A* 374: 20150202.
<https://doi.org/10.1098/rsta.2015.0202>.

Scholkopf, Bernhard, Alexander Smola, and Klaus-Robert Muller. 1998.
“Nonlinear Component Analysis as a Kernel Eigenvalue Problem.” *Neural
Computation* 10 (5): 1299–319.
<https://doi.org/10.1162/089976698300017467>.
