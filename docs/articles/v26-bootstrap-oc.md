# Bootstrap Ovalles-Collins frequencies and margins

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

![Bootstrap Ovalles–Collins frequencies: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_26.svg)

Bootstrap Ovalles–Collins frequencies: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A variable that passes the observed threshold can fail in many
resamples. Recompute the draw-specific eigenvalue and coefficient, then
calculate the strict selection indicator for each eligible draw. A
frequency of 0.8 describes the proportion of eligible draws that pass;
it is not a p value or a posterior probability that the variable is
truly important.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on bootstrap ovalles-collins frequencies and
margins; the integrated workflow is in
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

### A small verification: Common denominator

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`L`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``.72``,``.53``,``NA``,``.65``,``.48``)`\
[`sapply`](https://rdrr.io/r/base/lapply.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``.5``,``.6``,``.7``)``,``function``(``c``)`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``L``[`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``L``)``]``>``c``)``)`

### Applied agronomy exercise

Inspect the observed decision and the selection frequency at 0.50 and
0.70. Check that frequencies are nonincreasing on the common eligible
set. Compare any-axis and all-axis frequencies using the same jointly
eligible attempts, not products of marginal probabilities. Review the
margin distribution near zero.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

A Monte Carlo standard error measures numerical precision of the
frequency, not population uncertainty. Report the minimum eligible count
and fraction; a low count makes frequencies unreliable even when a
numerical value is present. Intervals of thresholds and margins are not
simultaneous confidence regions.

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

#### `pca_boot_oc()`

Recalculate the strict Ovalles-Collins selection rule for each eligible
bootstrap eigenaxis.

\
[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``aligned``, components ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``aligned``$``raw``$``plan``$``fit``$``ncomp``)``,`\
`  step ``=`` ``0.01``, cutoffs ``=`` ``NULL``, conf ``=`` ``0.95``, min_valid ``=`` ``100L``,`\
`  min_fraction ``=`` ``0.8``, tolerance ``=`` ``1e-8``)`

- **aligned:** Output of pca_boot_align for classical correlation PCA.

- **components:** Strictly increasing positive retained indices.

- **step:** Grid increment (default 0.01).

- **cutoffs:** Optional strictly increasing custom grid; endpoints
  added.

- **conf:** Nominal percentile interval level for thresholds and
  margins.

- **min_valid:** Minimum eligible draws for reporting intervals, at
  least two.

- **min_fraction:** Minimum eligible fraction of attempted draws.

- **tolerance:** Geometry tolerance for unit sample variance.

**Returns:** A list with axis-level observed decisions, selection
frequencies, threshold and margin intervals; variable-level any/all
frequencies on common eligible attempts; grid, ledger and settings.

The original 0.50 cutoff and extensions up to 0.70 use the draw-specific
absolute eigenvector and eigenvalue. Non-correlation draws are excluded
and counted separately. Any/all-axis frequencies use complete common
eligibility, rather than combining marginal frequencies. Frequencies and
Monte Carlo standard errors are conditional descriptive estimates, not
tests or sampling-confidence measures for selection probabilities.
Limits are pointwise conditional percentile summaries, with nominal
coverage not calibrated. Insufficient draws suppress limits, not
descriptive frequencies; see the sufficiency flag.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``10``,seed``=``1``)``)`\
[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a``,min_valid``=``2``,min_fraction``=``0``)``$``axis`\
[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a``,components``=``1``,cutoffs``=`[`c`](https://rdrr.io/r/base/c.html)`(``.55``,``.65``)``,min_valid``=``2``,min_fraction``=``0``)``$``variable`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``,metadata``=`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``,trt``=``iris``$``Species``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``,level``=``"means"``,ncomp``=``1``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"stratified"``,``TRUE``)``,``10``,seed``=``3``)``)`\
[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a``,step``=``.05``,min_valid``=``2``,min_fraction``=``0``)``$``axis`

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

### From an observed screening decision to its empirical stability

The Ovalles–Collins rule is a variable-screening convention based on the
eigenvector coefficients and eigenvalues of a principal component
analysis. Its original cutoff is 0.50; the pcaLab extension permits
examination of cutoffs between 0.50 and 0.70. The original criterion is
described in Ovalles and Collins (1988), in the context of principal
component analysis of Northwest Florida soils. Chapter 21 discusses the
historical rule, its algebraic interpretation, and the distinction
between the published criterion and the adjustable implementation. This
chapter considers a separate question: how much does the screening
decision vary when the original data are resampled and the complete
classical correlation PCA is fitted again?

A variable can cross a cutoff because its eigenvector coefficient
changes, because the eigenvalue changes, or because both change
together. It is not enough to take an interval for the coefficient and
compare it with the observed cutoff calculated from the original
eigenvalue. The threshold must be recalculated for each draw, using the
coefficient and eigenvalue from the same matched axis. In addition, the
underlying sampling units, the metric, the selected number of components
and the component-identification policy determine which comparisons are
meaningful. The method developed in this package therefore operates on
design-aware resampling followed by alignment, rather than by treating
the observed loading matrix as a collection of independent coefficients.

The output is intentionally descriptive. A selection frequency of 0.90
is not a probability that a nutrient is truly important. It describes
the fraction of eligible empirical bootstrap draws in which a specified
screening condition is satisfied. It does not condition on a prior
distribution and is not a Bayesian posterior probability. Nor does it
test a null hypothesis of no agronomic effect. The PCA has no dependent
variable unless a separate supervised model is specified; screening by
loadings does not establish the relationship between a treatment
intervention and yield. An analyst may use the information to prioritize
variables for further investigation, subject to measurement quality,
redundancy, physiological relevance and an independent validation
design. The frequency itself is not a justification for eliminating a
measurement from a trial protocol.

For an agronomic application, state whether the PCA describes individual
plots, treatment means, weighted means or model-adjusted profiles. A
variable may dominate the heterogeneity between individual plots yet
contribute little to variation among treatment means. The corresponding
bootstrap selection frequencies answer different questions. Comparing
them is informative only if the analysis levels are labeled and the
resampling law is appropriate to each. A higher frequency at one level
does not establish that the variable is biologically more relevant at
that level. The variance structure, number of profiles, scale estimates
and component identification can all change when the analysis level
changes.

#### Reconstructing the exact threshold

Let the centered and standardized data matrix be $`Z`$, with each
processed variable having sample variance one. Its correlation matrix is
$`R=Z^\top Z/(n-1)`$, and its orthonormal eigenvectors and positive
eigenvalues satisfy $`Rv_h=\lambda_hv_h`$. The score vector is $`Zv_h`$.
For variable $`j`$ and component $`h`$, the absolute correlation with
the score is

``` math
L_{jh}=\sqrt{\lambda_h}|v_{jh}|.
```

For a cutoff $`c`$, the strict Ovalles–Collins condition implemented
here is

``` math
|v_{jh}|>\frac{c}{\sqrt{\lambda_h}}.
```

For positive eigenvalues and standardized classical geometry this is
mathematically equivalent to $`L_{jh}>c`$. The quantity on the right of
the first inequality is the draw-specific eigenvector threshold. The
absolute correlation margin is $`L_{jh}-c`$. A positive margin
corresponds to selection, a negative margin to nonselection, and an
exact zero to nonselection under the strict rule. Do not round either
coefficient or threshold before applying the comparison. The
implementation performs the comparison using the original eigenvector
magnitude and threshold, so tiny floating-point differences at an exact
theoretical boundary may require attention when constructing tests. A
numerical tolerance checks the unit-variance geometry; it is not a
replacement for the strict screening inequality.

The same comparison can be expressed using the contribution percentage
$`C_{jh}=100v_{jh}^2`$, because both sides of the absolute-coefficient
inequality are nonnegative:

``` math
C_{jh}>\frac{100c^2}{\lambda_h}.
```

At cutoff 0.50 the right-hand side is $`25/\lambda_h`$ percent. At 0.70
it is $`49/\lambda_h`$ percent. A larger eigenvalue produces a smaller
coefficient threshold and a smaller contribution threshold. That fact
does not make all large-eigenvalue components scientifically
interpretable. It only explains the geometry of this specific rule.
Variables that satisfy it can still be highly redundant, and a variable
with an important response to treatment may have a small loading if the
major covariance pattern reflects something else.

Suppose a matched draw has eigenvalue 2.25 and a coefficient magnitude
0.42. The absolute correlation is 0.63. At cutoff 0.50 the eigenvector
threshold is one third; the variable passes. At 0.60 the threshold is
0.40, and the variable still passes. At 0.70 the threshold is
approximately 0.4667, and the variable fails. The coefficient magnitude
has not changed across these three comparisons; the decision changes
because the screening convention changes. If another draw has eigenvalue
1.44 with the same coefficient magnitude, the absolute correlation is
0.504, and only the original 0.50 cutoff is passed among those three
choices. This example shows why reusing the observed eigenvalue for all
draw decisions is mathematically wrong.

An elementary bound helps diagnose unexpected results. A classical
unit-variance variable cannot have an absolute correlation greater than
one. Also, a unit-norm eigenvector coefficient cannot exceed one in
magnitude. If $`\lambda_h\le c^2`$, the eigenvector threshold is at
least one, so no variable can satisfy the strict condition on that axis.
More generally, if $`s`$ variables pass, then each selected squared
coefficient exceeds $`c^2/\lambda_h`$. Their sum is at most one. Hence

``` math
s\,c^2/\lambda_h<1,
```

whenever at least one variable passes. The possible number of selected
variables is constrained by the eigenvalue. This is an algebraic bound,
not a prediction of how many soil or nutrient variables should be
retained. It illustrates that selection counts depend on the spectral
distribution as well as the chosen cutoff.

#### Geometry and variable metadata are prerequisites

The equivalence to an absolute correlation cutoff holds in the stated
correlation geometry. For classical covariance PCA the correlation with
a score divides the covariance loading by the processed variable
standard deviation. Applying the original standardized coefficient
threshold to that geometry without modification would not implement the
same correlation screen. The current function rejects incompatible
reference geometry and checks each aligned draw for processed standard
deviations sufficiently close to one. An otherwise aligned draw can fail
that requirement, in which case it is not included in the
Ovalles–Collins summaries. Record such exclusions rather than pretending
they represent a failure of every variable to pass.

The analyst should not pass a set of sparse coefficients, nonlinear
embedding coordinates or arbitrary rotated vectors to the rule as though
they were classical correlation-PCA eigenvectors. Sparse loadings may
not be orthonormal; kernel PCA operates in a feature space; rotated
coordinates can have a non-diagonal score covariance. The coefficient
and eigenvalue identities may then be invalid or refer to a different
object. The current implementation is deliberately restricted to a
compatible classical geometry. This limitation protects the mathematical
interpretation, and any extension to a different estimator would need a
clearly defined alternative criterion.

In the presence of a variable that becomes constant during resampling,
the standardized geometry can fail before alignment. The rule does not
assign a default loading of zero to that variable. The attempted fit is
recorded as invalid under the relevant contract. In an experimental PCA
of treatment profiles, loss of a treatment cell or failure of the
adjusted-mean model can make the profile matrix unestimable. Those are
again failures of the resampling pipeline rather than observed
nonselection decisions. A stable frequency among a small subset of
successful draws can coexist with an unreliable empirical sampling
process. Review the count of all attempts before interpreting the
threshold curve.

### The conditional bootstrap frequency

Let $`B`$ be the number of requested attempts. Let $`E_{bh}`$ indicate
that the draw is aligned, has the required correlation geometry, and
that its matched axis $`h`$ is individually eligible under the local
eigengap and similarity policy. For a variable $`j`$ define a selection
indicator only for those eligible draws:

``` math
I_{bjh}(c)=\mathbf{1}\left\{|v_{bjh}^*|>\frac{c}{\sqrt{\lambda_{bh}^*}}\right\}.
```

The reported frequency is

``` math
\widehat f_{jh}(c)=\frac{\sum_{b:E_{bh}=1}I_{bjh}(c)}{m_h},\qquad m_h=\sum_b E_{bh},
```

provided the denominator is positive. The count of selected draws is the
numerator. The count of eligible draws is not necessarily the same
across axes. It is shared across variables and cutoffs for the same axis
because the eligibility definition is based on the fitted geometry and
matching, not on a particular variable’s passing the cutoff. This
property permits a direct monotone sensitivity comparison across cutoff
values. It does not permit mixing frequencies obtained from different
axes as though they were based on the same attempt set.

The number of requested attempts, valid refits, aligned draws,
correlation-eligible aligned draws and individually eligible draws
should all be available to the reader. A failed draw is not a zero.
Consider two hypothetical runs of 200 attempts. In the first, all 200
are eligible and 160 pass. In the second, 80 are eligible and 64 pass.
Both conditional frequencies are 0.80. Their eligible fractions are very
different, one and 0.40. The fraction of all attempts that were both
eligible and selected is 0.80 in the first run and 0.32 in the second.
This latter quantity can be calculated for diagnostic purposes as the
product of conditional frequency and eligibility fraction. It must not
be relabeled as the unconditional selection probability, because
selection has not been defined for the remaining draws. The distinction
is important when comparing analysis levels with substantially different
profile ranks.

If no draw qualifies for an axis, the frequency is undefined. Replacing
it by zero incorrectly states that all draws were interpretable and none
passed. If one draw qualifies, a frequency of either zero or one is
arithmetically possible but provides very little information about
stability. The software reports the `sufficient` flag using both the
count and the fraction requirements. It retains a descriptive frequency
when the denominator is positive even if the threshold or margin
percentile limits are suppressed. These separate behaviors are
deliberate. It would be misleading to infer that a nonmissing numerical
frequency automatically meets the requirements for a final report.

#### Monte Carlo precision is not sampling confidence

Under independent simulation attempts from a fixed empirical resampling
law and conditional on the eligible count, the selected count can be
treated as a binomial count for assessing the numerical precision of the
conditional frequency. The plug-in standard error is

``` math
\widehat{\mathrm{SE}}_{MC}=\sqrt{\widehat f(1-\widehat f)/m_h}.
```

The output calls this the Monte Carlo standard error. The maximum
plug-in standard error occurs near a frequency of one half and equals
$`1/(2\sqrt{m_h})`$. At 100 eligible draws this worst-case value is
0.05, while at 400 it is 0.025 and at 2,500 it is 0.01. This provides a
useful planning guide for the precision of the numerical frequency under
a fixed empirical law. It does not account for the uncertainty caused by
observing only a limited number of original experimental units. Nor does
it establish that the bootstrap conditional probability is an unbiased
estimator of a population selection probability.

If the reported frequency is exactly zero or one, the plug-in formula is
zero. This does not imply certainty. Finite simulation series can
contain no occurrences of a rare event or no occurrences of its
complement. Report the numerator and denominator, particularly at the
endpoints. A study requiring a separate assessment of Monte Carlo
uncertainty near an endpoint can use an interval for the binomial
simulation probability, with an appropriate method and clearly stated
conditional interpretation. That is not the same as an inferential
confidence interval for the scientific importance of the variable. The
current module does not provide that extra binomial interval or a
calibrated sampling interval for a selection probability. It supplies
the descriptive count, frequency and plug-in precision measure.

Another distinction concerns the bootstrap percentile summaries of the
threshold and margin. For each eligible attempt, the program calculates
the draw threshold $`c/\sqrt{\lambda_{bh}^*}`$ and the absolute
correlation margin $`\sqrt{\lambda_{bh}^*}|v_{bjh}^*|-c`$. Their lower
and upper limits are pointwise type-7 conditional empirical quantiles,
subject to the reporting requirements. The threshold quantiles refer to
a component and cutoff and can therefore repeat across the rows for
different variables. The margin quantiles differ by variable. The
indicator is a discontinuous function of the margin, so a small movement
around zero may change the decision even when the continuous metric
varies little. The empirical margin distribution gives additional
information about proximity to the screening boundary. Neither the
percentile limits nor the frequency constitute a simultaneous confidence
band across all tested cutoffs.

### Case A. A nutrient whose status changes with the cutoff

The G07 dataset of 72 synthetic plant nutrition observations is the same
correlation-PCA example used in chapter 25. Five nutrient columns are
active and yield is supplementary. The independent reference script
draws 499 samples of the 72 records with replacement, recalculates
sample means and standard deviations, refits PCA, matches the first two
eigenvectors, and checks their local gaps and similarities. It computes
the strict Ovalles–Collins rule for a grid of 21 cutoffs at increments
of 0.01, starting at 0.50 and ending at 0.70. The data are synthetic,
and the row-IID law is an illustrative assumption for this dataset. The
numerical reference was generated in Python, not by executing the R
package.

Phosphorus is a useful example of a variable with a highly represented
leading plane whose individual-axis screening decision is sensitive to
the cutoff. All 499 attempts have eligible PC1 and 498 have eligible
PC2. The two-axis common set contains 498 attempts. At the original
cutoff, phosphorus passes PC1 in 447 of 499 and PC2 in 495 of 498. At
0.70 the counts fall to 133 and 339. Yet the variable passes at least
one of the two axes in 472 of the 498 common attempts even at 0.70. The
difference between individual-axis selection and any-axis selection
changes the scientific interpretation: phosphorus is often well
represented by the retained plane, but its assignment to a particular
direction is less stable under the more restrictive rule. It would be
wrong to conclude from the reduced PC1 frequency alone that phosphorus
should be removed from the study.

| Rule for P | Eligible | Selected at 0.50 | Frequency | Selected at 0.70 | Frequency |
|------------|---------:|-----------------:|----------:|-----------------:|----------:|
| PC1        |      499 |              447 |    0.8958 |              133 |    0.2665 |
| PC2        |      498 |              495 |    0.9940 |              339 |    0.6807 |
| Any axis   |      498 |              498 |    1.0000 |              472 |    0.9478 |
| All axes   |      498 |              444 |    0.8916 |                0 |    0.0000 |

![Sensitivity curves for phosphorus in the G07 reference. The four
curves have their explicitly stated eligibility
denominators.](figuresR07/v26_01.svg)

Sensitivity curves for phosphorus in the G07 reference. The four curves
have their explicitly stated eligibility denominators.

The nonincreasing form of each curve follows from the strict comparison,
not from a particular statistical distribution. Holding the draw
geometry and eligibility set fixed, a variable that fails at 0.50 cannot
pass at 0.70. A variable that passes at 0.70 must also pass at 0.50. The
same property holds for the logical any and all rules on their common
set. The independent script verifies monotonicity for every variable,
axis or joint rule in the three reference datasets. If a local run
produces a nonmonotone curve with the same eligibility set and no
rounding issues, it is a candidate implementation defect or a
data-assembly error. If the analyst separately reruns the bootstrap at
each cutoff, monotonicity can fail due to changing simulated samples;
that is a different comparison. Use one raw bootstrap object and a
single grid of cutoffs to isolate the intended sensitivity.

![Distribution of phosphorus’s absolute correlation margins at cutoff
0.60 for the individually eligible axes.](figuresR07/v26_02.svg)

Distribution of phosphorus’s absolute correlation margins at cutoff 0.60
for the individually eligible axes.

The margin distribution communicates how close the decision is to the
cutoff. A frequency near one half can be associated with a narrow
distribution centered close to zero, or a broad distribution with many
values on both sides. Both produce a similar proportion passing, but
they describe different levels of variability in the underlying
correlation metric. Conversely, a frequency close to one at a low cutoff
can conceal values that are only slightly above that cutoff. Report the
continuous margins, not only whether they pass. A variable with a large
positive margin across most eligible draws may warrant a different
descriptive interpretation than a variable with the same frequency but
margins concentrated near zero. This is still a geometric description,
not an assessment of nutrient sufficiency or agronomic response to
fertilizer.

![Draw-specific eigenvector thresholds at cutoff 0.60 as functions of
the matched eigenvalues.](figuresR07/v26_03.svg)

Draw-specific eigenvector thresholds at cutoff 0.60 as functions of the
matched eigenvalues.

The threshold and coefficient are statistically dependent because both
arise from the same fitted covariance matrix. A larger eigenvalue
produces a smaller eigenvector threshold. It is not valid to combine a
lower confidence limit for the eigenvalue from one draw with an upper
confidence limit for a coefficient from another and then treat the
result as an observed screening decision. Likewise, a percentile
interval for the contribution percentage cannot be compared with a fixed
threshold derived from the observed eigenvalue to recover the exact
selection frequency. Compute the decision within each eligible draw
first; summarize the resulting indicators and margins afterwards. This
order preserves the joint variation of the spectral quantities.

\
`g`` ``<-`` ``read_r07``(``"G07"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``[``cols``]``,scale``=``TRUE``,ncomp``=``2``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``49``,seed``=``2601``)``)`\
`oc`` ``<-`` `[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a``,cutoffs``=`[`c`](https://rdrr.io/r/base/c.html)`(``.50``,``.60``,``.70``)``,min_valid``=``2``,min_fraction``=``0``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`subset`](https://rdrr.io/r/base/subset.html)`(``oc``$``axis``,``variable``==``"P_g_kg"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`subset`](https://rdrr.io/r/base/subset.html)`(``oc``$``variable``,``variable``==``"P_g_kg"``)``)`\
`for`` ``(``z`` ``in`` `[`split`](https://rdrr.io/r/base/split.html)`(``oc``$``axis``,`[`interaction`](https://rdrr.io/r/base/interaction.html)`(``oc``$``axis``$``variable``,``oc``$``axis``$``component``)``)``)`` ``{`\
`  ``z`` ``<-`` ``z``[`[`order`](https://rdrr.io/r/base/order.html)`(``z``$``cutoff``)``,``]`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``z``$``n_eligible``)``)``==``1L``)`\
`  ``if``(`[`all`](https://rdrr.io/r/base/all.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``z``$``selection_frequency``)``)``)`\
`    `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`diff`](https://rdrr.io/r/base/diff.html)`(``z``$``selection_frequency``)``<=``1e-12``)``)`\
`}`

The local code is a short validation recipe. The reduced minimum count
is intended to expose output fields in a 49-attempt run. It is not a
recommended inferential setting. For a scientific analysis specify an
adequate attempt count and use a reporting policy justified before
examining the curves. The R and Python random number generators need not
produce identical bootstrap indices for the same integer seed. Compare
mathematical identities and the qualitative implications of the
procedure unless a common attempt map is explicitly supplied to both
implementations.

### Case B. Joint decisions, common support and the all-axis bound

For multiple selected components, the `any` rule is true if at least one
selected axis passes the cutoff, and the `all` rule is true only if
every selected axis passes. These statements must be evaluated in the
same attempt with the entire selected axis set eligible. Let
$`E_{b,\mathcal H}=\prod_{h\in\mathcal H}E_{bh}`$. On this common set,
the any indicator is the logical union of the axis indicators, and the
all indicator is their intersection. The denominator is the number of
attempts with common eligibility. If the requested set comprises only
one axis, the any and all rules coincide with that axis’s result. With
more than one axis, the rules capture different scientific questions.

For two axes in the common set, let the counts of the four mutually
exclusive patterns be neither, first only, second only, and both. They
sum to the common eligible count. The any count is the sum of the three
patterns with at least one pass. The all count is the both pattern. The
marginal counts in the common set are obtained by adding both to the
corresponding first-only or second-only count. Their sum minus the all
count equals the any count. This inclusion-exclusion identity is a
useful local test. The identity does not hold if one adds the marginal
frequencies displayed in the individual-axis table without restricting
to the common set, because their denominators and eligible subsets can
differ. Nor does multiplying the individual marginal frequencies usually
recover the all probability: the indicators depend on the same fitted
covariance matrix, and there is no independence assumption.

![Joint selection patterns for phosphorus at cutoff 0.60, evaluated only
on the 498 jointly eligible attempts.](figuresR07/v26_04.svg)

Joint selection patterns for phosphorus at cutoff 0.60, evaluated only
on the 498 jointly eligible attempts.

For G07 phosphorus at cutoff 0.70 the common any count is 472 and the
common all count is zero. The latter result does not imply that the two
axes were ineligible: 498 jointly eligible attempts exist. It says that
none of those attempts satisfies both strict comparisons. In this
geometry, the two squared correlation loadings of a single variable must
sum to its leading-plane communality, which is at most one. If both
loadings exceed 0.70 in absolute value, their squared sum must exceed
0.98. This is possible only in a narrow range of high communalities. If
the cutoff exceeded $`1/\sqrt{2}`$, both could never pass in two
orthogonal directions under a classical standardized PCA. More
generally, passing all of $`k`$ components requires the communality for
the selected component set to exceed $`kc^2`$. For three components at
cutoff 0.70, the lower bound would exceed one; the all rule is then
impossible. These geometric constraints explain why an all-axis rule can
be excessively restrictive for a broad multidimensional representation,
independently of sampling stability.

The any rule has different limitations. With a larger selected set, a
variable has more opportunities to pass. However, when comparing
empirical any-axis frequencies across nested component sets, the jointly
eligible denominator can change. In a single fully eligible draw, adding
an axis cannot turn an any decision from true to false. Across
conditional summaries based on different common sets, the numerical
frequency need not increase because the set of draws changes. The same
issue applies to all frequencies. It is important to separate
deterministic logical monotonicity for a fixed set of draws from
comparisons across different eligibility conditions. The cutoff curve
within one requested component set has a fixed denominator; a
dimension-sensitivity curve need not.

Suppose four eligible patterns have counts 10, 20, 40 and 30, in the
order neither, first only, second only, both. The common denominator is
100. The first-axis common frequency is 0.50, the second-axis common
frequency 0.70, the any frequency 0.90 and the all frequency 0.30.
Multiplying the two marginals would give 0.35, an incorrect all
frequency. If an additional 20 attempts are eligible only for the first
axis and all pass there, the first-axis marginal frequency among its 120
eligible attempts becomes 70/120. It is no longer the common-set value
0.50. The joint probabilities remain as originally calculated because
the extra attempts do not qualify for joint interpretation. This
hypothetical example clarifies why the software returns separate
axis-level and variable-level tables.

\
`# Hand calculation on a common eligible set, independent of any package fit.`\
`patterns`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``0``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``)``)`\
`sel`` ``<-`` ``patterns``[`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``4``,`[`c`](https://rdrr.io/r/base/c.html)`(``10``,``20``,``40``,``30``)``)``,,drop``=``FALSE``]``>``0`\
`marg`` ``<-`` `[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``sel``)`\
`fany`` ``<-`` `[`mean`](https://rdrr.io/r/base/mean.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``sel``)``>``0``)`\
`fall`` ``<-`` `[`mean`](https://rdrr.io/r/base/mean.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``sel``)``==`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``sel``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``marg``)``-``fall``-``fany``)``<``1e-12``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``marg``,``fany``,``fall``)``)`

This exercise is a calculation about binary decisions within a common
set. It does not calibrate confidence limits or establish independence
of field measurements. In a report using the package, include the
requested component indices, the count of jointly eligible attempts, the
any/all rule and the cutoff. A statement such as “the nutrient was
selected with frequency 0.95” is incomplete if the reader does not know
whether it refers to one axis or a union of several axes. It is
especially incomplete when component eligibility varies substantially
across the axes.

### Case C. Spectral ambiguity, experimental levels and the absence of a frequency

The separated and near-tied constructed spectra from chapter 24 provide
a negative control for the reporting policy. The first two local gaps of
the near-tied reference fail the default 0.05 gate. All 499 raw draws
remain algebraically valid, but neither of the individually matched axes
is eligible. Hence there is no positive denominator for their selection
frequencies, and no common eligible set for an any or all frequency on
those two axes. The leading plane itself has a separated boundary and is
eligible in all 499 draws. It is tempting to use the rotated
leading-plane coordinates to create two more stable-looking axes and
apply the original selection rule to them. That would change the target
and invalidate the eigenvalue comparison if the rotated scores are
correlated. A stable plane can instead be characterized by communalities
or subspace contributions, as in chapter 25. Those measures are not
Ovalles–Collins selection frequencies, and should be reported with their
own definitions.

![Eligible counts by axis and common set in the separated, near-tied and
G07 reference experiments. No eligible draw means an undefined
frequency, not zero selection.](figuresR07/v26_05.svg)

Eligible counts by axis and common set in the separated, near-tied and
G07 reference experiments. No eligible draw means an undefined
frequency, not zero selection.

This distinction matters for experiments with few treatment means. Even
when there are many original plot observations, the treatment-profile
matrix can have low rank or nearly tied roots. Five centered treatment
profiles have rank at most four. Their bootstrap fit may become even
less stable if treatment effects are weak relative to plot heterogeneity
or if a draw loses the information needed to estimate a profile. An
individual-observation PCA can be more stable simply because it concerns
a different covariance structure with a different number of active rows.
The analyst should not rank analysis levels by the raw number of passing
variables or by the conditional selection frequency without examining
these differences in targets and eligibility.

A well-designed sensitivity study of experimental levels can use the
same original data and plan the comparison in advance. For the G02
complete block design, compare an individual-level PCA with a PCA of
treatment means, both using the same four response variables and a
justified retained dimension. If blocks represent independent
exchangeable sampling entities for the intended inference, use the block
case bootstrap in both cases. Re-estimate the means and processing
within each resample. Store the original sampling maps so that any
cross-level paired descriptive comparison can be restricted to
corresponding attempts; merely sharing a seed is not a substitute for
checking the maps. Separate the two eligibility ledgers because matching
to the individual-level reference is not the same problem as matching to
the mean-level reference. If the aim is to compare selection frequencies
between levels, define whether the comparison uses their separate
conditional populations or a common eligible attempt set. The existing
function reports each analysis separately, not a calibrated test of a
difference between them.

\
`g`` ``<-`` ``read_r07``(``"G02"``)`\
`x`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)``]``,`\
`              observation_id``=``g``$``observation_id``, metadata``=``g``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]``)`\
`d`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``x``,``"trt"``,block``=``"block"``,design``=``"RCBD"``)`\
`for`` ``(``lev`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``"individual"``,``"means"``)``)`` ``{`\
`  ``f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``x``,``d``,level``=``lev``,scale``=``TRUE``,ncomp``=``2``)`\
`  ``b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"block"``,confirm``=``TRUE``)``,``49``,seed``=``2602``)`\
`  ``a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``)`\
`  `[`cat`](https://rdrr.io/r/base/cat.html)`(``"Level:"``,``lev``,``"\n"``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``axis_summary``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`subset`](https://rdrr.io/r/base/subset.html)`(`[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a``,cutoffs``=`[`c`](https://rdrr.io/r/base/c.html)`(``.50``,``.60``,``.70``)``,min_valid``=``2``,`\
`                         min_fraction``=``0``)``$``axis``,``cutoff``==``.50``)``)`\
`}`

A small run may produce a sparse or empty conditional set at one level.
That is a scientifically informative possibility, not a reason to
silently relax the eligibility threshold until both levels produce
frequencies. Examine whether a joint plane representation is an
appropriate alternative, and record the intended component set before
calculating any or all frequencies. If the study compares adjusted
profiles instead of simple means, keep the model formula, marginal
weights and covariate reference values fixed and refit the model within
each resample. Missing treatment cells and model warnings must be
counted according to the plan. The bootstrap cannot rescue an estimand
that is not identified by the actual design.

#### Interpretation of the cutoff grid in a research manuscript

A sensitivity curve is not a receiver operating characteristic curve. It
does not require known true and false labels, and it does not measure
specificity or sensitivity for detecting biologically important
variables. The horizontal coordinate is the descriptive screening
cutoff, not a decision threshold on a calibrated probability of class
membership. A monotone decline in the frequency is expected by
construction. The curve is useful because it reveals whether a
conclusion depends on a narrow region of the screening convention. The
original 0.50 cutoff should be clearly identified; other values are an
extension and should not be attributed to the original authors. Choosing
0.70 because it removes a desired number of variables is a post hoc
decision; if it is explored, report it as such.

The grid should be chosen before inspecting the frequency results
whenever it will determine a primary screening conclusion. A fine grid
can be useful for visualization, but it does not provide independent
evidence at each cutoff. Neighboring points use nested sets of passing
draws and are strongly dependent. Showing 21 different curves or cutoffs
does not create 21 independent tests. The confidence limits on the
margin at different cutoffs are also related because each margin is the
same draw-specific absolute correlation minus a constant. When the
eligible set is fixed, the empirical mean margin decreases linearly with
the cutoff and its percentile limits are translated by the same amount.
This is a further useful consistency check. Threshold quantiles change
proportionally with the cutoff, because the threshold is the cutoff
times a positive draw-specific reciprocal square root. The frequency is
a step function of the ordered absolute correlations. A smoother line on
a figure should not be interpreted as a continuous inferential model.

An applied report can combine the observed coefficient, observed
eigenvalue, strict decision, conditional frequency, eligible count,
margin summary and design description. If the variable is retained for a
subsequent predictive model, evaluate that model with an independent
validation procedure. Selection of variables before dividing into
training and validation observations can leak information, as discussed
in chapter 18. Any PCA preprocessing and selection must be learned
inside the appropriate training partition if the goal is unbiased
prediction performance. Likewise, a screening result from a descriptive
trial cannot be extrapolated to a different cultivar, season or soil
population without additional evidence. The cutoff curve complements,
rather than replaces, scientific judgment and validation.

#### Preserving the observed decision when the bootstrap is insufficient

A reference fit can yield an ordinary observed screening decision even
when none of the bootstrap attempts is eligible. The software retains
the observed threshold and margin separately from the conditional
summaries. This is valuable for explaining the difference between an
observed result and evidence of its empirical stability. In a near-tie
reference, the observed coefficients are one particular sample basis.
Their screening flags are valid arithmetic evaluations for that basis,
but the absence of eligible bootstrap axes warns against a strong
directional interpretation. Do not erase those observed values from the
audit, and do not promote them to stable variable-selection
recommendations. A useful report gives the reference flags together with
a clear indication that the corresponding uncertainty summary is
unavailable. This keeps the reasoning reproducible if a reader later
analyzes a larger set of independently sampled units or chooses a
different scientifically justified subspace target.

When exporting tables, preserve the raw numeric values of frequencies,
cutoffs and margins, including missing values. A formatted percent with
one decimal place should be a display column rather than the input to a
new selection decision. Record the package version and all diagnostic
thresholds alongside the data. In particular, a variable passing at
cutoff 0.50 does not imply that its estimated frequency also exceeds
0.50; those two numbers belong to different scales. A secondary rule
requiring a minimum frequency is an additional analyst-defined
convention, not part of the original Ovalles–Collins comparison. If one
introduces such a rule, it must be stated, checked for sensitivity and
separately validated in the intended scientific setting.

### Exercises with worked solutions

**Exercise 1.** A standardized PCA eigenaxis has eigenvalue 1.44 and
coefficient magnitude 0.50 for a variable. Compute the absolute
correlation and determine whether it passes the strict original cutoff
and cutoff 0.60.

**Solution.** The square root of the eigenvalue is 1.2. The absolute
correlation is 0.60. The original cutoff of 0.50 is passed. The cutoff
of 0.60 is not passed at the exact theoretical equality because the rule
is strict. In computation, examine the unrounded coefficient and
threshold to diagnose roundoff near equality. Do not change the
comparison to greater than or equal simply to make a rounded table
consistent.

**Exercise 2.** Two runs have 300 attempts each. The first has 270
eligible draws and 216 selected. The second has 90 eligible draws and 72
selected. Compute the conditional frequencies and explain the difference
in reporting.

**Solution.** Both frequencies are 0.80. The eligible fractions are 0.90
and 0.30. The first meets the default fraction and count requirements,
while the second meets neither. The second descriptive frequency may
still be displayed with the insufficiency flag, but percentile limits
are suppressed. Its 72 selected draws are not divided by 300 and labeled
an ordinary selection frequency; most draws lack a meaningful axis
decision.

**Exercise 3.** A common set contains 100 draws with 10 neither, 20
first only, 40 second only and 30 both. Find the any and all
frequencies, and explain why the product of the marginals is not valid.

**Solution.** The any frequency is 90/100 and the all frequency is
30/100. The marginals on that same set are 0.50 and 0.70. Their product
is 0.35, not 0.30, because the decision indicators are not independent.
The counts arise from the same fitted multivariate geometry. If
additional draws are eligible for just one axis, use the common set for
these calculations, not the larger marginal denominator.

**Exercise 4.** Can a standardized variable pass the all rule on three
orthogonal eigenaxes at cutoff 0.70?

**Solution.** No. Each squared absolute correlation would have to exceed
0.49. Their sum would then exceed 1.47, whereas a variable’s squared
correlations with orthogonal standardized scores sum to at most one.
This geometric impossibility is distinct from failure due to small
sample size or an ineligible axis. The all-axis rule is not a sensible
universal requirement for retaining a variable.

**Exercise 5.** An analysis reports a frequency of one in 30 eligible
draws, with a plug-in Monte Carlo standard error of zero. Is the
decision certain? What if the reference eigengap fails the eligibility
rule for every draw?

**Solution.** The zero plug-in standard error at an endpoint does not
establish certainty; a rare nonselection event may not appear in a
finite simulation. The eligible count and total attempts must be
reported, and the default minimum count of 100 is not met. If the
reference gap fails for every draw, the denominator is zero and the
frequency is undefined rather than one or zero. The analyst should
consider a scientifically appropriate subspace target and report the
ambiguity explicitly.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see
`v03-dimension-inference-bootstrap-stability` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

The screening rule originates in Ovalles and Collins (1988).

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Ovalles, F. A., & Collins, M. E. (1988). Variability of Northwest
Florida Soils by Principal Component Analysis. *Soil Science Society of
America Journal*, 52, 1430–1435.
[DOI](https://doi.org/10.2136/sssaj1988.03615995005200050042x).
