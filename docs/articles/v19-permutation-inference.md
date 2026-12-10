# Permutation inference and variable associations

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
> 0.8.0.9013. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Permutation inference and associations: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_19.svg)

Permutation inference and associations: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A visually separated cultivar cloud can arise from a batch effect or a
chance pattern in high-dimensional data. A valid permutation procedure
specifies which associations are destroyed and which structure is
preserved. A columnwise permutation null is plausible only for suitably
exchangeable observations. In a designed experiment, unit-level
assignments and block structure must be respected.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on permutation inference and variable
associations; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### 15. Descriptive PCA is not automatically inferential PCA

Classical PCA always returns ordered components. Even independent noise
variables produce a largest eigenvalue and a first principal component.

The question is whether the observed structure is stronger than expected
under an explicit null reference.

#### 15.1 Standardized PCAtest-style permutation inference

[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md) is
designed for centered, unit-variance classical PCA geometry.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`ptest`` ``<-`` `[`pca_test`](https://wep69.github.io/pcaLab/reference/pca_test.md)`(`\
`  ``fit``,`\
`  nperm ``=`` ``999``,`\
`  alpha ``=`` ``0.05``,`\
`  variable_tests ``=`` ``TRUE``,`\
`  adjust ``=`` ``"BH"``,`\
`  seed ``=`` ``42`\
`)`\
\
`ptest``$``global`\
`ptest``$``axes`

The function provides:

- global structure statistics `Psi` and `Phi`;
- axis-wise rank-of-roots/eigenvalue evidence;
- variable loading-index evidence;
- variable-PC correlation evidence;
- multiplicity-adjusted results.

#### 15.2 Publication tables

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"inference_global"``,`\
`  inference ``=`` ``ptest`\
`)`\
\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"inference_axes"``,`\
`  inference ``=`` ``ptest`\
`)`

#### 15.3 Axis inference figure

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"inference_axes"``,`\
`  inference ``=`` ``ptest`\
`)`

#### Interpretation

A small permutation p-value for an axis indicates that the observed
eigenvalue or corresponding axis statistic is unusually large under the
specified null reference. It does not test treatment separation, causal
relevance, or biological importance.

Group hypotheses require methods designed around those groups, such as
ASCA for designed multivariate experiments or another appropriate
multivariate inferential model.

------------------------------------------------------------------------

### A small verification: Monte Carlo resolution

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`B`` ``<-`` ``999``; ``exceed`` ``<-`` ``4`\
`(``exceed``+``1``)``/``(``B``+``1``)`` ``# finite simulation resolution`

### Applied agronomy exercise

Compare independent Gaussian traits with a constructed common latent
factor. Examine the null distribution of the leading eigenvalue and the
observed value. Increase the number of permutations and report Monte
Carlo resolution. Contrast a large descriptive loading with an
association statistic and explain why neither establishes causality.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

The legacy tests and processed-row bootstrap are restricted to supported
unstructured fits. For experimental fits, use the design-aware pipeline
where appropriate; it is not a general design-based significance test. A
small p value does not validate a biological mechanism. See Camargo
(2022) for a related PCA testing framework.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_test()`

Implements PCAtest-style Psi, Phi, rank-of-roots, loading-index, and
variable-PC correlation null distributions. Monte Carlo p-values use the
(b + 1)/(B + 1) correction so they are never zero.

\
[`pca_test`](https://wep69.github.io/pcaLab/reference/pca_test.md)`(`\
`  ``x``,`\
`  nperm ``=`` ``999L``,`\
`  alpha ``=`` ``0.05``,`\
`  variable_tests ``=`` ``TRUE``,`\
`  adjust ``=`` ``"BH"``,`\
`  seed ``=`` ``NULL`\
`)`

- **x:** A pca_fit object or numeric data.

- **nperm:** Number of column-wise random permutations.

- **alpha:** Significance level.

- **variable_tests:** Test loading indices and variable-PC correlations.

- **adjust:** Multiple-testing method for variable-level p-values.

- **seed:** Optional seed.

**Returns:** A structured permutation-inference object.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`tst`` ``<-`` `[`pca_test`](https://wep69.github.io/pcaLab/reference/pca_test.md)`(``fit``, nperm ``=`` ``49``, seed ``=`` ``1``)`\
`tst``$``global`\
`tst``$``axes`

#### `pca_associate()`

Associate original variables with principal components

\
[`pca_associate`](https://wep69.github.io/pcaLab/reference/pca_associate.md)`(`\
`  ``fit``,`\
`  test ``=`` ``NULL``,`\
`  boot ``=`` ``NULL``,`\
`  alpha ``=`` ``0.05``,`\
`  min_sign_stability ``=`` ``0.8`\
`)`

- **fit:** A pca_fit object.

- **test:** Optional result from pca_test().

- **boot:** Optional result from pca_boot().

- **alpha:** FDR threshold.

- **min_sign_stability:** Minimum bootstrap sign stability for the
  combined flag.

**Returns:** Long-form variable-by-component table combining effect
size, representation, inference, and stability.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``2``)`\
`bt`` ``<-`` `[`pca_boot`](https://wep69.github.io/pcaLab/reference/pca_boot.md)`(``fit``, nboot ``=`` ``30``, seed ``=`` ``1``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`pca_associate`](https://wep69.github.io/pcaLab/reference/pca_associate.md)`(``fit``, boot ``=`` ``bt``)``)`

#### `pca_boot()`

Bootstrap PCA uncertainty with component alignment

\
[`pca_boot`](https://wep69.github.io/pcaLab/reference/pca_boot.md)`(`\
`  ``fit``,`\
`  nboot ``=`` ``999L``,`\
`  refit ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"same"``, ``"classical"``)``,`\
`  conf ``=`` ``0.95``,`\
`  seed ``=`` ``NULL`\
`)`

- **fit:** A fitted pca_fit object with loadings.

- **nboot:** Number of bootstrap resamples.

- **refit:** “same” attempts the same linear engine; “classical”
  evaluates stability of the local PCA geometry.

- **conf:** Confidence level.

- **seed:** Optional seed.

**Returns:** Bootstrap distributions and confidence intervals for
eigenvalues, PVE, loadings, and correlations.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``2``)`\
`bt`` ``<-`` `[`pca_boot`](https://wep69.github.io/pcaLab/reference/pca_boot.md)`(``fit``, nboot ``=`` ``50``, seed ``=`` ``1``)`\
`bt``$``eigenvalue_ci`\
`bt``$``sign_stability`

#### `pca_stability()`

Assess component and subspace stability

\
[`pca_stability`](https://wep69.github.io/pcaLab/reference/pca_stability.md)`(`\
`  ``fit``,`\
`  nboot ``=`` ``500L``,`\
`  kmax ``=`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``fit``$``ncomp``, ``10L``)``,`\
`  seed ``=`` ``NULL``,`\
`  refit ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"same"``, ``"classical"``)`\
`)`

- **fit:** A pca_fit object.

- **nboot:** Number of bootstrap resamples.

- **kmax:** Largest nested subspace dimension assessed.

- **seed:** Optional seed.

- **refit:** Bootstrap refit target: “same” for supported engines or
  “classical” for an explicitly requested local Euclidean-PCA
  sensitivity analysis.

**Returns:** Stability summaries based on matched loading similarity and
principal angles of leading spectral subspaces.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``, ncomp ``=`` ``3``)`\
`st`` ``<-`` `[`pca_stability`](https://wep69.github.io/pcaLab/reference/pca_stability.md)`(``fit``, nboot ``=`` ``40``, seed ``=`` ``1``)`\
`st``$``summary`

## Expanded scientific tutorial (R06)

> **Reproducibility.** All new figures and numerical tables are
> independent Python calculations on synthetic teaching datasets or
> explicitly constructed mathematical examples. R code is supplied for
> local execution and is not evaluated in this reading edition.

\
`read_r06`` ``<-`` ``function``(``id``)`` ``{`\
`  ``path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, ``"datasets"``,`\
`                      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``id``, ``".csv"``)``, package``=``"pcaLab"``)`\
`  ``if`` ``(``!`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Teaching dataset not found; install the updated pcaLab source."``)`\
`  ``utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``, stringsAsFactors``=``FALSE``, check.names``=``FALSE``,`\
`                  colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`}`

### What an inferential statement about PCA means

Classical principal component analysis always returns directions of
maximal sample variance, even for independent measurements. A scree plot
with a leading root is therefore not, by itself, evidence of a
population association. An inferential extension must specify a
statistic, a null hypothesis, a sampling or randomization model, and a
reference distribution. The logic of PCAtest (Camargo, 2022) provides
one useful route for a standardized classical PCA under an
independent-column reference. The current
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md)
implementation follows that style of inference. It should not be
confused with a multivariate treatment test, a test for causal effects
of nutrients on yield, or a general inference procedure for all of the
advanced engines in pcaLab.

The scientific target of this chapter is evidence against a reference in
which observed marginal values remain unchanged but the pairing of
values across variables is disrupted. A researcher measuring soil pH,
clay and cation exchange capacity may want to know whether the
covariance pattern is stronger than patterns produced by unrelated
empirical columns. This question is sensible for independent,
exchangeable observational units under the chosen null. It does not
identify the process causing association. If the samples come from
multiple horizons of each soil profile, or repeated assessments of a
plot, the original rows are not interchangeable without attention to the
hierarchy. A separate inferential model may be needed for those
observations. Use chapter 13 for the design contract and chapters 23–26
for uncertainty based on explicit sampling plans.

The calculations below use G07 as an independent synthetic observational
teaching case, G02 as an illustrative blocked experiment for contrasting
null constructions, and G12 for a high-dimensional boundary calculation.
The design of G02 and the meaning of its unitless variables must remain
attached to its results. In particular, the columnwise permutations in
the independent Python demonstration are not a treatment-effect test for
that trial. No claim of calibrated type-I error or power is made from
these examples.

### Mathematical basis of a standardized independence reference

Let $`Z`$ denote a centered matrix with sample variance one in every
active column. Its correlation matrix is $`R=Z^\top Z/(n-1)`$, with
trace $`p`$. Under a population null of mutually independent
standardized variables, the target correlation matrix is the identity.
The sample matrix need not equal the identity, even when the null holds,
because sample cross-products fluctuate. A global statistic summarizes
the departure of the sample correlation matrix from the identity. For a
complete spectrum of $`p`$ eigenvalues, including zeros where
applicable, consider

``` math
\Psi=\sum_{h=1}^{p}(\lambda_h-1)^2.
```

To derive its matrix interpretation, use $`R=V\Lambda V^\top`$,
$`V^\top V=I`$ and invariance of the Frobenius norm under orthogonal
transformations. Then

``` math
\Psi=\|R-I\|_F^2=\operatorname{tr}(R^2)-2\operatorname{tr}(R)+p=\operatorname{tr}(R^2)-p.
```

Since the diagonal of $`R`$ equals one, the squared Frobenius norm of
$`R-I`$ is the sum of squared off-diagonal correlations, counted twice
for each distinct pair. A normalized measure is

``` math
\Phi=\sqrt{\frac{\operatorname{tr}(R^2)-p}{p(p-1)}}.
```

For nonconstant standardized columns and the full spectrum, this equals
the root mean square of the off-diagonal correlations. The denominator
uses the number of ordered off-diagonal entries. If $`p=2`$, the
statistic equals the absolute sample correlation. If $`p=1`$, there is
no off-diagonal association to test;
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md)
requires at least two variables.

The two global statistics are monotone functions of the same sum of
squared correlations in this setting. If the same valid null matrices
are used and the full spectral identities hold, their upper-tail
permutation p-values should coincide up to numerical ties. They are not
two independent pieces of evidence for global structure. Requiring both
to meet a threshold does not provide independent confirmation. The
equality of the two reference decisions is an algebraic diagnostic, not
an additional empirical result. Near-zero rounding errors in an
implementation can affect exact comparisons at ties; the formula and
actual null results should be retained for verification.

#### An explicit two-variable calculation

Consider $`R=\begin{pmatrix}1&0.6\\0.6&1\end{pmatrix}`$. The roots are
$`1.6`$ and $`0.4`$. The eigenvectors are proportional to $`(1,1)^\top`$
and $`(1,-1)^\top`$. The global departure is $`(0.6)^2+(-0.6)^2=0.72`$,
and the normalized statistic is $`\sqrt{0.72/2}=0.6`$. If the
correlation changes sign, the roots and both global statistics remain
unchanged, while the leading direction changes from a sum to a contrast.
Thus global strength does not reveal the direction of the association. A
biological interpretation requires inspecting signed relationships and
documenting the chosen component orientation.

The full-rank identity also makes clear why a global test is not a test
of the association of a particular trait with a score. A single tightly
correlated pair may produce a pronounced global departure while other
variables show little relationship. Conversely, a collection of modest
correlations may produce a large sum of squared associations even if no
one coefficient is very high. The global statistic should be accompanied
by effect-size information, the correlation structure and local
diagnostics. A global rejection is not permission to interpret every
axis or variable as significant.

#### High-dimensional spectral caution in the current implementation

The package constructs its standardized geometry using a compact SVD and
limits the returned eigenspectrum to the available centered rank
ceiling. In $`p<n`$ with nonconstant columns this can include the full
$`p`$ roots. In $`p\ge n`$, a full $`p`$-dimensional correlation matrix
also includes structural zero roots omitted by the compact
representation. Suppose the available root vector has length $`r<p`$.
The sum $`\sum_{h=1}^r(\lambda_h-1)^2`$ omits $`p-r`$ terms, each equal
to one. Consequently the numerical Psi value returned by the current
implementation is not necessarily the full Frobenius departure in that
regime. Adding $`p-r`$ restores the full value when the omitted roots
are zeros. The same constant is omitted from observed and null
statistics if the available lengths remain the same. Upper-tail
comparisons are invariant to that common additive shift, but the
uncorrected magnitude should not be reported as the full matrix norm.
Phi uses the sum of squared roots and the original number of variables,
so omitting zero roots does not affect that particular sum.

G12 is a concrete boundary case with 32 observations and 80 variables.
There are at least 49 structural zero roots after centering. A naive
reading of the returned available-root Psi as the full departure would
omit 49 units. This is a documentation limitation in the current
version, not a new estimator modification. A useful local diagnostic is
to construct the full correlation matrix in moderate dimensions, compute
the full Frobenius departure and compare with the available-root
calculation plus the omitted count. Do not infer that an enormous global
statistic in a high-dimensional sample necessarily implies strong
population association; the null distribution also reflects the
dimension-to-sample-size ratio. If the dimension is so large that
explicit correlation construction is prohibitive, one can use the
singular values and trace identities without constructing the full
matrix.

### Permutation mechanics, tail probabilities and decisions

For each independent reference replicate, the values in each active
column are permuted independently across rows, the standardized PCA is
recomputed, and the same statistic is evaluated. The empirical values
and their marginal distributions are preserved, while the original
column pairing is destroyed. Independent column permutation is a
particular null model. It should not be replaced by a common row
permutation of the entire matrix: a common permutation preserves every
row vector and its sample cross-products, so the correlation spectrum
would be unchanged. Neither operation substitutes for a treatment
randomization without design-specific justification.

Suppose the observed upper-tail statistic is $`t_0`$ and $`b`$ of $`B`$
null statistics are greater than or equal to it. The corrected Monte
Carlo p-value used by the package is

``` math
\hat p=\frac{b+1}{B+1}.
```

The equality convention is important when a statistic can tie. The extra
one in the numerator and denominator ensures that the observed statistic
is represented in the reference comparison and that a finite Monte Carlo
p-value is never reported as zero. When no reference statistic is at
least as extreme as the observed value, the report should give
$`1/(B+1)`$, not zero or an arbitrarily small number. Increasing the
number of permutations improves resolution but does not correct an
invalid exchangeability assumption. A badly chosen null with a million
replicates is still a badly chosen null.

When the simulations are conditionally independent draws from a fixed
reference generator, the exceedance count has binomial Monte Carlo
variability conditional on the observed data and null definition. Near a
true conditional tail probability $`p_0`$, the approximate simulation
standard deviation of the exceedance fraction is
$`\sqrt{p_0(1-p_0)/B}`$. This approximation is not a confidence interval
for the biological effect or a guarantee of exact inferential
calibration. It describes uncertainty introduced by simulation. If a
reported decision changes when independent random seeds are used at
modest $`B`$, the analyst should investigate Monte Carlo precision and
avoid selecting the seed that produces the preferred result. A larger
prespecified $`B`$ or a formally specified sequential procedure is
preferable to repeated optional stopping.

![Monte Carlo resolution. Minimum is 1/(B+1), not zero. Independent
Python reference, not an executed pcaLab result.](figuresR06/v19_05.svg)

Monte Carlo resolution. Minimum is 1/(B+1), not zero. Independent Python
reference, not an executed pcaLab result.

The minimum corrected p-value for 19 permutations is 0.05. The
implementation uses strict comparison to alpha for its significance
flags. At alpha 0.05, even the most extreme observed statistic cannot
produce a p-value below alpha with only 19 permutations. A
19-permutation example can illustrate software mechanics, but it is not
adequate for an analysis seeking strict rejection at that level. With
999 permutations the resolution is 0.001. Where adjustment is applied
across many variables, an even finer grid may be required to resolve
adjusted decisions. Specify the planned number of comparisons and the
desired resolution before running the analysis.

### Case A. Global, axis and variable-level inference for G07

The nutrient dataset has five active variables measured across 72
synthetic independent rows. Use it as an example of standardized
correlation geometry with no declared treatment design. Yield remains
supplementary. The observed roots in the independent reference are
approximately 2.75347, 1.61476, 0.49965, 0.07477 and 0.05735. The
leading two roots account for 87.36 percent of standardized inertia.
This is a description of the fitted dataset, not a test statistic for
the influence of fertilization on yield.

The independent global departure is 5.44759, with normalized
root-mean-square association 0.52190. Under 999 independently
permuted-column matrices, the corrected global upper-tail p-value is
0.001. For this particular teaching sample, no null global statistic
reached the observed value. The finding is evidence against the specific
independence reference for the synthetic matrix, conditional on its
assumed exchangeability. It is not an estimate of the magnitude or sign
of a nutrient response. Because the global statistics are related as
shown above, report their values and acknowledge that the p-values are
not independent confirmations.

![G07: global permutation reference. 999 null matrices with preserved
marginals; no experimental treatment test. Independent Python reference,
not an executed pcaLab result.](figuresR06/v19_01.svg)

G07: global permutation reference. 999 null matrices with preserved
marginals; no experimental treatment test. Independent Python reference,
not an executed pcaLab result.

The rank-of-roots procedure compares the first observed root with the
distribution of the first null root, the second observed root with the
distribution of the second null root, and so on. Ordered roots are not
interchangeable: under noise the largest root is systematically greater
than the mean root, while the smallest is systematically smaller. A
common cutoff across all ranks does not respect that order statistic. In
the current package, the axis significance flag requires both global
p-values and the corresponding axis p-value to be strictly below alpha.
It is an implementation of a gatekeeping rule, not a simultaneous
confidence band over all roots or proof that all subsequent axes are
noise.

| PC  | root    | p       |
|-----|---------|---------|
| 1   | 2.75347 | 0.00100 |
| 2   | 1.61476 | 0.00100 |
| 3   | 0.49965 | 1.00000 |
| 4   | 0.07477 | 1.00000 |
| 5   | 0.05735 | 1.00000 |

![G07: rank-of-roots null. Boxplots show the distribution of each
ordered root, not simultaneous confidence bands. Independent Python
reference, not an executed pcaLab result.](figuresR06/v19_02.svg)

G07: rank-of-roots null. Boxplots show the distribution of each ordered
root, not simultaneous confidence bands. Independent Python reference,
not an executed pcaLab result.

Both leading roots had corrected upper-tail p-values of 0.001 in the
independent calculation. The remaining roots yielded p-values of one
under this upper-tail statistic. This result does not prove that these
smaller directions contain no information: the test asks whether each
root is unusually large relative to its ordered null distribution. Small
roots may be evidence of strong correlation constraints, but that is a
different tail question. The current procedure should not be described
as a general two-sided root test.

\
`g7`` ``<-`` ``read_r06``(``"G07"``)`\
`X`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g7``[`[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)``]``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X``)`` ``<-`` ``g7``$``observation_id`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``2``)`\
`tst`` ``<-`` `[`pca_test`](https://wep69.github.io/pcaLab/reference/pca_test.md)`(``f``, nperm``=``999``, alpha``=``.05``, variable_tests``=``TRUE``,`\
`                adjust``=``"BH"``, seed``=``90613``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``tst``$``global``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``tst``$``axes``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``tst``$``global``$``p_value`` ``>`` ``0``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``tst``$``variable_index_q`` ``>=`` ``tst``$``variable_index_p``-``1e-12``)``)`

The test reconstructs the standardized classical geometry from the
original input data, even if the supplied classical fit used covariance
scaling or retained fewer components. Do not assume that a covariance
fit’s descriptive axes correspond to the tested standardized axes. For
example, if a plot has nutrient concentrations and yield as active
variables with different units and a researcher fits unscaled PCA, then
supplies that fit to
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md),
the inference targets the UV-scaled raw matrix rather than the unscaled
displayed fit. A nonlinear transformation performed during the
descriptive fit may also change the geometry. Build the intended
standardized classical model explicitly and use consistent raw or
transformed input according to the scientific target. The test output
includes the standardized loadings and roots for comparison.

#### Variable-level statistics

Two variable-by-component statistics in the current implementation are
the loading index $`I_{jh}=\lambda_h^2v_{jh}^2`$ and the absolute
correlation loading $`|r_{jh}|=\sqrt{\lambda_h}|v_{jh}|`$ for
standardized classical PCA. The loading index can be written
$`\lambda_hr_{jh}^2`$. It is not the same as the contribution percentage
$`100v_{jh}^2`$ and should not be plotted using a contribution axis
label. The statistics may generate different permutation p-values
because the null eigenvalue itself varies between reference replicates.
The observed rank of one statistic within a fixed component can match
the rank of another, while their null comparisons differ. Sign
orientation has no effect on the absolute correlation or squared index.

The current variable-level adjustment is carried out within each
component and separately for the two families of statistics.
Benjamini–Hochberg (BH) adjusted values are not automatically adjusted
jointly across every variable, every retained axis, both test families
and every exploratory model tried by the investigator. Report this
family definition explicitly. If the intended inferential family is the
union of all axes and both statistics, an analyst needs a different
prespecified adjustment and an evaluation of whether its assumptions
apply to the dependent tests. The global and axis gates do not
themselves establish a guarantee for that larger family. Treat the two
local statistics as alternative views rather than search across them
opportunistically for a small value.

| trait   | PC1 index q | PC1 correlation q | PC2 index q | PC2 correlation q |
|---------|-------------|-------------------|-------------|-------------------|
| N_g_kg  | 0.00167     | 0.02250           | 0.82200     | 0.85100           |
| P_g_kg  | 0.00250     | 0.31250           | 0.01000     | 0.29000           |
| K_g_kg  | 0.00167     | 0.00500           | 0.52375     | 0.64250           |
| Ca_g_kg | 0.00167     | 0.22667           | 0.25500     | 0.46333           |
| Mg_g_kg | 0.00600     | 0.36000           | 0.01000     | 0.29000           |

![G07: variable-by-axis inference. BH within each component, separately
for the correlation family. Independent Python reference, not an
executed pcaLab result.](figuresR06/v19_03.svg)

G07: variable-by-axis inference. BH within each component, separately
for the correlation family. Independent Python reference, not an
executed pcaLab result.

The example illustrates the distinction. The independent PC1 index
family yields small BH-adjusted values for all five nutrient variables,
while the PC1 correlation family yields small values for N and K but not
the other three at the illustrative 0.05 level. On PC2, P and Mg have
small adjusted index values but their correlation-family adjusted values
exceed 0.05. Such discrepancies are not necessarily computational
contradictions: the reference statistics and their null distributions
are different. Report the actual metric, observed effect and adjusted
value. Neither family establishes which nutrient is a causal driver of a
component, and the selection of a measurement for a practical panel
should not be based solely on its p-value.

### Case B. Exchangeability and the experimental unit in G02

The blocked dataset G02 consists of five treatment profiles measured
across six complete blocks, with 30 rows and four generic variables.
Treatment labels have a structured incidence pattern. A global
columnwise permutation across all rows destroys treatment pairing and
block structure. A different illustrative operation permutes each active
column within each block, preserving that column’s block-specific
empirical values and totals. These operations define different reference
populations. The second may preserve certain nuisance structure, but it
is not generally a valid randomization test of treatment effects because
it independently changes the cross-variable pairing within plots. A
treatment-label randomization would preserve multivariate plot outcomes
together and reassign treatment labels according to the actual design.
The choice of statistic would also have to target an explicit treatment
effect rather than merely the root of the unlabeled correlation matrix.

![G02: exchangeability changes the reference. Two illustrative
column-permutation references, neither a calibrated treatment test.
Independent Python reference, not an executed pcaLab
result.](figuresR06/v19_04.svg)

G02: exchangeability changes the reference. Two illustrative
column-permutation references, neither a calibrated treatment test.
Independent Python reference, not an executed pcaLab result.

For 399 independently generated reference matrices of each type, the
95th percentile of the leading root was about 1.69067 under unrestricted
permutations and 1.57668 under the illustrative within-block column
permutations. The observed data are unchanged. The reference changes
solely because the randomization operation changes. These are
independent demonstrations, not outputs of a design-aware
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md) and
not evidence that the within-block procedure is the correct treatment
test. The observed difference also does not have a general direction: a
different block-effect pattern or residual covariance could change it in
another dataset.

A correct experimental strategy starts with the actual null hypothesis.
For a sharp no-treatment-effect null in a randomized complete block
design with a known assignment mechanism, it may be possible to permute
treatment labels within blocks, recompute a prespecified multivariate
effect statistic and obtain a randomization reference. For a weak null
about average treatment effects, the same procedure may require
studentization or a model-based argument. In an incomplete block design,
only assignments allowed by the actual design can be used. In split
plots, the whole-plot factor and subplot factor are assigned at
different strata. In a repeated-measures experiment, treatment labels
should move with entire assigned trajectories rather than with isolated
time records. These are conceptual considerations, not claims of a
complete randomization engine in the current package.

The function
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md)
rejects a declared experimental fit through the generic resampling
guard, as do
[`pca_parallel()`](https://wep69.github.io/pcaLab/reference/pca_parallel.md),
[`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md) and
legacy
[`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md) in
their unsupported experimental contexts. That behavior is a
methodological safety feature. Passing `fit$processed_data` or the raw
response matrix strips the design information and may bypass it, but
does not make the inference valid. A user may compute a deliberately
labelled descriptive independence reference externally, as in this
chapter, provided that it is clearly separated from treatment inference.
Do not use an undocumented numeric-matrix conversion to imply that a
design-aware p-value has been obtained.

\
`g2`` ``<-`` ``read_r06``(``"G02"``)`\
`X2`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g2``[`[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)``]``)`\
`meta`` ``<-`` ``g2``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]`\
`d2`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X2``, observation_id``=``meta``$``observation_id``, metadata``=``meta``)`\
`design2`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d2``, ``"trt"``, ``"block"``, design``=``"RCBD"``)`\
`f2`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d2``, ``design2``, level``=``"individual"``, ncomp``=``2``)`\
`refusal`` ``<-`` `[`try`](https://rdrr.io/r/base/try.html)`(`[`pca_test`](https://wep69.github.io/pcaLab/reference/pca_test.md)`(``f2``, nperm``=``19``)``, silent``=``TRUE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``refusal``, ``"try-error"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``f2``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"scree"``,``"cumulative"``)``)``$``recommendations``)`

The expected rejection is checked explicitly; it is not swallowed and
counted as a successful inferential analysis. The valid descriptive
recommendation is evaluated separately. A treatment-effect test could
instead be constructed from a justified multivariate model or
randomization analysis outside this specific API. Its method,
exchangeability restrictions, effect statistic and uncertainty must be
described as such. Bootstrap re-estimation of variable contributions for
an experimental fit addresses sampling stability under an explicit
sampling plan, not the significance of the treatment effect. See
vignette 23 for that distinction.

### Case C. Combining descriptive associations and bootstrap stability without overstatement

Consider a researcher who wants to identify variables that are well
represented by the first two components of G07. They can inspect
standardized score correlations, contributions and communalities
directly. They may also request the independent-column tests described
above and add a legacy bootstrap sensitivity assessment. The function
[`pca_associate()`](https://wep69.github.io/pcaLab/reference/pca_associate.md)
combines a fitted object’s descriptive metrics with optional test and
bootstrap results. A combined flag is a logical screening result under
its chosen conditions, not a new statistical test. In the
implementation, the effect flag compares the stored fractional
contribution with $`1/p`$; optional evidence filters include an axis
significance flag, either of the adjusted local statistics, and a
sign-stability criterion if available. Missing optional evidence can
leave a descriptive flag eligible. A flag based only on contribution
therefore cannot be called significant or stable merely because it has
the same column name as a flag that used additional filters.

There is also an important identity check. The function accesses
supplied inference and bootstrap arrays by position. It warns when a
test is supplied with an uncentered or non-UV-scaled descriptive fit,
but the warning is not a complete validation of row identities, variable
order or the relationship between the test and the original fit. The
analyst should confirm that both objects describe the same variables,
ordering, transformations and axis geometry. Reordering the columns of a
matrix before passing it to
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md) may
change the row positions in the returned test arrays, even if the
spectrum is unchanged. Attaching such a result to a different fit by
position can mislabel evidence. The following recipe checks identities
and compares absolute loadings to account for orientation differences
before combining information. If eigenvalues are tied or nearly tied,
agreement on individual axes may be insufficient, and a subspace-level
interpretation should be preferred.

\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``tst``$``variable_index_q``)``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``f``$``loadings``)``)``)`\
`k`` ``<-`` ``f``$``ncomp`\
`# Only compare absolute loadings when both fits describe the same geometry.`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``f``$``loadings``)`` ``-`` `[`abs`](https://rdrr.io/r/base/MathFun.html)`(``tst``$``loadings``[``,`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,drop``=``FALSE``]``)``)``)`` ``<`` ``1e-6``)`\
`legacy`` ``<-`` `[`pca_boot`](https://wep69.github.io/pcaLab/reference/pca_boot.md)`(``f``, nboot``=``199``, seed``=``90613``)`\
`a0`` ``<-`` `[`pca_associate`](https://wep69.github.io/pcaLab/reference/pca_associate.md)`(``f``)`\
`a1`` ``<-`` `[`pca_associate`](https://wep69.github.io/pcaLab/reference/pca_associate.md)`(``f``, test``=``tst``, boot``=``legacy``, alpha``=``.05``,`\
`                    min_sign_stability``=``.80``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a0``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a1``)`

The legacy bootstrap resamples rows of the already processed matrix and
recenters the draw if centering was originally used; it does not
automatically relearn the original variable scales. Component matching
and signs are handled by the legacy alignment routine. It does not
screen all near-tied eigenvalues for identification. Its loading
intervals should therefore be described as conditional processed-row
sensitivity, not automatically as calibrated original-scale sampling
intervals. If original-scale variability and the sampling design are
relevant, use the plan, execution and alignment modules described in
subsequent vignettes, after checking that the design supports the chosen
sampling scheme.

The sign stability returned by the bootstrap also depends on the chosen
orientation of the reference eigenvector and matching procedure. A score
axis can be multiplied by minus one with no change in the PCA geometry.
Comparing signs without aligning the draw to the reference is
meaningless. After alignment, high sign stability can describe
consistent relative orientation for a named loading under the chosen
sample perturbations; it is still not evidence of a causal positive or
negative relation. If the reference loading is very close to zero, small
numerical or sampling perturbations can produce unstable signs without
substantially affecting the retained subspace. Examine the magnitude,
uncertainty and identification status together.

#### Scientific reporting and diagnostic workflow

A concise but precise report begins with the matrix definition, row
independence assumptions, scale and null construction. It identifies the
number of observed variables, available rank, number of permutations,
treatment of ties and p-value correction. The global statistic is
reported as an effect-size-like departure from a null reference,
together with the actual reference p-value. If both Psi and Phi are
included, acknowledge their algebraic relationship in complete
standardized geometry. Axis comparisons should be labelled rank-specific
upper-tail tests, and the global gate should be distinguished from
family-wise adjustment across roots.

For local associations, provide the observed coefficient, signed or
absolute correlation according to the chosen interpretation,
contribution or representation metric, raw p-value, adjusted value and
precise adjustment family. If multiple families were explored, disclose
them. Separate the role of a threshold in a descriptive screen from
inferential evidence. For bootstrap results, report the number
attempted, number valid and relevant eligibility checks, and identify
whether scaling was re-estimated. The current chapter does not certify
coverage of intervals or calibration of the combined screening flag.
Those claims require dedicated simulation under scientifically plausible
sampling models.

When data are grouped or experimentally designed, a valid analysis might
not use any of the generic permutation results described here. State the
actual assigned unit, design constraints, and method used to construct
the reference. If the appropriate inference is unavailable, report the
descriptive geometry and explicitly identify the inferential gap. This
is preferable to producing an apparently sophisticated p-value that
ignores dependence. For agricultural studies, a useful separation is
between a descriptive covariance pattern across plots, an estimated
treatment contrast, and the variability of that contrast across
environments. Each has a different target population and randomization
or sampling model.

#### A multiplicity audit with a worked BH calculation

Benjamini and Hochberg (1995) introduced the false discovery rate
perspective. The quantity is defined at the level of a multiple-testing
procedure: among rejected hypotheses, it concerns the expected
proportion of false rejections, with an appropriate convention when
there are none. A BH-adjusted p-value is not the posterior probability
that the corresponding null is true. In the current PCA implementation,
the selected adjustment method is passed to
[`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) for each
component-specific vector of loading-index p-values and, separately, for
each component-specific vector of score-correlation p-values. If there
are five traits and two retained axes, the correlation adjustment for
each axis therefore involves five local p-values rather than ten. The
index adjustment is another family. This scope matters when reading the
displayed table. A researcher who wants a claim across the entire table
must decide whether the intended family comprises all of those tests or
a prespecified subset. Post hoc choice of the family after seeing which
results are small undermines the interpretation.

Consider five raw p-values already sorted in ascending order: 0.004,
0.014, 0.030, 0.20 and 0.60. The unmonotonized BH products are the
ordered p-values multiplied by five and divided by their rank, giving
0.020, 0.035, 0.050, 0.250 and 0.600. The adjusted value for a given
rank is the minimum of these products over that rank and subsequent
ranks, capped at one. Here the products are already increasing, so the
adjusted values are unchanged. Under a strict criterion smaller than
0.05, the first two meet the threshold and the third, exactly 0.05, does
not. A display rounded to two decimal places would hide much of this
distinction. Retain the raw and adjusted numeric values. If the first
family were expanded by adding tests from a different axis, the rank
ordering and multiplier would change. Do not compare an adjusted p-value
calculated for one family with another adjusted value as if both had the
same multiplicity scope.

The original BH guarantees require conditions on the testing procedure
and dependence structure. The PCA variables and ordered components are
estimated jointly from the same matrix. Their p-values are generally not
independent, and the two local statistic families are related through
the same fitted eigenspectrum. Applying a familiar adjustment method
does not establish that the complete exploratory workflow controls the
false discovery rate under every possible covariance or design. If the
aim is a formal simultaneous inferential statement, define the family,
reference generator, selection and gatekeeping steps in advance and
assess the combined procedure under appropriate conditions. A
conservative family-wise method can be an alternative for certain
hypotheses, but changing the adjustment alone will not fix invalid null
exchangeability or data-dependent choice of hypotheses. Do not report an
adjustment method as a guarantee of general inferential validity without
such justification.

#### Distinguishing the loading index from a fixed-score correlation test

In ordinary inference about a pre-existing score, one could imagine
assessing the relationship between a trait and that fixed score. Here
the score is constructed from the same traits, including the one being
tested. The correlation of a variable with a score that was selected to
maximize variance has a different reference from the correlation of two
measurements defined in advance. Treating the observed score as fixed
and applying a usual correlation test to the variable that helped
construct it ignores this data-dependent selection. The
independent-column procedure recomputes the eigensystem under the null
in each replicate. This reflects the fitting step and its rank-specific
selection, rather than treating the observed coefficients as fixed
before the data were collected. It also explains why the null
distribution of a large absolute correlation with the leading score can
be substantial even when the original columns have no population
association.

For a supplementary variable not used in the active PCA, a different
inferential question is possible. Suppose yield is measured alongside
the active G07 nutrients but not used in constructing their scores. Its
association with those scores may be assessed descriptively with
matching identifiers. If an inferential analysis is desired, specify
whether the nutrient geometry is fixed from an independent reference
sample or estimated from the same observations, what population the rows
represent, and how the outcome may be randomized under the null. The
current
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md)
variable-level arrays concern the active variables of the standardized
geometry; they do not automatically supply adjusted p-values for
arbitrary supplementary outcomes. Adding yield to the active matrix
solely to obtain a row in that table changes the PCA and the scientific
question. If the goal is prediction, this operation also introduces
outcome leakage. Supplementary-variable inference is a separate
procedure and must be designed accordingly.

#### How a simulation study would assess the complete inference workflow

The independent teaching calculations in this chapter are single-sample
demonstrations. To establish the calibration of a method for a paper,
one would need a repeated simulation design. Specify a data-generating
model under a null of independent variables, choose sample sizes and
dimensionalities, and include marginal distributions representing the
intended application. For each simulated dataset, apply the complete
planned analysis, including preprocessing, number of permutations, any
data-driven component selection, all multiplicity adjustments and the
final reporting rule. Record whether the global test rejects, which axes
are flagged, and which local hypotheses are rejected. Under a fully null
model, the fraction of datasets with any false rejection estimates a
family-wise rejection probability for the specified procedure. If some
local hypotheses are true and others false under a carefully constructed
alternative, the false discovery proportion can be computed per
replicate and averaged. The definition of a true local null must be
scientifically and mathematically coherent because component directions
depend on the population covariance and can be unidentified at tied
roots.

Power should also be assessed against a range of alternatives rather
than one favorable covariance matrix. For example, use a single common
factor affecting several standardized variables, two separated factors
with distinct loading patterns, and a near-tied pair of factors. Include
cases with modest and strong association, and a situation where one
variable is nearly redundant with another. For each setting, report
uncertainty due to the finite number of simulated datasets. If the
target error probability is estimated by a proportion across independent
simulated datasets, its Monte Carlo uncertainty is different from the
uncertainty due to the finite number of permutations inside each
dataset. Both levels need to be recorded. Do not confuse the inner
corrected p-value resolution with the outer precision of a type-I error
estimate. The current chapter makes no claim that such an extensive
calibration study has been completed.

If experimental data are a primary target, the simulation must also
represent the design, not merely label independent Gaussian rows as
blocks. Generate whole-plot and subplot effects at their appropriate
levels, preserve repeated-unit correlation structures, and define how
treatments are assigned. Then implement a reference procedure whose
randomization or model assumptions match the target null. The current
generic
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md) is
intentionally not an experimental treatment test. A benchmark comparing
an unsupported design procedure with a naive row-permutation shortcut
would need to label that shortcut as a negative control rather than a
recommended method. The scientific value of the negative control would
be to quantify the consequences of ignoring the design, not to select
whichever procedure returns smaller p-values.

The same principle applies to combined association flags: evaluate the
complete flag definition, including the above-average contribution
condition, the optional inferential filters and the chosen bootstrap
stability criterion. If a simulation treats a missing bootstrap result
as though it were evidence of stability, the reported performance would
not describe a procedure that genuinely requires stability. Use explicit
fields to distinguish not assessed, failed, eligible and selected.
Retain the counts of failed fits or ineligible axes, and avoid
calculating apparent accuracy only on the cases where a method returned
a convenient result. A calibration study must preserve denominators and
failure modes. The later design-bootstrap chapters elaborate on the
corresponding eligibility and support issues for uncertainty estimation.

### Exercises with worked solutions

**Exercise 1.** For a two-variable correlation matrix with off-diagonal
value minus 0.4, calculate its roots, Psi and Phi. What does changing
the sign of the correlation do to these statistics?

**Solution.** The roots are 1.4 and 0.6. Psi is $`0.16+0.16=0.32`$ and
Phi is $`\sqrt{0.32/2}=0.4`$. The global statistics are unchanged by the
sign reversal; the leading eigenvector changes from a contrast to a
common direction. The correlation sign remains scientifically relevant.

**Exercise 2.** A reference experiment uses 199 permutations and one
exceedance. Calculate the corrected p-value. Can an adjusted p-value of
zero legitimately result from this procedure?

**Solution.** The corrected value is $`(1+1)/(199+1)=0.01`$. No
finite-reference p-value is zero under the correction. A standard BH
adjustment of positive p-values is also positive; displayed rounding
should not be mistaken for exact zero.

**Exercise 3.** In a complete block trial, a researcher permutes every
nutrient column independently within each block and calls the resulting
global root test a treatment randomization test. Identify the error.

**Solution.** The operation preserves each column’s block distribution
but destroys multivariate pairing within plots. A treatment
randomization under the appropriate sharp null would preserve each
plot’s response vector and reassign treatment labels according to the
design. The statistic must also measure the treatment effect. The
columnwise reference has a different null target.

**Exercise 4.** A centered standardized dataset has 20 rows and 50
variables. If the available-root Psi calculation uses 19 roots, how many
terms are missing from the full spectral sum?

**Solution.** There are 31 omitted structural zeros; each contributes
one to the full sum of squared departures from one. Add 31 to the
available-root Psi to obtain the complete matrix departure, assuming the
compact roots include all nonzero directions. The same constant shift in
every null and observed statistic would leave comparisons unchanged.

**Exercise 5.** A variable has a high contribution and a combined
association flag, but no permutation or bootstrap object was supplied.
May the researcher call its loading significant and stable?

**Solution.** No. The flag can reflect the descriptive above-average
contribution rule when optional evidence is missing. Report the
magnitude and descriptive flag, explicitly noting that significance and
stability were not assessed. Even with optional evidence, the flag is a
composite screening rule, not a standalone test.

### Decision record

Before choosing a test, write down the null reference in words, the
sampling unit and the statistic. Match the matrix used for the displayed
PCA to the tested geometry. After testing, inspect the full global and
local results rather than only a selected subset of favorable p-values.
Confirm component and variable identities before combining uncertainty
information. Retain the simulation seed, number of null draws,
multiplicity scope and evidence that the design assumptions are
plausible. An inferential result from this procedure is limited to the
stated reference; it does not automatically establish an effect of a
treatment, predictive validity or physiological importance. The original
Camargo (2022) paper is identified in the bibliography; the
implementation-specific observations in this chapter are based on
inspection of the R06 source and the independent references, not a claim
of exact equivalence to every option of the original package.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see
`v03-dimension-inference-bootstrap-stability` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Camargo, A. (2022). PCAtest: testing the statistical significance of
principal component analysis in R. *PeerJ*, 10, e12967.
[DOI](https://doi.org/10.7717/peerj.12967).

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: a practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B*, 57, 289–300.
[DOI](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x).
