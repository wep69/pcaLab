# Principal Component Analysis: From Mathematical Foundations to Advanced Agricultural and Experimental Applications with pcaLab

**Reading edition for pcaLab 0.8.0.9006.** This chapter contains
mathematical derivations, independently calculated Python reference
figures and R recipes. R chunks are intentionally unevaluated in this
edition; no R output, application runtime or package validation is
claimed. Run the recipes locally after installing dependencies. The
datasets are synthetic. The companion R script is sequential; optional
backends and interactive or computationally demanding examples are
identified in code or prose.

![Visual overview. Integrated workflow infographic, preserved from 09D;
conceptual diagram.](figures09D/pcaLab_00.svg)

Visual overview. Integrated workflow infographic, preserved from 09D;
conceptual diagram.

## Part I. From a scientific question to a multivariate estimand

### Why agricultural research needs more than a two-dimensional scatterplot

A field trial rarely produces just one useful response. A cultivar may
increase yield while changing plant height, nutrient uptake, water
consumption and disease incidence. A soil survey may measure texture,
organic carbon, exchange capacity, pH and bulk density at the same
locations. The investigator needs to know whether these quantities vary
together, whether their contrasts can be described with fewer
coordinates, and whether those coordinates are stable enough to
communicate. The multivariate problem is not solved by replacing a table
of correlations with a colourful graph. The graph must describe a
defensible mathematical object and must support the scientific question
that motivated it.

Principal component analysis (PCA) constructs directions through a
numerical space to capture variation in the observed data. Pearson’s
geometric formulation and Hotelling’s statistical formulation ([Pearson
1901](#ref-Pearson1901); [Hotelling 1933](#ref-Hotelling1933)) provide
historical entry points; the review by Jolliffe and Cadima
([2016](#ref-JolliffeCadima2016)) and the tutorial by Bro and Smilde
([2014](#ref-BroSmilde2014)) explain why the distinction between the
geometry and the interpretation matters. PCA is a descriptive
dimensionality-reduction method before it is an inferential instrument.
A direction with large variance does not necessarily identify an
environmental driver, a genetic mechanism, a treatment contrast or a
predictor of yield. It describes the variation that is large under a
specified preprocessing and weighting scheme. That qualification is
central throughout this chapter.

Consider a plant-nutrition study. The scientific target could be the
correlation structure among five nutrient concentrations, the separation
of treatment profiles, the selection of inexpensive measurements for
future experiments, or a prediction of productivity. These questions may
use the same original dataset but do not have the same estimand. For the
first, nutrient concentrations are active variables and yield may be
supplementary. For the second, the experimental design and the
definition of a profile determine the appropriate active rows. For the
third, representation and redundancy must be balanced with scientific
relevance and measurement cost. For the fourth, a supervised model with
genuine out-of-sample evaluation is needed; a component associated with
yield in the training dataset is not a validated prediction.

G01 is a synthetic completely randomized design with four measured
traits. Figure 1 shows two traits in their original units. Treatment
colours are supplementary, not inputs to PCA.

![Figure 1. G01 yield and height, measured on simulated experimental
units. Independent Python reference.](figuresR02/01-raw-traits.svg)

Figure 1. G01 yield and height, measured on simulated experimental
units. Independent Python reference.

### Reading the chapter and preparing the data

This chapter is the integrative entry point to forty tutorials. It moves
from elementary geometry to exact variable metrics, experimental
aggregation, conditional bootstrap uncertainty, clustering and
reporting. The specialized chapters give more detailed algorithms and
method-specific caveats. A reader can reproduce the matrix calculations
with ordinary R before using the package’s higher-level interfaces.
Readers already familiar with linear algebra can begin at Part VI, but
should keep the distinction between coefficients, correlations and
contributions in mind. The numbered reading map at the end identifies
the appropriate tutorial for each extension.

**Learning outcomes.** After completing the chapter, readers should be
able to derive a classical PCA, distinguish its variable metrics,
compare experimental estimands, specify a defensible resampling unit,
interpret eligible bootstrap summaries, validate a clustering in its
actual geometry, and document a reproducible analysis without
overstating its scientific evidence.

The registry in `inst/validation/editorial09BR01` records response
columns, metadata, provenance and assumed units. G02/G03 responses are
generic unitless fixtures; G07 yield and G09 known class labels are
supplementary; G11 is a near-tie covariance fixture. All data are
synthetic, not actual field observations.

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`root`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, package ``=`` ``"pcaLab"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``root``)``)`\
`registry`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``, ``"dataset_registry.csv"``)``,`\
`                     stringsAsFactors ``=`` ``FALSE``)`\
`get_case`` ``<-`` ``function``(``id``)`` ``{`\
`  ``row`` ``<-`` ``registry``[``registry``$``dataset`` ``==`` ``id``, , drop ``=`` ``FALSE``]`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``row``)`` ``==`` ``1L``)`\
`  ``d`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``, ``"datasets"``, ``row``$``file``)``,`\
`                stringsAsFactors ``=`` ``FALSE``, colClasses ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``observation_id ``=`` ``"character"``)``)`\
`  ``vars`` ``<-`` `[`strsplit`](https://rdrr.io/r/base/strsplit.html)`(``row``$``response_columns``, ``";"``, fixed ``=`` ``TRUE``)``[[``1L``]``]`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``!`[`anyDuplicated`](https://rdrr.io/r/base/duplicated.html)`(``d``$``observation_id``)``, `[`all`](https://rdrr.io/r/base/all.html)`(``vars`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`names`](https://rdrr.io/r/base/names.html)`(``d``)``)``)`\
`  ``x`` ``<-`` ``d``[``, ``vars``, drop ``=`` ``FALSE``]`\
`  `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` ``d``$``observation_id`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(``data ``=`` ``d``, x ``=`` ``x``, vars ``=`` ``vars``, registry ``=`` ``row``)`\
`}`\
`g01`` ``<-`` ``get_case``(``"G01"``)`\
`g02`` ``<-`` ``get_case``(``"G02"``)`\
`g03`` ``<-`` ``get_case``(``"G03"``)`\
`g07`` ``<-`` ``get_case``(``"G07"``)`\
`g09`` ``<-`` ``get_case``(``"G09"``)`

Use the registry to check the identity of the rows as well as the
variables. When a spreadsheet is edited, row sorting and automatic
conversion of identifiers may silently alter the mapping between a
response and a treatment. A scientifically valid covariance calculation
on the wrong identifiers is still an incorrect analysis. The code in
this chapter makes the mapping explicit and uses column names to
separate active responses from explanatory or supplementary information.
Optional backends must be installed locally; inspect
[`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)
rather than assuming that all method names are available in a given R
installation.

## Part II. Geometry: directions, projections and distances

### A two-variable laboratory

Imagine two traits on a sheet of graph paper after subtracting their
means. Each point is the deviation of one plant from the average plant
in the two traits. To describe the cloud with a single number, choose a
unit direction $`v`$ and project each point onto the line through the
origin. The sign of the projection tells on which side of the mean a
point lies; its magnitude tells how far it is along that line. If a
direction follows the long dimension of the cloud, the projections
spread out. If it follows the short dimension, their spread is small.
PCA chooses the first direction rather than requiring the reader to
choose an arbitrary angle.

For a processed row vector $`z_i^\top`$ and a column direction
$`v\in\mathbb R^p`$, the score is the inner product $`t_i=z_i^\top v`$.
The projected vector in the original processed coordinates is $`v t_i`$
when $`\|v\|_2=1`$. The perpendicular residual is $`z_i-vt_i`$. This
decomposition is a geometric identity and holds without a probabilistic
distribution. To see why the residual is orthogonal to the direction,
multiply it by $`v^\top`$: the result is
$`v^\top z_i-v^\top v\,t_i=t_i-t_i=0`$. By the Pythagorean theorem, the
squared length of the original point equals the squared score plus the
squared length of the residual. The first component captures as much of
the total squared length as a one-dimensional orthogonal projection can
capture.

![Figure 2. Orthogonal projection of two standardized traits from G01.
Grey lines connect each observation to its projection. Independent
Python reference.](figuresR02/02-projection.svg)

Figure 2. Orthogonal projection of two standardized traits from G01.
Grey lines connect each observation to its projection. Independent
Python reference.

This visualization differs from a regression line. Regression of yield
on height minimizes deviations in the yield coordinate when height is
treated as a predictor. PCA minimizes orthogonal residual lengths in the
specified metric. Neither method is inherently superior: the correct
choice depends on whether the objective is to summarize joint variation
or estimate a conditional response. In a standardized two-trait problem
the units are converted to standard-deviation units before orthogonal
distances are computed. If the analysis is unstandardized, the
orthogonality is defined in the original numeric units and consequently
changes with a change of units. A vertical distance from a point to a
regression line and a perpendicular distance to a PCA direction do not
describe the same error.

A worked example makes the distinction concrete. Take the centered rows
$`(-2,-1)`$, $`(-1,-2)`$, $`(1,2)`$ and $`(2,1)`$. The sample covariance
matrix is

``` math
S=\frac{1}{3}\begin{pmatrix}10&8\\8&10\end{pmatrix}.
```

Consider three unit directions. The horizontal direction $`(1,0)^\top`$
yields scores $`-2,-1,1,2`$, with variance $`10/3`$. The direction
$`v_+=(1,1)^\top/\sqrt{2}`$ yields two scores $`-3/\sqrt{2}`$ and two
scores $`3/\sqrt{2}`$, with variance $`6`$. The perpendicular direction
$`v_-=(1,-1)^\top/\sqrt{2}`$ yields scores
$`-1/\sqrt{2},1/\sqrt{2},-1/\sqrt{2},1/\sqrt{2}`$, with variance
$`2/3`$. The sum of the last two variances equals $`20/3`$, the trace of
the covariance matrix. The first direction explains ninety percent of
the variance, yet all four original points have nonzero orthogonal
residuals when only one component is retained.

\
`Z0`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``-``2``,``-``1``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``-``1``,``-``2``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``)``)`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``Z0``)`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"x1"``, ``"x2"``)`\
`vplus`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``)`` ``/`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``2``)`\
`vminus`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``-``1``)`` ``/`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``2``)`\
`S0`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z0``)`` ``/`` ``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z0``)``-``1``)`\
`T0`` ``<-`` ``Z0`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``vplus``, ``vminus``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`var`](https://rdrr.io/r/stats/cor.html)`(``T0``)``)``, `[`diag`](https://rdrr.io/r/base/diag.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``6``, ``2``/``3``)``)``)``)``)`\
`Zhat`` ``<-`` ``T0``[``,``1``,drop``=``FALSE``]`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``vplus``)`\
[`sum`](https://rdrr.io/r/base/sum.html)`(``(``Z0``-``Zhat``)``^``2``)`` ``/`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``Z0``^``2``)`\
[`pca_teach_rotation`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md)`(``)`\
[`pca_teach_variance`](https://wep69.github.io/pcaLab/reference/pca_teach_variance.md)`(``)`

The example also shows how two observations can have identical
first-component scores and still differ in the discarded direction. A
one-dimensional ranking by PC1 is not a total order on the original
traits. A higher score may mean higher values of both traits in this
example, but the sign is arbitrary. If the vector is replaced by its
negative, the rank order is reversed and the projected points are
unchanged. A researcher should explicitly orient a component if the
scientific report uses a direction such as increasing productivity. The
orientation is a communication convention, not an additional statistical
estimate.

### More than one direction

With two orthonormal columns in a matrix $`V_2`$, the projection matrix
is $`P_2=V_2V_2^\top`$. It is symmetric and idempotent: $`P_2^2=P_2`$.
The fitted row vector is $`z_i^\top P_2`$, and the residual is
$`z_i^\top(I-P_2)`$. Rotating the two columns together by a two-by-two
orthogonal matrix $`Q`$ does not change their projector, because
$`V_2QQ^\top V_2^\top=V_2V_2^\top`$. This elementary result becomes
important when two eigenvalues are close and resampling changes the
orientation of the individual eigenvectors. Two plots can look rotated
while describing nearly the same plane.

In an agricultural experiment with five variables, a two-dimensional
display is a projection of a five-dimensional geometry, not an assertion
that only two biological processes exist. The distance between projected
observations cannot exceed the original Euclidean distance in the same
standardized space. Two points close together in the plotted plane may
differ in a third component. Conversely, if two observations are far
apart in the plane, they are at least that far apart in the full
processed space. This asymmetry helps the reader interpret visual
overlap: a projection may conceal separation, but it cannot create
larger Euclidean distances than existed in the full space. Scaling, an
altered axis aspect ratio or comparing independently fitted PCA plots
changes the conditions of that statement.

## Part III. Algebra: covariance, eigenvectors, SVD and reconstruction

### The constrained maximum

Let $`X`$ contain $`n`$ observations and $`p`$ measured responses.
Define $`Z`$ by subtracting the training means and, if appropriate,
dividing by nonzero scale factors. We assume here complete finite data,
ordinary unweighted centered linear PCA, and $`n>1`$. The sample
covariance matrix in processed coordinates is

``` math
S=\frac{1}{n-1}Z^\top Z.
```

It is symmetric and positive semidefinite: for every real vector $`a`$,
$`a^\top Sa=\|Za\|_2^2/(n-1)\geq 0`$. Therefore its eigenvalues are
nonnegative. A negative eigenvalue of appreciable size in a supposed
covariance matrix signals a computational or construction problem. Tiny
negative values may result from floating-point cancellation and should
be handled with numerical tolerances rather than interpreted
scientifically.

The score variance for a unit vector $`v`$ equals $`v^\top Sv`$. Without
a length constraint, multiplying $`v`$ by an arbitrarily large constant
would make the variance arbitrarily large. Impose $`v^\top v=1`$ and use
a Lagrange multiplier:

``` math
\mathcal L(v,\lambda)=v^\top Sv-\lambda(v^\top v-1).
```

The derivative with respect to $`v`$ is $`2Sv-2\lambda v`$. Setting it
to zero gives $`Sv=\lambda v`$. Multiplying by $`v^\top`$ shows that the
variance at a stationary direction equals its eigenvalue. To show which
stationary direction is the maximum, write a unit vector as
$`v=\sum_h a_h v_h`$, where the $`v_h`$ form an orthonormal eigenbasis.
Then

``` math
v^\top Sv=\sum_h \lambda_h a_h^2,\qquad \sum_h a_h^2=1.
```

This expression is a weighted average of the eigenvalues with
nonnegative weights. It cannot exceed the largest eigenvalue. Taking
$`a_1=1`$ achieves the maximum. The second direction maximizes the same
expression subject to orthogonality to the first; the subsequent
directions follow inductively. If the leading eigenvalue is repeated,
any unit vector in its eigenspace attains the same maximum. The
derivation explains nonuniqueness without invoking an algorithm failure.

![Figure 3. Sample variance as a function of rotation angle for G01’s
two standardized traits. Independent Python
reference.](figuresR02/03-rayleigh.svg)

Figure 3. Sample variance as a function of rotation angle for G01’s two
standardized traits. Independent Python reference.

### Eigenvalue decomposition and singular value decomposition

The spectral theorem gives $`S=V\Lambda V^\top`$, with orthonormal
columns in $`V`$ and diagonal $`\Lambda`$ sorted by decreasing
eigenvalue. The score matrix $`T=ZV`$ has sample covariance

``` math
\frac{T^\top T}{n-1}=V^\top SV=\Lambda.
```

Consequently scores on different components have zero sample covariance.
This is an exact algebraic statement. Zero covariance is not, in
general, independence; a curved relationship can produce uncorrelated
variables. Statistical independence follows from zero covariance only
under additional assumptions, such as an appropriate joint Gaussian
model. Do not infer that nutrient processes are independent merely
because their PCA scores are orthogonal.

The thin singular value decomposition writes $`Z=UDV^\top`$, where
$`U^\top U=I`$ for the retained singular directions, $`D`$ has
nonnegative singular values $`d_h`$, and the right singular vectors form
$`V`$. Substituting the decomposition into the definition of $`S`$ gives

``` math
S=V\frac{D^2}{n-1}V^\top,\qquad \lambda_h=\frac{d_h^2}{n-1},\qquad T=UD.
```

The two approaches therefore agree on the nonzero spectral subspace. An
SVD of the centered data is often computationally preferable to
explicitly forming a covariance matrix, especially with many columns or
poor conditioning. Forming $`Z^\top Z`$ squares the nonzero singular
values and therefore squares the two-norm condition number; small
directions may lose relative numerical accuracy. A practical check
compares subspaces and reconstruction, not arbitrary signs of
eigenvectors. Sorting, normalizing and comparing absolute inner products
is appropriate for isolated eigenvalues; for repeated eigenvalues it is
inappropriate to demand identical columns.

The number of positive eigenvalues is bounded by $`\min(n-1,p)`$ because
centering removes the constant direction in the observation dimension.
In the mean-level analysis of four treatments, for instance, the maximum
rank is three, even with fifty traits. If one trait is a linear
combination of others, the rank can be smaller still. Retaining a
numerically null direction does not provide an additional source of
variation. It can lead to divisions by small numbers in scores
standardized by eigenvalues, or to spurious claims that a
three-dimensional plot contains three informative directions.

\
`Z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g07``$``x``)`\
`S`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z``)`` ``/`` ``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z``)``-``1``)`\
`E`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``S``, symmetric ``=`` ``TRUE``)`\
`D`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``Z``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``E``$``values``, ``D``$``d``^``2``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z``)``-``1``)``, tolerance``=``1e-10``)``)``)`\
`T`` ``<-`` ``Z`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``E``$``vectors`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``T``)``-`[`diag`](https://rdrr.io/r/base/diag.html)`(``E``$``values``)``)``)`` ``<`` ``1e-10``)`\
`f07`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g07``$``x``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``5``)`\
[`pca_table`](https://wep69.github.io/pcaLab/reference/pca_table.md)`(``f07``, ``"eigenvalues"``)`

For G07, the independent reference eigenvalues are approximately
2.75347, 1.61476, 0.49965, 0.07477 and 0.05735. Their sum is five, as
expected for five nonconstant variables standardized with sample
standard deviations. The first two components explain about 87.36
percent of the total variation in the standardized nutrient matrix.
These numbers were computed using NumPy from the canonical CSV. Running
the R code locally should reproduce them to numerical precision in a
classical fit, but no R execution is claimed by this edition.

![Figure 4. Full G07 correlation-PCA spectrum. The horizontal line at
one is descriptive, not a significance threshold. Independent Python
reference.](figuresR02/04-scree.svg)

Figure 4. Full G07 correlation-PCA spectrum. The horizontal line at one
is descriptive, not a significance threshold. Independent Python
reference.

### Low-rank approximation and return to the measurement scale

A rank-$`k`$ approximation retains the first $`k`$ singular triplets:
$`\widehat Z_k=U_kD_kV_k^\top=T_kV_k^\top`$. It minimizes the squared
Frobenius distance to $`Z`$ over all matrices of rank at most $`k`$. For
an orthogonal projection the identity follows directly from decomposing
the sum of squared row lengths into projected and residual parts. The
full optimality among rank-constrained matrices follows from the
singular value approximation theorem. The squared error is

``` math
\|Z-\widehat Z_k\|_F^2=\sum_{h>k} d_h^2=(n-1)\sum_{h>k}\lambda_h.
```

The ratio of the error to $`\|Z\|_F^2`$ equals one minus the cumulative
proportion of variance explained. For G07, retaining two components
therefore leaves approximately 12.64 percent of the training squared
norm in residual directions. This is a training reconstruction measure,
not expected error for new plots. Increasing $`k`$ cannot increase
training reconstruction error; therefore selecting rank only by
minimizing this error chooses all available directions and defeats the
purpose of dimensionality reduction.

![Figure 5. Standardized training reconstruction error by retained rank
for G07. Independent Python
reference.](figuresR02/05-reconstruction.svg)

Figure 5. Standardized training reconstruction error by retained rank
for G07. Independent Python reference.

If preprocessing is affine, define the diagonal scale matrix
$`A=\operatorname{diag}(s_1,\ldots,s_p)`$ and the row mean vector
$`\mu^\top`$. Then $`Z=(X-\mathbf1\mu^\top)A^{-1}`$. The reconstructed
response matrix is $`\widehat X=\widehat ZA+\mathbf1\mu^\top`$. If a
nonlinear transformation was used before centering, the inverse
transformation must also be applied when valid. Inverting a fitted log
value yields a reconstruction in the original units, but not necessarily
the expectation of a random original-scale response. The inverse of an
average log response and the average original response are different
objects. These distinctions appear again in comparisons of treatment
profiles.

\
`ranks`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``Z``)``)`\
`err`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(``ranks``, ``function``(``k``)`` ``{`\
`  ``Vk`` ``<-`` ``E``$``vectors``[``,`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,drop``=``FALSE``]`\
`  `[`sum`](https://rdrr.io/r/base/sum.html)`(``(``Z``-``Z`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``Vk`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``Vk``)``)``^``2``)``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``Z``^``2``)`\
`}``, `[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`diff`](https://rdrr.io/r/base/diff.html)`(``err``)`` ``<=`` ``1e-12``)``)`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``rank``=``ranks``, relative_error``=``err``)`\
[`pca_teach_svd`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md)`(``)`\
[`pca_teach_reconstruction`](https://wep69.github.io/pcaLab/reference/pca_teach_reconstruction.md)`(``)`

For a new observation, retain the means, scale factors, column
identities and loadings of the training fit. The new row is transformed
with the training transformation, centered with the training mean and
divided by the training scale factors, then multiplied by the training
$`V_k`$. Re-estimating the scale on the new observations changes the
coordinate system. In prediction or monitoring, this is an especially
consequential error because it can remove precisely the shift one wants
to detect. When a future harvest season changes the average of a trait,
a frozen reference will express that change in the scores and possibly
the orthogonal residual. Refitting a new PCA to the future season
addresses a different descriptive question.

## Part IV. Preprocessing and choosing the appropriate model

### Units define the geometry

For centered covariance PCA a variable measured numerically in kilograms
can contribute much more variation than the same physical quantity
recorded in tonnes. Correlation PCA divides each nonconstant variable by
its sample standard deviation and gives every standardized column
variance one. The standardized matrix is unchanged if a variable is
multiplied by a positive constant and shifted by an additive constant,
because the same transformation is applied to its mean and standard
deviation. This invariance is useful for multi-unit agronomic responses.
It does not imply that standardization is always preferable. Two
measurements in the same physical unit may legitimately differ in
variation; equalizing their variance can remove information relevant to
the scientific question or amplify a low-variance measurement dominated
by noise.

![Figure 6. Effect of converting G01 yield from t/ha to kg/ha. The two
correlation-PCA bars agree; the covariance-PCA bars depend on units.
Independent Python reference.](figuresR02/06-scaling.svg)

Figure 6. Effect of converting G01 yield from t/ha to kg/ha. The two
correlation-PCA bars agree; the covariance-PCA bars depend on units.
Independent Python reference.

A common compromise is to use alternative scaling schemes as sensitivity
analyses, for example dividing centered measurements by a square root of
their standard deviations in Pareto scaling. Such choices change the
metric and should be motivated by how measurement variability,
reliability and scientific importance enter the question. Avoid using a
scaling method merely because it creates an attractive separation
between labelled treatments. If the method was selected after inspecting
labelled outcomes, the analysis has acquired a supervised selection
element and should be described as exploratory rather than as an
independent confirmation.

Figure 7 illustrates marginal soil correlations. Their magnitude does
not identify a causal mechanism or establish that a measurement is
replaceable.

![Figure 7. Marginal Pearson correlations of five synthetic G08 soil
variables. Independent Python
reference.](figuresR02/07-soil-correlation.svg)

Figure 7. Marginal Pearson correlations of five synthetic G08 soil
variables. Independent Python reference.

\
[`pca_doctor`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)`(``g01``$``x``, scale``=``TRUE``)`\
`original`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g01``$``x``, scale``=``TRUE``)`\
`converted`` ``<-`` ``g01``$``x`\
`converted``$``yield_t_ha`` ``<-`` ``1000`` ``*`` ``converted``$``yield_t_ha`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``converted``)``[``1``]`` ``<-`` ``"yield_kg_ha"`\
`f2`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``converted``, scale``=``TRUE``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``original``$``eigenvalues``-``f2``$``eigenvalues``)``)`` ``<`` ``1e-8``)`\
[`pca_teach_scaling`](https://wep69.github.io/pcaLab/reference/pca_teach_scaling.md)`(``g01``$``x``)`

### Missing observations, abnormal values and measurement models

Start by asking what a missing value means. An instrument malfunction, a
concentration below a detection limit, a plant that died, and an
unharvested plot are not exchangeable missing cells. An incomplete block
design is a missing combination of experimental units, not a missing
measurement in an otherwise observed row. Matrix-completion methods
estimate entries under structural assumptions and do not create
additional independent experimental units. Complete-case analysis
changes the active sample; it may change the scientific population if
missingness is related to outcomes. Describe the missingness mechanism,
the number and pattern of missing values, and the rationale for the
chosen analysis before inspecting the PCA plot.

A high score distance can identify an unusual legitimate genotype; a
large orthogonal distance can indicate atypical nutrient combinations,
measurement error or an omitted process. Classical PCA can itself be
affected by extreme observations. Investigate original records and
compare alternatives. Exclude observations only with documented
justification, preserving original data and sensitivity results.

### Method family selection

The unified API provides many model families, but the common object
class does not make their objectives identical. For ordinary complete
continuous data, begin with classical PCA. Weighted PCA defines a
row-weighted covariance and requires a clear interpretation of the
weights. Sparse PCA seeks interpretable directions with zeros or small
numbers of active variables and may sacrifice orthogonality or use
specialized variance accounting. Camacho et al.
([2020](#ref-Camacho2020)) and Camacho et al. ([2021](#ref-Camacho2021))
explain why ordinary deflation and variance conventions cannot simply be
transferred to sparse models. Rowwise contamination, cellwise
contamination and low-rank plus sparse additive decomposition are
distinct problems; the last formulation is associated with Candes et al.
([2011](#ref-Candes2011)). Use the dedicated tutorials rather than
expecting any one alternative to repair all three problems.

Probabilistic PCA, as formulated by Tipping and Bishop
([1999](#ref-TippingBishop1999)), describes a latent Gaussian model with
an isotropic residual covariance. A likelihood, missing-data strategy or
uncertainty assessment must follow the model assumptions. For binary
data a logistic or Bernoulli latent model is more natural than imposing
a continuous Gaussian reconstruction; for counts a generalized linear
model may use a Poisson or other suitable family, after reviewing
overdispersion and offsets. Nonlinear kernel PCA, introduced as an
eigenproblem in a feature space by Scholkopf et al.
([1998](#ref-Scholkopf1998)), preserves a different geometry from
ordinary linear PCA. Preimages in the original variables may not exist
or be unique. Do not interpret kernel coordinates using the ordinary
formula for correlations between original variables and eigenvectors.

Composition data require log-ratio coordinates and explicit treatment of
zeros and closures. A closed vector of proportions does not have
independent Euclidean components: changing one part changes the others.
Functional measurements are curves on a grid and require a choice of
inner product, discretization and possibly smoothing. Dynamic PCA based
on lagged rows represents temporal features, but overlapping lagged rows
are dependent. Multilevel PCA separates sources of within-unit and
between-unit variation. Multiblock PCA needs a scaling convention so a
block with many measured columns does not dominate purely because of
dimension. Streaming or incremental covariance estimation addresses
resource or update constraints, not a new biological estimand. For every
family, consult the package’s capabilities and its dedicated chapter
before choosing a tuning parameter or interpreting an output field.

## Part V. Retention, inference and diagnostic reasoning

### How many directions should be retained?

Dimensionality selection is a decision about the scientific use of the
representation. A scree plot asks where the spectrum falls off; the
cumulative variance rule asks how much training variation is retained;
parallel analysis compares observed eigenvalues with those from a
defined reference process; cross-validation assesses reconstruction or
predictive performance for held-out information; stability examines the
reproducibility of the estimated directions. These are different
targets. A criterion that is optimal for compressing measurements need
not be optimal for grouping genotypes or selecting traits. Horn
([1965](#ref-Horn1965)) is a historical source for parallel analysis,
while Saccenti and Camacho ([2015](#ref-SaccentiCamacho2015)) compares
approaches to component retention in PCA.

For standardized G07 data, retaining two components exceeds an 85
percent target but does not reach 90 percent. A 90 percent rule retains
three components. Neither choice is a significance statement. The
average eigenvalue is one when all variables have unit variance, so the
Kaiser rule retains axes above that average. It is not appropriate to
apply the same numerical threshold to a covariance PCA in arbitrary
units. A broken-stick reference distributes a fixed total variation over
ranked segments under its specified construction; it describes a
reference allocation, not a scientific prior that establishes a true
number of agronomic mechanisms.

\
`sel`` ``<-`` `[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``f07``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"scree"``,``"cumulative"``,``"kaiser"``,``"broken_stick"``)``,`\
`                 cumulative_threshold``=``.90``)`\
`sel``$``recommendations`\
[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``f07``, methods``=``"parallel"``, nperm``=``499``, seed``=``23``)``$``recommendations`

Rank selection must respect a validation boundary. Repeated rows of one
plot cannot be randomly assigned across folds for a new-plot
generalization target. Recompute preprocessing, PCA and tuning within
each training split. Generic validation utilities do not implement every
design-specific fold: construct explicit folds of independent units and
project held-out rows using the training fit. Report the fold design and
failures.

### What does a permutation test test?

A permutation null specifies which structure is broken and which
features are preserved. Independently shuffling columns can preserve
marginal distributions while destroying their aligned rowwise
relationships. Such a null is useful for testing the strength of
dependence in exchangeable independent rows of a standardized matrix. It
is not a universal test for the existence of any principal component,
since PCA will compute directions even for random noise. Nor does it
test whether a treatment changed a response vector. Testing a treatment
effect calls for an appropriate randomization or model-based null tied
to the experiment. Camargo ([2022](#ref-Camargo2022)) describes a
permutation-based framework for PCA structure; the exact implementation
and scope of
[`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md)
must be checked before applying a null to a new dataset.

For a statistic that increases with evidence against the null, a
conventional Monte Carlo p-value based on $`B`$ random permutations and
$`b`$ statistics at least as large as the observed statistic is
$`(b+1)/(B+1)`$, when the randomization scheme supports that
construction. With 999 permutations the smallest such value is 0.001;
with 19 it is 0.05. The calculation illustrates that an apparent zero
count is not proof of a zero probability. The test’s exchangeability
conditions, the definition of the statistic, the scope of multiplicity
correction and the random seed should accompany its output. If several
variables are examined against several components, a collection of
unadjusted tests may yield many chance findings even under the specified
null.

\
`# Teaching assumption: exchangeable independent rows, not field evidence.`\
[`pca_test`](https://wep69.github.io/pcaLab/reference/pca_test.md)`(``f07``, nperm``=``999``, seed``=``23``)`

### Score and orthogonal distances

For positive retained eigenvalues, a common descriptive score distance
is

``` math
SD_i=\left(\sum_{h=1}^k\frac{t_{ih}^2}{\lambda_h}\right)^{1/2},
```

and an orthogonal distance is $`OD_i=\|z_i^\top-t_i^\top V_k^\top\|_2`$.
The former measures distance from the reference center relative to
variation along the fitted axes; the latter measures departure from the
retained plane in processed measurement units. A large score distance
with small residual means the point lies far along a direction
represented by the model. A large residual with modest score distance
suggests a different structure in a discarded direction. Both large
values can occur for a sample that is unusual within and outside the
plane. A package cutoff based on a reference distribution is a
diagnostic aid; its calibration can depend on fitting, sample size,
distribution and the selected rank. The plot below deliberately shows
distances without a deletion boundary.

![Figure 8. Score and orthogonal distances for the contaminated
synthetic G10 matrix. Independent Python
reference.](figuresR02/08-diagnostics.svg)

Figure 8. Score and orthogonal distances for the contaminated synthetic
G10 matrix. Independent Python reference.

\
`g10`` ``<-`` ``get_case``(``"G10"``)`\
`f10`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g10``$``x``, scale``=``TRUE``, ncomp``=``2``)`\
[`pca_diagnose`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md)`(``f10``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` `[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``f10``,``"diagnostics"``)`

For the high-dimensional G12 matrix, there are only 32 observations and
80 variables. Centering implies at most 31 informative sample
eigenvalues. A large fraction of variance explained by the first few
directions is compatible with the data generator’s latent structure, but
the stability of those directions and the performance on unseen
observations must still be investigated. In high-dimensional settings,
incidental correlations can be large and variance estimates noisy.
Repeatedly tuning a sparse pattern against the same data may exaggerate
its reproducibility. A validation design with independent units and
comparisons with a classical SVD baseline is more informative than
counting how many methods yield the same number of components.

![Figure 9. G12 spectrum, with the maximum centered rank indicated.
Independent Python reference.](figuresR02/09-high-dimensional.svg)

Figure 9. G12 spectrum, with the maximum centered rank indicated.
Independent Python reference.

## Part VI. Experimental PCA: observations, profiles and designed effects

### The experimental unit comes first

Agricultural experiments supply information through randomization,
replication and blocking. A numerical matrix alone cannot determine the
experimental unit. A plant may be sampled from a plot receiving a
fertilizer dose; the plot, not the plant, is the unit to which the dose
is assigned. In a split-plot experiment the water regime may be assigned
to a whole plot while cultivars are assigned to subplots. Each effect
has a different randomization stratum. In repeated measurements, several
times from the same plot are not independent experimental units. A data
contract records the unit, block, treatment, time and response roles so
that subsequent calculations can be checked against these distinctions.

A principal component of individual responses is descriptive of the
distribution of individual measurements in the processed matrix. It does
not establish a treatment effect. A PCA of treatment means is
descriptive of contrasts among estimated or observed profiles. It does
not contain the same within-treatment variation. An ASCA decomposition
uses a design model to isolate a matrix of fitted effects. It is a
further estimand, in which preprocessing and sums of squares depend on
the experimental model. The tutorial review by Camacho et al.
([2026](#ref-Camacho2026)) provides a framework connecting design of
experiments to analysis of variance of multivariate data. These distinct
objects should not be presented as interchangeable calculations of the
same scientific result.

### Treatment means versus all replications: derivation

Let $`x_{gi}`$ be the vector of responses of the $`i`$th observation in
treatment group $`g`$, with $`n_g`$ observations. Denote by $`\bar x_g`$
the arithmetic group mean and by $`\bar x`$ the grand mean over all
$`N=\sum_g n_g`$ observations. Add and subtract the group mean:

``` math
x_{gi}-\bar x=(x_{gi}-\bar x_g)+(\bar x_g-\bar x).
```

Taking outer products and summing over observations eliminates the cross
terms because the sum of deviations within each group is zero. The total
scatter is

``` math
\begin{aligned}
\sum_g\sum_i(x_{gi}-\bar x)(x_{gi}-\bar x)^\top
&=\sum_g\sum_i(x_{gi}-\bar x_g)(x_{gi}-\bar x_g)^\top\\
&\quad+\sum_g n_g(\bar x_g-\bar x)(\bar x_g-\bar x)^\top.
\end{aligned}
```

Call these matrices $`W`$ and $`B`$. This is an exact decomposition of
scatter in the same raw or affinely processed geometry. It reveals why
individual PCA and a group-profile PCA can disagree even with completely
balanced replication. Individual covariance is proportional to $`W+B`$.
A covariance of the unweighted treatment means is proportional to the
between-profile scatter with each treatment equally represented. When
all groups have equal sample size, $`B`$ is a constant multiple of the
unweighted profile scatter. But the within-group term remains in
individual covariance, and its eigenvectors can differ from those of
$`B`$. In unbalanced groups, the weights $`n_g`$ further change the
relationship. If each analysis separately standardizes columns, the
scaling matrices also differ and the scatter decomposition must not be
read as an identity between the separately standardized covariance
matrices.

Suppose four treatments each have three observations. Treatment means
lie along a large positive association between yield and a nutrient
concentration, but within treatments plants differ in nutrient
concentration because of small-scale environmental variability. The mean
PCA emphasizes the contrast in average response; individual PCA also
includes the nutrient variability. A larger percentage of explained
variance from the mean PCA can be expected when within-group variation
is removed, but the percentage does not mean that more information from
the original experiment has been retained. The denominators are
different. It is incorrect to conclude that the mean analysis is better
because PC1 and PC2 explain a larger share of its own total variance.
Report the estimand and the number of active rows in addition to the
spectrum.

### A balanced and an incomplete block design

G02 comprises five treatments in six blocks. G03 removes five
observations from G02 to form a connected incomplete design. The
response variables are generic unitless fixtures. The figure shows
treatment incidence; it is not a spatial field map or proof of a
particular randomization. This distinction is important because layout
effects and covariance structure cannot be deduced from the labels
alone. The data support an illustrative additive block model and a
comparison of profiles, not an empirical fertilizer recommendation.

![Figure 10. Treatment-by-block incidence in G02 and G03. Zero indicates
an absent experimental row. Independent Python
reference.](figuresR02/10-incidence.svg)

Figure 10. Treatment-by-block incidence in G02 and G03. Zero indicates
an absent experimental row. Independent Python reference.

\
`make_rcbd`` ``<-`` ``function``(``g``)`` ``{`\
`  ``m`` ``<-`` ``g``$``data``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``,drop``=``FALSE``]`\
`  ``m``$``trt`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``m``$``trt``)`\
`  ``m``$``block`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``m``$``block``)`\
`  ``d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g``$``x``, observation_id``=``m``$``observation_id``, metadata``=``m``)`\
`  ``des`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, treatment``=``"trt"``, block``=``"block"``, design``=``"RCBD"``)`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(``d``=``d``, des``=``des``)`\
`}`\
`bal`` ``<-`` ``make_rcbd``(``g02``)`\
`unbal`` ``<-`` ``make_rcbd``(``g03``)`\
[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(``bal``$``des``)`\
[`pca_design_audit`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)`(``unbal``$``des``)`\
`fi`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``bal``$``d``, ``bal``$``des``, level``=``"individual"``, scale``=``TRUE``, ncomp``=``3``)`\
`fm`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``bal``$``d``, ``bal``$``des``, level``=``"means"``, scale``=``TRUE``, ncomp``=``3``)`\
[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``fi``)`\
[`pca_experiment_scores`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)`(``fm``)`\
[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``fi``, means``=``fm``)``, ncomp``=``2``)`

![Figure 11. Individual active scores of G02, with supplementary
treatment labels. Independent Python
reference.](figuresR02/11-individual-scores.svg)

Figure 11. Individual active scores of G02, with supplementary treatment
labels. Independent Python reference.

The original observation identifiers follow the response rows throughout
the contract. For an individual fit the active points represent plots.
For a means fit the active points represent five treatment profiles. The
latter may be highly compressed even when the plot-level geometry has
more structure. We can nevertheless project the original replications
into the coordinate system learned from the means. Such projections
answer how observations distribute around the treatment contrast space,
without allowing their deviations to change the fitted directions. This
may reveal overlap or observations outside the range of the active mean
points. Since the means’ standard deviations may be smaller than
plot-level standard deviations, the projected plot spread may be large.
It does not increase the training explained variance of the mean fit.

\
`pro`` ``<-`` `[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(``fm``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``pro``$``observations``)`\
`pro``$``score_centroids`\
`cent`` ``<-`` `[`pca_project_centroids`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)`(``fi``)`\
`cent``$``profiles`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`  `[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``fm``, view``=``"combined"``, links``=``TRUE``, labels``=``"profiles"``)`\
`  `[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``fi``, view``=``"combined"``, profile``=``"score_centroid"``)`\
`}`

![Figure 12. The same G02 observations projected into the frozen
mean-trained geometry; open diamonds are active means. Independent
Python reference.](figuresR02/12-means-projection.svg)

Figure 12. The same G02 observations projected into the frozen
mean-trained geometry; open diamonds are active means. Independent
Python reference.

For affine preprocessing with the same weights, the average of projected
observations equals the projection of the average. Write the projection
as $`L(x)=A(x-\mu)`$ with a fixed linear matrix $`A`$ and center
$`\mu`$. Then
$`\sum_i w_i L(x_i)/\sum_i w_i=L(\sum_i w_ix_i/\sum_iw_i)`$. This
identity does not hold generally when a log or square-root
transformation is applied first. For example, the mean of square roots
of four and sixteen equals three, whereas the square root of their mean
equals $`\sqrt{10}`$, about 3.162. The package therefore distinguishes a
projected original-scale mean from a score centroid. That distinction
should be visible in methods and figure legends, not hidden by labelling
both simply as treatment means.

### Weighted and model-adjusted means

A weighted profile $`\widetilde x_g=\sum_i w_{gi}x_{gi}/\sum_iw_{gi}`$
is a response summary within a group. A weighted PCA uses weights on
active rows when computing a covariance. These are separate operations.
The `weighted_means` level uses explicit within-group weights and then
fits classical PCA to profiles; it should not be described as general
observation-weighted PCA. The weights in G02 and G03 are illustrative
positive numbers, not inverse sampling variances. A real application
might choose area weights, sampling weights or precision weights under a
documented model, but these choices produce different interpretations.
The fact that a weight column exists does not justify its use.

\
`w`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(``g02``$``data``$``weight``, ``g02``$``data``$``observation_id``)`\
`fw`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``bal``$``d``, ``bal``$``des``, level``=``"weighted_means"``, weights``=``w``,`\
`                     scale``=``TRUE``, ncomp``=``3``)`\
[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``fi``, means``=``fm``, weighted``=``fw``)``, ncomp``=``2``)`

In a balanced complete block design, a treatment’s arithmetic mean
averages over the same set of blocks as every other treatment. In an
incomplete design the treatment means may average over different
subsets. If blocks influence the responses, the difference between
arithmetic means combines treatment contrast and block composition. For
each response $`j`$, a simple additive fixed-effects model writes
$`x_{gbj}=\mu_j+\tau_{gj}+\beta_{bj}+\varepsilon_{gbj}`$. Under an
estimable design, fit the model and predict each treatment at the same
block distribution. With equal marginal weights, the adjusted profile is
the mean of predictions over all blocks, with the treatment fixed. These
profiles are estimators based on the model, not invented observations of
missing plots. For a connected additive model, treatment contrasts are
estimable after appropriate identifiability constraints. A disconnected
design or confounding with another factor may prevent a contrast from
being estimated. No graphical procedure restores information that the
design lacks.

The reference calculation constructs a treatment-and-block indicator
matrix, fits ordinary least squares separately for the four responses
and averages the predicted values equally over the six block levels.
Figure 13 displays adjusted minus raw means. It shows that adjustment
can change different variables and treatments in different ways. It is
not a test of whether adjustment is needed, nor evidence that an
additive model is sufficient in a real trial. A model with
treatment-by-block interaction, heterogeneous variance or random effects
may require other estimands and a different marginalization. The choice
should be driven by the experimental question and model assumptions.
With fixed effects, block adjustment describes a common observed block
distribution; with random effects, marginal and conditional predictions
have different meanings and must be stated.

![Figure 13. Equal-block adjusted profiles minus arithmetic means in
G03. Independent least-squares reference, unitless
values.](figuresR02/13-adjustment.svg)

Figure 13. Equal-block adjusted profiles minus arithmetic means in G03.
Independent least-squares reference, unitless values.

\
`fu`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``unbal``$``d``, ``unbal``$``des``, level``=``"means"``, scale``=``TRUE``, ncomp``=``3``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``, quietly``=``TRUE``)``)`` ``{`\
`  ``adj`` ``<-`` `[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``unbal``$``d``, ``unbal``$``des``, formula``=``~``trt``+``block``,`\
`                           marginal_weights``=``"equal"``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``adj``$``means``)`\
`  ``fa`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``unbal``$``d``, ``unbal``$``des``, level``=``"adjusted_means"``,`\
`                      formula``=``~``trt``+``block``, marginal_weights``=``"equal"``,`\
`                      scale``=``TRUE``, ncomp``=``3``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``raw``=``fu``, adjusted``=``fa``)``, ncomp``=``2``)``)`\
`}`

Compare levels on identical source rows with
[`pca_compare_levels()`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md).
G02 and G03 have different source rows; direct comparison violates that
contract. Define an explicit common evaluation dataset instead, or
describe each fit with its own denominator.

### Beyond a profile PCA: factorial, split-plot and repeated designs

For a balanced two-factor experiment, write the response matrix as a
grand-mean matrix plus effects for factor A, factor B, interaction AB
and a residual matrix. In an orthogonal balanced design, appropriate
effect matrices have zero cross-products in the observation-space inner
product; sums of squared norms can be partitioned by effect. ASCA
applies a PCA to a chosen fitted effect matrix to interpret multivariate
patterns associated with that effect. In an unbalanced design, effect
matrices and their sum-of-squares interpretation depend on the model and
contrast convention. ASCA+ and repeated-measures variants address
particular formulations; the
[`pca_asca()`](https://wep69.github.io/pcaLab/reference/pca_asca.md)
engine choice must be reconciled with the actual model, design and
permutation capabilities. A treatment-level PCA is not an ASCA
significance test. The separation between fitted effect geometry and
residual geometry helps an agronomist decide which matrix deserves
interpretation.

\
`g04`` ``<-`` ``get_case``(``"G04"``)`\
`m4`` ``<-`` ``g04``$``data``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"N_level"``,``"water"``)``,drop``=``FALSE``]`\
`m4``$``N_level`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``m4``$``N_level``)``; ``m4``$``water`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``m4``$``water``)`\
`d4`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``g04``$``x``, observation_id``=``m4``$``observation_id``, metadata``=``m4``)`\
`des4`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d4``, treatment``=`[`c`](https://rdrr.io/r/base/c.html)`(``"N_level"``,``"water"``)``, design``=``"factorial"``,`\
`                   crossed``=`[`list`](https://rdrr.io/r/base/list.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"N_level"``,``"water"``)``)``)`\
`asca4`` ``<-`` `[`pca_asca`](https://wep69.github.io/pcaLab/reference/pca_asca.md)`(``d4``, formula``=``~``N_level``*``water``, design``=``des4``,`\
`                  ncomp``=``2``, nperm``=``0``, engine``=``"auto"``)`

Repeated measurements call for special attention to which differences a
covariance matrix represents. A large overall score gradient may be due
to changes through time, differences between plots, or both. Decomposing
each observation into its plot mean and its deviation from that plot
mean gives a starting point for within-between analysis. To explore a
trajectory, first fit a common geometry, project each occasion and
connect points in actual time order within the same plot. A line through
two observations says nothing about the unobserved path between them,
and a line across a missing time interval should be understood as
joining successive recorded values rather than interpolating a
physiological process. Independent trajectories must never be connected
just because the rows are adjacent in a spreadsheet.

![Figure 14. Repeated-measurement trajectories within each plot of G06,
using one classical standardized PCA. Independent Python
reference.](figuresR02/14-trajectories.svg)

Figure 14. Repeated-measurement trajectories within each plot of G06,
using one classical standardized PCA. Independent Python reference.

For G06 the simulated yield-like quantity at each occasion is a teaching
proxy rather than repeated harvest yield. The same plots share a latent
effect, so rows cannot be assumed independent for inference. G05
illustrates a whole-plot and subplot hierarchy: independent replication
of a water regime occurs at a different level from replication of a
cultivar comparison. A bootstrap of individual rows would break this
hierarchy. The experimental contract is the beginning of a statistical
analysis, not a substitute for checking which units are exchangeable.
The specialized design and bootstrap chapters develop those decisions in
detail.

## Part VII. Variable metrics: coefficients, correlations and captured variance

### Four quantities that are not interchangeable

A principal component is a linear combination of processed variables. In
the centered classical model the coefficient of variable $`j`$ in
component $`h`$ is $`v_{jh}`$, a coordinate of a unit eigenvector. The
coefficient tells how a change in the processed variable changes the
score when the other coordinates are held constant. Its magnitude is not
a regression coefficient measuring a causal effect, and its sign can
change with the orientation of the whole component. The vector norm
constraint implies $`\sum_j v_{jh}^2=1`$. The squared coefficient,
multiplied by one hundred, therefore defines a percentage contribution
to the direction:

``` math
C_{jh}=100v_{jh}^2.
```

For classical PCA, contributions sum to one hundred over variables
separately for each positive component. Some software uses proportions
rather than percentages; the current
[`pca_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)
interface uses percentages, while some legacy output fields use
proportions. Comparing a contribution of 0.25 with a displayed value of
25 without checking this convention can create a hundredfold reporting
error. The contribution formula relies on unit-length orthogonal
eigenvectors, so it must not be used uncritically for sparse
nonorthogonal directions, a rotation that changes covariance, or kernel
coordinates with no original-variable eigenvectors.

A second quantity is the covariance of a processed variable with a
unit-variance component score. Let $`t_h=Zv_h`$. Then
$`\operatorname{cov}(Z,t_h)=Sv_h=\lambda_h v_h`$. Dividing the score by
its standard deviation $`\sqrt{\lambda_h}`$ yields

``` math
\operatorname{cov}(Z_j,t_h/\sqrt{\lambda_h})=\sqrt{\lambda_h}v_{jh}.
```

This quantity has the units of the processed variable. Dividing by the
processed variable standard deviation $`s_j`$ gives its correlation with
the score:

``` math
r_{jh}=\frac{\sqrt{\lambda_h}v_{jh}}{s_j}.
```

The distinction disappears numerically for unit-variance processed
columns, but the concepts remain separate. In covariance PCA, a variable
can have a large coefficient and a different correlation because the
variability of its original coordinate enters the normalization. Never
compare correlation loadings with raw covariance loadings as though they
shared one scale. When $`s_j=0`$ the correlation is undefined, even if
an implementation retains a constant column in the matrix. When
$`\lambda_h=0`$ the component has no score variance and its correlation
is undefined. The current variable-metric function checks these
contracts rather than assigning a zero correlation to a degenerate
quantity.

![Figure 15. PC1 contributions in G07. The dashed line is the
equal-share reference for five variables, not a significance threshold.
Independent Python reference.](figuresR02/15-contribution.svg)

Figure 15. PC1 contributions in G07. The dashed line is the equal-share
reference for five variables, not a significance threshold. Independent
Python reference.

A third quantity, the squared correlation or variable cos², measures
representation of a variable on a specified component. With orthogonal
uncorrelated scores, the squared multiple correlation of a nonconstant
processed variable with the selected score axes is the sum of its
squared correlations over those axes. In the full positive-rank space
this sum equals one. In a selected two-axis plane it is generally
smaller; it is the communality for that plane. For example, a variable
may contribute strongly to a small third component but be poorly
represented by the first two axes. Dropping it because its arrow is
short in the first plane confuses representation with contribution. An
arrow may be short precisely because the variable expresses a distinct
process not shown in that projection.

A fourth quantity measures the share of variation captured by an entire
subspace. For a set of retained positive axes $`H`$, the captured
variance in coordinate $`j`$ is
$`a_{jH}=\sum_{h\in H}\lambda_h v_{jh}^2`$. Its sum over coordinates is
$`\sum_{h\in H}\lambda_h`$. Normalize by this sum to obtain the
percentage share of captured variance attributable to variable $`j`$.
This is not the same as the arithmetic mean of the per-axis
contributions, because the axes have different variances. It is also not
the communality, which divides the captured variance by the total
variance of variable $`j`$. A soil measurement may have high communality
because most of its own variation is represented, while another
measurement contributes more to the total captured variance because its
numeric scale is large. In correlation PCA with nonconstant
unit-variance columns, the subspace share is proportional to the
communality, but the normalization and interpretation still differ.

### Worked interpretation and an external response

In G07 there are five active nutrient concentrations. Yield is not
active. This choice makes the PCA a nutrient-geometry analysis rather
than a joint nutrient-and-yield analysis. The independent reference for
PC1 explains about 55.07 percent of total standardized nutrient
variation, and its coefficient magnitudes give the shares in Figure 15.
The unit correlation circle in Figure 16 shows the first two score
correlations; it represents the original standardized variables, not the
distribution of observations in the score plot. Every nonconstant
variable’s pair of correlations lies within or on the unit circle. A
variable arrow near the circumference is well represented by that plane,
whereas arrows close to the origin require caution about angular
interpretation.

![Figure 16. The G07 correlation circle in the first two components.
Independent Python reference.](figuresR02/16-correlations.svg)

Figure 16. The G07 correlation circle in the first two components.
Independent Python reference.

The angle between correlation arrows approximates the correlation
between variables when the selected plane captures nearly all of both
variables’ variance. The exact correlation includes the contributions
from omitted components. In a full orthogonal standardized
decomposition, $`\operatorname{cor}(Z_j,Z_l)=\sum_h r_{jh}r_{lh}`$.
Truncating that sum is an approximation, and the omitted term can change
its magnitude or sign. A visual angle between two short arrows is
particularly unreliable as a statement about the full variable
correlation. Likewise, positive and negative ends of an axis are not
good and bad categories unless the scientific target supplies a
defensible orientation and a decision rule.

\
`vm`` ``<-`` `[`pca_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)`(``f07``, components``=``1``:``2``)`\
`vm``$``axis`\
`vm``$``variable`\
[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f07``, components``=``1``:``2``, criterion``=``"contribution"``)`\
[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f07``, components``=``1``:``2``, criterion``=``"communality"``)`\
[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``f07``, components``=``1``:``2``, threshold``=``.90``)`\
[`cor`](https://rdrr.io/r/stats/cor.html)`(``g07``$``data``$``yield_t_ha``, ``f07``$``scores``[``,``1``:``2``,drop``=``FALSE``]``)`

The last calculation is a descriptive association between an external
outcome and scores from the active nutrient variables. It is not a
correlation estimated on independent validation data. If the
investigator wishes to choose nutrients based on their relationship to
yield, the objective has changed from unsupervised representation to
supervised variable selection. The chosen subset must be validated
against yield on data not used to choose it. If the objective remains to
summarize the nutrient matrix, a variable should not become active
merely because it correlates with yield. Consider its representation,
analytical precision, cost and agronomic significance alongside its
contribution. Redundancy based on pairwise correlation is a useful
screening aid, not a guarantee that a variable is replaceable under
every environment or treatment.

## Part VIII. Ovalles–Collins screening: the original rule and its extensions

### Reading the original criterion

The soil study of Ovalles and Collins ([1988](#ref-OvallesCollins1988))
proposed a selection criterion in its equation 2, on page 1432, to guide
interpretation of standardized principal components. The printed
expression divides 0.5 by the square root of the component eigenvalue.
The article also investigates collinearity and other analyses; its
criterion is a screening device rather than a calibrated statistical
test. The implementation in pcaLab uses the absolute unit eigenvector
coefficient to make the decision invariant to the arbitrary sign of the
principal direction. It confines the exact algebraic screening interface
to a centered classical correlation PCA with positive informative
components. The package’s sensitivity interval from 0.50 to 0.70 is an
extension of the original fixed value, not a historical claim about the
1988 paper.

For component $`h`$ with eigenvalue $`\lambda_h>0`$ and cutoff $`c`$,
define

``` math
SC_h(c)=\frac{c}{\sqrt{\lambda_h}},\qquad \text{select }j\text{ if } |v_{jh}|>SC_h(c).
```

The original cutoff corresponds to $`c=0.50`$. The strict inequality
matters. On unit-variance columns the condition is equivalent to
$`|r_{jh}|>c`$, because $`r_{jh}=\sqrt{\lambda_h}v_{jh}`$. Squaring the
nonnegative quantities gives $`v_{jh}^2>c^2/\lambda_h`$, or in
percentage contribution units,

``` math
C_{jh}>\frac{100c^2}{\lambda_h}.
```

These equivalent forms clarify what is held constant. The correlation
threshold is the same on all standardized axes, whereas the required
coefficient magnitude and contribution depend on the component variance.
A low-variance component may require an especially large coefficient to
pass the same correlation threshold. If the criterion were incorrectly
applied to a covariance fit without the variable standard deviation in
the correlation formula, its numerical meaning would change with units.
Therefore the exact package rule should not be treated as a universal
contribution criterion for other models.

### Numerical boundary example

Suppose a positive component has eigenvalue 2.00 in a standardized
matrix and a variable has eigenvector coefficient 0.40. Its contribution
is 16 percent, and the score correlation magnitude is
$`\sqrt{2}(0.40)\approx0.5657`$. For cutoff 0.50 the coefficient
threshold is about 0.3536, so the variable passes. For cutoff 0.60 it is
about 0.4243, so the variable fails. The critical cutoff is
$`c^*=0.5657`$. This means the variable is selected for cutoff values
below that critical magnitude and not selected at equality. It does not
mean there is a 56.57 percent probability that the variable is
important. In particular, taking a percentage of the sensitivity
interval describes the geometry of the rule and not a probability
distribution over scientifically plausible thresholds.

\
`lambda`` ``<-`` ``2``; ``coefficient`` ``<-`` ``.4`\
`cut`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``.50``,``.55``,``.60``,``.70``)`\
`threshold`` ``<-`` ``cut``/`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``lambda``)`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``cutoff``=``cut``, threshold``=``threshold``,`\
`           selected``=`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``coefficient``)``>``threshold``,`\
`           contribution``=``100``*``coefficient``^``2``,`\
`           required_contribution``=``100``*``cut``^``2``/``lambda``)`

The strict comparison is applied using unrounded numerical values. A
report may round a coefficient to two decimal places and a threshold to
the same two decimals, making them appear equal even when they differ
internally. Conversely, floating-point arithmetic may introduce minute
differences between the mathematically equivalent comparisons. A
near-boundary diagnostic flag should not be mistaken for a new
tolerance-based selection rule. When the decision is sensitive to
numerical rounding or to the chosen cutoff, show the margin and discuss
the instability rather than presenting a categorical claim of
importance.

### Sensitivity and persistence in the nutrient case

The independent G07 screening curve evaluates cutoff values over the
interval from 0.50 to 0.70 on the same fitted PCA. No new covariance
matrix is estimated when the cutoff changes. As the cutoff increases, a
previously selected variable may leave the set but an unselected
variable cannot enter. The critical value for a variable-axis pair is
the absolute score correlation under the standardized geometry. This
monotonic property is a useful audit: an increase in the count at a
larger cutoff would signal a different fit, an altered set of eligible
axes or a computational error.

![Figure 17. Number of G07 variables passing the strict rule over a
range of cutoffs, for the first three axes. Independent Python
reference.](figuresR02/17-oc-cutoffs.svg)

Figure 17. Number of G07 variables passing the strict rule over a range
of cutoffs, for the first three axes. Independent Python reference.

\
`oc50`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f07``, components``=``1``:``3``, cutoff``=``.50``)`\
`oc70`` ``<-`` `[`pca_ovalles_collins`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)`(``f07``, components``=``1``:``3``, cutoff``=``.70``)`\
`sens`` ``<-`` `[`pca_oc_sensitivity`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)`(``f07``, components``=``1``:``3``, step``=``.01``)`\
`oc50``$``axis`\
`oc70``$``axis`\
`sens``$``axis`\
`sens``$``component`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`  `[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f07``, type``=``"threshold"``, components``=``1``:``3``, cutoff``=``.50``)`\
`  `[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``f07``, type``=``"margin"``, components``=``1``:``3``, cutoff``=``.70``)`\
`}`

Persistent pairs pass at both endpoints; sensitive pairs pass at the
lower endpoint but not the upper one; never-selected pairs fail even at
the lower endpoint. A variable-level summary can pool over specified
components, but the resulting decision then refers to the rule across a
set of axes. It is possible for a variable to be persistent on one
component and sensitive or never selected on another. For a researcher
deciding which laboratory assays to retain, the list of any-axis
variables may be more relevant than the list for PC1 alone, provided the
chosen axes have a scientifically justified retention rule. Changing the
axes after seeing which variables pass is another selection step and
should be recorded.

Selection on a small component is not inherently unimportant; it may
represent a specific contrast with low overall variance. Conversely,
selection on PC1 may identify several redundant measurements of the same
broad gradient. Neither the cutoff rule nor the equal-share contribution
reference establishes whether a nutrient is deficient or sufficient. A
nutritional diagnosis requires a different framework with reference
populations, relationships with plant performance and relevant agronomic
standards. In a soil or nutritional survey, the cutoff is best used as a
reproducible summary of a specified PCA geometry, not as an automatic
recommendation to remove measurements. Bootstrap stability is introduced
next to assess how sensitive such a summary is to changes in sampled
units.

## Part IX. Bootstrap uncertainty and stable subspaces

### Define the sampling experiment before resampling

A bootstrap aims to approximate variation in an estimator under a stated
sampling model by repeatedly drawing data from a representation of the
empirical distribution. The estimand and the sampling unit determine
what is resampled. For independent exchangeable observations, a case
bootstrap draws rows with replacement. For treatment means under
independent replications within fixed treatment cells, a stratified
bootstrap draws within each cell to preserve its structure. For repeated
observations, resample complete units when those units are exchangeable
within the relevant strata. For a block bootstrap in a randomized block
experiment, resample complete blocks only when a population of
exchangeable blocks is the intended target. This last procedure does not
describe conditional inference given a fixed set of blocks. A
model-based residual or parametric bootstrap may be appropriate for a
different inferential target, but the current design-aware
case-bootstrap implementation does not make arbitrary model-based
schemes available through a generic switch.

The package requires explicit confirmation of exchangeability before
constructing a plan. This is a request for scientific reasoning, not a
checkbox that creates exchangeability. A plan can reject a design with
an unsupported nesting structure, too few units within a stratum or
repeated rows incorrectly declared independent. For a whole-plot scheme,
the available within-stratum replicate whole plots must be checked;
merely declaring a split-plot design does not guarantee that a supported
scheme is feasible. For G05 each water treatment has a single whole plot
in each block, so one cannot assume a whole-plot resampling scheme
within block and water strata is available. For G02 a complete-block
scheme is a defensible demonstration if the six blocks are regarded as
exchangeable draws from a hypothetical block population, but the small
number of blocks limits the diversity of distinct resamples. This is
explicitly a teaching assumption, not a claim that a real field trial
sampled blocks randomly from a regional population.

### Why refitting and alignment are different operations

Each bootstrap attempt must recompute the preprocessing and fitted
geometry for the relevant sampled data and aggregation level. Resampling
already calculated scores while holding the original loadings fixed
answers a conditional question about a frozen coordinate system, not the
sampling variability of the estimated PCA directions. Resampling plot
rows within a mean-trained geometry without rebuilding the means also
misses a source of variability. A design-aware plan stores the mapping
from sampled units to observations so the refit can reconstruct profiles
and maintain distinct identities for repeated copies. If a sampled
matrix is rank-deficient, a response becomes constant, an adjusted model
is unestimable or a backend fails, the attempt is part of the ledger.
Silently retrying until a target number of successful attempts is
reached changes the effective sampling distribution and obscures how
often a result cannot be estimated.

An eigenvector is determined only up to its sign even in an exact unique
eigendirection. A naive average of bootstrap coefficients can be nearly
zero when half the draws have a reversed sign. Matching directions
across a fit and a resample starts by comparing absolute inner products
of normalized vectors. An assignment maximizing the total correspondence
prevents two draw axes being matched to the same reference axis. For a
matched pair, multiply the draw vector and its scores by the sign of
their inner product with the reference vector. This procedure aligns
isolated directions without changing the underlying projection. Matching
does not resolve nonidentifiability: if two eigenvalues are close, the
directions can exchange or rotate substantially. A correspondence score
and a spectral gap criterion help identify attempts in which an
individual-axis summary is not defensible.

The following two-by-two calculation explains the issue. For a symmetric
block with initial diagonal eigenvalues $`a>b`$ and a small off-diagonal
perturbation $`\epsilon`$, the orientation of the largest eigenvector
changes by an angle $`\theta`$ satisfying

``` math
\tan(2\theta)=\frac{2\epsilon}{a-b}.
```

For a fixed nonzero perturbation, the angle grows as the gap shrinks.
When the two-by-two block is embedded in a larger matrix and is
separated from the remaining directions, the plane spanned by those two
vectors can remain exactly unchanged even while their individual
orientations vary. This example does not assert that arbitrary
perturbations preserve the leading plane; an external spectral gap at
its boundary matters too.

![Figure 18. Rotation of the leading direction in an illustrative
symmetric two-by-two block for a fixed off-diagonal perturbation of
0.05. Algebraic Python reference.](figuresR02/18-near-tie.svg)

Figure 18. Rotation of the leading direction in an illustrative
symmetric two-by-two block for a fixed off-diagonal perturbation of
0.05. Algebraic Python reference.

### Principal angles and Procrustes

For two $`k`$-dimensional subspaces in the same ambient coordinate
system with orthonormal bases $`V`$ and $`W`$, the singular values
$`\sigma_i`$ of $`V^\top W`$ lie between zero and one. Their inverse
cosines are the principal angles $`\theta_i`$. A rotation-invariant
overlap measure is $`k^{-1}\sum_i\sigma_i^2`$. If every singular value
is one, the subspaces coincide even if individual columns do not. If the
largest principal angle is large, at least one direction of the subspace
changes substantially. The difference of their orthogonal projectors has
squared Frobenius norm $`2k-2\sum_i\sigma_i^2`$. These formulas describe
subspaces of equal dimension and compatible coordinates; they do not
automatically reconcile different variable units, different active
variables or different observation sets.

Orthogonal Procrustes finds an orthogonal rotation of one basis to
minimize its Frobenius distance from the other. The classical solution
is associated with Schönemann ([1966](#ref-Schonemann1966)). Let
$`W^\top V=A\Sigma B^\top`$ be an SVD; a minimizing rotation is
$`Q=AB^\top`$. This aligns bases of subspaces, not necessarily
individual eigenvectors. If two eigenvalues are unequal, rotating their
axes jointly generally produces a nondiagonal covariance matrix of the
rotated scores. The rotated coordinates must not be relabelled as
separate spectral axes with the original eigenvalues attached. Use the
original spectral-order prefix for joint captured variance and
communalities when the boundary of that prefix is adequately separated.
A separated two-axis plane can have a stable variable representation
even when no single direction within it can be given a stable
interpretation. Fisher et al. ([2016](#ref-Fisher2016)) and its
[published correction](https://doi.org/10.1080/01621459.2016.1270064)
provide context for bootstrap PCA in large problems; the pcaLab
matching, gap and eligibility policies must be evaluated on their own
definitions.

\
`g11`` ``<-`` ``get_case``(``"G11"``)`\
`f11`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g11``$``x``, center``=``TRUE``, scale``=``FALSE``, ncomp``=``3``)`\
`plan11`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f11``, ``"iid"``, confirm``=``TRUE``)`\
`ctl`` ``<-`` `[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``workers``=``1L``, keep_projections``=``TRUE``)`\
`b11`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan11``, nboot``=``199``, seed``=``11``, control``=``ctl``)`\
`a11`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b11``, gap_tol``=``.05``, min_similarity``=``.7``, control``=``ctl``)`\
`m11`` ``<-`` `[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a11``, components``=``1``:``2``, min_valid``=``100``,`\
`                                 min_fraction``=``.80``)`\
`m11``$``axis`\
`m11``$``subspace`

G11 is a covariance fixture. Standardizing it would change the spectral
geometry and could alter the intended near-tie example. This example
deliberately uses covariance PCA, and the Ovalles–Collins function is
not applied to that fit. For a correlation-geometry simulation, use a
corresponding standardized fixture with a population correlation
structure defined in advance. The same caution applies to bootstrap
component labels: selecting a spectral prefix is not equivalent to
collecting a set of arbitrary individually matched axes.

### Conditional summaries, emission and coverage

Define $`B`$ attempted bootstrap draws, $`V`$ valid fits and $`E_h`$
draws eligible for axis $`h`$. These counts describe different events.
An eligible draw is a valid draw satisfying the axis-specific matching
and separation requirements. A valid fit can be ineligible for a
particular direction. If $`E_h`$ is adequate, a conditional percentile
interval uses the empirical quantiles of the metric in those eligible
draws. The nominal quantile levels, such as 0.025 and 0.975, describe
the quantile calculation. They do not guarantee that the resulting
interval has 95 percent repeated-sampling coverage, especially when
eligibility depends on the data or on the direction’s identifiability.

Consider 199 attempted draws, 190 valid fits, 150 individually eligible
draws and 120 draws in which a variable passes a cutoff. The conditional
selection frequency is $`120/150=0.8`$. The eligible fraction is
$`150/199\approx0.754`$, and the joint proportion of attempts eligible
and selected is $`120/199\approx0.603`$. Reporting only 80 percent hides
substantial uncertainty about whether the direction was eligible.
Reporting 60.3 percent as the selection frequency would silently treat
ineligible attempts as if they were negative decisions. Both quantities
can be useful if named correctly; neither is a posterior probability of
a biological effect or a p-value. When the eligibility fraction falls
below the configured minimum, a package summary may suppress the
interval while retaining descriptive counts. That is a limitation of the
available evidence, not proof that a nutrient is unimportant.

The independent pilot from benchmark 09A used 120 simulated datasets in
each of two Gaussian population structures and 199 resamples per
dataset. It illustrates coverage and emission rather than certifying the
package implementation. In the separated scenario, the conditional
coverage for the first-variable PC1 contribution was 108/120 or 90
percent. For the two-axis communality it was 113/120 or about 94.17
percent. In the near-tie scenario, only 114 of the 120 datasets produced
the PC1 contribution interval; 113 covered the target, which yields
conditional coverage of 99.12 percent but joint emission and coverage of
94.17 percent. For communality the coverage was 107/120, or about 89.17
percent. These observations show why nominal coverage cannot be claimed
from the interval construction alone and why evaluating only successful
summaries can be misleading. Sampling variability of the Monte Carlo
estimates is substantial at 120 datasets. Future calibration requires a
wider simulation grid, more independent datasets and an explicit
population estimand, including designs with dependence when that
inference is intended.

![Figure 19. Conditional coverage and joint emission-and-coverage
proportions from the independent 09A pilot; the nominal line is 0.95. No
pcaLab execution is represented.](figuresR02/19-coverage.svg)

Figure 19. Conditional coverage and joint emission-and-coverage
proportions from the independent 09A pilot; the nominal line is 0.95. No
pcaLab execution is represented.

\
`# Hypothetical exchangeable block population, not fixed-block inference.`\
`plan02`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``fm``, scheme``=``"block"``, confirm``=``TRUE``)`\
`b02`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``plan02``, nboot``=``199``, seed``=``42``, control``=``ctl``)`\
`a02`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b02``, control``=``ctl``)`\
`unc02`` ``<-`` `[`pca_boot_variable_metrics`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)`(``a02``, components``=``1``:``2``,`\
`                                 min_valid``=``100``, min_fraction``=``.80``)`\
`occ02`` ``<-`` `[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a02``, components``=``1``:``2``, cutoffs``=`[`c`](https://rdrr.io/r/base/c.html)`(``.50``,``.60``,``.70``)``,`\
`                    min_valid``=``100``, min_fraction``=``.80``)`\
`b02``$``ledger`\
`unc02``$``subspace`\
`occ02``$``axis`

These teaching recipes use a small number of attempts to keep the local
exercise manageable. For a scientific application, choose a number of
attempts based on the desired accuracy of Monte Carlo quantiles or
frequencies and the resource budget, and report actual successful and
eligible counts. Using seven parallel processes instead of one changes
the computational execution but should not change the target. Record the
seed, execution settings, package versions and the comparison of
sequential and parallel results; the benchmark runner prepared in 09A
provides a local protocol for that comparison. Do not claim speedup or
equivalence without executing it. Additional bootstrap draws improve
Monte Carlo accuracy under the same empirical resampling model, but they
do not repair a poor sampling model, unidentifiable directions or
inadequate field replication.

## Part X. Clustering on PCA coordinates

### The geometry is part of the grouping method

Clustering groups observations according to a specified representation
and dissimilarity. If all positive principal directions of an ordinary
standardized PCA are retained, Euclidean distance between observations
is preserved: for two processed rows $`z_i`$ and $`z_j`$, their
difference lies in the row space represented by the full positive-rank
right singular vectors. The squared norm of its coordinate
representation is therefore the squared norm of the original difference.
With a truncated representation the distance becomes
$`\sum_{h=1}^k(t_{ih}-t_{jh})^2`$, which can be smaller than the full
distance. This changes the clustering objective, not merely the
appearance of a figure. A small-variance direction can separate groups
even if omitting it changes the total reconstructed variation only
slightly. Conversely, a discarded noisy direction may make a truncated
representation more useful for a particular grouping task. Rank
selection for clustering should be evaluated as a substantive
sensitivity analysis.

K-means minimizes the sum of squared Euclidean distances between
observations and their assigned centroids for a specified number of
groups. The objective can have local minima, so repeated starts and a
seed are useful. PAM minimizes a dissimilarity objective around medoids
that correspond to actual observations; the centers have a different
interpretation. CLARA uses sampling to make medoid-based analysis more
scalable. Hierarchical clustering builds a nested hierarchy through
successive mergers and provides alternative cuts. Ward’s criterion
minimizes an increase in within-cluster sum of squares and is associated
with Euclidean geometry; it should not be mixed with arbitrary Manhattan
dissimilarities under the same variance interpretation. Single, complete
and average linkage have different behavior under chaining, elongated
shapes and local outliers. A dendrogram is not a phylogenetic tree or a
test of genetic distance unless such interpretations are supported by
the underlying measurements and method.

![Figure 20. Ward clustering of G09 on its first two standardized PCA
scores, with three requested groups. Independent SciPy
reference.](figuresR02/20-ward-scores.svg)

Figure 20. Ward clustering of G09 on its first two standardized PCA
scores, with three requested groups. Independent SciPy reference.

![Figure 21. Ward hierarchy for the same G09 score geometry. Independent
SciPy reference.](figuresR02/21-ward-tree.svg)

Figure 21. Ward hierarchy for the same G09 score geometry. Independent
SciPy reference.

Density-based grouping defines clusters using local density connectivity
and may identify unassigned observations as noise. Ester et al.
([1996](#ref-Ester1996)) introduces DBSCAN; HDBSCAN explores a
hierarchical density construction. A noise label is not an ordinary
cluster with a meaningful centroid, and two noise observations are not
automatically a co-clustered pair. The radius and minimum neighborhood
size depend on the scale and dimension of the representation, so an
epsilon chosen in two standardized score coordinates should not be
reused uncritically in five coordinates. Gaussian mixtures estimate a
probability model for the distribution with posterior
component-membership probabilities. Fuzzy c-means uses soft membership
values derived from a distance objective and a fuzzifier; these are not
posterior probabilities. An uncertain assignment under one model does
not establish uncertainty under another model or uncertainty due to
resampling.

\
`f09`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g09``$``x``, scale``=``TRUE``, ncomp``=``3``)`\
`c09`` ``<-`` `[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)`(``f09``, k``=``3``, dims``=``1``:``2``, linkage``=``"ward.D2"``)`\
[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``c09``)`\
`km09`` ``<-`` `[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)`(``f09``, k``=``3``, method``=``"kmeans"``, dims``=``1``:``2``,`\
`                              nstart``=``25``, seed``=``9``)`\
[`pca_cluster_evaluate`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)`(``f09``, method``=``"hclust"``, k_range``=``2``:``5``, B``=``0``,`\
`                     dims``=``1``:``2``, linkage``=``"ward.D2"``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"dbscan"``, quietly``=``TRUE``)``)`` ``{`\
`  ``# Illustrative sensitivity value, not an optimized epsilon.`\
`  `[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)`(``f09``, method``=``"dbscan"``, eps``=``.5``, minPts``=``5``, dims``=``1``:``2``)`\
`}`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``, quietly``=``TRUE``)``)`` ``{`\
`  `[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``f09``, k``=``3``, dims``=``1``:``2``, seed``=``9``)`\
`}`\
[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``f09``, k``=``3``, dims``=``1``:``2``, m``=``2``, seed``=``9``)`

### Validation with and without known classes

The silhouette coefficient described by Rousseeuw
([1987](#ref-Rousseeuw1987)) compares the average dissimilarity $`a_i`$
of an observation to other members of its assigned group with the
smallest average dissimilarity $`b_i`$ to another group. For a
non-singleton with a positive denominator,

``` math
s_i=\frac{b_i-a_i}{\max(a_i,b_i)}.
```

A value near one indicates that the point is substantially closer on
average to its own group than to the nearest other group; a value near
zero indicates ambiguity; a negative value indicates that another group
is closer on average. Singleton handling must be specified. The
independent example defines singleton silhouettes as zero, the usual
convention. A mean silhouette summarizes the partition in the chosen
dissimilarity; it can favor relatively compact well-separated groups and
does not establish the existence of a biological class. In G09 the
independent two-axis Ward partition has mean silhouette about 0.4291.
This value is a property of that synthetic representation and cut, not a
benchmark against another package or proof that three is optimal.

![Figure 22. Silhouettes sorted within the assigned groups of the G09
Ward partition. Dashed line marks their mean. Independent Python
reference.](figuresR02/22-silhouette.svg)

Figure 22. Silhouettes sorted within the assigned groups of the G09 Ward
partition. Dashed line marks their mean. Independent Python reference.

If true class labels are available from the simulation, they should not
enter the unsupervised fit, component selection or cut unless the
question explicitly concerns supervised selection. To compare two
partitions, a contingency table describes how observations are jointly
assigned. The adjusted Rand index, associated with Hubert and Arabie
([1985](#ref-HubertArabie1985)), adjusts pair agreement for chance under
a specified random-partition reference. A value of one denotes agreement
up to relabelling. Identical label numbers are not required, and
matching the numerical cluster labels directly can produce erroneous
agreement. Variation of information is another label-invariant partition
comparison based on entropies and mutual information; its units depend
on the log base. For empirical genotype studies, a cultivar label or a
known breeding group can be useful external information, but it is not
necessarily the correct ground truth for a phenotype-based grouping.
Report the external meaning and the conditions under which agreement is
interpreted.

### Stability and conditional coassociation

Stable clustering addresses how groups change under a declared
perturbation or resampling process. It differs from goodness of fit on
the original data and from agreement with known labels. In an
agricultural context, a group might be stable because one dominant
measurement overwhelms the remaining variables; this is a reason to
inspect the geometry, not a reason to assume a biological classification
is correct. Cluster-wise stability, including the use of Jaccard
similarities, is discussed by Hennig ([2007](#ref-Hennig2007)). A
Jaccard comparison between two groups uses the size of their
intersection divided by the size of their union; when resampled
observations are missing or duplicated, define the eligible common
identities before comparing. The matching of groups and the handling of
unassigned points affect the interpretation.

For a consensus matrix, let $`I_{ijb}`$ indicate that observations $`i`$
and $`j`$ are both present and eligible for a coassignment comparison on
draw $`b`$, and $`A_{ijb}`$ indicate that they share a group on that
draw. Define

``` math
\widehat p_{ij}=\frac{\sum_b I_{ijb}A_{ijb}}{\sum_b I_{ijb}}
```

when the denominator meets the declared minimum. A pair observed
together once and assigned to the same group has estimated coassociation
one but very little support. An unobserved pair does not have estimated
coassociation zero. Under the current package’s convention, noise is
excluded from jointly grouped comparisons, and conflicting labels for
repeated copies make membership unknown. Presence counts, jointly
grouped counts and conditional consensus must be examined together. A
matrix filled with unsupported ones or zeros is less informative than a
matrix displaying missing support explicitly. The following miniature
example permits the denominator to be checked by hand.

\
`parts`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``2``,``2``,``1``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``NA``,``2``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``,``2``)``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``parts``)`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"a"``,``"b"``,``"c"``)`\
`co`` ``<-`` `[`pca_cluster_consensus`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)`(``parts``, reference``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``)``, min_pair_count``=``2``)`\
`co``$``consensus_matrix`\
`co``$``grouped_counts`

Here a and b coassign on the first two attempts; b is missing on the
third and noise on the fourth. The eligible coassociation for that pair
equals one with support two, not four. The pair a and c is eligible on
every attempt and is never assigned together. A partition stability
analysis after refitting PCA must rebuild the geometry for each sample
and apply the chosen clustering method to the new representation. The
package’s bootstrap clustering uses spectral-order scores rather than
axes rotated for presentation. Euclidean methods are invariant to
orthogonal rotations of a fixed retained subspace; axis-dependent
methods and non-Euclidean metrics may not be. When the truncation
boundary is unstable, changes in group assignment may reflect changes in
the retained plane as well as the clustering algorithm. A conditional
consensus does not measure out-of-bag prediction strength.

\
`b09`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f09``,``"iid"``,confirm``=``TRUE``)``,`\
`                        nboot``=``199``, seed``=``9``, control``=``ctl``)`\
`cb09`` ``<-`` `[`pca_boot_cluster`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)`(``b09``, method``=``"hclust"``, k``=``3``, dims``=``1``:``2``,`\
`                         linkage``=``"ward.D2"``, min_pair_count``=``20``, control``=``ctl``)`\
`cb09``$``jaccard_summary`\
`cb09``$``agreement`\
`cb09``$``ledger`

## Part XI. Visualizations for interpretation and communication

### A figure must state which geometry it displays

A scientific score plot needs axis labels, a definition of active and
supplementary points, an explanation of the preprocessing, and a
retained-variance description when the classical geometry supports it.
Equal coordinate aspect ratio is important when visual distances or
angles are interpreted. Stretching one axis to fill a figure may make
separated profiles appear much more distinct or compress the apparent
within-treatment dispersion. When comparing individually fitted PCA
levels, label them as different coordinate systems rather than using
common axis names to suggest comparable scores. Where a frozen geometry
is shared, the same coordinate scales and group encodings can aid
comparison. The plotted percentage of variance should refer to the
active matrix used for fitting, not to supplementary observations
projected after estimation.

A biplot expresses an approximate matrix factorization; Gabriel
([1971](#ref-Gabriel1971)) is the classical reference. From
$`Z\approx U_kD_kV_k^\top`$, one can choose row coordinates
$`U_kD_k^\alpha`$ and column coordinates $`V_kD_k^{1-\alpha}`$ for a
parameter $`\alpha`$ between zero and one. Their matrix product
reconstructs the same retained approximation. Different factorizations
prioritize different aspects of the display. Not every biplot
implementation uses this scaling. In pcaLab’s three-dimensional biplot
family, the displayed variable vectors are unit eigenvectors multiplied
by an explicit display factor. That factor is not a correlation loading
and must be accounted for if interpreting the score-vector inner
product; do not read a displayed vector length as an absolute
contribution or use distances between arrows and observation points as a
statistical metric. The variable-only 3D family permits different
metrics and should be labelled with the chosen metric.

Three positive retained axes are required for meaningful
three-dimensional classical visualization. A PCA trained on three
centered group means has rank at most two, regardless of the number of
traits. When the third component is numerically null, a 3D
representation cannot reveal an additional independent direction.
Interactive rotation helps locate structure hidden by a static
perspective, but it can also exaggerate apparent separation through
changes in viewing angle. For publication, the three pairwise
projections of a common three-axis geometry are often more useful than a
single perspective screenshot. If the third axis was not used in a
cluster fit, the same labels in a PC1–PC3 panel are an annotation of
that fit, not a different three-axis clustering.

![Figure 23. Three pairwise projections of the same G09 score
coordinates, with labels from the two-axis Ward partition. Independent
Python reference.](figuresR02/23-three-projections.svg)

Figure 23. Three pairwise projections of the same G09 score coordinates,
with labels from the two-axis Ward partition. Independent Python
reference.

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`  ``style`` ``<-`` `[`pca_plot_style`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)`(``"double_column"``, dpi``=``600``)`\
`  `[`pca_plot_cluster`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)`(``c09``, type``=``"scores"``, style``=``style``)`\
`  `[`pca_plot_variable`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)`(``f07``, type``=``"heatmap"``, style``=``style``)`\
`  `[`pca_plot_oc`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)`(``occ02``, type``=``"frequency"``, style``=``style``)`\
`  ``panels`` ``<-`` `[`pca_plot_3d_static`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)`(`[`pca_3d_data`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)`(``f09``, type``=``"scores"``)``, style``=``style``)`\
`  ``out`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"pcalab-figures-"``)``; `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``out``)`\
`  ``p`` ``<-`` `[`pca_plot_experiment`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)`(``fm``, view``=``"combined"``, style``=``style``)`\
`  ``file`` ``<-`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out``,``"profiles.pdf"``)`\
`  `[`pca_export_figure`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)`(``p``,``file``,style``=``style``)`\
`  `[`pca_graphic_audit`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)`(``file``)`\
`}`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"plotly"``, quietly``=``TRUE``)``)`` ``{`\
`  `[`pca_plot_3d`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)`(``f09``, type``=``"scores"``)`\
`}`

A descriptive covariance ellipse is not a confidence region for a mean.
Its radius reflects an assumed content in the observed distribution
under the selected construction. A confidence region for a treatment
centroid would require a sampling model, uncertainty estimate and
appropriate scaling. Convex hulls outline the observed range and can be
strongly affected by sample size and extreme observations. Linking plot
scores to their displayed profile helps show associations, but these
links are not model residuals for adjusted means and should not be
interpreted as an error sum of squares. A legend must identify the roles
and a caption must identify the intended interpretation. Accessibility
also requires more than selecting a palette: use shape, labels and line
types where necessary, check contrast on the intended background, and
test the rendered figure at final physical size. An SVG or PDF can
contain embedded raster content, and file-header checks do not verify
fonts, accessibility, vector purity or offline rendering.

## Part XII. Applications, reproducible reporting and benchmark evidence

### Separate analysis state from a display choice

The Explorer and teaching laboratory provide different entry points. The
Explorer exposes a scientific analysis pipeline with explicit
confirmation of settings and optional analyses. The laboratory is
designed for teaching geometry, scaling, spectral ambiguity,
experimental aggregation and bootstrap reasoning with deterministic
examples. A click that changes the selected axis of a displayed plot
should not silently refit the PCA; changing the set of active variables
or preprocessing should change the analysis and therefore be recorded.
Application outputs remain exploratory until the analyst has checked the
data, design, model and diagnostic assumptions. The interfaces are
intended for local use, not anonymous public hosting. Optional
dependencies, web browser capabilities and resource limits affect
whether a particular figure or report can be generated.

\
`# Construction only: the calls do not launch a blocking local server.`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"shiny"``, quietly``=``TRUE``)`` ``&&`\
`    `[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly``=``TRUE``)``)`` ``{`\
`  ``explorer`` ``<-`` `[`pca_explorer_app`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)`(``run``=``FALSE``)`\
`  ``teaching`` ``<-`` `[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``run``=``FALSE``)`\
`}`\
[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``scenario``=``"mixed_units"``, standardize``=``TRUE``)`

A reproducible report is not just an attractive document. Its content
should be bound to a frozen analysis object, identify the version of the
package and backend, preserve the specification of the response matrix,
and report which optional steps succeeded or failed. It should
distinguish fitted results from graphical annotations and document any
table truncation. The report API organizes the results without silently
recomputing the PCA or bootstrap. Use the structured result tables for
complete numerical data rather than extracting rounded cells from a Word
or PDF file. If individual observations are omitted from tables,
identifiers may still appear in figures or metadata; omission is not
anonymization. Keep confidential data in controlled storage and inspect
a report before sharing it.

\
`settings`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``variables``=``g02``$``vars``, id``=``"observation_id"``, design``=``"RCBD"``,`\
`                 treatment``=``"trt"``, block``=``"block"``, level``=``"means"``,`\
`                 method``=``"classical"``, scale``=``TRUE``, ncomp``=``3``,`\
`                 cluster``=``"hclust"``, k``=``2``, cluster_dims``=``2``, bootstrap``=``FALSE``)`\
`result`` ``<-`` `[`pca_explorer_analyze`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)`(``g02``$``data``, settings``=``settings``)`\
`result``$``ledger`\
`report`` ``<-`` `[`pca_report_data`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)`(``result``, title``=``"Synthetic block-design PCA"``,`\
`                          profile``=``"scientific"``)`\
`destination`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``"pcalab-report-"``)``; `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``destination``)`\
[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``report``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``destination``,``"analysis.md"``)``,figures``=``FALSE``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"rmarkdown"``, quietly``=``TRUE``)`` ``&&`` ``rmarkdown``::`[`pandoc_available`](https://pkgs.rstudio.com/rmarkdown/reference/pandoc_available.html)`(``)``)`` ``{`\
`  `[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``report``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``destination``,``"analysis.html"``)``,figures``=``FALSE``)`\
`  `[`pca_report_render`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)`(``report``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``destination``,``"analysis.docx"``)``,figures``=``FALSE``)`\
`}`\
[`sessionInfo`](https://rdrr.io/r/utils/sessionInfo.html)`(``)`

PDF generation additionally requires the selected LaTeX engine and
packages. Interactive HTML requires an appropriate Plotly environment
and self-contained conversion support. A saved result object may contain
analysis data and should be reloaded only from trusted sources. For
archival reproduction, preserve the original CSV bytes as well as the
normalized data, the exact mapping of variable and identifier roles, the
analysis settings, random seeds, source version, scripts and session
information. Keep the exported figures and tables together with a
manifest so that a manuscript revision can identify precisely which
analysis supplied them. A reference report rendered from an independent
calculation demonstrates document conversion but does not demonstrate
that the R report wrapper executes correctly.

### What the benchmark can and cannot establish

The 09A infrastructure compares classical reference calculations with
independent algorithms and prepares comparisons to established R
packages. The main geometric tests should compare eigenvalues with
harmonized covariance conventions, projection operators for tied or
nearly tied eigenvalues, reconstruction errors and score distances. If
one package uses a denominator $`n`$ and another uses $`n-1`$, their
eigenvalues can differ by a known factor while their geometry is
otherwise identical. Requiring equal signs for eigenvectors would reject
mathematically equivalent fits. Requiring equal individual eigenvectors
within an exactly tied subspace would also be inappropriate. Report
tolerances relative to numerical scale and explicitly inspect any
near-zero axes. Reproduce a base R
[`prcomp()`](https://rdrr.io/r/stats/prcomp.html) reference with
matching centering and scaling before moving to optional alternatives.

The independent Python pilot is evidence about those calculations and
synthetic scenarios; it is not a benchmark of pcaLab runtime or a
certification of its estimators. Timing must be measured under declared
hardware, software, thread and parallel-process settings. Separate time
spent in setup, fitting, output construction and serialization if the
scientific workflow depends on them. Object sizes are not peak memory
usage. Repeat timing measurements and report their distribution rather
than selecting only the fastest run. A method that computes only a few
approximate components should not be compared to an exact complete
decomposition without specifying the rank and accuracy target.
Similarly, a method designed for incomplete or non-Gaussian data solves
a different estimation problem from ordinary complete-matrix SVD.
Method-specific comparisons should use their relevant objective and
assumptions. Novelty claims need a literature review and direct
evidence, not the existence of an integrated software interface.

## Part XIII. Five end-to-end workflows and practice problems

The following workflows tie the separate ideas together. The recipes
reuse objects created in earlier parts, so run the chapter sequentially
or use the accompanying script. Each workflow has an explicit scientific
question, active data, method and interpretation boundary. For a thesis
or manuscript, expand the corresponding specialized chapter and replace
teaching assumptions with the actual sampling and design records. The
synthetic values must not be used as experimental results. The
independent numerical references supplied with this edition are
comparison targets for local validation, not outputs of the R package.

### Workflow 1. Comparing experimental levels

Question: does the plot-level covariance geometry differ from the
geometry of the five treatment means? Start with the G02 block contract.
Fit the individual model and the arithmetic-means model using three
retained components, with separate sample standardization. Inspect each
full spectrum and explain that the active matrices differ. Compare their
induced score subspaces on the common original observations using two
retained coordinates. Project plot replications into the mean-trained
geometry and project group centroids into the individual geometry,
without refitting. The interpretation concerns descriptive
between-profile and plot-level variation. It does not test a treatment
effect. If a reader asks which treatment is significantly superior in
yield, return to a response-specific model and contrasts rather than
assigning significance to a score plot.

\
[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``fi``, means``=``fm``, weighted``=``fw``)``, ncomp``=``2``)`\
[`pca_project_replicates`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)`(``fm``)``$``observations`\
[`pca_project_centroids`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)`(``fi``)``$``profiles`

### Workflow 2. Incomplete blocks and model-adjusted profiles

Question: are observed treatment profiles sensitive to the composition
of the blocks in which each treatment was observed? Use G03, explicitly
audit the missing treatment-by-block cells, and fit an additive
treatment-and-block model per response. Verify the rank of the design
matrix and evaluate estimability. With a common target of equal marginal
block weights, compare arithmetic and adjusted profiles. The independent
reference predicts each treatment at all six block levels and averages
the predictions. A missing plot is not filled in as an observed
replicate. The resulting profile is a model-based summary and must be
labelled accordingly. If residual diagnostics suggest nonadditivity or
the design does not support a desired contrast, the simple model is not
a sufficient basis for scientific interpretation.

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"emmeans"``, quietly``=``TRUE``)``)`` ``{`\
`  ``adj`` ``<-`` `[`pca_adjusted_means`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)`(``unbal``$``d``,``unbal``$``des``,``~``trt``+``block``,`\
`                           marginal_weights``=``"equal"``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``adj``$``means``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_compare_levels`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``arithmetic``=``fu``,adjusted``=``fa``)``,ncomp``=``2``)``)`\
`}`

### Workflow 3. Screening measurements with uncertainty

Question: which nutrient concentrations characterize the retained
correlation-PCA directions, and how sensitive are the decisions? Fit G07
with all five nutrient concentrations active and yield supplementary.
Choose the spectral prefix using a declared retention rule and inspect
representation on each axis. Apply the original Ovalles–Collins cutoff,
then the range of cutoffs, then bootstrap the same estimator under a
teaching iid assumption. Report the selection frequency alongside its
eligibility denominator, the deterministic margin and any unresolved
spectral ties. Preserve the set of measurements whose representation is
poor on the selected plane rather than calling them unimportant. Include
measurement cost, independent predictive utility and domain knowledge in
any actual decision to reduce the number of nutrient assays.

\
`p07`` ``<-`` `[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f07``,``"iid"``,confirm``=``TRUE``)`\
`b07`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(``p07``,nboot``=``199``,seed``=``70``,control``=``ctl``)`\
`a07`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b07``,control``=``ctl``)`\
`bo07`` ``<-`` `[`pca_boot_oc`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)`(``a07``,components``=``1``:``2``,min_valid``=``100``,min_fraction``=``.80``)`\
`bo07``$``axis`\
[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f07``,components``=``1``:``2``,criterion``=``"persistence"``)`

### Workflow 4. Characterizing and evaluating groups

Question: are synthetic response profiles grouped consistently under a
defined score representation? Use G09 with its known labels held back
from the fit. Estimate a standardized PCA, specify two score dimensions
and three clusters as an illustrative starting candidate, then examine
sensitivity to the retained dimensions, clustering method and cluster
number. Evaluate silhouettes in the actual clustering geometry. Assess
cluster-wise stability by rebuilding the PCA and grouping on each
bootstrap sample. Use known simulated labels only as external
evaluation, not as a target to optimize retrospectively without
disclosure. Compare the support of each consensus pair and the
proportion of valid attempts. A stable group of synthetic profiles is
not a real class of cultivars.

\
[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``c09``)`\
[`pca_cluster_compare`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)`(``f09``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"kmeans"``,``"hclust"``)``, k``=``3``, dims``=``1``:``2``)`\
`# Labels are arbitrary: inspect the contingency table, not equal label numbers.`\
[`table`](https://rdrr.io/r/base/table.html)`(``assigned``=``c09``$``cluster``, known``=``g09``$``data``$``truth``)`\
`cb09``$``agreement`\
`cb09``$``jaccard_summary`

### Workflow 5. Publication-ready analysis and a reproducibility ledger

Question: can another analyst recover exactly the estimates and figures
supporting the scientific interpretation? Preserve the canonical CSV,
registry, data-contract specification and script. Run the chosen
analysis, inspect its ledger and save trusted local results. Export
figures at the physical size required by the target journal and check
their rendered legibility. Generate a report from the stored analysis
rather than recomputing a random bootstrap silently during conversion.
Record optional steps that failed or were omitted. The report must
describe the active observations and variables, model, scale, retained
rank, cluster input geometry, sampling units and uncertainty
denominators as appropriate. Use the independent benchmark as a
numerical reference, not as a claim of runtime validation.

\
[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``result``, `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``destination``,``"trusted_local_result.rds"``)``)`\
[`writeLines`](https://rdrr.io/r/base/writeLines.html)`(`[`capture.output`](https://rdrr.io/r/utils/capture.output.html)`(`[`sessionInfo`](https://rdrr.io/r/utils/sessionInfo.html)`(``)``)``, `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``destination``,``"session.txt"``)``)`\
[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(``settings``$``variables``,`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``destination``,``"active_variables.csv"``)``,row.names``=``FALSE``)`\
`# The report object retains tables not all visible in a formatted document.`\
[`names`](https://rdrr.io/r/base/names.html)`(``report``$``tables``)`

### Practice problems

1.  **Projection and reconstruction.** Use the four centered
    observations of Part II. Calculate the two eigenvalues and the
    proportion of variance explained by the largest eigenvalue. Find the
    projection of the first row onto the first direction and its squared
    residual length.
2.  **Experimental estimands.** In a balanced design with three
    treatments and five replications per treatment, a researcher has
    seven active variables. Determine the maximum centered rank of the
    means PCA and of the individual PCA. Explain why a larger cumulative
    variance percentage from the means PCA cannot establish superiority.
3.  **Screening and representation.** In a correlation PCA, an isolated
    positive component has eigenvalue 1.44 and a variable coefficient of
    0.50. Calculate the correlation loading, the contribution percentage
    and its screening decision at cutoffs 0.50, 0.60 and 0.70. Explain
    the role of equality.
4.  **Bootstrap denominators.** A bootstrap has 500 attempts, 450 valid
    fits, 375 eligible matches for an axis and 300 eligible selections
    for one variable. Calculate the conditional selection frequency and
    the eligible fraction. For a separate study with 100 independent
    datasets, intervals are emitted for 90 datasets and 84 cover the
    truth. Calculate conditional coverage and joint
    emission-and-coverage.
5.  **Coassociation and geometric invariance.** Two observations share a
    cluster on three of four jointly grouped attempts, are jointly
    present but one is noise in two further attempts, and are not
    jointly present in the remaining four attempts. Determine the
    conditional coassociation and the support. Explain why changing the
    sign of PC1 cannot change their Euclidean distance and why omitting
    PC3 can change it.

### Solutions and checks

1.  The matrix has diagonal $`10/3`$ and off-diagonal $`8/3`$, so the
    eigenvalues are $`(10+8)/3=6`$ and $`(10-8)/3=2/3`$. The leading
    share is $`6/(20/3)=0.90`$. The first row has score $`-3/\sqrt{2}`$
    on the positive diagonal direction. Its reconstructed row is
    $`(-1.5,-1.5)`$. The residual is $`(-0.5,0.5)`$ and its squared norm
    is 0.50. All other residuals have the same squared norm in this
    small example, giving total squared reconstruction error two.
2.  The active means matrix has three rows, so its centered rank is at
    most two. The individual matrix has fifteen rows and seven columns,
    so its centered rank is at most seven. Both bounds require
    sufficient linear independence to be attained. The percentage uses a
    different total variation at each level; the mean geometry omits
    within-treatment scatter and can also use different scale factors.
    Therefore a larger share does not compare predictive accuracy or
    retention of original plot-level variation.
3.  The correlation loading equals $`\sqrt{1.44}(0.50)=0.60`$. The
    percentage contribution is $`100(0.50)^2=25`$. At cutoff 0.50 the
    threshold is $`0.50/1.20\approx0.4167`$, so the coefficient passes.
    At cutoff 0.60 the threshold equals 0.50 and the strict comparison
    fails in exact arithmetic; it also fails at 0.70. A near-boundary
    numerical flag may be appropriate, but rounding should not change
    the theoretical rule. This example assumes the coefficient is part
    of a valid normalized correlation-PCA eigenvector.
4.  The frequency conditional on eligibility is $`300/375=0.80`$. The
    eligible fraction over attempts is $`375/500=0.75`$; the fraction
    over valid fits is $`375/450\approx0.8333`$ and answers a different
    question. For the interval study, conditional coverage is
    $`84/90\approx0.9333`$ while joint emission and coverage is
    $`84/100=0.84`$. The emission rate is 0.90, and the product of the
    emission rate and conditional coverage equals the joint proportion.
    None of these calculations demonstrates calibrated coverage for
    other scenarios.
5.  The coassociation is $`3/4=0.75`$ with jointly grouped support four.
    Six attempts have both observations present, but the two with noise
    are not eligible for the specified comparison. Four attempts lack
    joint presence. Reversing a component changes the sign of both
    scores, leaving their squared difference unchanged. Removing PC3
    removes its nonnegative squared-difference term from the Euclidean
    distance. Consequently a truncated-space cluster fit need not agree
    with a full-space one.

## Appendix. Navigation through the forty tutorials

- **01** [PCA Foundations: Rotation, Eigenvalues, Eigenvectors, SVD, and
  Reconstruction](https://wep69.github.io/pcaLab/articles/v01-foundations-eigen-svd-and-reconstruction.md)
- **02** [Classical PCA in Practice: Preprocessing, Scores, Loadings,
  Biplots, Prediction, and Supplementary
  Information](https://wep69.github.io/pcaLab/articles/v02-classical-preprocessing-interpretation.md)
- **03** [How Many Components? Dimensionality, Permutation Inference,
  Bootstrap, and
  Stability](https://wep69.github.io/pcaLab/articles/v03-dimension-inference-bootstrap-stability.md)
- **04** [Difficult Observations: Diagnostics, ROBPCA, Cellwise PCA,
  Sparse PCA, and
  RPCA](https://wep69.github.io/pcaLab/articles/v04-diagnostics-robust-sparse-rpca.md)
- **05** [Incomplete and High-Dimensional Data: NIPALS, EM, PPCA,
  Bayesian, Shrinkage, and Randomized
  PCA](https://wep69.github.io/pcaLab/articles/v05-missing-probabilistic-high-dimensional.md)
- **06** [Beyond Ordinary Euclidean PCA: Kernel, Nonlinear, Logistic,
  GLM, Compositional, Functional, Dynamic, and Multilevel
  PCA](https://wep69.github.io/pcaLab/articles/v06-nonlinear-generalized-special-geometries.md)
- **07** [Structured PCA: ASCA, Multiblock Integration, and Incremental
  Workflows](https://wep69.github.io/pcaLab/articles/v07-structured-experimental-streaming-pca.md)
- **08** [Exploration and Communication: Tours, Publication-Ready
  Figures, Tables, and Reproducible
  Reports](https://wep69.github.io/pcaLab/articles/v08-tours-publication-reporting.md)
- **09** [Choosing the Right PCA: Method Comparison, Failure Modes,
  State of the Art, and
  Validation](https://wep69.github.io/pcaLab/articles/v09-method-choice-limitations-validation.md)
- **10** [Teaching PCA with pcaLab: From Visual Rotation to Advanced
  Component
  Reasoning](https://wep69.github.io/pcaLab/articles/v10-teaching-lab-course-sequence.md)
- **11** [Clustering on PCA
  Scores](https://wep69.github.io/pcaLab/articles/v11-clustering.md)
- **12** [Data contracts, identifiers and experimental
  metadata](https://wep69.github.io/pcaLab/articles/v12-data-contracts.md)
- **13** [Experimental design, units and
  exchangeability](https://wep69.github.io/pcaLab/articles/v13-design-contracts.md)
- **14** [Individual PCA and observed treatment
  profiles](https://wep69.github.io/pcaLab/articles/v14-observations-and-means.md)
- **15** [Model-adjusted means and incomplete
  blocks](https://wep69.github.io/pcaLab/articles/v15-adjusted-profiles.md)
- **16** [ASCA and within-between experimental
  decomposition](https://wep69.github.io/pcaLab/articles/v16-effect-decomposition.md)
- **17** [Frozen projections, centroids and comparable
  levels](https://wep69.github.io/pcaLab/articles/v17-supplementary-projections.md)
- **18** [Dimensionality selection and validation
  leakage](https://wep69.github.io/pcaLab/articles/v18-dimension-selection.md)
- **19** [Permutation inference and variable
  associations](https://wep69.github.io/pcaLab/articles/v19-permutation-inference.md)
- **20** [Eigenvectors, correlations and contribution
  geometry](https://wep69.github.io/pcaLab/articles/v20-variable-geometry.md)
- **21** [Ovalles-Collins screening and cutoff
  sensitivity](https://wep69.github.io/pcaLab/articles/v21-ovalles-collins.md)
- **22** [Variable ranking, redundancy and
  consensus](https://wep69.github.io/pcaLab/articles/v22-ranking-and-redundancy.md)
- **23** [Design-aware bootstrap plans and sampling
  maps](https://wep69.github.io/pcaLab/articles/v23-design-bootstrap.md)
- **24** [Optimal alignment, Procrustes and spectral
  ambiguity](https://wep69.github.io/pcaLab/articles/v24-alignment-and-subspaces.md)
- **25** [Bootstrap intervals for contributions and
  communalities](https://wep69.github.io/pcaLab/articles/v25-bootstrap-variable-uncertainty.md)
- **26** [Bootstrap Ovalles-Collins frequencies and
  margins](https://wep69.github.io/pcaLab/articles/v26-bootstrap-oc.md)
- **27** [Hierarchical clustering and geometry of
  distances](https://wep69.github.io/pcaLab/articles/v27-hierarchical-clustering.md)
- **28** [Partition and density clustering with
  noise](https://wep69.github.io/pcaLab/articles/v28-partition-density-clustering.md)
- **29** [Gaussian mixtures and fuzzy
  membership](https://wep69.github.io/pcaLab/articles/v29-soft-clustering.md)
- **30** [Cluster validation and candidate
  comparison](https://wep69.github.io/pcaLab/articles/v30-cluster-validation.md)
- **31** [Bootstrap clustering stability and
  coassociation](https://wep69.github.io/pcaLab/articles/v31-cluster-bootstrap-consensus.md)
- **32** [Scientific figures for experimental
  scores](https://wep69.github.io/pcaLab/articles/v32-experimental-graphics.md)
- **33** [Cluster figures, membership and consensus
  maps](https://wep69.github.io/pcaLab/articles/v33-cluster-graphics.md)
- **34** [Contribution, communality and ranking
  figures](https://wep69.github.io/pcaLab/articles/v34-variable-graphics.md)
- **35** [Ovalles-Collins graphics and selection
  trajectories](https://wep69.github.io/pcaLab/articles/v35-oc-graphics.md)
- **36** [Interactive three-dimensional PCA and
  projections](https://wep69.github.io/pcaLab/articles/v36-interactive-3d.md)
- **37** [Editorial styles, export and graphical
  audit](https://wep69.github.io/pcaLab/articles/v37-editorial-export.md)
- **38** [Explorer and interactive agronomy
  laboratory](https://wep69.github.io/pcaLab/articles/v38-explorer-and-teaching.md)
- **39** [Reproducible reports and benchmark
  evidence](https://wep69.github.io/pcaLab/articles/v39-scientific-reports-benchmarks.md)

### Public API crosswalk

The primary chapters in the R01 ownership registry are listed below.
This is an index, not evidence of execution of every function. Each
exported function has its own Rd help topic and documented examples.

| Primary chapter | Public functions (consult the individual help page) |
|----|----|
| [v01](https://wep69.github.io/pcaLab/articles/v01-foundations-eigen-svd-and-reconstruction.md) | [`pca_reconstruct()`](https://wep69.github.io/pcaLab/reference/pca_reconstruct.md), [`pca_teach_rotation()`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md), [`pca_teach_variance()`](https://wep69.github.io/pcaLab/reference/pca_teach_variance.md), [`pca_teach_eigen()`](https://wep69.github.io/pcaLab/reference/pca_teach_eigen.md), [`pca_teach_svd()`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md), [`pca_teach_reconstruction()`](https://wep69.github.io/pcaLab/reference/pca_teach_reconstruction.md) |
| [v02](https://wep69.github.io/pcaLab/articles/v02-classical-preprocessing-interpretation.md) | [`pca_fit()`](https://wep69.github.io/pcaLab/reference/pca_fit.md), [`pca_teach_scores()`](https://wep69.github.io/pcaLab/reference/pca_teach_scores.md), [`pca_teach_loadings()`](https://wep69.github.io/pcaLab/reference/pca_teach_loadings.md), [`pca_teach_scaling()`](https://wep69.github.io/pcaLab/reference/pca_teach_scaling.md), [`pca_teach_biplot()`](https://wep69.github.io/pcaLab/reference/pca_teach_biplot.md) |
| [v03](https://wep69.github.io/pcaLab/articles/v03-dimension-inference-bootstrap-stability.md) | [`pca_teach_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_teach_ncomp.md) |
| [v04](https://wep69.github.io/pcaLab/articles/v04-diagnostics-robust-sparse-rpca.md) | [`pca_diagnose()`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md) |
| [v07](https://wep69.github.io/pcaLab/articles/v07-structured-experimental-streaming-pca.md) | [`pca_multiblock()`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md), [`pca_incremental_init()`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md), [`pca_incremental_update()`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md), [`pca_incremental_finalize()`](https://wep69.github.io/pcaLab/reference/pca_incremental_finalize.md) |
| [v12](https://wep69.github.io/pcaLab/articles/v12-data-contracts.md) | [`pca_preprocess()`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md), [`pca_doctor()`](https://wep69.github.io/pcaLab/reference/pca_doctor.md), [`pca_data()`](https://wep69.github.io/pcaLab/reference/pca_data.md), [`pca_validate_data()`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md) |
| [v13](https://wep69.github.io/pcaLab/articles/v13-design-contracts.md) | [`pca_design()`](https://wep69.github.io/pcaLab/reference/pca_design.md), [`pca_validate_design()`](https://wep69.github.io/pcaLab/reference/pca_validate_design.md), [`pca_design_audit()`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md), [`pca_object_audit()`](https://wep69.github.io/pcaLab/reference/pca_object_audit.md), [`pca_upgrade_fit()`](https://wep69.github.io/pcaLab/reference/pca_upgrade_fit.md), [`pca_attach_design()`](https://wep69.github.io/pcaLab/reference/pca_attach_design.md) |
| [v14](https://wep69.github.io/pcaLab/articles/v14-observations-and-means.md) | [`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md), [`pca_experiment_scores()`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md), [`pca_aggregate()`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md) |
| [v15](https://wep69.github.io/pcaLab/articles/v15-adjusted-profiles.md) | [`pca_adjusted_means()`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md) |
| [v16](https://wep69.github.io/pcaLab/articles/v16-effect-decomposition.md) | [`pca_asca()`](https://wep69.github.io/pcaLab/reference/pca_asca.md), [`pca_within_between()`](https://wep69.github.io/pcaLab/reference/pca_within_between.md), [`pca_asca_scores()`](https://wep69.github.io/pcaLab/reference/pca_asca_scores.md) |
| [v17](https://wep69.github.io/pcaLab/articles/v17-supplementary-projections.md) | [`pca_group()`](https://wep69.github.io/pcaLab/reference/pca_group.md), [`pca_supplementary()`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md), [`pca_project_replicates()`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md), [`pca_project_centroids()`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md), [`pca_compare_levels()`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md) |
| [v18](https://wep69.github.io/pcaLab/articles/v18-dimension-selection.md) | [`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md), [`pca_parallel()`](https://wep69.github.io/pcaLab/reference/pca_parallel.md), [`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md), [`pca_broken_stick()`](https://wep69.github.io/pcaLab/reference/pca_broken_stick.md) |
| [v19](https://wep69.github.io/pcaLab/articles/v19-permutation-inference.md) | [`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md), [`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md), [`pca_stability()`](https://wep69.github.io/pcaLab/reference/pca_stability.md), [`pca_associate()`](https://wep69.github.io/pcaLab/reference/pca_associate.md) |
| [v20](https://wep69.github.io/pcaLab/articles/v20-variable-geometry.md) | [`pca_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md) |
| [v21](https://wep69.github.io/pcaLab/articles/v21-ovalles-collins.md) | [`pca_ovalles_collins()`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md), [`pca_oc_sensitivity()`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md) |
| [v22](https://wep69.github.io/pcaLab/articles/v22-ranking-and-redundancy.md) | [`pca_variable_rank()`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md), [`pca_variable_redundancy()`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md), [`pca_variable_consensus()`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md) |
| [v23](https://wep69.github.io/pcaLab/articles/v23-design-bootstrap.md) | [`pca_boot_plan()`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md), [`pca_boot_sample()`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md), [`pca_boot_design()`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md), [`pca_boot_control()`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md) |
| [v24](https://wep69.github.io/pcaLab/articles/v24-alignment-and-subspaces.md) | [`pca_align_draw()`](https://wep69.github.io/pcaLab/reference/pca_align_draw.md), [`pca_boot_align()`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md) |
| [v25](https://wep69.github.io/pcaLab/articles/v25-bootstrap-variable-uncertainty.md) | [`pca_boot_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md) |
| [v26](https://wep69.github.io/pcaLab/articles/v26-bootstrap-oc.md) | [`pca_boot_oc()`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md) |
| [v27](https://wep69.github.io/pcaLab/articles/v27-hierarchical-clustering.md) | [`pca_cluster()`](https://wep69.github.io/pcaLab/reference/pca_cluster.md), [`pca_cluster_boundary()`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md), [`pca_cluster_labels()`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md), [`pca_cluster_hierarchical()`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md) |
| [v28](https://wep69.github.io/pcaLab/articles/v28-partition-density-clustering.md) | [`pca_cluster_partition()`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md), [`pca_cluster_density()`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md) |
| [v29](https://wep69.github.io/pcaLab/articles/v29-soft-clustering.md) | [`pca_cluster_probabilistic()`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md), [`pca_cluster_fuzzy()`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md) |
| [v30](https://wep69.github.io/pcaLab/articles/v30-cluster-validation.md) | [`pca_cluster_compare()`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md), [`pca_cluster_evaluate()`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md), [`pca_cluster_report()`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md), [`pca_cluster_validate()`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md), [`pca_cluster_grid()`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md) |
| [v31](https://wep69.github.io/pcaLab/articles/v31-cluster-bootstrap-consensus.md) | [`pca_cluster_stability()`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md), [`pca_boot_cluster()`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md), [`pca_cluster_consensus()`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md) |
| [v32](https://wep69.github.io/pcaLab/articles/v32-experimental-graphics.md) | [`pca_experiment_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md), [`pca_plot_experiment()`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md), [`pca_plot_experiment_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md) |
| [v33](https://wep69.github.io/pcaLab/articles/v33-cluster-graphics.md) | [`pca_cluster_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md), [`pca_plot_cluster()`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md), [`pca_plot_cluster_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md) |
| [v34](https://wep69.github.io/pcaLab/articles/v34-variable-graphics.md) | [`pca_variable_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md), [`pca_plot_variable()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md), [`pca_plot_variable_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable_compare.md) |
| [v35](https://wep69.github.io/pcaLab/articles/v35-oc-graphics.md) | [`pca_oc_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md), [`pca_plot_oc()`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md), [`pca_plot_oc_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md) |
| [v36](https://wep69.github.io/pcaLab/articles/v36-interactive-3d.md) | [`pca_3d_data()`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md), [`pca_plot_3d()`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md), [`pca_plot_3d_static()`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md) |
| [v37](https://wep69.github.io/pcaLab/articles/v37-editorial-export.md) | [`pca_plot()`](https://wep69.github.io/pcaLab/reference/pca_plot.md), [`pca_export_plot()`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md), [`pca_theme_publication()`](https://wep69.github.io/pcaLab/reference/pca_theme_publication.md), [`pca_tour()`](https://wep69.github.io/pcaLab/reference/pca_tour.md), [`pca_tour_compare()`](https://wep69.github.io/pcaLab/reference/pca_tour_compare.md), [`pca_plot_style()`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md), [`pca_plot_palette()`](https://wep69.github.io/pcaLab/reference/pca_plot_palette.md), [`pca_style_plot()`](https://wep69.github.io/pcaLab/reference/pca_style_plot.md), [`pca_export_figure()`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md), [`pca_export_batch()`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md), [`pca_graphic_audit()`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md) |
| [v38](https://wep69.github.io/pcaLab/articles/v38-explorer-and-teaching.md) | [`pca_teach_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md), [`pca_explorer_analyze()`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md), [`pca_explorer_app()`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md), [`pca_teach_lab_data()`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md), [`pca_teach_lab_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md) |
| [v39](https://wep69.github.io/pcaLab/articles/v39-scientific-reports-benchmarks.md) | [`pca_compare()`](https://wep69.github.io/pcaLab/reference/pca_compare.md), [`pca_table()`](https://wep69.github.io/pcaLab/reference/pca_table.md), [`pca_report()`](https://wep69.github.io/pcaLab/reference/pca_report.md), [`pca_export_table()`](https://wep69.github.io/pcaLab/reference/pca_export_table.md), [`pca_simulate()`](https://wep69.github.io/pcaLab/reference/pca_simulate.md), [`pca_example_agronomy()`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md), [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md), [`pca_report_data()`](https://wep69.github.io/pcaLab/reference/pca_report_data.md), [`pca_report_render()`](https://wep69.github.io/pcaLab/reference/pca_report_render.md) |

## References

Bro, Rasmus, and Age K. Smilde. 2014. “Principal Component Analysis.”
*Analytical Methods* 6 (9): 2812–31.
<https://doi.org/10.1039/C3AY41907J>.

Camacho, José, Jokin Ezenarro, Daniel Schorn-García, and Johan A.
Westerhuis. 2026. “From Design of Experiments to Analysis of Variance of
Multivariate Data: A Tutorial Review on ANOVA Simultaneous Component
Analysis.” *Journal of Chemometrics* 40 (6): e70151.
<https://doi.org/10.1002/cem.70151>.

Camacho, Jose, Age K. Smilde, Edoardo Saccenti, and Johan A. Westerhuis.
2020. “All Sparse PCA Models Are Wrong, but Some Are Useful. Part i:
Computation of Scores, Residuals and Explained Variance.” *Chemometrics
and Intelligent Laboratory Systems* 196: 103907.
<https://doi.org/10.1016/j.chemolab.2019.103907>.

Camacho, Jose, Age K. Smilde, Edoardo Saccenti, Johan A. Westerhuis, and
Rasmus Bro. 2021. “All Sparse PCA Models Are Wrong, but Some Are Useful.
Part II: Limitations and Problems of Deflation.” *Chemometrics and
Intelligent Laboratory Systems* 208: 104212.
<https://doi.org/10.1016/j.chemolab.2020.104212>.

Camargo, Arley. 2022. “PCAtest: Testing the Statistical Significance of
Principal Component Analysis in r.” *PeerJ* 10: e12967.
<https://doi.org/10.7717/peerj.12967>.

Candes, Emmanuel J., Xiaodong Li, Yi Ma, and John Wright. 2011. “Robust
Principal Component Analysis?” *Journal of the ACM* 58 (3): 1–37.
<https://doi.org/10.1145/1970392.1970395>.

Ester, Martin, Hans-Peter Kriegel, Jörg Sander, and Xiaowei Xu. 1996. “A
Density-Based Algorithm for Discovering Clusters in Large Spatial
Databases with Noise.” *Proceedings of the Second International
Conference on Knowledge Discovery and Data Mining*, 226–31.

Fisher, Aaron, Brian Caffo, Brian Schwartz, and Vadim Zipunnikov. 2016.
“Fast, Exact Bootstrap Principal Component Analysis for p \> 1 Million.”
*Journal of the American Statistical Association* 111 (514): 846–60.
<https://doi.org/10.1080/01621459.2015.1062383>.

Gabriel, K. Ruben. 1971. “The Biplot Graphic Display of Matrices with
Application to Principal Component Analysis.” *Biometrika* 58 (3):
453–67. <https://doi.org/10.1093/biomet/58.3.453>.

Hennig, Christian. 2007. “Cluster-Wise Assessment of Cluster Stability.”
*Computational Statistics and Data Analysis* 52 (1): 258–71.
<https://doi.org/10.1016/j.csda.2006.11.025>.

Horn, John L. 1965. “A Rationale and Test for the Number of Factors in
Factor Analysis.” *Psychometrika* 30: 179–85.
<https://doi.org/10.1007/BF02289447>.

Hotelling, Harold. 1933. “Analysis of a Complex of Statistical Variables
into Principal Components.” *Journal of Educational Psychology* 24 (6):
417–41. <https://doi.org/10.1037/h0071325>.

Hubert, Lawrence, and Phipps Arabie. 1985. “Comparing Partitions.”
*Journal of Classification* 2: 193–218.
<https://doi.org/10.1007/BF01908075>.

Jolliffe, Ian T., and Jorge Cadima. 2016. “Principal Component Analysis:
A Review and Recent Developments.” *Philosophical Transactions of the
Royal Society A* 374: 20150202.
<https://doi.org/10.1098/rsta.2015.0202>.

Ovalles, F. A., and M. E. Collins. 1988. “Variability of Northwest
Florida Soils by Principal Component Analysis.” *Soil Science Society of
America Journal* 52 (5): 1430–35.
<https://doi.org/10.2136/sssaj1988.03615995005200050042x>.

Pearson, Karl. 1901. “On Lines and Planes of Closest Fit to Systems of
Points in Space.” *The London, Edinburgh, and Dublin Philosophical
Magazine and Journal of Science* 2 (11): 559–72.
<https://doi.org/10.1080/14786440109462720>.

Rousseeuw, Peter J. 1987. “Silhouettes: A Graphical Aid to the
Interpretation and Validation of Cluster Analysis.” *Journal of
Computational and Applied Mathematics* 20: 53–65.
<https://doi.org/10.1016/0377-0427(87)90125-7>.

Saccenti, Edoardo, and Jose Camacho. 2015. “Determining the Number of
Components in Principal Components Analysis: A Comparison of
Statistical, Crossvalidation and Approximated Methods.” *Chemometrics
and Intelligent Laboratory Systems* 149: 99–116.
<https://doi.org/10.1016/j.chemolab.2015.10.006>.

Scholkopf, Bernhard, Alexander Smola, and Klaus-Robert Muller. 1998.
“Nonlinear Component Analysis as a Kernel Eigenvalue Problem.” *Neural
Computation* 10 (5): 1299–319.
<https://doi.org/10.1162/089976698300017467>.

Schönemann, Peter H. 1966. “A Generalized Solution of the Orthogonal
Procrustes Problem.” *Psychometrika* 31: 1–10.
<https://doi.org/10.1007/BF02289451>.

Tipping, Michael E., and Christopher M. Bishop. 1999. “Probabilistic
Principal Component Analysis.” *Journal of the Royal Statistical
Society: Series B (Statistical Methodology)* 61 (3): 611–22.
<https://doi.org/10.1111/1467-9868.00196>.
