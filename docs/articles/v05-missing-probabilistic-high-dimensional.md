# Incomplete and High-Dimensional Data: NIPALS, EM, PPCA, Bayesian, Shrinkage, and Randomized PCA

**Reading edition for pcaLab 0.8.0.9008.** The chapter contains
mathematical derivations, synthetic registry datasets, independent
numerical reference figures and R recipes. All R examples are
intentionally unevaluated. No R package output, performance measurement,
or runtime validation is claimed. The original infographic is a
conceptual summary; the five additional figures are independent
calculations and explicitly labeled.

![Original infographic for v05, preserved from
09D.](figures09D/pcaLab_05.svg)

Original infographic for v05, preserved from 09D.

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

## Part I. Incomplete and high-dimensional measurements

Agricultural datasets can be incomplete for many reasons. An assay may
be below a detection limit, a sensor may stop recording, or a
measurement may be deliberately omitted because of cost. A field plot
may be absent altogether. These situations have different implications
for the statistical analysis. The absence of a response cell is not
necessarily equivalent to the absence of an experimental unit. Moreover,
a high-dimensional dataset may contain hundreds of correlated
measurements on only a few dozen samples. The ordinary sample covariance
is then rank deficient, and its eigenvalues can be noisy. This chapter
treats incomplete matrices, probabilistic latent models, regularized
covariance estimation and computational approximation as distinct
problems. They may occur together, but their solutions do not have
interchangeable assumptions.

The classical geometric foundation is developed in Jolliffe and Cadima
([2016](#ref-JolliffeCadima2016)). Probabilistic PCA has a distinct
latent-variable interpretation described by Tipping and Bishop
([1999](#ref-TippingBishop1999)). The package provides several engines
with a common fitted-object interface, but the interface does not
guarantee that each returned field has the same statistical meaning. A
numerical procedure that produces a complete matrix may still provide a
biased representation if missingness depends on the unobserved response.
A fast algorithm may accurately approximate a poor covariance estimate.
A regularized covariance estimator may improve numerical conditioning
without identifying an additional independent score direction. The
purpose of this chapter is to distinguish these cases, specify the
corresponding assumptions, and show how to evaluate their consequences.

### Learning objectives and examples

The reader will distinguish patterns and mechanisms of missingness,
derive the alternating least-squares updates for a missing-cell
component, understand iterative low-rank completion and its limitations,
derive the Gaussian PPCA model and posterior coordinates, distinguish
Bayesian and point-estimate methods, and examine the rank and
conditioning of high-dimensional covariance matrices. Three worked cases
use controlled missing cells in G07, an explicit Gaussian latent model
and G12 with 32 observations and 80 variables. G01 provides a
low-dimensional reference for exact matrix calculations. All datasets
are synthetic. The numerical figures are independent Python
calculations; none is presented as output of an unexecuted R engine.

## Part II. Missingness and the statistical target

### Audit the pattern before choosing an algorithm

Let $`M_{ij}=1`$ if cell $`(i,j)`$ is observed and zero otherwise. The
observed proportion is $`\sum M_{ij}/(np)`$. That single proportion is
not sufficient for selecting a method. Two matrices may both have ten
percent missing entries, yet one may have isolated random cells and the
other may lack an entire trait for every observation from one
laboratory. The latter pattern can make a relationship unidentifiable
without external assumptions or overlapping observations. Entirely
missing columns provide no information for estimating their means,
scales or correlations. Entirely missing rows provide no observed
coordinates for determining their latent scores. Even partial overlap
may be too weak to identify the desired low-dimensional structure.

Missing completely at random (MCAR) describes a mechanism in which the
probability of observation does not depend on observed or unobserved
values. Missing at random (MAR) allows that probability to depend on
observed data, conditional on the model. Missing not at random (MNAR)
allows dependence on unobserved values even after conditioning on
observed information. These are assumptions about the joint distribution
of measurements and their observation indicators. They cannot be
established simply by drawing a missingness heatmap. A detection limit
is a censoring mechanism, not ordinary random cell deletion. A missing
plot in an incomplete block design affects the experimental estimand and
should be treated through the design and model for the responses. Do not
manufacture a plot-level record by applying an imputation method for
incomplete multivariate rows.

Complete-case analysis can be reasonable when the proportion of
discarded units is small, the target remains appropriate and the
required missingness assumptions are defensible. Under independent cell
missingness with probability $`q`$, the probability that all $`p`$
values in a row are observed is $`(1-q)^p`$. At $`q=0.05`$ and $`p=80`$,
this probability is about 0.0165. Thus deleting all incomplete rows can
be extremely wasteful in wide data. This calculation is an illustration,
not a statement that cells are independent in actual field datasets.
Patterns linked to particular assays or treatment groups deserve
explicit investigation before using any completion algorithm.

### Observed-cell loss and alternating updates

For a rank-one factorization with score vector $`t`$ and coefficient
vector $`v`$, consider the observed-cell squared-error objective

``` math
L(t,v)=\sum_{i=1}^{n}\sum_{j=1}^{p}M_{ij}(z_{ij}-t_iv_j)^2.
```

With $`t`$ fixed, each coefficient can be updated independently.
Differentiating the objective with respect to $`v_j`$ yields

``` math
v_j=\frac{\sum_i M_{ij}t_iz_{ij}}{\sum_i M_{ij}t_i^2},
```

provided the denominator is positive. With the coefficients fixed,
differentiation with respect to $`t_i`$ gives

``` math
t_i=\frac{\sum_j M_{ij}v_jz_{ij}}{\sum_j M_{ij}v_j^2}.
```

The factorization is invariant to multiplying one factor by a nonzero
constant and dividing the other by the same constant. A normalization
convention is required. The pcaLab NIPALS engine iterates component-wise
coefficient and score updates using available entries, normalizes the
coefficient vector and deflates observed residuals. On complete data
these operations have familiar connections with SVD. With missing
entries the effective weighting differs across cells, and separate
deflation steps do not automatically yield the ordinary complete-data
variance partition. Convergence, denominators and missing patterns
matter. The package records component iteration counts; examine these
and the actual residual geometry rather than assuming that the method
converged merely because it returned an object.

A rank-$`k`$ observed-cell objective can have multiple stationary
points. Nonconvexity and weak overlap can make initialization important.
Fitting one component at a time is not necessarily the global minimizer
for the joint rank-$`k`$ loss. Even an exact observed-cell minimizer
does not establish accurate recovery of missing values; several
candidate matrices can agree with the observed entries. The validity of
a low-rank assumption is scientific and statistical, not guaranteed by
optimization.

### Iterative low-rank completion

A second approach initializes missing processed values, computes a
truncated SVD of the completed matrix, replaces only missing cells by
their reconstructed values, and repeats. Write $`P_M`$ for the operator
retaining observed entries and $`P_{1-M}`$ for its complement. If
$`A^{(l)}`$ is the current completed matrix and $`H_k(A)`$ denotes a
rank-$`k`$ truncated SVD, an update is

``` math
A^{(l+1)}=P_M(Z)+P_{1-M}(H_k(A^{(l)})).
```

The observed entries are preserved at every iteration. One must specify
the initialization, stopping criterion and maximum number of iterations.
The pcaLab method `em` implements an internal low-rank completion
procedure of this kind; its convergence flag uses the change measure
defined in the implementation. It should not be equated with every
Gaussian likelihood EM algorithm. In particular, filling missing entries
with point predictions does not integrate over their conditional
distributions or propagate imputation uncertainty. A completed matrix
may appear less variable because predictions shrink toward the estimated
low-rank structure.

A useful independent teaching baseline starts from observed-only means
and standard deviations. For a masked value its true measurement is
deliberately withheld from every preprocessing step. The rank
approximation is fit to the remaining information and its error assessed
only against held-out known values. Different missing patterns and noise
levels may favour different ranks. Repeated random masks from the same
data are not independent field trials, so their variability should not
be interpreted as sampling uncertainty across farms.

## Part III. Case A: artificial missing assays in G07

G07 contains 72 observations and five active nutrient concentrations,
measured in g/kg. The accompanying synthetic yield variable is
supplementary and is not used for the nutrient PCA. This fixture is
complete before masking. An independent Python generator selected
exactly 45 of 360 cells, or 12.5%, to hold out with a fixed random seed.
There are no completely missing rows or columns in the selected mask.
The values remain available in a separate truth array but are not used
to estimate means, standard deviations or low-rank directions. The
exercise evaluates a numerical prediction of known cells; it does not
evaluate how an imputation model would handle real detection-limit or
treatment-dependent missingness.

![Figure 1. Artificial random masking of 45 known cells; red indicates
held-out, not natural missingness. Source: G07. Independent Python
reference.](figuresR03/05-01-missing-pattern.svg)

Figure 1. Artificial random masking of 45 known cells; red indicates
held-out, not natural missingness. Source: G07. Independent Python
reference.

The pattern figure distinguishes known held-out values from observed
values. It is not a record of real missing nutrient assays. Review the
number of observations remaining per column, the number of assays
remaining per row and the overlap among columns. A missingness mechanism
associated with a treatment or measurement magnitude would require a
different simulation or model.

![Figure 2. Only artificially masked known cells are scored;
training-only means and scales. Source: G07 independent rank-two
iterative SVD. Independent Python
reference.](figuresR03/05-02-heldout.svg)

Figure 2. Only artificially masked known cells are scored; training-only
means and scales. Source: G07 independent rank-two iterative SVD.
Independent Python reference.

The independent rank-two iterative SVD baseline gives a held-out scaled
RMSE of about 0.704248 for the selected mask. The error is dimensionless
because each trait is divided by its observed-only training scale. This
does not mean the reconstructed values differ by 0.704 g/kg; the
physical units differ according to the scale of each trait. The scatter
of predictions against truth can reveal systematic shrinkage or poor
prediction for particular variables. The aggregate error should be
supplemented with trait-specific errors when practical assay accuracy
matters. The model was not selected because it achieved that error; rank
two was fixed for the illustration.

\
`g7`` ``<-`` ``get_case``(``"G07"``)``; ``X`` ``<-`` ``g7``$``x`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`mask`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``FALSE``,`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``X``)``,`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``X``)``)`\
`repeat`` ``{`\
`  ``mask``[``]`` ``<-`` ``FALSE`\
`  ``mask``[`[`sample.int`](https://rdrr.io/r/base/sample.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``mask``)``,``45``)``]`` ``<-`` ``TRUE`\
`  ``if``(`[`all`](https://rdrr.io/r/base/all.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``!``mask``)``>``0``)``&&`[`all`](https://rdrr.io/r/base/all.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``!``mask``)``>``1``)``)`` ``break`\
`}`\
`Xm`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``X``)``; ``Xm``[``mask``]`` ``<-`` ``NA_real_`\
[`colSums`](https://rdrr.io/r/base/colSums.html)`(``mask``)``; `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``mask``)`\
[`pca_doctor`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)`(``Xm``,scale``=``TRUE``)`\
`f.nip`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``Xm``,method``=``"nipals"``,scale``=``TRUE``,ncomp``=``2``)`\
`f.em`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``Xm``,method``=``"em"``,scale``=``TRUE``,ncomp``=``2``)`\
`f.nip``$``extra``$``iterations`\
`f.em``$``extra``$``converged`\
`f.em``$``extra``$``iterations`

The R random mask is not expected to match the Python mask exactly. For
exact comparison save the mask indices rather than relying on identical
seed integers across random-number generators. The two package fits may
expose different reconstruction fields. Compare their predictions in the
original units using `pca_reconstruct` where supported, and inspect
convergence and unavailable values. Do not substitute an in-sample
reconstruction error computed only on originally observed values for the
held-out missing-cell error.

\
`R.em`` ``<-`` `[`pca_reconstruct`](https://wep69.github.io/pcaLab/reference/pca_reconstruct.md)`(``f.em``,original_scale``=``TRUE``)`\
`R.nip`` ``<-`` `[`pca_reconstruct`](https://wep69.github.io/pcaLab/reference/pca_reconstruct.md)`(``f.nip``,original_scale``=``TRUE``)`\
`truth`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``X``)`\
`report`` ``<-`` ``function``(``pred``)`` ``{`\
`  ``d`` ``<-`` ``pred``-``truth`\
`  `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``variable``=`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``truth``)``,`\
`    n_heldout``=`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``mask``)``,`\
`    rmse``=`[`sapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``truth``)``)``,``function``(``j``)`` ``{`\
`      ``ix`` ``<-`` ``mask``[``,``j``]`\
`      ``if``(``!`[`any`](https://rdrr.io/r/base/any.html)`(``ix``)``||`[`any`](https://rdrr.io/r/base/any.html)`(``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``d``[``ix``,``j``]``)``)``)`` `[`return`](https://rdrr.io/r/base/function.html)`(``NA_real_``)`\
`      `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`mean`](https://rdrr.io/r/base/mean.html)`(``d``[``ix``,``j``]``^``2``)``)`\
`    ``}``)``)`\
`}`\
`report``(``R.em``)``; ``report``(``R.nip``)`

The output of this code is not supplied because R is unavailable in the
preparation environment. A missing or nonfinite result is explicitly
retained in the reporting function. In a research study use repeated
independent datasets or realistic test partitions, a prespecified set of
ranks, the same masks for every competing method and an evaluation
target appropriate to the deployment. If the missingness is actually
related to low concentrations, random masking can give misleadingly
optimistic results. A sensitivity analysis should include plausible
mechanisms and possibly censoring-aware models outside ordinary PCA.

## Part IV. Case B: probabilistic PCA and latent scores

### Gaussian model and covariance

Probabilistic PCA describes each observation as

``` math
x_i=\mu+Wz_i+\varepsilon_i,\qquad
z_i\sim N_q(0,I),\qquad
\varepsilon_i\sim N_p(0,\sigma^2 I),
```

where latent scores and errors are independent. The marginal covariance
is $`C=WW^\top+\sigma^2I`$. The Gaussian likelihood introduces a model
for noise and latent variation. Ordinary SVD by itself does not specify
such a probability model. The isotropic residual assumption requires a
common residual variance in the chosen coordinate space. Heterogeneous
assay precision, structured temporal errors or spatial covariance can
contradict this assumption. Scaling changes the meaning of isotropic
noise; it does not automatically make residual variation isotropic.

For a complete centered data matrix, the usual PPCA maximum-likelihood
solution for the noise variance averages the trailing eigenvalues of the
maximum-likelihood covariance with denominator $`n`$. If $`U_q`$
contains the first $`q`$ eigenvectors and $`\Lambda_q`$ their
eigenvalues, a representative loading matrix is

``` math
W=U_q(\Lambda_q-\sigma^2I)^{1/2}R,
```

for an arbitrary orthogonal latent rotation $`R`$. This ambiguity is
fundamental: the observed covariance is unchanged by replacing $`W`$
with $`WR_0`$ for an orthogonal $`R_0`$. The latent coordinates rotate
correspondingly. The loading parameters of the probabilistic model are
therefore not the same as uniquely oriented classical eigenvectors.
Positive isotropic noise is essential to the nonsingular marginal
density when $`q<p`$.

The package implementation uses a centered processed cross-product with
denominator $`n-1`$, takes the mean of its trailing eigenvalues with a
positive floor, and constructs $`W`$ from the leading eigenvectors. This
is a PPCA-style spectral estimate with the sample-covariance convention,
not exactly the textbook finite-sample ML normalization. For incomplete
input it first uses its low-rank EM-style completion and then estimates
the spectral model on the completed matrix. Thus the incomplete-data
engine does not maximize the observed-data Gaussian likelihood directly
over all missing patterns. This distinction affects the interpretation
of its likelihood, noise variance and downstream model-selection
statistics. It must be documented rather than silently described as a
fully integrated missing-data likelihood method.

### Posterior coordinates

Given a completely observed $`x`$, define $`A=W^\top W+\sigma^2I`$.
Completing the square in the Gaussian joint density yields the posterior
mean and covariance of the latent variable:

``` math
E[z\mid x]=A^{-1}W^\top(x-\mu),\qquad
\operatorname{Var}(z\mid x)=\sigma^2 A^{-1}.
```

The posterior coordinates are shrunk toward zero compared with an
unregularized least-squares inverse. They are distinct from ordinary
principal scores $`(x-\mu)^\top U_q`$. The current pcaLab fit exposes
the latter as its common score matrix and stores model-based posterior
coordinates separately in `extra$posterior_scores`. Do not interpret a
score plot as posterior uncertainty merely because its engine is `ppca`.
The package’s stored `W` and `sigma2` allow the user to inspect the
model-specific geometry.

For incomplete $`x`$, the theoretical conditional Gaussian model uses
only the observed subset of coordinates. One would replace $`W`$ by its
observed rows and calculate the corresponding posterior distribution.
Different missing patterns then lead to different posterior covariances.
A pipeline that first fills all missing cells and treats the completed
row as observed loses this distinction. The current wrapper does not
claim to implement a full observed-data posterior for each pattern; the
theoretical formulas are presented as a contrast and a possible
reference for further validation.

### A small numerical model

Let $`p=3`$, $`q=1`$, and choose $`W=(2,1,0)^\top`$, $`\sigma^2=1`$.
Then the marginal covariance is

``` math
C=\begin{pmatrix}5&2&0\\2&2&0\\0&0&1\end{pmatrix}.
```

Its eigenvalues are 6, 1 and 1. The first direction is proportional to
$`(2,1,0)^\top`$, and the two trailing directions have equal noise
variance. For a centered observation $`x=(3,2,1)^\top`$, the posterior
mean is $`(2\cdot3+1\cdot2)/(4+1+1)=4/3`$ and posterior variance is
$`1/6`$. The ordinary first score, using the normalized direction, is
$`8/\sqrt5`$, which is not the same number. The two coordinates use
different scaling and interpretation. If the second measurement is
missing, using the observed first and third measurements gives posterior
mean $`6/(4+1)=1.2`$ and posterior variance $`1/5`$. The greater
variance reflects the loss of information. These are analytic model
calculations, not claims about the package’s completion-first engine.

\
`W`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``,``0``)``,``3``,``1``)``; ``sigma2`` ``<-`` ``1`\
`C`` ``<-`` `[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``)``+``sigma2``*`[`diag`](https://rdrr.io/r/base/diag.html)`(``3``)`\
[`eigen`](https://rdrr.io/r/base/eigen.html)`(``C``,symmetric``=``TRUE``)``$``values`\
`x`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``3``,``2``,``1``)`\
`A`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``)``+``sigma2``*`[`diag`](https://rdrr.io/r/base/diag.html)`(``1``)`\
[`solve`](https://rdrr.io/r/base/solve.html)`(``A``,`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``,``x``)``)``; ``sigma2``*`[`solve`](https://rdrr.io/r/base/solve.html)`(``A``)`\
`obs`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``)`\
`Wo`` ``<-`` ``W``[``obs``,,drop``=``FALSE``]`\
`Ao`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Wo``)``+``sigma2``*`[`diag`](https://rdrr.io/r/base/diag.html)`(``1``)`\
[`solve`](https://rdrr.io/r/base/solve.html)`(``Ao``,`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Wo``,``x``[``obs``]``)``)``; ``sigma2``*`[`solve`](https://rdrr.io/r/base/solve.html)`(``Ao``)`\
`f.pp`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``,method``=``"ppca"``,scale``=``TRUE``,ncomp``=``2``)`\
`f.pp``$``extra``$``sigma2`\
`f.pp``$``extra``$``W`\
[`head`](https://rdrr.io/r/utils/head.html)`(``f.pp``$``extra``$``posterior_scores``)`

### Bayesian latent models and backend uncertainty

Bayesian PCA places priors on latent-model parameters and uses a
posterior distribution or an approximation to it. Prior choices may
regulate effective dimensionality and prevent some degenerate estimates.
Bayesian inference is not achieved merely by adding a penalty to an
eigenspectrum. Different backends implement different approximations and
expose different quantities. The package’s `bayesian` method delegates
to the optional `pcaMethods` backend. Consult its documentation and
record the backend version, prior or regularization specification and
convergence information when available. Do not assume that the common
`pca_fit` object contains posterior draws or credible intervals for
every quantity. A posterior mode, variational approximation or completed
matrix alone does not establish calibrated uncertainty.

\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"pcaMethods"``,quietly``=``TRUE``)``)`` ``{`\
`  ``f.bp`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``Xm``,method``=``"bayesian"``,scale``=``TRUE``,ncomp``=``2``)`\
`  ``f.bp``$``extra``$``engine`\
`  `[`str`](https://rdrr.io/r/utils/str.html)`(``f.bp``$``extra``,max.level``=``1``)`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"Optional pcaMethods backend is not installed"``)`

A scientific comparison of probabilistic methods must state the target:
missing-entry prediction, latent subspace recovery, density estimation
or uncertainty calibration. A method may perform well under one
criterion and poorly under another. Comparing the raw variance explained
from an ordinary SVD with the model likelihood from a PPCA fit is not a
meaningful ranking without a common evaluation objective.

## Part V. Case C: high-dimensional data and covariance regularization

G12 contains 32 synthetic observations and 80 generic variables,
generated with a latent structure plus noise. Its underlying generating
rank is not the exact sample matrix rank because the noise adds
variation. The centered standardized matrix has numerical rank 31 under
the relative tolerance used in the independent reference. The
$`80\times80`$ sample correlation matrix has at most 31 positive
eigenvalues; the remaining 49 are zero in exact arithmetic. Numerical
eigensolvers can return tiny positive or negative values for these null
directions. They are not additional informative components.

![Figure 3. G12 has n=32, p=80; the sample correlation matrix has at
most 31 nonzero eigenvalues. Source: G12. Independent Python
reference.](figuresR03/05-03-highdim-rank.svg)

Figure 3. G12 has n=32, p=80; the sample correlation matrix has at most
31 nonzero eigenvalues. Source: G12. Independent Python reference.

The total sample correlation variance remains 80, concentrated in the
positive eigenvalues. A large leading eigenvalue can partly reflect
high-dimensional noise; a descending spectrum alone does not establish
biological signal. The spectral noise edge under ideal isotropic
asymptotics has the form $`\sigma^2(1+\sqrt{\gamma})^2`$, with
$`\gamma`$ the dimension-to-sample-size ratio under the selected
convention. Finite sample effects and correlated noise matter. A
Marchenko-Pastur screening reference is therefore not a universal
retention rule. The geometry and selection restrictions of `pca_ncomp`
are discussed in Chapter 03.

### Shrinkage covariance estimation

A simple illustrative regularization is

``` math
S_\alpha=(1-\alpha)S+\alpha\tau I,
```

with $`0\leq\alpha\leq1`$ and $`\tau=\operatorname{tr}(S)/p`$. For a
positive trace and $`\alpha>0`$, the identity target gives a
positive-definite estimate even when $`S`$ is singular. Because the
target commutes with $`S`$, the eigenvectors can be kept the same and
the eigenvalues become $`(1-\alpha)\lambda_h+\alpha\tau`$. In the G12
unit-variance geometry $`\tau=1`$. At $`\alpha=0.2`$, the exact null
eigenvalues become 0.2. The trace remains 80. This is a transparent
mathematical example; it is not an output of
[`corpcor::cov.shrink`](https://rdrr.io/pkg/corpcor/man/cov.shrink.html),
whose target and estimated shrinkage parameters can differ from this
simple identity model.

![Figure 4. Illustrative isotropic target; not corpcor output. Full
covariance rank does not increase centered score rank. Source: G12.
Independent Python reference.](figuresR03/05-04-shrinkage.svg)

Figure 4. Illustrative isotropic target; not corpcor output. Full
covariance rank does not increase centered score rank. Source: G12.
Independent Python reference.

Regularization changes covariance estimation. It does not increase the
number of independent rows or manufacture independent observed scores.
The current shrinkage engine limits retained score directions to the
centered sample rank ceiling even if the estimated covariance is
positive definite. Its eigenvalues describe the regularized covariance,
whereas observed scores are projected coordinates from the centered
processed matrix. Their empirical variances need not equal the shrinkage
eigenvalues. Do not blindly apply ordinary sample score-variance
identities to that fit.

\
`X12`` ``<-`` ``get_case``(``"G12"``)``$``x`\
`Z12`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``X12``)`\
`s`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``Z12``,nu``=``0``,nv``=``0``)``$``d`\
[`sum`](https://rdrr.io/r/base/sum.html)`(``s``>`[`max`](https://rdrr.io/r/base/Extremes.html)`(``s``)``*``1e-10``)`\
`S12`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z12``)``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z12``)``-``1``)`\
`Sh`` ``<-`` ``.8``*``S12``+``.2``*`[`mean`](https://rdrr.io/r/base/mean.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``S12``)``)``*`[`diag`](https://rdrr.io/r/base/diag.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``S12``)``)`\
[`min`](https://rdrr.io/r/base/Extremes.html)`(`[`eigen`](https://rdrr.io/r/base/eigen.html)`(``Sh``,symmetric``=``TRUE``,only.values``=``TRUE``)``$``values``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"corpcor"``,quietly``=``TRUE``)``)`` ``{`\
`  ``f.sh`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X12``,method``=``"shrinkage"``,scale``=``TRUE``,ncomp``=``5``)`\
`  ``f.sh``$``extra``$``engine`\
`  ``f.sh``$``extra``$``lambda`\
`}`

## Part VI. Computational approximation is not regularization

Randomized SVD is a computational strategy for obtaining a truncated
factorization. A common range finder samples a Gaussian matrix
$`\Omega`$ with $`k+l`$ columns, computes $`Y=Z\Omega`$, orthogonalizes
its columns to obtain $`Q`$, and factors the smaller matrix
$`B=Q^\top Z`$. If $`Q`$ spans the important column space of $`Z`$, a
low-rank SVD of $`B`$ approximates the leading singular directions of
$`Z`$. Oversampling adds directions to improve coverage, and power
iterations amplify spectral separation. Orthogonalization between
iterations improves numerical behavior when the singular spectrum is
poorly conditioned. A randomized approximation seeks a solution to the
same fixed classical rank-constrained objective; it does not make sample
covariance statistically less noisy by itself.

For an orthonormal approximate loading matrix $`V_a`$, evaluate the
projection loss $`\|Z-ZV_aV_a^\top\|_F^2`$. Divide this by the optimal
truncated-SVD loss at the same rank. The ratio is at least one up to
floating-point tolerance. Near one indicates good approximation for that
loss, but does not prove that individual axes are stable when
eigenvalues are close. Also compare subspace angles and eigenvalue
estimates, record the seed and algorithm parameters, and test several
matrix dimensions. A comparison of elapsed times must specify hardware,
software versions, thread settings and memory considerations. This
chapter reports no R execution times.

![Figure 5. Ten independent random sketches per parameter combination;
reorthogonalized range finder, not pcaLab timing. Source: G12.
Independent Python reference.](figuresR03/05-05-randomized.svg)

Figure 5. Ten independent random sketches per parameter combination;
reorthogonalized range finder, not pcaLab timing. Source: G12.
Independent Python reference.

The independent G12 experiment uses rank three, four oversampling
settings, three power-iteration settings and ten random sketches per
combination. The reorthogonalized Python range finder is an independent
reference; it is not a timing or accuracy benchmark for the R
implementation. The bands show the observed minimum-to-maximum loss
ratios over the ten sketches, not confidence intervals. Every computed
ratio respects the optimal-loss lower bound. The internal pcaLab
randomized engine has its own implementation and optional `irlba`
backend; it may fall back to ordinary SVD when requesting a large
fraction of available directions. Validate each backend and algorithm on
the actual problem before making performance claims.

\
`f.exact`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X12``,scale``=``TRUE``,ncomp``=``3``)`\
`f.rand`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X12``,method``=``"randomized"``,backend``=``"internal"``,scale``=``TRUE``,`\
`                  ncomp``=``3``,oversample``=``5``,power``=``2``,seed``=``506``)`\
`loss`` ``<-`` ``function``(``f``)`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``(``f``$``processed_data``-`\
`  `[`pca_reconstruct`](https://wep69.github.io/pcaLab/reference/pca_reconstruct.md)`(``f``,original_scale``=``FALSE``)``)``^``2``)`\
`loss``(``f.rand``)``/``loss``(``f.exact``)`\
`f.rand``$``extra``$``engine`\
[`pca_compare`](https://wep69.github.io/pcaLab/reference/pca_compare.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``exact``=``f.exact``,approx``=``f.rand``)``,ncomp``=``3``)``$``subspace_angles`

If the task is to estimate population structure in noisy
high-dimensional data, regularization or external validation may be
necessary even when the numerical approximation is extremely accurate.
If the task is to reduce processing cost for a known matrix, a truncated
approximation may suffice. Do not confuse these two objectives. Report
the memory and time measurements only after executing the relevant
benchmark, rather than inferring them from asymptotic complexity or from
a single synthetic example.

## Part VII. Decision guide, limitations and practice

For a complete low-dimensional matrix start with a transparent classical
fit. If cells are missing, audit their pattern and plausible mechanism,
then select a candidate completion or latent model according to the
intended prediction or inference. For a Gaussian latent interpretation
check the noise assumption and distinguish posterior coordinates from
ordinary scores. For high-dimensional covariance estimation, compare a
scientifically defensible regularized target with the sample estimate
and inspect rank limitations. For computational scale, compare a
truncated solver against exact SVD on manageable reference matrices.
When multiple problems coexist, the evaluation must address each
separately. A fast imputation procedure with a poorly justified
missingness model is not scientifically validated merely because it
converges.

Record the original and processed shapes, missing-cell mask, units,
legal ranges, preprocessing estimates and training/test partition.
Retain a separate immutable source matrix. For controlled recovery
experiments, report the known held-out entries, per-variable errors,
valid attempts and failed fits. For probabilistic models, document the
likelihood convention, residual covariance assumption and uncertainty
actually returned. For regularized covariance, report the target, tuning
and resulting geometry. For randomized SVD, record rank, oversampling,
power iterations and seed. Do not report unobserved truth for naturally
missing cells, attribute new independent dimensions to regularization or
equate the singular values of an approximate matrix with calibrated
population evidence.

### Likelihood-based rank selection and the danger of fitting noise

In a centered Gaussian model with covariance $`C`$, the log likelihood
of $`n`$ complete observations is, up to an additive constant,

``` math
\ell(C)=-\frac n2\left[\log|C|+\operatorname{tr}(S_nC^{-1})\right],
```

where $`S_n=Z^\top Z/n`$. The likelihood is defined for a
positive-definite covariance. A low-rank plus isotropic-noise model
imposes structure on $`C`$ and avoids the unconstrained singular sample
covariance when the dimension is high. As the latent dimension increases
the model becomes more flexible and can fit more aspects of the sample
spectrum. A model-selection criterion such as BIC adds a complexity
penalty, often expressed as $`-2\ell+m\log n`$, where $`m`$ is the
number of free parameters under the chosen model and parameterization.
The arbitrary orthogonal rotation of a $`q`$-column loading matrix
reduces the number of identifiable free parameters by $`q(q-1)/2`$ in a
regular full-rank factor representation. Mean parameters and noise
variance must be counted consistently across candidate models. Near
boundary cases, such as repeated eigenvalues or a noise variance
approaching zero, the usual asymptotic regularity assumptions need care.

The pcaLab `pca_ncomp` interface exposes a `ppca_bic` criterion for
eligible fits. It should be described according to its implemented
spectral and likelihood conventions, not treated as an exact posterior
probability that the number of latent factors equals a particular
integer. The model-selection objective does not answer the same question
as reconstructing masked cells. A likelihood preference for one rank may
differ from the best predictive rank under a missing-cell loss,
especially when the isotropic-noise assumption is poor. A practical
study should report both the model assumptions and the intended
evaluation target rather than declaring a rank correct because two
unrelated criteria happen to agree.

\
`x1`` ``<-`` ``get_case``(``"G01"``)``$``x`\
`f1`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x1``,scale``=``TRUE``)`\
[`pca_ncomp`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)`(``f1``,methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"cumulative"``,``"ppca_bic"``)``,`\
`          cumulative_threshold``=``.90``,seed``=``507``)``$``recommendations`

The code is a teaching comparison for a small complete matrix and has
not been executed. For real high-dimensional datasets, a validation plan
should guard against the accidental inclusion of derived or duplicate
columns, and the analyst must define the response-scale geometry before
examining eigenvalues. Data leakage can also arise if the dimensions
were selected using information from an external outcome that will later
be used for evaluation. Keep the preprocessing and selection pipeline
inside the training partition. For a study of latent structure rather
than prediction, use independent simulated datasets under known loading
and noise structures to assess recovery and quantify uncertainty in
estimated subspaces.

### Exercises and worked solutions

**Exercise 1 (conceptual).** Why can an entire missing trait not be
reconstructed reliably from observed-cell loss alone?

**Solution.** Its coefficients do not contribute to the observed-cell
objective because all corresponding indicators are zero. There is no
direct information about that trait’s scale, mean or relationship with
scores. External information or assumptions would be necessary. The
inability to identify a column is not corrected merely by increasing the
iteration limit.

**Exercise 2 (conceptual).** Explain why a completed matrix from
iterative SVD does not automatically propagate uncertainty due to
missing measurements.

**Solution.** The algorithm inserts point predictions and then treats
the completed values as input for subsequent matrix computations. It
does not necessarily draw from a predictive distribution or integrate
over missing values. Point reconstruction can shrink variability. A
separate probabilistic model or appropriately designed uncertainty
analysis is needed.

**Exercise 3 (conceptual).** Does a positive-definite regularized
covariance matrix imply that 32 centered observations yield 80
independent score directions?

**Solution.** No. Positive definiteness concerns the covariance estimate
in the variable space. The centered observed matrix has rank at most 31,
and multiplication by any loading matrix cannot increase that rank.
Regularization changes estimation, not the number of independent
observations.

**Exercise 4 (computational).** Compute the posterior mean and variance
for the explicit one-factor model when only coordinates one and three of
the observation are available.

**Solution.** The observed loading vector is $`(2,0)^\top`$, the
residual variance is one, and $`A_o=4+1=5`$. With observed values
$`(3,1)^\top`$, the posterior mean is $`6/5=1.2`$ and variance
$`1/5=0.2`$. The full-data posterior variance is $`1/6`$, so the missing
second coordinate reduces information. The example is analytic and does
not describe the package’s completion-first posterior uncertainty.

**Exercise 5 (computational).** For G12’s sample correlation geometry,
calculate the eigenvalue assigned to a null direction under 20%
shrinkage toward the identity. Explain what a randomized rank-three loss
ratio of 1.05 would mean.

**Solution.** The target eigenvalue is one, so the transformed zero
eigenvalue is $`0.8\cdot0+0.2\cdot1=0.2`$. The rank-three ratio 1.05
would indicate a 5% larger squared projection loss than the optimal
rank-three SVD for the same processed matrix. It would not indicate a 5%
error in population eigenvectors or prediction of unseen outcomes. This
ratio is a hypothetical interpretation, not an observed result claimed
for the R engine.

### Reproducibility and further reading

The five figures were produced using G07 and G12 with explicit
independent masking, regularization and randomized range-finder
calculations. The R recipes have not been executed and optional backends
must be checked locally with
[`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md).
Chapter 18 develops validation protocols, Chapter 04 treats cell
contamination and sparse structures, Chapter 06 addresses nonlinear or
generalized data geometries, and Chapter 39 discusses benchmark
reporting. The appropriate comparison is always conditional on the
scientific estimand, measurement geometry and evaluation design.

## Extended investigation. Identifiability, missingness and regularization

### Missing measurements can change which scientific contrasts are identifiable

A matrix with missing entries is not merely a smaller version of a
complete data matrix. The location of the missing entries determines
which parts of the joint structure are supported by observed
information. Consider three nutrients measured in two laboratories,
where the first laboratory reports nitrogen and phosphorus but never
potassium, while the second reports potassium alone. There are observed
marginal values for all three nutrients, but there may be no
observations linking potassium to the first two. Without assumptions
linking the two laboratories or additional overlap samples, the
cross-correlations are not identified from the observed measurements. A
low-rank completion algorithm may return numerical estimates for the
missing associations, but these estimates rely on its structural
assumptions and are not empirical cross-correlations derived from
jointly observed measurements.

A smaller algebraic illustration makes the ambiguity visible. Suppose
two rows and two columns are intended to form a rank-one matrix, but
only the two diagonal entries are observed, both equal to one. For any
nonzero real number $`a`$, the matrix

``` math
\begin{pmatrix}1&a\\1/a&1\end{pmatrix}
```

has determinant zero and reproduces the observed entries exactly. A
continuum of different completions has zero observed-cell loss. Even if
positive values are required, infinitely many choices remain. Thus zero
loss on the observed entries does not establish recovery of the missing
entries. The issue is not a failure of the numerical optimizer: the
observations alone do not specify a unique completion under the stated
rank constraint. A penalty or initialization rule may choose a
particular representative, but it does not provide new measured
information.

In agronomy, missingness can be structured by season, laboratory,
treatment, or assay budget. When entire response profiles are absent for
some treatment-by-block cells, the relevant question may be estimability
of treatment effects rather than matrix completion of individual assays.
The incomplete-block G03 dataset represents missing experimental plots,
not missing response cells in the retained profiles. Imputing an entire
absent plot as though it were an ordinary partially measured observation
can falsely increase the apparent sample size and conceal the design
imbalance. Use a suitable experimental model for the profile means,
document its assumptions, and distinguish model-based estimates of
absent treatment combinations from actual measurements. The dataset
registry deliberately separates these situations.

A useful initial audit records the number of available measurements for
each variable, the number for each row, and the overlap counts for every
variable pair. An overlap matrix helps reveal whether a large part of
the intended correlation structure is supported by only a few shared
observations. For example, a row with only one observed variable may be
insufficient to identify its coordinates in a three-dimensional latent
space without further regularization. If the three retained coefficient
vectors restricted to the observed entries have rank one, an ordinary
least-squares projection of that incomplete row is underdetermined. A
probabilistic prior may still define a posterior distribution for the
scores, but the uncertainty reflects the unobserved directions. Merely
returning three numbers does not mean that all three coordinates have
been measured or estimated with equal precision.

### Why pairwise covariance is not automatically an admissible PCA matrix

One tempting response to incomplete measurements is to compute each
covariance from whichever pairs are available. This can be a useful
descriptive table when each entry includes its overlap count. However,
the resulting matrix may fail to be positive semidefinite, because
different entries were estimated from different subsets with different
means and denominators. The covariance of a single complete matrix must
be positive semidefinite: every quadratic form equals a nonnegative sum
of squared projected values. Pairwise covariance need not satisfy that
property. An eigendecomposition can then produce negative eigenvalues,
making ordinary explained-variance interpretation impossible.

Consider a symmetric three-variable correlation matrix with diagonal
ones, correlations 0.9 between the first and second variables and
between the first and third variables, and correlation negative 0.9
between the second and third variables. Each individual pair is within
the allowable interval for a correlation coefficient. Nevertheless, the
determinant is negative, and the eigenvalues are 1.9, 1.9 and negative
0.8. Such a combination can arise conceptually from measuring each pair
on different subsets. It cannot represent the covariance geometry of a
complete set of jointly observed standardized variables. Simply
replacing the negative eigenvalue by zero changes the matrix, including
possibly the diagonal, and requires an explicit approximation rule. Such
a repaired matrix is not the original pairwise estimate. It may be
useful for a particular modeling purpose if the approximation is
documented and justified, but it should not be reported as exact
observed correlation PCA.

\
`C_bad`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``.9``,``.9``,``.9``,``1``,``-``.9``,``.9``,``-``.9``,``1``)``,``3``,``3``)`\
`e_bad`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``C_bad``,symmetric``=``TRUE``)``$``values`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`min`](https://rdrr.io/r/base/Extremes.html)`(``e_bad``)``<``0``)`\
`e_bad`

When the target is a covariance structure of jointly measured plant
traits, an incomplete-data model should specify how it uses overlapping
observations and what assumptions link those observations. Under a
suitable missing-at-random mechanism and a correctly specified
likelihood, observed-data estimation can account for incomplete
measurements without first treating imputed values as known. If
missingness depends on unobserved concentrations even after conditioning
on available information, a model that assumes missing at random may
give biased results. Sensitivity analysis requires considering plausible
alternatives for the missingness process. Neither a small reconstruction
error on artificially masked cells nor the absence of numerical
convergence warnings can establish the true missingness mechanism of a
field study.

### Posterior uncertainty for incomplete profiles

A probabilistic model provides an instructive way of distinguishing a
filled value from information about that value. In a Gaussian
latent-variable model, suppose the observed entries of a row are indexed
by a set $`O`$. Let the loading matrix restricted to those entries be
$`W_O`$, and assume independent isotropic residual variance
$`\sigma^2>0`$. The latent score has a standard multivariate normal
prior. Combining the prior and likelihood by completing the square gives
a posterior covariance and mean,

``` math
C_O=(I+W_O^\top W_O/\sigma^2)^{-1},\qquad
m_O=C_O W_O^\top(x_O-\mu_O)/\sigma^2.
```

The posterior covariance is part of the answer, not an optional
decoration. If a loading direction is unsupported by the observed
entries, the data do not reduce the prior uncertainty in that direction.
With no entries observed, the posterior reduces to the prior. As
informative entries are added, the precision matrix increases by
positive semidefinite contributions and uncertainty cannot increase when
the parameters are fixed. The result depends on the Gaussian model, the
prior and the estimated parameters. It does not include uncertainty in
the fitted loading matrix or residual variance unless those parameters
are also integrated over.

This derivation is for the stated theoretical PPCA model and is not a
claim that the completion-first pcaLab engine currently implements
observed-cell posterior inference. The distinction is essential. A
deterministic completion followed by fitting a probabilistic model to
the completed matrix can underrepresent the uncertainty of unobserved
entries. An implementation that estimates parameters from the
observed-data likelihood would have a different statistical contract. If
a future package version supports that operation directly, its
documentation should show how predictions and intervals behave under
changing missingness patterns, not simply compare completed-data
log-likelihoods.

For teaching purposes, ask the reader to use a fixed two-dimensional
loading matrix and compare posterior covariance when observing all
entries, two entries with similar loading directions, and two entries
with nearly perpendicular loading directions. The number of observed
entries can be the same while the information about the latent
coordinates differs substantially. This illustrates why a completeness
percentage is not enough to characterize whether a sample is well
represented. For the same reason, choosing which assays to collect in a
limited-budget survey is a design problem. Assays that supply
complementary information about the scientific pattern may be more
useful than redundant assays with individually small measurement errors.
Such a recommendation requires a validated measurement model and an
explicit objective; it should not be inferred from a synthetic example
alone.

### Spectral conditioning and a concrete regularization experiment

For the complete standardized G12 fixture, the covariance matrix has
eighty rows and columns but only thirty-one positive eigenvalues. This
creates a difficulty if an analysis needs the inverse covariance matrix,
for instance when defining an ordinary full-dimensional Mahalanobis
distance. A pseudoinverse gives one mathematically defined solution by
restricting attention to supported directions, but it assigns no inverse
penalty to directions in the null space. This may be undesirable for
detection of new observations that depart from the fitted subspace. An
alternative is to add a positive-definite target through shrinkage. The
target supplies an explicit assumption about covariance in weakly
supported directions.

Consider the scalar target given by the average sample eigenvalue times
the identity matrix. For shrinkage parameter $`a`$ between zero and one,
define

``` math
S_a=(1-a)S+a\tau I,\qquad \tau=\operatorname{tr}(S)/p.
```

Because the identity commutes with every orthogonal eigenbasis, the
eigenvectors of the sample covariance remain admissible eigenvectors of
the shrunk covariance. The eigenvalues are transformed according to
$`\lambda_j(a)=(1-a)\lambda_j+a\tau`$. The trace is preserved and all
eigenvalues are at least $`a\tau`$ if the sample covariance is positive
semidefinite. The condition number, defined as the ratio of largest to
smallest eigenvalue for a positive-definite matrix, is finite for any
positive shrinkage parameter. In a singular sample matrix the minimum
eigenvalue becomes exactly $`a\tau`$ in exact arithmetic. The condition
number decreases toward one as the parameter approaches one. At one the
covariance is isotropic and every orthonormal basis is admissible; the
original directions are no longer uniquely distinguished by the
eigenvalues.

In G12, the independent reference gives a largest sample eigenvalue of
approximately 33.92031 and a trace of 80. The target scalar is one. With
shrinkage parameters 0.05, 0.20 and 0.50, the minimum eigenvalues become
0.05, 0.20 and 0.50, and the corresponding spectral condition numbers
are approximately 645.486, 136.681 and 34.920. All three shrunk
covariance matrices have trace 80. These are independently computed
results for an explicitly specified scalar-target estimator; they are
not measurements of the package’s adaptive shrinkage engine. The
centered data still have rank thirty-one. The forty-nine originally null
directions are assigned positive model variances through regularization,
not through the observation of forty-nine new independent patterns.

\
`Z12`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``get_case``(``'G12'``)``$``x``)`\
`S12`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z12``)``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z12``)``-``1``)`\
`p12`` ``<-`` `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``Z12``)`\
`tau12`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``S12``)``)``/``p12`\
`for`` ``(``a`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``.05``,``.20``,``.50``)``)`` ``{`\
`  ``Sh`` ``<-`` ``(``1``-``a``)``*``S12``+``a``*``tau12``*`[`diag`](https://rdrr.io/r/base/diag.html)`(``p12``)`\
`  ``ev`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``Sh``,symmetric``=``TRUE``)``$``values`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`min`](https://rdrr.io/r/base/Extremes.html)`(``ev``)``>``0``,`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``ev``)``-`[`sum`](https://rdrr.io/r/base/sum.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``S12``)``)``)``<``1e-8``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``alpha``=``a``,minimum``=`[`min`](https://rdrr.io/r/base/Extremes.html)`(``ev``)``,condition``=`[`max`](https://rdrr.io/r/base/Extremes.html)`(``ev``)``/`[`min`](https://rdrr.io/r/base/Extremes.html)`(``ev``)``)``)`\
`}`

A small condition number does not in itself establish the best
covariance estimator. The isotropic target discards all directional
differences at its endpoint, giving ideal conditioning while eliminating
the very structure PCA is intended to describe. An appropriate shrinkage
intensity balances estimation variance and bias for a specific
statistical loss. The best parameter for inverse covariance estimation
need not be best for recovering a leading subspace or predicting missing
assays. In a simulation one can compare against a known population
covariance, but in a real experiment that covariance is unavailable. Use
an appropriate analytical estimator or validation scheme and state the
target. The preceding fixed-intensity calculations demonstrate the
algebra and do not select an optimal parameter for an agronomic
application.

### Computational error versus statistical uncertainty

When the number of columns is large, an approximate SVD can reduce the
computational cost of extracting leading directions. Oversampling and
power iterations are algorithmic parameters that can improve
approximation of a fixed matrix. They do not increase the information
about the population covariance. A randomized algorithm can produce a
slightly different numerical result across seeds even on identical data;
a statistical bootstrap produces variation because the data supplied to
the fitting procedure change. These two sources of variation should be
distinguished in an accuracy study. Fix algorithmic seeds or ensure
sufficient numerical accuracy when assessing statistical sampling
variability. If the approximate solver has a substantial error near a
tied eigenvalue, evaluate subspace agreement rather than claiming that
random numerical rotations represent biological variation.

To benchmark an approximate solver, compare its achieved reconstruction
loss with the optimal truncated SVD loss on the same complete processed
matrix. Report the rank, algorithmic parameters, elapsed time and
failure status. Repetition across matrix dimensions and spectra is
necessary before generalizing about scalability. The storage cost of the
returned fit does not measure peak memory during computation. Similarly,
a faster algorithm is not necessarily more accurate on a new experiment.
For the high-dimensional G12 teaching data, the exact SVD is an
appropriate independent reference because the matrix is small enough to
fit easily in memory. Large real spectral datasets would require
separate timing and memory assessments in the intended computing
environment.

In the presence of missing data, a benchmark should also record the
pattern of missingness, the fraction of cells observed, and the metric
used for validation. Comparing two completions on the values they were
both allowed to observe is not a prediction test. A simulated holdout
needs to reflect plausible missingness patterns, including complete
assay failures or structured missingness if scientifically relevant. A
method that performs well when entries are masked uniformly at random
may perform poorly when the observations with the highest concentrations
are missing because of instrument saturation. The choice of validation
scenario is part of the scientific problem. These limitations motivate
reporting the observed and unobserved components of loss separately,
recording failures, and preserving the original mask rather than
treating a completed matrix as a complete set of laboratory
measurements.

## References

Jolliffe, Ian T., and Jorge Cadima. 2016. “Principal Component Analysis:
A Review and Recent Developments.” *Philosophical Transactions of the
Royal Society A* 374: 20150202.
<https://doi.org/10.1098/rsta.2015.0202>.

Tipping, Michael E., and Christopher M. Bishop. 1999. “Probabilistic
Principal Component Analysis.” *Journal of the Royal Statistical
Society: Series B (Statistical Methodology)* 61 (3): 611–22.
<https://doi.org/10.1111/1467-9868.00196>.
