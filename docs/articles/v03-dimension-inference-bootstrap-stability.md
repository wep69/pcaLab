# How Many Components? Dimensionality, Permutation Inference, Bootstrap, and Stability

**Reading edition for pcaLab 0.8.0.9008.** The chapter contains
mathematical derivations, synthetic registry datasets, independent
numerical reference figures and R recipes. All R examples are
intentionally unevaluated. No R package output, performance measurement,
or runtime validation is claimed. The original infographic is a
conceptual summary; the five additional figures are independent
calculations and explicitly labeled.

![Original infographic for v03, preserved from
09D.](figures09D/pcaLab_03.svg)

Original infographic for v03, preserved from 09D.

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

## Part I. Three distinct questions about component number

How many principal components should an agricultural researcher retain?
There is no answer that follows from the number of measured traits
alone. The researcher may want a compact score plot, a rank-constrained
reconstruction, a useful feature representation for prediction, or
evidence that the covariance structure exceeds an explicit null
reference. These objectives can imply different dimensions even for the
same dataset. The uncertainty of the component axes introduces a further
question: whether a particular direction is identifiable under sampling
variation. A direction that contributes to reconstruction can be
unstable as a separately named axis. The review by Jolliffe and Cadima
([2016](#ref-JolliffeCadima2016)) and the comparison by Saccenti and
Camacho ([2015](#ref-SaccentiCamacho2015)) provide context for
component-selection methods. Horn’s parallel analysis ([Horn
1965](#ref-Horn1965)) motivates comparison with a reference
eigenspectrum rather than a fixed universal eigenvalue threshold.

### Learning objectives and scope

This chapter distinguishes descriptive dimensionality, null-reference
inference, out-of-sample reconstruction and sampling stability. It
derives the cumulative and broken-stick criteria, discusses parallel
analysis and standardized permutation inference, explains why masked
reconstruction validation is not equivalent to held-out-row prediction,
and introduces principal-angle bootstrap comparisons. Three contrasting
cases use G01 for spectrum-based criteria, G07 for masking validation,
and G11 together with the separated covariance fixture from 09A for
sampling stability. G12 illustrates the high-dimensional rank problem.
The 09A independent Monte Carlo pilot is interpreted without claiming
that its intervals calibrate the R implementation. All data are
synthetic.

The classical geometry used in most of this chapter is centered and
complete. Where standardized geometry is required, this is specified
explicitly. A treatment label does not establish exchangeability. The
G01 raw matrix is used in an illustrative column-permutation exercise,
treating its rows as exchangeable for teaching the algorithm; this is
not a design-based test of randomized treatment effects. Never
circumvent an experimental-fit restriction by extracting a raw matrix
and applying a generic procedure to a field trial for which the required
exchangeability is absent.

## Part II. Descriptive retention and null spectra

### Cumulative variation and the scree plot

Let $`\lambda_1\geq\cdots\geq\lambda_r>0`$ denote the positive
eigenvalues of the covariance matrix in the specified geometry. A
cumulative criterion selects the smallest $`k`$ satisfying

``` math
\frac{\sum_{h=1}^{k}\lambda_h}{\sum_{h=1}^{r}\lambda_h}\geq\tau.
```

The threshold $`\tau`$ is chosen for a purpose. At $`\tau=0.80`$, a
rank-two approximation may suffice for an overview. At $`\tau=0.95`$,
more components may be required to represent variation in the same data.
Neither threshold is a test that the discarded components consist of
noise. The denominator must include all relevant variance, including
omitted directions. In an ordinary correlation PCA it equals the number
of active nonconstant variables. If an algorithm does not supply a valid
variance partition, applying this rule to arbitrary reported latent
variances may have no defensible meaning. The package restricts
component-selection methods according to the fitted engine and
experimental status.

A scree plot displays ordered eigenvalues. A noticeable bend can
indicate that early components capture a strong low-dimensional
structure and later components add smaller amounts of variance. But the
location of the bend depends on the spectrum and on how axes are drawn.
A smooth decay has no unambiguous elbow. Two large nearly equal
eigenvalues may describe a meaningful plane without a stable first
direction. Treat a scree elbow as descriptive evidence, not a formal
estimate of a unique biological rank.

The Kaiser rule retains eigenvalues exceeding one in a unit-variance
correlation PCA. One is the average eigenvalue of that geometry, not a
universal noise variance. The rule changes meaning in covariance PCA, in
weighted scatter with a different trace or in shrinkage PCA. At high
dimension, random correlation matrices can have several eigenvalues
greater than one. In a centered $`n\times p`$ matrix with $`p>n`$, at
most $`n-1`$ sample eigenvalues can be positive, even if the population
covariance has full rank. A numerical threshold cannot resolve the
population rank without model assumptions.

### The broken-stick reference

Imagine dividing a unit-length stick at $`p-1`$ independent uniform
points and ordering the $`p`$ resulting lengths. The expected $`h`$th
largest share is

``` math
b_h=\frac1p\sum_{j=h}^{p}\frac1j.
```

For four variables the shares are approximately 0.520833, 0.270833,
0.145833 and 0.062500. They sum to one. The first share is higher than
the equal allocation of 0.25 because the pieces have been ordered. The
comparison is useful as a simple reference for a descending spectrum. It
is not a permutation distribution generated under the actual data
structure, and it does not establish a sampling-based false-positive
rate. The ordered shares may be compared with observed proportions, but
an isolated exceedance after an earlier failure should not automatically
be interpreted as a contiguous stable principal subspace.

### Parallel analysis

In a permutation reference, independently permute the rows of each
active variable. This preserves each marginal distribution but destroys
the original cross-variable pairing. For an ordinary complete matrix,
recenter each permuted matrix, calculate its ordered eigenvalues and
repeat $`B`$ times. For each rank, compare the observed eigenvalue with
the reference mean or a prespecified quantile. A Gaussian reference
instead generates independent normal variables, with scale chosen to
match the intended geometry. These references are not identical when
marginal distributions depart from Gaussianity. The pcaLab
`pca_parallel` implementation uses a strict exceedance of the selected
reference quantile, with contiguous leading passes for the reported
component count. If a fitted classical or randomized geometry is passed,
the stored processed matrix is used; a raw numeric matrix is
standardized internally. Specify which target was analyzed.

Column permutations require a defensible null pairing and
exchangeability. They do not preserve within-block or temporal
dependence automatically. Permuting measurements individually within
repeated observations would generally destroy the correlation caused by
shared experimental units. In an experimental setting, the admissible
randomizations depend on the scientific null hypothesis and the design.
A treatment-label permutation within blocks may be appropriate for a
treatment statistic, but it is not the same as independent column
permutation for a covariance null. The package’s guard for experimental
objects is an important safeguard, not an obstacle to be bypassed.

## Part III. Case A: a four-trait spectrum from G01

G01 has 24 synthetic rows and four quantitative traits. The standardized
reference eigenvalues are approximately 3.124909, 0.604515, 0.187675 and
0.082901. The first axis captures 78.12% and the first two capture
93.24%. Consequently a 75% cumulative threshold retains one axis, 80%
retains two, and 95% retains three. This disagreement is entirely
expected: the thresholds ask different compression questions. The Kaiser
rule would retain one. The broken-stick reference also shows a clear
excess on the leading axis. The visual scree bend is pronounced, but it
does not show whether one axis can predict an external trait or whether
the axis has a narrow sampling distribution.

![Figure 1. Broken-stick expectations versus observed variance shares;
not a significance test. Source: G01. Independent Python
reference.](figuresR03/03-02-broken-stick.svg)

Figure 1. Broken-stick expectations versus observed variance shares; not
a significance test. Source: G01. Independent Python reference.

The independent Python parallel-reference calculation used 499 column
permutations and the 95th percentile of each ordered null eigenvalue,
using the median-unbiased quantile convention. The reference upper
eigenvalues were approximately 1.798845, 1.275133, 0.996642 and
0.745655. Only PC1 exceeded its corresponding upper reference. The
reference is reproducible under the specified Python seed, but R and
NumPy use different random-number streams, so exact equality of
individual random permutations is not expected when the seed integer is
the same. The deterministic observed spectrum should agree. The proper
comparison for the random reference is its statistical behavior or an
identical precomputed permutation index array.

![Figure 2. 499 independent column permutations, fixed seed; descriptive
independent reference, not pca_test. Source: G01 synthetic rows;
exchangeability only for illustration. Independent Python
reference.](figuresR03/03-01-parallel.svg)

Figure 2. 499 independent column permutations, fixed seed; descriptive
independent reference, not pca_test. Source: G01 synthetic rows;
exchangeability only for illustration. Independent Python reference.

\
`g1`` ``<-`` ``get_case``(``"G01"``)`\
`X`` ``<-`` ``g1``$``x`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``4``)`\
[`pca_broken_stick`](https://wep69.github.io/pcaLab/reference/pca_broken_stick.md)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``X``)``)`\
[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``fit``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"scree"``,``"cumulative"``,``"kaiser"``,``"broken_stick"``)``,`\
`          cumulative_threshold``=``.80``)``$``recommendations`\
[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``fit``, methods``=``"cumulative"``, cumulative_threshold``=``.95``)``$``recommendations`\
[`pca_teach_ncomp`](https://wep69.github.io/pcaLab/reference/pca_teach_ncomp.md)`(``X``,nperm``=``49``)``$``data`\
`pa`` ``<-`` `[`pca_parallel`](https://wep69.github.io/pcaLab/reference/pca_parallel.md)`(``fit``, nperm``=``499``, null``=``"permutation"``, quantile``=``.95``, seed``=``303``)`\
`pa``$``observed``; ``pa``$``null_upper``; ``pa``$``k`

### Permutation inference is a separate question

PCAtest-style analysis ([Camargo 2022](#ref-Camargo2022)) uses
permutation references for global structure, ordered roots and
variable-component associations. In pcaLab, `pca_test` rebuilds
standardized classical geometry from the supplied raw matrix or the
original data in a classical fit. It does not simply test the covariance
geometry of an arbitrary unscaled fit. A global statistic based on
departures of eigenvalues from one or on the concentration of the
correlation spectrum summarizes overall association. The axis tests
compare ordered roots with their null analogues. Variable tests compare
statistics derived from loading coefficients or correlations. These
tests address reference distributions under the stated null, not the
importance of a variable for a response that was never included in the
objective.

If $`b`$ of $`B`$ simulated null statistics are at least as extreme as
the observed statistic, use the Monte Carlo correction

``` math
\widehat p=\frac{b+1}{B+1}.
```

With 19 permutations, the smallest possible reported value is 0.05. With
999, it is 0.001. A zero should not be printed simply because no
simulated statistic exceeded the observed one. Monte Carlo uncertainty
remains even with many permutations. Report the reference generation and
number of attempts, the tail definition and the multiplicity adjustment.
When many variables and components are examined, a collection of raw
small p-values does not automatically establish a coherent scientific
pattern. A correction such as Holm or Benjamini-Hochberg addresses a
specified family of hypotheses; it does not protect against repeated ad
hoc changes to the active variables and preprocessing.

\
`pt`` ``<-`` `[`pca_test`](https://wep69.github.io/pcaLab/reference/pca_test.md)`(``fit``, nperm``=``999``, alpha``=``.05``, variable_tests``=``TRUE``,`\
`               adjust``=``"BH"``, seed``=``304``)`\
`pt``$``global`\
`pt``$``axes`\
[`pca_associate`](https://wep69.github.io/pcaLab/reference/pca_associate.md)`(``fit``, test``=``pt``)`

The example is an algorithmic demonstration on synthetic rows, not a
formal treatment test. If the research objective is to compare treatment
effects across multiple outcomes, choose a design-aware statistic and
reference law; use the experimental chapters for the appropriate design
contract. It is possible for a covariance structure to be statistically
unusual under independent-column permutations and simultaneously
irrelevant to the treatment contrast of interest. Conversely, a weak
global covariance signal does not imply the absence of treatment effects
in individual outcomes.

## Part IV. Case B: masked reconstruction and validation leakage

### Training loss versus validation loss

The squared reconstruction loss decreases monotonically as more singular
directions are retained. Full-rank training reconstruction is exact, so
the rank minimizing training error is uninformative for dimensionality
reduction. Validation introduces information not supplied to the fit.
One approach with a complete reference matrix masks a subset of observed
entries, estimates a low-rank representation using the remaining
entries, reconstructs the masked values and compares them to their known
truth. A different approach holds out whole observations and projects
them using a frozen training fit. These approaches answer different
questions. Masked reconstruction assesses the ability to recover entries
given partial information about the same rows. Held-out-row projection
assesses a representation or reconstruction in unseen rows, but
reconstruction of a fully observed row from its own scores does not test
missing-entry prediction. If the purpose is external response
prediction, validate the entire supervised pipeline on held-out
independent units.

### Leakage from preprocessing

If the global mean and standard deviation are calculated before masking,
the values subsequently held out have already influenced the geometry.
This is a form of validation leakage when the goal is genuine
missing-cell prediction. Inspecting the current code reveals that
`pca_cv` uses the processed matrix from a fitted object or globally
preprocesses a numeric input before masking. Its reported masked
reconstruction score is a useful internal diagnostic of a fixed
geometry, not a strictly leakage-free estimate of prospective
performance. The distinction is documented here rather than silently
modifying the estimator. Chapter 18 develops validation designs in more
detail.

A stricter educational baseline begins with the raw matrix, generates a
common mask for all candidate ranks, calculates each mean and scale only
from unmasked entries, then initializes the missing processed values.
The iterative SVD approximation updates only held-out cells while
keeping observed values fixed. After convergence or a declared iteration
limit, compute error only on the originally masked values. If scales
differ among variables, a training-scaled error permits comparisons in a
standardized metric. Original-unit error should additionally be reported
per variable when the application concerns agronomic tolerances. Never
score naturally missing cells with no known truth. Report masks that
fully remove a row or column, and do not quietly discard failed fits
without reporting denominators.

![Figure 3. Common random masks; preprocessing uses observed cells only.
Thirty attempts; accepted masks have no fully absent row or column.
Source: G07, independent iterative SVD baseline. Independent Python
reference.](figuresR03/03-03-masked-cv.svg)

Figure 3. Common random masks; preprocessing uses observed cells only.
Thirty attempts; accepted masks have no fully absent row or column.
Source: G07, independent iterative SVD baseline. Independent Python
reference.

For the independent G07 example, 30 common random masks were attempted
at approximately 12% of cells. The accepted masks have no entirely
missing row or column. The mean scaled MSEs at ranks one through four
are 0.740233, 0.428857, 0.351241 and 0.839684. In this pilot, rank three
minimizes mean held-out error. Rank four is worse, despite its lower
training error. The distributions across masks overlap; the mean alone
does not establish a statistically unique best rank. The iterative
procedure is a simple baseline with a fixed iteration limit and not a
validation of the package’s internal EM or CV implementation. The choice
of missing pattern matters: random entry masking does not evaluate a
complete missing assay or a whole new farm. If the deployment will
involve structured missingness, build masks resembling that deployment
and examine the errors separately by mechanism and trait.

\
`X7`` ``<-`` ``get_case``(``"G07"``)``$``x`\
`mask`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``FALSE``,`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``X7``)``,`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``X7``)``)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``305``)`\
`repeat`` ``{`\
`  ``mask``[``]`` ``<-`` ``FALSE`\
`  ``mask``[`[`sample.int`](https://rdrr.io/r/base/sample.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``mask``)``,`[`round`](https://rdrr.io/r/base/Round.html)`(``.12``*`[`length`](https://rdrr.io/r/base/length.html)`(``mask``)``)``)``]`` ``<-`` ``TRUE`\
`  ``if``(`[`all`](https://rdrr.io/r/base/all.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``!``mask``)``>``0``)``&&`[`all`](https://rdrr.io/r/base/all.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``!``mask``)``>``1``)``)`` ``break`\
`}`\
`Y`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``X7``)``; ``Y``[``mask``]`` ``<-`` ``NA_real_`\
`mu`` ``<-`` `[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``Y``,na.rm``=``TRUE``)``; ``sig`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``Y``,``2``,``sd``,na.rm``=``TRUE``)`\
`Z`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``Y``,``2``,``mu``,``"-"``)``,``2``,``sig``,``"/"``)`\
`mask_loss`` ``<-`` ``function``(``k``)`` ``{`\
`  ``A`` ``<-`` ``Z``; ``A``[``mask``]`` ``<-`` ``0`\
`  ``for`` ``(``it`` ``in`` ``1``:``80``)`` ``{`\
`    ``s`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``A``,nu``=``k``,nv``=``k``)`\
`    ``rec`` ``<-`` ``s``$``u`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`diag`](https://rdrr.io/r/base/diag.html)`(``s``$``d``[`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``]``,``k``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``s``$``v``)`\
`    ``delta`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``(``A``[``mask``]``-``rec``[``mask``]``)``^``2``)``)`\
`    ``A``[``mask``]`` ``<-`` ``rec``[``mask``]`\
`    ``if``(``delta``<``1e-7``)`` ``break`\
`  ``}`\
`  ``truth`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``X7``)``,``2``,``mu``,``"-"``)``,``2``,``sig``,``"/"``)`\
`  `[`mean`](https://rdrr.io/r/base/mean.html)`(``(``truth``[``mask``]``-``rec``[``mask``]``)``^``2``)`\
`}`\
[`sapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``4``,``mask_loss``)`\
`# Separate package diagnostic: fixed processed geometry, not the same protocol.`\
[`pca_cv`](https://wep69.github.io/pcaLab/reference/pca_cv.md)`(``X7``, kmax``=``4``, repeats``=``20``, holdout``=``.12``, seed``=``305``)``$``table`

The R code illustrates one mask; the independent figure summarizes 30
attempts. The two random-number generators need not select identical
cells. For exact cross-language comparison, save the mask indices and
use them in both implementations. Choose an iteration and convergence
policy before comparing ranks. If the difference in loss between ranks
is small, consider selecting the simpler representation, but record the
rule and the uncertainty of the difference. A nominal one-standard-error
rule computed across overlapping masks is a heuristic, not an
independent-sample confidence interval for future farms.

## Part V. Case C: sampling stability of axes and planes

### Sign, swapping and rotation

A bootstrap distribution is defined by a resampling scheme and a
statistic recomputed in each resample. Under an independent-row
assumption, one can draw $`n`$ row indices with replacement and refit
PCA. In experimental data, whole blocks, whole units or strata may
instead be appropriate; these choices are the topic of Chapter 23.
Treating dependent repeated observations as independent rows can
severely distort uncertainty. An axis can flip sign between fits, and
when eigenvalues are close it may swap rank or rotate continuously
within a nearly degenerate subspace. Averaging raw loading coefficients
without alignment can therefore produce misleading cancellation.

A sign-invariant comparison of two leading unit directions is

``` math
\theta_1=\arccos\left(|v_1^\top v_1^*|\right).
```

For two-dimensional subspaces, let the singular values of
$`V_2^\top V_2^*`$ be $`\sigma_1\geq\sigma_2`$. The largest principal
angle is $`\arccos(\sigma_2)`$ with values in $`[0,\pi/2]`$. A stable
plane can coexist with an unstable first direction. The distance of its
projector is invariant to any orthogonal rotation inside the plane.
Component-level uncertainty requires careful matching and eligibility.
Orthogonal Procrustes rotation may align an entire block for geometric
comparison, but a rotated coordinate should not automatically inherit
the ordered eigenvalue or interpretation of an individual original
eigenvector. The bootstrap literature, including Fisher et al.
([2016](#ref-Fisher2016)) and its [published
correction](https://doi.org/10.1080/01621459.2016.1270064), motivates
computationally efficient and mathematically careful treatment of
loading variability.

![Figure 4. 250 iid row bootstrap samples per fixture. Axis sign is
ignored; plane uses the largest principal angle. Source: 09A separated
covariance fixture and G11. Independent Python
reference.](figuresR03/03-04-bootstrap-angles.svg)

Figure 4. 250 iid row bootstrap samples per fixture. Axis sign is
ignored; plane uses the largest principal angle. Source: 09A separated
covariance fixture and G11. Independent Python reference.

The independent bootstrap used 250 iid row resamples for each of two
covariance fixtures. The median sign-invariant first-axis angle was 6.20
degrees in the separated fixture and 40.37 degrees in G11, the near-tie
fixture. The median largest plane angles were 9.13 and 8.76 degrees,
respectively. These are descriptive comparisons for those specific
matrices, not universal thresholds for axis stability. Their contrast
illustrates why reporting only eigenvalue intervals can conceal
substantial uncertainty in interpretation. G11 is a covariance fixture:
changing to correlation PCA would define a different example.

\
`x11`` ``<-`` ``get_case``(``"G11"``)``$``x`\
`f11`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x11``, scale``=``FALSE``, ncomp``=``4``)`\
`s11`` ``<-`` `[`pca_stability`](https://wep69.github.io/pcaLab/reference/pca_stability.md)`(``f11``, nboot``=``250``, kmax``=``2``, seed``=``306``)`\
`s11``$``summary`\
`# Ordinary row bootstrap under the independent-row teaching assumption.`\
`b11`` ``<-`` `[`pca_boot`](https://wep69.github.io/pcaLab/reference/pca_boot.md)`(``f11``, nboot``=``199``, seed``=``306``)`\
[`str`](https://rdrr.io/r/utils/str.html)`(``b11``, max.level``=``1``)`

The more recent design-aware APIs provide separate bootstrap planning,
refitting, alignment and variable-level summaries. They require an
explicit scheme and an assessment of exchangeability. The simple
`pca_boot` workflow illustrated here should not substitute for those
methods when the active fit carries experimental structure. Chapter 24
discusses the alignment contract in detail, including optimal matching,
signs, spectral ambiguity and the distinction between basis rotation and
stable subspaces.

### Conditional reporting and the pilot coverage evidence

A bootstrap interval is not necessarily available for every simulated
dataset or every resample. Suppose that out of $`M`$ simulated datasets,
$`m`$ emit an interval and $`c`$ emitted intervals include the known
population target. Then the conditional coverage is $`c/m`$, the
reporting rate is $`m/M`$, and the joint emission-and-coverage
probability is $`c/M`$. They are linked by $`c/M=(m/M)(c/m)`$, provided
$`m>0`$. A procedure that rarely emits an interval can have high
conditional coverage and low joint coverage. Both denominators must be
recorded. The same principle applies to conditional frequencies of
variable selection over eligible resamples.

![Figure 5. Previously executed 09A pilot: conditional coverage and
joint emission/coverage have different denominators. Source: 09A
pilot_summary.csv. Independent Python
reference.](figuresR03/03-05-coverage.svg)

Figure 5. Previously executed 09A pilot: conditional coverage and joint
emission/coverage have different denominators. Source: 09A
pilot_summary.csv. Independent Python reference.

The prior 09A independent Gaussian pilot used 120 simulated datasets per
spectral scenario, with 199 bootstrap resamples per dataset. The
separated case yielded 90% conditional coverage for the first variable’s
PC1 contribution and 94.17% for its two-axis communality. The near-tie
case emitted 114 contribution intervals and covered the target in 113,
giving conditional coverage 99.12% but joint emission and coverage
94.17%. The near-tie communality had conditional coverage 89.17%. These
values do not establish that the near-tie individual contribution is
well identified; broad intervals and eligibility rules may explain the
apparently high conditional coverage. The pilot is not a calibration
study of the package’s R intervals and does not cover dependent
experimental resampling. Monte Carlo error is substantial with 120
replicates. For research-level calibration, increase independent
simulation replication, vary sample size and spectral gaps, record
interval widths and failures, and evaluate under plausible dependent
designs.

## Part VI. Decision rules, pitfalls and exercises

### A practical decision record

Start by declaring the intended use of the component representation. For
a descriptive score plot, show the variance captured and assess whether
the omitted geometry matters. For rank selection aimed at
reconstruction, predefine a validation loss and realistic mask or
holdout. For evidence against an independence reference, specify the
null and exchangeability. For interpretation of individual variables,
evaluate axis stability, representation and multiplicity separately.
Keep the complete selection ledger, including criteria that disagree. Do
not compute a majority vote over incompatible criteria and present it as
a statistically validated optimum. A component retained for prediction
may lack stable individual loadings; a stable component may add little
predictive value. These are scientifically meaningful outcomes.

High-dimensional data require special attention. A Marchenko-Pastur
upper edge can be written as $`\sigma^2(1+\sqrt{\gamma})^2`$ under an
ideal isotropic noise asymptotic with $`p/n\to\gamma`$. The actual
ratio, centering convention and noise estimate matter. Correlation,
structured noise, non-Gaussianity and finite sample size can alter the
reference. It is not a universal significance cutoff. A PPCA-BIC
criterion is a model-selection criterion under a likelihood and a
parameter-count convention, not an independent-column test. The number
of free parameters must account for rotational nonidentifiability of the
loading matrix. Methods implemented in the package have
geometry-specific eligibility, and Chapter 05 treats probabilistic
assumptions explicitly.

### Common errors and scientific reporting

Avoid selecting the first two components solely because a journal figure
needs two axes. A two-axis figure can be shown even if a three-axis
representation is selected; report the fraction omitted. Do not
interpret an ordinary permutation p-value as a treatment p-value. Do not
calculate preprocessing parameters using future observations if the
claimed target is prospective performance. Do not interpret the sign of
a bootstrap loading across unmatched axes. Do not present a
non-significant reference result as proof of no structure. Record the
number of attempts, valid fits and eligible axes; if an interval is
suppressed, explain why. Save seeds, code and numerical outputs, not
only a screenshot of the final graph.

### Exact global statistics and the scope of multiplicity adjustment

For a full standardized correlation matrix $`R`$, including zero
eigenvalues if necessary, the spectral sum
$`\sum_{h=1}^{p}(\lambda_h-1)^2`$ equals $`\operatorname{tr}((R-I)^2)`$.
Because the diagonal entries of $`R-I`$ vanish, this trace equals the
sum of squared off-diagonal correlations. Thus a global statistic based
on the full spectrum is sensitive to overall pairwise linear
association, not a specific causal network. Its normalized square root
can be expressed as the root mean square off-diagonal correlation. This
identity also clarifies why a rank-deficient matrix requires care:
omitting null roots from a sum of squared departures from one omits
contributions of one per null direction.

The current `pca_test` code computes Psi as the sum of squared
departures from one over its retained spectral sequence and Phi as the
square root of $`(\sum\lambda_h^2-p)/(p(p-1))`$, floored at zero. The
reported axis flag requires both global p-values and the corresponding
ordered-root p-value to be strictly below alpha. For a wide matrix, the
returned spectral sequence is limited by the centered rank ceiling;
therefore the exact full-spectrum identity for Psi must not be asserted
without including the omitted null roots. The implementation’s null
procedure uses the same spectral sequence. A variable loading-index
statistic is $`v_{jh}^2\lambda_h^2`$ and the correlation statistic uses
$`|\sqrt{\lambda_h}v_{jh}|`$. These tests are not interchangeable with
the contribution $`100v_{jh}^2`$. The variable-level adjustments are
applied separately within each axis and statistic, not jointly over all
axes, metrics or candidate analyses. A scientific report must identify
the family actually controlled.

\
`R`` ``<-`` `[`cor`](https://rdrr.io/r/stats/cor.html)`(``get_case``(``"G01"``)``$``x``)`\
`e`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``R``,symmetric``=``TRUE``)``$``values`\
`psi`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``(``e``-``1``)``^``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``psi``-`[`sum`](https://rdrr.io/r/base/sum.html)`(``(``R``-`[`diag`](https://rdrr.io/r/base/diag.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``R``)``)``)``^``2``)``)``<``1e-8``)`\
`pt``$``variable_correlation_q`\
`pt``$``variable_index_q`

The full-spectrum check uses G01, where the rank ceiling exceeds the
number of variables, and is a deterministic algebraic identity. This
also demonstrates how to avoid interpreting a software field from its
name alone. In the legacy ordinary bootstrap, the implementation
resamples the already processed matrix and refits with the original
scaling encoded in that matrix; the refit recenters where appropriate.
That conditional preprocessing scheme differs from resampling raw
observations and re-estimating scaling in each replicate. Report which
scheme is used, and prefer the design-aware bootstrap when the
scientific target includes that source of variability. A confidence
interval for an ordered eigenvalue, one for a matched coefficient and
one for a whole subspace have different targets. Do not use their
apparent agreement as proof that all scientific uncertainties are
represented.

### Exercises and worked solutions

**Exercise 1 (conceptual).** Why can the Kaiser and cumulative criteria
disagree for G01?

**Solution.** The Kaiser rule compares each eigenvalue with the mean
unit variance of one, whereas cumulative retention compares a sum with a
user-chosen fraction of total variance. PC1 exceeds one and captures
about 78.12%; a target of 90% requires a second axis even though its
eigenvalue is below one. Neither rule alone estimates an objectively
true biological dimension.

**Exercise 2 (conceptual).** A blocked experiment has six observations
per treatment. Is independent column permutation of all plots
automatically valid for a treatment-effect test?

**Solution.** No. Independent permutations disrupt the pairing of
measured variables and may ignore block dependence. A treatment-effect
statistic must have a null randomization appropriate to the design. A
generic covariance-structure permutation answers a different question
even when exchangeability is plausible.

**Exercise 3 (conceptual).** Why can an axis angle be large while a
plane angle remains small?

**Solution.** The first two vectors may rotate within an approximately
fixed two-dimensional subspace when their eigenvalues are close.
Individual directions are then hard to identify, but the plane may be
stable relative to the other directions. Compare projectors or principal
angles before interpreting named axes separately.

**Exercise 4 (computational).** With 199 permutation attempts, four
simulated statistics are at least as extreme as the observed one.
Calculate the corrected p-value and the smallest possible corrected
value.

**Solution.** The p-value is $`(4+1)/(199+1)=0.025`$. The smallest
possible value is $`1/200=0.005`$. These are Monte Carlo values
conditional on the null generation and statistic, not exact
probabilities of the scientific hypothesis.

**Exercise 5 (computational).** In 120 independent simulations an
interval is emitted 114 times and covers 113 times. Calculate reporting
rate, conditional coverage and joint emission and coverage.

**Solution.** The reporting rate is $`114/120=95\%`$, the conditional
coverage is $`113/114\approx99.12\%`$, and joint emission and coverage
is $`113/120\approx94.17\%`$. Reporting the conditional value alone
hides the six samples without an interval. This is the situation in the
near-tie contribution pilot above.

### Reproducibility and where to continue

The independent figures use recorded seeds, registry data and the 09A
pilot results. They are not R outputs. The local R script includes
descriptive selection, null references, a transparent masking baseline
and a simple bootstrap example. Use Chapter 18 for dimensionality
validation, Chapter 19 for inference, and Chapters 23–26 for
design-aware bootstrap and conditional interpretation. The functions
`pca_ncomp`, `pca_parallel`, `pca_broken_stick`, `pca_cv`, `pca_test`,
`pca_boot`, `pca_stability`, `pca_associate` and `pca_teach_ncomp`
provide documented entry points; their execution and optional plotting
remain subject to local validation.

## Extended investigation. Design, null distributions and the cost of choosing a rank

### The null experiment must preserve the structure that is not being tested

Parallel analysis and permutation tests both compare a measured spectrum
with a reference distribution. They need not represent the same
inferential question. A common null construction independently permutes
each variable across the observation rows. This preserves the marginal
distributions and removes the original matching of variable values
across rows. Under independent identically distributed observations and
a null of mutual independence of the columns, such a construction can
provide an exchangeable reference for statistics of joint structure. The
null is not simply that every pairwise linear correlation is zero.
Nonlinear dependence can remain under zero covariance, and an
independence-based permutation reference is not generally calibrated for
that larger class of null distributions. State explicitly which
randomization is justified by the design or stochastic model.

In an agricultural experiment, variation can be induced by a shared
block effect or by the allocation of treatments. If the observed
measurements have different distributions across blocks, freely
permuting every column across all plots removes the block structure as
well as the matching of responses. This is not an innocuous choice. It
changes the reference question from within-block association to
association in a hypothetical sample with the observed margins but
without the original block-specific composition. Independently permuting
each response within a block preserves the marginal values assigned to
that block, though it still destroys alignment of the responses at the
individual plot level. It could be appropriate under a null of
independent response assignments within each exchangeability stratum. It
is not automatically appropriate when fixed treatment effects are
present or when observations are nested at a more complex level. Even a
within-block permutation must be justified.

The G02 teaching dataset makes this contrast concrete. The data contain
five treatment profiles in each of six blocks and four generic active
responses. In a separate Python reference experiment, both permutation
schemes start with the same standardized matrix and calculate its
largest covariance eigenvalue. The observed value is approximately
1.963788. Under 399 independently generated unrestricted column
permutations, the estimated ninety-fifth percentile of the leading
eigenvalue is 1.697203. Under 399 independent column permutations
restricted within the six blocks, the corresponding percentile is
1.611339. The Monte Carlo exceedance probabilities calculated with the
plus-one rule are both 0.0025, because neither simulation ensemble
produced a value as large as the observed one. The numerical agreement
of the two reported probabilities does not establish that the reference
distributions are interchangeable. Their upper quantiles differ, and the
finite resolution prevents distinguishing tail probabilities smaller
than one over four hundred.

This example is deliberately not presented as a treatment randomization
test. The observed fixture has a treatment structure, and neither of
these column-wise schemes is guaranteed to represent the null of no
treatment effect. A scientifically appropriate test of treatment effects
would start from the actual experimental allocation and a statistic
measuring the designated effect, rather than permuting each active
response independently. For a randomized block design with complete
blocks, the joint response vector would remain associated with the same
plot while treatment allocations are permuted within the allowable
randomization structure. For a split-plot design, the water treatment,
for example, may need to be permuted at the whole-plot level, with a
separate scheme for subplots. It is inappropriate to use unrestricted
row shuffling merely because it is supported by a generic permutation
function. The main package inference chapter will distinguish the
analysis of overall component structure from the analysis of
experimental contrasts.

\
`gb`` ``<-`` ``get_case``(``'G02'``)``; ``zb`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``gb``$``x``)`\
`stat_pc1`` ``<-`` ``function``(``z``)`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z``,nu``=``0``,nv``=``0``)``$``d``[``1``]``^``2``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``z``)``-``1``)`\
`observed`` ``<-`` ``stat_pc1``(``zb``)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``92103``)`\
`null_free`` ``<-`` `[`replicate`](https://rdrr.io/r/base/lapply.html)`(``399``,``stat_pc1``(`[`apply`](https://rdrr.io/r/base/apply.html)`(``zb``,``2``,``sample``)``)``)`\
`null_block`` ``<-`` `[`replicate`](https://rdrr.io/r/base/lapply.html)`(``399``, ``{`\
`  ``q`` ``<-`` ``zb`\
`  ``for`` ``(``b`` ``in`` `[`unique`](https://rdrr.io/r/base/unique.html)`(``gb``$``data``$``block``)``)`` ``{`\
`    ``ix`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``gb``$``data``$``block``==``b``)`\
`    ``for`` ``(``j`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``q``)``)``)`` ``q``[``ix``,``j``]`` ``<-`` `[`sample`](https://rdrr.io/r/base/sample.html)`(``zb``[``ix``,``j``]``)`\
`  ``}`\
`  ``stat_pc1``(``q``)`\
`}``)`\
`# Independent R draws: exact quantiles need not match NumPy draws.`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``free``=`[`c`](https://rdrr.io/r/base/c.html)`(``q95``=`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``null_free``,``.95``)``)``,`\
`  p``=``(``1``+`[`sum`](https://rdrr.io/r/base/sum.html)`(``null_free``>=``observed``)``)``/``400``)``,`\
`  block``=`[`c`](https://rdrr.io/r/base/c.html)`(``q95``=`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``null_block``,``.95``)``)``,`\
`  p``=``(``1``+`[`sum`](https://rdrr.io/r/base/sum.html)`(``null_block``>=``observed``)``)``/``400``)``)`

This recipe is a base R illustration, not an assertion that the
package’s inference function implements the restricted scheme. The
random draws differ across the two programming environments. A strict
numerical comparison of the two implementations would require sharing
the same permutation indices and verifying the resulting statistics draw
by draw. That level of comparison is appropriate for software
validation; approximate agreement of quantiles alone is not a sufficient
unit test. For statistical interpretation, however, independently
simulated reference ensembles may be compared as estimates of their
respective null distributions, provided Monte Carlo variability is
acknowledged. Recording the seed and the number of simulations is
necessary but does not ensure reproducibility across different random
number generators.

### Sequential retention decisions and the multiplicity problem

Suppose an investigator calculates a separate null reference for each of
the four ordered eigenvalues. Comparing each observed eigenvalue with a
ninety-fifth percentile is not equivalent to a joint statement that all
retained components are significant at a five percent familywise level.
The ordered eigenvalues are dependent because their sum is fixed in a
correlation analysis and their order constrains their joint
distribution. Furthermore, a later eigenvalue can exceed its null
quantile even when an earlier one does not. A rule that retains a
contiguous leading set and stops at the first failure has a different
interpretation from a rule that selects every crossing independently.
The choice must be specified in advance.

One possible teaching design is to define a global statistic such as the
largest eigenvalue and test only that predeclared statistic. The result
concerns departure of the largest variance direction from its null
reference. It does not provide a test of the second eigenvalue after the
first direction has been estimated, nor does it justify selecting all
variables with large coefficients on the first axis. Another design is
to define a joint maximum over standardized statistics for several
ordered eigenvalues, then obtain its reference distribution by
recomputing the entire statistic in each admissible permutation.
Standardization itself needs a stable definition that is applied
consistently to the observed and permuted statistics. A stepwise
procedure can also be constructed, but its error control depends on the
null structure and the validity of the sequential resampling procedure.
None of these inferential constructions follows merely from drawing
horizontal lines on a scree plot.

For a descriptive analysis, a simple cumulative variance threshold may
be adequate when the intended purpose is data compression. The report
should call it a descriptive threshold. A parallel-analysis crossing is
evidence relative to a particular reference model, not a guarantee that
the retained axes are reproducible in new experiments. A
prediction-based rank decision is a tuning operation, not necessarily a
hypothesis test. These three decisions can disagree for good scientific
reasons. If a low-variance nutrient contrast predicts an important
response, a prediction-based method may retain more axes than a
descriptive variance threshold. If high variance is driven by a single
poorly measured feature, a null spectrum might detect strong joint
variation even though the resulting direction is not useful for
predicting the desired outcome.

The finite number of resamples also limits the resolution of any Monte
Carlo probability. With 399 permutations, a reported value of 0.0025 is
the smallest positive value from the plus-one construction. It should
not be rewritten as zero or as a stronger inequality than the design can
support. When a decision depends on a threshold close to the observed
Monte Carlo estimate, increase the number of resamples under the same
predeclared scheme and quantify simulation uncertainty. Repeating
simulations until a desired significance decision appears changes the
decision procedure and can compromise its interpretation. A transparent
notebook records the original rule and any predetermined criterion for
increasing the simulation budget.

### Validation of the entire pipeline rather than validation of the final matrix

The masked reconstruction experiment in the main chapter addresses a
specific question: how accurately can an incomplete measurement be
reconstructed from other observed entries? A different question is
whether a PCA-based score or prediction is useful on a new plot. For
that problem the appropriate split is at the observation or independent
experimental-unit level. One must train preprocessing, directions, rank
selection, any variable screening and any downstream regression or
classifier using only the training units. In an outer validation split,
the test observations are projected using the training parameters. It is
not necessary to refit a PCA to the test observations, and doing so
would place them in a different coordinate system. If a supervised model
uses the score coordinates, the same score convention must be maintained
in the test set.

Nested validation separates the assessment of a tuning rule from the
final assessment of its generalization performance. In each outer
training set, divide the training units into inner folds. Fit
preprocessing and candidate ranks independently within each inner
training fold, compute the relevant loss on the inner validation units,
and select the rank according to a rule fixed before evaluating the
outer test set. Then fit the entire selected pipeline on the outer
training data and evaluate it once on the outer test data. Repeat over
the outer folds. The resulting loss estimates the performance of the
rank-selection procedure, not merely the performance of a single rank
chosen using all data. In small experiments, this procedure can be noisy
because the inner fits may have few independent units. The solution is
to describe that uncertainty, not to treat the same observations as
independent twice.

A useful example is prediction of yield from nutrient concentrations in
G07. A regression on PCA scores could be compared with a direct
regression on the active features, with the comparison performed inside
a common resampling design. The response must not be included as an
active PCA variable. The rank should be chosen by the prediction loss if
prediction is the stated goal; an analysis designed to compress
nutrients may choose a different rank. If the dataset represents
repeated measurements from plants, a row-based split could leak
plant-specific information across the folds. When data come from
multiple environments, the validation structure should approximate the
intended target environment rather than randomly mixing every
observation. The synthetic G07 dataset is observational and does not
contain a real site or plot hierarchy, so it cannot demonstrate a valid
blocked predictive study by itself.

It is tempting to compare methods after selecting the rank separately
for each on the full dataset, then evaluate the apparent accuracy of the
resulting fits. This produces a comparison of optimized training
outcomes, not a fair assessment of prediction. Even a preprocessing
choice such as standardizing the columns can have a substantial effect
when the test sample contains an unusually large value. If the scaling
factor was calculated from the whole dataset, the training geometry has
already been influenced by that test observation. For a meaningful
benchmark, freeze the splits, use the same loss definition, state which
model choices are tuned, and report failures or inadmissible ranks
rather than replacing them silently. When the scientific goal is
inference rather than prediction, use the relevant design-based
inferential procedure instead of treating cross-validation as a
substitute for it.

### Distinguish failure to identify an axis from failure to estimate a subspace

A bootstrap sample is not simply another exact copy of the original
sample. Its covariance eigenvalues and eigenvectors fluctuate, and near
ties can cause substantial movement of individual directions. Alignment
corrects representational ambiguities but cannot create identification
that the data lack. Suppose the first two population eigenvalues are
identical and separated from the third. An arbitrary direction in their
common eigenspace has the same population objective as any other. A
particular first eigenvector computed in the observed sample is then a
sample-dependent orientation, not an identifiable population vector. A
bootstrap interval for its coefficient may be computationally well
defined after alignment to the sample, yet its interpretation as an
interval for a unique population first direction is questionable.

The projector onto the common eigenspace may remain identifiable. A
rotation-invariant variable representation is the diagonal of that
projector, equal to the sum of squared coefficients for the variables
across the tied block. Another rotation-invariant summary is the squared
distance of a standardized observation from the retained subspace. These
summaries do not depend on assigning a particular axis label inside the
plane. By contrast, an axis-specific variable selection rule can change
substantially when the plane is rotated. When reporting a selection
frequency under bootstrap alignment, the target is the frequency of a
procedure under an explicitly defined reference and eligibility rule; it
is not the probability that a variable is truly relevant to the
biological process. A broad range of possible directions within an
eigenspace may be a reason to report block-level summaries instead.

The 09A pilot illustrates why missing intervals should not disappear
from the denominator. In the near-tie setting, the contribution interval
was emitted in only 114 of 120 samples, and 113 of those intervals
covered the chosen population target. Reporting only 113 divided by 114
makes the procedure look almost perfectly calibrated, whereas reporting
the joint probability of emission and coverage gives 113 divided by 120.
Both values are meaningful, but they answer different questions. In a
real scientific workflow, a procedure that often declines to give an
axis-specific interval may be appropriately cautious. A low issuance
rate, however, limits the usefulness of that procedure for a question
that requires a numerical interval. The researcher should decide whether
a subspace-level target can address the scientific objective more
directly.

### A decision table that a reviewer can reproduce

Before selecting a final rank, assemble a record of the scientific
objective, the geometry, the candidate ranks, the reference distribution
or resampling scheme, and the rules used when components are
indistinguishable. Report whether the selection was decided before or
after examining associations with supplementary variables. If multiple
candidate ranks were compared, include the losses or diagnostic criteria
for all admissible candidates rather than showing only the selected
rank. When an axis is omitted because it fails an eligibility criterion,
distinguish that decision from an axis that has a negligible estimated
variance. A direction may explain appreciable variance but still be too
poorly identified for coefficient-level interpretation.

The distinction between a mathematically permissible rank and a
scientifically useful rank is central to this chapter. The centered data
matrix sets an algebraic upper bound. The intended task and the quality
of measurement impose additional constraints. No fixed rule such as an
eigenvalue exceeding one, a particular cumulative percentage, or a
particular permutation quantile is appropriate for every objective. A
defensible choice combines transparent descriptive evidence with
validation or inference suitable for the question. The accompanying R
examples are recipes for implementing these ideas; until they have been
executed in the target environment, only the independent Python
reference results should be described as numerical findings of this
edition.

## References

Camargo, Arley. 2022. “PCAtest: Testing the Statistical Significance of
Principal Component Analysis in r.” *PeerJ* 10: e12967.
<https://doi.org/10.7717/peerj.12967>.

Fisher, Aaron, Brian Caffo, Brian Schwartz, and Vadim Zipunnikov. 2016.
“Fast, Exact Bootstrap Principal Component Analysis for p \> 1 Million.”
*Journal of the American Statistical Association* 111 (514): 846–60.
<https://doi.org/10.1080/01621459.2015.1062383>.

Horn, John L. 1965. “A Rationale and Test for the Number of Factors in
Factor Analysis.” *Psychometrika* 30: 179–85.
<https://doi.org/10.1007/BF02289447>.

Jolliffe, Ian T., and Jorge Cadima. 2016. “Principal Component Analysis:
A Review and Recent Developments.” *Philosophical Transactions of the
Royal Society A* 374: 20150202.
<https://doi.org/10.1098/rsta.2015.0202>.

Saccenti, Edoardo, and Jose Camacho. 2015. “Determining the Number of
Components in Principal Components Analysis: A Comparison of
Statistical, Crossvalidation and Approximated Methods.” *Chemometrics
and Intelligent Laboratory Systems* 149: 99–116.
<https://doi.org/10.1016/j.chemolab.2015.10.006>.
