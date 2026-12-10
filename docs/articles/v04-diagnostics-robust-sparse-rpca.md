# Difficult Observations: Diagnostics, ROBPCA, Cellwise PCA, Sparse PCA, and RPCA

**Reading edition for pcaLab 0.8.0.9008.** The chapter contains
mathematical derivations, synthetic registry datasets, independent
numerical reference figures and R recipes. All R examples are
intentionally unevaluated. No R package output, performance measurement,
or runtime validation is claimed. The original infographic is a
conceptual summary; the five additional figures are independent
calculations and explicitly labeled.

![Original infographic for v04, preserved from
09D.](figures09D/pcaLab_04.svg)

Original infographic for v04, preserved from 09D.

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

### Data initialization

The following initialization reads the installed R01 registry and
selects only the active columns in their recorded order. Run it once in
a clean R session before the chapter’s recipes. All examples are
intentionally unevaluated in the reading edition.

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

## Part I. Difficult observations are a scientific question

Multivariate measurements from agricultural experiments and surveys
often contain unusual profiles. A plant exposed to water stress may have
exceptionally low yield and high solute concentration. A soil sample
from a different parent material may exhibit an unusual combination of
clay content and exchange capacity. A laboratory assay may have one
erroneous cell because of calibration or transcription problems. These
cases are scientifically distinct. Ordinary PCA summarizes the observed
covariance, and extreme values can change that covariance substantially.
However, a numerical diagnostic flag is not a diagnosis of a faulty
measurement. Removing an observation simply because it changes a score
plot can erase a legitimate treatment response and bias scientific
conclusions.

This chapter develops the geometry of score and orthogonal distances,
contrasts rowwise and cellwise contamination, explains sparse loading
estimation and low-rank plus sparse decomposition, and distinguishes
model comparison from data deletion. It builds on the classical geometry
in Chapters 01 and 02. Sparse PCA ([Zou et al. 2006](#ref-Zou2006)) and
principal component pursuit ([Candes et al. 2011](#ref-Candes2011))
solve different optimization problems; neither is merely an alternative
eigensolver for the same sample covariance. The different engines of
pcaLab provide interfaces to these approaches, but a common
fitted-object class does not imply a common variance partition or a
common generative model.

### Learning objectives and datasets

The reader will learn to identify discrepancies within and outside a
retained subspace, interpret diagnostic thresholds cautiously, compare a
contaminated fixture with its matched clean reference, distinguish
rowwise and cellwise models, reason about the trade-off between sparse
coefficients and retained information, and document sensitivity without
unauthorized exclusions. The cases use G10 (one injected row in a
generic unitless covariance fixture), G07 (five synthetic nutrient
concentrations), and G12 (high-dimensional synthetic data). The clean
counterpart of G10 is the separated covariance fixture in the 09A
reference directory. Because this is a controlled simulation, the
changed row is known by construction. Real data rarely provide such
truth labels.

## Part II. Geometry of score and orthogonal distances

Consider centered processed data $`Z`$ and a classical rank-$`k`$ fit
with orthonormal loading matrix $`V_k`$ and positive retained
eigenvalues. The score vector for observation $`i`$ is
$`t_i=V_k^\top z_i`$. Its reconstruction is $`\widehat z_i=V_kt_i`$ and
its residual is $`(I-V_kV_k^\top)z_i`$. The squared score distance in
the retained geometry is

``` math
SD_i^2=t_i^\top\Lambda_k^{-1}t_i=\sum_{h=1}^k\frac{t_{ih}^2}{\lambda_h}.
```

This distance rescales the coordinate in each retained direction by the
corresponding standard deviation. A point far along a high-variance
direction is not necessarily extreme relative to that variation. The
orthogonal distance is

``` math
OD_i=\|(I-V_kV_k^\top)z_i\|_2.
```

The score distance measures extremeness inside the retained subspace,
whereas the orthogonal distance measures lack of representation by it. A
row can have a large score distance but a small orthogonal distance
because it lies far along the fitted line or plane. Conversely, it can
have ordinary scores but a large residual if the unusual feature lies
primarily in an omitted direction. Distances depend on the chosen
transformation, scale and retained rank. With full rank, ordinary
reconstruction residuals approach zero even if a measurement is
scientifically erroneous. Thus a diagnostic plot must identify the rank
used and the geometry in which its distances were calculated.

If population scores were Gaussian with known independent variances,
their sum of standardized squares would follow a chi-square distribution
with $`k`$ degrees of freedom. In an actual PCA fitted to the same
finite sample, the mean, variance and subspace have been estimated from
those rows. A chi-square reference is therefore not automatically an
exact level-$`\alpha`$ test. Heavy tails, mixture distributions,
dependence and model selection can further alter the interpretation. The
current `pca_diagnose` interface uses engine-provided distances and
cutoffs when available; otherwise it calculates generic distances,
including a chi-square score reference for several engines and a
log-distance median/MAD reference for orthogonal distances. These are
diagnostic references. In a nonclassical geometry, a generic cutoff may
be inappropriate even if software reports a numerical value. Inspect the
`distance_source` and `reference_note` attributes and the actual engine
before interpreting flags.

### Leverage and influence

The term leverage refers to extremeness in the design or fitted
coordinate space. Influence concerns the change in an analysis when a
row or cell is perturbed. A high-leverage observation need not have
large influence on the direction if it follows an established linear
structure. A point with a large orthogonal residual may rotate the
fitted plane substantially if the eigengap is small. An influence
analysis can quantify the change in a projector, reconstructed values or
variable ranking when the data are modified according to a declared
sensitivity scheme. It is not a recommendation to modify the primary
data. A leave-one-row analysis uses temporary subsets to quantify
sensitivity and retains the complete source data unchanged.

The four combinations of high and low score distance and orthogonal
distance are useful as descriptions. Regular rows are well represented
and ordinary in the retained geometry. A high-score/low-residual row is
extreme along an established pattern. A low-score/high-residual row
follows a different pattern not captured by the fitted plane. A
high-score/high-residual row is extreme in both senses. The terminology
of good leverage and bad leverage has a geometrical meaning; it should
not be turned into a judgment that a plant, plot or farm is biologically
good or bad. Each flag needs investigation of provenance and the
scientific process.

## Part III. Case A: a matched contamination experiment (G10)

The G10 matrix has 80 rows and four generic variables. Its matched clean
fixture is `separated_cov_profiles.csv` in 09A, with the same rows and
response columns. A numerical comparison of the two arrays reveals that
only row 1 differs. The original geometry is covariance PCA, without
unit-variance scaling. To diagnose the altered measurements against an
unaffected baseline, fit the clean matrix and freeze its center and
first two eigenvectors. Apply that reference to every row of G10 without
refitting. This differs from the practical problem of fitting an unknown
contaminated sample, because in real applications the uncontaminated
baseline may not be available. It is nevertheless useful as a controlled
experiment.

![Figure 1. Projection into clean reference, preserving the injected
row; dashed chi-square reference is heuristic. Source: G10 and its
matched clean 09A fixture. Independent Python
reference.](figuresR03/04-01-diagnostics.svg)

Figure 1. Projection into clean reference, preserving the injected row;
dashed chi-square reference is heuristic. Source: G10 and its matched
clean 09A fixture. Independent Python reference.

The injected row has score distance approximately 8.623 and orthogonal
distance approximately 8.864 in the frozen clean reference. Its high
distances indicate extremeness both inside and outside the selected
plane. The dashed score cutoff is an illustrative chi-square reference
only. No independent statistical hypothesis about a real plot is tested.
The raw values of the other rows are unchanged; their projection into
the same frozen geometry is also unchanged. This is an important
control: if other rows seem to move when comparing two independently
fitted PCAs, the coordinate systems themselves may have changed.

![Figure 2. Cellwise residuals from the frozen clean rank-two fit; signs
and magnitude retained. Source: G10. Independent Python
reference.](figuresR03/04-03-residuals.svg)

Figure 2. Cellwise residuals from the frozen clean rank-two fit; signs
and magnitude retained. Source: G10. Independent Python reference.

The residual matrix retains both positive and negative discrepancies. A
large cell residual suggests that a particular measured variable is
poorly represented by the clean rank-two plane. A rowwise residual
distance aggregates squared residuals across cells and therefore loses
this localization. The residuals are not a direct error mask: even clean
rows have nonzero residuals because rank two does not represent all four
variables. A diagnostic workflow combines row-level distances with
variable-level residual patterns, assay quality checks and metadata.

### How the fitted covariance changes

A single extreme row contributes an outer product to a covariance
cross-product. Large deviations have quadratic effects. If its
difference from the clean row is $`\delta`$ and the clean mean is
$`\mu`$, the changed centered scatter, before division by $`n-1`$,
differs by terms linear and quadratic in $`\delta`$. More precisely,
replacing row $`x_a`$ by $`x_a+\delta`$ changes the sample mean by
$`\delta/n`$ and the centered cross-product by

``` math
(x_a-\mu)\delta^\top+\delta(x_a-\mu)^\top+
\left(1-\frac1n\right)\delta\delta^\top.
```

The last term may dominate when the changed row is large. This identity
helps explain why a single unusual row can rotate an eigenvector or
change which eigenvalue appears largest. In covariance PCA the effect is
also sensitive to the measurement units. Standardization is not a
universal remedy, because the estimated means and standard deviations
can themselves be affected by the changed row.

![Figure 3. Independent classical covariance PCA before and after
injection; both fits use their own means. Source: G10 and matched clean
fixture. Independent Python
reference.](figuresR03/04-02-spectrum-contamination.svg)

Figure 3. Independent classical covariance PCA before and after
injection; both fits use their own means. Source: G10 and matched clean
fixture. Independent Python reference.

Independent classical covariance PCAs before and after injection differ
in their spectra and subspaces. The largest principal angle between
their leading planes is approximately 39.45 degrees. The result is an
actual calculation in NumPy and SciPy on the matched fixtures, not an
execution of ROBPCA or pcaLab. It is not evidence that a particular
advanced engine corrects this change. That question requires fitting the
candidate method, using the clean target only for evaluation and keeping
the geometry comparable. If the advanced fit uses a different center or
scale, express the compared directions in a common coordinate system
before calculating principal angles.

![Figure 4. Deletion used only for sensitivity measurement; no row is
removed from the dataset. Source: G10. Independent Python
reference.](figuresR03/04-05-influence.svg)

Figure 4. Deletion used only for sensitivity measurement; no row is
removed from the dataset. Source: G10. Independent Python reference.

Leave-one-row sensitivity shows which omission changes the contaminated
rank-two plane most. This figure uses omission only as a diagnostic,
with no alteration to the source matrix. In a real agricultural
experiment, removing one plot can change balance, estimability and the
intended experimental population. If a documented error justifies
correction, preserve the original value, correction reason and corrected
record. If the unusual measurement is biologically valid, report the
primary analysis and the sensitivity analysis rather than choosing
whichever result looks most favourable.

\
`g10`` ``<-`` ``get_case``(``"G10"``)``; ``X`` ``<-`` ``g10``$``x`\
`ref`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``,``"benchmark09A"``,``"reference"``,package``=``"pcaLab"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``ref``)``)`\
`clean`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``ref``,``"separated_cov_profiles.csv"``)``)``[``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``X``)``,drop``=``FALSE``]`\
`changed`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(`[`apply`](https://rdrr.io/r/base/apply.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``X``)``-`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``clean``)``)``,``1``,``max``)``>``1e-8``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``changed``)``==``1L``, `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``changed``)``==``1L``)`\
`f0`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``clean``, scale``=``FALSE``, ncomp``=``2``)`\
`f1`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``, scale``=``FALSE``, ncomp``=``2``)`\
`Z`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``X``)``,``2``,`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``clean``)``,``"-"``)`\
`T`` ``<-`` ``Z`[`%*%`](https://rdrr.io/r/base/matmult.html)`f0``$``loadings`\
`SD`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``T``^``2``,``2``,``f0``$``eigenvalues``,``"/"``)``)``)`\
`OD`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``(``Z``-``T`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``f0``$``loadings``)``)``^``2``)``)`\
[`c`](https://rdrr.io/r/base/c.html)`(``row``=``changed``,score_distance``=``SD``[``changed``]``,orthogonal_distance``=``OD``[``changed``]``)`\
`ang`` ``<-`` `[`acos`](https://rdrr.io/r/base/Trig.html)`(`[`pmin`](https://rdrr.io/r/base/Extremes.html)`(``1``,`[`svd`](https://rdrr.io/r/base/svd.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``f0``$``loadings``,``f1``$``loadings``)``)``$``d``)``)``*``180``/``pi`\
[`max`](https://rdrr.io/r/base/Extremes.html)`(``ang``)`\
[`pca_diagnose`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md)`(``f1``,level``=``.975``)`\
[`pca_diagnose`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md)`(``f1``,level``=``.90``)`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f1``,type``=``"diagnostics"``)`

The direct calculation uses the clean mean, while `pca_diagnose(f1)`
uses the geometry fitted to the contaminated data. The diagnostic values
should not be expected to coincide. This distinction is a purposeful
contrast, rather than a test of agreement between two supposedly
identical implementations.

## Part IV. Rowwise, cellwise and sparse models

### Rowwise contamination

A rowwise method targets a structure that is representative of a
sufficiently large subset of rows, with reduced sensitivity to atypical
profiles. The underlying assumption is not that every flagged row is
wrong, but that a dominant structural pattern exists and should not be
overwhelmed by a minority of unusual cases. In agricultural studies this
target may be inappropriate if the minority represents a scientifically
important treatment, genotype or environment. A method designed to
estimate the main cloud can underrepresent the minority even if every
measurement is valid. Interpret the fitting target in relation to the
population of interest.

The pcaLab method `robust` delegates ROBPCA to the optional `rospca`
backend. The `alpha` argument controls the backend’s fraction-related
tuning, and the returned object may include backend centers, distances
and cutoffs. Review those fields rather than assuming that generic
classical covariance identities apply. The wrapper marks the ordinary
variance partition as invalid for this engine. Its orthogonal directions
may still permit projector comparison in a common processed coordinate
system, but a relative variance number from a different scatter
estimator is not directly comparable with the variance explained by the
full classical sample covariance. Fit comparisons should include the
underlying target and preprocessing, not simply a ranking by reported
variance.

\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rospca"``,quietly``=``TRUE``)``)`` ``{`\
`  ``fr`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``, method``=``"robust"``, scale``=``FALSE``, ncomp``=``2``, alpha``=``.75``)`\
`  ``fr``$``extra``$``engine`\
`  `[`pca_diagnose`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md)`(``fr``)`\
`  `[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``classical``=``f1``, rowwise``=``fr``)``, ncomp``=``2``)``$``subspace_angles`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"Optional rospca backend is not installed"``)`

This R recipe is unexecuted here. Do not infer that the advanced fit
recovered the clean plane from the independent ordinary-PCA angle. In a
full simulation benchmark, generate many independent clean matrices,
inject different contamination patterns, fit methods using only the
contaminated observations, compare subspaces with the known clean target
and report failures and uncertainty. The single fixture is a didactic
diagnostic, not a ranking of competing estimators.

### Cellwise contamination

In a nutrient laboratory, one sample may be valid in four assays but
contain a transcription error in the fifth. Treating the entire row as
unusable discards valid information. In a wide matrix, even a small
marginal probability of cell contamination can make many rows contain at
least one contaminated measurement. Under an independent-cell
illustration with probability $`\epsilon`$ and $`p`$ cells per row, the
probability of at least one affected cell is $`1-(1-\epsilon)^p`$. For
$`p=80`$ and $`\epsilon=0.02`$, this probability is about 80.14%.
Independence is a simplifying assumption for the illustration, not a
model for all laboratory errors. A rowwise method can struggle when most
rows are affected in some cell, while a cellwise model tries to identify
local inconsistencies without discarding all observations.

The `cellwise` engine uses the optional MacroPCA implementation in
`cellWise`, which also handles missing values. The backend object layout
is checked by the wrapper; unsupported layouts may produce an explicit
error. The processed data, imputed values and distances are
model-specific. A flagged cell is not automatically an error, and a
naturally missing cell has no known true value against which an
imputation error can be directly calculated. To evaluate recovery,
create controlled masking or corruption on known data, separate the
corrupted and uncorrupted cells, and compare predictions against the
uncorrupted truth. Never tune the algorithm using the known test
corruption mask unless that information would also be available in the
intended use.

\
`g12`` ``<-`` ``get_case``(``"G12"``)``$``x`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`Xm`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g12``)`\
`ix`` ``<-`` `[`sample.int`](https://rdrr.io/r/base/sample.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``Xm``)``,`[`round`](https://rdrr.io/r/base/Round.html)`(``.02``*`[`length`](https://rdrr.io/r/base/length.html)`(``Xm``)``)``)`\
`Xm``[``ix``]`` ``<-`` ``Xm``[``ix``]``+``6`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"cellWise"``,quietly``=``TRUE``)``)`` ``{`\
`  ``fc`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``Xm``,method``=``"cellwise"``,scale``=``TRUE``,ncomp``=``3``)`\
`  ``fc``$``extra``$``engine`\
`  `[`str`](https://rdrr.io/r/utils/str.html)`(``fc``$``extra``,max.level``=``1``)`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"Optional cellWise backend is not installed"``)`

Here corruption is imposed on a known high-dimensional teaching matrix.
The injection amplitude is an illustrative numerical value on generic
columns, not a statement about measurement error in a physical unit. The
code preserves `g12` and creates a separate matrix `Xm`. The actual
recovery is pending R execution and should be evaluated using a
scientifically comparable scale and known clean values.

## Part V. Case B: sparse coefficients in G07

Ordinary eigenvectors are generally dense. With many highly correlated
traits, a researcher may prefer a representation depending on fewer
measurements. Sparse PCA introduces a penalty or constraint on
coefficients to encourage zeros. One conceptual form for a single
direction is maximizing $`v^\top Sv`$ subject to $`\|v\|_2=1`$ and a
bound on $`\|v\|_1`$. A cardinality-constrained alternative bounds the
number of nonzero coefficients. Different algorithms use distinct
objectives, penalty definitions, score constructions and normalization
constraints. Do not state that every sparse engine solves this exact
problem. In pcaLab the `sparsepca` and `elasticnet` backends have their
own tuning contracts; `cardinality` is used for the elasticnet
interface.

Sparsity trades interpretability or measurement cost against
representation. A coefficient set to zero does not show that the
underlying trait is biologically irrelevant. It can reflect redundancy
with another correlated trait, the chosen penalty and sample variation.
A solution may be unstable when two correlated variables are nearly
interchangeable. Increasing sparsity does not necessarily yield a
monotonic increase in predictive performance. Evaluate the selection on
held-out units or known-truth simulations, and consider the scientific
cost of omitting a trait.

![Figure 5. Soft-thresholded and renormalized PC1 only; not a sparse PCA
fit or a pcaLab output. Source: G07. Independent Python
reference.](figuresR03/04-04-threshold.svg)

Figure 5. Soft-thresholded and renormalized PC1 only; not a sparse PCA
fit or a pcaLab output. Source: G07. Independent Python reference.

The independent figure applies simple soft thresholding to the ordinary
first eigenvector of G07, then renormalizes the nonzero vector. For a
threshold $`a`$, a coefficient becomes
$`\operatorname{sign}(v_j)\max(|v_j|-a,0)`$. The projected variance is
compared with the optimal ordinary PC1 variance in the same fixed
metric. Because ordinary PC1 maximizes the Rayleigh quotient, no
normalized thresholded direction can exceed its variance apart from
roundoff. This is a transparent illustration of a sparsity-variance
trade-off, not a solution from either sparse PCA backend. The number of
nonzero coefficients and relative variance may change irregularly near
threshold boundaries.

\
`X7`` ``<-`` ``get_case``(``"G07"``)``$``x`\
`f7`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``,scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"elasticnet"``,quietly``=``TRUE``)``)`` ``{`\
`  ``fsp`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``,method``=``"sparse"``,backend``=``"elasticnet"``,scale``=``TRUE``,`\
`                 ncomp``=``2``,cardinality``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``)``)`\
`  ``fsp``$``loadings`\
`  ``fsp``$``extra``$``sparsity`\
`  `[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``classical``=``f7``,sparse``=``fsp``)``,ncomp``=``2``)``$``metrics`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"sparsepca"``,quietly``=``TRUE``)``)`` ``{`\
`  ``fsp2`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``,method``=``"sparse"``,backend``=``"sparsepca"``,scale``=``TRUE``,`\
`                  ncomp``=``2``,alpha``=``.1``,beta``=``.1``)`\
`  ``fsp2``$``extra``$``variance_partition_valid`\
`}`

Sparse directions may not be orthogonal, so sums of their individual
score variances can double-count information. In a general nonorthogonal
basis $`B`$, the orthogonal projector onto its column span is
$`B(B^\top B)^{-1}B^\top`$ if the columns are linearly independent; a
pseudoinverse is required otherwise. It is not generally $`BB^\top`$.
The package uses an engine-specific reconstruction map where available.
Before applying classical variable contributions or cumulative
explained-variance criteria, consult the fit’s geometry contract. A
large loading on a nonorthogonal sparse axis is not interchangeable with
the contribution of a unit classical eigenvector. Report the penalty,
backend version, support size, reconstruction definition and stability
of selected supports.

## Part VI. Case C: low-rank plus sparse decomposition

Principal Component Pursuit (PCP) decomposes an observed matrix into
$`X=L+S`$ by solving a convex program of the form

``` math
\min_{L,S}\ \|L\|_*+\lambda\|S\|_1\quad\text{subject to}\quad X=L+S.
```

The nuclear norm $`\|L\|_*`$ is the sum of singular values, and the
entrywise $`\ell_1`$ norm promotes sparsity in $`S`$. Recovery requires
assumptions on the low-rank structure and the corruption pattern. If the
low-rank signal is itself concentrated in a small number of entries, the
decomposition may be nonidentifiable. Dense measurement noise also
differs from exact sparse corruption. A small equality-constraint
residual only shows that the algorithm approximately decomposed the
input; it does not demonstrate that the separated matrices correspond to
true signal and true error. The package implements an internal
augmented-Lagrangian-style PCP algorithm, then fits principal directions
to the estimated low-rank matrix. Its reported low-rank representation
is distinct from the original measured matrix.

For a controlled G12 exercise, compare the original fixture and an
artificially corrupted copy. The fixture was generated with a latent
structure plus noise, so it is not an exact low-rank matrix; this
deliberately challenges the strict PCP assumption. A separate simulation
with a known exact rank-three matrix and sparse injected errors is more
suitable for evaluating recovery under favourable conditions. Use the
same metric for clean and corrupted matrices, specify the chosen
penalty, and assess recovery of both $`L`$ and $`S`$ against known
truth. A residual measured on the combined decomposition cannot
substitute for these comparisons.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``405``)`\
`L0`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``32``*``3``)``,``32``,``3``)`[`%*%`](https://rdrr.io/r/base/matmult.html)[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``3``*``80``)``,``3``,``80``)`\
`S0`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``0``,``32``,``80``)`\
`idx`` ``<-`` `[`sample.int`](https://rdrr.io/r/base/sample.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``S0``)``,`[`round`](https://rdrr.io/r/base/Round.html)`(``.02``*`[`length`](https://rdrr.io/r/base/length.html)`(``S0``)``)``)`\
`S0``[``idx``]`` ``<-`` ``8``*`[`sample`](https://rdrr.io/r/base/sample.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``-``1``,``1``)``,`[`length`](https://rdrr.io/r/base/length.html)`(``idx``)``,replace``=``TRUE``)`\
`fpcp`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``L0``+``S0``,method``=``"rpca"``,center``=``FALSE``,scale``=``FALSE``,ncomp``=``3``)`\
`fpcp``$``extra``$``converged`\
`fpcp``$``extra``$``relative_residual`\
[`norm`](https://rdrr.io/r/base/norm.html)`(``fpcp``$``extra``$``low_rank``-``L0``,``"F"``)``/`[`norm`](https://rdrr.io/r/base/norm.html)`(``L0``,``"F"``)`\
[`norm`](https://rdrr.io/r/base/norm.html)`(``fpcp``$``extra``$``sparse``-``S0``,``"F"``)``/`[`norm`](https://rdrr.io/r/base/norm.html)`(``S0``,``"F"``)`

The two relative errors in the recipe are not reported as measured
outcomes because this R block has not been executed. For a fair
comparison, simulate several independent matrices and masks, vary the
low-rank signal and corruption amplitude, and report all failed or
nonconverged fits. The `rpca` engine and ROBPCA address different
contamination models. A combined rowwise sparse-loading model
(`robust_sparse`) adds yet another target, with backend-dependent
tuning. Select it when both contamination resistance and sparse
interpretability are scientifically motivated, not simply because its
name suggests a more advanced analysis.

## Part VII. A defensible diagnostic workflow

Begin with source-data and instrument checks. Freeze the active-variable
list and intended population. Fit a transparent classical baseline,
examine the score and residual geometry, and identify unusual
observations or cells without deleting them. Specify scientifically
plausible alternative models and a common comparison target. If data
provenance proves an error, document the correction independently of the
statistical result. Otherwise retain the valid observation and present
sensitivity. For simulations, evaluate recovery against known truth and
include repeated cases with weak signal, near ties and different
contamination mechanisms. For real studies, compare the consequences for
the intended scientific conclusion rather than asking which model
creates the cleanest plot.

Report the reason for using the alternative, preprocessing, rank,
tuning, convergence, backend version, flags and their interpretation.
Keep the clean or original matrix immutable, store a separate modified
dataset with identifiers, and record whether the comparison is based on
an external reference or on the contaminated sample itself. Do not
compare percentage variance values across incompatible objectives. Do
not assert that a flagged observation is invalid solely because a
particular model labels it. Do not equate sparsity with causal
importance. An unusual genotype can be the main scientific finding, not
an inconvenience to a statistical algorithm.

### Comparing alternative fits in a common coordinate system

The package’s `pca_compare` table may provide reconstruction RMSE,
retained variance when defined, loading sparsity and pairwise
subspace-angle summaries. These are useful starting points, but there is
a subtle comparability issue. An ordinary covariance fit and a
correlation fit use different variable metrics. The span of a matrix of
loadings in standardized coordinates is not directly the same object as
the span of coefficients in original units. Before comparing directions,
decide whether the comparison concerns score coefficients or
reconstructed directions. For the former, the raw-coordinate coefficient
is obtained by multiplying the standardized coefficient by the inverse
scale matrix; for the latter, a direction of reconstructed variation is
transformed by the scale matrix. These two transformations are
different. An apparently small principal angle between matrices
expressed in different units need not have scientific meaning. The
comparison in G10 deliberately uses the same unscaled covariance metric
on both sides.

When fitting several models using a convenience interface, inspect which
candidates actually returned fitted objects. The current comparison
function can skip failed attempts when it constructs fits from raw data.
That is convenient for exploration but can conceal a difficult backend
or a numerical failure in a benchmark. A reproducible benchmark should
fit candidates individually, log errors and warnings, and then compare
the successful fits while recording the denominator. A model with a
favourable average error over only a small fraction of valid cases may
not be practically preferable to a model with a slightly larger error
but a high completion rate.

\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rospca"``,quietly``=``TRUE``)``)`` ``{`\
`  ``fsr`` ``<-`` `[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``get_case``(``"G10"``)``$``x``,method``=``"robust_sparse"``,`\
`                     backend``=``"rospca"``,scale``=``FALSE``,ncomp``=``2``,`\
`                     lambda``=``.2``,alpha``=``.75``,grid``=``TRUE``)``,silent``=``TRUE``)`\
`  ``if``(`[`inherits`](https://rdrr.io/r/base/class.html)`(``fsr``,``"try-error"``)``)`` `[`message`](https://rdrr.io/r/base/message.html)`(`[`as.character`](https://rdrr.io/r/base/character.html)`(``fsr``)``)`` ``else`` ``{`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(``fsr``$``extra``$``engine``)`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(``fsr``$``extra``$``variance_partition_valid``)`\
`  ``}`\
`}`

The combined method is a candidate only when resistance to atypical
cases and reduced support both serve the intended interpretation. The
illustrative tuning values above do not constitute recommended universal
parameters. Report failure to fit as a result of the comparison rather
than silently replacing the engine with ordinary PCA. In a full
agronomic application, an alternative analysis should also be reviewed
for its consequences for contrasts among treatments, because a change in
the main cloud may affect the interpretation of rare but scientifically
important profiles. If the statistical conclusion depends entirely on
one unusual valid plot, report that sensitivity explicitly rather than
making a confident generalization.

### Exercises and worked solutions

**Exercise 1 (conceptual).** A plot lies far along PC1 but close to the
rank-two plane. Which distance is likely large, and what should be done?

**Solution.** The score distance may be large relative to retained-axis
variance while orthogonal distance is small. The plot follows the fitted
pattern but lies at an extreme location. Verify its measurements and
biological context; do not remove it automatically.

**Exercise 2 (conceptual).** Explain why a 2% independent
cell-contamination rate in a matrix of 80 variables cannot simply be
treated as 2% contaminated rows.

**Solution.** Under independent cells the chance a row contains at least
one affected measurement is $`1-.98^{80}\approx0.8014`$. A sparse
cellwise error pattern can affect most rows. A rowwise contamination
model may therefore target a different problem.

**Exercise 3 (conceptual).** A sparse PCA coefficient is zero for leaf
phosphorus. Does it show that phosphorus is unimportant for
productivity?

**Solution.** No. Zero is a result of the penalized objective, tuning,
correlation structure and sample. The active PCA is unsupervised. A
scientific statement about productivity requires evidence relevant to
that outcome and appropriate validation.

**Exercise 4 (computational).** In a classical rank-two fit with
eigenvalues 4 and 1, a row has scores 6 and 2. Compute its score
distance.

**Solution.** The squared distance is $`6^2/4+2^2/1=9+4=13`$. The score
distance is $`\sqrt{13}\approx3.606`$. Orthogonal distance cannot be
calculated from the retained scores alone; the original row and
reconstruction are needed.

**Exercise 5 (computational).** Compare the leading planes before and
after the G10 injection, ignoring axis signs.

**Solution.** Compute the two singular values of the cross-product of
orthonormal loading bases. Their inverse cosines give principal angles.
The independently calculated largest angle is approximately 39.45
degrees. The R recipe in Case A evaluates the same deterministic
geometry. Do not replace the result with the angle from a fit using a
different scale.

### Reproducibility and further reading

The five figures use independent NumPy/SciPy calculations on registry
data and a matched benchmark fixture; no advanced R engine was executed.
The R code declares optional backend requirements. The `pca_diagnose`
reference page contains contrasting examples at different thresholds and
with an injected observation. Chapters 03 and 24 treat subspace
stability, Chapter 05 addresses missingness and probabilistic models,
and Chapters 20–22 develop classical variable metrics and redundancy.
Their classical formulas should not be transferred to incompatible
sparse or contamination-resistant fits without an explicit derivation.

## Extended investigation. Influence, contamination and scientific responsibility

### A diagnostic result must specify the reference fit

The main case study compares contaminated and uncontaminated synthetic
measurements. In a real experiment the uncontaminated matrix is
generally unknown. A useful diagnostic can still be constructed by
fitting a reference model, recording its geometry, and measuring how
sensitive that geometry is to each observation. The interpretation is
fundamentally different from comparing a contaminated sample against a
known truth. A deletion diagnostic compares two estimates obtained from
overlapping data; it does not establish that either estimate represents
the population. This distinction matters particularly when the sample is
small or the data contain several observations from an uncommon but
scientifically legitimate treatment condition.

Three properties should be distinguished in the diagnostic record. An
observation is extreme if its position is unusual relative to a
specified reference distribution or geometry. It is influential if
changing its inclusion or weight changes an estimate appreciably. It is
erroneous if there is independent evidence that the recorded measurement
is wrong or does not belong to the intended study. The three properties
need not coincide. A legitimate extreme observation may be influential,
an incorrectly transcribed observation may lie near the center and have
little geometric influence, and a cluster of moderately unusual
observations may collectively alter the fit while each individual
observation has little effect. A statistical diagnostic cannot decide
whether the laboratory report was incorrectly transcribed. That decision
requires information about the data collection and the scientific
protocol.

For a crop trial, consider a drought-stressed treatment whose plants
have extremely low yield and high concentrations of a particular
nutrient due to growth dilution. The treatment may be a real
experimental response, not contamination. Removing those plots because
they appear far from the cloud would change the experimental population
and possibly invalidate treatment comparisons. A more defensible
approach is to investigate why the pattern occurs, compare the scores
and residuals within the treatment and assess the influence of the
entire treatment group if the scientific question concerns
generalization across treatments. If a known transcription error is
discovered, record both the original and corrected values with their
provenance. The sensitivity analysis should not become an undocumented
replacement for the primary dataset.

The geometric interpretation also depends on which center and scale are
used. Under covariance PCA a change of unit can alter the fitted
directions, so an extreme value on one measurement may dominate. Under
correlation PCA the same extreme value can change the sample standard
deviation, reducing the relative influence of that feature in the
standardized matrix while simultaneously changing its correlation with
other features. A comparison of two independently standardized fits
therefore mixes changes in the scale with changes in joint variation. If
the intended analysis is sensitivity of the complete pipeline, such
changes belong in the comparison. If the intended analysis is the
influence on directions in a common reference metric, hold the scaling
fixed or map the directions into that common metric before comparing
them. The following deletion example uses covariance PCA precisely to
avoid an unreported change in variable scaling.

### Leave-one-observation-out perturbations of the centered scatter

An exact update formula explains why distant observations can have a
large effect. Let the sample mean be $`\mu`$ and the unnormalized
centered cross-product be

``` math
M=\sum_{i=1}^n(x_i-\mu)(x_i-\mu)^\top.
```

Remove the observation $`x_i`$ temporarily. Write $`z_i=x_i-\mu`$. The
new mean is $`\mu_{-i}=\mu-z_i/(n-1)`$. After expanding the remaining
cross-products around their new center, the updated matrix is

``` math
M_{-i}=M-\frac{n}{n-1}z_i z_i^\top.
```

This is a rank-one downdate of the unnormalized scatter, with a
coefficient that accounts for the shift of the sample mean. The new
sample covariance divides by $`n-2`$, whereas the original covariance
divides by $`n-1`$. The change in denominator is a common source of
misleading comparisons of raw eigenvalues. The downdate formula can be
verified directly by summing centered products over the retained rows.
It applies to unweighted complete covariance PCA, not to a general
preprocessing pipeline that reestimates nonlinear transformations,
observation weights or marginal scales on deletion.

The formula provides a way to understand influence without assuming
normality. The outer product of the centered deleted observation has
operator norm equal to its squared Euclidean norm. Therefore an
observation far from the sample mean can cause a large change in the
scatter. But the change in eigenvectors also depends on the relative
orientation of the observation and the spectrum of the reference. An
observation lying almost exactly along an already dominant,
well-separated direction may increase its estimated variance without
rotating the leading plane much. A smaller observation with a direction
between nearly tied components can cause a more noticeable rotation.
Consequently the norm of the observation alone is not an adequate
measure of influence on an eigenspace.

In the G10 fixture, an independent Python calculation refits ordinary
covariance PCA eighty times, temporarily omitting each row in turn and
retaining the first two directions. For each refit, the maximum
principal angle between its leading plane and the full-sample leading
plane is calculated. Row one produces the largest angle, 39.75797
degrees. The median across all eighty temporary deletions is only
0.371744 degrees, and the smallest angle is about 0.022949 degrees.
These are descriptive sensitivities, calculated relative to the fitted
contaminated sample. They are not probabilities of contamination, and
the extreme value is not a hypothesis test. In this synthetic fixture
the injected row is known from the data generation record; a comparable
diagnostic on real data would not reveal that fact without additional
evidence.

Notice that the angle after deleting the first row is not exactly the
same as the angle between the entire contaminated and uncontaminated
matrices described earlier in this chapter. Deletion leaves seventy-nine
observations, whereas the original clean fixture contains eighty.
Replacing the known contaminated row by its original value and
temporarily omitting the row are distinct perturbations. The modest
difference between their angles is scientifically understandable.
Comparing a fit with a deleted observation against a fit with the
original measurement restored answers different questions. The former
assesses sensitivity to inclusion, while the latter assesses the effect
of a known data alteration. A report must label which operation was
performed.

\
`x10`` ``<-`` ``get_case``(``'G10'``)``$``x`\
`vfull`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``x10``,scale``=``FALSE``)``)``$``v``[``,``1``:``2``,drop``=``FALSE``]`\
`angle`` ``<-`` ``function``(``V``,``W``)`` ``{`\
`  ``cval`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``V``,``W``)``,nu``=``0``,nv``=``0``)``$``d`\
`  `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`acos`](https://rdrr.io/r/base/Trig.html)`(`[`pmin`](https://rdrr.io/r/base/Extremes.html)`(``1``,`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``0``,``cval``)``)``)``)``*``180``/``pi`\
`}`\
`a10`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x10``)``)``,``function``(``i``)`` ``{`\
`  ``vminus`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``x10``[``-``i``,,drop``=``FALSE``]``,scale``=``FALSE``)``)``$``v``[``,``1``:``2``,drop``=``FALSE``]`\
`  ``angle``(``vfull``,``vminus``)`\
`}``,`[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)``)`\
[`c`](https://rdrr.io/r/base/c.html)`(``maximum``=`[`max`](https://rdrr.io/r/base/Extremes.html)`(``a10``)``,row``=`[`which.max`](https://rdrr.io/r/base/which.min.html)`(``a10``)``,median``=`[`median`](https://rdrr.io/r/stats/median.html)`(``a10``)``,minimum``=`[`min`](https://rdrr.io/r/base/Extremes.html)`(``a10``)``)`\
`# Verify the centered scatter downdate separately.`\
`zc`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``x10``,scale``=``FALSE``)`\
`M`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``zc``)`\
`Mminus`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``x10``[``-``1``,,drop``=``FALSE``]``,scale``=``FALSE``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``Mminus``-``(``M``-`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x10``)``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x10``)``-``1``)``*`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``zc``[``1``,``]``)``)``)``)``<``1e-8``)`

The full dataset remains unchanged. When interpreting the resulting
diagnostic, consider whether multiple observations share a plot, plant
or other experimental unit. Deleting one row from a
repeated-measurements experiment may disrupt the time series without
removing the independent unit responsible for the influence. A
sensitivity analysis at the plot level would remove the complete set of
its records. In a block design one might compare the influence of each
block if the concern is generalization across blocks. Such deletions may
create an incomplete or even disconnected treatment design. Check
estimability of the scientific contrasts before comparing adjusted
profiles. A generic observation-level diagnostic is not an adequate
substitute for a design-aware sensitivity analysis.

### Collective influence and the limitations of single-deletion diagnostics

Single-deletion diagnostics are useful when an observation has an
individual effect on the fitted geometry. They can fail when several
atypical observations support each other. Imagine that several samples
have been measured by an instrument with a systematic calibration shift.
Their common direction might become a leading component. Removing only
one of these samples leaves the other samples supporting that direction,
so the change in the fitted plane may be small. This is one
manifestation of masking: the unusual subset helps determine the
reference against which it is judged. Conversely, ordinary samples may
appear unusually far from a reference that has been distorted by the
subset, a phenomenon sometimes described as swamping. A diagnostic that
relies on a single classical fit should be interpreted in light of these
possibilities.

A practical strategy is to examine measurement metadata alongside scores
and residuals. Plot instrument batch, analytical date, field block and
operator as supplementary labels without including them as active
numerical variables. A pattern concentrated in one assay batch may
suggest a laboratory issue, but it can also coincide with a treatment or
sampling date. If batch and treatment are confounded, the score geometry
alone cannot separate their effects. Additional controls, repeated
assays, or a suitable experimental model may be necessary. A rowwise
estimator that downweights a batch can make a plot visually cleaner
while removing part of a real treatment signal. The scientific question
is whether the batch effect is nuisance variation relative to the
target, not whether the alternative estimator produces tighter groups.

Cellwise contamination poses a different problem. One unusually measured
entry does not necessarily render the other measurements on the same
sample unusable. A method that discards or strongly downweights the
entire row can lose valid information about the remaining traits. A
method that models unusual cells separately can preserve more
information, provided the distinction between the underlying
low-dimensional structure and exceptional entries is identifiable under
its assumptions. In high dimensions even a small probability of cellwise
error can produce a substantial probability that a row contains at least
one affected entry. Under independent equal cell contamination
probabilities, that row probability is one minus the probability that
every cell is clean. This calculation is a model-based illustration, not
a claim that real assay errors are independent across cells or rows.
Batch effects and processing errors often create dependence.

### Comparing penalized representations without transferring classical identities

Sparse PCA changes the optimization target to favor a representation
with fewer nonzero coefficients. This can support interpretation when
numerous features are redundant or when follow-up assays are costly. It
also introduces a tradeoff: a sparse direction may capture less variance
than the unconstrained direction, and the selected support can change
abruptly when the tuning parameter changes. In a nutrient study,
choosing a smaller set of assays could be useful for future monitoring,
but a sparse solution should not be described as a set of causal
nutrients. A coefficient can be zero because another correlated feature
carries similar information, because the penalty is strong, or because
the sample happened to support an alternative representation. Selection
is conditional on the fitted model and its tuning parameter. The
interpretation of sparse PCA models — including how far a sparse support
can be read substantively — is examined in the third part of the review
by Camacho et al. ([2025](#ref-Camacho2025)).

An instructive mathematical contrast is the reconstruction of a matrix
by two arbitrary directions that are not orthogonal. For a
full-column-rank matrix $`Q`$, the orthogonal projector onto its span is

``` math
P=Q(Q^\top Q)^{-1}Q^\top.
```

Simply multiplying $`QQ^\top`$ is not generally a projection unless the
columns are orthonormal. If two sparse coefficient vectors are
normalized individually but are not mutually orthogonal, their outer
products can double-count variation in their common direction. The
appropriate measure of the geometric reconstruction by their span uses
the projector above, or a QR decomposition that gives an orthonormal
basis. This geometric comparison does not redefine the algorithm’s
original scores, which may have been constructed by a method-specific
regression or deflation procedure. Report that distinction. Do not
compute ordinary PCA variance percentages by summing squared sparse
coefficients unless the estimator’s contract establishes that the
identity applies.

For a low-rank plus sparse decomposition, an additional ambiguity
concerns the decomposition itself. Suppose an observed matrix contains a
single large entry in an otherwise zero row and column. That isolated
entry is both a sparse matrix and a rank-one matrix. Without assumptions
about the distribution of the low-rank structure and the pattern of
sparse errors, there is no unique reason to assign it to one component
of the decomposition rather than the other. Convex penalties can select
a particular decomposition, but computational uniqueness of a penalized
solution does not establish that its sparse matrix corresponds to
biological errors. In agricultural measurements, an unusual nutrient
concentration in a particular cultivar could be part of the biological
signal rather than an assay artifact. Validation against independent
reference measurements, known simulated errors, or replicated laboratory
assays is needed to assess the interpretation.

### A sensitivity ledger for the methods chapter

A defensible comparison should specify the unchanged elements of the
analysis: active variables, row identifiers, intended measurement scale
and target rank. Then state which elements are reestimated in each
alternative fit. If a robustly centered geometry is compared to
classical centering, the two coordinate origins differ. If a sparse
model changes the active support, a comparison of individual
coefficients may no longer be meaningful without mapping to the same
full variable space. When comparing reconstructed values, apply the same
inverse transformation and evaluate error in the scientific units or in
a stated common metric. A method that fails to return an admissible fit
for one of the scenarios must be recorded as a failure rather than
removed from the comparison table.

In a simulation, record the indices and magnitudes of deliberately
injected errors, along with the original clean reference. Measure
recovery of the intended subspace, reconstruction error for clean cells,
and the behavior on contaminated cells separately. If the method returns
flags, assess detection and false flags relative to the known injection
pattern. In a real dataset these ground-truth indicators are normally
unavailable. Avoid labeling every flag as a correctly identified error.
A sensitivity table can report how estimated directions and scores
change across plausible preprocessing and estimator choices, with the
scientific interpretation conditional on the observed data. This is more
informative than declaring the alternative with the largest explained
variance or the smallest number of flagged observations to be superior.

The objective of diagnostics is an auditable investigation of the
measurement process and the geometry, not the production of an
attractive figure by discarding inconvenient records. The independent
deletion calculations above demonstrate a specific numerical
perturbation of the G10 fixture. The remaining R examples are intended
for future runtime validation. Their role is to help the reader
reproduce the comparison on the original, unmodified dataset and to
distinguish numerical evidence about the fitted geometry from decisions
about the scientific validity of the observations.

### Separate the uncertainty of a diagnostic from the uncertainty of a decision

The stability of a diagnostic ranking can itself be investigated. For
example, a study could define a fixed reference model from a set of
control plots and use independent repeated measurements to examine
whether the same samples consistently have large orthogonal residuals.
This is a different exercise from recalculating a fitted model after
every omission. The frozen-reference assessment asks whether departure
from a particular pattern persists across measurements; the refit
assessment asks whether a given sample substantially determines the
estimated pattern. When controls are measured repeatedly on the same
instrument, the uncertainty calculation should preserve that dependence.
With few controls or substantial drift, the estimated reference geometry
may itself be too uncertain to support sharp diagnostic categories.

If a follow-up assay is expensive, the diagnostic ranking may be used to
prioritize which samples should be inspected first. The final action
should still rely on laboratory records, repeated assays, or other
independently relevant evidence. A decision threshold selected to
maximize detection of known synthetic errors can be evaluated on further
independent simulated scenarios, but it cannot be treated as a
calibrated error probability for a different real experiment. Report the
cost of false flags as well as missed errors, particularly when an
entire plot or treatment could be excluded as a consequence. This
provides a scientific rationale for a sensitivity analysis that retains
all original records rather than presenting only the most visually
convenient fit.

## References

Camacho, José, Age K. Smilde, Edoardo Saccenti, Johan A. Westerhuis, and
Rasmus Bro. 2025. “All Sparse PCA Models Are Wrong, but Some Are Useful.
Part III: Model Interpretation.” *Chemometrics and Intelligent
Laboratory Systems* 266: 105498.
<https://doi.org/10.1016/j.chemolab.2025.105498>.

Candes, Emmanuel J., Xiaodong Li, Yi Ma, and John Wright. 2011. “Robust
Principal Component Analysis?” *Journal of the ACM* 58 (3): 1–37.
<https://doi.org/10.1145/1970392.1970395>.

Zou, Hui, Trevor Hastie, and Robert Tibshirani. 2006. “Sparse Principal
Component Analysis.” *Journal of Computational and Graphical Statistics*
15 (2): 265–86. <https://doi.org/10.1198/106186006X113430>.
