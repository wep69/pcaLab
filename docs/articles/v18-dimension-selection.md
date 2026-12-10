# Dimensionality selection and validation leakage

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

![Dimensionality selection and leakage: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_18.svg)

Dimensionality selection and leakage: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A plant phenotyping matrix can include multiple correlated indices
measured from the same sensor. Retaining two components because a score
plot is convenient may hide useful variation, while retaining every
component defeats compression. Parallel analysis compares ordered
eigenvalues against a null reference; cross-validation addresses
reconstruction or prediction under a specified data-splitting protocol.
Broken-stick thresholds provide a descriptive allocation reference.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on dimensionality selection and validation
leakage; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### 14. Dimensionality is not a single-rule decision

The package intentionally exposes disagreement among criteria.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`selection`` ``<-`` `[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(`\
`  ``fit``,`\
`  methods ``=`` ``"all"``,`\
`  cumulative_threshold ``=`` ``0.90``,`\
`  nperm ``=`` ``499``,`\
`  nboot ``=`` ``250``,`\
`  seed ``=`` ``42`\
`)`\
\
`selection``$``recommendations`\
`selection``$``consensus`\
`selection``$``disagreement_range`\
`selection``$``caution`

#### 14.1 Scree elbow

The scree criterion looks for a sharp change in the eigenvalue
trajectory.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, type ``=`` ``"scree"``)`

It is visually intuitive, but elbows can be ambiguous.

#### 14.2 Cumulative explained variance

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, type ``=`` ``"cumulative"``)`

Thresholds such as 80%, 90%, or 95% are conventions, not universal
statistical laws.

#### 14.3 Kaiser criterion

For centered unit-variance correlation PCA, eigenvalues greater than 1
can be used as a historical screening criterion because an average
standardized original variable contributes variance 1.

`pcaLab` does not apply Kaiser automatically when unit-variance
correlation geometry is absent.

#### 14.4 Broken-stick criterion

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`bs`` ``<-`` `[`pca_broken_stick`](https://wep69.github.io/pcaLab/reference/pca_broken_stick.md)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``X``)``)`\
`bs`

The broken-stick model provides a reference allocation of proportions
expected when total variance is divided randomly among ordered
dimensions.

#### 14.5 Parallel analysis

Normal-reference parallel analysis:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`pa_normal`` ``<-`` `[`pca_parallel`](https://wep69.github.io/pcaLab/reference/pca_parallel.md)`(`\
`  ``fit``,`\
`  nperm ``=`` ``999``,`\
`  null ``=`` ``"normal"``,`\
`  seed ``=`` ``42`\
`)`\
\
`pa_normal``$``k`

Permutation-reference parallel analysis:

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`pa_perm`` ``<-`` `[`pca_parallel`](https://wep69.github.io/pcaLab/reference/pca_parallel.md)`(`\
`  ``fit``,`\
`  nperm ``=`` ``999``,`\
`  null ``=`` ``"permutation"``,`\
`  seed ``=`` ``42`\
`)`\
\
`pa_perm``$``k`

The permutation version preserves each variable’s marginal distribution
while breaking dependence between variables.

#### 14.6 Masked reconstruction cross-validation

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
`cv`` ``<-`` `[`pca_cv`](https://wep69.github.io/pcaLab/reference/pca_cv.md)`(`\
`  ``fit``,`\
`  kmax ``=`` ``6``,`\
`  repeats ``=`` ``30``,`\
`  holdout ``=`` ``0.10``,`\
`  seed ``=`` ``42`\
`)`\
\
`cv``$``k`\
`cv``$``table`

Cross-validation asks a different question from a scree plot: how well
does a low-rank model reconstruct values that were deliberately hidden?

#### 14.7 Bootstrap stability

A component can explain variance yet be unstable across resampled
datasets.
[`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)
can incorporate a bootstrap subspace stability rule for engines with a
faithful bootstrap refit.

#### 14.8 Marchenko-Pastur screening

For standardized high-dimensional independent-noise references, the
upper Marchenko-Pastur edge is

``` math
\lambda_+ = \left(1+\sqrt{q}\right)^2,
\qquad
q = \frac{p}{n_{\mathrm{eff}}}.
```

This is a screening reference, not a universal decision rule. Correlated
noise, finite samples, heteroscedasticity, missingness, or structured
dependence can shift the empirical spectrum.

#### 14.9 PPCA-BIC

The package can evaluate candidate latent dimensions through a
probabilistic PCA likelihood and BIC-style penalty.

#### 14.10 Plot all recommendations together

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(`\
`  ``fit``,`\
`  type ``=`` ``"dimension_selection"``,`\
`  selection ``=`` ``selection`\
`)`

#### 14.11 Interpretation

Suppose several criteria recommend 2 components, cross-validation favors
3, and stability supports only the first 2 strongly. A defensible
conclusion is not “the correct number is 2 because the median says so.”
A better conclusion is:

- two components are strongly supported and stable;
- a third component may improve reconstruction;
- interpretation beyond PC2 should therefore be cautious and
  purpose-dependent.

That is why `selection$disagreement_range` is retained.

------------------------------------------------------------------------

### A small verification: Broken-stick proportions

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`p`` ``<-`` ``5`\
`b`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``p``,``function``(``k``)`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``1``/``(``k``:``p``)``)``/``p``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``b``)``-``1``)``<``1e-12``)`\
`b`

### Applied agronomy exercise

Compare a synthetic low-rank signal with a nearly isotropic matrix.
Record the scree, cumulative variance, broken-stick recommendation and
parallel-analysis result. Repeat cross-validation with preprocessing
estimated only from training data; never use information from validation
rows to fit the training transformation.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Different criteria target different questions and need not agree. A null
model must preserve the aspects of dependence relevant to the question.
Legacy unstructured validation must not be substituted for block-aware
or longitudinal validation.

### Reference experiment: eigenvalue separation and rank

The fixed matrices distributed with the 09A benchmark were constructed
to have known sample spectra. The following table reproduces the
independent NumPy oracle, not pcaLab runtime output. The benchmark cases
are separate from the Monte Carlo sampling study.

| Case | Eigenvalue 1 | Eigenvalue 2 | Eigenvalue 3 | Eigenvalue 4 | First two (%) |
|----|---:|---:|---:|---:|---:|
| separated_uv | 2.4000 | 0.9000 | 0.5000 | 0.2000 | 82.50 |
| near_tie_uv | 1.6000 | 1.5800 | 0.6000 | 0.2200 | 79.50 |
| exact_tie_uv | 1.6000 | 1.6000 | 0.6000 | 0.2000 | 80.00 |

![Independent NumPy reference spectra from the 09A fixed
matrices.](figures09B/spectra.svg)

Independent NumPy reference spectra from the 09A fixed matrices.

For the separated case, PC1 has variance 2.4 and PC2 has variance 0.9.
The separation is large relative to the leading eigenvalue, so a small
perturbation is less likely to rotate the first direction substantially.
The near-tied case has leading roots 1.60 and 1.58. Even if its
two-dimensional plane is stable, the orientation of either first
direction is poorly identified. With an exact tie, choosing one
direction within that eigenspace is arbitrary.

The total variance in these standardized four-variable examples is four.
The two-component relative reconstruction loss equals the sum of
discarded eigenvalues divided by four. This identity refers to an
orthogonal classical PCA, not an arbitrary nonlinear model or sparse
deflation method. The table therefore supports tests of algebraic
consistency and not a claim about the sampling uncertainty of field
data.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_ncomp()`

Select the number of PCA components using multiple criteria

\
[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(`\
`  ``x``,`\
`  methods ``=`` ``"all"``,`\
`  cumulative_threshold ``=`` ``0.9``,`\
`  nperm ``=`` ``199L``,`\
`  nboot ``=`` ``100L``,`\
`  cv_folds ``=`` ``5L``,`\
`  seed ``=`` ``NULL`\
`)`

- **x:** A pca_fit object or numeric data.

- **methods:** Any subset of “scree”, “cumulative”, “kaiser”,
  “broken_stick”, “parallel”, “permutation”, “rmt”, “cv”, “stability”,
  “ppca_bic”, and “engine_cv”, or “all”. “engine_cv” is currently
  implemented for logistic PCA.

- **cumulative_threshold:** Variance threshold for the cumulative
  criterion.

- **nperm:** Number of permutations/reference datasets for stochastic
  criteria.

- **nboot:** Bootstrap resamples for stability criterion.

- **cv_folds:** Number of folds for engine-specific cross-validation
  when available.

- **seed:** Optional seed.

**Returns:** A consensus object with all recommendations and explicit
disagreements.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, center ``=`` ``TRUE``, scale ``=`` ``TRUE``)`\
`sel`` ``<-`` `[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``fit``, methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scree"``, ``"cumulative"``, ``"broken_stick"``)``,`\
`                 nperm ``=`` ``19``, nboot ``=`` ``20``, seed ``=`` ``1``)`\
`sel``$``recommendations`\
`sel``$``consensus`

#### `pca_parallel()`

Parallel analysis for PCA

\
[`pca_parallel`](https://wep69.github.io/pcaLab/reference/pca_parallel.md)`(`\
`  ``x``,`\
`  nperm ``=`` ``499L``,`\
`  quantile ``=`` ``0.95``,`\
`  null ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"permutation"``, ``"normal"``)``,`\
`  seed ``=`` ``NULL`\
`)`

- **x:** A pca_fit object or numeric data.

- **nperm:** Number of random reference datasets.

- **quantile:** Reference quantile, usually 0.95.

- **null:** “permutation” preserves marginal distributions; “normal”
  simulates independent Gaussian variables.

- **seed:** Optional random seed.

**Returns:** List with observed eigenvalues, null envelopes, and
selected dimensionality.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`# Horn parallel analysis with independent Gaussian reference variables`\
`pa`` ``<-`` `[`pca_parallel`](https://wep69.github.io/pcaLab/reference/pca_parallel.md)`(``iris``[``, ``1``:``4``]``, nperm ``=`` ``49``, null ``=`` ``"normal"``, seed ``=`` ``1``)`\
`pa``$``k`\
`# Column-wise permutation parallel analysis`\
`pa`` ``<-`` `[`pca_parallel`](https://wep69.github.io/pcaLab/reference/pca_parallel.md)`(``iris``[``, ``1``:``4``]``, nperm ``=`` ``49``, null ``=`` ``"permutation"``, seed ``=`` ``1``)`\
`pa``$``k`

#### `pca_cv()`

Masked cross-validation for PCA dimensionality

\
[`pca_cv`](https://wep69.github.io/pcaLab/reference/pca_cv.md)`(``x``, kmax ``=`` ``NULL``, repeats ``=`` ``20L``, holdout ``=`` ``0.1``, seed ``=`` ``NULL``)`

- **x:** A pca_fit object or numeric data.

- **kmax:** Maximum number of candidate components.

- **repeats:** Number of random masking repeats.

- **holdout:** Fraction of matrix cells held out per repeat.

- **seed:** Optional random seed.

**Returns:** Cross-validation table and selected component number.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`cv`` ``<-`` `[`pca_cv`](https://wep69.github.io/pcaLab/reference/pca_cv.md)`(``iris``[``, ``1``:``4``]``, kmax ``=`` ``4``, repeats ``=`` ``5``, seed ``=`` ``1``)`\
`cv``$``table`\
`cv``$``k`

#### `pca_broken_stick()`

Broken-stick expected proportions

\
[`pca_broken_stick`](https://wep69.github.io/pcaLab/reference/pca_broken_stick.md)`(``p``)`

- **p:** Number of components/dimensions.

**Returns:** Expected variance proportions under the broken-stick model.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`bs`` ``<-`` `[`pca_broken_stick`](https://wep69.github.io/pcaLab/reference/pca_broken_stick.md)`(``8``)`\
`bs`\
[`sum`](https://rdrr.io/r/base/sum.html)`(``bs``)``  ``# proportions sum to one`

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

### Scientific estimands and the dimensionality decision

A retained dimension is a decision about the intended use of a
representation, not an estimate of a universal property of the crop. A
phenotyping program may need a small set of coordinates for display, a
stable multivariate space for comparing cultivars, or a reconstruction
rule that predicts a missing measurement. These are different
objectives. A highly variable environmental contrast might dominate an
exploratory map yet contribute little to predicting a trait withheld
from a new plot. A low-variance contrast may separate an important
physiological response, provided that the separation can be verified on
independent material. Selecting the dimension before defining the
objective therefore reverses the scientific reasoning.

This extended tutorial considers complete, centered Euclidean PCA first.
It distinguishes mathematical rank, retained rank, number of axes above
an independence reference, reconstruction performance, and stability of
a subspace. These quantities must not be substituted for one another. A
data matrix can have full available sample rank even when its underlying
signal is concentrated in a much smaller subspace. Conversely, an
apparent low-rank pattern in a small number of treatment means can arise
simply because there are few means. None of the numerical examples below
is an estimate of the number of independent biological mechanisms.

The three cases use the registered teaching datasets G07, G08 and G12.
G07 contains 72 synthetic rows, five active nutrient concentrations and
a supplementary yield variable. Yield is not included in the active
matrix. G08 contains 80 synthetic soil profiles with five physical and
chemical variables. G12 contains 32 synthetic observations and 80
generic variables. Its identifiers are not measurements. The examples do
not establish field-level recommendations or validate the calibration of
a selection rule. Use the dataset dictionary to verify units, row
identities and active variables before fitting any model.

### Derivation: spectrum, total inertia and omitted information

Let the observed matrix be $`X\in\mathbb{R}^{n\times p}`$. Write
$`Z=(X-\mathbf{1}\bar x^\top)D^{-1}`$, with $`D`$ the diagonal scale
matrix learned from the reference observations. For covariance PCA,
$`D=I`$; for correlation PCA its diagonal contains the sample standard
deviations of the active columns. Suppose the singular value
decomposition is $`Z=U\Delta V^\top`$, where the positive singular
values appear in decreasing order. The covariance matrix is

``` math
S=\frac{Z^\top Z}{n-1}=V\Lambda V^\top,\qquad\lambda_h=\frac{\delta_h^2}{n-1}.
```

For a candidate leading rank $`k`$, the orthogonal projector is
$`P_k=V_kV_k^\top`$. The residual matrix is $`Z(I-P_k)`$. Since
$`V^\top V=I`$, the squared Frobenius norm is

``` math
\|Z-ZP_k\|_F^2=\sum_{h>k}\delta_h^2=(n-1)\sum_{h>k}\lambda_h.
```

The cumulative explained proportion is
$`A(k)=\sum_{h\le k}\lambda_h/\operatorname{tr}(S)`$. If the target is
representation of the reference matrix under the declared Euclidean
metric, one can choose the smallest $`k`$ satisfying $`A(k)\ge\tau`$.
This is a valid loss-based rule for that objective: it bounds the
omitted *training inertia*. It is not an error bound for every
individual row or trait. A single observation can be poorly represented
even when the total proportion is high. The bound also changes with
scale and with the population represented by the rows. Changing from
measurements to treatment means changes the loss being minimized.

For a centered matrix the number of nonzero singular values cannot
exceed $`\min(n-1,p)`$. The constraint follows because the centered
columns are orthogonal to the vector of ones, so the column space has
dimension at most $`n-1`$. Exact duplicates and linear constraints can
reduce the rank further. A numerical tolerance identifies negligible
singular directions in floating-point arithmetic. This tolerance is not
the same as a scientific threshold for deciding what variance is
relevant. For example, reducing the number of retained components to two
does not change the algebraic rank of the original matrix; it changes
the dimension of the fitted representation.

A practical error arises when a truncated PCA object is used to
recompute cumulative variance by dividing its retained roots by their
own sum. If only two roots are stored, this incorrectly declares them to
explain all of the variation. In the classical and randomized Euclidean
cases,
[`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)
can recover the full available spectrum from the stored processed matrix
when the supplied fit is truncated. The denominator is the total inertia
of the processed data. This is not a promise that every nonlinear engine
has an equivalent full spectrum. Verify the spectrum note and the
selected engine before comparing recommendations.

#### Worked calculation: a four-variable reference

Suppose a standardized four-variable matrix has roots
$`2.2,1.0,0.6,0.2`$. The total is four. The first root explains 55
percent; the first two explain 80 percent; the first three explain 95
percent. An 80 percent target retains two, a 90 percent target retains
three, and a strict greater-than-one Kaiser rule retains one. The exact
equality of the second root to one is a boundary, not evidence that this
component is worthless. The numbers are illustrative and not fitted to a
dataset. A report should specify whether thresholds are inclusive, and
it should retain the original values rather than round roots before
testing membership.

The Kaiser rule compares each root with the mean root under
unit-variance correlation geometry. Applying the same number one to
covariance PCA with variables in arbitrary physical units has no
invariant meaning. Multiplying all variables by ten multiplies
covariance roots by one hundred while leaving directions unchanged. A
threshold of one would then classify a different set of roots without
any change in the structure of the original measurements.
[`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)
checks the declared UV scaling and centering for its Kaiser and
random-matrix rules. Even where the rule is available, this is a
descriptive convention rather than a test of significance.

The broken-stick expectation for ordered shares of a uniformly broken
unit interval is

``` math
b_h=\frac1r\sum_{j=h}^{r}\frac1j,\qquad h=1,\ldots,r.
```

The normalization follows by interchanging the sums: each reciprocal
$`1/j`$ appears exactly $`j`$ times, hence $`\sum_h b_h=1`$. The
baseline allocation is not a null model fitted to the marginal
distributions of the experiment. The current implementation uses the
length of the available eigenspectrum and recommends the largest index
whose observed share is greater than the corresponding broken-stick
share. This can differ from a rule that stops at the first failure. If
the fourth share passes while the third does not, the
largest-passing-index convention retains four in order to include the
fourth. Reporting the pass vector is more informative than reporting
only its last index.

#### Distinguishing references for ordered roots

Parallel analysis compares the ordered empirical roots with reference
distributions of ordered roots from matrices lacking the association
structure under examination (Horn, 1965). A Gaussian reference supplies
independent normal columns at the chosen scales. Independent column
permutations instead preserve the exact empirical values of each column,
including skewness and marginal outliers, while disrupting their
original row pairing. In a correlation matrix the latter retains unit
sample variance under permutation, whereas the Gaussian reference has
random realized variances. Both may be sensible for an exploratory
independence reference, but they answer different questions.

Let $`\lambda_h^{(b)}`$ denote ordered root $`h`$ in reference replicate
$`b`$. For each rank, define
$`q_h=Q_{0.95}(\lambda_h^{(1)},\ldots,\lambda_h^{(B)})`$. The observed
sequence is compared root by root. In
[`pca_parallel()`](https://wep69.github.io/pcaLab/reference/pca_parallel.md),
the recommended rank counts consecutive leading roots for which
$`\lambda_h>q_h`$. It is not the total number of all crossings at
arbitrary indices. The Gaussian branch of
`pca_ncomp(methods="parallel")` calls this reference, while
`methods="permutation"` calls the independent-column reference. The
function returns the full reference spectra and observed values, so a
reader can check exactly where each crossing occurs. These quantiles do
not constitute simultaneous confidence limits for the entire spectrum.

A null distribution is only relevant if it represents the structure that
may be randomized. Column permutation does not generally preserve block
effects, within-plot trajectories, repeated assessments or
treatment-dependent covariance. Permuting each observation independently
of its unit can manufacture combinations that would never occur in a
real experiment. The current implementation restricts experimental fits
to descriptive scree and cumulative criteria. Do not discard the design
contract to bypass that restriction. A scientific randomization or
model-based reference for a specific design requires a separately
justified implementation.

### Case A. Nutrient measurements: three dimensions or two?

G07 provides a useful contrast between variance compression and the
independent-column reference. Read only the five active nutrient
concentrations. Keep yield outside the analysis so that it can be
assessed separately as a supplementary relationship if desired. Since
the concentrations have different dispersion, this case uses correlation
geometry. If a research question concerned the absolute mass variance of
individual nutrients instead, the covariance geometry would be a
different estimand, not an inferior alternative.

![G07: distinct ordered-root references. 399 independent references of
each type; quantile type 8 equivalent. No R RNG equivalence. Independent
Python reference, not an executed pcaLab result.](figuresR06/v18_01.svg)

G07: distinct ordered-root references. 399 independent references of
each type; quantile type 8 equivalent. No R RNG equivalence. Independent
Python reference, not an executed pcaLab result.

In the independent Python calculation, both the permutation and Gaussian
95th-percentile reference rules recommended two consecutive leading
components. The first two explain about 87.36 percent of the
standardized inertia, so a 90 percent cumulative threshold retains
three. A third component can represent the residual structure even if
its ordered root does not exceed the reference. Conversely, a test
against an independence reference does not prove that a retained
component is physiologically meaningful. The three-component solution is
appropriate for the particular 90 percent representation target, while
the two-component solution is a reasonable candidate for a simpler
exploratory view. A downstream prediction question still needs separate
evaluation.

\
`g7`` ``<-`` ``read_r06``(``"G07"``)`\
`traits7`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``, ``"P_g_kg"``, ``"K_g_kg"``, ``"Ca_g_kg"``, ``"Mg_g_kg"``)`\
`X7`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g7``[``traits7``]``)``; `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X7``)`` ``<-`` ``g7``$``observation_id`\
`f7`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``2``)`\
`sel7`` ``<-`` `[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``f7``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"scree"``, ``"cumulative"``, ``"kaiser"``,`\
`  ``"broken_stick"``, ``"parallel"``, ``"permutation"``)``, cumulative_threshold``=``.90``,`\
`  nperm``=``399``, seed``=``90613``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``sel7``$``recommendations``)`\
`pa7`` ``<-`` `[`pca_parallel`](https://wep69.github.io/pcaLab/reference/pca_parallel.md)`(``f7``, nperm``=``399``, null``=``"permutation"``, seed``=``90613``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``root``=``pa7``$``observed``, upper``=``pa7``$``null_upper``,`\
`                 pass``=``pa7``$``observed`` ``>`` ``pa7``$``null_upper``)``)`

The R recipe is provided for local execution. Its stochastic outputs
will not be identical to the independent Python reference merely because
the numerical seed is the same. Different random-number generators and
sampling algorithms may generate different null matrices. Deterministic
identities such as the total sum of roots should agree within numerical
tolerance; Monte Carlo quantiles should be compared with due regard to
simulation error. Use the same number of replicates, null type and
quantile convention if performing such a comparison. The independent
quantiles here use the median-unbiased definition, corresponding to R’s
type 8.

| dataset | rank | 80% | 90% | Kaiser | broken stick | MP edge |
|---------|------|-----|-----|--------|--------------|---------|
| G07     | 5    | 2   | 3   | 2      | 2            | 2       |
| G08     | 5    | 2   | 2   | 2      | 1            | 1       |
| G12     | 31   | 3   | 3   | 3      | 3            | 3       |

![Rank recommendations are not interchangeable. Deterministic criteria;
broken-stick uses available rank as in current implementation.
Independent Python reference, not an executed pcaLab
result.](figuresR06/v18_02.svg)

Rank recommendations are not interchangeable. Deterministic criteria;
broken-stick uses available rank as in current implementation.
Independent Python reference, not an executed pcaLab result.

The G08 comparison illustrates why disagreement should be expected. The
90 percent target selects two components, while the available-rank
broken-stick and Marchenko–Pastur screening rules select one. Nothing in
that contrast establishes that the second dimension is either real or
noise. One reference asks how much variation must be represented;
another compares the observed spectrum to a heuristic noise boundary.
The analyst should inspect the scientific meaning of the second axis and
determine whether the corresponding measurements are reliably measured
and whether conclusions change across plausible ranks.

### Case B. Reconstruction of withheld measurements without information leakage

A rank selected by explained inertia uses a fitting criterion. An
evaluation protocol instead defines which information will be absent
when the model is used. For a missing assay, one may know several traits
on a plot and wish to estimate one unobserved trait. The relevant loss
is the error on that withheld trait, using only the traits available at
deployment. This differs from reconstructing a complete row after using
every coordinate to calculate its score. Both are mathematically
coherent, but only the former matches the missing-assay application.

To see the distinction, let $`W`$ contain the retained eigenvectors from
training. Partition a new standardized row into observed and withheld
coordinates, with $`W_o`$ the observed rows of $`W`$ and $`W_m`$ the
missing rows. The partial score solves

``` math
\hat t=\arg\min_t\|z_o-W_ot\|_2^2=W_o^+z_o,
```

where the superscript plus denotes the Moore–Penrose inverse.
Predictions for withheld coordinates are $`\hat z_m=W_m\hat t`$. If
$`W_o`$ is poorly conditioned, small measurement errors can be
amplified; if the observed coordinates provide fewer independent
equations than the retained dimension, the score is not uniquely
identified without additional constraints. Reporting the dimension is
insufficient without reporting the information available to estimate
scores.

By contrast, complete-row orthogonal reconstruction uses
$`\hat z=P_kz`$. For nested orthogonal projectors, the squared residual
is nonincreasing in $`k`$ for every row, including a held-out row,
because adding one direction removes a nonnegative squared projection
from the residual. Thus a curve of complete-row reconstruction error
alone can favor the maximum dimension by construction. It is useful for
assessing compression fidelity but not a direct estimate of prediction
of an unobserved assay. A validation plan must distinguish these
objectives before choosing a score construction rule.

#### Masked cell evaluation and preprocessing

In a masked-cell experiment, one repeatedly hides a fraction of entries,
initializes missing values from available entries, fits a
rank-constrained reconstruction and evaluates the omitted entries. The
training mask must be applied before any data-dependent preprocessing
that is intended to be learned from available data. For instance, a
standardized mean and scale computed from the full original column
incorporate information from the omitted cells. If the evaluation is
supposed to simulate genuinely absent measurements, this is a leakage
channel. Repeated masking after full preprocessing evaluates
reconstruction within a pre-established geometry, which can be useful
but is a more conditional target.

The current
[`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md)
implementation obtains `fit$processed_data` or preprocesses the complete
input matrix, then generates masks. It initializes missing values with
observed column means and iteratively updates only the masked entries
from a truncated SVD. The stopping rule compares changes in successive
reconstruction updates. The candidate rank is bounded by the available
algebraic rank; a mask that removes an entire row or column is skipped.
The returned table contains the mean squared reconstruction error and an
empirical standard error, and the recommended rank uses a
one-standard-error rule. It is important to inspect the number of valid
repeats rather than assume that all requested repeats contribute. This
routine is not a full training-only preprocessing or outer
cross-validation pipeline.

The following independent numerical experiment uses identical masks for
the two preprocessing protocols. For each valid mask, means and standard
deviations were estimated from observed cells, or alternatively from the
full matrix. Both reconstructions were evaluated in the same
training-cell standardized units so that the comparison was not
contaminated by changing the scale of the error itself. The independent
update stopping rule is not an exact recreation of the current R
implementation. The experiment therefore demonstrates the scientific
distinction, not an assertion that the package produces these precise
values.

| preprocessing  | rank | mean    | se      | count |
|----------------|------|---------|---------|-------|
| full matrix    | 1    | 0.70248 | 0.04445 | 30    |
| full matrix    | 2    | 0.49763 | 0.06045 | 30    |
| full matrix    | 3    | 0.37596 | 0.02820 | 30    |
| full matrix    | 4    | 1.03785 | 0.08835 | 30    |
| training cells | 1    | 0.71535 | 0.04628 | 30    |
| training cells | 2    | 0.51029 | 0.06404 | 30    |
| training cells | 3    | 0.38542 | 0.02920 | 30    |
| training cells | 4    | 0.92418 | 0.06561 | 30    |

![G07: masking and preprocessing. Same masks, comparison in common
training-cell scale. Error bars are descriptive SE across masks;
convergence rule differs from R. Independent Python reference, not an
executed pcaLab result.](figuresR06/v18_03.svg)

G07: masking and preprocessing. Same masks, comparison in common
training-cell scale. Error bars are descriptive SE across masks;
convergence rule differs from R. Independent Python reference, not an
executed pcaLab result.

Across 30 valid masks, rank three gave the smallest mean error in both
protocols. The full-matrix protocol gave a different error curve, and at
rank four even produced a larger error than training-only preprocessing
in this realization. Leakage need not create a fixed downward bias in
every realized comparison. Its central problem is the mismatch between
information available in the evaluation and information available at use
time. A numerical coincidence in the preferred rank is not a
justification for leaving the leakage path uncontrolled.

The standard errors in the table summarize variation across the realized
masks. Since different masks overlap and reuse the same original
observations, these errors are not independent estimates of
generalization across newly sampled farms. The one-standard-error rule
is a useful parsimonious heuristic, not a confidence procedure
controlling the probability of choosing the correct latent dimension. If
the scientific target is field-level prediction, units such as farms,
plots or years should define the outer split. Inner masks may be used
within the training units, but they cannot replace the outer evaluation.

\
`cv7`` ``<-`` `[`pca_cv`](https://wep69.github.io/pcaLab/reference/pca_cv.md)`(``f7``, kmax``=``4``, repeats``=``30``, holdout``=``.1``, seed``=``90613``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cv7``$``table``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``cv7``$``replicate_mse``)``)``)`\
`# Complete independent training split and partial prediction of Mg.`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``90613``)`\
`train`` ``<-`` `[`sample`](https://rdrr.io/r/base/sample.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``X7``)``)``, ``50``)`\
`ref`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``X7``[``train``, , drop``=``FALSE``]``, center``=``TRUE``, scale.``=``TRUE``)`\
`ztest`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``X7``[``-``train``, , drop``=``FALSE``]``, center``=``ref``$``center``, scale``=``ref``$``scale``)`\
`errs`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``4``, ``function``(``k``)`` ``{`\
`  ``W`` ``<-`` ``ref``$``rotation``[``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, drop``=``FALSE``]`\
`  ``full`` ``<-`` ``ztest`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``W`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``W``)`\
`  ``Wo`` ``<-`` ``W``[``-``5``, , drop``=``FALSE``]`\
`  ``if`` ``(`[`qr`](https://rdrr.io/r/base/qr.html)`(``Wo``)``$``rank`` ``<`` ``k``)`` `[`return`](https://rdrr.io/r/base/function.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``full``=`[`mean`](https://rdrr.io/r/base/mean.html)`(``(``ztest``-``full``)``^``2``)``, Mg``=``NA``)``)`\
`  ``scores`` ``<-`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`qr.solve`](https://rdrr.io/r/base/qr.html)`(``Wo``, `[`t`](https://rdrr.io/r/base/t.html)`(``ztest``[``, ``-``5``, drop``=``FALSE``]``)``)``)`\
`  ``pred`` ``<-`` `[`drop`](https://rdrr.io/r/base/drop.html)`(``scores`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``W``[``5``, , drop``=``FALSE``]``)``)`\
`  `[`c`](https://rdrr.io/r/base/c.html)`(``full``=`[`mean`](https://rdrr.io/r/base/mean.html)`(``(``ztest``-``full``)``^``2``)``, Mg``=`[`mean`](https://rdrr.io/r/base/mean.html)`(``(``ztest``[``,``5``]``-``pred``)``^``2``)``)`\
`}``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``errs``)`

The base R portion in this recipe is an explicit external validation
calculation, not a feature of
[`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md). The QR
solve requires sufficient rank in the observed-coordinate matrix and is
guarded accordingly. A future extension could also impose regularized
score estimation and tune its regularization parameter inside the
training set, but such a comparison would need a separate documented
implementation and an untouched evaluation set.

| rank | complete-row MSE | Mg held-out MSE |
|------|------------------|-----------------|
| 1    | 0.39157          | 0.80154         |
| 2    | 0.09631          | 0.23065         |
| 3    | 0.03303          | 0.21566         |
| 4    | 0.01178          | 0.58428         |

![Different reconstruction questions. Frozen fit on 50 training rows, 22
evaluation rows. Mg is withheld in partial projection. Independent
Python reference, not an executed pcaLab result.](figuresR06/v18_04.svg)

Different reconstruction questions. Frozen fit on 50 training rows, 22
evaluation rows. Mg is withheld in partial projection. Independent
Python reference, not an executed pcaLab result.

In the independent 50-row training and 22-row evaluation split,
complete-row reconstruction decreased monotonically as expected. When Mg
was withheld from the scoring equations, the error was smallest at rank
three among the four candidate ranks and rose substantially at rank
four. The exact preferred rank is specific to this split and these
synthetic data. The result supplies a concrete example of why the
information set, rather than the appealing appearance of a cumulative
variance curve, must define the selection procedure.

### Case C. High-dimensional phenotyping and small sample sizes

G12 contains 80 variables and 32 observations. The centered rank ceiling
is 31, leaving at least 49 zero directions in the population of sample
covariance coordinates. If the data were purely independent noise, the
sample eigenvalues would still be spread out when the ratio $`p/(n-1)`$
is large. It is misleading to interpret every root above one as a stable
latent factor. The sample covariance is singular and an inverse requires
regularization or a restricted subspace. This limitation concerns the
information in the sample and cannot be removed by adding a small
positive value to the diagonal of the covariance matrix.

A Marchenko–Pastur-type upper reference for independent unit-variance
noise is $`(1+\sqrt{p/(n-1)})^2`$. Under its asymptotic model, the
empirical spectrum of noise has a characteristic bulk. For G12 the
reference edge is about 6.79352. The package uses this expression as a
screening heuristic when the fit declares centered UV scaling. Finite
samples, non-Gaussian tails, correlated residual noise, grouped
variables, and dependencies across observations may invalidate a direct
interpretation. In particular, the reference is not a distribution of
the maximum root under a specific agricultural sampling design and
should not be reported as an exact significance cutoff. It also does not
distinguish multiple sources of structured variation caused by the same
measurement protocol.

![G12: high-dimensional rank ceiling. 32 rows, 80 variables; 31 nonzero
directions and 49 structural zeros. MP edge is heuristic. Independent
Python reference, not an executed pcaLab result.](figuresR06/v18_05.svg)

G12: high-dimensional rank ceiling. 32 rows, 80 variables; 31 nonzero
directions and 49 structural zeros. MP edge is heuristic. Independent
Python reference, not an executed pcaLab result.

\
`g12`` ``<-`` ``read_r06``(``"G12"``)`\
`X12`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g12``[`[`setdiff`](https://rdrr.io/r/base/sets.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``g12``)``, ``"observation_id"``)``]``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X12``)`` ``<-`` ``g12``$``observation_id`\
`f12`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X12``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``3``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``X12``)``)``$``rank`` ``<=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``X12``)``-``1``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``f12``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"cumulative"``, ``"kaiser"``, ``"broken_stick"``, ``"rmt"``)``)``$``recommendations``)`

This example also exposes a subtle denominator issue: the
available-spectrum broken-stick model in the package allocates shares
over the length of the computed root vector, while the idealized
correlation matrix has $`p`$ roots including structural zeros. An
analyst who defines the broken-stick reference over all $`p`$
eigenvalues will obtain a different threshold. Neither choice should be
silently substituted for the other. State the dimensional universe of
the reference. The same caution applies to inference statistics
constructed from sums over retained roots rather than full spectra,
discussed in vignette 19.

#### Stability and rank boundaries

Stability is a property of the estimate across perturbations or repeated
samples, not simply of the fraction explained. Consider two neighboring
population eigenvalues that are close. Sample covariance perturbations
can rotate their eigenvectors while leaving the corresponding
two-dimensional subspace relatively stable. When a retained boundary
cuts through such a pair, even small perturbations may move a direction
into or out of the retained space. Increasing the candidate rank to
encompass the pair can be scientifically appropriate when the goal is
stable representation of the shared subspace. It may not be appropriate
when a specific named component is required for a variable-selection
rule.

For orthonormal bases $`V_k`$ and $`\widetilde V_k`$, the singular
values of $`V_k^\top\widetilde V_k`$ are the cosines of the principal
angles. The largest angle identifies the direction in one retained space
farthest from the other. It is invariant to sign changes and orthogonal
rotations within either subspace. A small largest angle and low
individual loading similarity can coexist. The package’s legacy
[`pca_stability()`](https://wep69.github.io/pcaLab/reference/pca_stability.md)
uses the processed-row bootstrap and restores spectral order before
comparing nested subspaces. Its same-engine refits retain the original
variable scaling. The
[`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)
stability criterion uses heuristic thresholds on median maximum angle
and median similarity, not a calibrated test. See vignettes 23 and 24
for original-scale, design-aware plans and axis eligibility. If an
experimental design is declared, the generic processed-row routine is
not supported; review the design instead of converting it to an
unlabelled matrix.

### From a proposed rank to a locked analysis protocol

A practical workflow begins by identifying the independent unit, active
matrix and intended geometry. A plant nutrition investigator may plan to
use two standardized nutrient scores for description and a separate
prediction model for yield. The dimensionality decision for the
descriptive score map need not match the rank chosen in the predictive
pipeline. In a cultivar trial, the scientific target may be treatment
profiles and their uncertainty; the number of treatments constrains the
rank of the mean matrix and a row-level null reference no longer matches
the randomization. These distinctions belong in the analysis protocol
rather than the figure caption alone.

Second, record the candidates and the criterion before observing the
evaluation outcome. Include a maximum candidate rank justified by the
available measurements. Where prediction is intended, establish an outer
split by independent sampling unit; within training, learn any
imputation, transformation, scaling and feature screening, then choose
the rank with an inner procedure. Refit the selected pipeline using only
outer training observations, and apply the stored transformation to
outer validation observations. Do not tune a cutoff after seeing an
outer-fold result. When results are compared across folds, identify
whether the same outcome and error metric are used.

Third, separate the description of the fitted object from a statement
about external performance. Report the full available spectrum,
cumulative inertia, the candidate ranks and the criteria. Record random
seeds, quantile definitions, the number of successful masks, and the
geometry. If a method suggests zero components, report that the
criterion found no supported direction rather than silently forcing two
to obtain a plot. A figure can still show an explicitly exploratory
projection. The consensus object in
[`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)
summarizes criteria and disagreement; it is not an independent
collection of votes and should not be described as combining independent
statistical evidence. Multiple criteria depend on the same eigenvalues,
so agreement may reflect shared algebra rather than confirmation.

Finally, state what would change the decision. If scientific conclusions
about a treatment are visible only at one arbitrary rank, compare
adjacent ranks and identify the lost directions. If a missing-assay
model fails when a crucial trait is withheld, report the missingness
pattern and score identifiability. If a component map changes under
resampling, avoid naming the unstable axis as if it were a population
parameter. Where uncertainty is large, a modest but clearly justified
representation may communicate more than a complicated collection of
unqualified ranks.

#### Additional design: distinguishing a rank criterion from a prediction experiment

Suppose an agronomist records a vegetation index, canopy temperature,
height and leaf nutrient concentration at several dates in the same
field. If the intended use is to fill in an occasional missing assay in
a field campaign already sampled, a cell-mask experiment is a reasonable
approximation only when the held-out pattern resembles actual assay
loss. If the intended use is to predict concentration in a new farm, the
outer held-out unit must be a farm or another unit chosen to reflect the
sampling target. A random mask over the complete campaign may allow
information from the same farm and plant into both training and
evaluation. The resulting error can be much smaller than the error
encountered on a new farm because shared environmental and management
effects are represented in the training matrix. The difference is not a
small technical detail about which software function is called; it is a
difference in the prediction target.

A well-defined outer split should therefore start from metadata rather
than from row numbers. Preserve the correspondence between the active
matrix and the identifiers, and select all records for a held-out
independent unit before learning the transformation. A multi-date plot
should not have its early measurements in training and its later
measurements in evaluation unless forecasting within that known plot is
explicitly the target. If future prediction is the aim, chronological
order may also matter. For spatially correlated plots, nearby training
and validation locations may share environmental information; the
intended prediction distance determines whether a spatially separated
split is needed. These choices must be justified scientifically. The
existing
[`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md) mask
generator does not implement these external split policies.

The held-out measurement example in this chapter illustrates prediction
of Mg from the other four standardized nutrient measurements. A
different target, such as yield from all five concentrations, would
require a predictive model linking the nutrient scores to yield. For
example, one could fit principal component regression inside each
training split, choose the number of score predictors using an inner
criterion that evaluates yield error, then assess the resulting
regression on outer held-out units. Retaining components by cumulative
nutrient variance does not guarantee good yield prediction. In
particular, a direction with small nutrient variance can have a strong
relationship with yield. Conversely, a direction that captures large
nutrient variation can be weakly related to yield. A prediction-based
rank criterion evaluates the complete pipeline including the supervised
regression, not merely the unsupervised reconstruction loss. Yield must
remain excluded from the active PCA when it is the prediction target.

A further choice concerns loss weighting. The cell-mask example reports
a mean of squared errors in standardized units so that one nutrient does
not dominate merely because its numerical unit or dispersion is larger.
This choice implicitly gives each masked standardized value equal
weight. If the scientific program assigns higher costs to errors in
certain nutrients, a prespecified trait-weighted loss may be more
appropriate. Define those weights from the use case rather than from
observed validation errors. In a missingness pattern where one assay is
withheld much more frequently than another, averaging over masked cells
also weights traits by their occurrence among the masked values. A
balanced per-trait mean and a cell-weighted mean are different
summaries. Both may be useful if they are labelled clearly. Report
per-trait error alongside the aggregate, especially when the candidate
rank affects one trait very differently from the others.

An alternative matrix-validation strategy is bi-cross-validation, which
withholds blocks of both rows and columns and reconstructs the withheld
block from the observed blocks; see Owen and Perry (2009). It is not the
same as holding out entire rows and projecting all of their coordinates.
In a partitioned matrix, the held-out block can be predicted using a
low-rank approximation of an observed block and the cross blocks, with a
generalized inverse. The applicability of such an evaluation depends on
the intended missing-data pattern and the amount of observed information
supporting the reconstruction. The current
[`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md)
function uses random cell masks rather than implementing this particular
bi-cross-validation procedure. Naming the external reference helps
situate the package’s approach without claiming an unimplemented
algorithm.

#### Candidate rank zero, truncated models and difficult reference spectra

Most numerical recipes in the chapter consider positive candidate
dimensions. For an external prediction assessment, however, a rank-zero
baseline can be very informative. A model with no latent score predicts
a withheld centered trait by its training mean, or by an appropriate
baseline incorporating known design covariates. A candidate score model
should be compared with that baseline. A low positive reconstruction
error does not demonstrate usefulness if the mean-only model has equally
good or better error. The generic masked routine starts its candidate
sequence at one; adding a mean-only reference externally is a simple way
to expose this missing comparison. A null-reference recommendation of
zero should not be confused with a failure of the PCA decomposition: the
decomposition exists, but the selection criterion has not supported a
positive retained count.

Truncation also affects some criteria differently. The classical
cumulative and scree calculations can recover the full available
spectrum when the supplied classical fit stores fewer directions. By
contrast, the stability criterion in the current implementation requests
at most the retained number of components, capped at ten. If a fit
stores only two directions, the stability analysis cannot assess a
three-dimensional space unless a fit retaining sufficient directions is
supplied. This can lead to different candidate domains within one
recommendation table. A count of two from one procedure may be an
optimum within its domain, while another count of two may be the largest
rank that procedure was allowed to examine. Always record the candidate
domain and inspect the detail object. A consensus of counts drawn from
different candidate domains does not resolve this issue automatically.

The PPCA BIC criterion is yet another objective. A Gaussian
probabilistic latent model assumes isotropic residual noise around a
lower-dimensional signal space. The likelihood balances the residual
noise estimate, the principal directions and their retained variances.
The package’s PPCA BIC sequence uses a specific parameter-count
convention for the loading matrix after accounting for rotational
indeterminacy, and a residual variance term. It evaluates a bounded set
of positive candidate latent ranks on the processed matrix. This is a
model-based criterion and should not be interpreted as an exact test of
the same null as parallel analysis. The current implementation floors
the estimated residual variance away from zero for numerical reasons. In
a rank-deficient or nearly exact low-rank sample, such a floor can
affect the criterion. Report the model and numerical conventions if
using this option in a scientific comparison. Chapter 05 explains the
distinction between probabilistic PCA and missing-data completion in the
implemented engine.

A final caution concerns evidence from independent noise references when
the real active set contains duplicated or near-duplicated sensor
channels. A leading root can be large because several variables measure
the same underlying property, and independent-column permutation
destroys that duplication. A significant departure from independence is
then expected, but may be an artifact of the measurement design rather
than a new biological process. Before interpreting the retained count as
the number of physiological gradients, inspect variable provenance,
redundancy and scale. A scientifically justified grouping of measurement
blocks or a prespecified alternative geometry may be appropriate. Any
alternative metric changes the interpretation of the spectrum and the
relevant selection criteria; it cannot be validated by applying the same
correlation-PCA noise threshold without qualification. The original
random-matrix theory reference is Marchenko and Pastur (1967); its
asymptotic setting is not a calibration of this agricultural example.

### Exercises with worked solutions

**Exercise 1.** A four-variable correlation spectrum is
$`(2.2,1.0,0.6,0.2)`$. Give the strict Kaiser recommendation and the
smallest ranks for 80 and 90 percent inertia. Explain why they differ.

**Solution.** Kaiser selects one because the second root equals one
rather than exceeding it. The cumulative shares are 0.55, 0.80, 0.95 and
1.00; the corresponding ranks are two and three. They are answers to
different descriptive criteria, not conflicting hypothesis tests.

**Exercise 2.** A researcher first scales a complete dataset, then masks
nutrient cells for validation. What changes if scaling is recomputed
from observed cells only?

**Solution.** The training mean and standard deviation cease to depend
on the held-out entries. Predictions must be transformed back
consistently, and errors should be compared in a common declared scale.
The full-matrix version assesses conditional reconstruction in a known
geometry, not prediction of genuinely absent entries.

**Exercise 3.** A trial contains eight cultivar means and 25 traits.
What is the maximum centered rank? Does a root exceeding one demonstrate
treatment effects?

**Solution.** The maximum is seven, potentially smaller if the profiles
are dependent. A root above one in a standardized profile matrix is a
descriptive criterion about covariance across means. Treatment-effect
significance requires inference under the experimental design; the root
alone does not provide it.

**Exercise 4.** In the G07 independent partial-prediction example,
compare the error at ranks three and four. Would complete-row
reconstruction lead to the same decision?

**Solution.** The withheld-Mg MSE rises from about 0.216 to 0.584, while
the complete-row MSE falls from about 0.033 to 0.012. The rank-four
representation is better for reconstruction using all coordinates but
worse for predicting the omitted assay in that split. The result must be
repeated on appropriate outer units for deployment claims.

**Exercise 5.** Suppose the leading two directions exchange order in
resampled datasets while the two-dimensional space remains similar.
Which stability diagnostic is appropriate?

**Solution.** Compare principal angles of the two-dimensional spaces,
together with the eigengap at the boundary. A sign- and order-aligned
individual-axis similarity describes a different target; it cannot
establish axis identification if roots are nearly tied. Retain the
distinction between a stable plane and stable individual axes.

### Reporting checklist and further reading

The methods section should specify the active and supplementary
variables, preprocessing, available spectrum, candidate dimensions,
selection criteria and their intended targets. For masked or held-out
evaluation, report the splitting unit, preprocessing learned within
training, the information available for scoring, the loss definition,
repeats and aggregation. For a reference spectrum, state the Gaussian or
permutation generator and its exchangeability assumptions. For
stability, state the sampling plan, eligibility and whether axes or
subspaces are compared. Preserve recommendation disagreements and the
associated figures; do not report a consensus count as inferential
certainty. The integrated tutorial provides the overall workflow and
vignette 19 provides the permutation-specific interpretation. Horn
(1965) gives the original parallel-analysis rationale; the bibliography
records the verified identification of that reference.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see
`v03-dimension-inference-bootstrap-stability` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

For a related inferential framework, see Camargo (2022).

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Camargo, A. (2022). PCAtest: testing the statistical significance of
principal component analysis in R. *PeerJ*, 10, e12967.
[DOI](https://doi.org/10.7717/peerj.12967).

Horn, J. L. (1965). A rationale and test for the number of factors in
factor analysis. *Psychometrika*, 30, 179–185.
[DOI](https://doi.org/10.1007/BF02289447).

Marchenko, V. A., & Pastur, L. A. (1967). Distribution of eigenvalues
for some sets of random matrices. *Mathematics of the USSR-Sbornik*, 1,
457–483. [DOI](https://doi.org/10.1070/SM1967v001n04ABEH001994).

Owen, A. B., & Perry, P. O. (2009). Bi-cross-validation of the SVD and
the nonnegative matrix factorization. *Annals of Applied Statistics*, 3.
[DOI](https://doi.org/10.1214/08-AOAS227).
