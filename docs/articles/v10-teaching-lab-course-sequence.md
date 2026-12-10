# Teaching PCA with pcaLab: From Visual Rotation to Advanced Component Reasoning

> **Execution status.** This is an instructional source for pcaLab
> 0.8.0.9010. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial.

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

Run this initialization once in a clean local R session before following
the examples.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`

## Teaching PCA with pcaLab: From Visual Rotation to Advanced Component Reasoning

**Package:** `pcaLab`\
**Target version:** `0.8.0.9009` (source candidate; R execution pending)
**Role in the vignette system:** A dedicated teaching sequence that
converts the package mathematical demonstrations into lectures, computer
laboratories, exercises, and assessment prompts.

> This source is intentionally instructional. It is not precompiled
> here. Code that requires an optional backend is guarded in the
> examples or should be run only after
> [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)
> confirms availability.

### Visual summary

![Teaching PCA with pcaLab: scientific teaching infographic, diagram and
interpretation guide.](figures09D/pcaLab_10.svg)

Teaching PCA with pcaLab: scientific teaching infographic, diagram and
interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Learning objectives

The instructor or self-learner will learn to:

1.  teach PCA from visualization before matrix algebra;
2.  connect rotation, variance, eigenvectors, and SVD in a progressive
    sequence;
3.  use all ten `pca_teach_*()` functions coherently;
4.  teach signs, rank, reconstruction, and near-degenerate eigenspaces
    explicitly;
5.  introduce scaling and component selection as scientific decisions;
6.  use the interactive teaching application as a capstone rather than
    as a black box;
7.  design exercises that lead students from geometric intuition to
    reproducible R analysis.

### Scope and relationship to the other vignettes

This vignette is intentionally focused. It develops the topics below in
depth and avoids reproducing material assigned to other blocks.

**Developed here:** A dedicated teaching sequence that converts the
package mathematical demonstrations into lectures, computer
laboratories, exercises, and assessment prompts.

**Not developed here:** The full details of robust, generalized, and
structured engines are deliberately omitted; students are directed to
the corresponding focused vignettes after mastering the foundations.

### R04 data registry

Run the following once before the new recipes. All R chunks remain
unevaluated in this reading edition. Historical recipes retained below
may require additional setup or optional dependencies.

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

## Part I. Teaching mode

### 50. Use the ten teaching functions before the advanced engines

\
[`pca_teach_rotation`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md)`(``)`\
[`pca_teach_variance`](https://wep69.github.io/pcaLab/reference/pca_teach_variance.md)`(``)`\
[`pca_teach_eigen`](https://wep69.github.io/pcaLab/reference/pca_teach_eigen.md)`(``)`\
[`pca_teach_svd`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md)`(``)`\
[`pca_teach_scores`](https://wep69.github.io/pcaLab/reference/pca_teach_scores.md)`(``)`\
[`pca_teach_loadings`](https://wep69.github.io/pcaLab/reference/pca_teach_loadings.md)`(``)`\
[`pca_teach_reconstruction`](https://wep69.github.io/pcaLab/reference/pca_teach_reconstruction.md)`(``)`\
[`pca_teach_scaling`](https://wep69.github.io/pcaLab/reference/pca_teach_scaling.md)`(``)`\
[`pca_teach_ncomp`](https://wep69.github.io/pcaLab/reference/pca_teach_ncomp.md)`(``)`\
[`pca_teach_biplot`](https://wep69.github.io/pcaLab/reference/pca_teach_biplot.md)`(``)`

Each returns a structured teaching object containing some combination
of:

- title;
- concept;
- equations;
- steps;
- numerical data;
- optional plot object.

#### 50.1 Suggested classroom progression

**Class 1:** coordinates, rotation, and preservation of distance.\
**Class 2:** variance as information along a direction.\
**Class 3:** covariance, eigenvalues, and eigenvectors.\
**Class 4:** SVD, scores, and loadings.\
**Class 5:** scaling, correlation PCA, and biplots.\
**Class 6:** number of components and reconstruction.\
**Class 7:** permutation inference and bootstrap stability.\
**Class 8:** diagnostics and robust PCA.\
**Class 9:** sparse, missing-data, high-dimensional, and nonlinear PCA.\
**Class 10:** compositional, functional, dynamic, structured PCA, tours,
and reporting.

#### 50.2 Launch the interactive teaching laboratory

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"shiny"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  `[`pca_teach_app`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md)`(``)`\
`}`

The Shiny application is best used after students have seen the algebra
in static form. Interactivity should reinforce the geometry rather than
replace mathematical understanding.

------------------------------------------------------------------------

### 5. Rotation is the bridge from geometry to PCA

The attached teaching strategy that motivated this package starts from a
powerful idea: before introducing eigendecomposition, show students that
a cloud of points can be viewed from different directions.

#### 5.1 Rotate three simple observations

\
`rot`` ``<-`` `[`pca_teach_rotation`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md)`(``angle ``=`` ``45``)`\
`rot``$``title`\
`rot``$``concept`\
`rot``$``equations`\
`rot``$``data``$``original`\
`rot``$``data``$``rotated`\
`rot``$``data``$``rotation`

The demonstration uses a two-dimensional rotation. If a point has
coordinates $`(x,y)`$, a rotated coordinate system can be written as

``` math
x' = x\cos(\theta) + y\sin(\theta),
```

``` math
y' = -x\sin(\theta) + y\cos(\theta).
```

The transformed coordinates are weighted linear combinations of the
original variables. This is already the essential algebraic form of a
principal component.

#### 5.2 Verify that rotation preserves distance

\
`X0`` ``<-`` ``rot``$``data``$``original`\
`X1`` ``<-`` ``rot``$``data``$``rotated`\
\
[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``X0``)``)`\
[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``X1``)``)`\
\
[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``X0``)``)`` ``-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``X1``)``)``)``)`

**Interpretation.** An orthogonal rotation does not change the
underlying pairwise Euclidean distances. It changes the coordinate
system used to describe the same configuration. PCA uses this freedom to
choose axes that concentrate variance efficiently.

#### 5.3 Search for the direction of maximum variance

\
`var_demo`` ``<-`` `[`pca_teach_variance`](https://wep69.github.io/pcaLab/reference/pca_teach_variance.md)`(`\
`  angles ``=`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``0``, ``180``, by ``=`` ``1``)`\
`)`\
\
[`head`](https://rdrr.io/r/utils/head.html)`(``var_demo``$``data``)`\
`var_demo``$``steps`

A publication-style plot can be constructed from the returned teaching
data:

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ggplot2"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``p_var`` ``<-`` ``ggplot2``::`[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(`\
`    ``var_demo``$``data``,`\
`    ``ggplot2``::`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``angle``, ``projected_variance``)`\
`  ``)`` ``+`\
`    ``ggplot2``::`[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``0.7``)`` ``+`\
`    ``ggplot2``::`[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(`\
`      x ``=`` ``"Projection angle (degrees)"``,`\
`      y ``=`` ``"Variance of projected scores"``,`\
`      title ``=`` ``"Searching for the maximum-variance direction"`\
`    ``)`` ``+`\
`    `[`pca_theme_publication`](https://wep69.github.io/pcaLab/reference/pca_theme_publication.md)`(``)`\
\
`  ``p_var`\
`}`

The optimization problem is

``` math
\max_{\mathbf v} \; \mathbf v^\top \mathbf S\mathbf v
```

subject to

``` math
\mathbf v^\top\mathbf v = 1.
```

The unit-length constraint matters. Without it, multiplying
$`\mathbf v`$ by an arbitrarily large constant would make the projected
variance arbitrarily large.

------------------------------------------------------------------------

#### 6.1 Center the matrix

For an $`n \times p`$ data matrix $`\mathbf X`$, define a centered
matrix $`\mathbf X_c`$ by subtracting each column mean.

The sample covariance matrix is

``` math
\mathbf S = \frac{1}{n-1}\mathbf X_c^\top\mathbf X_c.
```

For a unit vector $`\mathbf v`$, the projected score vector is

``` math
\mathbf t = \mathbf X_c\mathbf v.
```

Its variance is

``` math
\operatorname{Var}(\mathbf t)
= \mathbf v^\top\mathbf S\mathbf v.
```

#### 6.2 Lagrange multiplier derivation

To maximize projected variance while enforcing
$`\mathbf v^\top\mathbf v=1`$, define

``` math
\mathcal L(\mathbf v,\lambda)
= \mathbf v^\top\mathbf S\mathbf v
- \lambda(\mathbf v^\top\mathbf v - 1).
```

Differentiating with respect to $`\mathbf v`$ gives

``` math
2\mathbf S\mathbf v - 2\lambda\mathbf v = 0,
```

therefore

``` math
\mathbf S\mathbf v = \lambda\mathbf v.
```

This is the eigenvalue problem.

The first principal loading vector is the eigenvector associated with
the largest eigenvalue. The second component uses the next eigenvector,
orthogonal to the first, and so on.

#### 6.3 Inspect the calculation directly

\
`eig_demo`` ``<-`` `[`pca_teach_eigen`](https://wep69.github.io/pcaLab/reference/pca_teach_eigen.md)`(``scale ``=`` ``FALSE``)`\
\
`eig_demo``$``data``$``covariance`\
`eig_demo``$``data``$``eigenvalues`\
`eig_demo``$``data``$``eigenvectors`\
`eig_demo``$``data``$``eigen_equation_residual`

The teaching function reports the numerical residual of

``` math
\mathbf S\mathbf v_k - \lambda_k\mathbf v_k.
```

A correctly computed eigensystem should have residuals close to
numerical zero.

#### 6.4 What an eigenvalue means in ordinary PCA

For classical covariance PCA,

``` math
\lambda_k = \operatorname{Var}(PC_k).
```

The proportion of variance explained is

``` math
\mathrm{PVE}_k
= \frac{\lambda_k}{\sum_j \lambda_j}.
```

The cumulative proportion through component $`K`$ is

``` math
\mathrm{CPVE}_K
= \sum_{k=1}^{K}\mathrm{PVE}_k.
```

A large first eigenvalue means that one direction captures much more
variance than other orthogonal directions. It does not automatically
mean that the component is biologically important, causal, inferentially
significant, or stable.

#### 6.5 The sign of an eigenvector is arbitrary

If

``` math
\mathbf S\mathbf v = \lambda\mathbf v,
```

then

``` math
\mathbf S(-\mathbf v) = \lambda(-\mathbf v).
```

Therefore $`\mathbf v`$ and $`-\mathbf v`$ define exactly the same PCA
axis. Software, operating systems, BLAS libraries, or repeated
decompositions can legitimately return opposite signs.

Never interpret a sign flip by itself as a scientific reversal.

------------------------------------------------------------------------

### 7. SVD is the computational form of the same geometry

For a centered matrix,

``` math
\mathbf X_c = \mathbf U\mathbf D\mathbf V^\top.
```

Then:

``` math
\mathbf T = \mathbf U\mathbf D = \mathbf X_c\mathbf V
```

contains the scores,

``` math
\mathbf V
```

contains the loading directions, and

``` math
\lambda_k = \frac{d_k^2}{n-1}.
```

Use the package teaching function:

\
`svd_demo`` ``<-`` `[`pca_teach_svd`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md)`(`\
`  data ``=`` `[`pca_example_agronomy`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)`(``seed ``=`` ``42``)``$``data``,`\
`  scale ``=`` ``TRUE`\
`)`\
\
[`names`](https://rdrr.io/r/base/names.html)`(``svd_demo``$``data``)`\
`svd_demo``$``equations`\
`svd_demo``$``steps`

#### 7.1 Why SVD is usually preferable computationally

Forming $`\mathbf X^\top\mathbf X`$ explicitly can amplify numerical
conditioning problems. SVD works directly with the rectangular data
matrix and is particularly natural when $`n`$ and $`p`$ differ strongly.

`pcaLab` therefore uses SVD for the classical PCA engine.

### A progressive teaching sequence using package functions

| Session | Conceptual target | Main pcaLab functions | Student product |
|---:|----|----|----|
| 1 | coordinates, rotation, projection | [`pca_teach_rotation()`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md) | hand calculation and rotating point cloud |
| 2 | variance as directional information | [`pca_teach_variance()`](https://wep69.github.io/pcaLab/reference/pca_teach_variance.md) | variance-versus-angle figure |
| 3 | eigenvalues and eigenvectors | [`pca_teach_eigen()`](https://wep69.github.io/pcaLab/reference/pca_teach_eigen.md) | geometric explanation of `S v = lambda v` |
| 4 | SVD and rank | [`pca_teach_svd()`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md) | link among `U`, `D`, `V`, scores, and PVE |
| 5 | scores and loadings | [`pca_teach_scores()`](https://wep69.github.io/pcaLab/reference/pca_teach_scores.md), [`pca_teach_loadings()`](https://wep69.github.io/pcaLab/reference/pca_teach_loadings.md) | labeled score/loading interpretation |
| 6 | reconstruction | [`pca_teach_reconstruction()`](https://wep69.github.io/pcaLab/reference/pca_teach_reconstruction.md) | error-versus-rank table and plot |
| 7 | scaling | [`pca_teach_scaling()`](https://wep69.github.io/pcaLab/reference/pca_teach_scaling.md) | covariance-vs-correlation comparison |
| 8 | dimensionality | [`pca_teach_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_teach_ncomp.md) | retention evidence table |
| 9 | biplots | [`pca_teach_biplot()`](https://wep69.github.io/pcaLab/reference/pca_teach_biplot.md) | interpretation checklist |
| 10 | integrated laboratory | [`pca_teach_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md) | guided analysis report |

#### Classroom exercise: why eigenvector sign does not matter

Ask students to fit the same centered PCA twice, multiply the first
loading vector by `-1`, and also multiply the corresponding score column
by `-1`. They should verify that the reconstructed rank-1 matrix is
identical. This exercise prevents one of the most persistent biological
interpretation errors in PCA.

#### Classroom exercise: nearly tied eigenvalues

Simulate two latent dimensions with almost equal variance. Resample
observations repeatedly and compare individual loading vectors with the
angle between the two-dimensional subspaces. Students should discover
that axis labels can rotate substantially while the joint subspace
remains stable. This prepares them for
[`pca_stability()`](https://wep69.github.io/pcaLab/reference/pca_stability.md)
and avoids overconfident axis-specific narratives.

#### Classroom exercise: scaling changes the scientific question

Create three traits measured in different units, fit covariance PCA and
standardized PCA, and ask which traits dominate each solution. The point
is not to identify one universally correct fit, but to connect
preprocessing to the meaning of variance.

#### Assessment prompts

1.  Explain in words why PCA is an optimization problem before writing
    any matrix equation.
2.  Distinguish an eigenvector loading from a correlation loading.
3.  Explain why two components can be uncorrelated without being
    independent.
4.  Give one situation in which ROBPCA is appropriate and one in which
    it is not.
5.  Explain why a binary matrix may call for logistic PCA.
6.  State what evidence you would use to retain three components rather
    than two.
7.  Explain why a treatment-colored score plot is not a significance
    test.
8.  Describe how you would communicate uncertainty in variable-component
    associations.

### Where to continue

After the teaching sequence, use `00-start-here-integrated-workflow.Rmd`
as the capstone analysis and assign one advanced-method vignette
according to the student’s application domain.

### Reproducibility note

The examples use package-generated or explicitly simulated teaching
data. They demonstrate workflow and interpretation, not empirical
evidence. For stochastic procedures, set and report a seed. For optional
engines, record backend versions with
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) and preserve
the preprocessing specification used to create the fitted object.

### Advanced interactive laboratory (08B)

Launch
[`pca_teach_lab_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)
for nine teaching tabs and five formative questions with feedback. The
deterministic example contains 25 constructed plots (five treatments in
five blocks) and four traits. Compare `balanced`, `mixed_units` (yield
converted from t/ha to kg/ha), and `outlier` (one injected extreme
measurement, not deleted). The first two processed traits illustrate the
Rayleigh quotient separately from the four-trait PCA. The eigen/SVD tab
also demonstrates an in-plane covariance perturbation with near-tied
leading eigenvalues.

\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``angle``=``90``, rank``=``1``)`\
`a``$``projection`\
`a``$``algebra`\
`a``$``reconstruction``$``errors`\
`b`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``"mixed_units"``, standardize``=``FALSE``)`\
`b``$``scaling`\
`m`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``level``=``"means"``, cutoff``=``.65``, nboot``=``50``, seed``=``123``)`\
`m``$``bootstrap_oc``$``axis`\
[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``)`

Students should report the active geometry, processed units, retained
rank and cutoff. Whole-block resampling is a teaching assumption, not
evidence about a real population. The app limits bootstrap to 10–200
attempts, with minimum 10 eligible attempts and 80% eligibility for
conditional intervals. Small counts do not establish inferential
coverage. The bootstrap result is bound to its committed settings;
changed settings require rerunning. The downloadable R script reproduces
the current deterministic calculation, not the bootstrap snapshot.
Optional Plotly 3D requires a browser with WebGL. The original
[`pca_teach_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md)
and scientific
[`pca_explorer_app()`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)
remain available.

## Part II. A classroom laboratory with explicit mathematical and scientific assessment

### Why teach the mathematics through an experimental question?

Students of agricultural sciences often encounter PCA as a plot
generated at the end of an experiment, with instructions to interpret
the percentage shown on each axis. This procedure can be useful for an
experienced analyst but is a poor introduction to the method. Without
understanding what a direction, projection, variance and loading
represent, students may conclude that an arrow is a treatment effect or
that a high cumulative percentage establishes scientific validity. The
sequence proposed here reverses that order: first construct and measure
geometric projections, then derive the optimization and its solution,
then fit the same geometry in R, and finally interpret a scientifically
contextualized example. The teaching functions and Shiny application
offer opportunities to change one parameter at a time while preserving
the other conditions. The pedagogical motivation follows the use of
concrete examples to introduce PCA discussed in Saccenti
([2024](#ref-Saccenti2024)). The examples and assessment sequence below
are proposed activities, not results of a validated education trial.

Begin with the scientific meaning of a row. For a balanced plot
experiment, one row should correspond to a declared observation or
experimental unit. A treatment label identifies the allocation but is
not an active quantitative measurement. A block identifier should be
retained for design analysis, not coded as a numeric variable solely
because the software accepts a numeric matrix. The same table can
support several targets, such as describing the variability of plot
observations, comparing the observed treatment profiles or analyzing
designed effects with an appropriate statistical model. Each of those
targets should be named before a student fits the analysis. The teaching
sequence is deliberately progressive: a small exact matrix allows manual
verification, a synthetic agronomic table allows interpretation with
units, and a near-tie example shows the limits of simple axis-by-axis
statements.

### A lesson plan for three laboratory meetings

The suggested class format is three meetings of 150 minutes, adaptable
to graduate or undergraduate levels. The first meeting is devoted to
geometry and algebra. Allow approximately 20 minutes for identifying
observations and variables, 35 minutes for rotation and projection, 35
minutes for the sample covariance and the eigenproblem, 35 minutes for a
paired R exercise and 25 minutes for assessment and discussion. At the
end, the student should be able to compute a projected variance and
explain why an eigenvector solves the constrained optimization. A short
written explanation is more informative than a screenshot of a
successful fit.

The second meeting concerns the scientific metric. Begin with two
columns expressed in very different units. Ask students to predict what
happens to covariance PCA when a yield measurement is converted from
tonnes per hectare to kilograms per hectare. Have them perform the
conversion while retaining the same physical values. Compare covariance
and correlation fits, introduce score and loading interpretation, and
reconstruct observations with one, two and all informative components.
The assessment should require the student to explain why a unit
conversion changes a covariance fit but not a conventional standardized
correlation fit. Conclude by discussing a limitation of using equal
standardized weights: variables with very different measurement
precision do not become equally informative simply because their sample
variance is one.

The third meeting moves from description to experiment and uncertainty.
Compare individual observations and treatment centroids, show that their
coordinate systems must be declared, and demonstrate a near-tied
eigenvalue perturbation. Introduce clustering as a new analytical
objective rather than a natural consequence of PCA. The final activity
is a mini-report in which students identify the dataset as synthetic,
specify the active responses, describe a chosen geometric feature and
state at least one limitation. Students with a stronger mathematical
background can derive the projector-distance identity or analyze the
relation between within and between scatter. For beginners, the same
idea can be understood using two distinct drawings of the same plane.
The laboratory interface complements the derivations; it should not be
used as a black box for grading an unexplained result.

### Case A. Manual rotation, projection and the leading eigenvector

Consider the matrix with four centered observations

``` math
Z=\begin{pmatrix}-2&-1\\-1&-2\\1&0\\2&3\end{pmatrix}.
```

Each column sums to zero. The sample covariance is obtained by
multiplying the transpose by the original matrix and dividing by three:

``` math
S=\frac{1}{3}\begin{pmatrix}10&10\\10&14\end{pmatrix}.
```

The diagonal entries describe the variance of each original column, and
the off-diagonal entry describes their covariance. A unit direction in
the plane can be written $`u(\theta)=(\cos\theta,\sin\theta)^\top`$. The
projected coordinates are $`Zu(\theta)`$, which have sample variance
$`u(\theta)^\top S u(\theta)`$. Substituting the entries of $`S`$ gives

``` math
q(\theta)=\tfrac{10}{3}\cos^2\theta+\tfrac{20}{3}\cos\theta\sin\theta+\tfrac{14}{3}\sin^2\theta.
```

The largest projected variance is the largest eigenvalue of $`S`$. To
see why, maximize $`u^\top S u`$ subject to $`u^\top u=1`$. Define the
Lagrangian $`L=u^\top S u-\lambda(u^\top u-1)`$. Differentiating with
respect to the vector gives $`2Su-2\lambda u=0`$. Hence
$`Su=\lambda u`$. Multiplying from the left by $`u^\top`$ and using the
unit constraint yields $`u^\top Su=\lambda`$. The maximum corresponds to
the leading eigenvalue because a symmetric covariance matrix has an
orthonormal eigenbasis, and the quadratic form along any unit vector is
a convex combination of its eigenvalues. The characteristic equation for
this example is

``` math
\det(S-\lambda I)=\lambda^2-8\lambda+40/9=0.
```

It gives $`\lambda_{1,2}=4\pm\sqrt{104}/3`$, so the largest eigenvalue
is approximately 7.399346 and the second is about 0.600654. The variance
captured by the first direction is $`7.399346/8`$, about 92.49 percent.
Its sign-reversed direction captures the same variance. The numerical
reference figure shows the curve obtained by evaluating the variance at
each integer angle between zero and 180 degrees. A student’s maximum on
that finite grid may differ slightly from the analytic maximum because
the true optimum need not occur at an integer angle.

![Rayleigh quotient by projection angle. Exact four-row example; maximum
approaches the leading eigenvalue. Independent Python reference; not
executed in pcaLab.](figuresR04/v10-01.svg)

Rayleigh quotient by projection angle. Exact four-row example; maximum
approaches the leading eigenvalue. Independent Python reference; not
executed in pcaLab.

\
`Z`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``-``2``,``-``1``,``-``1``,``-``2``,``1``,``0``,``2``,``3``)``,ncol``=``2``,byrow``=``TRUE``)`\
`S`` ``<-`` `[`cov`](https://rdrr.io/r/stats/cor.html)`(``Z``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``S``-`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``10``,``10``,``10``,``14``)``,``2``,``2``)``/``3``)``)``<``1e-12``)`\
`ee`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``S``,symmetric``=``TRUE``)`\
`angles`` ``<-`` ``(``0``:``180``)``*``pi``/``180`\
`U`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``angles``)``,`[`sin`](https://rdrr.io/r/base/Trig.html)`(``angles``)``)`\
`v`` ``<-`` `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``(``U`[`%*%`](https://rdrr.io/r/base/matmult.html)`S``)``*``U``)`\
[`c`](https://rdrr.io/r/base/c.html)`(``grid_angle``=`[`which.max`](https://rdrr.io/r/base/which.min.html)`(``v``)``-``1``,grid_max``=`[`max`](https://rdrr.io/r/base/Extremes.html)`(``v``)``,eigenvalue``=``ee``$``values``[``1``]``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``Z``,center``=``TRUE``,scale``=``FALSE``,ncomp``=``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``f``$``eigenvalues``)``,``ee``$``values``,tolerance``=``1e-8``)``)``)`

Ask students to draw a line from each original point to its projected
point. The residual vector should be orthogonal to the chosen direction.
If a unit direction is multiplied by two, the resulting inner product is
not a projection coordinate in a unit basis; dividing by the squared
norm is required to construct the orthogonal projector. Distinguish a
rotation of the coordinate system from projecting onto one axis. A
complete orthogonal rotation preserves every Euclidean distance; a
projection can shorten distances. The second direction is not chosen
independently without constraints; it must be orthogonal to the first
and maximizes the remaining variance. When both components are retained,
reconstructing the original centered matrix is exact up to numerical
rounding.

### Case B. Unit conversion and reconstruction in a synthetic CRD

The G01 registry contains 24 synthetic observations, with active columns
representing yield in tonnes per hectare, height in centimeters, and
leaf N and P concentrations. The dataset is constructed for teaching a
completely randomized design; its treatment labels are useful to
contextualize the rows, but the PCA objective is descriptive. Let $`D`$
be a diagonal conversion matrix with its first diagonal entry equal to
1000 and all others equal to one. If $`S`$ is the sample covariance of
the original values, the converted covariance is $`DSD`$. This is a
congruence transformation, not an orthogonal similarity, so the
eigenvalues generally change. In contrast, the sample correlation matrix
is invariant to positive individual unit conversions, because the
standard deviation of the converted variable is multiplied by the same
positive factor as its centered observations.

The independent numerical example demonstrates this difference. On the
covariance scale, PC1 accounts for 92.1324 percent of the total variance
with the original units, but about 99.99994 percent after converting
yield to kg/ha. The second number does not establish a nearly perfect
scientific model. It occurs because the large numerical magnitude of the
yield variance dominates the other variances on that metric. The
standardized PCA has the same spectrum before and after the conversion,
within numerical tolerance. The conclusion is that the choice of metric
is scientific, not simply computational. A correlation PCA gives equal
sample variance to each nonconstant active variable; that may be
suitable when their units are incommensurate, but it does not account
automatically for measurement error or the relative importance of
traits.

![Changing units changes covariance PCA. Yield converted from t/ha to
kg/ha; correlation PCA is invariant. Independent Python reference; not
executed in pcaLab.](figuresR04/v10-02.svg)

Changing units changes covariance PCA. Yield converted from t/ha to
kg/ha; correlation PCA is invariant. Independent Python reference; not
executed in pcaLab.

\
`g`` ``<-`` ``get_case``(``"G01"``)``; ``x`` ``<-`` ``g``$``x`\
`x2`` ``<-`` ``x``; ``x2``[``,``1``]`` ``<-`` ``1000``*``x2``[``,``1``]`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``x2``)``[``1``]`` ``<-`` ``"yield_kg_ha"`\
`f1`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``,scale``=``FALSE``)``; ``f2`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x2``,scale``=``FALSE``)`\
`f3`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``,scale``=``TRUE``)``; ``f4`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x2``,scale``=``TRUE``)`\
`frac`` ``<-`` ``function``(``f``)`` ``f``$``eigenvalues``[``1``]``/`[`sum`](https://rdrr.io/r/base/sum.html)`(``f``$``eigenvalues``)`\
[`sapply`](https://rdrr.io/r/base/lapply.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``f1``,``f2``,``f3``,``f4``)``,``frac``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``f3``$``eigenvalues``)``,`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``f4``$``eigenvalues``)``,tolerance``=``1e-8``)``)``)`

Now connect the choice of metric with reconstruction. In the
standardized geometry, if $`V_k`$ contains the first $`k`$ orthonormal
loading vectors, the fitted matrix is $`\hat Z_k=ZV_kV_k^\top`$. By the
SVD, the residual sum of squares is $`(n-1)\sum_{h>k}\lambda_h`$. The
curve in the next figure is calculated directly from the G01 spectrum.
It starts at total scatter $`4(24-1)=92`$ when no components are
retained. It decreases monotonically to zero when all informative
directions are retained. This behavior is guaranteed by the nested
orthogonal projection, not by the suitability of a low-rank model for
predicting a new biological process.

![Reconstruction error by rank. G01 standardized matrix; training
residual squared Frobenius norm. Independent Python reference; not
executed in pcaLab.](figuresR04/v10-03.svg)

Reconstruction error by rank. G01 standardized matrix; training residual
squared Frobenius norm. Independent Python reference; not executed in
pcaLab.

\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``x``)``; ``s`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)`\
`errs`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``0``:`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``z``)``,``function``(``k``)`` ``{`\
` ``if``(``k``==``0``)`` `[`return`](https://rdrr.io/r/base/function.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``z``^``2``)``)`\
` ``V`` ``<-`` ``s``$``v``[``,`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,drop``=``FALSE``]`\
` `[`sum`](https://rdrr.io/r/base/sum.html)`(``(``z``-``z`[`%*%`](https://rdrr.io/r/base/matmult.html)`V`[`%*%`](https://rdrr.io/r/base/matmult.html)[`t`](https://rdrr.io/r/base/t.html)`(``V``)``)``^``2``)`\
`}``)`\
`errs``; `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`diff`](https://rdrr.io/r/base/diff.html)`(``errs``)``<=``1e-10``)``)`

The teaching assessment can ask students to reconstruct one standardized
observation and return to physical units by multiplying each
reconstructed entry by its training standard deviation and adding the
original training mean. The recovered height and yield should be
reported with their own physical units, not as arbitrary score values.
Students should also distinguish the contribution of a variable to a
principal direction from the quality of representation of that variable
in a retained plane. A large squared coefficient on PC1 does not
necessarily imply that PC1 represents most of that variable’s original
variance; the eigenvalue scale is needed. Encourage them to compare the
coefficient, correlation loading, contribution and communality in the
same example, then explain what each answers. The discussion can prepare
the subsequent chapters on Ovalles-Collins without introducing a
selection rule before its assumptions are understood.

### Case C. Stable planes, unstable axes and experimental profiles

Consider a covariance with diagonal entries $`(1+\delta,1,0.2)`$, where
$`\delta>0`$ is small. Perturb only the first two coordinates by adding
the symmetric off-diagonal value $`\epsilon`$. The first two
eigenvectors rotate through an angle whose magnitude is

``` math
\theta=\tfrac12\arctan(2\epsilon/\delta),
```

for positive $`\delta`$ and $`\epsilon`$. This follows from
diagonalizing the two-by-two leading block by a rotation. The third axis
remains unchanged because the perturbation has no coupling with it. As
long as both eigenvalues in the leading block exceed the third
eigenvalue, the first two eigenvectors span exactly the same plane. In
the classroom example with $`\delta=0.02`$ and $`\epsilon=0.05`$, the
first-axis rotation is approximately 39.345 degrees, despite zero
distance between the two leading plane projectors in exact arithmetic.
The plotted curve varies the initial gap and holds the perturbation
fixed. This controlled example helps students see why a bootstrap may
yield unstable PC1 labels while the two-dimensional subspace remains
reproducible. It is not a claim that arbitrary perturbations preserve
the leading plane.

![First-axis rotation near an eigenvalue tie. Fixed off-diagonal
perturbation 0.05; plane unchanged by construction. Independent Python
reference; not executed in pcaLab.](figuresR04/v10-04.svg)

First-axis rotation near an eigenvalue tie. Fixed off-diagonal
perturbation 0.05; plane unchanged by construction. Independent Python
reference; not executed in pcaLab.

A separate practical application uses G02. It has five treatments and
six blocks, with four generic unitless active responses. The independent
scatter shows individual standardized scores, with treatment centroids
computed in the same frozen coordinate system. The centroid for a
treatment is simply the mean of its member scores. Since the
preprocessing and projection are affine maps, projecting the raw
treatment mean using the same frozen center, scale and loadings yields
the same centroid as averaging the individual scores. Refitting PCA to a
matrix of treatment means is another operation and can produce a
different center, scale and basis. A student comparing the two
approaches should not expect their PC1 columns to agree without aligning
the geometry. Also, a descriptive centroid is not an adjusted treatment
effect and a plotted spread of individual scores is not a confidence
interval for a treatment mean.

![Plot scores and treatment centroids. G02; centroids computed in the
same individual-fit coordinate system. Independent Python reference; not
executed in pcaLab.](figuresR04/v10-05.svg)

Plot scores and treatment centroids. G02; centroids computed in the same
individual-fit coordinate system. Independent Python reference; not
executed in pcaLab.

\
`g`` ``<-`` ``get_case``(``"G02"``)``; ``x`` ``<-`` ``g``$``x``; ``labels`` ``<-`` ``g``$``data``$``trt`\
`mu`` ``<-`` `[`colMeans`](https://rdrr.io/r/base/colSums.html)`(``x``)``; ``sc`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``x``,``2``,``sd``)`\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``x``,center``=``mu``,scale``=``sc``)``; ``V`` ``<-`` `[`svd`](https://rdrr.io/r/base/svd.html)`(``z``)``$``v``[``,``1``:``2``]`\
`T`` ``<-`` ``z`[`%*%`](https://rdrr.io/r/base/matmult.html)`V`\
`mt`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``T``,``labels``)``/`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``labels``)``)`\
`mx`` ``<-`` `[`rowsum`](https://rdrr.io/r/base/rowsum.html)`(``x``,``labels``)``/`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``labels``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``mt``,`[`scale`](https://rdrr.io/r/base/scale.html)`(``mx``,center``=``mu``,scale``=``sc``)`[`%*%`](https://rdrr.io/r/base/matmult.html)`V``,tolerance``=``1e-9``)``)``)`

In the Shiny teaching application, run one scenario at a time and ask
students to predict the result before adjusting the control. The
built-in balanced example has its own deterministic dataset, different
from G02, and should not be assumed to reproduce the G02 numbers. The
data-only function can be used to prepare a worksheet without opening a
browser. In the classroom, the instructor may construct the app object
with `run=FALSE` and then explicitly run it when the session is ready.
Bootstrap settings used in the teaching laboratory are intentionally
small; their role is to demonstrate repeated sampling and the meaning of
eligibility, not to establish calibrated interval coverage. If a chosen
scenario introduces an extreme value, retain it in the data and ask
students to explain its influence. Do not reward a student simply for
making the score plot look more compact after omitting it.

\
`a`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``scenario``=``"balanced"``,angle``=``45``,rank``=``1``)`\
`b`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``scenario``=``"mixed_units"``,standardize``=``FALSE``,rank``=``2``)`\
`c`` ``<-`` `[`pca_teach_lab_data`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)`(``scenario``=``"outlier"``,rank``=``2``)`\
[`str`](https://rdrr.io/r/utils/str.html)`(``a``$``projection``,max.level``=``1``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"shiny"``,quietly``=``TRUE``)``)`` ``{`\
` ``app`` ``<-`` `[`pca_teach_lab_app`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)`(``run``=``FALSE``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`inherits`](https://rdrr.io/r/base/class.html)`(``app``,``"shiny.appobj"``)``)`\
`}`

### Assessment rubric and feedback

A complete laboratory response should show the student’s own
calculation, the R output obtained locally, and a short interpretation
with the units and scientific target. Allocate marks separately to
definition of the data structure, mathematical reasoning, computational
reproduction, and interpretation. A student who reproduces a plot but
interprets a score separation as a significance test has not
demonstrated the scientific objective. A student who derives the correct
geometry but reports a different sign for the first eigenvector should
not be penalized if the corresponding scores are consistent. For near
ties, accept any orthonormal basis of the correct plane rather than
demanding a particular axis orientation. In coding exercises,
distinguish an incorrect result from an informative error raised by a
data contract.

A practical grading rubric can allocate 20 percent to specifying rows,
active variables and transformations, 30 percent to the derivation or
identity, 25 percent to reproducible R steps, and 25 percent to
scientific interpretation and limitations. These weights are a proposed
teaching policy, not empirically calibrated assessment weights. Provide
students with the independent reference figures and a small matrix to
calculate by hand; require them to distinguish which outputs were
generated by their own R execution. For accessibility, allow a static
representation of the same analysis if the interactive 3D or Shiny
display is unavailable. A static graph can still support the
mathematical learning objective if the coordinates and axis meanings are
provided.

### Exercises and solutions

**Exercise 1 (conceptual).** The first eigenvector in a student’s output
is the negative of the reference. How should the student verify whether
the result is equivalent?

**Solution.** Check that the eigenvalues agree and that both loadings
and corresponding scores are reversed together. Their product in
reconstruction is unchanged. Alternatively compare the rank-one
projector $`vv^\top`$.

**Exercise 2 (conceptual).** Why does converting yield from t/ha to
kg/ha change covariance PCA without changing the biological
measurements?

**Solution.** The new covariance is $`DSD`$, with the first variance
multiplied by one million and covariances with other columns by one
thousand. The covariance metric weights numerical scales.
Standardization cancels positive unit conversions, so the correlation
geometry remains unchanged.

**Exercise 3 (conceptual).** Is the plane formed by PC1 and PC2
necessarily unstable when PC1 rotates by nearly 40 degrees?

**Solution.** Not necessarily. In the constructed leading-block
perturbation, both axes rotate within the same plane, so its projector
remains unchanged. A perturbation coupling the leading block to the
third direction could alter the plane as well.

**Exercise 4 (computational).** For the four-row exact example, compute
the residual sum of squares after retaining PC1.

**Solution.** The error is
$`(4-1)\lambda_2=3(4-\sqrt{104}/3)=12-\sqrt{104}`$, approximately
1.80196. Verify with
`sum((Z-Z%*%ee$vectors[,1,drop=FALSE]%*%t(ee$vectors[,1,drop=FALSE]))^2)`.

**Exercise 5 (computational).** Use G02 to compare the centroid of one
treatment with the projection of its mean in the frozen individual fit.

**Solution.** Run the centroid recipe and inspect `mt` and
`scale(mx,center=mu,scale=sc)%*%V`. They agree because averaging
commutes with an affine transformation. A new fit to the matrix `mx` is
not constrained to use the same center, scale or loading matrix.

## Part III. Guided discovery, assessment, and transfer from classroom examples to field research

### Lesson 1: before software, negotiate the measurement scale

A useful extension of the first laboratory meeting is to let students
design the data matrix themselves. Present a hypothetical trial with
four fertilizer treatments, six plots per treatment, and measurements of
yield, plant height and two nutrient concentrations. Ask each group to
state the row identity and to distinguish a treatment, a replicate and a
response. The first common mistake is to place the treatment identifier
in the active numeric matrix after converting it to integers. The
numbers assigned to a treatment label are arbitrary codes, so a distance
of three between codes does not imply a larger biological difference
than a distance of one. The treatment factor can be displayed as
supplementary information on a score plot, but it should not enter the
ordinary active response matrix as a numerical variable. The second
common mistake is to treat four means and twenty-four plots as
alternative sizes of the same dataset. They correspond to different
observational profiles and hence different covariance matrices. The
teacher can return to these distinctions when presenting the rank limit
in the second meeting.

Introduce measurement units as a scientific issue rather than a
computational nuisance. Before computing a covariance matrix, ask
students to predict what will happen if yield is expressed in kilograms
instead of tonnes, or height in metres instead of centimetres. An
ordinary covariance is a product of two deviations and consequently
carries the product of their units. Converting one column by a positive
multiplicative factor changes its covariance with all other columns by
that factor and changes its variance by the square of the factor. The
eigenvectors of the resulting covariance matrix need not agree with
those obtained previously. An individual response’s numerical magnitude
can therefore dominate the geometry because of units rather than because
the response has greater biological importance. In a standardized
correlation analysis the corresponding scale factor cancels; this is a
mathematical invariance to positive unit conversion, not a demonstration
that standardized variables all have equal scientific relevance.

A good classroom activity is to provide each group with the same
four-row table but express one response in different units. Ask groups
to compute the leading direction without knowing that the tables are
physically equivalent. Compare their results before revealing the
conversion. The students should be able to explain why a physical
measurement can be unchanged while a mathematical representation
changes. Then have the groups apply column standardization and compare
the resulting score distances and projectors, allowing arbitrary sign
changes of individual axes. This approach links the familiar concept of
changing units to the more abstract idea of a metric. It also prevents
students from memorizing a rule that PCA should always be standardized.
If two measurements are already commensurate and their variation in
common units matters scientifically, retaining covariance geometry may
be the appropriate choice. The lesson should end with an explanation of
the scientific assumptions behind each metric rather than a competition
over which plot looks more attractive.

#### A short assessment of preprocessing decisions

Give students the following scenario: an agronomist records soil pH,
clay percentage, organic carbon and electrical conductivity across
several sites. Ask whether all four variables should be included,
whether any transformation might be appropriate, and how a site
identifier should be used. A satisfactory response identifies pH as an
already logarithmic measurement scale, avoids indiscriminately applying
another logarithm, and explains that a candidate transformation of a
positive skewed response needs a scientific rationale. It identifies
site as metadata if the aim is to examine site differences rather than
measure an arbitrary numerical site code. It explains how
standardization makes numerical units comparable but does not remove
sampling bias or measurement error. An excellent response additionally
recognizes that repeated samples at a site may be dependent, and that
the sampling design must determine uncertainty or validation folds. This
question has no unique preprocessing recipe without additional
scientific details. The marking criterion is whether the student can
articulate how the choices change the estimand and what information
would be needed to justify them.

### Lesson 2: from a matrix to an interpretable scientific statement

Students often learn to compute a covariance matrix but have difficulty
explaining why eigenvectors describe directions. The instructor can
build this connection using a scatter of two variables and a transparent
rotation overlay. First, ask the class to identify the vector from the
mean to each point. Next, project these vectors onto a candidate unit
direction and calculate the projected values. The variance of the
projected values equals the quadratic form in the covariance matrix.
Repeating the calculation for two or three candidate directions produces
a tangible optimization problem. Only after students have identified the
direction with the largest variance should the instructor introduce the
eigenvalue equation. This sequence makes the algebra a solution to an
observed geometric problem rather than a mysterious operation supplied
by software.

An exact supplementary calculation uses the diagonal covariance matrix
with diagonal entries 9 and 1. The direction making angle $`\theta`$
with the first coordinate has variance
$`9\cos^2(\theta)+\sin^2(\theta)`$. At zero degrees the variance is
nine; at ninety degrees it is one; at forty-five degrees it is five. The
leading direction is thus clear even before numerical computation.
Rotate the data by an arbitrary orthogonal matrix and show that the
entries of the covariance matrix change but its eigenvalues remain the
same. A student who recomputes only the diagonal entries after rotation
may incorrectly conclude that the original total variability has
changed. The trace remains ten and the eigenvalues remain nine and one.
This demonstrates the difference between variance along the chosen
coordinate axes and the invariant spectrum of an orthogonal
representation.

Introduce a second covariance matrix with diagonal entries 5.01 and 5.
The projected variance now changes very little as the direction rotates.
Although a mathematical maximum still exists, its direction is
practically fragile under perturbations. A small sampling fluctuation
may make a substantially different direction appear optimal. Ask
students to compare this case with the previous matrix. The difference
is not the size of the leading eigenvalue but the gap between the
leading and next eigenvalues. In a higher-dimensional example two
leading directions may rotate substantially within their joint plane
while the plane itself remains well determined. Students can learn to
report the dimension and orientation of the jointly retained subspace
rather than attaching a biological label to a poorly identified
individual component. This also prepares them for bootstrap alignment:
sign corrections can address arbitrary sign reversals, but they cannot
make a nearly unidentifiable direction scientifically stable.

#### An exact comparison of contributions and correlations

For a correlation PCA with unit diagonal, the squared coefficient of a
variable in an eigenvector describes that variable’s contribution to the
direction. The corresponding squared correlation with the score also
depends on the eigenvalue. A student may see a coefficient of 0.6 in two
different components and assume that the variable is equally well
represented by both. If the eigenvalues are 2 and 0.5, the squared
correlations are 0.72 and 0.18, respectively. The coefficient-based
contributions are both 36 percent. These quantities answer distinct
questions: the coefficient contribution describes the share of a unit
direction assigned to a variable, whereas the squared correlation
describes the fraction of that variable’s standardized variance
associated with the component. A component can have a substantial
coefficient on a variable while explaining only a small part of that
variable’s variation if its eigenvalue is small. The illustrative
coefficients refer to two axes in a hypothetical correlation geometry;
this is not a claim that an arbitrary complete eigenvector matrix can be
constructed from the two numbers alone.

An exercise that can be implemented with the G07 synthetic nutrient data
is to compute a table of eigenvector coefficients, variable-score
correlations, contributions and communalities for two retained axes. Ask
each group to choose one variable with high communality and one with low
communality, then explain the difference without calling either variable
inherently more important. A high communality indicates that a large
part of standardized variance is represented by those axes. A low
communality may indicate information in omitted components, not
necessarily poor measurement quality or lack of biological relevance. In
a nutrient study the interpretation of importance also requires
knowledge of plant physiology, the experimental objective and the
precision of the assays. This is an opportunity to explain why the
supplementary yield variable is not a constituent of the active nutrient
geometry and why an association with its scores is not a causal effect
of nutrients on yield.

\
`g`` ``<-`` ``get_case``(``"G07"``)`\
`z`` ``<-`` `[`scale`](https://rdrr.io/r/base/scale.html)`(``g``$``x``)`\
`E`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(`[`cov`](https://rdrr.io/r/stats/cor.html)`(``z``)``,symmetric``=``TRUE``)`\
`V`` ``<-`` ``E``$``vectors``[``,``1``:``2``,drop``=``FALSE``]`\
`T`` ``<-`` ``z`[`%*%`](https://rdrr.io/r/base/matmult.html)`V`\
`C`` ``<-`` ``100``*``V``^``2`\
`R`` ``<-`` `[`cor`](https://rdrr.io/r/stats/cor.html)`(``z``,``T``)`\
`H`` ``<-`` `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``R``^``2``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``C``)``-``100``)``)``<``1e-10``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``R``-`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``V``,``2``,`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``E``$``values``[``1``:``2``]``)``,``"*"``)``)``)``<``1e-10``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``variable``=`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``z``)``,C1``=``C``[``,``1``]``,C2``=``C``[``,``2``]``,`\
`                 r1``=``R``[``,``1``]``,r2``=``R``[``,``2``]``,communality``=``H``)``)`

The teacher should ask students to calculate one row of the table by
hand and use the remaining rows to verify their interpretation. This
avoids a common pattern in which students reproduce a table without
understanding any column. If the class uses a covariance PCA instead,
the variable-score correlation requires dividing by the variable’s
standard deviation. The formula learned for standardized data must not
be applied unchanged to the unstandardized case. A strong student
response identifies the condition of the formula, not merely its
numerical result.

### Lesson 3: experiment-level reasoning and uncertainty

The third meeting can extend from geometry to a designed experiment.
Present the synthetic G02 complete block dataset and ask students to
identify the experimental units. Give half of the groups the individual
plot matrix and the other half the treatment-mean matrix. Ask both
groups to compute the rank bound, the first two variance fractions and a
score plot. When results differ, require a written explanation before
students compare the plots. The matrix of treatment means has five rows,
so its centered rank is at most four even if a larger number of
responses were measured. If there were only three treatments, a centered
means PCA would have at most two positive directions. A
three-dimensional plot made using a numerical zero direction would not
add a scientifically informative component. In contrast, the plot-level
matrix may include within-treatment dispersion and block variability in
addition to differences among treatment profiles. A larger variance
fraction in the means analysis does not prove that means are the better
representation. The mean analysis emphasizes differences among profiles;
the plot analysis retains variation among observed units.

A useful follow-up is to project each treatment mean into the fitted
individual plot space. Students can verify that averaging the scores
within a treatment gives the same result as projecting the arithmetic
mean with the same frozen affine transformation. They should then fit a
new PCA to the means and inspect how the geometry changes. The new fit
has its own center, scale and loadings. The equality of the
supplementary centroid and mean projection does not imply that the
independent means fit has the same axes. A classroom discussion should
distinguish active observations, which determine a fit, from
supplementary observations, which are displayed without changing it. The
distinction becomes essential when students draw a graph containing both
treatment profiles and plot-level variation. Both point types must be
placed in a common frozen geometry before their distances are
interpreted together.

Introduce design-aware uncertainty only after the students understand
this deterministic comparison. For the complete block design, a
demonstration that resamples entire blocks preserves the collection of
treatment observations within each sampled block. Resampling independent
individual rows can distort the balance of the block structure. Block
resampling is a modeling decision: its interpretation depends on
assumptions about the sampling or exchangeability of blocks and does not
automatically reproduce an exact randomization test of treatment
effects. For split plots or repeated measurements, the independent unit
may differ between effects or objectives. A practical classroom exercise
is to give groups cards representing plot observations and ask them to
draw bootstrap samples under alternative rules. Students can immediately
see how independent row sampling can split a set of dependent
observations. For a repeated-measures trajectory, draw a whole plot’s
card containing every occasion; resampling entire trajectories preserves
temporal associations within each sampled unit but does not establish
that plots are independent when spatial dependence exists.

When demonstrating uncertainty in variable selection, use an explicit
eligibility denominator. For example, if 20 attempted bootstrap samples
yield 16 valid and eligible estimates for a particular axis, and a
variable is selected in 12 of those, the conditional selection frequency
is 75 percent. The proportion of all attempts that produced an eligible
selection is 60 percent. The difference reflects unavailable estimates,
not proof of a negative selection decision in failed attempts. The
student should report both proportions and identify why the four
attempts were unavailable. With nearly tied eigenvalues, an
individual-axis contribution may be undefined for the intended
scientific target even though the fitted subspace is useful. This makes
the exercise a practical introduction to missing results in simulation
and to the difference between statistical uncertainty and computational
failure.

### A formative assessment with contrasting misconceptions

The instructor can ask pairs of students to evaluate each of the
following statements, giving a reason and, when possible, a
counterexample from the practical sessions.

- A component with a large eigenvalue always identifies the most
  important biological process.
- Two groups that overlap in the first principal plane must overlap in
  every direction.
- Converting a column to a different positive measurement unit changes
  every PCA in the same way.
- A variable with a small loading can be deleted without affecting the
  analysis.
- The sign of a score distinguishes increasing from decreasing
  biological response independently of the chosen loading orientation.
- The most stable individual component must always belong to the most
  stable subspace.

A correct assessment rejects the first claim because the metric and
design determine which variation dominates. It rejects the second
because unplotted coordinates can separate the groups. The third is
rejected by the invariance of standardized geometry to positive
multiplicative conversion. The fourth is not justified by a single small
coefficient: a variable can contribute in other directions or represent
a scientifically important response even if its variance is poorly
captured by the displayed components. The fifth confuses the arbitrary
simultaneous sign of scores and loading vectors with the biological sign
of a measurement effect. The sixth is not a general theorem: different
subspaces have different spectral gaps and dimensions. In particular,
near ties can make individual axes unstable inside a stable joint
subspace. Instructors should reward reasoning that specifies the
relevant assumptions and avoids replacing one categorical misconception
with another.

For a summative assessment, assign a short research memo based on one
synthetic dataset. The student should describe the data provenance and
design, justify the active variables and metric, fit and interpret the
geometry, choose a displayed plane, assess at least one sensitivity
issue, and report the limitations of the analysis. The memo should
distinguish results computed by the student from expected behavior
described in the instructions. If a package function cannot be run
because a dependency is unavailable, the student should document that
limitation and use the independent mathematical reference to demonstrate
understanding, without inventing a numerical output. A useful grading
strategy is to allocate more credit to the explanation of assumptions
and the correspondence between results and scientific statements than to
decorative formatting. This encourages students to carry good habits
into research rather than treating the software output as an answer key.

Finally, adapt the timing of the meetings to the learners’ background. A
class with limited linear algebra may spend longer on projection and
matrix multiplication, whereas postgraduate researchers may move more
rapidly to experimental weighting, subspace stability and
reproducibility. The interactive laboratory is a supplement to the
mathematical explanation, not a substitute for it. Require students to
record settings, make a prediction before moving a slider, and explain
the discrepancy if the displayed result differs from their expectation.
The exported script can reproduce a deterministic calculation; any
bootstrap activity also requires the number of attempts and the seed.
Before using the application in a live classroom, install its optional
dependencies and confirm that it runs locally, then prepare the static
examples as an alternative for computers without a working graphics or
Shiny installation. This contingency maintains the pedagogical
objectives even when technology is unavailable.

The complementary reference calculation for G07 verifies the
relationship between standardized variable-score correlations and
eigenvector coefficients multiplied by the square roots of eigenvalues.
Its maximum absolute discrepancy is about one times ten to the power
minus fifteen. The contribution totals also agree with one hundred
percent to rounding. These independently calculated identities provide
an answer-checking reference for the classroom, not evidence that the
local R exercise has already been run.

## References

Saccenti, Edoardo. 2024. “A Gentle Introduction to Principal Component
Analysis Using Tea-Pots, Dinosaurs, and Pizza.” *Teaching Statistics* 46
(1): 38–52. <https://doi.org/10.1111/test.12363>.
