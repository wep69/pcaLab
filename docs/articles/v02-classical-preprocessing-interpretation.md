# Classical PCA in Practice: Preprocessing, Scores, Loadings, Biplots, Prediction, and Supplementary Information

**Reading edition for pcaLab 0.8.0.9008.** The chapter contains
mathematical derivations, synthetic registry datasets, independent
numerical reference figures and R recipes. All R examples are
intentionally unevaluated. No R package output, performance measurement,
or runtime validation is claimed. The original infographic is a
conceptual summary; the five additional figures are independent
calculations and explicitly labeled.

![Original infographic for v02, preserved from
09D.](figures09D/pcaLab_02.svg)

Original infographic for v02, preserved from 09D.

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

## Part I. Define the geometry before fitting a model

A PCA workflow begins with an estimand, not a request for a colourful
biplot. In agronomy, the same matrix of plot measurements can be used to
describe overall variability, treatment profiles, nutrient relationships
or predictors of an independently measured response. These are different
questions. Ordinary PCA is an unsupervised summary of variation in the
active variables. It does not estimate a treatment effect, identify a
causal nutrient response, or validate prediction of crop yield. The
distinction between preprocessing and interpretation is central to the
applied tutorial by Bro and Smilde ([2014](#ref-BroSmilde2014)) and the
overview by Jolliffe and Cadima ([2016](#ref-JolliffeCadima2016)). The
present chapter develops a reproducible classical workflow using the
same registered datasets as the integrative chapter, including contrasts
between covariance, correlation and weighted geometries.

### Learning objectives and data contract

The reader will learn to audit measurement units, choose preprocessing
explicitly, distinguish scores from loading coefficients and
correlations, derive exact contributions and representation metrics,
construct a mathematically consistent biplot, project new rows without
refitting and assess the effect of observation weights. Three
contrasting studies use G01 (heterogeneous crop measurement units), G07
(synthetic nutrient concentrations with supplementary yield) and G02
(weighted generic experimental profiles). In all cases the observed
values are synthetic, not findings from a real crop trial. G02 contains
unitless generic responses, so no agronomic units are assigned to them.
Treatment, observation identifiers, block labels and weights are
metadata rather than active variables.

A data contract should include the identity of each independent unit,
the measurement occasion, an ordered list of active variables, their
units and legal ranges, the intended treatment factors and missing-value
codes. A numeric ID is not a continuous trait. A repeated record may
correspond to a different occasion on the same unit rather than to an
independent unit. A row average from six blocks and an individual plot
belong to different active populations. Inspecting the contract avoids
errors that a numerical PCA algorithm cannot detect. The package’s
`pca_doctor` and `pca_preprocess` can warn about numerical properties,
but they cannot establish that the recorded unit or treatment is
scientifically correct.

### Centering, scaling and transformation

For a matrix $`X`$ and a vector of centers $`\mu`$, the processed values
are often

``` math
Z_{ij}=\frac{g_j(X_{ij})-\mu_j}{s_j},
```

where $`g_j`$ is a transformation and $`s_j`$ is a positive scale
factor. The common identity transformation with sample mean and sample
standard deviation produces correlation PCA. Setting $`s_j=1`$ produces
covariance PCA. Centering removes the origin convention from the
variance problem. Scaling changes the metric. Transforming changes the
biological quantity to which the geometry refers. For example, a
log-like transformation can make relative changes more comparable than
absolute changes but should not be selected solely to increase the
leading variance share. Transformations may require nonnegative data;
zero values, detection limits and the interpretation of inverse
transformations must be reviewed.

With $`D=\operatorname{diag}(s_1,\ldots,s_p)`$, correlation PCA solves
an ordinary covariance problem for $`Z=(X-\mathbf 1\mu^\top)D^{-1}`$. In
original measurement coordinates the distance between two rows in this
geometry is $`(x_i-x_l)^\top D^{-2}(x_i-x_l)`$. Thus changing units
without scaling changes distances, whereas changing units and
recomputing consistent standard deviations preserves standardized
coordinates for positive multiplicative conversions. Translation by a
constant also leaves centered geometry invariant. An arbitrary change of
scaling can move a group, rotate the dominant axes and change which
variable seems important. None of these changes is a software fault if
the metric has genuinely changed.

Covariance PCA is scientifically reasonable when common units or
explicit relative costs make raw variation meaningful. It may also be
useful when the magnitude of variation in physical units is the target,
such as comparable spectral channels. Correlation PCA is often
appropriate for crop traits with different units or orders of magnitude.
Pareto and range scaling are compromises with their own sensitivity to
variation and extreme values. No rule makes all of them interchangeable.
For example, giving a noisy low-variance variable equal standardized
variance can amplify measurement noise; a high-variance variable may
carry substantial scientific information rather than dominate
undesirably. Review the reliability of every active trait before
scaling.

## Part II. Exact classical interpretation

### Scores and variance

For the centered processed matrix, let $`S=Z^\top Z/(n-1)`$, with
$`Sv_h=\lambda_hv_h`$ and unit eigenvectors. The score for observation
$`i`$ and component $`h`$ is $`t_{ih}=z_i^\top v_h`$. Scores are
observation coordinates in the fitted geometry. The component covariance
is diagonal, and the variance of score column $`h`$ is $`\lambda_h`$. A
scatterplot of two components shows only the retained coordinates, so
distance in that plot is no greater than distance in the full processed
space when both axes have the same physical plot scale. A pair of
observations can appear close in the plot while being separated in an
omitted direction. If axes are drawn with different physical scales,
visual angles and distances may also be distorted by the display.

The variance explained by a component is its eigenvalue divided by the
total trace of the covariance matrix. Do not use only the sum of
retained eigenvalues as the denominator. A rank-two fit of five
standardized variables has total variance five even if it stores just
two positive eigenvalues. A figure showing only retained axes can
therefore have a cumulative endpoint less than one hundred percent. This
is correct. The residual energy reflects the variance omitted by
compression, not necessarily the variance of random measurement error.

### Coefficients, correlations and contributions

The unit eigenvector entries $`v_{jh}`$ are coefficients of the score
linear combination. Their squares sum to one for each ordinary axis.
Define the variable-component correlation $`r_{jh}`$ by using the
covariance of the $`j`$th processed variable with score $`t_h`$:

``` math
\operatorname{Cov}(Z_j,t_h)=(Sv_h)_j=\lambda_hv_{jh}.
```

If the marginal sample standard deviation of processed variable $`j`$ is
$`s_{Z,j}>0`$, then

``` math
r_{jh}=\frac{\sqrt{\lambda_h}v_{jh}}{s_{Z,j}}.
```

For a unit-variance PCA, this simplifies to
$`r_{jh}=\sqrt{\lambda_h}v_{jh}`$. A coefficient may be large while the
corresponding correlation is small on a low-variance axis. For example,
if $`v_{jh}=0.8`$ and $`\lambda_h=0.1`$ in correlation geometry, the
correlation is approximately 0.253 even though the coefficient is large.
The contribution to axis $`h`$ is $`100v_{jh}^2=64\%`$. The squared
correlation is only 0.064. These are three distinct quantities and
answer different questions.

In classical PCA, $`C_{jh}=100v_{jh}^2`$ describes the percentage
contribution of variable $`j`$ to the unit coefficient norm of component
$`h`$. The squared correlation $`r_{jh}^2`$ describes the fraction of
standardized variation of variable $`j`$ represented by that axis. A
communality for a retained set $`H`$ is $`\sum_{h\in H}r_{jh}^2`$. For a
full basis of positive-variance axes the sum is one, apart from
numerical error. For a truncated set it is no greater than one. This
statement relies on the ordinary orthogonal geometry; it cannot be
applied without qualification to sparse directions, arbitrary weighted
coordinates or nonlinear latent representations. For observations, the
squared cosine of the angle to a retained axis is $`t_{ih}^2/\|z_i\|^2`$
when the denominator is positive. An observation at the origin has
undefined directional quality, not zero biological significance.

The Ovalles-Collins rule uses a coefficient threshold derived from the
corresponding correlation under standardized classical PCA. Chapter 21
gives the historical derivation and Chapter 26 explains how the
bootstrap frequency depends on eligible resamples. This chapter
emphasizes the prerequisite geometry. A single numerical threshold on
the raw coefficients is not a universal selection procedure. A highly
represented nutrient may be redundant with another, while a poorly
represented nutrient may be critical for a scientific question outside
the first two axes.

### Biplots and correlation circles

The SVD $`Z=UDV^\top`$ supports a family of biplot factorizations
([Gabriel 1971](#ref-Gabriel1971)). For the retained directions and
$`0\leq\alpha\leq1`$, set $`A=U_kD_k^\alpha`$ and
$`B=V_kD_k^{1-\alpha}`$. Then $`AB^\top=\widehat Z_k`$. The common
symmetric choice $`\alpha=1/2`$ distributes singular-value scaling
between the row and variable coordinates. At $`\alpha=1`$, the row
coordinates are ordinary scores and the column coordinates are unit
eigenvector coefficients. The inner products approximate processed
matrix entries. Neither the distance from a variable arrow tip to an
observation nor the acute angle between arbitrary displayed arrows has a
universal interpretation for every scaling. A correlation circle is a
different variable display: it uses correlations with scores, has a
unit-radius reference, and does not generally share the same units as
the row scores. If vector lengths are magnified for visibility in a
combined plot, the factor must be reported and the resulting geometry
must not be interpreted as the unmodified mathematical factorization.

## Part III. Three contrasting cases

### Case A. Crop traits with different units (G01)

The four response columns are yield in t/ha, height in cm, leaf N and
leaf P in g/kg. The synthetic experiment contains 24 distinct plot
records. Before analysis examine the magnitude of each marginal
variation and whether it is scientifically appropriate for height and
nutrient units to contribute directly to a Euclidean distance. The
following independent figure uses a logarithmic display of marginal
standard deviations; each quantity retains its original unit. The bar
heights should not be interpreted as comparable physical uncertainties
across incompatible measurement scales.

![Figure 1. Marginal standard deviations in original, heterogeneous
units; not directly comparable physical magnitudes. Source: G01.
Independent Python reference.](figuresR03/02-01-trait-scales.svg)

Figure 1. Marginal standard deviations in original, heterogeneous units;
not directly comparable physical magnitudes. Source: G01. Independent
Python reference.

A comparison of covariance and correlation PCA is useful as a
sensitivity analysis. The latter uses an explicit sample standard
deviation for each variable. To demonstrate invariance, multiply yield
by 1000 to express the same quantity in kg/ha, fit both versions and
compare covariance eigenspectra and standardized projectors. The
covariance geometry changes; the correlation geometry should agree
within rounding error. This exercise is preferable to simply stating
that standardization is always necessary. The unit conversion creates no
new observation and does not change any biological relation. It changes
the numbers supplied to a covariance analysis and therefore changes that
analysis’s objective.

\
`g`` ``<-`` ``get_case``(``"G01"``)``; ``X`` ``<-`` ``g``$``x`\
[`pca_doctor`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)`(``X``, scale``=``TRUE``)`\
[`pca_preprocess`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)`(``X``, center``=``TRUE``, scale``=``TRUE``, transform``=``"none"``, na_action``=``"fail"``)``$``audit`\
`Xkg`` ``<-`` ``X``; ``Xkg``[``,``1``]`` ``<-`` ``1000``*``Xkg``[``,``1``]`\
`f.raw`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``, scale``=``FALSE``, ncomp``=``4``)`\
`f.kg`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``Xkg``, scale``=``FALSE``, ncomp``=``4``)`\
`f.std`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``, scale``=``TRUE``, ncomp``=``4``)`\
`f.std.kg`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``Xkg``, scale``=``TRUE``, ncomp``=``4``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``f.std``$``eigenvalues``-``f.std.kg``$``eigenvalues``)``)``<``1e-8``)`\
[`pca_teach_scaling`](https://wep69.github.io/pcaLab/reference/pca_teach_scaling.md)`(``X``)``$``data`\
[`pca_teach_scores`](https://wep69.github.io/pcaLab/reference/pca_teach_scores.md)`(``f.std``)``$``data`

![Figure 2. Treatment labels are overlaid after fitting standardized G01
traits. Source: G01. Independent Python
reference.](figuresR03/02-03-scores.svg)

Figure 2. Treatment labels are overlaid after fitting standardized G01
traits. Source: G01. Independent Python reference.

The treatment labels are added only after the ordinary PCA has been
fitted. A separated cloud is a descriptive observation; its apparent
distinctness can depend on the axis choice and projection. It does not
establish a significant treatment effect. The formal question requires
the randomized design and appropriate multivariate or univariate
inference. If the researcher instead wishes to characterize treatment
profiles, fit an experimental PCA of treatment means or adjusted means,
preserve replication information and interpret the geometry relative to
that new active matrix. Reusing all 24 rows for a mean-level
interpretation without changing the estimand would be misleading.

### Case B. Nutrient concentrations and supplementary yield (G07)

G07 contains 72 synthetic observations with concentrations of N, P, K,
Ca and Mg, measured in g/kg. Yield in t/ha is a supplementary variable.
It is excluded from the active PCA, so the axes describe nutrient
variation rather than maximizing an association with yield. Even common
concentration units do not necessarily imply similar marginal variances:
the natural scales of nitrogen and phosphorus concentrations differ.
Compare two scientifically distinct choices, covariance and correlation
PCA, and report which one serves the nutrient question.

![Figure 3. Different variance shares after covariance and correlation
PCA on five nutrient concentrations. Source: G07. Independent Python
reference.](figuresR03/02-02-scaling-spectrum.svg)

Figure 3. Different variance shares after covariance and correlation PCA
on five nutrient concentrations. Source: G07. Independent Python
reference.

Under correlation PCA, the eigenvalues are approximately 2.753470,
1.614762, 0.499654, 0.074767 and 0.057347. The first two axes explain
87.36% of standardized variation. This result does not diagnose nutrient
sufficiency. A DRIS or CND analysis would require its own reference
population, transformations or compositional assumptions and validation.
Here the purpose is descriptive multivariate characterization. A strong
correlation between a supplementary yield measurement and an active
score may motivate a separate predictive or experimental analysis. It
does not establish the optimal nutrient concentration, and it must not
be interpreted as a fertilizer recommendation.

![Figure 4. Correlations between active nutrient variables and scores,
not unit eigenvectors. Source: G07. Independent Python
reference.](figuresR03/02-04-circle.svg)

Figure 4. Correlations between active nutrient variables and scores, not
unit eigenvectors. Source: G07. Independent Python reference.

The circle displays the two correlations for each nutrient. The distance
of an arrow tip from the origin measures representation in the selected
plane: squared distance equals the two-axis communality. The angle
between two correlation vectors approximates their original variable
correlation only to the extent that both variables are well represented
in the plane and the omitted terms are small. Inspect full correlation
matrices and variable-level representation before declaring that two
nutrients are interchangeable. Report whether a redundancy judgment is
statistical, physiological or practical.

\
`g7`` ``<-`` ``get_case``(``"G07"``)``; ``X7`` ``<-`` ``g7``$``x`\
`f7`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``5``)`\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(``f7``, type``=``"eigenvalues"``)`\
[`pca_teach_loadings`](https://wep69.github.io/pcaLab/reference/pca_teach_loadings.md)`(``f7``)``$``data`\
[`pca_teach_biplot`](https://wep69.github.io/pcaLab/reference/pca_teach_biplot.md)`(``f7``, dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``)``$``data`\
[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f7``, components``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``)`\
[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f7``, components``=``1``:``2``, cutoff``=``.50``)`\
[`pca_supplementary`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md)`(``f7``, variables``=`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``yield``=``g7``$``data``$``yield_t_ha``)``)`

#### Frozen projection and held-out observations

When a new sample is projected onto a training PCA, the active variables
must have identical names, order and meaning. Apply the training
transformation, center and scale before multiplying by the stored
loadings. Re-estimating the mean or standard deviation on the new batch
would change the coordinate system and invalidate comparison with the
original score plot. For a new row the reconstruction is
$`\hat z=tV_k^\top`$, and the inverse preprocessing converts it to the
original measurement units when the model supports that operation.
Record the distances or reconstruction residuals of the new rows as
potential indicators of domain shift, not as automatic exclusion
criteria. A projection is well defined geometrically even if a new
sample lies outside the region represented by the training sample.
Scientific extrapolation remains a distinct issue.

\
`train`` ``<-`` ``1``:``54``; ``test`` ``<-`` ``55``:``72`\
`ft`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``[``train``,,drop``=``FALSE``]``, scale``=``TRUE``, ncomp``=``2``)`\
`new`` ``<-`` ``X7``[``test``,,drop``=``FALSE``]`\
`Tnew`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``ft``, newdata``=``new``)`\
`Znew`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``new``)``,``2``,`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``X7``[``train``,``]``)``,``"-"``)``,`\
`              ``2``,`[`apply`](https://rdrr.io/r/base/apply.html)`(``X7``[``train``,``]``,``2``,``sd``)``,``"/"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``Tnew``-``Znew`[`%*%`](https://rdrr.io/r/base/matmult.html)`ft``$``loadings``)``)``<``1e-8``)`\
`Rnew`` ``<-`` ``Znew``-``Tnew`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``ft``$``loadings``)`\
[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``Rnew``^``2``)``)`

The split is deterministic for demonstration, not a recommended
randomization plan for a real field study. If related samples share
genotype, plot or site, split at the appropriate independent-unit level.
Repeated selection of components based on the holdout set turns it into
a tuning set; a final independent evaluation is then required.
Supplementary variables measured on active rows can be correlated with
scores without affecting the fit, but this association remains an
in-sample description.

### Case C. Weighted profiles and denominator conventions (G02)

The balanced-block fixture contains 30 generic response profiles, four
active variables and a positive illustrative weight column. The weights
do not represent certified inverse measurement variances. Their presence
is an opportunity to study weighted geometry, not an instruction to
prefer weighted analysis. Observation weighting can encode target
representation or reliability when those meanings are externally
justified. Define normalized weights $`w_i=a_i/\sum_i a_i`$, weighted
center $`\mu_w=\sum_iw_ix_i`$, and a weighted scatter matrix in a chosen
processed space,

``` math
S_w=\sum_iw_i(z_i-\mu_{w,z})(z_i-\mu_{w,z})^\top.
```

This formula uses normalized weights with sum one. Equal weights produce
the population-denominator scatter $`Z^\top Z/n`$, not the usual sample
covariance $`Z^\top Z/(n-1)`$. For centered data the eigendirections
agree but eigenvalues differ by the factor $`(n-1)/n`$. Some weighted
covariance conventions include a degrees-of-freedom correction; compare
implementations only after harmonizing the definition. The pcaLab
weighted engine preprocesses first, then recenters in the processed
space with the normalized observation weights. With `scale=TRUE`, the
original scaling factors are ordinary sample standard deviations, not
weighted standard deviations. This is a specific implementation
contract. The resulting weighted trace is generally not the number of
variables.

![Figure 5. Observation weights with unit variable weights; the scale is
estimated before weighted recentering. Source: G02, illustrative
weights. Independent Python
reference.](figuresR03/02-05-weighted-spectrum.svg)

Figure 5. Observation weights with unit variable weights; the scale is
estimated before weighted recentering. Source: G02, illustrative
weights. Independent Python reference.

The independent unit-variable-weight reference produces eigenvalues
1.887488, 1.007138, 0.789281 and 0.263376. The unweighted and weighted
spectra should not be compared as if their total variance and
denominator were identical. In addition to observation weights, the
engine allows variable weights. It transforms the geometry and
subsequently normalizes directions in the processed coordinates. The
general weighted fit is marked as not supporting ordinary variance
partition identities. Do not apply the classical
contribution/correlation formulas or ordinary reconstruction identities
indiscriminately to the resulting axes. A special unit-variable-weight
example does permit an exact independent check of weighted eigenvalues.

\
`g2`` ``<-`` ``get_case``(``"G02"``)``; ``X2`` ``<-`` ``g2``$``x`\
`w`` ``<-`` ``g2``$``data``$``weight``; ``w`` ``<-`` ``w``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``w``)`\
`Z2`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``X2``)``; ``Z2`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``Z2``,``2``,`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``Z2``*``w``)``,``"-"``)`\
`Sw`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z2``*`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``w``)``)`\
`fw`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X2``, method``=``"weighted"``, scale``=``TRUE``,`\
`              weights``=``w``, ncomp``=``4``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``fw``$``eigenvalues``-`[`eigen`](https://rdrr.io/r/base/eigen.html)`(``Sw``,symmetric``=``TRUE``)``$``values``)``)``<``1e-8``)`\
`fw``$``extra``$``variance_partition_valid`

## Part IV. Diagnostics, decisions and reporting

### Choosing a geometry without circular reasoning

A defensible sensitivity study fixes the scientific question and defines
a small number of plausible preprocessing alternatives before inspecting
the most favourable separation. Fit each alternative, compare the active
geometry, examine the variable contribution and representation, and
report differences. If the objective is prediction, choose
transformations, scaling and rank within the training data or nested
validation. If a transformation is selected because it produces the most
separated treatment groups, the resulting separation is exploratory and
cannot be treated as a prespecified significance test. The same problem
occurs when a nutrient subset is chosen using a correlation with yield
and then the same association is reported as independent evidence.

A fit should retain its preprocessing contract and the identifiers of
active rows. Numeric matrix multiplication does not know which column is
nitrogen. A swapped column can produce plausible scores in the wrong
coordinate system. A robust workflow checks names explicitly and refuses
inconsistent units or missing columns. The retained number of components
is an analysis parameter rather than an intrinsic property of the entire
crop population. For comparisons across fits, align signs for
well-separated axes and compare orthogonal projectors where components
are nearly tied. Visual comparison alone is insufficient when coordinate
signs, units or active rows differ.

### Reporting template

Report the active variables and units; observational or experimental
unit; missingness handling; transformations; center and scale; type and
meaning of weights; eigenvalue convention; retained dimensions; score
and loading definitions; supplementary labels; and numerical or
scientific checks. For a weighted analysis give the original weight
source and normalization. For a biplot state whether arrows are raw
coefficients, correlations, or a factorization with a declared scaling.
For supplementary projection state that training parameters were frozen.
Separate descriptive group patterns from formal design-based inference.
Archive the complete fitted object and session information. Do not
report a figure’s aesthetic separation as evidence of predictive
accuracy.

### Group overlays and the different meanings of a region

After fitting an ordinary PCA, the centroid of group $`g`$ is the mean
of its score vectors, $`\bar t_g=\sum_{i\in g}t_i/n_g`$. Because the
frozen projection is linear, this is the projection of the group mean in
the same geometry. It is generally not the score of a new PCA fitted to
the matrix of group means, since that new fit estimates a different
covariance and may use a different center and scale. This distinction is
central in experimental applications. A centroid is a descriptive
location; a region around it must be defined carefully.

The package offers different region conventions for two retained axes.
`data_chisq` uses the group score covariance to draw a descriptive
chi-square-shaped data ellipse. `mean_chisq` divides that covariance by
group sample size and draws a mean-reference region. `circle_chisq` uses
the mean of the two marginal variances divided by group size to obtain a
circular approximation. `bootstrap` resamples scores within groups to
construct an ellipse from the resulting centroid covariance. That last
operation is conditional on the already fitted score geometry; it does
not include uncertainty from refitting the PCA. None of these
conventions is automatically a calibrated confidence region for
arbitrary experimental dependence or a test of pairwise group
differences. In particular, a region in a small group may be degenerate
if the score covariance is rank deficient. The package restricts
confidence-type regions for individual experimental fits.

\
`g`` ``<-`` ``get_case``(``"G01"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``$``x``,scale``=``TRUE``,ncomp``=``3``)`\
`# Descriptive overlay, not a test of treatments.`\
`summary_groups`` ``<-`` `[`pca_group`](https://wep69.github.io/pcaLab/reference/pca_group.md)`(``f``,``g``$``data``$``trt``,dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``,region``=``"data_chisq"``)`\
`summary_groups``$``centroids`\
[`pca_group`](https://wep69.github.io/pcaLab/reference/pca_group.md)`(``f``,``g``$``data``$``trt``,dims``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``)``,region``=``"none"``)``$``centroids`

Use the registry identifier to match every label to the correct row. If
the data matrix was reordered, the metadata must be reordered using the
same identifiers. A useful integrity check is to permute rows and labels
together, fit the same PCA, then compare group centroids after
accounting for sign changes and spectral ambiguity. Permuting labels
without moving the rows is instead a change in the scientific grouping.
These two operations should never be confused. For an experiment, report
which plots constitute active observations, whether a region summarizes
dispersion or uncertainty of a mean, and which uncertainty sources are
excluded. Chapter 17 develops frozen projections with experimental means
and repetitions, and Chapter 32 develops the corresponding figures.

### Exercises and worked solutions

**Exercise 1 (conceptual).** Would changing leaf N from g/kg to mg/kg
alter an ordinary covariance PCA? Would it alter a correlation PCA?

**Solution.** A positive conversion multiplies the variance by the
square of the factor and covariances with other columns by that factor.
Covariance PCA can change substantially. Standardization divides by the
consistently transformed standard deviation, so the correlation geometry
is invariant up to numerical rounding.

**Exercise 2 (conceptual).** A nutrient has a large coefficient on PC3
but a small squared correlation with PC3. Can both statements be true?

**Solution.** Yes. In correlation PCA, $`r^2=\lambda_3v^2`$. If
$`\lambda_3`$ is small, the correlation is small even when the
coefficient is large. Contribution, defined by the squared unit
coefficient, is not the fraction of that variable’s variance represented
by the axis.

**Exercise 3 (conceptual).** A point in a score plot lies near a
nitrogen arrow tip. Does this directly identify its nitrogen
concentration?

**Solution.** Only the appropriate row-variable inner product in a
specified biplot factorization approximates the processed measurement.
Visual proximity to an arrow tip has no general interpretation. A
correlation arrow is not in score units. Inspect the actual
reconstructed or observed nutrient concentration.

**Exercise 4 (computational).** For G07, calculate the proportion of
standardized variance explained by PC1 and PC2 and verify the total
variance.

**Solution.** The sum of the first two eigenvalues is about 4.368232;
dividing by five yields approximately 0.873646. The complete eigenvalue
sum is five. A rank-two fit should not renormalize the retained
eigenvalues to sum to one. Case B provides the R recipe and the
independent numerical ledger.

**Exercise 5 (computational).** For an equal-weight centered matrix with
30 rows, derive the relation of weighted and unweighted eigenvalues.

**Solution.** The normalized weights are $`1/30`$. Thus
$`S_w=Z^\top Z/30=(29/30)S`$. Eigenvectors coincide except for signs or
tied-axis rotations; the eigenvalues are multiplied by $`29/30`$.
Reproduce this on G02 with `rep(1,30)` and compare the
unit-variable-weight fit to ordinary sample covariance PCA. This
comparison does not imply that the full general weighted engine has the
same variance-partition contract as classical PCA.

### Reproducibility and further reading

The independent figures are generated from G01, G07 and G02 and their
definitions are recorded in the figure inventory. The R code is authored
for the current package API but has not been executed in this reading
edition. Chapter 12 covers the data contract, Chapter 17 develops
supplementary projection and centroids, Chapters 20–22 develop variable
metrics and screening, and Chapter 03 examines rank and inference.
Consult the documented `pca_fit`, `pca_teach_scores`,
`pca_teach_loadings`, `pca_teach_scaling` and `pca_teach_biplot`
examples for additional contexts.

## Extended investigation. Designing and auditing the metric

### Measurement scales and transformations as scientific choices

A useful way to plan classical PCA is to write down the intended
dissimilarity between two observations before performing any
eigendecomposition. If the active variables are measured in different
units, Euclidean distance in those units combines quantities that are
not directly comparable. After diagonal scaling by positive factors, the
squared distance becomes a weighted sum of squared differences in the
original measurements. The weights are inversely proportional to the
squared scaling factors. The common practice of dividing by sample
standard deviations assigns equal importance to a difference of one
observed standard deviation in each column. It does not establish equal
scientific importance of the traits. It simply provides a reference
metric that is invariant to positive changes of unit.

Consider two plots measured for yield and tissue nitrogen. If the
nitrogen assay is highly precise but the yield measurements contain
substantial harvest noise, standardization gives both noisy and precise
variation unit marginal variance. An investigator who knows the error
variances from an external repeatability experiment might instead prefer
scaling relative to those uncertainties. The resulting geometry would
emphasize departures that are large compared with measurement error.
This approach requires independent information about measurement
precision and should not be inferred automatically from the observed
covariance matrix. A high observed variance can be caused by real
biological heterogeneity, measurement error, or both. Conversely, a
small observed variance might reflect a tightly controlled trait or a
narrow sampling range. The choice of scaling should be justified using
the intended interpretation, not only the numerical values in a scree
plot.

A logarithmic transformation changes more than units. For positive
concentrations, differences of logarithms represent logarithms of
ratios, so the geometry becomes sensitive to proportional rather than
absolute changes. When an assay spans several orders of magnitude, this
may be more interpretable than a linear transformation. It cannot be
applied blindly to zeros, values below detection, or negative
corrections from a laboratory baseline. A transformation such as the
logarithm of one plus a measurement is mathematically defined for values
greater than negative one, but its scientific meaning depends on the
measurement unit and the chosen additive constant. Changing grams to
milligrams before applying this transformation need not leave the result
invariant. A protocol should specify the actual transformation and its
unit, rather than merely stating that the variables were normalized.

The same warning applies to derived variables. An investigator may
calculate a nutrient ratio and include it alongside the original
concentrations. This can duplicate information about the numerator or
denominator in a nonlinear form. The resulting PCA is not automatically
wrong, but its metric represents an explicitly enlarged feature set. Two
highly related columns can effectively give extra emphasis to one
physiological process. Including total biomass together with several
component biomasses can likewise create exact or near linear
dependencies. Before standardization, document the biological meaning of
each active feature and identify derived columns. If a derived variable
is scientifically useful for interpretation but should not determine the
axes, include it as supplementary information. This makes the
distinction between defining the geometry and interpreting it visible in
the analysis record.

### What the correlation circle leaves out

The correlation circle is often read as a complete map of relations
among variables. It is more accurately a factorization of part of the
sample correlation matrix. In the standardized complete case, write the
correlation matrix as a sum of outer products of the columns of the
correlation-loading matrix. For variables $`j`$ and $`l`$,

``` math
R_{jl}=\sum_{h=1}^p r_{jh}r_{lh}.
```

The dot product of the two arrows in a retained plane estimates only the
terms from the retained axes. The remaining correlation can be either
positive or negative. A small dot product in the plane does not prove
that two variables are uncorrelated. Similarly, arrows that appear
nearly parallel are not sufficient evidence of strong redundancy if
either arrow has a short length. If both arrows are long, the omitted
terms are constrained more tightly. Cauchy-Schwarz gives a useful upper
bound on the absolute omitted correlation:

``` math
\left|R_{jl}-\sum_{h\leq k}r_{jh}r_{lh}\right|\leq\sqrt{(1-h_j^2)(1-h_l^2)}.
```

Here the notation $`h_j^2`$ denotes the communality in the retained
space, not a diagonal leverage for observations. This distinction avoids
a common collision of symbols between variable representation and
observation diagnostics. The bound follows because the omitted
correlations are the inner product of the omitted loading vectors. Each
vector has squared length equal to one minus the retained communality.
The maximum magnitude of their inner product occurs when the omitted
vectors are proportional. The actual omitted term may be much smaller.
The bound is therefore a way of assessing the resolution of the plot,
not a substitute for computing the full correlation.

The independent G07 calculation illustrates this issue. The sample
correlation between N and P is 0.473300, while the dot product of their
arrows in the first two components is 0.441928. The omitted part is
positive, about 0.031372. The communalities of N and P are approximately
0.697472 and 0.964423, respectively. The bound on the omitted magnitude
is about 0.104, which is consistent with the computed difference. The
largest absolute discrepancy between any of the ten distinct variable
pairs in this five-variable example is about 0.182971. Therefore, a plot
that captures more than eighty-seven percent of total standardized
variance can still omit a nontrivial part of a particular pairwise
association. The point is not that the circle is unreliable; it is that
a figure of reduced dimension should be accompanied by a transparent
account of what has been omitted.

\
`z7`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``get_case``(``'G07'``)``$``x``)`\
`s7`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z7``)`\
`L7`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``s7``$``v``,``2``,``s7``$``d``/`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``z7``)``-``1``)``,``'*'``)`\
`Rfull7`` ``<-`` `[`cor`](https://rdrr.io/r/stats/cor.html)`(``z7``)`\
`Rplane7`` ``<-`` `[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``L7``[``,``1``:``2``,drop``=``FALSE``]``)`\
`res7`` ``<-`` ``Rfull7``-``Rplane7`\
`h7`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``Rplane7``)`\
`bound7`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`outer`](https://rdrr.io/r/base/outer.html)`(`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``0``,``1``-``h7``)``,`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``0``,``1``-``h7``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``res7``)``-``bound7``)``<``1e-8``)`\
[`c`](https://rdrr.io/r/base/c.html)`(``full``=``Rfull7``[``1``,``2``]``,plane``=``Rplane7``[``1``,``2``]``,omitted``=``res7``[``1``,``2``]``,`\
`  max_pair``=`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``res7``[`[`upper.tri`](https://rdrr.io/r/base/lower.tri.html)`(``res7``)``]``)``)``)`

This recipe uses base R to reproduce the independent reference, rather
than pretending that every PCA method supports a correlation-loading
identity. An extension for teaching is to calculate the same
decomposition after retaining one, two, three and four directions. The
error for a particular pair need not decrease monotonically in absolute
value as directions are added, because omitted terms can cancel each
other. The sum of squared errors over the entire matrix, however, has
the familiar spectral approximation property when the matrix is
reconstructed from its leading eigenvectors and eigenvalues. This
distinction between global loss and an individual matrix entry parallels
the distinction between overall explained variance and
observation-specific representation.

For a nutrient study, one might be interested specifically in the
association between N and P rather than in the average error of the
correlation matrix. In that situation a selected plane that represents P
extremely well but N only moderately well may be insufficient for the
substantive question. The solution is not necessarily to retain every
component in the plotted figure. One can report the full correlation
alongside the projected association and show a further component pair if
needed. A properly labeled table of the omitted contributions is often
more informative than trying to encode every relationship in a single
biplot. This is particularly important for variables whose small overall
contribution to the leading axis nevertheless has clear physiological
meaning.

### Biplot scaling and a second exact factorization

A biplot places observation markers and variable markers in a shared
coordinate system. The construction has a precise algebraic meaning when
it is based on a truncated singular value decomposition. Let the
retained SVD be $`U_kD_kV_k^\top`$. For any fixed exponent $`a`$, define
observation coordinates and variable coordinates by

``` math
A=U_kD_k^a,\qquad B=V_kD_k^{1-a}.
```

Then $`AB^\top`$ is exactly the same truncated reconstruction for every
exponent, as long as the retained singular values are positive when a
negative exponent is used. The choice of exponent determines which set
of markers has the most direct metric interpretation. With the
observation-oriented convention, the row coordinates are ordinary scores
and the distances between them match the retained Euclidean distances.
With a variable-oriented convention, the row coordinates are normalized
left singular vectors and variable marker inner products carry the
retained cross-product structure. A symmetric split distributes singular
values between both kinds of marker. None of these changes the matrix
product, but each changes the appearance of the plotted distances and
arrows.

An additional visual multiplication of variable arrows is common when
observation coordinates and variable coordinates have very different
magnitudes. Such a factor changes the displayed matrix product unless it
is accounted for explicitly. A reader cannot then recover reconstructed
measurements by taking unadjusted dot products of marker positions. This
is a graphical design choice, not a new PCA estimator. The chapter on
three-dimensional visualization will explain the specific vector scaling
exposed by pcaLab. For the present derivation, the following base R
example keeps the factorization exact. It also avoids claiming that a
package’s particular biplot helper implements a convention that has not
been checked.

\
`for`` ``(``a`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``,``.5``,``1``)``)`` ``{`\
`  ``Dk`` ``<-`` ``s7``$``d``[``1``:``2``]`\
`  ``A`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``s7``$``u``[``,``1``:``2``,drop``=``FALSE``]``,``2``,``Dk``^``a``,``'*'``)`\
`  ``B`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``s7``$``v``[``,``1``:``2``,drop``=``FALSE``]``,``2``,``Dk``^``(``1``-``a``)``,``'*'``)`\
`  ``target`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``s7``$``u``[``,``1``:``2``,drop``=``FALSE``]``,``2``,``Dk``,``'*'``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)\
`    `[`t`](https://rdrr.io/r/base/t.html)`(``s7``$``v``[``,``1``:``2``,drop``=``FALSE``]``)`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``A`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``B``)``-``target``)``)``<``1e-8``)`\
`}`

A scientist should distinguish three commonly combined graphical claims.
The first concerns distances among observations, the second concerns
correlations among variables, and the third concerns the reconstruction
of individual entries. A plot may prioritize one or two of these without
giving each an equally direct interpretation. For instance, plotting
correlations as unit-circle arrows beside ordinary scores is useful for
interpretation but does not by itself guarantee the exact SVD biplot
factorization. A caption should identify the convention instead of using
a generic phrase such as standard biplot. When comparing results across
packages, the same biplot data can appear markedly different simply
because the plotting conventions differ. The correct first comparison is
therefore the underlying score and coefficient matrices, followed by
their explicitly documented graphical scalings.

### A supplementary outcome does not turn PCA into a predictive model

Nutrient concentrations in G07 define the active geometry. Yield is
available as a supplementary outcome. This allows a scientifically
useful exploratory calculation: how much of the observed variability in
yield is associated linearly with a particular score? But the answer
should not be mistaken for a validated prediction of yield from
nutrients. A regression fitted after examining the score plot, choosing
the number of components, and deciding which variables are important
uses information from the same dataset at several stages. Its fitted
association is conditional on those decisions. If the intention is
prediction, the entire analysis pipeline must be fitted anew in training
data and evaluated in held-out independent units.

There is an exact training identity that helps clarify the relationship
between PCA and regression. For centered supplementary values $`y`$ and
orthogonal positive-variance scores, ordinary least squares onto the
retained score matrix yields coefficients equal to the inner product
with each score divided by that score’s squared norm. The fitted outcome
is the projection of $`y`$ onto the retained left singular subspace. Its
squared multiple correlation with the observed outcome equals the sum of
the squared individual score correlations. This result is an in-sample
algebraic identity. It does not imply that the most variable score is
the most predictive one. A low-variance component may explain a large
fraction of outcome variation if the outcome follows that direction. A
high-variance component may be irrelevant to the response despite
dominating the active feature matrix.

In a field experiment the inferential interpretation is more demanding.
If nutrient concentration and yield are both affected by treatment,
their association may reflect common causes rather than a direct
nutrient effect. If concentrations were measured after treatment,
adjusting yield for concentrations may change the estimand of the
treatment effect. If nutrient status is itself determined partly by
growth dilution, the direction of causation cannot be inferred from a
score correlation. These considerations apply regardless of how accurate
the descriptive PCA is. Use a separate experimental model or causal
design for causal questions. The supplementary PCA association should be
presented as descriptive evidence and used to formulate hypotheses that
can be evaluated with an appropriate design.

For a prediction study with multiple sites or seasons, the validation
unit should reflect the anticipated use of the model. Randomly splitting
observations from the same plot or closely related samples can produce a
misleadingly optimistic estimate of performance. Holding out entire
sites, genotypes, or seasons is often more relevant when the objective
is transfer to a new environment, although the feasibility depends on
the number of independent units and the desired generalization target.
The preprocessing estimates, selected rank, regression coefficients, and
any variable screening rules should all be confined to training data
within each outer validation split. A final evaluation should not reuse
the held-out results to choose the final pipeline.

### Weighting, effective sample size and reporting the intended population

Observation weights change the empirical distribution represented by the
analysis. Giving a plot twice the weight of another is conceptually like
asking the fitted geometry to approximate the first plot more strongly.
This may be justified by a sampling scheme, a target representation, or
a known precision difference. Those are not interchangeable
interpretations. If weights represent population frequencies, the
weighted average may describe a defined target population. If weights
represent measurement reliability, they may emphasize precisely measured
observations. If weights are chosen retrospectively because an
observation is inconvenient, the resulting analysis can obscure rather
than resolve the scientific issue.

For nonnegative weights normalized to sum to one, the reciprocal of the
sum of squared weights is a descriptive effective sample size. It equals
the number of rows when all weights are equal and decreases as weight
becomes concentrated. This quantity is useful for showing concentration,
but it does not establish an inferential degrees of freedom for a
general weighted PCA. A correction to the weighted covariance
denominator may have a particular rationale under independent sampling
with fixed weights; it is not a universal correction for survey weights,
replicate weights, inverse variance weights, or correlated experimental
observations. The package’s unit-variable-weight example in the main
chapter deliberately uses the stated normalized-weight convention. A
report should not silently substitute an effective sample size
correction merely to match another package’s printed eigenvalues.

Consider a trial with six observations per treatment but unequal
reliability due to instrument conditions. If one decides to compute
weighted treatment means first, that changes the profiles submitted to
PCA. If one decides to assign weights to rows after constructing
treatment means, that changes the geometry of the profile-level
analysis. If one weights the individual observations without aggregating
them, within-treatment variation remains in the analysis and can
influence the axes. These are three distinct uses of weights. They can
produce different directions even when the same raw numerical weights
appear somewhere in each pipeline. Document the stage at which weights
operate and their normalization within or across groups. The weight
column in the synthetic G02 fixture has no external precision
interpretation; it is a teaching example of a mathematically specified
operation.

A sensible reporting record for a weighted study includes the range of
weights, their sum before normalization, and a description of
observations with unusually high weights. It also includes the actual
preprocessing parameters used, since scaling based on ordinary sample
variance differs from scaling based on the weighted scatter. A
sensitivity analysis may compare the stated weighted geometry with the
corresponding equal-weight geometry. Such a comparison should use the
same scientific response columns and should identify whether the center
and scale are reestimated. If comparing directions, map them into a
common coordinate metric first or compare the induced fitted
reconstructions rather than angles between coefficients that refer to
incompatible scales. Scientific interpretation then rests on what the
weights and scaling were meant to represent, rather than on choosing
whichever result seems most favorable.

### Practical check before issuing a figure

A reviewer should be able to reconstruct the plotted matrix from the
analysis record. Confirm that supplementary metadata are not active,
that the stated number of active columns agrees with the covariance
trace when standardized, and that arrows are labeled according to the
actual graphical scaling. Check the original units before interpreting a
coefficient as the effect of one unit of the measurement. A coefficient
in standardized coordinates represents a direction in a scaled feature
space, not a regression slope or a marginal treatment effect. If
measurements are transformed nonlinearly, reconstructing a row on the
original scale may produce a quantity that is not the arithmetic mean of
individual original-scale reconstructions. This matters when the study
compares treatment profiles.

Include numerical checks alongside plots: the maximum difference between
the reconstructed and observed matrix at full supported rank, the
variance represented by the plotted axes, and the variable-level
communalities. For observations, consider reporting residual norms or
pointwise representation rather than assuming every point is faithfully
represented because the first two axes explain a large percentage. For
supplementary outcomes, report the association as descriptive and state
whether it contributed to any choice of rank. If it did, an independent
validation becomes especially important. The objective of these checks
is to preserve the link between the scientific question, the metric, the
fitted coordinates and the message communicated by the figure.

For reproducibility, store the ordered column names and the fitted
preprocessing parameters together with the retained directions. If a
laboratory changes its reporting units in a later batch, convert the new
measurements to the original units before applying the frozen
transformation, rather than estimating a new scale and labeling its
coordinates as the old ones. An apparent shift after a unit change is an
avoidable artifact, whereas a shift after a documented and harmonized
measurement process can motivate a substantive investigation.

## References

Bro, Rasmus, and Age K. Smilde. 2014. “Principal Component Analysis.”
*Analytical Methods* 6 (9): 2812–31.
<https://doi.org/10.1039/C3AY41907J>.

Gabriel, K. Ruben. 1971. “The Biplot Graphic Display of Matrices with
Application to Principal Component Analysis.” *Biometrika* 58 (3):
453–67. <https://doi.org/10.1093/biomet/58.3.453>.

Jolliffe, Ian T., and Jorge Cadima. 2016. “Principal Component Analysis:
A Review and Recent Developments.” *Philosophical Transactions of the
Royal Society A* 374: 20150202.
<https://doi.org/10.1098/rsta.2015.0202>.
