# Ovalles-Collins screening and cutoff sensitivity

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

![Ovalles–Collins screening: scientific teaching infographic, diagram
and interpretation guide.](figures09D/pcaLab_21.svg)

Ovalles–Collins screening: scientific teaching infographic, diagram and
interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

In soil fertility studies, a compact set of variables may be useful for
subsequent measurement planning. Ovalles and Collins (1988) proposed
screening standardized eigenvector coefficients using a threshold that
depends on the component eigenvalue. The original cutoff is 0.50. The
package extends it to 0.70 as a sensitivity analysis, not as a newly
calibrated significance level.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on ovalles-collins screening and cutoff
sensitivity; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Ovalles-Collins variable selection (0.4.0.9002)

Ovalles and Collins (1988, Equation 2, p. 1432; Equation 4, p. 1433,
[DOI](https://doi.org/10.2136/sssaj1988.03615995005200050042x)) selected
standardized-variable eigenvector coefficients whose absolute value
exceeded $`0.5/\sqrt{\lambda_h}`$. For correlation PCA this corresponds
to $`|r_{jh}|>0.5`$. The package extends the cutoff $`c`$ to the
inclusive interval 0.50-0.70; only 0.50 is the original value. On a
percentage contribution plot the corresponding threshold is
$`100c^2/\lambda_h`$, not $`100c^2`$.

\
`f_oc`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
`oc`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f_oc``, ``1``:``3``)`\
`oc``$``component`\
`oc``$``axis``[``oc``$``axis``$``selected``, `[`c`](https://rdrr.io/r/base/c.html)`(``"variable"``, ``"component"``, ``"eigenvector_margin"``)``]`\
[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f_oc``, ``1``:``3``, cutoff``=``0.70``)``$``variable`

The strict decision uses unrounded eigenvector coefficients.
Near-boundary flags are diagnostics, not a tolerance-adjusted decision.
For example, a coefficient equal to the threshold is not selected. This
is descriptive screening, not statistical significance. The number of
components is supplied by the analyst, and collinearity screening is
separate. Close or tied eigenvalues make axis-wise decisions potentially
unstable. Experimental mean profiles use the variance of those profiles,
not the variance of replications. This deterministic function does not
calculate bootstrap uncertainty; use pca_boot_oc() on aligned
design-bootstrap results.

Source audit: Table 2 gives the fifth A-horizon eigenvalue as 1.0856;
Table 3 prints 0.4605 as its threshold. Equation 2 gives approximately
0.4799. The implementation follows the equation rather than reproducing
the discrepant printed value. No raw soil data are reconstructed from
the published tables.

#### Cutoff sensitivity (0.4.0.9003)

A single cutoff can hide a variable’s dependence on an analyst’s choice.
[`pca_oc_sensitivity()`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)
evaluates the strict Ovalles-Collins rule over the full 0.50-0.70
interval without refitting the PCA. The default 21-point grid can be
replaced by a custom grid; both endpoints are included. The theoretical
critical cutoff is the absolute standardized loading computed from the
unit eigenvector and eigenvalue. A pair may be persistent, sensitive or
never selected, based on strict endpoint decisions. With an increasing
cutoff, selection can only be lost. The continuous interval fraction is
independent of grid spacing; the grid fraction is not. Neither is a
sampling probability. Variable-level summaries refer to selection on any
requested axis, with separate all-axis quantities. Near-boundary
arithmetic and close eigenvalues still require care.

\
`sens_oc`` ``<-`` `[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``f_oc``, ``1``:``3``)`\
`sens_oc``$``axis`\
`sens_oc``$``overall`\
[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``f_oc``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``)``, cutoffs``=`[`c`](https://rdrr.io/r/base/c.html)`(``.51``,``.59``,``.68``)``)``$``variable`

The trajectory and selection matrix support the heatmaps and
selection-path displays added in 07E. Bootstrap uncertainty requires
separate resampling of the complete appropriate experimental pipeline;
see the design-bootstrap and bootstrap OC tutorials.

### A small verification: Equivalent strict thresholds

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`lambda`` ``<-`` ``2``; ``v`` ``<-`` ``0.40``; ``c`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``.50``,``.70``)`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``c``,threshold``=``c``/`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``lambda``)``,contribution_threshold``=``100``*``c``^``2``/``lambda``,selected``=`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``v``)``>``c``/`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``lambda``)``)`

### Applied agronomy exercise

Take an eigenvalue of 2 and a coefficient of 0.40. At cutoff 0.50 the
threshold is approximately 0.3536 and the coefficient passes; at cutoff
0.70 the threshold is approximately 0.4950 and it does not. Verify both
equivalent contribution thresholds and then inspect the full selection
trajectory for a standardized PCA fit.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Use the strict inequality with unrounded values. A coefficient exactly
at the threshold is not selected. Persistence across cutoff values is
not a bootstrap probability. For close eigenvalues use subspace metrics
as a complement; axis-specific selection can change under small
rotations.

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

#### `pca_ovalles_collins()`

Apply the strict eigenvector selection criterion of Ovalles and Collins
(1988) to the selected axes of a correlation PCA.

\
[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``fit``, components ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``fit``$``ncomp``)``,`\
`                   cutoff ``=`` ``0.50``, tolerance ``=`` ``1e-8``)`

- **fit:** Centered unweighted classical PCA of processed variables with
  unit sample variance, including experimental mean profiles.

- **components:** Strictly increasing retained positive component
  indices.

- **cutoff:** Finite scalar from 0.50 to 0.70 inclusive. The original is
  0.50.

- **tolerance:** Numerical geometry and boundary diagnostic tolerance,
  positive and at most 1e-4.

**Returns:** A list with axis (all selected-axis variable pairs,
including nonselected variables, eigenvector and contribution
thresholds, margins, strict selection flag and boundary diagnostic),
component (counts and summed percentage contributions of selected
variables), variable (counts, any/all selection, strongest axis by
absolute standardized loading, first selected-axis order on ties, and
maximum margin), and criterion (cutoff, source, geometry and scope).

The threshold on the absolute unit eigenvector is
$`c/\sqrt{\lambda_h}`$. The equivalent correlation loading threshold is
$`|r_{jh}|>c`$ for exactly standardized data, and the threshold in
percentage axis contribution is 100c^2/\_h. The actual decision uses the
original strict eigenvector comparison on unrounded values. Equality is
not selected. The correlation margin is $`\sqrt{\lambda_h}|v_{jh}|-c`$;
a near-boundary flag is diagnostic and does not change the comparison.
Slight floating-point differences between equivalent expressions may
arise at the boundary. Cutoffs above 0.50 are an extension, not an
original recommendation. Component selection, rotations and subsequent
collinearity screening are separate procedures. Individual axes with
tied or close eigenvalues may be unstable. No test, p-value, confidence
interval or bootstrap estimate is returned. Covariance PCA without unit
sample variances, nonclassical PCA, constant variables and numerically
null selected axes are rejected. Weighted means as input profiles do not
imply weighted PCA. Results refer to the fitted experimental level and
processed variables.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f``, ``1``:``2``)``$``axis`\
[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f``, ``1``:``3``, cutoff``=``0.70``)``$``variable`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``, metadata``=`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  observation_id``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt``=``iris``$``Species``)``)`\
`e`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``, level``=``"means"``, ncomp``=``2``)`\
[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``e``, ``1``, cutoff``=``0.60``)``$``component`

#### `pca_oc_sensitivity()`

Reapply the strict Ovalles-Collins rule over the full cutoff interval
without refitting PCA.

\
[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``fit``, components ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``fit``$``ncomp``)``,`\
`                   step ``=`` ``0.01``, cutoffs ``=`` ``NULL``, tolerance ``=`` ``1e-8``)`

- **fit:** Centered classical correlation PCA, including experimental
  mean profiles.

- **components:** Strictly increasing retained positive component
  indices.

- **step:** Grid increment between 0.0002 and 0.20 when cutoffs is NULL.
  Default 0.01.

- **cutoffs:** Optional strictly increasing finite values in \[0.50,
  0.70\]. Both endpoints are included automatically. Overrides step. At
  most 1001 grid values including endpoints.

- **tolerance:** Geometry and near-boundary diagnostic tolerance,
  positive and at most 1e-4.

**Returns:** A list with grid, axis (one row per variable-component
pair, with axis_id and persistence), trajectory (one row per axis_id and
cutoff, including margin and strict selection), variable (any-axis and
all-axis summaries), component and overall (counts at each cutoff),
selection_matrix (logical rows indexed by axis_id and columns in grid
order), and criterion metadata.

The theoretical critical cutoff is $`c^* = \sqrt{\lambda_h}|v_{jh}|`$.
Selection uses the strict original eigenvector comparison at each
cutoff, as in pca_ovalles_collins; floating-point arithmetic may cause
tiny differences at the critical cutoff. Near-boundary flags are
diagnostic only. Persistent means selected at both endpoints, sensitive
means selected at 0.50 but not 0.70, and never means not selected at
0.50. Thus a variable exactly at 0.70 is not persistent under exact
arithmetic. A variable-level classification uses selection on any
requested axis; all-axis fractions and endpoint flags are also returned.
Continuous interval fraction is the length of the selected subset
divided by 0.20, computed as the clipped theoretical critical cutoff
minus 0.50 divided by 0.20. Endpoint equality does not affect length.
Grid fraction counts equally weighted grid points and may depend on grid
spacing; it is not a probability or confidence measure. Critical cutoffs
outside the interval are retained. A crossing can only be a loss as
cutoff increases, never an entry. First unselected and last selected
grid values are NA if absent. Generated cutoffs are rounded to 15
significant digits to avoid duplicate endpoints. No bootstrap,
significance test or refit is performed. Individual axes with close
eigenvalues may be unstable. The output is limited to two million
axis-cutoff pairs.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``f``, ``1``:``3``)``$``axis`\
[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``f``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``)``, step``=``0.03``)``$``component`\
[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``f``, ``1``:``2``, cutoffs``=`[`c`](https://rdrr.io/r/base/c.html)`(``.51``,``.59``,``.68``)``)``$``variable`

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

### Scientific purpose and historical scope

The purpose of Ovalles–Collins screening in pcaLab is to identify
variables that exceed a declared association threshold on selected axes
of a classical correlation PCA. This is a descriptive selection rule for
the fitted geometry. It is not a test of a nutrient’s physiological
importance, a rule for the validity of a soil sampling plan, or a
general algorithm for choosing the number of components. It should be
used after the active variables, observational level, scaling and
positive component indices have been chosen. An important objective of
this chapter is to prevent a threshold that was introduced for a
particular kind of standardized PCA from being treated as a universal
inferential cutoff.

Ovalles and Collins (1988) studied soil variability in northwest
Florida. The supplied article examines weighted-average soil properties
across pedons, includes 20 properties measured across horizons, and uses
PCA to characterize relationships among these measurements. Equation 2
on printed page 1432 defines the original selection criterion as 0.5
divided by the square root of the component eigenvalue. The study also
considers an orthogonal rotation and collinearity; these are distinct
analytical steps and should not be conflated with the unrotated
eigenvector screening implemented here. The source is cited for the
selection criterion, not as evidence that a universal threshold of 0.70
has been validated. The pcaLab extension varies the cutoff between 0.50
and 0.70, keeping the fitted correlation geometry fixed. This makes
sensitivity visible rather than implying that the more restrictive value
is statistically more correct.

A practical soil study might ask which assays have large associations
with one or more principal directions describing observed variation. The
resulting candidate set can inform a discussion of assay cost,
redundancy and scientific coverage. However, a variable that exceeds the
threshold is not automatically necessary, nor is an unselected variable
necessarily dispensable. An important soil constraint may vary little
across the observed sample, or it may appear on a direction not retained
by the analyst. The screening outcome is conditional on the active set,
sample, preprocessing, selected components and cutoff. The distinction
between a descriptive screen and a final monitoring panel is essential
for responsible agronomic use.

### Mathematical formulation and equivalence of three coordinate systems

Let $`Z`$ be a centered standardized matrix with $`p`$ nonconstant
variables. Its correlation matrix is $`R=Z^\top Z/(n-1)`$. For a
positive eigenvalue $`\lambda_h`$ and associated unit eigenvector
$`v_h`$, write $`t_h=Zv_h`$. The score variance equals $`\lambda_h`$ and
the correlation of trait $`j`$ with that score is

``` math
r_{jh}=\sqrt{\lambda_h}v_{jh}.
```

The original selection threshold for the absolute eigenvector
coefficient is $`SC_h(0.50)=0.50/\sqrt{\lambda_h}`$. Let $`c`$ denote
the chosen cutoff in the implemented range $`[0.50,0.70]`$. The
generalized rule is

``` math
D_{jh}(c)=\mathbf{1}\left\{|v_{jh}|>\frac{c}{\sqrt{\lambda_h}}\right\}.
```

The inequality is strict. The numerical tolerance exposed by the
function is used for geometry checks and near-boundary diagnostics; it
does not turn an equality into a selected pair. Since $`\lambda_h>0`$,
multiplying both sides by its positive square root preserves the
inequality and gives

``` math
D_{jh}(c)=\mathbf{1}\{|r_{jh}|>c\}.
```

Squaring both nonnegative sides gives an equivalent squared-correlation
rule, $`r_{jh}^2>c^2`$. The component contribution percentage is
$`C_{jh}=100v_{jh}^2`$, so the same decision can be expressed as

``` math
D_{jh}(c)=\mathbf{1}\left\{C_{jh}>\frac{100c^2}{\lambda_h}\right\}.
```

These are three exact forms of the same strict descriptive rule in the
same correlation geometry. They are not three independent screening
methods. A plot showing eigenvectors must use the root-specific
coefficient threshold, a plot showing absolute score correlations uses
the fixed cutoff $`c`$, and a plot of component contribution percentages
uses the root-specific percentage threshold. Drawing a horizontal line
at 0.50 on a percentage contribution plot is dimensionally incorrect.
Similarly, interpreting the square of the original eigenvector threshold
as the percentage threshold without multiplying by 100 introduces a
factor-of-one-hundred error.

In covariance PCA, the trait correlation would instead be
$`\sqrt{\lambda_h}v_{jh}/s_j`$. A fixed cutoff on correlations then
translates into a trait-specific coefficient threshold
$`cs_j/\sqrt{\lambda_h}`$, not the original Ovalles–Collins rule. The
function requires correlation geometry by checking that processed sample
standard deviations are one within its numerical tolerance. The exact
variable metrics are further restricted to centered unweighted classical
PCA with positive retained axes and consistent stored identities. A
declaration of scaling in a call does not justify application if the
processed data fail those conditions. An advanced engine, a rotated
solution with unequal roots, or a manually modified fit may not satisfy
the defining identities. Do not adjust the tolerance merely to force
acceptance of a scientifically different geometry.

#### Worked numerical comparison

Suppose a positive root is 2 and a unit coefficient for one variable is
0.40. Its absolute correlation loading is $`\sqrt2(0.40)\approx0.56569`$
and its contribution percentage is 16. At the original cutoff, the
coefficient threshold is approximately 0.35355 and the percentage
threshold is 12.5. The variable is selected because its coefficient
exceeds the first threshold, its correlation exceeds 0.50 and its
percentage exceeds 12.5. At cutoff 0.70, the corresponding coefficient
threshold is approximately 0.49497 and the percentage threshold is 24.5.
All three forms now reject the pair. The root and coefficient have not
changed; only the strict criterion has changed. The critical cutoff is
about 0.56569, and equality to that critical value is not selected.

For a second direction with root 0.5 and the same coefficient 0.40, the
contribution remains 16 percent but the absolute correlation is only
approximately 0.28284. Neither cutoff selects it. This comparison
explains why a high coefficient contribution on a relatively small root
need not imply a strong relationship with its score. The original rule
intentionally adjusts the coefficient threshold using the eigenvalue. It
is not a simple above-average contribution rule. A contribution above
$`100/p`$ can still fail the association cutoff, and a coefficient below
the average contribution benchmark can exceed the cutoff when the
eigenvalue is sufficiently large.

#### Bounds on the number of selected variables

For a standardized eigenpair, the squared correlations sum across
variables to the corresponding root:

``` math
\sum_{j=1}^{p}r_{jh}^2=\lambda_h.
```

If $`m_h`$ variables are selected on that axis, each selected squared
correlation is strictly greater than $`c^2`$. For $`m_h>0`$, this gives
$`m_hc^2<\sum_{j:D_{jh}=1}r_{jh}^2\le\lambda_h`$. Therefore
$`m_h<\lambda_h/c^2`$ and the integer bound is
$`m_h\le\min(p,\lceil\lambda_h/c^2\rceil-1)`$, with zero allowed when
the root is at or below the squared cutoff. If $`\lambda_h\le c^2`$, no
variable can exceed the strict threshold. This follows from the unit
eigenvector identity and is not a probability bound. It gives a useful
arithmetic audit: an axis with root 0.3 at cutoff 0.70 cannot select any
pair, while at cutoff 0.50 it can select at most one. At equality of
root and squared cutoff, selection is impossible even if one coefficient
magnitude equals one.

The bound also highlights the limitation of comparing the number
selected across axes of very different eigenvalues. An axis explaining
more standardized inertia can support more large score correlations.
This property is part of the rule, not a measure of the number of
biological processes represented by that direction. Counting variables
selected without reporting the root can create a misleading impression
of axis importance. Report the selected contribution sum and the number
of selected pairs together with the eigenvalue, cutoff and
representation quality. A component with no selected variable at a high
cutoff may still be useful for a different scientific purpose.

### Deterministic sensitivity and the exact meaning of persistence

For each variable-axis pair, define its critical cutoff
$`a_{jh}=\sqrt{\lambda_h}|v_{jh}|=|r_{jh}|`$. The selection indicator
equals one for cutoffs strictly below this value and zero at or above
it. Consequently, for $`c_1<c_2`$, the set selected at $`c_2`$ is a
subset of the set selected at $`c_1`$. On a fixed fit and a fixed
component set, increasing the cutoff cannot create a newly selected
pair. If a sensitivity plot shows the number selected increasing when
only the cutoff changes, something has changed other than the cutoff, or
the data have been incorrectly joined or interpreted. The implementation
checks monotonicity of the grid selection matrix.

The package returns a continuous interval fraction for each pair,

``` math
F_{jh}=\min\{1,\max[0,(a_{jh}-0.50)/0.20]\}.
```

This is the length of the selected portion of the cutoff interval
divided by the total length 0.20. It is not a bootstrap probability,
posterior probability, confidence level or p-value. One could
mathematically view it as a proportion under a uniform distribution
assigned to cutoff values, but the software does not assert that such a
distribution is an inferential model for scientific uncertainty. It is
an exact descriptive length. An endpoint has zero interval length, so at
critical value 0.70 the continuous fraction equals one even though the
pair fails strict selection at the upper endpoint. The `selected_at_070`
field and the interval fraction must therefore be interpreted jointly. A
grid fraction, in contrast, is the unweighted proportion of the
evaluated grid points selected. It depends on the distribution and
number of grid points; an uneven grid can overweight particular cutoff
regions. The custom-grid implementation adds both endpoints and requires
the requested cutoffs to be strictly increasing and within the supported
range. Its continuous fraction does not depend on the grid density.

A variable can be selected on one, several, or all chosen axes. For a
variable-level union rule, define $`a_j^{\max}=\max_{h\in H}a_{jh}`$.
Selection on any chosen axis is equivalent to $`a_j^{\max}>c`$. The
continuous interval fraction for the union is obtained by applying the
clipped length formula to $`a_j^{\max}`$. For selection on every chosen
axis, use the minimum $`a_j^{\min}`$. The implementation reports both
notions. Summing selected pairs counts repeated appearances of a
variable on several axes; it is not the number of distinct selected
variables. A panel-design exercise that needs the number of assays
should use the union count rather than the pair count. A task concerned
with a particular axis should use the corresponding pair indicators, not
the variable-level union.

#### Boundary diagnostics and numerical comparison

The eigenvector margin is $`|v_{jh}|-c/\sqrt{\lambda_h}`$ and the
correlation margin is $`a_{jh}-c`$. They have the same sign for positive
roots but differ in scale by the square root of the root. A margin near
zero means that a small change in the estimated coefficient or cutoff
can change the discrete decision. Reporting only selected versus
unselected hides this information. A near-boundary diagnostic is useful
for detecting sensitivity to floating-point comparisons and scientific
uncertainty, but it does not certify an uncertainty interval. In
particular, a near-boundary flag at a numerical tolerance is not a
hypothesis test or a confidence region around the cutoff. Sample
variability may be much larger than the numerical tolerance.

Do not round coefficients, correlations or roots before applying the
rule. Suppose an absolute correlation equals 0.70004 and is displayed as
0.70 to two decimal places. It passes the strict 0.70 comparison using
the unrounded value; a value of 0.69996 does not, even though it has the
same displayed rounded value. A table with only two decimal places can
make these decisions look contradictory. Preserve full-precision
machine-readable values and provide a margin or boundary indicator in
the displayed report. The current package applies the strict eigenvector
comparison, and the mathematically equivalent correlation comparison may
differ by a last-bit rounding error at exact numerical boundaries. This
is why the exact decision field should be retained rather than
reconstructed from rounded graphics.

### Case A. Nutrient screening on the G07 correlation plane

The G07 teaching matrix has five active synthetic nutrient
concentrations and one supplementary yield measurement. Use the five
concentrations in the active correlation fit; do not insert yield simply
to make the selection more predictive. The original question is which
nutrients exceed a given association threshold on the chosen PCA axes. A
different question would be which measurements help predict yield on
independent observations; it would require a supervised evaluation
protocol and could select a different panel.

![Ovalles–Collins threshold by root. G07 fixed correlation PCA; original
c=0.50 and sensitivity extension through 0.70. Independent Python
reference, not an executed pcaLab result.](figuresR06/v21_01.svg)

Ovalles–Collins threshold by root. G07 fixed correlation PCA; original
c=0.50 and sensitivity extension through 0.70. Independent Python
reference, not an executed pcaLab result.

The two fitted roots are approximately 2.75347 and 1.61476. The
coefficient threshold is lower on the first axis because its root is
larger. At a fixed correlation cutoff, a variable can therefore pass on
PC1 with a smaller unit coefficient than it needs on PC2. This reflects
the transformation from eigenvector coordinates to correlation
coordinates. The displayed threshold trajectories are properties of the
fixed sample spectrum; they should not be compared with a universal
coefficient line that ignores eigenvalues.

| trait   | critical PC1 | critical PC2 | any at .50 | any at .70 | interval fraction |
|---------|--------------|--------------|------------|------------|-------------------|
| N_g_kg  | 0.82579      | 0.12465      | True       | True       | 1.00000           |
| P_g_kg  | 0.64671      | 0.73905      | True       | True       | 1.00000           |
| K_g_kg  | 0.89170      | 0.38431      | True       | True       | 1.00000           |
| Ca_g_kg | 0.71148      | 0.58215      | True       | True       | 1.00000           |
| Mg_g_kg | 0.59327      | 0.75262      | True       | True       | 1.00000           |

![G07: strict selection over the cutoff interval. Each row is one
variable-axis pair; cutoff changes do not refit the PCA. Independent
Python reference, not an executed pcaLab result.](figuresR06/v21_02.svg)

G07: strict selection over the cutoff interval. Each row is one
variable-axis pair; cutoff changes do not refit the PCA. Independent
Python reference, not an executed pcaLab result.

At the original cutoff 0.50, the independent calculation selects eight
variable-axis pairs: all five on the first axis and three on the second.
At cutoff 0.70 it selects five pairs: three on the first axis and two on
the second. Yet all five variables remain selected somewhere in the
two-dimensional plane at 0.70. The pair count decreases while the union
count remains five. This example is instructive because a superficial
summary might say that three nutrients have been removed by the stricter
rule. In fact, three selected *pairs* have been lost, while no unique
nutrient has been lost from the union. A measurement panel based only on
that union does not become smaller. The result is specific to these
synthetic data and the chosen two axes.

![G07: variable-level persistence. Length fraction for selection on at
least one of the two axes, not probability. Independent Python
reference, not an executed pcaLab result.](figuresR06/v21_03.svg)

G07: variable-level persistence. Length fraction for selection on at
least one of the two axes, not probability. Independent Python
reference, not an executed pcaLab result.

All five variable-level continuous interval fractions equal one for this
case. This occurs because each nutrient has at least one absolute score
correlation greater than 0.70. Their pair-level fractions are more
informative when the scientific objective concerns the interpretation of
specific axes. An analyst who uses the variable-level persistence rank
will encounter ties for all five nutrients. The package uses average
ranks for ties in its ranking module. It would be inappropriate to force
an arbitrary strict order among these values or treat equal persistence
as independent evidence of equivalent importance. A different retained
component set, such as PC1 alone, can produce a different sensitivity
pattern. That difference changes the question from a union across a
plane to selection on a single axis.

![G07: selection counts have different denominators. The unique-variable
union must not be confused with the number of selected pairs.
Independent Python reference, not an executed pcaLab
result.](figuresR06/v21_04.svg)

G07: selection counts have different denominators. The unique-variable
union must not be confused with the number of selected pairs.
Independent Python reference, not an executed pcaLab result.

\
`g7`` ``<-`` ``read_r06``(``"G07"``)`\
`X7`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g7``[`[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)``]``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X7``)`` ``<-`` ``g7``$``observation_id`\
`f7`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X7``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``3``)`\
`a50`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f7``, ``1``:``2``, cutoff``=``.50``)`\
`a70`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f7``, ``1``:``2``, cutoff``=``.70``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``!``a70``$``axis``$``selected`` ``|`` ``a50``$``axis``$``selected``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``a50``$``axis``$``selected``)``==``8``, `[`sum`](https://rdrr.io/r/base/sum.html)`(``a70``$``axis``$``selected``)``==``5``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``a70``$``variable``$``selected_any``)``==``5``)`\
`s`` ``<-`` `[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``f7``, ``1``:``2``, cutoffs``=`[`c`](https://rdrr.io/r/base/c.html)`(``.51``,``.59``,``.68``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``s``$``overall``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``s``$``axis``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``s``$``variable``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`diff`](https://rdrr.io/r/base/diff.html)`(``s``$``overall``$``n_selected_pairs``)``<=``0``)``)`

The deterministic counts are intended as local reference checks,
independent of eigenvector signs, because the rule uses absolute
coefficients. The custom grid is deliberately uneven: it illustrates why
the grid fraction and continuous interval fraction need not agree. The
returned trajectory includes the cutoff index, actual cutoff, threshold,
margin, selected state and boundary flag. Preserve these fields in a
scientific figure rather than inferring the selection status from
rounded bar heights. For package-specific graphical routines, see
chapter 35. Those routines visualize the result and do not create a new
inferential procedure.

#### Scientific interpretation of the original cutoff versus the extension

At cutoff 0.50, a selected pair has squared correlation greater than
0.25; at 0.70 it has squared correlation greater than 0.49. These are
representation thresholds on a single standardized score, not
percentages of total matrix variance. In practical terms the stricter
cutoff demands that a larger fraction of the variable’s own standardized
variance be represented by that one score. It is not equivalent to
increasing a confidence level from 50 to 70 percent. The original and
extended thresholds can be shown together to communicate sensitivity,
while the choice of a primary threshold should be declared and justified
before interpreting a final panel. If a study needs a cutoff outside the
supported interval, it must define and document a separate procedure
rather than attempt to circumvent the function’s argument checks.

### Case B. Comparing individual and treatment-mean levels in G02

G02 is a complete-block synthetic teaching dataset with five treatments,
six blocks and four generic unitless responses. The same four variables
can be used in an individual-level correlation fit with 30 rows or in a
correlation fit of five arithmetic treatment profiles. The former
describes variation across individual plots; the latter describes
variation among treatment profiles. Their standardization constants and
eigenvalues are learned from different matrices. The two fits do not
share identical geometry merely because their column names match. They
are legitimate alternative descriptive targets, not independent
replication studies.

![G02: selection depends on the experimental level. Same source,
different standardized matrices and estimands; no inference. Independent
Python reference, not an executed pcaLab result.](figuresR06/v21_05.svg)

G02: selection depends on the experimental level. Same source, different
standardized matrices and estimands; no inference. Independent Python
reference, not an executed pcaLab result.

The independent calculation compares the maximum absolute score
correlation over the first two axes for each variable in both
geometries. A difference can arise because within-treatment variance is
present in the individual-level matrix and absent from the mean-profile
matrix. Block effects may also influence the individual covariance
structure. Even in a balanced experiment, standardizing the profile
matrix uses its own variances. The root-specific thresholds therefore
differ across levels. The figure does not test whether the treatment
effect on a particular variable is significant. It illustrates how a
descriptive screening rule changes with the fitted level. A high
profile-level association should not be described as greater biological
importance unless the scientific estimand justifies interpreting
variation among those profiles as the relevant target.

\
`g2`` ``<-`` ``read_r06``(``"G02"``)`\
`X2`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g2``[`[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)``]``)`\
`meta`` ``<-`` ``g2``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]`\
`d2`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X2``, observation_id``=``meta``$``observation_id``, metadata``=``meta``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d2``, ``"trt"``, ``"block"``, design``=``"RCBD"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d2``,``g``,level``=``"individual"``,scale``=``TRUE``,ncomp``=``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d2``,``g``,level``=``"means"``,scale``=``TRUE``,ncomp``=``2``)`\
`oi`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``i``,``1``:``2``,cutoff``=``.60``)`\
`om`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``m``,``1``:``2``,cutoff``=``.60``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`merge`](https://rdrr.io/r/base/merge.html)`(``oi``$``variable``,``om``$``variable``,by``=``"variable"``,suffixes``=`[`c`](https://rdrr.io/r/base/c.html)`(``"_individual"``,``"_means"``)``)``)`

A useful reporting practice is to store the two fitted levels explicitly
and join by variable identifier rather than by displayed rank. The
variable-level output contains the strongest component and the maximum
absolute correlation margin, not a formal cross-level matching of axes.
The first component of the individual fit can describe a different
direction from the first component of the means fit. Comparing variable
union summaries avoids the need to claim axis equivalence, while a
question about axis matching requires an explicit comparison of
directions and subspaces. With only five treatment profiles, the
centered rank is at most four. A three-treatment experiment has at most
two positive axes; trying to screen a third component is scientifically
invalid even if the source observations originally span a larger space.
See chapters 14–17 for the distinction between profile estimation and
frozen projections.

An adjusted-mean fit is a third target. In an incomplete design,
adjusted profiles may differ from the arithmetic means because the model
separates treatment and block effects under its assumptions. If a
particular treatment contrast is not estimable, the resulting profile
matrix cannot be accepted merely to produce a selection table. The
adjusted-mean module has explicit model and estimability contracts. Only
after those are satisfied should the descriptive criterion be applied to
the resulting standardized classical fit. Model-based uncertainty in
adjusted profiles is not represented by the deterministic
Ovalles–Collins cutoff. A separate sampling or model-based perturbation
procedure is needed for uncertainty.

### Case C. Exact ties, rotation and the distinction from bootstrap uncertainty

A constructed orthogonal-basis example makes clear why axis screening
depends on identification. Consider two standardized, uncorrelated
variables with correlation matrix $`I_2`$. Both roots equal one. One
legitimate eigenbasis is the coordinate basis. At cutoff 0.70, each
variable is selected on its own coordinate direction and not on the
other. A second legitimate eigenbasis rotates both directions by 45
degrees. Every coefficient then has magnitude
$`1/\sqrt2\approx0.70711`$. At the same cutoff, all four pairs are
selected. Both eigenbases reconstruct the same full two-dimensional
space and the same correlation matrix. The individual-axis selection
pattern differs because the axes are unidentified under an exact tie.
The variable-level union is unchanged in this particular construction,
but that need not hold for all higher-dimensional tied subspaces and
cutoffs. Axis eligibility cannot be inferred solely from stable total
inertia.

\
`cutoff`` ``<-`` ``.70`\
`V0`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``2``)`\
`V45`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``-``1``,``1``)``,``2``,``2``)``/`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``V0`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``V0``)``-``V45`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``V45``)``)``)`` ``<`` ``1e-12``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``V0``)``>``cutoff``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``V45``)``>``cutoff``)`\
`# Explicit arithmetic boundary, not a fabricated fitted object.`\
`critical`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``.50``,``.60``,``.70``,``.70004``,``.69996``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``critical``=``critical``, selected_070``=``critical``>``.70``,`\
`                 interval_fraction``=`[`pmin`](https://rdrr.io/r/base/Extremes.html)`(``1``,`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``0``,``(``critical``-``.50``)``/``.20``)``)``)``)`

This base R example verifies the selection logic without asking the
exact-metrics function to accept a fabricated fit. In a sample, even a
small perturbation can rotate eigenvectors when population roots are
tied. A bootstrap that mechanically aligns every sample axis may conceal
the absence of an identified population direction. The modern alignment
pipeline in pcaLab records eligibility and distinguishes axis-level
summaries from eligible leading subspaces. Chapters 23–26 provide the
appropriate implementation details and sampling-unit considerations. The
deterministic screen in this chapter is still well-defined for the
fitted sample’s returned basis, but it should not be described as a
stable population-level variable classification when axis identification
is weak.

#### Conditional frequency and support

The deterministic interval fraction varies the cutoff while the fit is
held fixed. A bootstrap frequency varies the fitted data under a
prespecified sampling plan while a particular cutoff can be held fixed.
These operations answer different questions. If 1000 attempted resamples
include 800 eligible draws for a particular axis and 560 of those
eligible draws select a variable at cutoff 0.60, then the conditional
frequency is 560/800=0.70. The support fraction is 800/1000=0.80. The
joint fraction of attempted draws that are both eligible and selecting
is 560/1000=0.56. These numbers must not be collapsed into one. Treating
all ineligible draws as genuine nonselection would answer a different
question. Reporting only the conditional frequency without its support
could give a falsely reassuring impression when eligibility is very low.
The example is illustrative arithmetic, not an executed bootstrap
result.

For an experimental fit, the resampling plan must preserve the
scientifically justified sampling unit and any required grouping or
block structure. A row bootstrap of treatment means is not an automatic
substitute for resampling the original units and recalculating those
means. The modern bootstrap functions require an explicit plan and
confirmation of its exchangeability assumptions. When the reference fit
is a correlation PCA, screening must be evaluated on valid correlation
geometry in each eligible draw. A bootstrap that rescales only once and
then resamples the processed rows is a different conditional
perturbation procedure. Use the design-aware refits and alignment as
specified in the later chapters. Do not present a deterministic
sensitivity grid as a bootstrap confidence interval, or the fraction of
fitted levels selected as a bootstrap frequency.

### How to report a screening analysis for soil or plant research

Begin by defining the decision problem. If the objective is to describe
traits associated with the principal directions of observed soil
variation, a standardized classical fit and a descriptive cutoff can be
appropriate. If the objective is to identify a minimum panel that
predicts soil class, response to fertilization or crop yield, screening
may be only an exploratory first step; assess the actual downstream
outcome on appropriate independent data. If the objective is to test a
treatment effect, the cutoff does not address the null hypothesis.
Keeping these aims distinct prevents a selection table from acquiring an
inferential meaning it does not possess.

In the methods section, identify the fitted experimental or
observational level, active variables, centering, scaling, retained
positive axes, original citation, primary cutoff and any sensitivity
grid. Specify that the rule uses a strict absolute comparison, and
distinguish the original 0.50 criterion from the supported 0.50–0.70
extension. Report the eigenvalue, coefficient threshold, correlation
margin and contribution percentage threshold where relevant. State that
the tolerance is diagnostic rather than a modified selection threshold.
Retain the axis-specific table and the variable-level union table, and
explain which one determines the reported number of selected
measurements.

For sensitivity, include the cutoff-specific counts and critical values.
If continuous interval fractions are shown, describe them as lengths
within the declared interval. If a custom grid is used, record its
points and the inclusion of endpoints. When uncertainty is assessed,
state the sampling scheme, numbers of attempts and eligible draws,
confidence or frequency definition and any axis-identification
restrictions. Never describe the 0.70 extension as a confidence cutoff.
Never interpret failure to exceed the threshold as evidence that a trait
is unrelated to a treatment or unimportant in a new site. Use agronomic
knowledge, redundancy diagnostics and the purpose of the monitoring
program to evaluate the resulting candidate list. Consider analytical
cost and measurement error separately; they are not included in the
original criterion.

A defensible concluding statement might say that a specified set of
nutrient variables exceeded the descriptive cutoff on at least one of
two selected standardized directions in a synthetic teaching analysis,
that the set was unchanged over the supported cutoff range, and that
axis-specific classifications were more sensitive. Such a statement
faithfully describes the G07 example. It would be wrong to conclude that
the five nutrients have a significant or causal effect on productivity.
The actual dataset is synthetic and yield was supplementary. The
mathematical demonstration is useful precisely because the scope of the
conclusion can be verified from the data and the rule.

#### A cutoff selection record for a real laboratory decision

Imagine a soil-monitoring program that can afford only a limited number
of assays each season. The Ovalles–Collins union may identify several
variables associated with the retained standardized directions, but it
may retain more measurements than the budget permits. Raising the cutoff
until the desired number is reached turns the threshold into a
data-dependent budget rule. That can be a legitimate exploratory
decision if explicitly described as such, but it is no longer a
prespecified screening criterion. The selected count must not be
reported as though it followed from an independently justified
threshold. The chosen panel also needs a separate assessment of whether
it preserves the information required for the program. In G07, moving to
the most restrictive supported cutoff leaves all five variables in the
union, so raising the cutoff within the supported range cannot solve a
hypothetical budget constraint. The analyst would need another
criterion, such as the redundancy grouping described in chapter 22, or
an optimization procedure that explicitly incorporates assay cost and
scientific coverage.

Another program may require a specific nutrient measurement regardless
of its score correlation because that measurement is essential for a
regulatory or physiological interpretation. Such a variable can be
retained by domain knowledge even if it fails the descriptive threshold.
This decision does not invalidate the threshold calculation. Instead,
report the screened set and the final measurement set separately,
identifying the rationale for additions or removals. The software’s
decision field should remain unchanged in the archived result. A
transparent protocol records which variables passed, which were
scientifically mandatory, which were candidates for redundancy
assessment and which were ultimately retained. This separation makes it
possible to reproduce the descriptive analysis while recognizing that
scientific design involves more than the fitted sample geometry. If the
resulting panel is evaluated on new sites, the screening and other
data-driven choices should be repeated inside the training procedure,
with the evaluation data reserved for the final performance assessment.

### Exercises with worked solutions

**Exercise 1.** A variable has coefficient magnitude 0.38 on an axis
with eigenvalue 2.5. Determine whether it passes cutoffs 0.50 and 0.70.

**Solution.** Its critical cutoff is $`0.38\sqrt{2.5}\approx0.60083`$.
It passes 0.50 and fails 0.70. Its contribution percentage is
$`100(0.38)^2=14.44`$; the percentage thresholds are 10 and 19.6, which
give the same decisions.

**Exercise 2.** A variable has critical cutoff exactly 0.70. Find its
continuous interval fraction and its selected status at 0.70.

**Solution.** The interval fraction is one because all cutoffs below the
upper endpoint are selected and the endpoint has zero length. At 0.70
the strict comparison fails. This is not a contradiction; it
distinguishes length from membership at a boundary.

**Exercise 3.** On two selected axes, a trait has absolute score
correlations 0.63 and 0.58. Compute the any-axis and all-axis continuous
interval fractions.

**Solution.** The any-axis critical value is 0.63, giving
$`(0.63-0.50)/0.20=0.65`$. The all-axis critical value is 0.58, giving
0.40. At cutoff 0.60 the trait is selected on one axis but not on both.

**Exercise 4.** An axis has eigenvalue 0.75. At cutoff 0.50, what is the
largest possible number of selected variable-axis pairs according to the
strict count bound?

**Solution.** Each selected squared correlation exceeds 0.25, so three
selected pairs would sum to more than 0.75, which is impossible. At most
two can be selected, also bounded by the actual number of variables. At
cutoff 0.70, at most one can be selected. The bound is necessary, not a
guarantee of attaining that number.

**Exercise 5.** A resampling plan attempted 500 draws, 350 were eligible
for a particular axis, and 245 of the eligible draws selected a trait at
0.60. Contrast these quantities with a continuous cutoff-interval
fraction of 0.70.

**Solution.** Conditional bootstrap selection frequency is 245/350=0.70,
eligibility support is 350/500=0.70, and the joint
selection-and-eligibility fraction is 245/500=0.49. The deterministic
interval fraction 0.70 describes the length of selected cutoff values in
a single fitted geometry. The equal numbers do not imply the same
statistical quantity.

### Reference and implementation boundary

The original historical citation is Ovalles and Collins (1988), Equation
2, printed page 1432, DOI 10.2136/sssaj1988.03615995005200050042x. The
strict absolute unit-eigenvector implementation, the cutoff interval,
the numerical boundary diagnostics, the grid and continuous interval
summaries, and the later bootstrap extension are described as pcaLab
contracts. The independent numerical examples and figures in this
chapter use the declared R01 synthetic datasets. They do not reproduce
the original soil study or validate the generalization to 0.70 as an
inferential method. Consult the exact article for its original study
design and the later chapters for design-aware sampling and uncertainty.
Keep the historical criterion distinct from the package’s descriptive
extensions in any scientific publication.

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

Ovalles, F. A., & Collins, M. E. (1988). Variability of Northwest
Florida Soils by Principal Component Analysis. *Soil Science Society of
America Journal*, 52, 1430–1435.
[DOI](https://doi.org/10.2136/sssaj1988.03615995005200050042x).
