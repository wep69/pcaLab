# Eigenvectors, correlations and contribution geometry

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

![Eigenvectors, correlations and contributions: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_20.svg)

Eigenvectors, correlations and contributions: scientific teaching
infographic, diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

For centered classical PCA, eigenvectors are unit directions, whereas
correlation loadings measure association between a variable and a score.
They coincide neither in scale nor in interpretation. If the sample
variance of trait j is s_j squared, the correlation loading is
sqrt(lambda_h) times v_jh divided by s_j. The squared eigenvector times
100 is a component contribution; the squared correlation is a
representation measure.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on eigenvectors, correlations and contribution
geometry; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Exact variable geometry (0.4.0.9001)

For centered classical PCA with processed data $`Z`$, sample covariance
$`S=Z^\top Z/(n-1)`$, unit eigenvectors $`v_h`$ and eigenvalues
$`\lambda_h`$, the correlation loading is
$`r_{jh}=\sqrt{\lambda_h}v_{jh}/s_j`$, where $`s_j`$ is the processed
standard deviation. It is not generally equal to the covariance loading
$`\sqrt{\lambda_h}v_{jh}`$ unless $`s_j=1`$. Axis contribution is
$`100v_{jh}^2`$; quality of representation is $`r_{jh}^2`$. For selected
axes $`H`$, communality is $`\sum_{h\in H}r_{jh}^2`$ and
variance-weighted subspace contribution is
$`100\sum_{h\in H}\lambda_h v_{jh}^2/\sum_{h\in H}\lambda_h`$. These
contributions sum to 100 across variables, not across components. The
equally weighted mean axis contribution answers a different question.

\
`f_metrics`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
`vm`` ``<-`` `[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f_metrics``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``)`\
`vm``$``variable`

For covariance PCA, repeat with `scale=FALSE` and compare correlation
loadings with covariance loadings. Cumulative cos2 is computed only over
the selected axes, not automatically over every earlier retained
component. Constant variables have undefined correlations. A null axis
has no interpretable contribution; select positive retained axes
explicitly. Contributions in legacy fit fields and
`pca_table(type="variables")` are still proportions; the new table
labels percentages with `_pct`. The new accessor deliberately excludes
nonclassical and uncentered fits, and recomputes metrics from old
classical objects without changing their stored results. For
experimental PCA, the population of profiles is the fitted level
(individual, arithmetic, weighted or adjusted means), not all original
replications unless those were the fitted rows. No threshold,
statistical test or uncertainty estimate is implied by these metrics.

### A small verification: Classical geometry identities

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``iris``[``,``1``:``4``]``)``; ``p`` ``<-`` `[`prcomp`](https://rdrr.io/r/stats/prcomp.html)`(``z``,center``=``FALSE``,scale.``=``FALSE``)`\
`V`` ``<-`` ``p``$``rotation``; ``lambda`` ``<-`` ``p``$``sdev``^``2`\
`r`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``V``,``2``,`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``lambda``)``,``"*"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``100``*``V``^``2``)``-``100``)``)``<``1e-10``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``r``-`[`cor`](https://rdrr.io/r/stats/cor.html)`(``z``,``p``$``x``)``)``)``<``1e-10``)`

### Applied agronomy exercise

Compute the metrics for the same traits with covariance and correlation
PCA. Confirm that contributions sum to 100% on each unit eigenaxis,
while cos-squared need not sum to one across a truncated component set.
Use the leading two components to compare communalities, then increase
the retained rank.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

The geometric identities require centered classical PCA with a valid
spectrum. Do not reuse them for arbitrary sparse or nonlinear
coordinates. Variable contribution, representation and covariance
captured answer different questions; do not rank biological importance
from only one metric.

### Worked threshold in three coordinate systems

Suppose a unit eigenvector coefficient equals 0.40 on a component with
eigenvalue 2. The component contribution is 16%, while the absolute
correlation loading in standardized PCA is about 0.5657. At cutoff 0.50
the strict eigenvector threshold is about 0.3536, equivalent to 12.5% on
the contribution scale. At cutoff 0.70 the coefficient threshold is
about 0.4950, equivalent to 24.5%. Thus the variable passes only the
first of the two illustrative cutoffs.

| Cutoff | Absolute eigenvector limit | Contribution limit (%) | Decision     |
|-------:|---------------------------:|-----------------------:|--------------|
|   0.50 |                     0.3536 |                  12.50 | Selected     |
|   0.70 |                     0.4950 |                  24.50 | Not selected |

![Analytically computed contribution thresholds for three positive
eigenvalues.](figures09B/oc-threshold.svg)

Analytically computed contribution thresholds for three positive
eigenvalues.

The curve for each eigenvalue increases with the cutoff. A weak
eigenaxis can have a very high threshold: if the contribution threshold
exceeds 100%, no unit eigenvector coefficient can satisfy it. This is an
algebraic consequence of the rule, not a reason to alter the cutoff
until a variable is selected. The analyst should disclose the range
considered and retain the original continuous margin alongside the
binary selection.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_variable_metrics()`

Recompute and verify exact variable geometry from a stored classical PCA
fit without refitting or altering the object.

\
[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``fit``, components ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``fit``$``ncomp``)``, tolerance ``=`` ``1e-8``)`

- **fit:** Centered, unweighted classical pca_fit, including
  experimental fits.

- **components:** Strictly increasing retained component indices.

- **tolerance:** Relative numerical tolerance for geometry checks
  (positive, at most 1e-4).

**Returns:** A list with axis and variable tables, component diagnostics
and geometry metadata.

For a centered processed matrix, eigenvector coefficients are
unit-length. Covariance loadings are the eigenvectors times the square
root of the eigenvalue. Correlation loadings divide these by the
processed variable standard deviation; for unit-variance PCA this
divisor is one. Axis contributions are 100 times squared eigenvector
coefficients. Cos2 is squared correlation. Cumulative cos2 follows the
selected axes only. Subspace contributions weight squared eigenvectors
by eigenvalues and sum to 100 across variables; mean axis contributions
give equal weight to the selected axes. Captured variance is expressed
in processed units squared. Constant variables have undefined
correlations and communalities. Numerically null axes are rejected;
select positive retained axes explicitly. Axis interpretation may be
unstable when eigenvalues are close. Results are descriptive, not tests
or confidence intervals. Nonclassical and uncentered geometries are
rejected. Legacy contribution fields remain proportions, not
percentages.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``)``$``axis`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``FALSE``, ncomp``=``3``)`\
[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``)``)``$``variable`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``a``=``1``:``5``,b``=`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``,``4``,``2``,``5``)``,c``=`[`rep`](https://rdrr.io/r/base/rep.html)`(``3``,``5``)``)``, ncomp``=``2``)`\
[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f``, ``1``)``$``variable`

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

### Three different denominators in a single PCA

A variable can contribute strongly to a principal component without
being well represented by a selected plane. It can be well represented
by that plane without explaining the largest share of its total inertia.
These statements are compatible because the denominators are different.
The first statement concerns the share of an axis’s variance attributed
to a coordinate, the second concerns the fraction of a trait’s own
variance represented by scores, and the third concerns the share of
total retained variance in the chosen processed metric. Confusing these
three meanings is a frequent source of misleading agronomic
interpretations. This chapter derives the corresponding quantities and
gives explicit checks for the centered, unweighted classical PCA
implemented by
[`pca_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md).

The distinction matters when measurements have different units, when a
nutrient panel is screened on selected axes, and when plot measurements
are replaced by treatment means. In each case, identify the processed
matrix before interpreting a coefficient. A concentration in grams per
kilogram and a yield in tonnes per hectare cannot be compared directly
by their covariance contributions without an explicit justification of
the metric. Standardizing the variables gives each nonconstant active
column unit sample variance, but it does not guarantee equal measurement
reliability or biological importance. If the active set contains several
nearly duplicate assays for the same property, their multiplicity can
still change the geometry. Chapter 22 returns to that issue through
redundancy screening.

The current exact metrics function is restricted to centered,
orthogonal, unweighted classical PCA. It does not simply apply familiar
formulas to arbitrary objects with a field named loadings. The
implementation checks that the stored processed data, scores,
eigenvectors and eigenvalues satisfy the defining geometric identities,
including consistent observation, variable and component identifiers.
The selected component indices must be strictly increasing retained
positive directions. These safeguards are important when analyzing a
serialized object from an earlier version, manually editing its tables,
or attempting to apply the same formula to a rotated, sparse or weighted
solution. A mathematical formula can be correct for its assumptions
while being inappropriate for an object that violates them.

### Derivation of exact axis metrics

Let $`Z`$ denote the centered processed matrix with $`n`$ observations
and $`p`$ active variables. Its sample covariance is
$`S=Z^\top Z/(n-1)`$. Let $`v_h`$ be a unit eigenvector with positive
eigenvalue $`\lambda_h`$ and let $`t_h=Zv_h`$ be the score vector. The
variance of the score is

``` math
\operatorname{var}(t_h)=\frac{v_h^\top Z^\top Zv_h}{n-1}=v_h^\top S v_h=\lambda_h.
```

The covariance between processed trait $`j`$ and the score is the
$`j`$-th entry of $`Sv_h`$, namely $`\lambda_hv_{jh}`$. Divide by the
trait standard deviation $`s_j`$ and score standard deviation
$`\sqrt{\lambda_h}`$ to obtain

``` math
r_{jh}=\operatorname{cor}(z_j,t_h)=\frac{\sqrt{\lambda_h}v_{jh}}{s_j}.
```

The function’s covariance-loading convention is
$`\sqrt{\lambda_h}v_{jh}`$, which is the covariance of trait $`j`$ with
the score standardized to variance one. It is not the unnormalized
covariance $`\lambda_hv_{jh}`$. The correlation loading divides this
standardized-score covariance by $`s_j`$. Only in correlation PCA, where
every active processed standard deviation is one, do the covariance
loading and correlation loading coincide numerically. The unit
eigenvector coefficient still differs by a factor of the square root of
the root. This is why the term loading needs a definition in a methods
section or figure caption.

The component contribution percentage reported by the exact metrics
module is

``` math
C_{jh}=100v_{jh}^2.
```

The sum over variables is 100 because the eigenvector has Euclidean norm
one. This identity does not depend on the eigenvalue or on the sign
convention. It concerns the distribution of one axis over its active
coordinates. It can also be derived from the variance of the rank-one
reconstruction $`t_hv_h^\top`$: column $`j`$ of this reconstruction has
sample variance $`\lambda_hv_{jh}^2`$. Dividing by the total
reconstructed variance $`\lambda_h`$ gives $`v_{jh}^2`$. Hence
contribution is the share of that component’s reconstructed variance
attributable to a processed variable, rather than a causal importance
score or a partial regression coefficient.

The squared correlation, or cos-squared for a centered variable
represented in an orthonormal score geometry, is

``` math
q_{jh}=r_{jh}^2=\frac{\lambda_hv_{jh}^2}{s_j^2}.
```

This quantity has a different denominator: the variance of the processed
trait. For any fixed trait, the sum of squared correlations over all
positive principal directions is one provided that its variance is
positive and the full available subspace spans the trait column. Summing
over variables for one component need not give one. In correlation PCA,
that sum is $`\lambda_h`$ because $`s_j=1`$ and the eigenvector norm is
one. Thus multiplying squared correlations by 100 and labelling them
contribution percentages can produce a total different from 100. The
discrepancy is expected algebraically rather than evidence of an error
in the eigenvector calculation.

#### Worked example with two variables

For the standardized correlation matrix with off-diagonal correlation
0.8, the leading eigenvalue is 1.8 and the second is 0.2. Both variables
have an absolute coefficient of $`1/\sqrt{2}`$ on both axes. The
contribution of each to each component is exactly 50 percent. The
absolute leading correlation is
$`\sqrt{1.8/2}=\sqrt{0.9}\approx0.94868`$, while the absolute second
correlation is $`\sqrt{0.2/2}=\sqrt{0.1}\approx0.31623`$. The first
direction represents 90 percent of each variable’s variance; the second
represents 10 percent. A variable is equally prominent in the definition
of both eigenvectors but much more strongly represented by the first
score. The example shows why comparing contributions alone cannot
determine representation quality across axes.

A second example uses a covariance matrix with diagonal variances four
and one and covariance zero. The leading root is four, its direction is
the first coordinate, and the second root is one, its direction is the
second coordinate. The first variable contributes 100 percent to the
leading axis and has correlation one with that score. Retaining the
first axis captures 80 percent of total variance but captures none of
the second variable’s own variance. There is no contradiction: the
metric gives the first coordinate four times the variance of the second.
If equal representation of both traits matters scientifically,
standardization or a different selection criterion may be needed.
Neither metric is universally superior; the choice must follow the
scientific question.

#### Numerical eligibility and constants

When a column has zero variance, its correlation with any score is
undefined. A unit eigenvector contribution might still be defined for a
positive root, with a zero coordinate in the constant column, but the
corresponding cos-squared and communality are not valid zero
correlations. Distinguish a mathematically undefined ratio from a
measured absence of association. The exact metrics function permits
defined geometry with constants only when their treatment is coherent;
the ranking routine reports undefined communalities without assigning
artificial ranks, and the redundancy module explicitly excludes constant
variables from correlation clustering. A constant variable can still
carry information about data quality or experimental context. Its
exclusion from a particular mathematical operation does not authorize
deletion from the original data.

Likewise, a numerical null direction does not have a meaningful score
variance denominator. For that reason the exact metrics routine rejects
selected directions assessed as numerically null. The component
selection indices refer to the retained fit, not to a hypothetical full
basis in unobserved null directions. In a sample with fewer rows than
variables, there are structural zeros and arbitrary orientations in the
null space. Selecting such a direction merely because a software object
stores a basis vector can lead to unstable contributions and undefined
correlations. Use the reported positive-axis status and do not confuse a
retained count with a count of positive identifiable directions.

### Derivation of subspace metrics

Let $`H`$ be a nonempty set of selected positive component indices. The
set does not have to consist of the first $`k`$ components, but it must
have a declared scientific interpretation. The variance captured for
processed trait $`j`$ by the selected axes is

``` math
a_j(H)=\sum_{h\in H}\lambda_hv_{jh}^2.
```

To see this, reconstruct $`Z`$ as $`Z_H=\sum_{h\in H}t_hv_h^\top`$. The
score columns have zero pairwise covariance in classical PCA. The
reconstructed trait column therefore has variance equal to the sum of
each rank-one contribution’s variance, with no cross terms. The sum of
captured variance across variables is the sum of the selected roots,
because the squared coordinates of each eigenvector sum to one.

The communality is the fraction of the trait’s variance captured by the
chosen axes,

``` math
h_j^2(H)=\frac{a_j(H)}{s_j^2}=\sum_{h\in H}r_{jh}^2.
```

A value near one indicates that the chosen scores reconstruct most of
the processed trait’s variance, not that the trait is a cause of those
scores. For selected positive classical axes, the value lies between
zero and one up to numerical error. An undefined denominator for a
constant column must remain undefined. If an implementation returns
values substantially larger than one, the user should investigate the
assumptions, identities and normalization rather than clipping them to
obtain an attractive plot.

The weighted subspace contribution percentage is

``` math
C_j(H)=100\frac{a_j(H)}{\sum_{h\in H}\lambda_h}.
```

It measures the share of selected total inertia attributable to trait
$`j`$. Its percentages sum to 100 over variables. A second summary, the
mean axis contribution, is
$`\bar C_j(H)=100|H|^{-1}\sum_{h\in H}v_{jh}^2`$. It gives equal weight
to each selected axis regardless of its variance. The weighted and
equal-axis summaries agree for a single component and for equal selected
eigenvalues, but need not agree when roots differ. For a scientific
study prioritizing a small-variance axis that separates an important
response, the equal-axis metric may intentionally emphasize that
contrast. A study whose objective is compressing total processed
variance may instead prioritize the weighted metric. Report the reason
for the choice and the resulting differences in rankings.

Under unit-variance scaling, $`a_j(H)=h_j^2(H)`$, so
$`C_j(H)=100h_j^2(H)/\sum_{h\in H}\lambda_h`$. In this case the two
measures are proportional across variables. They may be reported
separately to describe their different denominators, but using both as
independent votes in a ranking double-counts one piece of information.
Under covariance geometry, the numerator of weighted contribution
contains the trait variance, while communality divides it out. A
variable with small absolute variance can be almost fully represented
and contribute little to total inertia. A variable with large variance
can dominate captured inertia despite a modest fraction of its own
variance being represented. This is an essential distinction in
agronomic datasets with several physical units.

#### Basis invariance of the plane versus axis labels

For any orthogonal matrix $`Q`$ of size $`|H|`$, the basis $`V_HQ`$
spans the same subspace and has the same projector $`P_H=V_HV_H^\top`$.
The squared length of the projected coordinate vector $`e_j`$ is
$`e_j^\top P_He_j=\sum_{h\in H}v_{jh}^2`$. This is invariant to rotation
of the basis and is proportional to mean axis contribution. The variance
captured in the projected data is the $`j`$-th diagonal element of
$`P_HSP_H`$. If the original axes are eigenvectors, this equals
$`a_j(H)`$. With an arbitrary rotation of unequal-root axes, the
covariance of rotated scores is generally not diagonal. The correct
computation uses the full rotated score covariance, including cross
terms. One cannot simply attach the original eigenvalues to rotated
directions and reuse the eigenvector-weighted formula. The invariance
belongs to the projection and its reconstructed covariance, not to
arbitrary axis-level summaries after rotation.

When eigenvalues are exactly tied, any orthogonal basis of the tied
eigenspace remains an eigenbasis and the common root can be used for all
of them. Individual contributions and correlation loadings can change
under such a rotation, while the selected whole-eigenspace weighted
contributions and communalities remain unchanged. When roots are only
close, individual estimates can be unstable even though the plane is
meaningful. The design-bootstrap modules therefore distinguish axis
eligibility from subspace eligibility. An analyst should resist
assigning a fixed physiological name to a nearly unidentified direction
solely because it is the first column of a returned matrix.

### Case A. Nutrient contribution and representation in standardized G07

G07 is a synthetic nutrient dataset with five active concentration
variables and a supplementary yield measurement. A correlation PCA gives
every active nonconstant concentration unit sample variance. The first
two eigenvalues sum to approximately 4.36823 out of total inertia five,
so the plane captures about 87.36 percent of standardized matrix
variation. That number describes the matrix, not the quality of
representation of each concentration. The following independent
calculation shows both axis-specific and subspace-specific metrics,
retaining the arbitrary SVD sign for reproducibility. Another valid
implementation may reverse the signs of one or both axes without
altering the squared quantities.

| trait   | v1       | corr1    | PC1 %    | h2      | subspace % | mean axis % |
|---------|----------|----------|----------|---------|------------|-------------|
| N_g_kg  | -0.49766 | -0.82579 | 24.76636 | 0.69747 | 15.96691   | 12.86429    |
| P_g_kg  | -0.38973 | -0.64671 | 15.18934 | 0.96442 | 22.07811   | 24.50705    |
| K_g_kg  | -0.53738 | -0.89170 | 28.87765 | 0.94283 | 21.58387   | 19.01213    |
| Ca_g_kg | -0.42877 | -0.71148 | 18.38397 | 0.84510 | 19.34642   | 19.68577    |
| Mg_g_kg | -0.35753 | -0.59327 | 12.78269 | 0.91841 | 21.02469   | 23.93077    |

![G07: contribution and representation. Unit eigenvector contributions
sum to 100; squared correlations describe each variable. Independent
Python reference, not an executed pcaLab result.](figuresR06/v20_01.svg)

G07: contribution and representation. Unit eigenvector contributions sum
to 100; squared correlations describe each variable. Independent Python
reference, not an executed pcaLab result.

On the first axis K has a contribution of about 28.88 percent, while the
squared score correlation is approximately 0.795. The latter means that
the first standardized score alone captures roughly 79.5 percent of the
processed K variation. Its leading coefficient magnitude is about 0.537,
not 0.892, which is the magnitude of the score correlation. The three
numbers are linked by the eigenvalue but describe different quantities.
Nitrogen’s contribution to PC1 is about 24.77 percent; its communality
over both axes is about 0.697. Phosphorus has a smaller PC1
contribution, about 15.19 percent, yet its two-axis communality is about
0.964. The additional direction explains much of the contrast for
phosphorus. Reporting the leading-axis contribution alone would obscure
that representation.

The weighted subspace contributions rank P above K for these two axes,
while the mean-axis ranking also gives Mg a prominent position. The
rankings are descriptive of this particular standardized matrix. They do
not establish which nutrient is limiting yield, nor do they recommend
omitting nitrogen in a field study. A nutrient might have a modest
contribution because the sampled treatments have little variation in its
concentration, even if it is essential physiologically. In a designed
intervention, a measurement’s scientific importance may depend on the
treatment contrast or mechanism rather than its observed total
dispersion.

\
`g7`` ``<-`` ``read_r06``(``"G07"``)`\
`X7`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g7``[`[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)``]``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X7``)`` ``<-`` ``g7``$``observation_id`\
`f7`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``3``)`\
`a`` ``<-`` `[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f7``, components``=``1``:``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``axis``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``variable``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``geometry``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`tapply`](https://rdrr.io/r/base/tapply.html)`(``a``$``axis``$``contribution_pct``,``a``$``axis``$``component``,``sum``)``-``100``)``<``1e-6``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``a``$``variable``$``subspace_contribution_pct``)``-``100``)``<``1e-6``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``a``$``variable``$``communality`` ``<=`` ``1``+``1e-6``)``)`

The recipe verifies invariants without requiring the R eigenvector sign
to agree with the Python sign. For a sign-sensitive interpretation,
orient the displayed direction by a declared reference variable or a
deterministic convention and transform scores and coefficients together.
It is incorrect to reverse only the scores while keeping the coefficient
signs unchanged. The package’s explicit variable and component
identities should be preserved when joining these metrics with labels or
external uncertainty tables.

### Case B. Covariance geometry and correlation geometry answer different questions

Repeat the analysis on the same G07 active measurements without variance
scaling. The covariance matrix retains the numerical variation of
concentrations expressed in their recorded units. The amount of
variation in one concentration can then dominate the selected score
plane. For interpretation of the proportion of each trait represented by
a score, correlation loadings still divide by the corresponding
processed trait standard deviation. Contribution percentages do not use
that denominator. As a result, the weighted subspace contribution and
communality can diverge strongly across traits.

![G07: metric choice changes variance shares. Covariance shares depend
on original units; correlation shares weight standardized traits.
Independent Python reference, not an executed pcaLab
result.](figuresR06/v20_02.svg)

G07: metric choice changes variance shares. Covariance shares depend on
original units; correlation shares weight standardized traits.
Independent Python reference, not an executed pcaLab result.

![G07: representation quality by trait. Sum of squared score
correlations on PCs 1 and 2, not a fraction of total matrix variance.
Independent Python reference, not an executed pcaLab
result.](figuresR06/v20_03.svg)

G07: representation quality by trait. Sum of squared score correlations
on PCs 1 and 2, not a fraction of total matrix variance. Independent
Python reference, not an executed pcaLab result.

The two figures compare the same active set and the same rows under
different metrics. The first comparison shows shares of captured
variance. The second shows fractions of each variable’s own variance.
These are not alternate visual styles for the same result. The
covariance fit’s weighted contribution is sensitive to the numerical
units of the active concentrations. A change of units changes the
covariance spectrum and can change eigenvectors, while a positive
rescaling of a column followed by restandardization leaves correlation
geometry unchanged. A negative recoding reverses the coordinate
direction and preserves squared quantities under the corresponding
transformation. Neither invariance should be confused with invariance to
adding or deleting variables.

\
`fraw`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``, center``=``TRUE``, scale``=``FALSE``, ncomp``=``3``)`\
`raw`` ``<-`` `[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``fraw``, ``1``:``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``raw``$``variable``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`merge`](https://rdrr.io/r/base/merge.html)`(``a``$``variable``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"variable"``,``"communality"``,``"subspace_contribution_pct"``)``]``,`\
`            ``raw``$``variable``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"variable"``,``"communality"``,``"subspace_contribution_pct"``)``]``,`\
`            by``=``"variable"``, suffixes``=`[`c`](https://rdrr.io/r/base/c.html)`(``"_cor"``,``"_cov"``)``)``)`\
`Z`` ``<-`` ``fraw``$``processed_data`\
`W`` ``<-`` ``fraw``$``loadings``[``,``1``:``2``,drop``=``FALSE``]`\
`T`` ``<-`` ``fraw``$``scores``[``,``1``:``2``,drop``=``FALSE``]`\
`s`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``Z``,``2``,``sd``)``; ``lam`` ``<-`` ``fraw``$``eigenvalues``[``1``:``2``]`\
`R`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``W``,``2``,`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``lam``)``,``"*"``)``,``1``,``s``,``"/"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``R``-`[`cor`](https://rdrr.io/r/stats/cor.html)`(``Z``,``T``)``)``)``<``1e-6``)`

A useful diagnostic of a proposed nutrient panel is to ask whether its
conclusions survive scientifically meaningful choices of scale. It is
not enough to run a large number of scaling alternatives and choose the
one producing a desired ranking. Define the primary metric from the
measurement goal, then specify a limited sensitivity analysis. If units
are arbitrary relative to one another, a covariance metric needs
explicit justification. If the variation in a small-scale trait is
mostly analytical error, unit-variance scaling can amplify that noise.
Measurement reliability or a model-based weighting scheme might be
scientifically appropriate, but the exact classical contribution
formulas cannot simply be transferred to a weighted engine without
defining the corresponding geometry. The current module deliberately
limits itself to the exact classical case.

#### Correlation-circle limitations

For a standardized classical fit, the complete correlation-loading
matrix satisfies $`R_{\text{traits}}=LL^\top`$ where
$`L=V\Lambda^{1/2}`$. The inner product of the two-dimensional
correlation-loading vectors for traits $`j`$ and $`l`$ equals the part
of their correlation represented by the selected plane. The remaining
part is the inner product over omitted axes. By the Cauchy–Schwarz
inequality,

``` math
\left|R_{jl}-\sum_{h\in H}r_{jh}r_{lh}\right|\le\sqrt{(1-h_j^2)(1-h_l^2)}.
```

This identity provides a diagnostic for interpreting angles in a
correlation circle. If both vectors have lengths close to one, omitted
correlations are bounded tightly. If one vector is short, the apparent
angle in the plane can be an unreliable guide to the full relationship.
The bound is not a confidence interval; it concerns the exact
representation of the sample correlation matrix. A two-dimensional
biplot using a different scaling convention may not have these
correlation-circle coordinates at all. Verify which loading quantity is
plotted before interpreting its angles or lengths.

![G07: residual correlation after two PCs. Diagonal is unrepresented
variance; off-diagonal is omitted correlation. Independent Python
reference, not an executed pcaLab result.](figuresR06/v20_04.svg)

G07: residual correlation after two PCs. Diagonal is unrepresented
variance; off-diagonal is omitted correlation. Independent Python
reference, not an executed pcaLab result.

In the independent G07 calculation, the maximum absolute omitted
off-diagonal correlation after two axes is about 0.18297. The diagonal
of the omitted matrix equals unrepresented variance for each
standardized trait. A plot of only the retained loadings cannot reveal
every residual pairwise association; the residual correlation matrix
supplies a direct complement to the biplot. One may report both the
retained plane and a table of traits or pairs with poor representation.
This approach avoids overinterpreting the visually most striking arrow
relationships while ignoring their representation quality.

### Case C. Subspace identification and the danger of rotated-axis interpretation

Suppose two orthogonal directions define a plane used to interpret a
cultivar characterization experiment. Their individual coefficients vary
across sample perturbations because the two leading eigenvalues are
nearly equal. If the plane is stable, it may be preferable to describe
the combined contribution of each trait to the plane. The following
illustration uses the fitted G07 plane and continuously rotates its two
basis directions; it is a mathematical illustration of the basis
dependence of direction contributions, not a claim that all rotated G07
axes remain principal eigenvectors. The unequal G07 eigenvalues mean the
arbitrary rotations generally do not diagonalize score covariance.

![Axis contributions depend on the basis. Rotations are illustrative;
for unequal roots these are not alternative eigenvectors. Plane
projector stays fixed. Independent Python reference, not an executed
pcaLab result.](figuresR06/v20_05.svg)

Axis contributions depend on the basis. Rotations are illustrative; for
unequal roots these are not alternative eigenvectors. Plane projector
stays fixed. Independent Python reference, not an executed pcaLab
result.

The illustration shows that the first direction’s squared coordinate
weights can vary substantially without any change in the plane itself.
The mean axis contribution across both directions remains fixed under
the rotation. Captured variance remains fixed if computed from the full
projected covariance, but a formula that reuses the original individual
roots with the rotated columns can be incorrect. In a true
tied-eigenvalue example, rotations are equally valid eigenbases and the
common eigenvalue resolves the weighting issue. In a near-tie example,
individual axis labels may be sensitive to sampling; report the boundary
gap and compare the subspace. This distinction is essential when
applying an axis-specific rule such as Ovalles–Collins. A stable plane
does not automatically validate each axis-specific selection.

\
`V`` ``<-`` ``f7``$``loadings``[``,``1``:``2``,drop``=``FALSE``]`\
`S`` ``<-`` `[`cov`](https://rdrr.io/r/stats/cor.html)`(``f7``$``processed_data``)`\
`a0`` ``<-`` ``pi``/``4`\
`Q`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``a0``)``,`[`sin`](https://rdrr.io/r/base/Trig.html)`(``a0``)``,``-`[`sin`](https://rdrr.io/r/base/Trig.html)`(``a0``)``,`[`cos`](https://rdrr.io/r/base/Trig.html)`(``a0``)``)``,``2``,``2``)`\
`W`` ``<-`` ``V`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``Q`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``V`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``V``)``-``W`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``W``)``)``)``<``1e-10``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``V``^``2``)``-`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``W``^``2``)``)``)``<``1e-10``)`\
`P`` ``<-`` ``V`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``V``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``P`[`%*%`](https://rdrr.io/r/base/matmult.html)`S`[`%*%`](https://rdrr.io/r/base/matmult.html)`P``)``-`[`diag`](https://rdrr.io/r/base/diag.html)`(``W`[`%*%`](https://rdrr.io/r/base/matmult.html)[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``,``S`[`%*%`](https://rdrr.io/r/base/matmult.html)`W``)`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``W``)``)``)``)``<``1e-8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``,``S`[`%*%`](https://rdrr.io/r/base/matmult.html)`W``)``)`

The final matrix in the recipe is the covariance of rotated scores.
Off-diagonal entries are expected for an arbitrary rotation of unequal
roots. It is therefore inappropriate to pass a manually rotated object’s
fields to
[`pca_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)
and expect the exact eigenbasis formulas to remain valid. Instead,
retain the original fit and compute explicitly defined plane summaries
or use a method-specific interpretation of the rotated coordinates. The
geometry checks are intended to reject inconsistent stored objects, not
to approve an arbitrary substitution of rotated scores and eigenvalues.

#### Applications to experimental levels and scientific reporting

In a randomized field experiment, the same exact formulas apply to
centered unweighted classical PCA at the individual, arithmetic-mean or
adjusted-mean level, provided the fitted processed matrix satisfies the
geometric conditions. The estimand, however, changes. Individual-level
loadings describe the combination of variation among and within
treatments in the recorded plots. Mean-level loadings describe
covariance across treatment profiles, with fewer independent rows.
Adjusted means depend on the model used for each response and the target
marginal grid. A high contribution on the profile matrix cannot be
attributed directly to within-treatment responses. A comparison across
these levels should retain a column specifying the fitted level and
active metric. If the profile matrix has only four treatment means, it
has at most three positive axes even when dozens of traits are measured;
report this rank ceiling and avoid calculating metrics for structural
null directions.

If variables are supplementary rather than active, their correlations
with fitted scores may be useful for interpretation, but they do not
contribute to the fitted eigenvectors. Adding a supplementary yield
response to a table of active contribution percentages would break the
denominator and misrepresent the geometry. A researcher may project
supplementary traits or calculate their score correlations using the
same observation identities, with a distinct label. That distinction
also matters for predictive modeling: if yield is the outcome to
predict, including yield in the active PCA before model evaluation would
leak target information into the scores. Fit active nutrient geometry
within training observations, then evaluate the outcome using a
scientifically appropriate prediction protocol.

The results section should specify the exact metric used for every
variable summary: unit coefficient, standardized-score covariance, score
correlation, squared correlation, axis contribution percentage,
communality, or weighted subspace share. For a nonleading selected set
such as PCs one and three, state that the communalities refer to those
specific axes, not to the entire leading three-dimensional subspace.
Report the selected inertia and full total inertia separately. A plot
labelled simply importance does not convey enough information to be
interpreted reproducibly. Report units and preprocessing, and accompany
descriptive rankings with uncertainty or sensitivity analysis when
decisions are consequential.

#### Sample-level projection audit with a numerical tolerance

The geometry checks implemented by
[`pca_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)
can be understood as a collection of linked identities rather than a
collection of arbitrary software restrictions. Begin with a processed
matrix whose row names identify observations and whose column names
identify the active variables. An eigenvector matrix should have rows in
the identical variable order and columns named for the stored
components. A score matrix should preserve the observation order and the
component order. An eigenvalue vector should have the same component
identifiers. Without these identity checks, multiplying two numerically
compatible matrices may perform a calculation for the wrong scientific
entities. For example, interchanging the first two rows of a loading
matrix while leaving its row names unchanged would change the projection
while preserving its orthonormality. Checking only the norm of the
eigenvectors would not detect this type of inconsistency.

The next check is whether the score matrix equals the processed matrix
multiplied by the stored eigenvectors. This detects incompatible
projections, accidental rescaling of scores, and certain manual edits to
a serialized object. The covariance of the stored scores should equal
the diagonal matrix of the stored roots under the sample covariance
convention. If the roots were instead divided by $`n`$ while the metrics
assume $`n-1`$, the scale mismatch would appear in this check.
Similarly, the cross-covariance between processed variables and scores
must equal the eigenvectors multiplied by their eigenvalues. These
conditions are mathematically linked by the eigenvalue equation, yet
checking several of them helps locate which part of a stored object’s
representation may have become inconsistent. A reader should not regard
a successful structural check as proof of scientific validity; it
establishes consistency of the sample geometry under the declared
assumptions.

A relative numerical tolerance is appropriate because floating-point
differences should be judged relative to the scale of the quantities
being compared. An absolute difference of one millionth can be
negligible for a large matrix norm and consequential for a nearly null
direction. The implementation bounds the tolerance within a specified
positive interval and uses scale-aware checks; it also has a separate
relative singular-value criterion for positive directions. The analyst
should not increase the tolerance to suppress a meaningful discrepancy.
If a stored object fails its exact geometry contract, identify whether
the object uses a different normalization, a rotated score matrix, a
different scaling convention, or incorrect identities. Refit from the
original data and documented preprocessing where possible. Changing the
stored numbers to satisfy one check without preserving the defining
geometry would invalidate subsequent summaries.

A useful local audit compares exact sample quantities with base R
calculations that use the same processed matrix. Rather than compare
signed eigenvectors across implementations directly, compare the score
covariance, eigenvalues, reconstructed covariance and squared or
absolute loading quantities where orientation is arbitrary. For a
separated eigenvalue, the absolute loading vector can be compared after
matching axes. For a repeated eigenvalue, use the projector and
reconstructed variance of the complete tied subspace instead. The signs
or arbitrary orientation of a tied eigenspace are not software errors.
The sample identities should be satisfied independently of these
choices. The following recipe supplements the earlier geometry checks
using the standardized G07 fit. It is an explicit validation
calculation, not a new API function.

\
`Z`` ``<-`` ``f7``$``processed_data`\
`V`` ``<-`` ``f7``$``loadings``[``,``1``:``2``,drop``=``FALSE``]`\
`T`` ``<-`` ``f7``$``scores``[``,``1``:``2``,drop``=``FALSE``]`\
`lam`` ``<-`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``f7``$``eigenvalues``[``1``:``2``]``)`\
`P`` ``<-`` `[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``V``)`\
`Zhat`` ``<-`` ``Z`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``P`\
`S`` ``<-`` `[`cov`](https://rdrr.io/r/stats/cor.html)`(``Z``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``T``)``-`[`diag`](https://rdrr.io/r/base/diag.html)`(``lam``)``)``)``<``1e-7``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``Zhat``)``-``P`[`%*%`](https://rdrr.io/r/base/matmult.html)`S`[`%*%`](https://rdrr.io/r/base/matmult.html)`P``)``)``<``1e-7``)`\
`metric`` ``<-`` `[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f7``,``1``:``2``)``$``variable`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``Zhat``)``)``-``metric``$``captured_variance``)``)``<``1e-7``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``variable``=`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``Z``)``,`\
`  observed_variance``=`[`diag`](https://rdrr.io/r/base/diag.html)`(``S``)``,captured``=`[`diag`](https://rdrr.io/r/base/diag.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``Zhat``)``)``,`\
`  residual``=`[`diag`](https://rdrr.io/r/base/diag.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``Z``-``Zhat``)``)``)``)`

The residual variance printed by this recipe is not an estimated
measurement error variance. It describes the component of sample
variation orthogonal to the retained principal space. It can contain
structured physiological variation, measurement noise, or a combination
of both. If the retained space consists of selected eigenvectors, the
cross-covariance between the reconstructed and omitted parts is zero.
This yields an exact decomposition of each processed trait’s variance.
An arbitrary non-spectral projection can introduce cross terms, so the
same additive identity is not automatic merely because the projection is
orthogonal in variable space. For the classical retained eigenspace the
identity follows because the projector commutes with the covariance
matrix. This observation explains why preserving the spectral
assumptions is central to the exact metric module.

#### The effect of an active variable set on scientific interpretation

Suppose two laboratory methods measure almost the same nitrogen
property, and both are included as separate active columns in a
standardized PCA. A third variable records an independent water-status
property. Standardization assigns each column unit variance, so the
duplicated nitrogen information can receive approximately twice the
coordinate weight of the water measurement. If the laboratory methods
are nearly identical, the leading direction may align with their shared
contrast, leaving the water-status trait less represented by that axis.
This does not demonstrate that nitrogen is biologically twice as
important. It demonstrates that the active coordinate system includes
two closely related measurements. Removing one duplicate, or
constructing a scientifically justified block metric, defines a
different PCA estimand. The effect of that change should be evaluated as
sensitivity of the analysis rather than as a correction made merely to
obtain a desired result.

An analogous issue arises when a derived ratio is added to the original
numerator and denominator. The variables are related by construction,
and the resulting covariance may encode algebraic dependence rather than
new measurement information. Ratios can still be scientifically useful,
but including several derived quantities together with their components
can alter the relative weighting of the underlying properties. In a
compositional dataset, the relevant geometry may involve log-ratios
rather than conventional covariance of the raw fractions. The current
exact metrics apply to the declared classical processed geometry; they
do not authorize an interpretation of raw compositional correlations as
independent nutrient effects. Chapter 06 discusses special geometries,
and chapter 22 discusses descriptive redundancy screening in the
classical setting.

The same concern applies when response measurements differ in
reliability. Unit-variance standardization equalizes observed sample
variance, not biological signal-to-noise ratio. An assay with poor
repeatability may have substantial sample variance and receive the same
standardized weight as a reliable measurement. A large contribution on a
component could therefore reflect analytical noise or batch variation.
Before interpreting such a contribution, examine calibration records,
repeated measurements, detection limits and the role of batch. If a
measurement-error model or explicit reliability weighting is
scientifically justified, it may define a different analysis. Do not
report the exact unweighted classical contribution percentage for a
weighted engine unless the corresponding metric has been derived and
implemented consistently. The package currently rejects that transfer in
this module, which is preferable to reporting quantities with ambiguous
denominators.

#### A comparison of active and supplementary variables in a monitoring study

Consider a program that characterizes soil profiles from five measured
properties and records crop yield on the same sampling units. If the
primary aim is to describe soil variability independently of the crop
response, yield should not enter the active PCA. Its relationship with
the fitted soil scores can be examined afterward as a supplementary
association. That association may be strong or weak, and it may depend
on how management and environmental covariates are distributed. It is
not a contribution to the original soil eigenvectors. Including yield as
a sixth active variable would change the trace, the covariance
structure, the directions and all contribution denominators. A reader
cannot compare the five-variable contribution percentages with the
six-variable percentages as though only a label had been added to the
table.

For a valid supplementary analysis, the yield measurements must be
joined to the score matrix by observation identity. If some yields are
missing, the subset of rows used to estimate their correlations must be
identified; it may differ from the complete active reference sample.
Recomputing the PCA on that subset changes the fitted space unless the
researcher deliberately chooses a new reference. Alternatively, retain
the original reference and calculate supplementary correlations on the
matched observed rows, explicitly reporting the subset and its
limitations. If the aim is to predict yield on future units, estimate
the active geometry and any regression model within training data and
validate on independent units, as discussed in chapter 18. A descriptive
score correlation in the reference sample is not an external prediction
assessment. These operational decisions ensure that contribution tables,
representation metrics and supplementary relationships each answer the
scientific question for which they were constructed.

### Exercises with worked solutions

**Exercise 1.** For a standardized root 2.5 and eigenvector coefficient
0.4, calculate the contribution percentage, correlation loading and
squared correlation.

**Solution.** Contribution is $`100(0.4)^2=16`$ percent. The correlation
loading is $`\sqrt{2.5}(0.4)\approx0.63246`$. Its square is 0.4, so 40
percent of that trait’s own standardized variance is represented by this
axis. The two percentages have different denominators.

**Exercise 2.** In covariance PCA a trait has processed standard
deviation two, root four and coefficient 0.3. What is its correlation
loading? Compare it with the covariance-loading convention.

**Solution.** The standardized-score covariance loading is
$`\sqrt4(0.3)=0.6`$. Dividing by the trait standard deviation two gives
correlation 0.3. The contribution is nine percent, and the squared
correlation is 0.09. The numerical coincidence between coefficient and
correlation is specific to these values, not a general identity.

**Exercise 3.** A standardized trait has score correlations 0.8 and 0.3
on the two selected axes. What is its communality and residual variance?
If the selected eigenvalues sum to four, what is its weighted
contribution?

**Solution.** Communality is $`0.64+0.09=0.73`$; residual variance is
0.27. Its share of selected standardized inertia is
$`100(0.73)/4=18.25`$ percent. No claim about statistical significance
follows from these quantities.

**Exercise 4.** Two variables each have communality 0.9 in a plane.
Bound the absolute omitted correlation. Repeat with communalities 0.9
and 0.2.

**Solution.** The Cauchy–Schwarz bounds are $`\sqrt{0.1\cdot0.1}=0.1`$
and $`\sqrt{0.1\cdot0.8}\approx0.28284`$. The second pair permits
substantially more omitted correlation. The bound follows from sample
geometry, not from a sampling confidence calculation.

**Exercise 5.** Why can an arbitrary rotation of two unequal-root axes
preserve mean axis contributions but invalidate the original
eigenvalue-weighted formula applied to rotated columns?

**Solution.** The projector and each row’s squared length in the basis
are invariant under orthogonal rotation. However, rotated score
covariance generally contains cross terms. Captured variance must be
calculated from the full projected covariance; attaching the original
eigenvalues to rotated columns ignores these terms. If both roots are
equal, the rotated basis remains an eigenbasis and this issue
disappears.

### Reproducibility boundary

The independently generated figures and numerical tables demonstrate
exact sample identities and selected teaching examples. They are not
executed output from pcaLab. The R recipes should be run locally against
the installed source, with checks of geometry and identifiers. The
broader PCA foundations are described in Jolliffe and Cadima (2016); the
present chapter’s contracts and conventions refer to the package’s own
implementation. See chapter 21 for threshold screening in correlation
PCA, chapter 22 for rank and redundancy summaries, and chapters 24–26
for alignment and uncertainty. In all cases, distinguish the sample
geometry from the population quantity that a sampling plan seeks to
estimate.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see
`v02-classical-preprocessing-interpretation` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).
