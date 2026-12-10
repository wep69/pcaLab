# Gaussian mixtures and fuzzy membership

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
> 0.8.0.9015. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Gaussian mixtures and fuzzy membership: scientific teaching
infographic, diagram and interpretation
guide.](figures09D/pcaLab_29.svg)

Gaussian mixtures and fuzzy membership: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A mixture model describes the density as a weighted combination of
component distributions; fuzzy c-means instead optimizes distances
weighted by memberships. Both return soft assignments but the numerical
quantities have different meanings. In transition zones of a soil
survey, ambiguity may be scientifically meaningful rather than a
classification error.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on gaussian mixtures and fuzzy membership; the
integrated workflow is in `v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Soft clustering: Gaussian mixtures and fuzzy c-means

These methods operate on the same active rows as hierarchical and
partition clustering. For a PCA of treatment means, the membership
matrix describes the means, not the original replicates. For a PCA of
individual observations, each row refers to its own observation ID. No
supplementary row is classified.

\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``g`` ``<-`` `[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``iris``[``, ``1``:``4``]``, k ``=`` ``3``, modelNames ``=`` ``"EEE"``)`\
`  `[`head`](https://rdrr.io/r/utils/head.html)`(``g``$``membership``)`\
`  ``g``$``soft_mass`\
`  ``g``$``bic`\
`}`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``fz`` ``<-`` `[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``iris``[``, ``1``:``4``]``, k ``=`` ``3``, m ``=`` ``2``, seed ``=`` ``17``)`\
`  `[`head`](https://rdrr.io/r/utils/head.html)`(``fz``$``membership_matrix``)`\
`  ``fz``$``fuzzy_indices`\
`  ``fz``$``start_diagnostics`\
`}`

Gaussian posterior probabilities are conditional on the fitted mixture
and its covariance assumptions. Fuzzy membership degrees are relative
geometric assignments, not probabilities. Both have row sums of one;
entropy and the largest-minus-second-largest membership margin describe
assignment ambiguity, not sampling uncertainty. A fitted component may
have positive soft mass but no maximum-membership rows. `model_k` and
`k` record these distinct counts. The fuzzy objective is the sum of
membership-to-the-power-m times squared Euclidean distances; Xie-Beni
divides it by the row count and smallest squared center separation. The
hard partition indices are not soft-model selection criteria. BIC is
comparable only for likelihood fits to the same data and geometry. The
next phase addresses candidate selection, and phase 06D addresses
resampling. Neither is certified by these descriptive metrics.

### A small verification: Ambiguity of equal membership

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`u`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``.9``,``.1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``.5``,``.5``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``.6``,``.4``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``u``)``-``1``)``<``1e-12``)``)`\
`1``-`[`apply`](https://rdrr.io/r/base/apply.html)`(``u``,``1``,``max``)`

### Applied agronomy exercise

Fit a mixture and fuzzy partition on the same retained score coordinates
when the optional engines are available. Inspect membership rows and
identify observations with competing groups. Compare the hard
classifications and repeat after changing the chosen number of groups.
Record any convergence warnings.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

Mixture posterior class probabilities are conditional on the fitted
model; fuzzy memberships are not posterior probabilities. Hard-label
bootstrap stability does not quantify the full distribution of soft
memberships. Never interpret a membership value as a sampling-confidence
measure.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_cluster_probabilistic()`

Gaussian mixture clustering of active PCA rows.

\
[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``x``, k ``=`` ``3L``, dims ``=`` ``NULL``,`\
`    space ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"preprocessed"``)``, seed ``=`` ``NULL``, silhouette ``=`` ``TRUE``,`\
`    max_dist_bytes ``=`` ``512`` ``*`` ``1024``^``2``, ``...``)`

- **x:** A pca_fit or real numeric matrix/data frame.

- **k:** Fixed number of Gaussian mixture components, at least one.

- **dims:** Selected PC indices.

- **space:** Scores or stored preprocessed classical PCA variables.

- **seed:** Optional local RNG seed.

- **silhouette:** Compute descriptive hard-partition silhouette.

- **max_dist_bytes:** Approximate distance workspace budget.

- **…:** Named Mclust options: modelNames, prior, control,
  initialization, warn, verbose. Noise initialization and cached BIC
  fits are not supported.

**Returns:** A pca_cluster with conditional posterior membership,
model_k, hard cluster count k, entropy, ambiguity, BIC and engine
details.

BIC selects covariance structure at fixed k. Posterior membership is
conditional on the fitted model, not sampling uncertainty or a
calibrated prediction guarantee. Engine warnings are not suppressed. No
additional scaling is performed. WSS, CH and silhouettes refer only to
the maximum-membership partition in Euclidean geometry.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``, quietly ``=`` ``TRUE``)``)`` ``{`\
[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``iris``[``, ``1``:``4``]``, ``3``, modelNames ``=`` ``"EEE"``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, ncomp ``=`` ``2``)`\
[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``f``, ``2``, dims ``=`` ``1``:``2``, modelNames ``=`` ``"EII"``)`\
[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``iris``[``, ``1``:``4``]``, ``1``, modelNames ``=`` ``"EEE"``)`\
`}`

#### `pca_cluster_fuzzy()`

Fuzzy c-means clustering of active PCA rows.

\
[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``x``, k ``=`` ``3L``, dims ``=`` ``NULL``,`\
`    space ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scores"``, ``"preprocessed"``)``, m ``=`` ``2``, nstart ``=`` ``10L``,`\
`    iter.max ``=`` ``300L``, reltol ``=`` ``1e-8``, seed ``=`` ``NULL``, silhouette ``=`` ``TRUE``,`\
`    max_dist_bytes ``=`` ``512`` ``*`` ``1024``^``2``)`

- **x:** A pca_fit or real numeric matrix/data frame.

- **k:** Number of fuzzy groups, at least two and less than row count.

- **dims:** Selected PC indices.

- **space:** Scores or stored preprocessed classical PCA variables.

- **m:** Fuzzifier greater than one.

- **nstart:** Number of random initializations.

- **iter.max:** Maximum iterations per initialization.

- **reltol:** Positive engine stopping tolerance.

- **seed:** Optional local RNG seed.

- **silhouette:** Compute hard-partition silhouette when defined.

- **max_dist_bytes:** Approximate distance workspace budget.

**Returns:** A pca_cluster with fuzzy membership, centers, objective,
per-start diagnostics, partition coefficient, modified coefficient and
Xie-Beni index.

Uses e1071 batch c-means with equal row weights and Euclidean distances.
Only finite starts below the iteration cap are eligible; the lowest
recomputed objective is retained. This is not a global optimum or
independent convergence certificate. Fuzzy degrees are not
probabilities. Xie-Beni is undefined for coincident centers. No extra
scaling.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``, quietly ``=`` ``TRUE``)``)`` ``{`\
[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``iris``[``, ``1``:``4``]``, ``3``, seed ``=`` ``7``)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``, ``1``:``4``]``, ncomp ``=`` ``2``)`\
[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``f``, ``2``, m ``=`` ``1.5``, seed ``=`` ``8``)`\
[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``iris``[``, ``1``:``4``]``, ``3``, m ``=`` ``2.5``, seed ``=`` ``9``)`\
`}`

## Expanded scientific tutorial (R08)

> **Reproducibility.** The new numerical illustrations are independent
> Python references from synthetic teaching data, not executed pcaLab
> results. Run R recipes locally.

Methodological reading: Bezdek et al. (1984) and Scrucca et al. (2016).

\
`read_r08`` ``<-`` ``function``(``id``)`` ``{`\
`  ``path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, ``"datasets"``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(``id``,``".csv"``)``, package``=``"pcaLab"``)`\
`  ``if`` ``(``!`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Install the updated pcaLab source with registered datasets."``)`\
`  ``utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``, stringsAsFactors``=``FALSE``, check.names``=``FALSE``, colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`}`\
`response_r08`` ``<-`` ``function``(``d``)`` ``{`\
`  ``x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``[``,`[`grep`](https://rdrr.io/r/base/grep.html)`(``"^V[0-9]+$"``,`[`names`](https://rdrr.io/r/base/names.html)`(``d``)``)``,drop``=``FALSE``]``)`\
`  `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` ``d``$``observation_id`\
`  ``x`\
`}`

### Soft classification is not a single form of uncertainty

A hard clustering assigns an integer label to each row. A soft method
returns a vector of values associated with the fitted groups. Gaussian
mixtures and fuzzy c-means both produce nonnegative row vectors summing
to one, but that algebraic property does not make them equivalent. A
Gaussian mixture supplies conditional component probabilities under a
fitted probability model; fuzzy c-means supplies degrees that minimize a
geometric objective. Neither is automatically a measure of sampling
uncertainty. A third quantity, bootstrap stability of a hard partition,
estimates how a specified procedure changes under resampling. It is a
separate analysis discussed in tutorial 31. In a crop trial it is
tempting to call all three quantities a probability of genotype
membership. That wording obscures their assumptions and the target of
inference.

Suppose a genotype mean lies between groups associated with early
flowering and high biomass. An estimated mixture responsibility may
indicate that two Gaussian component densities assign similar relative
support to its profile. A fuzzy membership may indicate similar
distances to fitted prototypes. A bootstrap analysis may show that the
genotype’s neighbors change across resampled blocks. These can agree or
disagree, and none alone is a probability of a biological mechanism. In
particular, a point far from every fitted group can have a large maximum
mixture probability if one tail is less small than the other tails.
Examine absolute fit and outlier diagnostics as well as relative
membership.

#### Gaussian mixtures

For $`K`$ components with positive mixing weights $`\pi_g`$ summing to
one, means $`\mu_g`$ and positive definite covariance matrices
$`\Sigma_g`$, the density is

``` math
f(z_i)=\sum_{g=1}^K\pi_g\phi(z_i;\mu_g,\Sigma_g).
```

Bayes’ rule for a fitted model gives the conditional responsibility

``` math
u_{ig}=\frac{\pi_g\phi(z_i;\mu_g,\Sigma_g)}{\sum_h\pi_h\phi(z_i;\mu_h,\Sigma_h)}.
```

The likelihood is the product of the mixture densities across
independent rows. Its log is the sum of the log of the mixture sums, not
the sum of log densities of one hard assignment per row. Computing
responsibilities in log space avoids underflow when profiles have tiny
densities. In the expectation-maximization algorithm, the E-step
evaluates responsibilities; the M-step uses them as fractional weights
for updating parameters subject to the covariance constraints. The
observed-data likelihood should not decrease in exact EM iterations, but
the solution can be local and sensitive to initialization. The package
relies on `mclust` and checks that a finite model is returned at the
requested number of components. The documented engine status does not
certify global optimality or convergence independently.

A full covariance component can represent an elongated ellipse in two
dimensions. Spherical and diagonal covariance structures impose
different constraints. The `mclust` names encode volume, shape and
orientation restrictions; for example, EII uses equal-volume spherical
components and VVV allows varying volume, shape and orientation. The
number of free covariance parameters for a full matrix in dimension q is
$`q(q+1)/2`$ per component before shared restrictions. With small group
sizes, a fully unconstrained covariance model may be singular or poorly
estimated. A large fitted likelihood alone is not enough to justify its
flexibility. One component concentrated around an unusual point can
produce a degeneracy in an unconstrained mixture. Regularization,
constraints and diagnostics matter.

The R wrapper fits at a specified component count and selects a
covariance model within permitted `modelNames`; an across-count
candidate comparison belongs to the validation layer. The BIC convention
used by `mclust` is $`2\ell-d\log n`$, where $`d`$ is the number of
fitted parameters; larger is preferred. Some software defines BIC with
the opposite sign. The Python reference converts its reported BIC to the
maximizing convention. Do not compare numerical BIC from different score
dimensions, response variables or sets of observations as though the
likelihoods refer to the same sample space. The independent reference
uses small covariance regularization, so numerical BIC is not a
certification of the R engine. Scrucca et al. (2016) describe the mclust
framework and covariance model family.

#### Fuzzy c-means

With a fuzzifier $`m>1`$, fuzzy c-means minimizes

``` math
J_m=\sum_i\sum_g u_{ig}^{m}\|z_i-c_g\|^2,\quad u_{ig}\geq0,\quad\sum_g u_{ig}=1.
```

For fixed memberships, differentiating with respect to a center and
equating the derivative to zero gives the weighted mean
$`c_g=\sum_i u_{ig}^{m}z_i/\sum_i u_{ig}^{m}`$. For fixed distinct
centers and positive distances, the constrained minimization over a
membership row gives a quantity proportional to $`d_{ig}^{-2/(m-1)}`$,
normalized over all centers. If a distance is zero, this expression
cannot be evaluated literally; membership can be allocated to the
coincident center or centers according to a documented tie rule. The
independent reference splits equally across zero-distance centers. The R
implementation delegates the iterative algorithm to
[`e1071::cmeans`](https://rdrr.io/pkg/e1071/man/cmeans.html), checks
membership dimensions and finiteness, recomputes the Euclidean objective
from returned centers and excludes starts near the iteration cap. It
retains the best eligible start under the same m. Bezdek, Ehrlich and
Full (1984) describe the algorithm.

As m approaches one from above, the membership update favors the nearest
center increasingly strongly. Larger m flattens the distance-based
membership values for fixed centers. In a fitted model the centers
themselves can move, so changes in average entropy need not be monotone
in every dataset. The value of the objective depends directly on m;
comparing $`J_{1.5}`$ with $`J_3`$ to select the fuzzifier is invalid as
a common loss comparison. A user should choose a meaningful range and
show sensitivity of membership, hard assignments and representative
centers. The degrees are not conditional probabilities unless a separate
probabilistic interpretation is justified.

The fuzzy partition coefficient is $`PC=n^{-1}\sum_{i,g}u_{ig}^2`$. For
K groups it ranges from $`1/K`$ for uniform rows to one for hard rows.
The modified partition coefficient is $`(K\,PC-1)/(K-1)`$ for K greater
than one. Entropy $`H_i=-\sum_g u_{ig}\log u_{ig}`$ ranges from zero to
$`\log K`$; normalized entropy divides by that bound when K exceeds one.
The Xie-Beni index divides the fitted fuzzy objective by n times the
minimum squared distance between centers. It is undefined if centers
coincide. These metrics measure properties of the membership and centers
under the given fuzzifier. Neither high PC nor low entropy proves that
the groups correspond to real populations.

#### Soft mass, hard count and ambiguity

The maximum-membership classification selects the largest entry of each
row. In a tie the package takes the first maximum. The number of
distinct hard labels may be smaller than the requested number of mixture
components or fuzzy centers. A component can receive fractional mass
from many observations while never receiving the largest membership of
any row. Therefore the model count and hard group count are stored
separately. For a component, report both its soft mass (the sum of
membership entries across rows) and its hard count. In a mixture model
the estimated mixing proportions from the fitting procedure relate to
responsibilities, but they should not be confused with the hard
frequency.

The ambiguity index is one minus the maximum membership. The margin is
the difference between the largest and second-largest values. Consider
two membership vectors with the same maximum, 0.5: $`(0.5,0.49,0.01)`$
and $`(0.5,0.25,0.25)`$. Their ambiguity is identical while their
margins differ. The first is close to a decision boundary between two
alternatives; the second distributes remaining membership evenly.
Entropy summarizes the whole row, but its normalized value does not
eliminate the dependence on the model and membership definition. The
package reports both maximum and margin, and users should consider all
entries before assigning biological labels.

### Case A. G09: shared geometry, different meanings

Fit the two-axis correlation PCA of the 120 synthetic G09 observations.
In the independent reference, a three-component full-covariance Gaussian
mixture is fitted by a scikit-learn engine with multiple starts and
regularization, and a separate fuzzy implementation is fitted at four m
values. The generating label is not included in either objective. A
side-by-side membership map orders rows independently by local hard
label and maximum membership. Column positions are not matched across
methods. To inspect the same row, join by observation ID rather than by
the horizontal position in the heatmap.

At m equal to two, fuzzy membership is generally more diffuse in this
fixture than the fitted mixture responsibilities. The mean normalized
entropy in the independent table is approximately 0.563 for the fuzzy
fit and 0.208 for the mixture. It would be an error to conclude that the
mixture is more statistically certain merely because its numbers are
more concentrated. The mixture fit and fuzzy objective have different
definitions. The mixture has additional covariance parameters, while
fuzzy c-means uses Euclidean prototype distances. A useful comparison
reports the hard partitions and the original memberships separately,
identifies rows with disagreement after matching labels, and examines
those rows in the original feature space. The known generating labels
can be used for external validation only because this is a synthetic
fixture.

\
`d`` ``<-`` ``read_r08``(``"G09"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``, scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` ``{`\
` ``a`` ``<-`` `[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``f``,k``=``3``,modelNames``=``"VVV"``,seed``=``19``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``a``$``membership_matrix``)``-``1``)``)``<``1e-8``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``soft_mass``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``membership``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``bic``)`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``,quietly``=``TRUE``)``)`` ``{`\
` ``b`` ``<-`` `[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``f``,k``=``3``,m``=``2``,seed``=``42``,nstart``=``12``,iter.max``=``500``)`\
` `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``b``$``membership_matrix``)``-``1``)``)``<``1e-8``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``b``$``soft_mass``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``b``$``membership``)`\
`}`

The row-sum check is a necessary structural condition, not proof of
convergence. For a direct wrapper comparison, use the same R engine
settings, compare the objective and memberships after a legitimate label
permutation, and inspect warnings and eligible starts. The Python
reference deliberately uses different optimization implementations and
should not be treated as bit-for-bit expected R output.

#### Independent numerical reference

| method | hard_k | normalized_entropy | mean_ambiguity | pc | mpc | bic_max | xie_beni | objective |
|----|----|----|----|----|----|----|----|----|
| GMM full k=3 | 3 | 0.2077 | 0.08584 | 0.8702 | 0.8053 | -758.6 | NA | NA |
| fuzzy m=1.5 | 3 | 0.2406 | 0.08648 | 0.8621 | 0.7932 | NA | 0.1688 | 83.87 |
| fuzzy m=2 | 3 | 0.5633 | 0.2315 | 0.6553 | 0.483 | NA | 0.1367 | 61.97 |
| fuzzy m=2.5 | 3 | 0.7394 | 0.3385 | 0.5304 | 0.2956 | NA | 0.09732 | 40.43 |
| fuzzy m=3 | 3 | 0.8347 | 0.4105 | 0.4601 | 0.1901 | NA | 0.06488 | 24.99 |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-29.1. Soft membership maps.](figuresR08/v29_01.svg)

Figure R08-29.1. Soft membership maps.

*Figure R08-29.1. Gaussian posterior vs fuzzy degree; separate order and
labels. Independent Python reference on synthetic teaching data.*

### Case B. G11: ambiguous axes and membership sensitivity

G11 is a covariance-profile fixture with near-tied spectral directions.
There is no generating cluster label in its registry. The reference uses
a newly computed two-dimensional correlation PCA; the covariance
near-tie property must not be asserted automatically for the scaled
geometry. Inspect the actual spectrum before making a statement about an
eigenvalue gap. A rotational ambiguity inside a retained Euclidean
subspace does not change distances, but a constrained covariance mixture
can be orientation-sensitive. A change in the retained subspace itself
changes both distance-based and probabilistic assignments.

The normalized entropy maps are deliberately displayed with the same
color scale from zero to one. The same numerical color indicates the
same normalized entropy formula, not the same interpretation of
membership. Regions of diffuse memberships show where a hard label is
less representative of the fitted soft description. In this fixture,
increasing m from 1.5 to 3 increases the fitted fuzzy entropy in the
independent results; the modified partition coefficient decreases. This
is expected in the fixed-center limit, but the centers are refitted for
every m. Report the empirical curve as a sensitivity analysis, not as a
general theorem about all fitted solutions.

\
`d`` ``<-`` ``read_r08``(``"G11"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``,quietly``=``TRUE``)``)`` ``{`\
`  ``for``(``m`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``1.5``,``2``,``2.5``,``3``)``)`` ``{`\
`    ``b`` ``<-`` `[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``f``,k``=``3``,m``=``m``,seed``=``42``,nstart``=``12``,iter.max``=``500``)`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``m``=``m``,entropy``=``b``$``mean_normalized_entropy``,ambiguity``=``b``$``mean_ambiguity``)``)`\
`    `[`print`](https://rdrr.io/r/base/print.html)`(``b``$``soft_mass``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``b``)``$``metrics``)`\
`  ``}`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` ``{`\
` ``a`` ``<-`` `[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``f``,k``=``3``,modelNames``=`[`c`](https://rdrr.io/r/base/c.html)`(``"EII"``,``"EEE"``,``"VVV"``)``,seed``=``19``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``model_name``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``mean_normalized_entropy``)`\
`}`

For actual experimental profiles, interpretation of a covariance model
requires the correct unit of analysis. Repeated measurements from a
common plot are not independent draws simply because the rows have been
projected onto principal components. Mixture likelihood and BIC computed
as if all rows were independent may be inappropriate for population
inference. A descriptive clustering of the rows can still be useful if
the dependence is stated. For a treatment-profile analysis, the
precision of the estimated means and the uncertainty of the PCA must be
addressed separately; a component probability conditional on fitted
means does not propagate their estimation error.

#### Independent numerical reference

| method | hard_k | normalized_entropy | mean_ambiguity | pc | mpc | bic_max | xie_beni | objective |
|----|----|----|----|----|----|----|----|----|
| GMM full k=3 | 3 | 0.3949 | 0.2003 | 0.7218 | 0.5826 | -589.1 | NA | NA |
| fuzzy m=1.5 | 3 | 0.3429 | 0.1394 | 0.7935 | 0.6902 | NA | 0.2551 | 98.66 |
| fuzzy m=2 | 3 | 0.6634 | 0.2938 | 0.5857 | 0.3786 | NA | 0.2161 | 68.63 |
| fuzzy m=2.5 | 3 | 0.8227 | 0.4005 | 0.4699 | 0.2049 | NA | 0.1706 | 43.1 |
| fuzzy m=3 | 3 | 0.8795 | 0.459 | 0.4254 | 0.1381 | NA | 0.1216 | 25.88 |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-29.2. Ambiguity in near-tie
geometry.](figuresR08/v29_02.svg)

Figure R08-29.2. Ambiguity in near-tie geometry.

*Figure R08-29.2. G11: entropy is conditional on different membership
definitions. Independent Python reference on synthetic teaching data.*

![Figure R08-29.3. Fuzzifier sensitivity.](figuresR08/v29_03.svg)

Figure R08-29.3. Fuzzifier sensitivity.

*Figure R08-29.3. Independent fitted centers vary with m. Independent
Python reference on synthetic teaching data.*

![Figure R08-29.5. Decision ambiguity.](figuresR08/v29_05.svg)

Figure R08-29.5. Decision ambiguity.

*Figure R08-29.5. Maximum and difference of top two memberships answer
different questions. Independent Python reference on synthetic teaching
data.*

### Case C. G10: extreme points and apparently confident assignments

Use all 80 G10 observations, including the injected extreme. For each
soft method display ambiguity as one minus the largest membership. A low
ambiguity may occur near a prototype, or far from all prototypes when
one is relatively closer than the others. A Gaussian responsibility is
normalized by the mixture density at that point, so even a tiny absolute
density can yield a large responsibility for one component. For fuzzy
membership, distance ratios are similarly relative. Neither is an
absolute novelty score. The figure therefore cannot establish whether
the extreme observation is a measurement error or a rare valid response.

The independent fit uses three groups. The Gaussian model has relatively
concentrated average memberships, while fuzzy membership becomes more
diffuse as m increases. The Xie-Beni and fuzzy objective columns
decrease with m in this particular fit, but they are not comparable
losses for choosing m across definitions. Inspect how many rows each
hard group contains, whether a component has very small soft mass and
whether the covariance estimates are numerically well behaved. A
three-component fit can allocate a component to the extreme rather than
recover an underlying continuum. The absence of a ground truth label for
G10 makes external recovery unavailable; the correct entry for such a
comparison is missing, not zero.

\
`d`` ``<-`` ``read_r08``(``"G10"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` ``{`\
` ``a`` ``<-`` `[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)`(``f``,k``=``3``,modelNames``=`[`c`](https://rdrr.io/r/base/c.html)`(``"EII"``,``"EEE"``,``"VVV"``)``,seed``=``19``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``soft_mass``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``a``$``membership``[`[`order`](https://rdrr.io/r/base/order.html)`(``a``$``membership``$``ambiguity``)``,``]``,``10``)``)`\
`}`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``,quietly``=``TRUE``)``)`` ``{`\
` ``b`` ``<-`` `[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``f``,k``=``3``,m``=``2``,seed``=``42``,nstart``=``12``,iter.max``=``500``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``b``$``soft_mass``)``; `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``b``)``$``metrics``)`\
`}`

Retain the original observation identities in any export of memberships.
To report confidence in a field application, separate model-based
ambiguity, sample variability and measurement uncertainty. An
independent validation dataset can be used to investigate calibration of
a supervised class model if real class labels exist. A fitted
unsupervised mixture does not have that calibration by default. If a
bootstrap analysis is performed using the current clustering stability
API, it summarizes hard labels and not a complete bootstrap distribution
of matched soft memberships. Do not present those hard-label
coassociation frequencies as intervals for mixture probabilities or
fuzzy degrees.

#### Independent numerical reference

| method | hard_k | normalized_entropy | mean_ambiguity | pc | mpc | bic_max | xie_beni | objective |
|----|----|----|----|----|----|----|----|----|
| GMM full k=3 | 3 | 0.2137 | 0.1121 | 0.8454 | 0.7681 | -500.6 | NA | NA |
| fuzzy m=1.5 | 3 | 0.2951 | 0.1203 | 0.8193 | 0.729 | NA | 0.4259 | 92 |
| fuzzy m=2 | 3 | 0.615 | 0.271 | 0.6121 | 0.4181 | NA | 0.3175 | 62.57 |
| fuzzy m=2.5 | 3 | 0.7897 | 0.3856 | 0.4883 | 0.2325 | NA | 0.2495 | 39.39 |
| fuzzy m=3 | 3 | 0.8716 | 0.4557 | 0.4285 | 0.1428 | NA | 0.1997 | 23.86 |

NA denotes an unavailable or undefined measure; it is not zero. Values
are rounded for display; the accompanying CSV preserves numerical
precision.

![Figure R08-29.4. Ambiguity and contamination.](figuresR08/v29_04.svg)

Figure R08-29.4. Ambiguity and contamination.

*Figure R08-29.4. A confidently assigned extreme may remain a diagnostic
concern. Independent Python reference on synthetic teaching data.*

### Solved exercises

**Exercise 1. Gaussian responsibility.** Two components have weights 0.7
and 0.3. Their fitted densities at one row are 0.02 and 0.05. Calculate
the responsibilities.

**Solution.** The weighted densities are 0.014 and 0.015, so their sum
is 0.029. Responsibilities are 0.014/0.029, about 0.483, and
0.015/0.029, about 0.517. The larger density of component two offsets
its smaller mixing weight. Maximum membership assigns the row to
component two, but the margin is only about 0.034. The row is close to
the classification boundary under this fitted model. These conditional
responsibilities are not confidence intervals for the mixing weights and
do not prove that the underlying biological type is known.

**Exercise 2. Fuzzy degrees.** A row is at distances 1 and 3 from two
fixed centers, with m=2. Compute its memberships and compare with m=3.

**Solution.** For m=2 the unnormalized weights are $`1^{-2}=1`$ and
$`3^{-2}=1/9`$, giving memberships 0.9 and 0.1. For m=3 the exponent
becomes -1, giving weights 1 and 1/3 and memberships 0.75 and 0.25.
Larger m flattens the degrees for fixed centers. In a refitted model the
centers may change too, so the observed sensitivity includes both
effects. There is no likelihood or Gaussian component covariance in this
calculation.

**Exercise 3. Entropy and margin.** Compare the membership rows
(0.6,0.4,0) and (0.6,0.2,0.2).

**Solution.** Both have ambiguity 0.4. The margins are 0.2 and 0.4. With
the convention $`0\log0=0`$, their entropies in natural units are about
0.673 and 0.950. Dividing by $`\log3`$ gives approximately 0.613 and
0.865. The second row has a more evenly distributed residual mass even
though the gap between its two largest values is larger. The indicators
answer distinct questions. A report should not assume that a larger
margin always implies smaller entropy when there are more than two
groups.

**Exercise 4. Model count and hard count.** For four rows let
memberships be (0.55,0.1,0.35), (0.6,0.1,0.3), (0.1,0.55,0.35) and
(0.1,0.6,0.3). Find soft mass and hard counts.

**Solution.** The component masses are 1.35, 1.35 and 1.30, summing to
four. The hard counts are 2, 2 and 0. All three columns have positive
mass, but the third never wins a maximum-membership decision. Model
count is three and observed hard count is two. A validation metric for
the maximum-membership partition therefore sees two hard groups. Do not
remove the third component solely on the basis of hard count without
examining model fit and the original scientific purpose.

**Exercise 5. BIC sign.** Two models on the same 100 rows have log
likelihoods -300 and -290, with 8 and 16 free parameters respectively.
Compute BIC under the maximizing convention.

**Solution.** For model one, BIC is $`-600-8\log100\approx-636.84`$. For
model two it is $`-580-16\log100\approx-653.68`$. The first is preferred
by the criterion despite the second having the higher likelihood. A
minimizing-sign implementation would return the negatives and still
prefer the first. The comparison presupposes identical observation sets
and response space. The asymptotic BIC interpretation can be complicated
for mixtures with boundary weights or singular covariance, so the
numerical selection is not a guarantee of recovering the true biological
groups.

### Review and communication

For mixture clustering, record the covariance family, component count,
engine version, initialization, BIC convention and fit warnings. For
fuzzy clustering, record the fuzzifier, starts, stopping tolerance,
objective and eligible runs. In either case, include the active
geometry, row IDs, the soft matrix, hard count and definition of the
ambiguity indicators. A publication figure should distinguish a
membership heatmap from a bootstrap consensus heatmap. The former has
observations by fitted components; the latter has pairs of observations
and a support denominator. Both can contain entries between zero and
one, which is why the caption is essential. If a subsequent study
interprets components as ecotypes or genetic groups, independent
agronomic, ecological or molecular evidence is necessary.

### Advanced laboratory: quantify what a soft assignment says and what it does not say

#### Conditional density versus relative membership

A model may describe two large clouds of observations with high fitted
responsibilities at their centers. An observation in a remote part of
the score space may also have a high responsibility, although its total
density is extremely small. To understand the distinction, consider two
univariate Gaussian components with equal weights, means zero and four,
and standard deviation one. At an observation with coordinate two, the
component densities coincide, so the responsibilities are both one half.
At coordinate four, the second density is much greater than the first.
At coordinate twelve, both densities are small, but the density of the
second component is still vastly larger than the first. The conditional
responsibility for the second component is near one in both cases, even
though coordinate twelve is unlike typical observations from either
component. A maximum-responsibility classifier has no reject option
unless one is separately introduced. Therefore a large fitted
responsibility does not guarantee adequate model fit or typicality.

\
`z`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``,``2``,``4``,``8``,``12``)`\
`logw`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`log`](https://rdrr.io/r/base/Log.html)`(``.5``)``+`[`dnorm`](https://rdrr.io/r/stats/Normal.html)`(``z``,``0``,``1``,log``=``TRUE``)``,`[`log`](https://rdrr.io/r/base/Log.html)`(``.5``)``+`[`dnorm`](https://rdrr.io/r/stats/Normal.html)`(``z``,``4``,``1``,log``=``TRUE``)``)`\
`mx`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``logw``,``1``,``max``)``; ``u`` ``<-`` `[`exp`](https://rdrr.io/r/base/Log.html)`(``logw``-``mx``)``; ``u`` ``<-`` ``u``/`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``u``)`\
`logdensity`` ``<-`` ``mx``+`[`log`](https://rdrr.io/r/base/Log.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(``logw``-``mx``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``z``,``u``,``logdensity``,ambiguity``=``1``-`[`apply`](https://rdrr.io/r/base/apply.html)`(``u``,``1``,``max``)``)``)`

The calculation uses a rowwise maximum to stabilize exponentiation.
Subtracting the same constant from all log weights within a row does not
change the normalized responsibilities. The log density retains the
absolute information through the added maximum. This numerical trick
illustrates why directly exponentiating very negative log densities can
underflow and yield a zero denominator. The R mixture engine already
handles likelihood calculations; the block above is a mathematical
teaching reference, not a new mixture fitting implementation in pcaLab.
When reporting unusual profiles in a real dataset, inspect diagnostic
distances, original measurements and fitted density with appropriate
model assumptions. A separate rule could flag low density for follow-up,
but it needs calibration and a rationale. It should not be confused with
the membership maximum.

A fuzzy classification has a related but different limitation. A row at
a great distance from all prototypes may have nearly equal distances and
diffuse memberships, or it may have a closer prototype and more
concentrated memberships. The membership depends on ratios of distances,
not an absolute measure of residual error. For a fixed set of centers,
multiplying all distances for one row by the same positive factor leaves
its fuzzy membership unchanged. This can be demonstrated without fitting
any model, and explains why a membership vector alone cannot recover the
row’s distance to the prototype set. To investigate anomalous profiles,
examine minimum distance, overall residuals and the original active
variables. Avoid relabeling noise solely from a fuzzy ambiguity
threshold: fuzzy c-means assigns every active row a membership
distribution, while DBSCAN has an explicit noise label under a density
criterion. A reject option for soft clustering is a separate decision
rule, not part of the default soft memberships.

#### Covariance constraints and identifiability in a reduced score space

A Gaussian component with a spherical covariance has equal variance in
every coordinate and no directional orientation. A diagonal covariance
allows different coordinate variances but fixes the eigenvectors along
the coordinate axes. A full covariance allows arbitrary covariance
directions. In the two-axis score space, an elongated cluster oriented
diagonally may be represented poorly by a diagonal covariance even if
the overall PCA scores are uncorrelated across the full sample. Global
uncorrelatedness does not imply within-component uncorrelatedness. This
follows from the decomposition of overall covariance into a
within-component contribution and a between-component contribution.
Cross-covariances within components can cancel each other or be offset
by between-component mean contrasts. Thus it is invalid to assume that
PCA makes every mixture component spherical or diagonal.

For an unrestricted covariance mixture with K components and q
coordinates, parameter counts before special constraints are K-1 mixing
proportions, Kq means and $`Kq(q+1)/2`$ covariance parameters. With K=3
and q=2 this is 2+6+9=17 parameters. With q=8 it becomes 2+24+108=134.
An analysis of a small number of treatment means can have far fewer
independent objects than free parameters in a flexible model. Even a
finite numerical solution might be scientifically weak. The BIC penalty
discourages complexity but does not solve all issues of identifiability,
degeneracy or model misspecification. Consider constrained families,
smaller justified dimensions, an alternative descriptive method, or
refraining from fitting a mixture when the sample is too small.

\
`d`` ``<-`` ``read_r08``(``"G09"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` ``{`\
` ``cand`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``spherical``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"mclust"``,k``=``3``,modelNames``=``"EII"``)``,`\
`              common``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"mclust"``,k``=``3``,modelNames``=``"EEE"``)``,`\
`              flexible``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"mclust"``,k``=``3``,modelNames``=``"VVV"``)``,`\
`              two``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"mclust"``,k``=``2``,modelNames``=`[`c`](https://rdrr.io/r/base/c.html)`(``"EII"``,``"EEE"``,``"VVV"``)``)``)`\
` ``a`` ``<-`` `[`pca_cluster_grid`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)`(``f``,``cand``,seed``=``19``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``evaluation``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``warnings``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``a``$``errors``)`\
`}`

This comparison holds the observations and retained score geometry
fixed. A BIC comparison is meaningful only when the likelihoods refer to
the same observations and measurement coordinates, with consistent
conventions. The same model name may have a different number of free
parameters in different score dimensions, so the BIC values cannot be
used to compare a two-coordinate density with a four-coordinate density
as though they were densities of the same random vector. To study
dimension choice, use separate dimension criteria or a common predictive
target in the original measurement space. Also keep track of whether a
candidate’s number of fitted components equals the number of distinct
maximum-membership groups. A flexible covariance mixture may use several
components to approximate one nonsymmetric density, even if those
components are not biologically separate groups. Density estimation and
classification are distinct modeling objectives. An ICL-style criterion
can penalize overlap in a way that BIC alone does not, but it too is
model-dependent and requires clear reporting.

#### Check the hardening step and label ambiguity

A membership matrix is ordered by observation and component labels.
Comparing the same matrix after permuting its columns changes no fuzzy
objective or mixture density if the corresponding centers or component
parameters are permuted as well. However, comparing entries column by
column without matching labels would give a false impression of changed
memberships. Hard label agreement can be assessed through pairwise
partition measures that are invariant to a permutation. Soft comparisons
need a component matching or a permutation-invariant summary. If the
number of components differs, there may be no one-to-one correspondence.
An analyst should not force a one-to-one label mapping between a
two-component fit and a three-component fit without explaining whether a
component split or merged. A meaningful comparison can summarize
row-level ambiguity, compare fitted densities where appropriate, or
inspect a cross-tabulation of hard labels.

The following small example uses constructed memberships rather than a
fitted model. It verifies that maximum, entropy and soft mass totals are
invariant to permutation of the columns, whereas raw hard label codes
change. When there is a tie in the maximum, the first-column tie
convention can lead to different hard assignments after a column
permutation. This does not imply different soft memberships; it reveals
an ambiguity in the hardening rule. Report ties instead of treating the
arbitrary first maximum as certainty.

\
`u`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`c`](https://rdrr.io/r/base/c.html)`(``.55``,``.35``,``.10``)``,B``=`[`c`](https://rdrr.io/r/base/c.html)`(``.20``,``.40``,``.40``)``,C``=`[`c`](https://rdrr.io/r/base/c.html)`(``.05``,``.15``,``.80``)``,D``=`[`c`](https://rdrr.io/r/base/c.html)`(``.4``,``.3``,``.3``)``)`\
`v`` ``<-`` ``u``[``,`[`c`](https://rdrr.io/r/base/c.html)`(``3``,``1``,``2``)``]`\
`ent`` ``<-`` ``function``(``a``)``-`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(`[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(``a``>``0``,``a``*`[`log`](https://rdrr.io/r/base/Log.html)`(`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``a``,``.Machine``$``double.xmin``)``)``,``0``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``ent``(``u``)``,``ent``(``v``)``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``hard1``=`[`max.col`](https://rdrr.io/r/base/maxCol.html)`(``u``,ties.method``=``"first"``)``,hard2``=`[`max.col`](https://rdrr.io/r/base/maxCol.html)`(``v``,ties.method``=``"first"``)``,max1``=`[`apply`](https://rdrr.io/r/base/apply.html)`(``u``,``1``,``max``)``,max2``=`[`apply`](https://rdrr.io/r/base/apply.html)`(``v``,``1``,``max``)``)``)`

For a genuine fitted mixture, label switching is a property of the
likelihood symmetry. It is not resolved by giving component one a fixed
color in the first figure. A report that tracks a particular component
across bootstrap samples needs an explicit matching rule that accounts
for changes in centers, covariance, weights and possible component
disappearance. The package’s hard partition consensus avoids this
problem by comparing equality of positive labels within each attempt. It
does not supply matched mixture parameter confidence intervals. If the
aim is inference about mixture parameters rather than descriptive
grouping, use a dedicated and validated inferential method. State
whether component labels correspond to external classes or are merely
arbitrary fitted component identities.

#### Derive a reproducible fuzzy objective audit

Given a returned membership matrix and centers, recompute the loss in
the same coordinate matrix used for fitting. This is stronger than
checking only that the engine returns a scalar objective. In the current
wrapper the Euclidean objective is recomputed for each eligible start
before selecting the best. The `e1071` engine may store a normalized
objective or other diagnostics under its own convention; consult the
engine’s documentation before comparing fields. A user should compare
the explicit sum of powered memberships times squared distances. The
following recipe uses the actual returned engine centers and the stored
membership matrix. It calculates partition coefficient, normalized
entropy and the modified coefficient separately from the wrapper, making
the formula visible.

\
`d`` ``<-`` ``read_r08``(``"G09"``)``; ``f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``response_r08``(``d``)``,scale``=``TRUE``,ncomp``=``2``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``,quietly``=``TRUE``)``)`` ``{`\
` ``a`` ``<-`` `[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)`(``f``,k``=``3``,m``=``2``,nstart``=``12``,seed``=``42``,iter.max``=``500``)`\
` ``u`` ``<-`` ``a``$``membership_matrix``; ``C`` ``<-`` ``a``$``engine``$``centers``; ``z`` ``<-`` ``a``$``scores`\
` ``d2`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``C``)``)``,``function``(``j``)`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(`[`sweep`](https://rdrr.io/r/base/sweep.html)`(``z``,``2``,``C``[``j``,``]``,``"-"``)``^``2``)``,`[`numeric`](https://rdrr.io/r/base/numeric.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``z``)``)``)`\
` ``J`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``u``^``2``*``d2``)``; ``PC`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``u``^``2``)``/`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``u``)`\
` ``XB`` ``<-`` ``J``/``(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``u``)``*`[`min`](https://rdrr.io/r/base/Extremes.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``C``)``)``^``2``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``J``=``J``,PC``=``PC``,MPC``=``(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``u``)``*``PC``-``1``)``/``(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``u``)``-``1``)``,XB``=``XB``)``)`\
` `[`print`](https://rdrr.io/r/base/print.html)`(`[`pca_cluster_validate`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)`(``a``)``$``metrics``)`\
`}`

If centers coincide, the Xie-Beni denominator becomes zero. In a
production validation script, treat that value as undefined rather than
allowing an infinite score to determine the candidate ranking. If all
eligible starts fail or reach the iteration cap, the package rejects the
fit. The failure is informative about the data, candidate settings or
numerical behavior. Do not increase the iteration limit indefinitely
without examining the convergence traces and geometry. A lower objective
at fixed m and k indicates a better solution under that objective, not
necessarily a better biological grouping. It is possible for the lowest
loss to produce an implausibly small cluster associated with an
anomalous measurement. Examine group profiles, ambiguity and stability
before interpreting the result.

#### Sensitivity to feature scales and treatment aggregation

In a nutritional study, concentrations of macronutrients and
micronutrients have different units and typical variability. A fuzzy
model in raw concentration space can be dominated by a few large
numerical variables, while a correlation PCA followed by fuzzy
clustering gives a different weighting. Both can be legitimate if their
target is stated. A correlation-based analysis of nutrient
concentrations does not automatically account for compositional
constraints or the biological balance of nutrients. If the variables are
proportions in a closed composition, a justified logratio geometry may
be needed before clustering; zeros require special treatment. The
classical PCA geometry used in these examples does not by itself solve
compositional interpretation. Do not report a fuzzy cluster of leaf
profiles as a diagnosis of nutrient deficiency unless it is validated
against a relevant diagnostic criterion and independent agronomic
information.

For treatment profiles, a balanced design may permit arithmetic means as
a descriptive summary, while an unbalanced design can require marginal
means from a model. The uncertainty of each estimated profile is
generally not identical, especially when replications are missing or
variances differ. The mixture likelihood or fuzzy objective in the
current soft wrappers assigns equal weight to active rows. It does not
automatically incorporate the covariance of estimated means. A fuzzy
membership for a treatment therefore describes its fitted profile in the
chosen score geometry, not a weighted inferential classification
accounting for heterogeneous precision. Resampling the design and
examining hard-label stability can provide additional descriptive
evidence, but it is not a full soft uncertainty analysis. A future
weighted or hierarchical mixture formulation would require separate
mathematical specification and validation.

When presenting a combined figure of treatment means and replications,
show memberships only for the active fitted rows. A supplementary
replicate does not acquire the treatment’s membership vector by
projection alone. One could evaluate fitted Gaussian responsibilities
for new coordinates using the fitted density model, or compute fuzzy
memberships from fixed centers, but those are explicit prediction rules
that require consistent preprocessing, the correct projection and
validation on new data. The current wrapper contract does not
automatically classify supplementary rows. In a plot, distinguish a
treatment mean symbol from a replicate symbol and state whether the
color denotes an inherited treatment label or a fitted row-level
classification. This avoids the appearance of additional independent
evidence when several replicates share a treatment-level membership
value.

#### Interpret a membership map with a defensible decision rule

A decision to assign a profile to a group may require a minimum maximum
membership and a minimum gap from the second-largest entry. Such a rule
is a practical classification policy, not a statistical confidence
threshold. A higher threshold will leave more profiles unassigned even
in a correctly fitted model. If the target is a follow-up trial,
ambiguous profiles may be particularly informative and should not always
be rejected. An analyst can report high and low ambiguity groups and
compare their measured characteristics without treating the threshold as
a significance test. Predeclare the threshold, then assess sensitivity
to reasonable changes. For mixtures, calibration against independent
class labels would be needed to interpret a threshold in terms of error
rates. For fuzzy memberships, the fuzzifier itself affects the degree
scale, so a threshold selected at m=2 cannot be transferred
automatically to m=3.

Use an identity-keyed export containing every fitted row, its full
membership vector, hard label, maximum, entropy and margin, together
with the original profile metadata. Include the fitted component or
center parameters and the coordinate transformation separately. If rows
are sorted by maximum membership in a figure, retain a separate
original-order table. A label permutation changes the column names, not
the underlying geometry; use a consistent legend for matched components
only after verifying that matching. If two methods have different
numbers of groups, avoid imposing identical colors for groups that are
not comparable. An explicit description of the model, fit diagnostics
and decision rule is more useful than a color gradient labeled
“probability of belonging” without qualification.

### Numerical interpretation workshop: soft membership diagnostics

The numerical reference table shows that the G09 mixture and the fuzzy
solution at m=1.5 have similar average ambiguity, around 0.086, although
their normalized entropy and partition coefficients differ. This is an
instructive counterexample to treating one ambiguity indicator as a
complete description of the memberships. The maximum entry discards the
allocation of the remaining mass. Two membership matrices can therefore
have the same average maximum and different distributions of margins or
entropy. Moreover, the mixture and fuzzy degrees derive from different
objectives. The near equality of one summary neither certifies identical
hard partitions nor establishes equality of model-based confidence. Join
the outputs by observation identity and inspect the actual membership
rows if a comparison is needed.

Across the G09 fuzzy candidates, the partition coefficient falls from
about 0.862 at m=1.5 to about 0.460 at m=3. Since there are three
components, the lower theoretical bound is one third. The observed
movement toward that bound describes a flattening of membership in this
fitted reference family. At the same time the fuzzy objective decreases,
partly because the same degrees raised to a larger power contribute less
to the objective. It would be misleading to use that decline as evidence
that m=3 is the optimal model. The objective is defined differently at
each m. A sensitivity report instead shows the original intended
fuzzifier, plausible alternatives and how the interpretation of boundary
profiles changes. A group with a lower maximum at m=3 may be the same
hard group as at m=1.5, so hard assignment stability and softness should
be reported separately.

For G11, the fuzzy entropy is relatively high at the tested fuzzifier
values. The fixture has no known discrete labels, so it is impossible to
conclude from this observation that a soft method recovered the true
number of groups. The result may be compatible with a continuous score
distribution rather than distinct clusters. The Gaussian mixture can
return several components even in such a case, because multiple Gaussian
components can approximate a distribution that is not itself a set of
discrete biological classes. A researcher should consider whether a
continuous gradient interpretation is more appropriate. If the aim is
density estimation, several components can still be useful; if the aim
is discrete classification, overlap and the scientific meaning of groups
deserve separate consideration.

In G10 the mixture has lower average normalized entropy than the fuzzy
solution at m=2. The injected extreme does not automatically receive
high ambiguity. A fitted model can assign a relatively confident
component label to an unusual observation because the relative
responsibility or distance ratio favors one component. Inspect the
absolute density or distance to prototypes before interpreting a high
maximum as typicality. The numerical reference uses regularized full
covariances in a Python engine, while the R engine uses its own
covariance parameterization and optimization. Exact agreement of fitted
BIC values is not guaranteed. These independent results provide a
mathematical and pedagogical reference for reading the indicators, while
a runtime comparison must evaluate the actual R wrapper and its
delegated engine on identical coordinates and settings.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see `v11-clustering` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Bezdek, J. C., Ehrlich, R., & Full, W. (1984). FCM: The fuzzy c-means
clustering algorithm. *Computers & Geosciences*, 10, 191–203.
[DOI](https://doi.org/10.1016/0098-3004(84)90020-7).

Scrucca, L., Fop, M., Murphy, T. B., & Raftery, A. E. (2016). mclust 5:
clustering, classification and density estimation using Gaussian finite
mixture models. *The R Journal*, 8, 289–317.
[DOI](https://doi.org/10.32614/RJ-2016-021).
