# PCA Foundations: Rotation, Eigenvalues, Eigenvectors, SVD, and Reconstruction

**Reading edition for pcaLab 0.8.0.9008.** The chapter contains
mathematical derivations, synthetic registry datasets, independent
numerical reference figures and R recipes. All R examples are
intentionally unevaluated. No R package output, performance measurement,
or runtime validation is claimed. The original infographic is a
conceptual summary; the five additional figures are independent
calculations and explicitly labeled.

![Original infographic for v01, preserved from
09D.](figures09D/pcaLab_01.svg)

Original infographic for v01, preserved from 09D.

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

## Part I. Scientific motivation and the geometry of projection

A researcher who measures crop yield, canopy height, leaf nitrogen and
leaf phosphorus is not merely collecting four independent descriptions.
The variables may respond jointly to resource availability, genotype and
measurement conditions. Their joint variability can be studied
geometrically without assuming that the same process drives every
variable. PCA describes the directions of greatest variation in a
precisely defined data space. The classical geometric formulation goes
back to Pearson ([1901](#ref-Pearson1901)); the statistical formulation
of components was developed by Hotelling ([1933a](#ref-Hotelling1933)).
A modern overview is provided by Jolliffe and Cadima
([2016](#ref-JolliffeCadima2016)). This chapter derives the geometry
first, then connects it with the algorithms and teaching functions of
pcaLab. It is a companion to the integrated workflow, not a replacement
for the experimental-design and inferential chapters.

The scientific problem determines the rows and columns of the matrix. A
row may represent a plot, a treatment profile, or a sample from a soil
survey. An active column is a quantitative variable included in the
calculation. An identifier, treatment name or block number cannot be
turned into an active quantitative variable merely by coding it with
integers. For example, assigning the labels A, B, C the numbers 1, 2, 3
would introduce arbitrary distances into the data. Supplementary labels
may be used for interpretation after fitting. If the row represents a
mean rather than a plot, the geometry describes a different object.
Equal distances in that geometry are not distances among experimental
plots.

### Learning objectives

After this chapter, the reader should be able to derive the Rayleigh
quotient, derive the eigenvector equation from a constrained
maximization, connect covariance eigendecomposition with singular value
decomposition (SVD), reconstruct observations at any admissible rank,
distinguish changes of axis sign from changes of subspace, and verify
exact matrix identities independently of the package. Three
complementary cases are used: a four-row matrix solved by hand, a
synthetic crop experiment in G01, and a near-tie example supplemented by
the high-dimensional G12 matrix. None of these cases constitutes
empirical evidence of agronomic treatment effects.

### Points, axes and rotations

Let a numerical data matrix have $`n`$ rows and $`p`$ columns, and let
$`\mathbf x_i`$ denote row $`i`$ written as a column vector when used in
vector formulas. A centered observation is
$`\mathbf z_i=\mathbf x_i-\overline{\mathbf x}`$. Centering translates
the origin from zero in the measurement units to the sample centroid. It
preserves all pairwise differences. It is not the same operation as
standardizing, which additionally changes lengths and angles. Centering
is essential when variance is defined around the sample mean. If the
analysis is intentionally uncentered, the eigenvalues of the uncentered
second-moment matrix quantify energy relative to the chosen origin
rather than ordinary centered variances.

In two dimensions a rotation matrix can be written as

``` math
R(\theta)=\begin{pmatrix}\cos\theta&-\sin\theta\\\sin\theta&\cos\theta\end{pmatrix}.
```

For row vectors, the coordinates after right multiplication by $`R`$ are
$`x'_1=x_1\cos\theta+x_2\sin\theta`$ and
$`x'_2=-x_1\sin\theta+x_2\cos\theta`$. Because $`R^\top R=RR^\top=I`$,
the squared distance between two transformed rows equals their original
squared distance. An orthogonal change of basis redistributes variance
among coordinate axes without destroying information. The loss appears
only when some transformed coordinates are discarded. A rotation of a
plot is therefore not dimensionality reduction; a projection onto only
the leading coordinate is.

Projection onto a unit column vector $`v`$ gives the scalar
$`t_i=v^\top z_i`$. The closest point on the line through the origin
spanned by $`v`$ is $`\widehat z_i=vt_i`$. To verify this, expand the
squared Euclidean distance from $`z_i`$ to an arbitrary point $`av`$:

``` math
\|z_i-av\|^2=\|z_i\|^2-2a(v^\top z_i)+a^2.
```

The derivative with respect to $`a`$ is $`-2v^\top z_i+2a`$ and the
positive second derivative is 2. The unique minimizer is
$`a=v^\top z_i`$. The remaining vector $`z_i-vv^\top z_i`$ is orthogonal
to $`v`$. For each row this yields a right triangle and the Pythagorean
identity

``` math
\|z_i\|^2=t_i^2+\|z_i-vt_i\|^2.
```

The result applies to every unit direction, not only to a principal
component. Its importance is that choosing the direction with the
greatest sum of squared projected coordinates is equivalent to choosing
the line with the smallest sum of squared perpendicular errors. The two
statements are different descriptions of one classical optimization
problem.

## Part II. Algebraic derivation

### From projected variance to an eigenvector

Write $`Z`$ for the $`n\times p`$ centered matrix and
$`S=Z^\top Z/(n-1)`$ for its sample covariance matrix. The vector of
projected coordinates is $`t=Zv`$. As the columns of $`Z`$ have zero
mean, so does $`t`$. Its sample variance is

``` math
\operatorname{Var}(t)=\frac{t^\top t}{n-1}=\frac{v^\top Z^\top Zv}{n-1}=v^\top Sv.
```

Without a length constraint this quadratic form could be made
arbitrarily large by multiplying $`v`$ by a scalar. Thus we maximize
$`v^\top Sv`$ subject to $`v^\top v=1`$. Introduce the Lagrangian
$`\mathcal L(v,\lambda)=v^\top Sv-\lambda(v^\top v-1)`$. Differentiation
with respect to $`v`$, using symmetry of $`S`$, gives
$`2Sv-2\lambda v=0`$. Multiplying the resulting equation by $`v^\top`$
gives $`v^\top Sv=\lambda`$. Therefore a stationary unit direction is an
eigenvector and its projected variance is its eigenvalue.

The spectral theorem yields an orthonormal basis $`V=(v_1,\ldots,v_p)`$
and nonnegative ordered eigenvalues
$`\lambda_1\geq\cdots\geq\lambda_p`$. Any unit vector can be written as
$`v=Va`$, where $`a^\top a=1`$. The objective becomes
$`\sum_h\lambda_h a_h^2`$. The sum is a convex combination of the
eigenvalues, so it cannot exceed $`\lambda_1`$. This proves that a first
eigenvector is a global maximizer. The second axis is obtained by
requiring orthogonality to the first and applying the same argument
within that orthogonal complement. Repeating the construction gives the
full principal basis. A repeated largest eigenvalue permits more than
one maximizer. This is an identifiability property of the matrix, not a
numerical error to be hidden by selecting a preferred orientation.

### Matrix dimensions and the covariance of scores

The score matrix is $`T=ZV`$. Its dimensions are $`n\times p`$ if the
complete basis is used. The covariance of the scores is

``` math
\frac{T^\top T}{n-1}=V^\top S V=\operatorname{diag}(\lambda_1,\ldots,\lambda_p).
```

This explains why sample scores on distinct ordinary principal axes are
uncorrelated. It does not imply statistical independence. Independence
would require additional conditions, such as an appropriate jointly
Gaussian population model. Nor does uncorrelatedness between two
component scores imply independence between two agricultural mechanisms.
The axes are numerical summaries of a covariance structure. One
biological process may affect several axes, and one axis may combine
several processes.

Hotelling introduced the method in the first part of his 1933 paper
([Hotelling 1933a](#ref-Hotelling1933)) and developed the component
scores and their analysis in the second part ([Hotelling
1933b](#ref-Hotelling1933b)); the two parts are cited separately because
the distinction between the geometry of the axes and the geometry of the
scores matters throughout this chapter.

The trace of $`S`$ is the sum of the marginal sample variances, and also
equals the sum of the eigenvalues. The share explained by component
$`h`$ is $`\lambda_h/\operatorname{tr}(S)`$ when the trace is positive.
If all columns are standardized to sample variance one, the trace equals
$`p`$. When a fit stores only a subset of eigenvalues, the denominator
must still represent the total variance of the original geometry, not
just the retained eigenvalues. Otherwise the retained components would
always appear to explain one hundred percent. This identity is one of
the simplest checks of a classical PCA implementation.

### Singular value decomposition

For a centered matrix the thin SVD is $`Z=UDV^\top`$, where the singular
values $`d_h`$ are nonnegative and nonincreasing, and the columns of
$`U`$ and $`V`$ are orthonormal. Multiplying on the left by $`Z^\top`$
gives $`Z^\top Z=VD^2V^\top`$. Consequently the nonzero eigenvalues of
the covariance matrix are $`d_h^2/(n-1)`$ and the right singular vectors
are principal directions. The scores are $`ZV=UD`$. The left singular
vectors describe normalized observation coordinates, not variable
loadings. The singular values scale their columns to the actual score
lengths. This distinction is especially important when constructing
biplots from an SVD.

SVD does not require first forming a large square covariance matrix.
Squaring a matrix through a cross-product can worsen its numerical
condition number. The thin SVD is particularly useful when many columns
have been measured on few observations. Since $`\mathbf 1^\top Z=0`$,
the centered rows satisfy at least one linear relation; the rank is at
most $`\min(n-1,p)`$. Exact linear relations among columns may further
reduce it. Singular values close to zero require a numerical tolerance;
a strict equality with zero is generally inappropriate in floating-point
arithmetic.

## Part III. Three worked cases

### Case A. Four centered observations

Consider the explicitly constructed matrix

``` math
Z=\begin{pmatrix}-2&-1\\-1&-2\\1&0\\2&3\end{pmatrix}.
```

Both column sums are zero. Direct multiplication gives the diagonal
cross-products 10 and 14 and the off-diagonal cross-product 10. Dividing
by three gives

``` math
S=\frac13\begin{pmatrix}10&10\\10&14\end{pmatrix}.
```

Its trace is 8 and determinant is $`40/9`$. The characteristic
polynomial is $`\lambda^2-8\lambda+40/9`$. The two roots are
$`4\pm\sqrt{104}/3`$, or approximately 7.399346 and 0.600654. The
leading direction is obtained by solving
$`(10/3-\lambda_1)v_1+(10/3)v_2=0`$. Thus $`v_2=(3\lambda_1-10)v_1/10`$.
Normalization gives the positive-positive orientation; the
negative-negative orientation gives the same line. The first component
captures about 92.49% of the total sample variance. The rank-one
residual sum of squares is $`3\lambda_2=1.801961`$. These values can be
recovered with both an eigenvalue solver and a direct SVD.

![Figure 1. Orthogonal projections of four centered rows; dashed
segments are reconstruction residuals. Source: Exact four-row teaching
matrix. Independent Python reference.](figuresR03/01-01-projection.svg)

Figure 1. Orthogonal projections of four centered rows; dashed segments
are reconstruction residuals. Source: Exact four-row teaching matrix.
Independent Python reference.

The perpendicular segments indicate the discrepancy between a row and
its approximation. Their sum of squared lengths is the loss minimized by
the first component. The residual vectors must not be interpreted as
independent measurement errors: the input matrix was simply chosen for
calculation. If the scatter had been standardized first, the two
marginal variances would have become one and the optimal line would be
different. An apparent change in direction would then reflect a
deliberate change of the metric, not inconsistency between solvers.

![Figure 2. The Rayleigh quotient reaches the largest eigenvalue at the
leading axis. Source: Four-row teaching matrix. Independent Python
reference.](figuresR03/01-02-rayleigh.svg)

Figure 2. The Rayleigh quotient reaches the largest eigenvalue at the
leading axis. Source: Four-row teaching matrix. Independent Python
reference.

The projected-variance curve is periodic over 180 degrees, because a
direction and its negative define the same line. A grid search
approximates the maximizer; it is not necessary for computation once the
eigenproblem has been solved. A coarse angular grid may miss the exact
optimum by several degrees. If the two eigenvalues were exactly equal,
the curve would be flat and no direction would be uniquely preferred.
That limiting case helps explain why the distinction between eigenvalues
and eigenvectors matters in uncertain data.

\
`A`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``-``2``,``-``1``,``-``1``,``-``2``,``1``,``0``,``2``,``3``)``, ncol``=``2``, byrow``=``TRUE``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"trait1"``,``"trait2"``)``)``)`\
`S`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``A``)``/``3`\
`E`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``S``, symmetric``=``TRUE``)`\
`D`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``A``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``E``$``values``-``D``$``d``^``2``/``3``)``)`` ``<`` ``1e-10``)`\
`fit_hand`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``A``, center``=``TRUE``, scale``=``FALSE``, ncomp``=``2``)`\
`fit_hand``$``eigenvalues`\
[`sum`](https://rdrr.io/r/base/sum.html)`(``(``A``-`[`pca_reconstruct`](https://wep69.github.io/pcaLab/reference/pca_reconstruct.md)`(``fit_hand``, ncomp``=``1``)``)``^``2``)`\
`rotation`` ``<-`` `[`pca_teach_rotation`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md)`(``A``, angle``=``37``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``rotation``$``data``$``original``)``)``-`\
`                  `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``rotation``$``data``$``rotated``)``)``)``)`` ``<`` ``1e-10``)`\
[`pca_teach_variance`](https://wep69.github.io/pcaLab/reference/pca_teach_variance.md)`(``A``, angles``=`[`seq`](https://rdrr.io/r/base/seq.html)`(``0``,``180``,by``=``1``)``)``$``data`\
[`pca_teach_eigen`](https://wep69.github.io/pcaLab/reference/pca_teach_eigen.md)`(``A``, scale``=``FALSE``)``$``data`\
[`pca_teach_svd`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md)`(``A``, scale``=``FALSE``)``$``data`

### Case B. Standardized crop traits from G01

G01 contains 24 synthetic units from a completely randomized design with
four response columns: yield in t/ha, height in cm, leaf N and leaf P in
g/kg. The analysis here treats these response values as active and
leaves treatment labels supplementary. This is a descriptive PCA across
plots, not a test of treatment effects. Because the units differ, the
correlation geometry gives each active variable unit marginal variance.
That is a choice to study proportional variation rather than magnitude
in the original units. One may compare an unscaled analysis as
sensitivity, but should not decide between them by the larger first-axis
variance share.

![Figure 3. The four ordered eigenvalues of standardized synthetic crop
traits. Source: G01, sample correlation PCA. Independent Python
reference.](figuresR03/01-03-g01-spectrum.svg)

Figure 3. The four ordered eigenvalues of standardized synthetic crop
traits. Source: G01, sample correlation PCA. Independent Python
reference.

The independent spectrum is approximately 3.124909, 0.604515, 0.187675
and 0.082901. Their sum is four. The leading axis captures about 78.12%
of the standardized variation; the first two together capture about
93.24%. The first axis is a useful summary in this example, but it is
not an independently established index of plant vigour. A low-variance
direction could represent an important treatment contrast or a
physiologically meaningful nutrient balance. A researcher should inspect
the contribution and representation of each variable and evaluate how
the reduced geometry serves the scientific question.

The best rank-$`k`$ reconstruction in processed coordinates is
$`\widehat Z_k=ZV_kV_k^\top`$. Because the projector is symmetric and
idempotent, the residual matrix is $`Z(I-V_kV_k^\top)`$. The squared
Frobenius norm of this residual is
$`\sum_{h>k}d_h^2=(n-1)\sum_{h>k}\lambda_h`$. This is the truncated SVD
property: no rank-$`k`$ matrix gives a smaller unweighted Frobenius
loss. It is an in-sample result under a fixed geometry. For a new
observation, the training mean, scale and loadings must be reused, and
there is no guarantee that its reconstruction residual follows the
training error curve.

![Figure 4. Exact truncated-SVD training loss for G01; not prediction
error. Source: G01. Independent Python
reference.](figuresR03/01-04-rank-loss.svg)

Figure 4. Exact truncated-SVD training loss for G01; not prediction
error. Source: G01. Independent Python reference.

At rank zero the reconstructed centered matrix is zero and the loss is
total squared variation, $`23\times4=92`$. At rank one the loss
decreases to about 20.127; at rank two it decreases to about 6.223. At
the full rank the mathematical loss is zero, up to floating-point error.
The graph is monotonic by construction. Choosing the rank solely by
minimizing training loss would always retain the full available rank.
The actual choice balances the intended compression, representation and
validation performance. Chapter 03 discusses this problem in detail.

\
`g`` ``<-`` ``get_case``(``"G01"``)`\
`X`` ``<-`` ``g``$``x`\
`fit`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``4``)`\
`Z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``X``)`\
`s`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``Z``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``fit``$``eigenvalues``-``s``$``d``^``2``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z``)``-``1``)``)``)`` ``<`` ``1e-8``)`\
`loss`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``4``, ``function``(``k``)`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``(``Z``-`\
`  `[`pca_reconstruct`](https://wep69.github.io/pcaLab/reference/pca_reconstruct.md)`(``fit``, ncomp``=``k``, original_scale``=``FALSE``)``)``^``2``)``)`\
`loss`\
[`pca_teach_reconstruction`](https://wep69.github.io/pcaLab/reference/pca_teach_reconstruction.md)`(``fit``)``$``data`\
[`pca_plot`](https://wep69.github.io/pcaLab/reference/pca_plot.md)`(``fit``, type``=``"scree"``)`

### Case C. Nearly tied directions and high-dimensional measurements

Suppose a covariance matrix has a leading $`2\times2`$ block with
diagonal 1.60 and 1.58. Add an off-diagonal perturbation $`\epsilon`$
while keeping a third diagonal variance at 0.40. The leading planar
eigenvectors rotate by an angle

``` math
\theta=\tfrac12\operatorname{atan2}(2\epsilon,0.02).
```

The formula follows from diagonalizing a real symmetric two-by-two
matrix by a planar rotation. A perturbation of only 0.05 gives an angle
near 39.35 degrees. The leading plane remains the same for the
illustrated perturbation range, since both planar eigenvalues remain
above 0.40 and the perturbation has no coupling to the third direction.
This is a specific example, not a claim that all perturbations preserve
subspaces. The key comparison is that the separation between the first
and second eigenvalues is small, while their separation from the third
is relatively large.

![Figure 5. An internal planar perturbation rotates PC1 while leaving
the two-dimensional projector unchanged. Source: Exact matrix
diag(1.6,1.58,0.4) plus symmetric off-diagonal perturbation. Independent
Python reference.](figuresR03/01-05-near-tie.svg)

Figure 5. An internal planar perturbation rotates PC1 while leaving the
two-dimensional projector unchanged. Source: Exact matrix
diag(1.6,1.58,0.4) plus symmetric off-diagonal perturbation. Independent
Python reference.

For two orthonormal bases $`V_k`$ and $`W_k`$, the singular values of
$`V_k^\top W_k`$ are cosines of principal angles. These angles measure
agreement of the subspaces irrespective of basis signs or rotations
within a shared plane. Equivalently, the squared Frobenius distance of
the two orthogonal projectors is $`2k-2\|V_k^\top W_k\|_F^2`$. A basis
may change substantially even when this distance is zero. In the G11
covariance fixture, the near-tie geometry is intentional; it is not
legitimate to standardize the columns and still describe it as exactly
the same covariance experiment. The G12 fixture has 32 observations and
80 variables. The centered rank is 31, irrespective of whether a
positive-definite regularized covariance later supplies 80 eigenvalues.

\
`B`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1.60``,``1.58``,``.40``)``)``; ``C`` ``<-`` ``B`\
`C``[``1``,``2``]`` ``<-`` ``C``[``2``,``1``]`` ``<-`` ``.05`\
`V`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``B``,symmetric``=``TRUE``)``$``vectors`\
`W`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``C``,symmetric``=``TRUE``)``$``vectors`\
[`acos`](https://rdrr.io/r/base/Trig.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``V``[``,``1``]``*``W``[``,``1``]``)``)``)``*``180``/``pi`\
[`norm`](https://rdrr.io/r/base/norm.html)`(`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``V``[``,``1``:``2``]``)``-`[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``W``[``,``1``:``2``]``)``,type``=``"F"``)`\
`G12`` ``<-`` ``get_case``(``"G12"``)``$``x`\
`D12`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``G12``)``,nu``=``0``,nv``=``0``)``$``d`\
[`sum`](https://rdrr.io/r/base/sum.html)`(``D12`` ``>`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``D12``)``*``1e-10``)`

## Part IV. Diagnostics, communication and practice

### Numerical acceptance conditions

A classical eigensolver can be assessed by checking that
$`\|SV-V\Lambda\|_F`$ is small relative to $`\|S\|_F`$, that
$`V^\top V`$ approximates the identity, and that ordered eigenvalues are
nonnegative within a declared numerical tolerance. Comparisons between
implementations should use a dimensionless relative tolerance when data
scales vary. Elementwise equality of eigenvectors is an unsuitable
acceptance criterion: even a mathematically exact solver can choose the
opposite sign or a different basis for a repeated eigenvalue. For
well-separated axes, compare absolute inner products after matching
components. For tied clusters, compare projectors. Rank should be
derived from singular values and a tolerance appropriate to the matrix
dimensions and arithmetic, not from a fixed absolute cutoff copied
across different units.

An additional useful check is to reconstruct the entire processed matrix
when all positive singular directions are retained. The relative error
should be close to machine accuracy for a well-conditioned ordinary SVD.
In a truncated fit, the residual energy identity is more informative
than an arbitrary reconstruction tolerance. An unscaled matrix of
agricultural measurements may have columns with vastly different
variances. A small relative Frobenius error can coexist with poor
reconstruction of a low-variance variable. For scientific reporting,
complement a global loss with variable-level errors and representation
diagnostics. These are numerical and descriptive checks, not tests of
model adequacy for a population.

### Frequent misconceptions

**A sign change reverses the biological conclusion.** It changes the
orientation of the coordinate system; if both scores and loadings are
reversed, all reconstructions and distances are unchanged. Interpret
contrasts relative to an explicitly chosen orientation, and do not treat
the sign convention as an intrinsic label.

**An eigenvalue is a coefficient for a trait.** It is a variance of a
component in classical centered geometry. The coefficients of the linear
combination are entries of the eigenvector. The correlations between
variables and score coordinates include the eigenvalue and marginal
variable scale. Chapter 20 develops the full relationships.

**The first component is always the most informative for the outcome.**
It captures the greatest unsupervised training variance in the chosen
metric. If the goal is prediction of an external outcome, select and
assess a supervised procedure using appropriate holdout units. An
outcome must not be used to choose directions and then treated as
independently validating those directions on the same data.

**A small residual means that the entire scientific model is correct.**
The PCA reconstruction is an algebraic approximation to a matrix; it is
not a causal or experimental model. A dataset with a strong block effect
can be very well reconstructed by directions that say little about
treatment effects. A systematic measurement error can also dominate the
covariance matrix. Inspect the data contract and design before
interpreting the geometry.

### Reporting a classical PCA

A methods section should identify the active observations and variables,
centering and scaling, transformations, missing-value handling,
numerical algorithm, and retention criterion. For a sample covariance
analysis, report the denominator and units. For correlation analysis,
state that marginal variances were standardized. Report eigenvalues or
shares together with the retained number of axes. Define the exact
meaning of plotted arrows and the coordinate scaling in score plots.
When comparing repeated fits, explain the sign and subspace comparison
rule. Preserve the preprocessing parameters with the fitted object for
later projection. For the synthetic examples, report the dataset
identifier rather than pretending that the rows were obtained by
sampling a named field or population.

### Dual eigendecomposition and a rank-deficient example

For a very wide matrix it can be useful to understand the dual
representation, even if a thin SVD is the preferred implementation. The
matrix $`G=ZZ^\top/(n-1)`$ is an observation-space Gram matrix of order
$`n`$. Its nonzero eigenvalues equal those of $`S`$. If
$`Gu_h=\lambda_hu_h`$ with $`\lambda_h>0`$ and $`\|u_h\|=1`$, define
$`v_h=Z^\top u_h/\sqrt{(n-1)\lambda_h}`$. Then $`Sv_h=\lambda_hv_h`$ and
$`v_h^\top v_h=1`$. The corresponding score is
$`Zv_h=\sqrt{(n-1)\lambda_h}\,u_h`$. There is no such normalization for
a zero eigenvalue; attempting to divide by an essentially zero singular
value amplifies roundoff. The dual identity makes the difference between
the row space and the column space explicit. It also explains why a full
covariance eigendecomposition in a wide matrix is unnecessary for the
leading nonzero directions.

A simple rank-deficient example is obtained by taking two variables from
G01 and constructing a third equal to twice the first plus the second.
Centering preserves that exact linear relation. The covariance matrix
must have at least one null direction. Standardizing the three variables
individually changes the coefficients of the linear relation, but not
the rank because multiplication by a nonsingular diagonal scaling is
invertible. A null direction is a contrast with no variation across the
observed rows, not evidence that a particular original variable is
useless. All three variables may be scientifically relevant; the
redundancy is algebraic in this constructed matrix. In noisy real data,
a nearly null contrast may instead reflect near-collinearity or
imprecise measurements.

\
`X`` ``<-`` ``get_case``(``"G01"``)``$``x``[``,``1``:``2``,drop``=``FALSE``]`\
`Z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``X``, combination``=``2``*``X``[``,``1``]``+``X``[``,``2``]``)``, scale``=``FALSE``)`\
`G`` ``<-`` `[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z``)``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z``)``-``1``)`\
`S`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z``)``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z``)``-``1``)`\
`Eg`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``G``,symmetric``=``TRUE``)`\
`keep`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``Eg``$``values``>`[`max`](https://rdrr.io/r/base/Extremes.html)`(``Eg``$``values``)``*``1e-10``)`\
`Vdual`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z``,``Eg``$``vectors``[``,``keep``,drop``=``FALSE``]``)``,``2``,`\
`               `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z``)``-``1``)``*``Eg``$``values``[``keep``]``)``,``"/"``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``keep``)``==``2L``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Vdual``)``-`[`diag`](https://rdrr.io/r/base/diag.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``keep``)``)``)``)``<``1e-8``)`

This code provides a separate check of the positive spectrum and of the
normalization rather than relying on a particular solver’s orientation
of the eigenvectors. For teaching, ask students to identify the null
contrast explicitly, then repeat after standardization. They should see
that rank is invariant under nonsingular rescaling while the
coefficients of the null relation change. If an original column is
constant, its sample standard deviation is zero and unit-variance
scaling is undefined for that column. Review the preprocessing warning
and the scientific decision to retain or remove a constant measurement;
replacing the scale by one does not create variation.

### Exercises and worked solutions

**Exercise 1 (conceptual).** A rotation in two dimensions changes both
coordinates. Does it change Euclidean distance between two observations?
Explain why dropping one coordinate is different.

**Solution.** For a difference vector $`a`$, the transformed norm
squared is $`a^\top RR^\top a=a^\top a`$. Dropping one coordinate
removes a nonnegative squared component of the distance. The lost part
is exactly the squared distance along the discarded direction. A
complete orthogonal basis preserves distances, while a projection
generally contracts them.

**Exercise 2 (conceptual).** If the eigenvalues of a two-variable
covariance matrix are equal, what can be concluded about the first
eigenvector?

**Solution.** The matrix is a positive scalar times the identity if both
eigenvalues are positive and equal. Every unit vector has the same
Rayleigh quotient. No first line is identifiable from that covariance
matrix. Software returns one valid orthonormal basis, not a unique
scientific axis.

**Exercise 3 (conceptual).** A fit gives a negative loading of nitrogen
on PC1. Does this show that nitrogen reduces crop growth?

**Solution.** No. The sign is relative to an arbitrarily oriented axis
and to other variables, and ordinary PCA does not identify effects on
growth. The corresponding score contrast and correlations may be
described, but treatment effects or causal responses require a separate
scientific model and appropriate design.

**Exercise 4 (computational).** Calculate the characteristic roots of
the four-row teaching covariance matrix and the rank-one residual loss.

**Solution.** The trace is 8 and the determinant is $`40/9`$. The
quadratic formula gives $`4\pm\sqrt{104}/3`$. The residual loss is three
times the smaller root, approximately 1.801961. The R code in Case A
verifies this using both eigenvalues and singular values.

**Exercise 5 (computational).** For G12, explain the centered rank
ceiling and verify it numerically. What happens if the sample covariance
is regularized towards a full-rank identity target?

**Solution.** The 32 centered rows sum to zero, so at most 31 are
independent. The singular-value check in Case C confirms 31 numerically
positive values under the given relative tolerance. Regularization may
yield a positive-definite covariance estimate with 80 positive
eigenvalues, but the observed centered score matrix still has rank at
most 31. Distinguish covariance estimation from observed-score rank.

### Reproducibility and where to continue

The independently generated figures in this chapter use the named
registry fixtures or the explicit four-row and three-dimensional
matrices. The script `build_reference_figures.py` records the
calculations. The R recipes use the installed dataset registry and are
not evaluated in this reading edition. Consult `pca_teach_rotation`,
`pca_teach_variance`, `pca_teach_eigen`, `pca_teach_svd`,
`pca_teach_reconstruction` and `pca_reconstruct` for the corresponding
documented teaching operations. The next chapter treats the practical
selection of scaling, weights and supplementary coordinates. Chapters 03
and 24 treat stability and component alignment in greater depth.

## Extended investigation. Geometry as a set of testable identities

### A second derivation: the optimal subspace, not merely the first line

The derivation for a single direction is particularly useful because it
makes the role of orthogonality visible. A reader might nevertheless ask
whether finding the first direction, subtracting it and repeating the
process is merely a convenient heuristic. For ordinary PCA under squared
Euclidean loss, the answer is no. There is a global optimization problem
whose solution is precisely the leading subspace. The qualification
about the loss is important: changing the geometry, allowing missing
entries or imposing sparsity can invalidate the argument. In the
following construction the centered matrix is complete, all observations
have equal weight, and the columns already express the chosen
measurement scale. The optimization concerns this processed matrix
rather than a hypothetical biological population.

Consider a matrix of candidate directions $`Q`$ with $`k`$ orthonormal
columns. For any matrix of coordinates $`B`$, the residual is
$`Z-BQ^\top`$. Multiplication by $`Q`$ separates the residual into its
projected part and its perpendicular part. Since the two parts are
orthogonal under the Frobenius inner product, their squared norms add.
Consequently the best coordinates for a fixed set of directions are
obtained by projection, not by an independent optimization over an
unconstrained collection of scores. More explicitly,

``` math
\|Z-BQ^\top\|_F^2=\|Z(I-QQ^\top)\|_F^2+\|ZQ-B\|_F^2.
```

The second term is minimized exactly by setting $`B=ZQ`$. The first term
depends on the subspace, and minimizing it is equivalent to maximizing
$`\operatorname{tr}(Q^\top S Q)`$. Let $`V`$ be an orthonormal
eigenbasis for the sample covariance matrix, including the null space
when necessary. In these coordinates define $`A=V^\top Q`$. Every column
of $`A`$ is a unit vector and the columns are mutually orthogonal. Each
row has squared norm between zero and one. Summing these row norms gives
the number of retained directions. The criterion becomes

``` math
\operatorname{tr}(Q^\top S Q)=\sum_{j=1}^{p}\lambda_j a_j,\qquad a_j=\sum_{h=1}^k A_{jh}^2,\quad 0\leq a_j\leq 1,\quad \sum_j a_j=k.
```

Imagine allocating a fixed budget of weight among the ordered
eigenvalues. Moving any positive weight from a smaller eigenvalue to a
larger one that has not reached its upper bound cannot decrease the
objective. The largest possible value of the criterion is therefore the
sum of the first $`k`$ eigenvalues. This upper bound is attainable
because the first $`k`$ eigenvectors form an admissible orthonormal
matrix. The argument establishes global optimality without searching
over rotations. It also explains why a tie at the boundary can make the
optimizing plane nonunique. If the last retained eigenvalue equals the
first omitted eigenvalue, different selections within the tied
eigenspace can attain the same total captured variance.

In an agronomic application, this objective means that the compressed
observations retain as much squared variation as possible in the
selected metric. It does not say which variation is most useful for
predicting grain yield, distinguishing cultivars, or identifying
physiological stress. These objectives may be formulated as different
optimization problems, often involving a response or treatment
information. A carefully interpreted PCA is valuable precisely because
its objective is clear. A vague claim that it finds the most important
variables hides the difference between variance, prediction and
scientific relevance.

The trace argument offers a practical check for a proposed
implementation. A routine that returns orthonormal columns and claims to
solve classical PCA cannot capture more variance than the sum of the
largest eigenvalues. If the apparent captured variance exceeds that
value substantially, the reported quantities probably use different
denominators or differently processed matrices. A solver may return
vectors of opposite signs or rotate a tied block without being wrong.
Comparing its objective, projector and reconstruction is more
informative than comparing each printed coefficient in isolation.

### The dual eigenproblem and the meaning of a small sample

The covariance matrix has one row and column per variable. If a
laboratory measures dozens of correlated spectral indices on a limited
number of plots, this matrix can be much larger than the data matrix
itself. There is a useful alternative representation involving an
observation Gram matrix. Define

``` math
G=ZZ^\top/(n-1).
```

Assume that $`G u=\lambda u`$ with a positive eigenvalue and a unit
eigenvector. Multiplying the equation on the left by $`Z^\top`$ shows
that $`Z^\top u`$ is a covariance eigenvector before normalization. Its
squared norm is $`(n-1)\lambda`$, so the normalized direction is

``` math
v=\frac{Z^\top u}{\sqrt{(n-1)\lambda}},\qquad Zv=\sqrt{(n-1)\lambda}\,u.
```

These identities establish the correspondence for every positive
eigenvalue. They also explain why a zero eigenvalue cannot be converted
by the same formula: division by zero would occur, and the missing
direction belongs to a null space rather than to a direction supported
by the observations. With centered data, the constant observation vector
belongs to the null space of the Gram matrix. A centered sample of
thirty-two observations cannot support eighty independent directions,
even if the eighty measured variables appear individually informative.
Increasing the number of measurements per plot is not a substitute for
increasing the number of independent plots.

The dual construction is not always the preferred numerical algorithm.
Forming either cross-product squares the condition number relative to
the corresponding singular value problem. Very small positive singular
values may be difficult to distinguish from numerical zero after
cross-product formation. Direct SVD is generally a better reference for
checking the rank of a small or moderate complete matrix. The Gram
representation is still useful pedagogically, because its dimensions
make the rank restriction transparent and its relationship to
observation similarity makes the scores easier to understand. It is also
useful when comparing the algebra of ordinary linear PCA with
kernel-based methods, but a kernel matrix that has not been centered
does not automatically reproduce a centered covariance analysis.

In the standardized G01 experiment, the independent calculation gives a
maximum absolute difference of less than one quadrillionth between the
four positive dual eigenvalues and the four covariance eigenvalues. This
check uses the same centered and scaled matrix, with twenty-three as the
common denominator. The remaining Gram eigenvalues are numerical zeros.
This is a test of the linear-algebra relation, not a comparison of the
runtime of different package engines. The zero eigenvalues should be
interpreted relative to floating-point precision rather than treated as
negative variances when a solver returns a small negative value due to
rounding.

\
`Z01`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``get_case``(``'G01'``)``$``x``)`\
`S01`` ``<-`` `[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z01``)``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z01``)``-``1``)`\
`G01_dual`` ``<-`` `[`tcrossprod`](https://rdrr.io/r/base/crossprod.html)`(``Z01``)``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``Z01``)``-``1``)`\
`e1`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``S01``, symmetric``=``TRUE``)``$``values`\
`e2`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``G01_dual``, symmetric``=``TRUE``)``$``values`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``e1``-``e2``[`[`seq_along`](https://rdrr.io/r/base/seq.html)`(``e1``)``]``)``)`` ``<`` ``1e-8``)`

The calculation can also be used as a classroom diagnostic. Ask students
to repeat it after exchanging two observation rows. The covariance
matrix is unchanged because the row permutation is orthogonal. The
observation Gram matrix is permuted in both its rows and columns, and
its eigenvalues remain unchanged. However, the scores must be permuted
to follow the observations. An implementation that compares row scores
by position without restoring observation identifiers will appear to
disagree even though the statistical analysis is identical. This is one
reason the data contracts in later chapters preserve row identities
instead of treating them as cosmetic labels.

### Exact row-level accounting and leverage in the retained plane

The global residual sum of squares does not identify which plots are
poorly represented. For a single centered row, Pythagoras gives a much
more useful decomposition:

``` math
\|z_i\|^2=\sum_{h\leq k}t_{ih}^2+\|(I-V_kV_k^\top)z_i\|^2.
```

A large score norm can coexist with a small orthogonal residual. For
instance, an unusually productive plot that follows the same pattern of
canopy height and nutrient concentration as the others can be distant
along the dominant direction yet have little unexplained variation.
Another plot may have ordinary productivity but an anomalous combination
of nitrogen and phosphorus; such a plot can be close to the center of
the score plot while carrying a large orthogonal residual. Neither
geometry by itself identifies measurement error. Both cases deserve
distinct scientific questions. The first concerns extremity in the
retained pattern, and the second concerns departure from that pattern.

For row one of the standardized G01 matrix, the squared norm is
approximately 7.860459. The first two coordinates account for 7.655182,
with 0.205277 left in the remaining directions. Adding the latter two
values returns the original squared norm to rounding precision. The
ratio of the retained squared norm to the full squared norm is a
row-level representation measure. It is not equal to the overall
percentage of variance explained, because the global figure averages the
squared reconstruction behavior of all rows, weighting each by its
original squared distance from the center. This difference helps explain
why a figure that reports excellent overall variance retention may still
misrepresent some individual plots.

There is a second related but distinct quantity: the diagonal of the
projector onto the retained left singular vectors. Let
$`T=ZV_k=U_kD_k`$. For positive retained singular values,

``` math
H_k=T(T^\top T)^{-1}T^\top=U_kU_k^\top.
```

The diagonal entry is $`h_{ii}=\sum_{h\leq k}t_{ih}^2/d_h^2`$. This
quantity accounts for the spread of each component, rather than simply
summing squared scores. Its sum over all observations is exactly $`k`$,
and individual entries range from zero to one. The related squared
standardized score distance equals $`(n-1)h_{ii}`$ for sample covariance
PCA. These are descriptive identities on the training matrix, not a
calibrated hypothesis test for outliers. When an intercept is included
in a regression hat matrix there is an additional constant-space
contribution; it should not be added to this centered PCA projector
without defining a different model.

For the same G01 matrix, the sum of the rank-two diagonal leverages is
2.000000 and the largest value is 0.234541. The mean is two divided by
twenty-four, approximately 0.08333. An observation with above-average
leverage need not be removed, and comparing leverage to an arbitrary
multiple of its mean is not a general test of contamination. Instead,
use it to locate observations whose position deserves examination. In a
balanced experiment, group-specific leverage can be examined alongside
treatment and block labels, but it is not evidence of a treatment
effect. A legitimate treatment contrast may itself create extreme
scores. If the scientific aim is to discover treatment patterns,
removing those observations merely to obtain a compact plot can remove
the signal being investigated.

\
`s01`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``Z01``)`\
`T01`` ``<-`` ``Z01`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``s01``$``v``[``,``1``:``2``,drop``=``FALSE``]`\
`Zhat01`` ``<-`` ``T01`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`t`](https://rdrr.io/r/base/t.html)`(``s01``$``v``[``,``1``:``2``,drop``=``FALSE``]``)`\
`row_loss`` ``<-`` `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``(``Z01``-``Zhat01``)``^``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``Z01``^``2``)``-`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``T01``^``2``)``-``row_loss``)``)`` ``<`` ``1e-8``)`\
`lev`` ``<-`` `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``s01``$``u``[``,``1``:``2``,drop``=``FALSE``]``^``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``lev``)``-``2``)``<``1e-8``)`\
[`c`](https://rdrr.io/r/base/c.html)`(``total``=`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``Z01``^``2``)``[``1``]``, retained``=`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``T01``^``2``)``[``1``]``,`\
`  residual``=``row_loss``[``1``]``, max_leverage``=`[`max`](https://rdrr.io/r/base/Extremes.html)`(``lev``)``)`

### Centering, affine reconstruction and the prediction domain

It is easy to confuse a linear subspace with an affine plane. The
directions of a classical centered PCA define a subspace that passes
through the origin in processed coordinates. Returning to the original
measurement units produces an affine plane through the training mean.
When standardization is applied, mapping this plane back to the original
units generally does not preserve Euclidean angles. The inverse map
rescales each coordinate by a different factor. The closest point in the
standardized geometry is therefore not necessarily the closest point
measured by unweighted Euclidean distance in the original units. This is
not a defect in reconstruction; the metric used for optimization is part
of the model.

Consider a field study with yield recorded in tonnes per hectare and
plant height in centimeters. If the primary aim is to approximate
measurements in their original units, a standardized approximation may
trade one centimeter of height error against a change in yield according
to their observed marginal standard deviations. A domain scientist might
prefer a metric based on meaningful tolerances, rather than observed
variation. For example, a measurement instrument may have a known
repeatability for leaf area or moisture, and an experiment may specify a
minimum practically relevant difference in yield. These quantities can
motivate alternative scaling factors, provided they are fixed and their
provenance is recorded. There is no universal conversion between the
units of different responses. Scientific choice determines the geometry.

Projection of additional rows is an important application of the affine
viewpoint. Imagine that a new season has a substantially different
average height from the training season. Re-centering that new season
with its own mean would erase the shift from the average score. Reusing
the old mean instead preserves it, allowing the investigator to examine
departures from the training reference. A large residual for new
observations may also indicate that the covariance structure changed,
rather than merely a shift of average conditions. The distinction has
practical consequences: a shift along an existing direction might be
managed differently from a change that introduces a new joint pattern.
Neither scenario should be diagnosed by inspecting one projected point
without considering sample representativeness and measurement
comparability.

The same principle applies to projections of treatment means. If a mean
is computed from repeated observations and the transformation is affine
with fixed center and scale, projecting the mean gives exactly the
average of the projected observations. This property can be shown by
expanding the linear map and distributing it over the average. It fails
in general when the means are computed after nonlinear transformations
in one analysis and before them in another. It also fails as a
comparison of coordinates when the mean-based PCA is fitted
independently rather than using the observation-based reference. Thus
the phrase projection of the mean must specify which space was fitted
and when the averaging occurred. Later experimental chapters build upon
this distinction.

### A mathematical audit in a research notebook

A useful exercise for an advanced student is to keep an audit table with
the dimensions of every object, the denominator used, the trace of the
covariance, and the norms of any residuals. For complete classical
standardized data, the trace should equal the number of nonconstant
active variables when sample scaling and sample covariance use the same
convention. If the trace differs, first check whether some variables
were transformed, weighted, omitted, or standardized with a different
denominator. Confirm that the matrix fed to the eigenproblem is the same
processed matrix used in the reconstruction. A software report that
displays only the first two eigenvalues may hide the distinction between
the trace of the full covariance and the sum of retained eigenvalues.
The former describes the original geometry; the latter describes
captured variation.

Record the maximum difference between the score cross-product divided by
the sample degrees of freedom and the diagonal matrix of retained
eigenvalues. Then check the symmetry and idempotence of the projector.
Symmetry ensures that the orthogonal residual is perpendicular to the
retained space; idempotence means that projecting an already projected
row leaves it unchanged. If these tests fail outside reasonable
numerical tolerance, examine whether the fit used an alternative engine
whose coefficients are not an orthonormal basis. The appropriate
response is to consult the method-specific mathematical contract, not to
force the output to satisfy a classical identity by renormalizing each
coefficient vector. Such a manipulation could change the fitted model
and destroy the scientific meaning of its scores.

Finally, report both numerical and scientific limitations. Numerical
agreement of the dual and primal eigenproblems, or exact reconstruction
at full rank, confirms identities for a fixed data matrix. It cannot
establish random sampling, measurement validity, absence of confounding,
or prediction accuracy on new fields. A research notebook should
distinguish the checks that have actually been executed from those that
are proposed. Here the independent Python reference supplies the
recorded numerical checks, and the R recipe makes their future
reproduction possible. This establishes a foundation for the more
demanding questions of component retention, model uncertainty, and
experimental design in subsequent chapters.

### A check on perturbations that cross the retained boundary

The near-tie illustration in the main chapter deliberately perturbs two
directions inside the retained plane. A second experiment is needed to
understand a different failure: a small separation between the last
retained eigenvalue and the first omitted one. Consider a diagonal
covariance with variances 3, 1.01 and 1. The first direction is well
separated. Retain two dimensions, then introduce a covariance of 0.04
between the second and third variables, keeping the first unaltered. The
smaller block has eigenvalues centered at 1.005 and separated from each
other by twice the square root of the sum of 0.005 squared and 0.04
squared. Both remain positive, so the perturbation is an admissible
covariance change. The angle of the second direction relative to the
original second coordinate is half the arctangent of eight, roughly
forty-one degrees. The leading direction is unchanged. The original
retained plane and the perturbed plane share the first direction but
have rotated by that substantial angle in their other direction. This
time the leading plane itself is unstable.

For researchers, the comparison suggests that the relevant eigenvalue
gap depends on the intended summary. If the first score is interpreted
as an index, the gap between the first and second eigenvalues is
important. If a two-dimensional representation is interpreted jointly,
the separation between the second and third eigenvalues is important as
well. If there are three nearly equal large eigenvalues, retaining only
two might produce a fragile plane even though retaining the
three-dimensional space gives a stable description. A stable larger
space may be less convenient for figures, but convenience does not
establish identifiability of a smaller space. The appropriate remedy may
be to present several projections, to show the uncertainty of the
individual axes, or to focus on rotation-invariant summaries of the
whole retained space.

This example also provides a simple adversarial test of any
axis-alignment algorithm. Aligning signs can correct a reversal and
permuting components can correct a swap, but neither operation can turn
the second direction into the original direction when it genuinely moves
outside the retained plane. Even optimal orthogonal alignment of bases
cannot make two genuinely distinct subspaces coincide. The minimum
distance after alignment remains informative because it reflects the
part of the discrepancy that cannot be removed by a change of
coordinates within the plane. Such a test should accompany
demonstrations that show excellent alignment on cases where the fitted
plane does not change. Otherwise an instructor might accidentally imply
that all instability is arbitrary rotation, when some instability
reflects a genuine lack of information about the target subspace.

## References

Hotelling, Harold. 1933a. “Analysis of a Complex of Statistical
Variables into Principal Components. Part i.” *Journal of Educational
Psychology* 24 (6): 417–41. <https://doi.org/10.1037/h0071325>.

Hotelling, Harold. 1933b. “Analysis of a Complex of Statistical
Variables into Principal Components. Part II.” *Journal of Educational
Psychology* 24 (7): 498–520. <https://doi.org/10.1037/h0070888>.

Jolliffe, Ian T., and Jorge Cadima. 2016. “Principal Component Analysis:
A Review and Recent Developments.” *Philosophical Transactions of the
Royal Society A* 374: 20150202.
<https://doi.org/10.1098/rsta.2015.0202>.

Pearson, Karl. 1901. “On Lines and Planes of Closest Fit to Systems of
Points in Space.” *The London, Edinburgh, and Dublin Philosophical
Magazine and Journal of Science* 2 (11): 559–72.
<https://doi.org/10.1080/14786440109462720>.
