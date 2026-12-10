# Bootstrap intervals for contributions and communalities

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
> 0.8.0.9014. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Bootstrap uncertainty of variable metrics: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_25.svg)

Bootstrap uncertainty of variable metrics: scientific teaching
infographic, diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

For each eligible matched axis, compute the metrics from the bootstrap
fit rather than carrying forward the original eigenvalue. A prefix
subspace uses the leading original spectral order and requires a
separated boundary. Consequently, eligibility for an axis and for a
subspace need not coincide. The interval is a conditional pointwise
percentile summary.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on bootstrap intervals for contributions and
communalities; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Conditional variable uncertainty and Ovalles-Collins selection (06C)

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, scale ``=`` ``TRUE``, ncomp ``=`` ``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``, ``"iid"``, ``TRUE``)``, ``999``, seed ``=`` ``11``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``)`\
`m`` ``<-`` `[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``m``$``axis``, ``metric`` ``==`` ``"contribution_pct"``)`\
`m``$``subspace`\
`oc`` ``<-`` `[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a``, step ``=`` ``0.01``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``oc``$``axis``, ``cutoff`` ``==`` ``0.50``)`\
`oc``$``variable`

For each matched axis, percentile summaries condition on the draws
satisfying its eigengap and similarity diagnostics. A requested subspace
of dimension j always uses the original leading spectral prefix 1:j and
its boundary gap, not reordered or Procrustes-rotated individual
eigenaxes. This matters when axes exchange rank or are nearly tied.
Joint metrics may remain interpretable when individual axes are not
identifiable.

For correlation PCA only,
[`pca_boot_oc()`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)
recalculates the strict original selection comparison for each draw,
including its own eigenvalue. It reports selection counts and
frequencies, thresholds and margins. Any/all summaries require common
eligibility across all selected axes. Failed, unmatched or ineligible
attempts do not count as nonselection. The Monte Carlo standard error
estimates simulation precision conditional on the eligible draws; it is
not an interval for population selection probability. The defaults
require at least 100 eligible draws and 80% of attempted draws for
percentile limits; these are reporting safeguards, not calibration
guarantees. The intervals are pointwise, conditional, and their nominal
sampling coverage is not validated. No p-values or
multiplicity-controlled confidence statements are supplied.

### A small verification: Conditional interval and reporting count

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`x`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``12``,``14``,``17``,``NA``,``NA``,``20``)`\
`valid`` ``<-`` `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``x``)`\
[`c`](https://rdrr.io/r/base/c.html)`(``attempted``=`[`length`](https://rdrr.io/r/base/length.html)`(``x``)``,eligible``=`[`sum`](https://rdrr.io/r/base/sum.html)`(``valid``)``,fraction``=`[`mean`](https://rdrr.io/r/base/mean.html)`(``valid``)``)`\
[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``x``[``valid``]``,`[`c`](https://rdrr.io/r/base/c.html)`(``.025``,``.975``)``,type``=``7``)`

### Applied agronomy exercise

Compare the number of eligible draws for PC1 and the leading
two-dimensional subspace. Inspect the estimate, quantile limits and
sufficiency flag. With a deliberately small attempt count, change the
reporting minimum and check that intervals may disappear while observed
estimates remain available.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Do not sum marginal confidence limits to obtain a confidence interval
for a sum. The pilot benchmark in this package found nonuniform
coverage, so nominal 95% must not be advertised as calibrated coverage.
Report both attempted and eligible counts.

### Independent Monte Carlo pilot: reporting and coverage

The 09A pilot used 120 independent Gaussian samples per scenario, 80
observations per sample and 199 bootstrap attempts. The target
contribution concerns the first variable in PC1; the joint target is the
first variable’s communality in PC1–PC2. All results below were computed
in Python, not by running pcaLab. They concern the particular pilot
protocol, not general interval calibration.

| Scenario | Target | Reported | Covered | Conditional coverage (%) | Emitted and covered (%) |
|----|----|---:|---:|---:|---:|
| separated | PC1_PC2_communality_V1 | 120/120 | 113 | 94.17 | 94.17 |
| separated | PC1_contribution_V1 | 120/120 | 108 | 90.00 | 90.00 |
| near_tie | PC1_PC2_communality_V1 | 120/120 | 107 | 89.17 | 89.17 |
| near_tie | PC1_contribution_V1 | 114/120 | 113 | 99.12 | 94.17 |

![Conditional coverage and joint interval emission and coverage in the
09A Python pilot.](figures09B/coverage.svg)

Conditional coverage and joint interval emission and coverage in the 09A
Python pilot.

A near-tie contribution interval was emitted in 114 of 120 simulations.
Of those intervals, 113 covered the target, giving 113/114 = 99.12%
conditional coverage. However, only 113/120 = 94.17% of all simulated
samples both emitted an interval and covered the target. These
quantities must be reported together. A high conditional coverage can
arise because wide intervals are emitted or because the eligibility rule
changes which samples receive intervals. It is not evidence that the
individual eigenaxis is stable.

The observed 89.17% coverage for the near-tie communality illustrates
that even a more stable estimand need not have nominal percentile
coverage. An independent simulation study should increase the number of
samples and reamplings, consider sample size, skewness, dependence,
missingness and block sampling, and quantify the Monte Carlo error of
the estimated coverage. If an interval is not emitted, the failure or
insufficiency remains part of the denominator.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_boot_variable_metrics()`

Summarize conditional uncertainty for centered classical PCA variable
geometry.

\
[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``aligned``, components ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``aligned``$``raw``$``plan``$``fit``$``ncomp``)``,`\
`  conf ``=`` ``0.95``, min_valid ``=`` ``100L``, min_fraction ``=`` ``0.8``)`

- **aligned:** Output of pca_boot_align.

- **components:** Strictly increasing positive retained indices.

- **conf:** Nominal percentile interval level, strictly between zero and
  one.

- **min_valid:** Minimum eligible draws for reporting intervals, at
  least two.

- **min_fraction:** Minimum eligible fraction of all attempted draws.

**Returns:** A list with long axis and subspace tables, attempt ledger
and settings. Tables contain reference estimates, means, medians,
standard deviations, percentile limits, counts and sufficiency flags.

Axis summaries use individually eligible matched eigenaxes. For every
requested index j, joint metrics use the original leading spectral
prefix 1:j, conditioned on a separated boundary, not the matched-axis
prefix. The two scopes may use different denominators. Subspace
summaries do not imply individual eigenaxis identification.
Contributions are percentages; cos2 and communality are proportions.
Quantiles use type 7. Intervals are pointwise, conditional on
eligibility, with nominal coverage not calibrated. Insufficient draws
suppress limits; descriptive summaries and attempt counts remain.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``2``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``10``,seed``=``1``)``)`\
[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a``,min_valid``=``2``,min_fraction``=``0``)``$``axis`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``FALSE``, ncomp``=``3``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``10``,seed``=``2``)``)`\
[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``)``,min_valid``=``2``,min_fraction``=``0``)``$``subspace`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``,metadata``=`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``,trt``=``iris``$``Species``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``,level``=``"means"``,ncomp``=``1``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"stratified"``,``TRUE``)``,``10``,seed``=``3``)``)`\
[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a``,conf``=``.90``,min_valid``=``2``,min_fraction``=``0``)``$``axis`

## Expanded scientific tutorial (R07)

> **Reproducibility.** New figures and numerical tables are independent
> Python reference calculations on synthetic teaching data or explicitly
> constructed examples. R recipes are supplied for local validation and
> have not been executed.

\
`read_r07`` ``<-`` ``function``(``id``)`` ``{`\
`  ``path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, ``"datasets"``,`\
`                      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``id``, ``".csv"``)``, package``=``"pcaLab"``)`\
`  ``if`` ``(``!`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Teaching dataset not found; install the updated pcaLab source."``)`\
`  ``utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``, stringsAsFactors``=``FALSE``, check.names``=``FALSE``,`\
`                  colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`}`

### What does an uncertainty interval for contribution estimate?

In an agricultural multivariate study, a variable can be highly
represented by a leading principal plane and yet have a modest
coefficient on a particular axis. A report that assigns a single rank to
each variable without acknowledging this distinction can overstate the
precision of its scientific interpretation. The uncertainty module in
pcaLab separates metrics referring to individually matched eigenaxes
from metrics referring to original leading spectral subspaces. It also
preserves the count of draws in which a particular interpretation is
defined. The resulting percentile summaries describe an empirical
conditional distribution under a specified resampling and alignment
procedure. They are not established simultaneous confidence regions, and
their nominal sampling coverage must not be assumed without a validation
study.

Start with an explicit scientific target. Suppose the investigation
concerns mineral nutrition of a fixed set of crop treatments. The
analyst might ask which nutrient participates most strongly in the first
standardized direction of variation among treatment profiles. This is a
question about an estimated eigenvector and its squared entries,
conditional on being able to identify that direction. Alternatively, the
analyst might want to know whether the first two principal dimensions
capture most of the variation of each nutrient. This is a question about
a joint representation, which may remain meaningful even when the
internal directions rotate. A third question concerns the contribution
of each nutrient to the total captured variance across the plane. These
are three separate target quantities. A broad statement that a variable
is important without naming the metric can conceal the distinction.

The resampling law also determines the target. A plot-level bootstrap of
a PCA of treatment means is an analysis of the variation induced by
re-estimating the profiles of the original treatment set. An IID
bootstrap of individual plant observations is an analysis of a different
covariance structure. The uncertainty in a profile-based contribution
need not resemble the uncertainty of a row-level contribution. A
treatment effect, a regression coefficient for yield, a causal influence
on nutrient uptake, and a PCA loading are all different estimands. The
bootstrap cannot turn one into another merely by attaching limits to an
observed value. This chapter assumes a centered classical PCA of a
clearly defined active matrix, with the response identities, processing
rule and retained dimension fixed before the attempt series.

#### Mathematical definitions and the denominators that give them meaning

Let $`Z`$ contain the processed centered observations and let
$`S=Z^\top Z/(n-1)=V\Lambda V^\top`$ be the classical sample covariance.
For retained positive eigenvalues $`\lambda_h`$, the standardized score
$`t_h/\sqrt{\lambda_h}`$ has sample variance one, where $`t_h=Zv_h`$.
The sample covariance of variable $`Z_j`$ with this standardized score
is $`\sqrt{\lambda_h}v_{jh}`$. If $`s_j`$ is the sample standard
deviation of the processed variable, the correlation is

``` math
r_{jh}=\frac{\sqrt{\lambda_h}v_{jh}}{s_j}.
```

The distinction between a coefficient, a covariance loading and a
correlation loading matters when scaling is not used. The coefficient is
dimensionless in the chosen coordinate system and satisfies a unit-norm
constraint for each orthonormal eigenvector. The covariance loading
inherits the units of the processed variable. The correlation loading is
bounded in absolute value by one. In correlation PCA all processed
standard deviations are one, so the covariance and correlation loadings
coincide numerically. In covariance PCA they do not. A variable can have
a relatively small coefficient in a high-variance direction but still
correlate strongly with its score, or the reverse, depending on its own
variance. These are not conflicting results; each uses a different
denominator.

The axis contribution percentage is $`100v_{jh}^2`$. Its sum over
variables is exactly 100 for each classical orthonormal eigenaxis.
Squared correlation, also called the variable’s axis cos2 here, is
$`r_{jh}^2`$. Its sum over the retained axes for a given variable is the
proportion of that variable’s variance captured by the retained spectral
prefix. In a full positive spectrum, this sum is one, up to numerical
error, provided the variable has nonzero variance. This is because the
diagonal of $`S`$ can be reconstructed from the eigenvalues and
eigenvectors. The sum of contributions over axes, in contrast, is not a
fraction of the variable’s variance; it is a sum of shares of different
eigenaxes. A variable whose coefficient is large on two axes need not
have the largest captured variance, because the eigenvalues may be very
different.

For the original leading $`k`$-dimensional subspace, define captured
variance $`a_{jk}=\sum_{h=1}^k\lambda_h v_{jh}^2`$. The communality is
$`h^2_{jk}=a_{jk}/s_j^2`$. The subspace contribution percentage is
$`100a_{jk}/\sum_{h=1}^k\lambda_h`$. The mean-axis contribution
percentage is $`(100/k)\sum_{h=1}^k v_{jh}^2`$. The last two are
normalized across variables to sum to 100 but they describe different
allocations. The subspace contribution weights each axis by its
eigenvalue, whereas the mean-axis contribution gives each retained
orthonormal direction equal weight. In a standardized PCA, captured
variance and communality coincide; in a covariance PCA they differ by
the variable’s processed variance. Every bootstrap draw repeats these
calculations with its own sample standard deviations, eigenvalues and
basis.

A small algebraic example shows the contrast. Consider two variables
whose retained coefficients in a three-variable orthonormal basis are
$`v_{11}=1/\sqrt{2}`$ and $`v_{12}=0`$, and $`v_{21}=1/\sqrt{2}`$ and
$`v_{22}=0`$. A third variable has coefficient one on the second
direction. The first two columns can be completed to an orthonormal
basis by the remaining contrast. With eigenvalues 4 and 1 in the
retained plane, the first two variables each contribute 50 percent to
PC1 and zero to PC2; the third contributes 100 percent to PC2. The
eigenvalue-weighted subspace contributions of the first two variables
are each 40 percent and the third is 20 percent. The mean-axis
contributions, on the other hand, are 25, 25 and 50 percent. The same
plane therefore leads to different variable rankings under the two
targets. To discuss communalities, the variance of each original
variable must also be specified, including any discarded component. The
example intentionally uses covariance rather than unit-variance
geometry, so the eigenvalues need not sum to three.

#### Invariance under rotations and the proper joint covariance

A projector $`P_k=V_kV_k^\top`$ depends only on the retained subspace,
not on the particular orthonormal basis inside it. The mean-axis
contribution is proportional to the diagonal of that projector. Captured
variance is the diagonal of the retained covariance
$`V_k\Lambda_k V_k^\top`$. If a draw is rotated by an orthogonal matrix
$`Q`$, the same retained covariance can be written as
$`(V_kQ)(Q^\top\Lambda_kQ)(V_kQ)^\top`$. The full covariance in the
middle is generally not diagonal. Taking the diagonal of the original
spectral eigenvalues and multiplying them by squared entries of the
rotated basis would not reproduce the captured variance. This is the
reason the software computes joint metrics using the original spectral
prefix and its original eigenvalues, even though it supplies separately
rotated subspace coordinates for interpretation.

For signed individual loadings, the alignment procedure must also
establish a common sign convention. An empirical distribution that mixes
a direction and its negative can have a misleading mean close to zero.
Matching and sign correction resolve algebraic ambiguity without
imposing an arbitrary rotation. For squared contributions and cos2 the
sign is irrelevant, but the matching of axes still matters when spectral
ranks exchange. A conditional interval for reference PC1 contribution
pertains to the direction matched to reference PC1, not necessarily the
draw’s first-ranked eigenvector. The spectral prefix summary avoids this
distinction at the plane level by using the original order. Chapter 24
develops these facts geometrically; here they determine which quantities
are legitimate inputs to the uncertainty calculation.

The distinction is also important when considering a nearly tied
spectrum. The population direction may be poorly defined or the observed
reference separation may be too small for the diagnostic. An empirical
vector of contribution percentages still exists in each fit, but
averaging those vectors without recognizing ambiguity can imply a
precise axis identity where none exists. The implementation uses the
local-gap and similarity gates for individually matched axes, and the
boundary-gap gate for each leading spectral prefix. The diagnostic
thresholds are not tests of whether an eigenvalue is equal to its
neighbor in the population. They are a conservative reporting policy
that preserves the evidence about interpretability. A meaningful
uncertainty report should show how many values were retained by that
policy.

### Conditional percentile summaries step by step

Let $`B`$ be the requested number of bootstrap attempts. For a target
metric $`M_j`$, let $`E_{bj}`$ indicate that attempt $`b`$ has valid
refit, valid alignment and the required eligibility property for this
metric. The empirical distribution for the summary is constructed from
the values $`M_{bj}`$ for which $`E_{bj}=1`$. Its size $`m_j`$ is the
sum of the indicators, not the total number of attempts. The program
retains the unconditional denominator $`B`$ as well as the numbers of
successful refits and alignments. Each of these counts describes a
different stage of the pipeline. The number of successful raw fits
cannot be used as a substitute for the number of individually eligible
axes.

The point estimate displayed in the output is the metric from the
reference fit, not necessarily the mean or median of the resampled
values. The latter are separate summaries. A bootstrap mean differing
from the observed estimate may indicate finite-sample nonlinearity, a
conditional-selection effect or a skewed empirical distribution. It
should not automatically be used as a bias-corrected estimate. The
module does not supply BCa or studentized intervals, and it does not
calculate a sampling distribution for bias correction. Such methods
require further assumptions and validated implementations. In
particular, jackknife acceleration may be unstable near spectral
multiplicity, where deleting one observation can change the chosen axis
ordering.

The two percentile endpoints use the ordinary type-7 empirical quantile
convention. Sort $`m`$ eligible values as $`x_{(1)},\ldots,x_{(m)}`$.
For probability $`q`$ between zero and one set $`h=1+(m-1)q`$, let
$`l=\lfloor h\rfloor`$ and $`\gamma=h-l`$. Between adjacent order
statistics, the quantile is $`(1-\gamma)x_{(l)}+\gamma x_{(l+1)}`$, with
the usual endpoint convention. For a nominal 95 percent summary, use
probabilities 0.025 and 0.975. Suppose the five eligible contribution
percentages are 10, 12, 14, 20 and 24. The lower position is 1.1, giving
10.2, and the upper position is 4.9, giving 23.6. The descriptive mean
is 16 and the median is 14. These numbers are arithmetic examples; five
eligible attempts are not a defensible final bootstrap distribution.
Under the default count requirement of 100, the percentile limits would
be withheld even though the descriptive summaries are computable.

The second reporting requirement is the eligible fraction of all
attempted draws. If the default is 0.8 and 100 of 200 attempts are
eligible, the count requirement is met but the fraction is only one
half. The program suppresses the interval. If all 99 of 99 attempts are
eligible, the fraction requirement is met but the absolute count is not.
Both conditions are needed. Neither condition ensures that the estimated
quantiles are accurate approximations to a population confidence
interval; they simply prevent the most obviously sparse or selectively
reported intervals. Increasing the count without addressing the
scientific reasons for ineligibility can produce many conditional values
while leaving the same low fraction. The proper response depends on the
intended estimand.

Percentile limits are marginal or pointwise. They do not describe a
simultaneous region for the entire vector of contributions. In a
classical PCA, the contributions across variables sum to 100 in each
draw, so the vector is constrained and its entries are dependent.
Marginal lower limits need not sum to 100, and marginal upper limits can
sum to more than 100. This is not a violation of the mathematical
identity. It reflects the fact that the endpoints for different
variables can occur in different draws. A confidence interval for a
difference of contributions should be formed from paired differences
within the same eligible attempts, not by subtracting unrelated marginal
endpoints. The current function returns summaries rather than a
calibrated paired-contrast or simultaneous-inference routine. Analysts
who require formal statements about rank or differences should preserve
the draw-level data, formulate the joint target and validate the
procedure separately.

### Case A. Nutrient contributions and communalities in G07

The G07 teaching dataset contains 72 synthetic nutrient observations.
Five nutrient variables are active; productivity is supplementary. In
the independent reference, the columns are centered and scaled to unit
sample variance. Each of 499 attempts draws 72 row indices with
replacement under an illustrative IID assumption, refits the correlation
PCA, and solves the retained two-axis assignment. The reference first
component contributes about 55.07 percent of the total variance; the
first two components jointly explain about 87.36 percent. This high
cumulative variance does not establish precise representation of every
variable, as shown by the different communalities. The independent
eligibility diagnostics retain all 499 attempts for PC1 and all 499 for
the leading plane; PC2 is individually eligible in 498. All calculations
are conditional on the fixed synthetic dataset, not on replicated field
trials.

The following table gives the independent pointwise empirical quantiles
for the first-axis contribution of each variable and the joint
communality. These values are reproduced by the Python script with its
own seed and numerical libraries. They are not results obtained by
executing pcaLab, and an independent R RNG will not yield the identical
attempt series. The table is a teaching reference for expected
calculations, not a certificate of equivalence of the two
implementations.

| Nutrient | PC1 contribution (%) | 2.5% quantile | 97.5% quantile | Plane communality | 2.5% quantile | 97.5% quantile |
|----|---:|---:|---:|---:|---:|---:|
| N | 24.766 | 20.200 | 29.856 | 0.6975 | 0.5856 | 0.7950 |
| P | 15.189 | 2.686 | 22.385 | 0.9644 | 0.9345 | 0.9785 |
| K | 28.878 | 23.151 | 38.262 | 0.9428 | 0.9121 | 0.9656 |
| Ca | 18.384 | 4.308 | 25.803 | 0.8451 | 0.7803 | 0.9112 |
| Mg | 12.783 | 3.581 | 25.876 | 0.9184 | 0.8629 | 0.9598 |

![Reference PC1 contribution estimates and pointwise conditional
percentiles from G07.](figuresR07/v25_01.svg)

Reference PC1 contribution estimates and pointwise conditional
percentiles from G07.

![Leading-plane communality estimates and pointwise conditional
percentiles. The target differs from contribution to
PC1.](figuresR07/v25_02.svg)

Leading-plane communality estimates and pointwise conditional
percentiles. The target differs from contribution to PC1.

Phosphorus has a relatively small first-axis contribution and a wide
empirical distribution of that contribution, but a high leading-plane
communality. This means the two retained axes together capture a high
proportion of the standardized phosphorus variation even though
phosphorus’s share of the first direction is not especially large.
Nitrogen has a substantial share of PC1 but a lower plane communality
than the other nutrients. A researcher interested in representing
nitrogen variability might consider whether a larger dimension is
useful, rather than simply declaring it the most important nutrient from
its first-axis contribution. These geometric descriptions do not
establish that changing the amount of a nutrient would increase yield.
The data are synthetic and the PCA does not fit a response model with
yield as the dependent variable.

The first-axis contribution intervals for several nutrients overlap.
Overlap of marginal intervals is not a formal test that the underlying
contributions are equal. The estimates are correlated, as each draw uses
the same set of sampled rows and contribution totals are constrained. A
correct comparison of nitrogen and potassium, for example, would examine
the empirical distribution of their paired difference under the same
eligible PC1 attempts. This target is distinct from testing whether the
underlying covariance with productivity is zero. A report may say that
the ranking is sensitive to sample composition when the paired
differences frequently change sign, but a calibrated rank-selection
guarantee would require a separate validation study. Avoid inferring
that the nutrient with the largest observed contribution is
automatically the best candidate for a fertilizer recommendation.

![Dependence between nitrogen and phosphorus contribution values across
eligible draws. Each PC1 contribution vector sums to 100
percent.](figuresR07/v25_03.svg)

Dependence between nitrogen and phosphorus contribution values across
eligible draws. Each PC1 contribution vector sums to 100 percent.

The code below estimates the same types of metrics using the installed
package. The count of 49 is chosen only for a local smoke test, so the
deliberately lowered reporting requirements demonstrate the output
structure. The lowered thresholds must not be confused with the default
reporting policy or with a final study. A separate final run should use
a justified attempt count and the planned eligibility requirements. The
reference data helper reads the exact packaged synthetic dataset without
relying on an external spreadsheet.

\
`g`` ``<-`` ``read_r07``(``"G07"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``[``cols``]``,scale``=``TRUE``,ncomp``=``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,confirm``=``TRUE``)``,``49``,seed``=``2501``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``)`\
`m`` ``<-`` `[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a``,min_valid``=``2``,min_fraction``=``0``)`\
`first`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``m``$``axis``,``metric``==``"contribution_pct"`` ``&`` ``component_index``==``1``)`\
`plane`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``m``$``subspace``,``metric``==``"communality"`` ``&`` ``k``==``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``first``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``plane``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``first``$``estimate``)``-``100``)``<``1e-8``,`\
`          `[`all`](https://rdrr.io/r/base/all.html)`(``first``$``n_eligible``<=``first``$``n_attempted``)``)`\
`# A final analysis needs its prespecified count/fraction and an adequate nboot.`\
`m_default`` ``<-`` `[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``m_default``$``axis``$``lower``)``)``)`

The last assertion follows from requesting fewer than 100 attempts. It
is an expected failure of the reporting gate, not a failure of the
mathematical definition. A software regression test should distinguish
this from an unintended NA caused by nonfinite computations. Check the
`sufficient` flag, the eligible count and fraction, and the descriptive
mean before attributing a missing limit to a bug. The expected result
under the default policy is that finite descriptive quantities can
coexist with suppressed endpoints. If there are no eligible values at
all, the descriptive mean and median are undefined as well.

### Case B. Why near-tied axes can have no intervals but a useful plane

Use the four-variable fixed spectra of chapter 24. In the near-tied
reference the first two eigenvalues are 1.60 and 1.58, and their
relative difference is 0.0125. Both local gaps for the first two
directions fail the default separation gate. Every raw draw is a valid
algebraic PCA in the independent experiment, yet no attempt qualifies
for the first or second individual-axis contribution summary. The
leading plane is separated from the complement, and all 499 attempts
meet the boundary requirement. The correct interpretation is that the
individual-axis targets are unreported under this policy while the
leading-plane target is defined for these draws. An undefined interval
is not an interval of zero width, and the observed first-axis
contribution of 25 percent in the constructed reference must not be
replaced by zero.

The fixed reference plane has communality 0.795 for V1 in the near-tied
matrix and 0.825 in the separated matrix. Both values follow directly
from the squared Hadamard coefficients of one quarter and the sum of the
first two eigenvalues. Since the variable standard deviations are one,
the captured variance and communality coincide. The independent
resamples produce different distributions around these fixed sample
reference quantities. The distributions measure sensitivity to the
empirical resampling law, not whether an interval covers a particular
population parameter. A stable leading plane can be studied by
considering its projector distance, captured variance, and variable
representation jointly. It is not necessary to attach a physiological
interpretation to the order of internal axes when that order is
ambiguous.

![Empirical distributions of V1 leading-plane communality under the
separated and near-tied constructed references.](figuresR07/v25_04.svg)

Empirical distributions of V1 leading-plane communality under the
separated and near-tied constructed references.

The G07 example has many eligible axes and a stable leading plane under
the stated gates. The constructed near-tie reference has none of the
former and all of the latter. These contrasting cases expose why one
cannot summarize bootstrap quality using a single overall percentage of
valid fits. The valid count may be identical in two studies with very
different interpretability. In particular, it is misleading to report
that the bootstrap was successful in all draws and then to present
individual-axis intervals without accounting for local gaps. The report
should make clear that a raw fit’s numerical success does not establish
identity of a matched axis.

![Counts of attempts and eligible G07 targets. Counts for the near-tie
case are tabulated in chapter 24.](figuresR07/v25_05.svg)

Counts of attempts and eligible G07 targets. Counts for the near-tie
case are tabulated in chapter 24.

In a real experiment, two similar roots can arise because distinct
processes have similar strengths, because several measurements are
redundant, or because sample variability makes the roots appear close.
The eigenvalue gap alone does not establish which explanation is
correct. If one wishes to claim that two mechanisms are distinct,
external physiological measurements or a designed multivariate model may
be needed. Within PCA, an honest conclusion might be that a
two-dimensional nutrient-response representation is relatively stable
while its orientation is reference-dependent. This is a more
scientifically constrained statement than naming two supposedly
independent biological mechanisms from a rotated loading matrix.

The following R construction creates an exact reference spectrum, making
the expected gate behavior explicit. It uses the same mathematical
construction as chapter 24, but its random observation directions are
generated in R. The code verifies the sample eigenvalues before calling
the package. The theoretical outcome is that the first two reference
local gaps do not meet the default criterion. If the local installation
emits individual-axis limits nevertheless, inspect the version and the
definition of the diagnostic before attributing the difference to random
variation. The difference should not depend on which row indices were
drawn, because the reference-gap gate is fixed.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``2502``)`\
`Q`` ``<-`` `[`qr.Q`](https://rdrr.io/r/base/qraux.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``1``,`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``80``*``4``)``,``80``,``4``)``)``)``)``[``,``2``:``5``]`\
`H`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``1``,``1``,``1``,``-``1``,``1``,``-``1``,``1``,``1``,``-``1``,``-``1``,``1``,``-``1``,``-``1``,``1``)``,``4``,``4``)``/``2`\
`z`` ``<-`` ``Q`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`diag`](https://rdrr.io/r/base/diag.html)`(`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``79``*`[`c`](https://rdrr.io/r/base/c.html)`(``1.6``,``1.58``,``.6``,``.22``)``)``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``H``)`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``z``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``z``,scale``=``TRUE``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``49``,seed``=``2503``)``)`\
`m`` ``<-`` `[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a``,min_valid``=``2``,min_fraction``=``0``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``m``$``axis``$``n_eligible``==``0``)``,`[`all`](https://rdrr.io/r/base/all.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``m``$``axis``$``lower``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`subset`](https://rdrr.io/r/base/subset.html)`(``m``$``subspace``,``k``==``2`` ``&`` ``metric``==``"communality"``)``)`

This negative test is valuable because an implementation might
mistakenly rotate the near-tied axes to their reference and then report
narrow intervals. Rotation could reduce variation that is scientifically
part of the estimator. Fisher and colleagues (2016, with subsequent
published correction) discuss the interpretation of bootstrap rotational
variability in PCA. The subspace interpretation avoids claiming
individual-axis stability without suppressing legitimate variation in
the plane itself. The reader should distinguish a basis-dependent
loading vector from an invariant spectral representation when selecting
an uncertainty target.

### Case C. Conditional versus unconditional emission and coverage

The preceding cases involve one fixed empirical dataset each. They
illustrate what the output means, but they cannot assess frequentist
coverage. A coverage study requires repeatedly generating independent
datasets from a specified population model with a known target. For each
dataset the full analysis is conducted, including fitting, constructing
the resampling distribution, alignment, eligibility, and interval
calculation. Only then can the analyst assess how often reported
intervals contain the known target. The population covariance spectrum
and target must be known or computed with sufficiently high precision.
In a near-tie population the target itself must be carefully defined:
when exact multiplicity makes an ordered axis arbitrary, coverage of a
chosen individual eigenvector may not be a meaningful scientific
property. A subspace or projector target is more appropriate.

The 09A pilot already included two Gaussian population settings, each
with 120 independently generated datasets and 199 resamples per dataset.
Its conditional and joint coverage figures are reproduced earlier in
this chapter. For the near-tie first-axis contribution, 114 datasets
emitted intervals and 113 of those contained the target. Conditional
coverage is therefore approximately 99.12 percent. The emission rate is
95 percent and the joint event of emission and coverage occurs in about
94.17 percent of all simulated datasets. The conditional percentage
alone gives a potentially misleading impression. It is affected by the
selection rule and interval widths. The estimated coverage of the joint
event is a separate property of the entire reporting procedure. Neither
number proves nominal 95 percent calibration, especially with only 120
independent datasets. The exact target and assumptions are given in the
independent benchmark; this chapter does not claim that R was run to
reproduce those results.

A more extensive validation design should predefine several spectral
structures, sample sizes, and numbers of active variables. Include
skewed, heavy-tailed and contaminated distributions if the intended
scientific settings warrant them. For an agronomic block experiment,
simulate complete and incomplete block layouts with varying block
effects and numbers of independent blocks; then evaluate the procedure
under the same sampling law it claims to approximate. Recompute adjusted
means within each attempt when the estimand uses adjusted means. Test
positive cases in which the estimator is consistently defined and
negative cases in which support may disappear. The result should
separate failure to estimate, failure to align, insufficient
eligibility, and conditional coverage. A model with heavy dependence and
only a few independent blocks cannot be validated by a large number of
IID rows in a different simulation.

Suppose a simulation has 1,000 independent datasets and 800 report an
interval, of which 760 cover. The conditional coverage is 0.95, but only
76 percent of datasets emit and cover. The approximate binomial standard
error for the conditional coverage under independent simulation datasets
is the square root of $`0.95(1-0.95)/800`$, approximately 0.0077. The
uncertainty of the joint event can be estimated with the denominator
1,000 and probability 0.76, giving approximately 0.0135. These Monte
Carlo standard errors describe precision of the simulation estimates,
not the precision of a specific agricultural interval. The simulation
itself has two layers of random numbers: sampling the independent
datasets and generating the resamples inside each dataset. Both seeds
and their indexing need to be recorded.

For the pointwise intervals, the lower and upper tails of a nominal 95
percent empirical distribution use only a small proportion of eligible
draws. With 100 eligible observations, the lower endpoint is
interpolated near the third or fourth order statistic. With 1,000 it is
near the 26th. More draws can reduce numerical variability of quantile
estimates, provided the underlying law is fixed and the values remain
interpretable. But a small eigengap or lack of independent units is not
a Monte Carlo problem. Increasing the attempt count cannot make a
systematically ineligible reference direction identifiable. In the
validation study, report the eligible fraction and the number of
distinct sampling entities in addition to the number of attempts.

#### Joint comparisons and a possible research extension

A natural extension beyond the current marginal summaries would be to
construct simultaneous uncertainty descriptions for the contribution
vector. The vector belongs to the simplex of nonnegative components
summing to 100. A region could be defined using a metric appropriate to
that simplex, a multivariate bootstrap statistic, or a carefully
justified family of contrasts. These methods would require their own
inferential theory and calibration. The existing package does not
advertise such a region. A simpler descriptive analysis can compute the
distribution of the largest contribution and the identity of the
variable attaining it, with a defined tie policy, within common eligible
attempts. The frequency with which a nutrient ranks first would be
another conditional empirical probability, not evidence of a significant
rank difference. It is important not to confuse this with the
Ovalles-Collins selection frequency of chapter 26, which compares an
absolute coefficient with an eigenvalue-dependent threshold rather than
comparing contributions across variables.

To evaluate an axis contribution contrast, use the matched draw loadings
and form $`100(v_{jh}^{*2}-v_{lh}^{*2})`$ for each eligible draw. These
paired differences are signed, bounded between minus and plus 100, and
can be highly asymmetric. Their empirical quantiles describe the
uncertainty of the difference under the same reporting rules. The
procedure should be specified explicitly rather than inferred from the
overlapping marginal intervals of the two variables. For a family of
many possible comparisons, selecting the most extreme contrast after
looking at the data introduces a further selection step. The uncertainty
of that selection is not handled by the current function. A publication
should label the contrast exploration as descriptive unless a suitable
simultaneous or post-selection procedure has been implemented and
evaluated.

\
`g`` ``<-`` ``read_r07``(``"G07"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)``]``,`\
`             scale``=``TRUE``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``49``,seed``=``2504``)``)`\
`ids`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``a``$``draws``,``function``(``x``)`` ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``x``)`` ``&&`` `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(``x``$``axis``$``eligible``[``1``]``)``,`[`logical`](https://rdrr.io/r/base/logical.html)`(``1``)``)``)`\
`if``(`[`length`](https://rdrr.io/r/base/length.html)`(``ids``)``>``1``)`` ``{`\
`  ``delta`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(``a``$``draws``[``ids``]``,``function``(``x``)`\
`    ``100``*``(``x``$``loadings``[``"N_g_kg"``,``1``]``^``2``-``x``$``loadings``[``"K_g_kg"``,``1``]``^``2``)``,`[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``delta``,`[`c`](https://rdrr.io/r/base/c.html)`(``.025``,``.5``,``.975``)``,type``=``7``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``n_eligible``=`[`length`](https://rdrr.io/r/base/length.html)`(``ids``)``,n_attempted``=`[`length`](https://rdrr.io/r/base/length.html)`(``a``$``draws``)``)``)`\
`}`

This is an elementary descriptive calculation, not a validated
inferential contrast supplied by pcaLab. The deliberately short run is
for checking code and denominators. For scientific reporting, retain the
actual paired values and the eligibility ledger, specify the nominal
percentile level, and provide the reporting sufficiency policy. A future
extension should evaluate coverage of paired differences as well as the
individual percentages, because performance for a single variable’s
contribution cannot be generalized to arbitrary paired comparisons.

#### Stress-testing the interval procedure rather than merely its output

For a methodological paper, a useful validation sequence begins with a
deterministic fixture, then an empirical resampling experiment and
finally repeated population simulations. A deterministic fixture
verifies formulas and identities without uncertainty about the intended
value. Constructing a matrix with known eigenvectors and eigenvalues
allows the analyst to check contribution, correlation and captured
variance calculations against exact arithmetic. Changing the signs of
the eigenvectors while changing score signs consistently should leave
squared metrics unchanged. Permuting the retained columns with the
corresponding eigenvalues should change axis labels but not the retained
covariance. Rotating the basis and using the complete rotated covariance
should preserve the captured variance. These are tests of algebraic
consistency, not of confidence interval performance.

The second stage uses a single fixed dataset and explicit bootstrap
index maps. Compare the aligned contributions, thresholds and intervals
computed in a separate implementation with the values obtained in R.
Merely choosing the same numerical seed in Python and R does not ensure
the same maps; for an exact comparison the actual sampled indices and
grouping identifiers need to be shared. It may also be necessary to
define numerical tolerances for matching when the optimal assignment is
not unique. Such a case should not be resolved by comparing columns in
arbitrary solver order. Compare sign-invariant quantities and invariant
subspace quantities where they are defined, and separately examine the
assignment criterion and eligibility. For the percentile endpoints,
type-7 interpolation must be specified in both implementations. A
mismatch caused by different quantile conventions is not necessarily an
eigendecomposition error.

The third stage is the repeated sampling experiment described earlier.
Choose the population parameter from the covariance matrix implied by
the data-generating model, not from the first simulated sample. For
correlation PCA of a model with unequal marginal variances, construct
the population correlation matrix before taking its eigenvectors. For a
fixed-effects experiment with random block effects, state whether the
parameter refers to the distribution of individual plots or to treatment
profiles standardized over a fixed set of treatments. These two
population matrices differ. A simulation that repeatedly generates plots
and compares the interval for a treatment-profile contribution to the
population individual-plot contribution would evaluate the wrong target.
It could report poor coverage even when the computation perfectly
follows its documented estimator.

A results table for the simulation should contain the number of
independent datasets generated, the number that allow a reference fit,
the number for which the target exists, the number that emit intervals,
and the number of emitted intervals covering the target. Where a target
is intrinsically undefined, such as an individual population eigenaxis
in an exact multiplicity, the corresponding scenario should instead
evaluate a defined invariant target. It is also important to report
interval widths, because coverage achieved by very wide intervals may
offer little scientific utility. Compare widths only among intervals for
the same target and unit of measurement, and state their conditioning.
Evaluate how many eligible draws each dataset contributes to the
conditional distribution. An apparent improvement in coverage can arise
through changing which datasets are eligible, rather than through
improving interval accuracy. No such additional population simulation is
executed in this chapter; the plan describes a distinct future
validation task.

The exact mathematical checks, empirical fixed-matrix reference, and
population coverage results should remain separate in the final package
paper. This distinction prevents a strong deterministic test from being
misrepresented as proof of statistical calibration, and it also prevents
a small simulation pilot from substituting for a test of the actual R
implementation. Each layer answers a separate question and supports a
different class of claim.

### Exercises with worked solutions

**Exercise 1.** A three-variable covariance PCA has a first eigenvalue
of 4, with first-axis coefficients $`(1/\sqrt{2},1/\sqrt{2},0)`$ and a
second eigenvalue of 1, with second-axis coefficients $`(0,0,1)`$. Find
the contribution of variable three to PC2, its subspace contribution and
its mean-axis contribution.

**Solution.** Its PC2 contribution is 100 percent because the squared
coefficient is one. Its captured variance is one, and total retained
variance is five, giving a subspace contribution of 20 percent. The mean
of the two axis contributions is 50 percent. These answers differ
because the subspace contribution weights by eigenvalues and the
mean-axis contribution gives equal weight to retained axes. A
communality cannot be calculated without knowing the variable variance,
although in this particular orthonormal basis the third variable has no
remaining-axis coefficient and its variance is one.

**Exercise 2.** Five eligible values are 10, 12, 14, 20 and 24.
Calculate the type-7 95 percent percentile endpoints, then explain what
a default count requirement of 100 would do.

**Solution.** The lower rank is 1.1, yielding 10.2, and the upper rank
is 4.9, yielding 23.6. The mean is 16. With the default absolute count
requirement the endpoints are withheld. Finite descriptive summaries may
remain available, but one should report the count of five and not claim
a reliable confidence interval.

**Exercise 3.** A simulation emits intervals in 900 out of 1,000
datasets; 855 contain the known target. Calculate the emission rate,
conditional coverage and joint probability of emission and coverage.

**Solution.** The emission rate is 90 percent; conditional coverage is
855/900 or 95 percent; the joint probability estimate is 855/1,000 or
85.5 percent. The conditional number alone conceals the 100 datasets
with no reported interval. Both rates are properties of the complete
simulation procedure under its specified model, not general guarantees
for other designs.

**Exercise 4.** A reference has nearly tied first two eigenvalues but a
clear gap after the second. All 499 bootstrap draws are valid and
aligned, but no individual axis is eligible. May one replace the missing
contribution limits by zero and interpret the leading-plane communality
as a contribution to PC1?

**Solution.** No. A missing limit denotes an unreported target under the
eligibility rule. Zero would be a particular observed contribution value
with a different meaning. A leading-plane communality refers to the
fraction of one variable’s variance captured by the joint spectral
prefix, not the share of a single axis. Report the plane metrics and its
stability diagnostics, and explain why individual-axis interpretation is
withheld.

**Exercise 5.** Two nutrients have overlapping marginal contribution
intervals. Their paired differences across eligible draws are mostly
positive. Is a formal significance claim justified by either observation
alone?

**Solution.** No. The overlap of marginal intervals does not test a
paired difference, and the conditional distribution of the paired
differences is descriptive unless a calibrated inferential procedure has
been established. The analysis should report paired differences using
the common set of eligible attempts, the chosen percentile method and
all denominators. Formal claims about multiple ranks or contrasts
require additional validation.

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

Fisher, A., Caffo, B., Schwartz, B., & Zipunnikov, V. (2016). Fast,
exact bootstrap principal component analysis for p \> 1 million.
*Journal of the American Statistical Association*, 111(514), 846–860.
[DOI](https://doi.org/10.1080/01621459.2015.1062383). See also the
[published correction](https://doi.org/10.1080/01621459.2016.1270064).
