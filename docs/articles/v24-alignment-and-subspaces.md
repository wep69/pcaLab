# Optimal alignment, Procrustes and spectral ambiguity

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

![Optimal alignment and stable subspaces: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_24.svg)

Optimal alignment and stable subspaces: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

Autovector signs have no intrinsic orientation, and near ties permit
substantial rotations. Matching absolute inner products across retained
axes requires a one-to-one assignment; a greedy match can fail. Apply
the same permutation and signs to scores and loadings. A separate
orthogonal Procrustes rotation aligns a basis for a subspace without
asserting that the rotated axes are eigenvectors.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on optimal alignment, procrustes and spectral
ambiguity; the integrated workflow is in
`v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Design-bootstrap alignment and spectral ambiguity (06B)

Use
[`pca_boot_align()`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)
after
[`pca_boot_design()`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)
to match retained axes globally by maximum total absolute eigenvector
overlap. The same permutation and sign are applied to scores,
eigenvectors and correlation loadings; eigenvalues are only permuted.
The original bootstrap draws remain available in `$raw`.

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, scale ``=`` ``TRUE``, ncomp ``=`` ``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``, ``"iid"``, ``TRUE``)``, ``100``, seed ``=`` ``11``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``, gap_tol ``=`` ``0.05``, min_similarity ``=`` ``0.7``)`\
`a``$``axis_summary`\
`a``$``subspace_summary`\
`a``$``ledger`

Adjacent relative gaps at or below `gap_tol` (including the first
omitted root) flag individual axes, as does low matched similarity.
These are diagnostic thresholds, not calibrated tests. Do not interpret
flagged individual axes as identified directions. Nested leading
subspaces use original eigenvalue order; principal angles and Procrustes
alignment are separate from axis matching. Rotated coordinates have a
full score covariance matrix, not one eigenvalue per rotated axis.
Geometry is compared in the processed variable coordinate system; with
refitted scaling it is not a comparison of raw-unit coefficients. The
fractions are conditional on attempted, refitted or aligned draws as
explicitly labeled. Confidence intervals and selection frequencies are
deferred to 06C.

### A small verification: Rotation preserves the projector

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`V`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``3``)``[``,``1``:``2``]``; ``theta`` ``<-`` ``pi``/``4`\
`Q`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``theta``)``,`[`sin`](https://rdrr.io/r/base/Trig.html)`(``theta``)``,``-`[`sin`](https://rdrr.io/r/base/Trig.html)`(``theta``)``,`[`cos`](https://rdrr.io/r/base/Trig.html)`(``theta``)``)``,``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``V``)``-`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``V`[`%*%`](https://rdrr.io/r/base/matmult.html)`Q``)``)``)``<``1e-12``)`

### Applied agronomy exercise

Reverse the sign of one eigenvector and its scores and verify that
reconstruction is unchanged. Then permute two axes. Finally rotate a
two-dimensional tied eigenspace: individual inner products can become
small while the projector difference remains zero. Inspect how the
boundary gap affects eligibility.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Do not attach the original individual eigenvalues to Procrustes-rotated
directions. Relative gap and similarity cutoffs are diagnostics, not
calibrated tests. Near ties crossing the retained boundary may
compromise even the retained subspace. Compare the processed-coordinate
geometry consistently.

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

#### `pca_align_draw()`

Align one classical PCA bootstrap draw without rotating individual
eigenaxes.

\
[`pca_align_draw`](https://wep69.github.io/pcaLab/reference/pca_align_draw.md)`(``fit``, ``draw``, gap_tol ``=`` ``0.05``, min_similarity ``=`` ``0.7``)`

- **fit:** Reference centered classical PCA fit.

- **draw:** One valid compact draw from pca_boot_design.

- **gap_tol:** Relative eigengap at or below which axes are flagged.

- **min_similarity:** Minimum absolute matched eigenvector inner
  product.

**Returns:** Matched axes, eligibility flags and separate nested
spectral subspaces.

Global assignment maximizes the sum of absolute inner products. Signs
and permutations act on loadings, scores and correlations together.
Eigenvalues and PVE are permuted only. Small adjacent gaps (including
the first omitted eigenvalue) flag axes; flagged values remain
diagnostic only. Nested subspaces use original spectral order, not
matched order. Procrustes rotations are separate and return a full score
covariance, not eigenvalues. Thresholds are descriptive diagnostics, not
calibrated statistical tests.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``5``,seed``=``1``)`\
[`pca_align_draw`](https://wep69.github.io/pcaLab/reference/pca_align_draw.md)`(``f``,``b``$``draws``[[`[`which`](https://rdrr.io/r/base/which.html)`(``b``$``ledger``$``status``==``"valid"``)``[``1``]``]``]``)``$``axis`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``FALSE``,ncomp``=``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``5``,seed``=``2``)`\
[`pca_align_draw`](https://wep69.github.io/pcaLab/reference/pca_align_draw.md)`(``f``,``b``$``draws``[[`[`which`](https://rdrr.io/r/base/which.html)`(``b``$``ledger``$``status``==``"valid"``)``[``1``]``]``]``,gap_tol``=``.1``)``$``subspaces`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``1``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``5``,seed``=``3``)`\
[`pca_align_draw`](https://wep69.github.io/pcaLab/reference/pca_align_draw.md)`(``f``,``b``$``draws``[[`[`which`](https://rdrr.io/r/base/which.html)`(``b``$``ledger``$``status``==``"valid"``)``[``1``]``]``]``,min_similarity``=``.9``)``$``axis`

#### `pca_boot_align()`

Align design-bootstrap draws and summarize axis and subspace stability.

\
[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``boot``, gap_tol ``=`` ``0.05``, min_similarity ``=`` ``0.7``, control ``=`` ``NULL``)`

- **boot:** Raw pca_design_bootstrap from pca_boot_design.

- **gap_tol:** Relative adjacent eigengap diagnostic.

- **min_similarity:** Minimum matched-axis similarity.

- **control:** Optional execution settings from pca_boot_control.

**Returns:** Aligned draws, alignment ledger and diagnostic summaries;
raw draws preserved.

Sequential execution is the default. Use an explicit execution control
for local PSOCK workers, batch sizing, and approximate task-result
storage limits. See pca_boot_control. Retains attempted indices and
distinguishes failed refits, failed alignment and flagged axes.
Fractions report their denominators explicitly. No intervals, p-values
or rotated-axis eigenvalues are produced.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``5``,seed``=``1``)``)``$``axis_summary`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``FALSE``,ncomp``=``2``)`\
[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,``TRUE``)``,``5``,seed``=``2``)``)``$``subspace_summary`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``,metadata``=`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``observation_id``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``,trt``=``iris``$``Species``)``)`\
`f`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``,`[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``,``"trt"``)``,level``=``"means"``,ncomp``=``1``)`\
[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(`[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"stratified"``,``TRUE``)``,``5``,seed``=``3``)``)``$``ledger`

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

### Identification before alignment

A repeated PCA fit can return a different-looking loading matrix even
when it describes essentially the same multivariate geometry. The first
source of apparent variation is algebraic indeterminacy: the sign of an
eigenvector is arbitrary. The second is a change of spectral rank, in
which a direction that was first in one sample becomes second in
another. The third is genuine rotation of the estimated directions,
especially within a group of nearly equal eigenvalues. These phenomena
require different treatments. Changing a sign preserves an eigenvector
equation, exchanging columns preserves that equation if the eigenvalues
are exchanged with them, and rotating directions associated with
distinct eigenvalues generally destroys the individual eigenvector
equations. A scientifically useful alignment procedure must keep these
operations separate.

Consider soil variables standardized before PCA. An eigenvector
representing an acidity gradient may have positive entries for some
elements and negative entries for others. Multiplying the vector by
minus one changes which end of the score axis is described as positive,
but it does not change distances, reconstruction, variance explained or
the sign-invariant contributions. If the scores are not negated at the
same time, however, the reconstruction changes sign along that component
and the plotted observations no longer correspond to the displayed
directions. A valid alignment transforms all linked representations
together. A table of loadings that has been independently sign-corrected
cannot safely be joined to raw scores by the column heading PC1 alone.

There is also an important distinction between an empirical reference
axis and a population axis. The fitted reference loading matrix is
itself random under repeated sampling from a population. Alignment asks
how a bootstrap direction compares with that particular reference. It is
not a procedure for proving that the reference direction is uniquely
identifiable in the population. In a population with exactly equal first
two eigenvalues, no scientific meaning should be attached to a
particular ordered basis solely because the reference sample eigenvalues
happen to differ. Conversely, if a sample has almost equal roots,
thresholding its relative gaps may conservatively withhold axis
summaries even when the population roots are distinct. The sample
diagnostic is a useful descriptive check, not a statistical test of
population multiplicity. A stable retained plane and a stable first
eigenaxis are separate propositions, requiring separate evidence.

#### Three geometries with three answers

Let $`A`$ be the $`p\times k`$ matrix of reference eigenvectors and
$`B`$ the corresponding matrix from a bootstrap draw, both orthonormal
in the coordinates of their processed variables. Individual spectral
order is defined by descending eigenvalues. Matched-axis order is
defined by a one-to-one correspondence of directions to the reference.
The leading spectral subspace of dimension $`j`$ is defined by the first
$`j`$ directions in the original descending order of each fit. These
definitions may agree when roots are clearly separated, but they do not
agree by construction.

Suppose the reference describes a first direction associated with
overall vigor and a second associated with nutrient balance. A draw in
which the second direction has the largest eigenvalue can yield a
perfect correspondence after permutation. The matched vigor axis is then
assigned the second draw eigenvalue. Calling it the first *spectral*
eigenvalue of that draw would be false. A retained prefix of dimension
one in that draw consists of its original largest-variance direction,
not the direction most similar to the reference first axis. This
distinction matters for the bootstrap subspace summaries:
[`pca_boot_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)
always uses the original leading prefix when summarizing joint captured
variance. It does not take the first $`j`$ columns of the aligned matrix
merely because they carry reference labels.

The geometry is in processed-variable coordinates. When scale factors
are refitted in each draw, an orthonormal vector in standardized
coordinates does not necessarily represent the same raw-unit direction
across samples. If $`D`$ is the diagonal matrix of scales, the score for
raw centered observations uses coefficients $`D^{-1}v`$. These
coefficient vectors generally are not orthonormal in the raw Euclidean
metric. A dot product between standardized-coordinate eigenvectors is a
comparison of standardized analysis directions, not a comparison of raw
slopes in physical units. For an application in which raw nutrient-unit
coefficients are the actual scientific target, one should formulate an
explicit comparison in a common metric. The alignment module does not
automatically do that transformation; its geometry is deliberately
labeled.

#### Sign indeterminacy and assignment

Let $`M=A^\top B`$ be the matrix of inner products. For an orthonormal
basis, each entry lies in the interval from minus one to one. Maximizing
an entry without regard to its sign is inappropriate because a vector
and its negative are equivalent directions. A natural similarity of two
one-dimensional subspaces is the absolute inner product, or the cosine
of the acute angle between them. We seek a permutation $`\pi`$ of the
retained draw columns that maximizes

``` math
\sum_{h=1}^k |M_{h,\pi(h)}|.
```

This is a linear assignment problem. The constraint that each column is
used once matters. Independent nearest-neighbor choices can assign the
same draw column to multiple reference axes. Greedy assignment can also
be suboptimal: choosing the globally largest remaining entry may prevent
a much stronger total assignment. The implementation uses a global
assignment routine, followed by the sign
$`s_h=\operatorname{sign}(M_{h,\pi(h)})`$ for each assigned pair, with a
deterministic convention when the inner product is zero. A
zero-similarity match is never eligible for individual-axis
interpretation.

The signs and permutation can be assembled as an orthogonal
signed-permutation matrix $`H`$. The aligned loadings and scores are
$`B H`$ and $`T^*H`$, respectively. Their retained reconstruction
remains identical because

``` math
(T^*H)(BH)^\top=T^*HH^\top B^\top=T^*B^\top.
```

The diagonal covariance of the draw scores is reordered into
$`H^\top\Lambda^*H`$. The sign factors cancel in this covariance; the
eigenvalues are permuted rather than sign changed. The
correlation-loading matrix is transformed by the same signed
permutation. Contribution percentages are unaffected by sign but do
change their column labels after permutation. This is why the joint
table must carry the original draw component index as well as the
reference component name.

A small numerical example makes the bookkeeping concrete. Suppose the
reference is the first two coordinate vectors and the draw matrix has
columns $`-e_2`$ and $`e_1`$, with draw eigenvalues 2.2 and 1.8. The
absolute similarity matrix has zeros on the diagonal and ones off it.
The unique optimal assignment sends reference PC1 to draw PC2 and
reference PC2 to draw PC1. The signs are plus and minus, respectively.
The aligned columns are $`e_1,e_2`$, and their eigenvalues are 1.8 and
2.2, in that order. Their total retained variance remains four. The
prefix of one original draw eigenvector, however, is the line spanned by
$`e_2`$. The matched first line and original leading line are
orthogonal. A correct report can say that the two-dimensional subspace
is identical and the original ordering has changed. It should not say
that the leading eigenvalue remains attached to the reference first
direction.

In many applications the two retained draw columns together form a good
approximation of the reference plane. Yet a reference direction that
rotates into an omitted component cannot be recovered by matching only
retained columns. The procedure does not search outside those columns,
because the raw retained fit carries only them. The full spectrum is
still used to diagnose the gap to the first omitted component. If such a
boundary is narrow, selecting a larger retained subspace may be
scientifically sensible, provided it was justified independently of the
desired numerical outcome. Refit the analysis under a new dimension and
report it as a sensitivity analysis, rather than silently changing the
dimension of individual bootstrap attempts.

#### Why the boundary gap is different from the internal gap

For descending eigenvalues $`\lambda_1\ge\cdots\ge\lambda_p`$, define
the adjacent relative gap $`g_h=(\lambda_h-\lambda_{h+1})/\lambda_h`$
for positive $`\lambda_h`$ and $`h<p`$. At the end of the full spectrum
the convention is an infinite boundary gap; structural omitted
directions are padded with zeros where necessary. The local gap of an
internal individual axis is the smaller of its neighboring gaps. For PC1
it is the gap to PC2; for a retained PC2 it also considers PC3, even
when PC3 is not retained. This addresses the fact that an axis can be
poorly separated from either neighbor.

The exact
[`pca_align_draw()`](https://wep69.github.io/pcaLab/reference/pca_align_draw.md)
eligibility rule requires the reference local gap and the draw local gap
at the matched spectral rank both to exceed the user-specified
tolerance, and the matched absolute similarity to be at least the
specified minimum and strictly positive. The default relative gap
threshold is 0.05 and the default similarity threshold is 0.7. The
comparison of gap to threshold is strict. A relative gap equal to 0.05
is not separated under that rule. The subspace of dimension $`j`$
instead requires the reference and draw boundary gaps at $`j`$ to exceed
the threshold. It does not use an additional principal-angle cutoff for
eligibility. A draw with a large observed principal angle can therefore
enter a boundary-separated subspace summary; the angle distribution must
still be inspected. The boundary diagnostic alone does not prove that
the plane is precisely estimated.

A simple perturbation argument motivates this difference. Let a
symmetric reference covariance be $`S`$ and let a small perturbation be
$`E`$. Write a perturbed unit eigenvector as $`v_h+\delta v_h`$ with
first-order orthogonality $`v_h^\top\delta v_h=0`$. Project the
perturbed eigenvector equation onto another reference eigenvector
$`v_l`$. Keeping first-order terms yields

``` math
v_l^\top\delta v_h\approx\frac{v_l^\top E v_h}{\lambda_h-\lambda_l},\qquad l\ne h.
```

A small spectral denominator can magnify a small covariance
perturbation. This first-order expression assumes distinct roots and
perturbations small relative to the gaps; it breaks down near a tie,
precisely where a stable direction cannot be inferred from the
approximation. The corresponding leading subspace projector can still be
stable when its separation from the complement is large, even if basis
vectors inside the retained plane rotate. For a two-dimensional plane,
exchange of two nearly equal internal eigenvalues is a rotation of the
basis inside the plane and need not change the plane itself. This
mathematical argument explains why the local diagnostic and boundary
diagnostic address different estimands. It does not calibrate either
diagnostic as a formal test or guarantee perturbation bounds for an
arbitrary nonclassical estimator.

### Case A. Prescribed separated and near-tied spectra

The independent experiment accompanying this chapter constructs two
fixed matrices with 80 observations and four standardized variables. The
construction begins with a column of ones and four random columns, then
uses a QR decomposition to find four orthonormal centered observation
directions. Multiply by the square roots of 79 times the prescribed
eigenvalues and by the transpose of a four-by-four orthonormal Hadamard
basis. Each variable has unit sample variance because the squares of all
entries of the basis are one quarter and the prescribed eigenvalues sum
to four. This yields exactly the desired sample correlation spectra, to
floating-point precision. The construction is a teaching reference, not
a random population trial. The seed and calculation are available in
`build_reference.py`.

The separated spectrum is 2.4, 0.9, 0.5 and 0.2. The first local gap is
0.625. The second local gap is the smaller of 0.625 and the gap between
0.9 and 0.5, approximately 0.4444. The leading two-dimensional prefix is
separated from its complement by the latter gap. The near-tied spectrum
is 1.60, 1.58, 0.60 and 0.22. Its first gap is 0.0125, below the default
threshold, whereas the boundary gap after PC2 is approximately 0.6203.
Both individual retained axes fail the reference local-gap gate. No
number of new draws can make the reference gate pass. The plane is still
eligible in principle. This result concerns the fixed-sample threshold
policy, not the probability that a true population eigenvalue is
repeated.

![Reference sample eigenvalues of the separated, near-tied and G07
matrices.](figuresR07/v24_01.svg)

Reference sample eigenvalues of the separated, near-tied and G07
matrices.

For each fixed matrix, 499 IID resamples were generated in NumPy, with
recentering and rescaling at every draw. The independent script solves
the assignment with SciPy, computes the same local and boundary
diagnostics from the full spectra, and checks that aligned columns
remain orthonormal and that contribution totals remain 100 percent. The
independent results are not obtained by executing
[`pca_boot_align()`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md).
They provide a transparent numerical oracle for the teaching
construction and expected qualitative differences. The bootstrap samples
are conditional on the fixed constructed data, so the observed
distributions are not a study of nominal coverage for a population
parameter.

| Target                               | Separated | Near tie |
|--------------------------------------|----------:|---------:|
| Attempts                             |       499 |      499 |
| PC1 eligible                         |       499 |        0 |
| PC2 eligible                         |       497 |        0 |
| Leading plane eligible               |       498 |      499 |
| Both individual axes eligible        |       497 |        0 |
| PC1 assigned to draw PC2             |         0 |      257 |
| Median matched PC1 angle (degrees)   |     2.251 |    8.649 |
| Median maximum plane angle (degrees) |     1.020 |    1.576 |

The matched PC1 angle is computed for all draws as a descriptive
diagnostic, not only eligible ones. A median angle of approximately 8.65
degrees in the near-tie case is not evidence that the first direction is
well identified. An optimal assignment deliberately chooses a nearby
retained direction and can reduce the angle compared with a fixed
ordering. In that scenario more than half the attempts assign reference
PC1 to draw PC2. A spectral ordering report would therefore tell a
different story from a matched-angle report. The table exposes this
effect rather than hiding it through alignment.

![Distribution of the matched first-axis angle across 499 draws per
constructed matrix.](figuresR07/v24_02.svg)

Distribution of the matched first-axis angle across 499 draws per
constructed matrix.

![Distribution of the maximum principal angle of the original leading
planes.](figuresR07/v24_03.svg)

Distribution of the maximum principal angle of the original leading
planes.

![Eligibility of PC1 and of the leading two-dimensional plane relative
to all attempts.](figuresR07/v24_04.svg)

Eligibility of PC1 and of the leading two-dimensional plane relative to
all attempts.

The plane angle distributions are both small in this constructed
example. That outcome is compatible with considerable ambiguity of its
internal basis. In a crop trial, a plane might summarize a combined
nutrient-response gradient involving two competing mechanisms whose
relative prominence changes from one sample to another. If the
directions are poorly identified, a statement about the plane as a joint
representation can be more defensible than attaching a different
physiological name to PC1 and PC2. The interpretation must still follow
the measurement context, not the signs of standardized loadings alone. A
small plane angle is an assessment of geometry; it does not establish
the biological mechanism causing covariation.

The following R recipe creates a corresponding fixed-spectrum
construction, with R-generated observation directions rather than the
exact NumPy random sequence. It should reproduce the theoretical
reference roots, not the same bootstrap counts. For a deterministic
cross-language comparison, share the actual numerical matrix and
bootstrap index maps rather than merely using the same integer seed
across different RNG implementations.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``2401``)`\
`Q`` ``<-`` `[`qr.Q`](https://rdrr.io/r/base/qraux.html)`(`[`qr`](https://rdrr.io/r/base/qr.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``1``,`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``80``*``4``)``,``80``,``4``)``)``)``)``[``,``2``:``5``]`\
`H`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``1``,``1``,``1``,``-``1``,``1``,``-``1``,``1``,``1``,``-``1``,``-``1``,``1``,``-``1``,``-``1``,``1``)``,``4``,``4``)``/``2`\
`make_x`` ``<-`` ``function``(``e``)`` ``{`\
`  ``z`` ``<-`` ``Q`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`diag`](https://rdrr.io/r/base/diag.html)`(`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``79``*``e``)``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``H``)`\
`  `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``z``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"V"``,``1``:``4``)`\
`  ``z`\
`}`\
`x1`` ``<-`` ``make_x``(`[`c`](https://rdrr.io/r/base/c.html)`(``2.4``,``.9``,``.5``,``.2``)``)`\
`x2`` ``<-`` ``make_x``(`[`c`](https://rdrr.io/r/base/c.html)`(``1.6``,``1.58``,``.6``,``.22``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`eigen`](https://rdrr.io/r/base/eigen.html)`(`[`cor`](https://rdrr.io/r/stats/cor.html)`(``x2``)``,symmetric``=``TRUE``)``$``values``,`\
`                           `[`c`](https://rdrr.io/r/base/c.html)`(``1.6``,``1.58``,``.6``,``.22``)``,tolerance``=``1e-10``)``)``)`\
`for`` ``(``x`` ``in`` `[`list`](https://rdrr.io/r/base/list.html)`(``x1``,``x2``)``)`` ``{`\
`  ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``,scale``=``TRUE``,ncomp``=``2``)`\
`  ``b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,confirm``=``TRUE``)``,``49``,seed``=``2402``)`\
`  ``a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``,gap_tol``=``.05``,min_similarity``=``.7``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``axis_summary``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``subspace_summary``)`\
`}`

### Case B. Procrustes, principal angles and a non-diagonal covariance

The orthogonal Procrustes problem finds the rotation (including
reflections) that minimizes the squared Frobenius distance between two
orthonormal basis matrices of the same dimension. Schönemann (1966)
provides the mathematical foundation of this problem. In the current
workflow it is a separate subspace diagnostic and coordinate display,
not the definition of matched eigenaxes. To derive it, let $`A_j`$ and
$`B_j`$ contain the original leading $`j`$ reference and draw
eigenvectors. Seek an orthogonal $`Q`$ minimizing $`\|B_j Q-A_j\|_F^2`$.
Expand the trace:

``` math
\|B_jQ-A_j\|_F^2=2j-2\operatorname{tr}(Q^\top B_j^\top A_j).
```

Let $`B_j^\top A_j=U D W^\top`$ be an SVD with nonnegative singular
values $`d_i`$. With $`M=U^\top QW`$ orthogonal, the trace to maximize
is $`\sum_i d_i M_{ii}`$. Since $`M_{ii}\le1`$, it cannot exceed
$`\sum_i d_i`$, and this upper bound is attained by taking $`M=I`$. Thus
a minimizing rotation is $`Q=UW^\top`$. If some singular values vanish
the minimizing rotation need not be unique. The singular values
themselves give the cosines of the principal angles
$`\theta_i=\arccos(d_i)`$, which are invariant to orthonormal changes of
basis inside either subspace. Roundoff may make a computed singular
value slightly greater than one, so it should be clipped before applying
the inverse cosine, as in the implementation.

The projector onto the reference subspace is $`P_A=A_j A_j^\top`$, and
onto the draw subspace $`P_B=B_j B_j^\top`$. Both are symmetric
idempotent matrices of trace $`j`$. Their squared Frobenius distance is

``` math
\|P_A-P_B\|_F^2=2j-2\operatorname{tr}(A_j^\top B_jB_j^\top A_j)=2\sum_i(1-d_i^2).
```

This identity provides a useful independent check of the principal-angle
implementation. A maximum angle indicates the worst direction of
subspace disagreement, whereas the average squared cosine summarizes the
entire spectrum of canonical angles. Two pairs of subspaces can have the
same largest angle but different projector distances. In a
four-dimensional retained space, for example, three small angles and one
large angle need not represent the same degree of overall disagreement
as four moderately large angles. Reporting only the average can conceal
a particular unstable direction; reporting only the maximum can conceal
good agreement elsewhere. Both diagnostics are useful in scientific
interpretation.

To see why a Procrustes-aligned coordinate is not generally an
eigenaxis, take a two-dimensional spectral score covariance
$`\Lambda=\operatorname{diag}(2,1)`$ and rotate the basis through 35
degrees. Let the observed draw basis be $`B=A R`$, where $`R`$ is that
rotation. Its plane is identical to the reference plane, so both
principal angles and the projector distance are zero. The Procrustes
transformation returning the draw basis to the reference basis is
$`Q=R^\top`$. Its score covariance is $`Q^\top\Lambda Q`$. The
off-diagonal entry in the orientation chosen in the independent
calculation is approximately 0.469846. The eigenvalues of this full
rotated covariance remain 2 and 1, but its diagonal entries are not
generally those eigenvalues. The rotated scores are correlated. A
loading component computed using a diagonal matrix of the original
eigenvalues and the rotated basis would therefore produce a misleading
contribution table.

![Score covariance after the 35-degree Procrustes alignment;
off-diagonal covariance is not a computational
failure.](figuresR07/v24_05.svg)

Score covariance after the 35-degree Procrustes alignment; off-diagonal
covariance is not a computational failure.

The reconstructed matrix is preserved when rotating both scores and
loadings with the same orthogonal $`Q`$. This is a useful property for
visualization, because score coordinates can be expressed in a basis
close to that of the reference without altering the retained
reconstruction. But it is not evidence that the variance assigned to
each rotated coordinate is a principal eigenvalue. For a contribution
analysis referring to the original draw, use matched sign-permuted axes
if individually eligible, or a joint subspace measure constructed from
the original spectral prefix. For a report showing a rotated cloud,
label the coordinates as Procrustes-aligned subspace coordinates and
include their full covariance when relevant. Do not label them PC1 and
PC2 with percentages copied from the reference figure. Fisher and
colleagues (2016; see also the published correction) discuss the danger
of removing rotational variation when that variation is part of the
sampling uncertainty of interest. The package keeps the different
representations separate for this reason.

\
`A`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``3``)``[``,``1``:``2``]`\
`theta`` ``<-`` ``35``*``pi``/``180`\
`R`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``theta``)``,`[`sin`](https://rdrr.io/r/base/Trig.html)`(``theta``)``,``-`[`sin`](https://rdrr.io/r/base/Trig.html)`(``theta``)``,`[`cos`](https://rdrr.io/r/base/Trig.html)`(``theta``)``)``,``2``,``2``)`\
`B`` ``<-`` ``A`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``R`\
`sv`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``B``,``A``)``)`\
`Q`` ``<-`` ``sv``$``u`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``sv``$``v``)`\
`C`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Q``,`[`diag`](https://rdrr.io/r/base/diag.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``)``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``Q``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``B`[`%*%`](https://rdrr.io/r/base/matmult.html)`Q``-``A``)``)``<``1e-10``,`\
`          `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``A``)``-`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``B``)``)``)``<``1e-10``,`\
`          `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`eigen`](https://rdrr.io/r/base/eigen.html)`(``C``,symmetric``=``TRUE``)``$``values``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``)``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``C``)`

The same derivation applies to the score covariance of any retained
orthonormal classical PCA prefix. It does not apply automatically to
sparse loading matrices with nonorthogonal columns or to coordinates
from nonlinear embeddings. The design-bootstrap plan restricts the fit
type to centered classical PCA precisely to avoid applying these
identities outside their assumptions.

### Case C. A nutrient study and the problem of aligning to the wrong reference

The G07 teaching dataset contains 72 synthetic plant nutrition records.
Five measured nutrient variables are active, and yield is kept as a
supplementary outcome rather than included in the PCA. Standardization
ensures that measurements on different numerical scales contribute
according to the correlation geometry. The scientific question is
whether the major nutrient profiles can be interpreted consistently when
the same sampling mechanism is repeated. In this example, assume for
teaching purposes that the records are independent comparable units;
this assumption must be reassessed if real samples come from multiple
plants per plot, sites, or laboratories. The independent reference
experiment finds that 499 of 499 attempts satisfy PC1 eligibility, 498
satisfy the joint two-axis gate, and 499 satisfy the leading-plane
boundary gate. These are properties of this dataset and its empirical
resampling law, not general performance claims for nutrient data.

An important practical question is which fit to use as reference.
Suppose two agronomists analyze the same data, one using classical
covariance PCA and one correlation PCA. Both return five-by-two
orthonormal loading matrices. Their columns have the same nutrient
names, so a numerical inner product can be computed. However, the axes
are defined in different metrics; a large similarity does not justify
treating the fits as repeated draws of the same estimand. Similarly, if
one fit uses the first four nutrients and another uses all five, their
direction vectors do not even inhabit the same coordinate space. The
aligner checks row and column identities and validates classical
spectral identities. These protections should not be bypassed by
renaming columns or dropping variables after the fit. The analyst must
establish a common data definition before interpreting the geometry.

A related problem occurs with changing centering and scaling across
bootstrap draws. The empirical correlation PCA of a standardized sample
estimates directions in a standardized coordinate system, where each
variable is measured relative to its sample standard deviation. A
reference with one nutrient nearly constant may give a very different
geometric interpretation after rescaling a draw in which the variance is
larger. The module checks the processed standard deviations and uses the
processed-variable coordinates consistently, but it does not remove
uncertainty in the scale estimates. That is part of the refitted
estimator. For a scientific question about nutrient concentrations per
gram rather than standardized relative variation, report a separate
covariance analysis and make the distinction explicit.

The code below demonstrates the workflow without requesting a production
number of draws. Examine one compact draw before the full alignment. The
raw draw carries loadings, scores, correlation loadings, retained and
full eigenvalues and processed standard deviations. Use the raw spectral
prefix for a projector calculation, then compare the assigned columns
returned by the aligner. Verify the correspondence of assigned
eigenvalues and transformed scores, rather than checking only the
visually similar loading matrix.

\
`g`` ``<-`` ``read_r07``(``"G07"``)`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"N_g_kg"``,``"P_g_kg"``,``"K_g_kg"``,``"Ca_g_kg"``,``"Mg_g_kg"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``g``[``cols``]``,scale``=``TRUE``,ncomp``=``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,confirm``=``TRUE``)``,``49``,seed``=``2403``)`\
`i`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``b``$``ledger``$``status``==``"valid"``)``[``1``]`\
`if`` ``(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``i``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"No valid draw; inspect ledger"``)`\
`a1`` ``<-`` `[`pca_align_draw`](https://wep69.github.io/pcaLab/reference/pca_align_draw.md)`(``f``,``b``$``draws``[[``i``]``]``)`\
`raw`` ``<-`` ``b``$``draws``[[``i``]``]`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``a1``$``eigenvalues``)``,`\
`                    `[`unname`](https://rdrr.io/r/base/unname.html)`(``raw``$``eigenvalues``[``a1``$``axis``$``draw_component``]``)``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a1``$``scores`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``a1``$``loadings``)``-`\
`                  ``raw``$``scores`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``raw``$``loadings``)``)``)``<``1e-8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a1``$``axis``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``a1``$``subspaces``[[``2``]``]``$``score_covariance``)`\
`a`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``axis_summary``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``a``$``subspace_summary``)`

When reviewing a result object, start with the ledger. A refit can be
invalid, in which case no geometric alignment is possible. An apparently
valid refit can fail alignment if the compact draw is inconsistent, for
example because its score covariance no longer equals the diagonal
eigenvalue matrix. Those are separate statuses. An aligned draw can have
an individually ineligible axis because the reference or matched draw
gap is small or the similarity too low. An ineligible axis is still
present as diagnostic information, but should not contribute to an
interval for a well-identified direction. For each prefix there is an
independent boundary flag. The reader should verify all these
denominators before examining a confidence limit or a selection
frequency.

#### Sensitivity to the diagnostic thresholds

Thresholds for local eigengaps and matching similarities are descriptive
operating decisions. The values 0.05 and 0.7 are not critical values
from a sampling distribution of eigenvectors. They can be useful default
screening settings because they are explicit, reproducible, and
relatively easy to explain. A report should not say that an eigenaxis is
statistically significant because its relative gap exceeds 5 percent.
Nor should it say that the population axes are equal when the sample gap
is smaller than 5 percent. In an exploratory analysis, a predeclared
sensitivity comparison can describe how much the count of interpretable
axes depends on the thresholds. For instance, evaluate gap tolerances
0.02, 0.05 and 0.10 with the same raw attempts and same matching
algorithm, without altering the estimated eigenvectors. Then examine the
principal-angle summaries independently. Increasing the gap tolerance
must not increase eligibility when all other information is fixed;
increasing the similarity threshold likewise cannot add eligible axes.
The empirical frequency conditional on the newly reduced set can
increase or decrease, because its denominator changes.

The comparison should preserve the reference fit and raw attempts.
Rerunning the bootstrap with a different seed for each threshold mixes
simulation variability with threshold sensitivity. The code supports
re-aligning the same raw object at a new diagnostic threshold. If the
output is too large, the control `keep_projections=FALSE` removes
redundant rotated scores and loadings while preserving the separate
diagnostics, matched geometry and rotated score covariance. This is a
storage decision, not an adjustment of the statistical criterion. In a
research workflow where only the stability table and subsequent variable
summaries are required, keeping full rotated projections for every
prefix and every attempt may be unnecessary. The code should not claim
that discarded projections can later be recovered from the compact
aligned object without access to the relevant raw draw and rotation.

An especially instructive test sets a threshold higher than the
reference gap. All draws then fail the corresponding reference
criterion, even if their own eigenvalues are well separated and their
loadings are close to the reference. This behavior is intentional. A
numerical result of zero eligible draws means that the selected
conditional target is not reported under the current policy. It is not
zero variance of the eigenvector, not zero contribution, and not
evidence that the variable is unimportant. Lowering the threshold purely
to obtain a desired interval after observing failure is a change of
analysis plan. If explored, it must be described as sensitivity rather
than a predeclared primary analysis.

\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``,scale``=``TRUE``,ncomp``=``2``)`\
`b`` ``<-`` `[`pca_boot_design`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)`(`[`pca_boot_plan`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)`(``f``,``"iid"``,confirm``=``TRUE``)``,``49``,seed``=``2410``)`\
`lo`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``,gap_tol``=``.02``,min_similarity``=``.70``)`\
`hi`` ``<-`` `[`pca_boot_align`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)`(``b``,gap_tol``=``.10``,min_similarity``=``.70``,`\
`                     control``=`[`pca_boot_control`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)`(``keep_projections``=``FALSE``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``hi``$``axis_summary``$``n_eligible``<=``lo``$``axis_summary``$``n_eligible``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``lo``$``axis_summary``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``hi``$``axis_summary``)`

#### Communicating subspace stability to experimental scientists

A field trial report often presents a biplot with treatment means and
then draws physiological conclusions from the signs of the first two
loading vectors. Before adding a stability statement, specify whether
the figure is based on individual plot observations or estimated
treatment profiles. A bootstrap that recomputes the treatment means may
produce a much lower effective rank than a bootstrap of individual
observations, even with the same set of original measurements. The
eigenvalue boundary after the second retained axis might depend on five
treatment profiles rather than 30 original observations. The resampling
design does not guarantee identifiable directions when the number of
profiles is small. Discuss rank and eigengaps in the geometry being
interpreted, not the number of source rows alone.

If the first two eigenaxes are individually unstable but their leading
plane is stable, a plot of the reference plane can remain informative as
a description. Add a statement that its orientation is
reference-specific. Use stable joint metrics, such as cumulative
captured variance of each nutrient, rather than assigning a fixed
biological role to one nearly tied axis. If the plane itself is
unstable, a two-dimensional display may not adequately summarize the
research question, and a different dimensionality or a non-PCA analysis
may be needed. A stable plane also does not imply that every score
position is measured precisely: the uncertainty of estimated treatment
coordinates and the uncertainty of the fitted variable subspace are
different aspects of the analysis. The package’s angle metrics concern
the latter, while uncertainty of projected means would require a
corresponding target and sampling calculation.

In a manuscript, include a table of reference eigenvalues and relative
gaps, the attempted, refit-valid, aligned and eligible counts, the
threshold policy, and summaries of principal angles or projector
distances. When publishing a rotated plot, identify the reference basis
and rotation procedure, and do not give eigenvalue interpretations to
the resulting individual rotated coordinates. A concise statement such
as “the leading two-dimensional processed-variable subspace was more
reproducible than its individual ordered eigenaxes under the specified
unit bootstrap” is appropriate only when the quantitative diagnostics
support it. The adjective reproducible here describes empirical sampling
geometry, not exact reproducibility of the software installation. Keep
computational validation and scientific stability conceptually separate.

#### Exact multiplicity, effective dimension and the choice of an invariant target

In a positive-definite covariance matrix whose largest eigenvalue has
multiplicity two, any orthonormal basis of the corresponding
two-dimensional eigenspace solves the same maximum-variance problem. For
an exact pair of equal eigenvalues, the diagonal spectral covariance
restricted to that plane is a multiple of the identity. Rotating its
basis really does preserve the eigenvector equations because every
vector in that plane is an eigenvector with the same root. This
exceptional case should not be confused with the general near-tie case
where the eigenvalues are close but unequal: in the latter a rotation
that preserves the plane need not preserve the individual equations. A
numerical eigensolver can choose a reproducible basis for one matrix by
its internal conventions, yet a tiny change in the input can change that
basis radically. This is mathematical nonidentifiability rather than
failure of numerical software.

Suppose an experiment yields a leading plane with two close roots and
clear separation from the remaining spectrum. A scientifically defined
direction inside that plane can still be introduced, but it is no longer
a purely ordered principal axis. For example, an agronomist might define
a direction through the projection of a predetermined nutrient contrast
vector into the plane. Provided the contrast has a nonzero projection,
normalize that projection to obtain a reference-oriented direction. Its
stability can be assessed by applying the same construction to each
draw, with separate checks on the projected contrast norm. Such a target
depends on an external scientific definition, not just on the order of
the roots. It would need a dedicated implementation and validation; it
is not what the current matched-axis summaries estimate. A post hoc
direction chosen to maximize a visually appealing treatment separation
would pose yet another problem because its selection would need to be
included in the analysis pipeline.

There is a complementary issue when the retained subspace spans all
positive spectral directions. In a rank-deficient centered data matrix,
an orthonormal basis of the image can be unique as a subspace without
every positive root being well separated internally. A boundary at the
last positive root is measured relative to the next structural zero.
This may produce a large boundary gap even when that last root is very
small in absolute terms. The software checks numerical non-nullness in
addition to relative gaps, and its prefix geometry uses the actual
available spectrum. Relative gaps are dimensionless and useful across
common rescalings of the covariance, but they do not substitute for rank
checks or for the scale of perturbations induced by the sampling design.
A large relative gap involving a tiny root is not evidence that the
corresponding direction is biologically useful.

A complementary diagnostic is to compare the magnitude of the covariance
perturbation with the relevant absolute separation. If covariance
matrices are expressed in the same processed-coordinate definition, the
spectral norm of their difference can be compared with the reference gap
between the retained spectrum and its complement. This can help explain
a large principal angle. It is not a direct confidence limit,
particularly when standard deviations are re-estimated in each attempt.
The angular diagnostics already provided are directly interpretable for
the specified processed metric; a perturbation analysis may supplement
them. For publication, it is often clearer to give the reference
eigenvalues, the relative and absolute gaps, and the actual empirical
angles than to report a single classification of stable or unstable.
Explain why the target is an axis, a leading prefix, or a scientific
contrast direction. This final choice concerns what the study is trying
to learn and cannot be delegated to the assignment algorithm.

### Exercises with worked solutions

**Exercise 1.** Let a draw have loadings $`[-e_2,e_1]`$ and eigenvalues
2.2 and 1.8. The reference is $`[e_1,e_2]`$. Find the assignment, signs
and matched eigenvalues. What is the angle between the original leading
one-dimensional subspaces?

**Solution.** The reference first column corresponds to draw column two
with positive sign; reference column two corresponds to draw column one
with negative sign. The matched eigenvalues are 1.8 and 2.2. The
original first spectral lines are orthogonal, so the angle is 90
degrees. The matched directions are identical to the reference; the
two-dimensional projector is also identical. The three statements
concern different geometries and are not contradictory.

**Exercise 2.** A reference spectrum is 2.0, 1.95, 0.04 and 0.01. Under
a relative gap threshold of 0.05, which of the first two reference axes
passes its local-gap requirement? Does the reference leading plane pass
its boundary requirement?

**Solution.** The first adjacent gap is 0.025. The next is approximately
0.9795. PC1 fails because its local gap is 0.025; PC2 also fails because
its local gap is the smaller of 0.025 and 0.9795. The boundary after PC2
is 0.9795 and passes. The draw-specific gates must still be checked. An
individual interval should be withheld under the stated rule even if the
plane is eligible.

**Exercise 3.** Two leading planes have principal angles 0 and 30
degrees. Find their mean squared cosine, largest angle and projector
distance.

**Solution.** The squared cosines are one and three quarters. Their mean
is 0.875 and the maximum angle is 30 degrees. The squared projector
distance is twice the sum of one minus these cosines squared, which is
0.5. The distance is therefore approximately 0.7071. The numerical
values are invariant under orthogonal rotations inside each plane. They
do not specify the contribution of a particular variable, which requires
the loadings themselves.

**Exercise 4.** An aligned draw has rotated score covariance with
diagonal entries 1.5 and 1.5, and off-diagonal entries 0.5. Can the two
rotated coordinates be assigned eigenvalues 1.5 and 1.5? What are the
actual eigenvalues of their covariance?

**Solution.** No. The eigenvalues of this symmetric matrix are two and
one. The rotated coordinates each have variance 1.5 but are correlated.
A Procrustes rotation changes the basis representation and leaves the
covariance eigenvalues invariant, rather than forcing the new
coordinates to remain principal directions. Report the full covariance
or refer to the original spectral axes for eigenvalue-based metrics.

**Exercise 5.** In 400 attempts, 390 refits succeed, 380 alignments
succeed, PC1 passes in 310 draws, and the leading plane passes its
boundary gate in 360. The threshold requires 80 percent of all attempts.
Which target satisfies the fraction requirement? What can be concluded
about angular stability?

**Solution.** The axis passes in 77.5 percent and the plane in 90
percent of all attempts. Only the plane satisfies the fraction
requirement, assuming the absolute count requirement is also met. The
boundary gate does not impose a maximum angle; the observed
principal-angle distribution must be examined independently. These
counts by themselves do not prove that the plane is concentrated within
a particular angular tolerance, nor do they establish confidence
interval coverage.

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

Schönemann, P. H. (1966). A generalized solution of the orthogonal
Procrustes problem. *Psychometrika*, 31, 1–10.
[DOI](https://doi.org/10.1007/BF02289451).

Fisher, A., Caffo, B., Schwartz, B., & Zipunnikov, V. (2016). Fast,
exact bootstrap principal component analysis for p \> 1 million.
*Journal of the American Statistical Association*, 111(514), 846–860.
[DOI](https://doi.org/10.1080/01621459.2015.1062383). See also the
[published correction](https://doi.org/10.1080/01621459.2016.1270064).
