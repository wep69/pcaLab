---
title: "pcaLab | 200 worked exercises"
subtitle: "Scientific companion to the 40 tutorials | 09E.7 | 0.8.0.9026"
lang: en
---

# How to use this workbook

This English-language companion reproduces the five numbered exercises and their solutions from each of the forty current Rmd tutorials. It does not replace the surrounding derivations, data and code. Start with the question, attempt a solution, then compare the reasoning. Exercises that refer to a teaching case, dataset or earlier chapter section require the original context. The source filename and line numbers in the accompanying CSV identify the exact location; the complete source snapshot and offline documentation portal supply the context. The labels Foundation, Intermediate and Advanced are editorial study recommendations, not validated measures of difficulty. Chapter-level API suggestions are not necessarily required by every exercise. The R examples have not been run in this edition. Numerical spot checks are independent, not certification of the R engine.

# Thematic reading routes

- **Integrated workflow:** chapters [v00](#v00).
- **Foundations, methods and teaching:** chapters [v01](#v01), [v02](#v02), [v03](#v03), [v04](#v04), [v05](#v05), [v06](#v06), [v07](#v07), [v08](#v08), [v09](#v09), [v10](#v10), [v11](#v11).
- **Data and experimental designs:** chapters [v12](#v12), [v13](#v13), [v14](#v14), [v15](#v15), [v16](#v16), [v17](#v17).
- **Dimensionality, inference and variables:** chapters [v18](#v18), [v19](#v19), [v20](#v20), [v21](#v21), [v22](#v22).
- **Bootstrap and uncertainty:** chapters [v23](#v23), [v24](#v24), [v25](#v25), [v26](#v26).
- **Clustering and validation:** chapters [v27](#v27), [v28](#v28), [v29](#v29), [v30](#v30), [v31](#v31).
- **Scientific graphics and applications:** chapters [v32](#v32), [v33](#v33), [v34](#v34), [v35](#v35), [v36](#v36), [v37](#v37), [v38](#v38), [v39](#v39).

# V00 | Principal Component Analysis: From Mathematical Foundations to Advanced Agricultural and Experimental Applications with pcaLab {#v00}

**Theme:** Integrated workflow.

**API context:** consult the source chapter and the package reference manual.

## V00-01 | Intermediate {#v00-01}

**Question.** **Projection and reconstruction.** Use the four centered observations of Part II. Calculate the two eigenvalues and the proportion of variance explained by the largest eigenvalue. Find the projection of the first row onto the first direction and its squared residual length.

**Solution.** The matrix has diagonal $10/3$ and off-diagonal $8/3$, so the eigenvalues are $(10+8)/3=6$ and $(10-8)/3=2/3$. The leading share is $6/(20/3)=0.90$. The first row has score $-3/\sqrt{2}$ on the positive diagonal direction. Its reconstructed row is $(-1.5,-1.5)$. The residual is $(-0.5,0.5)$ and its squared norm is 0.50. All other residuals have the same squared norm in this small example, giving total squared reconstruction error two.

*Source context may be needed; consult the original chapter.*

## V00-02 | Intermediate {#v00-02}

**Question.** **Experimental estimands.** In a balanced design with three treatments and five replications per treatment, a researcher has seven active variables. Determine the maximum centered rank of the means PCA and of the individual PCA. Explain why a larger cumulative variance percentage from the means PCA cannot establish superiority.

**Solution.** The active means matrix has three rows, so its centered rank is at most two. The individual matrix has fifteen rows and seven columns, so its centered rank is at most seven. Both bounds require sufficient linear independence to be attained. The percentage uses a different total variation at each level; the mean geometry omits within-treatment scatter and can also use different scale factors. Therefore a larger share does not compare predictive accuracy or retention of original plot-level variation.

## V00-03 | Intermediate {#v00-03}

**Question.** **Screening and representation.** In a correlation PCA, an isolated positive component has eigenvalue 1.44 and a variable coefficient of 0.50. Calculate the correlation loading, the contribution percentage and its screening decision at cutoffs 0.50, 0.60 and 0.70. Explain the role of equality.

**Solution.** The correlation loading equals $\sqrt{1.44}(0.50)=0.60$. The percentage contribution is $100(0.50)^2=25$. At cutoff 0.50 the threshold is $0.50/1.20\approx0.4167$, so the coefficient passes. At cutoff 0.60 the threshold equals 0.50 and the strict comparison fails in exact arithmetic; it also fails at 0.70. A near-boundary numerical flag may be appropriate, but rounding should not change the theoretical rule. This example assumes the coefficient is part of a valid normalized correlation-PCA eigenvector.

## V00-04 | Advanced {#v00-04}

**Question.** **Bootstrap denominators.** A bootstrap has 500 attempts, 450 valid fits, 375 eligible matches for an axis and 300 eligible selections for one variable. Calculate the conditional selection frequency and the eligible fraction. For a separate study with 100 independent datasets, intervals are emitted for 90 datasets and 84 cover the truth. Calculate conditional coverage and joint emission-and-coverage.

**Solution.** The frequency conditional on eligibility is $300/375=0.80$. The eligible fraction over attempts is $375/500=0.75$; the fraction over valid fits is $375/450\approx0.8333$ and answers a different question. For the interval study, conditional coverage is $84/90\approx0.9333$ while joint emission and coverage is $84/100=0.84$. The emission rate is 0.90, and the product of the emission rate and conditional coverage equals the joint proportion. None of these calculations demonstrates calibrated coverage for other scenarios.

## V00-05 | Advanced {#v00-05}

**Question.** **Coassociation and geometric invariance.** Two observations share a cluster on three of four jointly grouped attempts, are jointly present but one is noise in two further attempts, and are not jointly present in the remaining four attempts. Determine the conditional coassociation and the support. Explain why changing the sign of PC1 cannot change their Euclidean distance and why omitting PC3 can change it.

**Solution.** The coassociation is $3/4=0.75$ with jointly grouped support four. Six attempts have both observations present, but the two with noise are not eligible for the specified comparison. Four attempts lack joint presence. Reversing a component changes the sign of both scores, leaving their squared difference unchanged. Removing PC3 removes its nonnegative squared-difference term from the Euclidean distance. Consequently a truncated-space cluster fit need not agree with a full-space one.


# V01 | PCA Foundations: Rotation, Eigenvalues, Eigenvectors, SVD, and Reconstruction {#v01}

**Theme:** Foundations, methods and teaching.

**Primary API topics:** `pca_reconstruct`, `pca_teach_rotation`, `pca_teach_variance`, `pca_teach_eigen`, `pca_teach_svd`, `pca_teach_reconstruction`.

## V01-01 | Foundation {#v01-01}

**Question.** A rotation in two dimensions changes both coordinates. Does it change Euclidean distance between two observations? Explain why dropping one coordinate is different.

**Solution.** For a difference vector $a$, the transformed norm squared is $a^\top RR^\top a=a^\top a$. Dropping one coordinate removes a nonnegative squared component of the distance. The lost part is exactly the squared distance along the discarded direction. A complete orthogonal basis preserves distances, while a projection generally contracts them.

## V01-02 | Foundation {#v01-02}

**Question.** If the eigenvalues of a two-variable covariance matrix are equal, what can be concluded about the first eigenvector?

**Solution.** The matrix is a positive scalar times the identity if both eigenvalues are positive and equal. Every unit vector has the same Rayleigh quotient. No first line is identifiable from that covariance matrix. Software returns one valid orthonormal basis, not a unique scientific axis.

## V01-03 | Foundation {#v01-03}

**Question.** A fit gives a negative loading of nitrogen on PC1. Does this show that nitrogen reduces crop growth?

**Solution.** No. The sign is relative to an arbitrarily oriented axis and to other variables, and ordinary PCA does not identify effects on growth. The corresponding score contrast and correlations may be described, but treatment effects or causal responses require a separate scientific model and appropriate design.

## V01-04 | Advanced {#v01-04}

**Question.** Calculate the characteristic roots of the four-row teaching covariance matrix and the rank-one residual loss.

**Solution.** The trace is 8 and the determinant is $40/9$. The quadratic formula gives $4\pm\sqrt{104}/3$. The residual loss is three times the smaller root, approximately 1.801961. The R code in Case A verifies this using both eigenvalues and singular values.

*Source context may be needed; consult the original chapter.*

## V01-05 | Advanced {#v01-05}

**Question.** For G12, explain the centered rank ceiling and verify it numerically. What happens if the sample covariance is regularized towards a full-rank identity target?

**Solution.** The 32 centered rows sum to zero, so at most 31 are independent. The singular-value check in Case C confirms 31 numerically positive values under the given relative tolerance. Regularization may yield a positive-definite covariance estimate with 80 positive eigenvalues, but the observed centered score matrix still has rank at most 31. Distinguish covariance estimation from observed-score rank.

*Source context may be needed; consult the original chapter.*


# V02 | Classical PCA in Practice: Preprocessing, Scores, Loadings, Biplots, Prediction, and Supplementary Information {#v02}

**Theme:** Foundations, methods and teaching.

**Primary API topics:** `pca_fit`, `pca_teach_scores`, `pca_teach_loadings`, `pca_teach_scaling`, `pca_teach_biplot`.

## V02-01 | Foundation {#v02-01}

**Question.** Would changing leaf N from g/kg to mg/kg alter an ordinary covariance PCA? Would it alter a correlation PCA?

**Solution.** A positive conversion multiplies the variance by the square of the factor and covariances with other columns by that factor. Covariance PCA can change substantially. Standardization divides by the consistently transformed standard deviation, so the correlation geometry is invariant up to numerical rounding.

## V02-02 | Foundation {#v02-02}

**Question.** A nutrient has a large coefficient on PC3 but a small squared correlation with PC3. Can both statements be true?

**Solution.** Yes. In correlation PCA, $r^2=\lambda_3v^2$. If $\lambda_3$ is small, the correlation is small even when the coefficient is large. Contribution, defined by the squared unit coefficient, is not the fraction of that variable's variance represented by the axis.

## V02-03 | Foundation {#v02-03}

**Question.** A point in a score plot lies near a nitrogen arrow tip. Does this directly identify its nitrogen concentration?

**Solution.** Only the appropriate row-variable inner product in a specified biplot factorization approximates the processed measurement. Visual proximity to an arrow tip has no general interpretation. A correlation arrow is not in score units. Inspect the actual reconstructed or observed nutrient concentration.

## V02-04 | Advanced {#v02-04}

**Question.** For G07, calculate the proportion of standardized variance explained by PC1 and PC2 and verify the total variance.

**Solution.** The sum of the first two eigenvalues is about 4.368232; dividing by five yields approximately 0.873646. The complete eigenvalue sum is five. A rank-two fit should not renormalize the retained eigenvalues to sum to one. Case B provides the R recipe and the independent numerical ledger.

*Source context may be needed; consult the original chapter.*

## V02-05 | Advanced {#v02-05}

**Question.** For an equal-weight centered matrix with 30 rows, derive the relation of weighted and unweighted eigenvalues.

**Solution.** The normalized weights are $1/30$. Thus $S_w=Z^\top Z/30=(29/30)S$. Eigenvectors coincide except for signs or tied-axis rotations; the eigenvalues are multiplied by $29/30$. Reproduce this on G02 with `rep(1,30)` and compare the unit-variable-weight fit to ordinary sample covariance PCA. This comparison does not imply that the full general weighted engine has the same variance-partition contract as classical PCA.

*Source context may be needed; consult the original chapter.*


# V03 | How Many Components? Dimensionality, Permutation Inference, Bootstrap, and Stability {#v03}

**Theme:** Foundations, methods and teaching.

**Primary API topics:** `pca_teach_ncomp`.

## V03-01 | Intermediate {#v03-01}

**Question.** Why can the Kaiser and cumulative criteria disagree for G01?

**Solution.** The Kaiser rule compares each eigenvalue with the mean unit variance of one, whereas cumulative retention compares a sum with a user-chosen fraction of total variance. PC1 exceeds one and captures about 78.12%; a target of 90% requires a second axis even though its eigenvalue is below one. Neither rule alone estimates an objectively true biological dimension.

*Source context may be needed; consult the original chapter.*

## V03-02 | Intermediate {#v03-02}

**Question.** A blocked experiment has six observations per treatment. Is independent column permutation of all plots automatically valid for a treatment-effect test?

**Solution.** No. Independent permutations disrupt the pairing of measured variables and may ignore block dependence. A treatment-effect statistic must have a null randomization appropriate to the design. A generic covariance-structure permutation answers a different question even when exchangeability is plausible.

## V03-03 | Intermediate {#v03-03}

**Question.** Why can an axis angle be large while a plane angle remains small?

**Solution.** The first two vectors may rotate within an approximately fixed two-dimensional subspace when their eigenvalues are close. Individual directions are then hard to identify, but the plane may be stable relative to the other directions. Compare projectors or principal angles before interpreting named axes separately.

## V03-04 | Intermediate {#v03-04}

**Question.** With 199 permutation attempts, four simulated statistics are at least as extreme as the observed one. Calculate the corrected p-value and the smallest possible corrected value.

**Solution.** The p-value is $(4+1)/(199+1)=0.025$. The smallest possible value is $1/200=0.005$. These are Monte Carlo values conditional on the null generation and statistic, not exact probabilities of the scientific hypothesis.

## V03-05 | Intermediate {#v03-05}

**Question.** In 120 independent simulations an interval is emitted 114 times and covers 113 times. Calculate reporting rate, conditional coverage and joint emission and coverage.

**Solution.** The reporting rate is $114/120=95\%$, the conditional coverage is $113/114\approx99.12\%$, and joint emission and coverage is $113/120\approx94.17\%$. Reporting the conditional value alone hides the six samples without an interval. This is the situation in the near-tie contribution pilot above.


# V04 | Difficult Observations: Diagnostics, ROBPCA, Cellwise PCA, Sparse PCA, and RPCA {#v04}

**Theme:** Foundations, methods and teaching.

**Primary API topics:** `pca_diagnose`.

## V04-01 | Intermediate {#v04-01}

**Question.** A plot lies far along PC1 but close to the rank-two plane. Which distance is likely large, and what should be done?

**Solution.** The score distance may be large relative to retained-axis variance while orthogonal distance is small. The plot follows the fitted pattern but lies at an extreme location. Verify its measurements and biological context; do not remove it automatically.

## V04-02 | Intermediate {#v04-02}

**Question.** Explain why a 2% independent cell-contamination rate in a matrix of 80 variables cannot simply be treated as 2% contaminated rows.

**Solution.** Under independent cells the chance a row contains at least one affected measurement is $1-.98^{80}\approx0.8014$. A sparse cellwise error pattern can affect most rows. A rowwise contamination model may therefore target a different problem.

## V04-03 | Intermediate {#v04-03}

**Question.** A sparse PCA coefficient is zero for leaf phosphorus. Does it show that phosphorus is unimportant for productivity?

**Solution.** No. Zero is a result of the penalized objective, tuning, correlation structure and sample. The active PCA is unsupervised. A scientific statement about productivity requires evidence relevant to that outcome and appropriate validation.

## V04-04 | Advanced {#v04-04}

**Question.** In a classical rank-two fit with eigenvalues 4 and 1, a row has scores 6 and 2. Compute its score distance.

**Solution.** The squared distance is $6^2/4+2^2/1=9+4=13$. The score distance is $\sqrt{13}\approx3.606$. Orthogonal distance cannot be calculated from the retained scores alone; the original row and reconstruction are needed.

## V04-05 | Advanced {#v04-05}

**Question.** Compare the leading planes before and after the G10 injection, ignoring axis signs.

**Solution.** Compute the two singular values of the cross-product of orthonormal loading bases. Their inverse cosines give principal angles. The independently calculated largest angle is approximately 39.45 degrees. The R recipe in Case A evaluates the same deterministic geometry. Do not replace the result with the angle from a fit using a different scale.

*Source context may be needed; consult the original chapter.*


# V05 | Incomplete and High-Dimensional Data: NIPALS, EM, PPCA, Bayesian, Shrinkage, and Randomized PCA {#v05}

**Theme:** Foundations, methods and teaching.

**API context:** consult the source chapter and the package reference manual.

## V05-01 | Intermediate {#v05-01}

**Question.** Why can an entire missing trait not be reconstructed reliably from observed-cell loss alone?

**Solution.** Its coefficients do not contribute to the observed-cell objective because all corresponding indicators are zero. There is no direct information about that trait's scale, mean or relationship with scores. External information or assumptions would be necessary. The inability to identify a column is not corrected merely by increasing the iteration limit.

## V05-02 | Intermediate {#v05-02}

**Question.** Explain why a completed matrix from iterative SVD does not automatically propagate uncertainty due to missing measurements.

**Solution.** The algorithm inserts point predictions and then treats the completed values as input for subsequent matrix computations. It does not necessarily draw from a predictive distribution or integrate over missing values. Point reconstruction can shrink variability. A separate probabilistic model or appropriately designed uncertainty analysis is needed.

## V05-03 | Intermediate {#v05-03}

**Question.** Does a positive-definite regularized covariance matrix imply that 32 centered observations yield 80 independent score directions?

**Solution.** No. Positive definiteness concerns the covariance estimate in the variable space. The centered observed matrix has rank at most 31, and multiplication by any loading matrix cannot increase that rank. Regularization changes estimation, not the number of independent observations.

## V05-04 | Advanced {#v05-04}

**Question.** Compute the posterior mean and variance for the explicit one-factor model when only coordinates one and three of the observation are available.

**Solution.** The observed loading vector is $(2,0)^\top$, the residual variance is one, and $A_o=4+1=5$. With observed values $(3,1)^\top$, the posterior mean is $6/5=1.2$ and variance $1/5=0.2$. The full-data posterior variance is $1/6$, so the missing second coordinate reduces information. The example is analytic and does not describe the package's completion-first posterior uncertainty.

## V05-05 | Advanced {#v05-05}

**Question.** For G12's sample correlation geometry, calculate the eigenvalue assigned to a null direction under 20% shrinkage toward the identity. Explain what a randomized rank-three loss ratio of 1.05 would mean.

**Solution.** The target eigenvalue is one, so the transformed zero eigenvalue is $0.8\cdot0+0.2\cdot1=0.2$. The rank-three ratio 1.05 would indicate a 5% larger squared projection loss than the optimal rank-three SVD for the same processed matrix. It would not indicate a 5% error in population eigenvectors or prediction of unseen outcomes. This ratio is a hypothetical interpretation, not an observed result claimed for the R engine.

*Source context may be needed; consult the original chapter.*


# V06 | Beyond Ordinary Euclidean PCA: Kernel, Nonlinear, Logistic, GLM, Compositional, Functional, Dynamic, and Multilevel PCA {#v06}

**Theme:** Foundations, methods and teaching.

**API context:** consult the source chapter and the package reference manual.

## V06-01 | Intermediate {#v06-01}

**Question.** Why can the linear kernel reproduce ordinary PCA score geometry while the RBF kernel cannot generally be interpreted by original-variable arrows?

**Solution.** With a linear kernel and centered data, the Gram matrix is $ZZ^\top$. The nonzero singular directions correspond to the same scores as a decomposition of $Z^\top Z$. For an RBF kernel, feature coordinates are implicit and nonlinear; the dual eigenvectors index training observations rather than original variables. The dual coefficients cannot be relabeled as original-variable loadings.

## V06-02 | Intermediate {#v06-02}

**Question.** A disease dataset has fitted probabilities 0.9 for every observed positive case and 0.1 for every observed negative case. Can a good training deviance alone establish calibrated risk?

**Solution.** No. Calibration concerns the relationship between assigned probabilities and observed frequencies in suitable evaluation data. Training probabilities may be overly extreme because the latent dimensions were selected to fit the same sample. Preserve a separate validation set at the independent-unit level.

## V06-03 | Intermediate {#v06-03}

**Question.** A tissue vector is $(2,3,5)$ and another is $(20,30,50)$. What is their clr distance?

**Solution.** Zero. Both have identical ratios; multiplying all parts by ten adds the same logarithmic constant, which disappears after subtracting the log geometric mean. A concentration analysis could still find a large absolute difference, so closure must follow the scientific question.

## V06-04 | Advanced {#v06-04}

**Question.** Verify that the within and between cross-product matrices in G06 sum to the total cross-product, not only that the traces agree.

**Solution.** Run the repeated example and evaluate `max(abs(crossprod(z)-crossprod(w)-crossprod(b)))`. The cross-terms vanish by the group-centering identity. If the result is not close to zero, inspect the matching of plot IDs and the scaling used in each matrix.

*Source context may be needed; consult the original chapter.*

## V06-05 | Advanced {#v06-05}

**Question.** Refit the irregular-grid example with the first two grid points reversed, keeping the curve columns in the same order. Should the engine accept this grid?

**Solution.** No. A strictly increasing grid is required. Confirm with `try(pca_fit(F,method="functional",grid=grid[c(2,1,3,4,5)],ncomp=2))`. Reordering a valid grid requires reordering the measurement columns consistently. The exercise illustrates a data-contract failure, not a reason to discard a curve.

*Source context may be needed; consult the original chapter.*


# V07 | Structured PCA: ASCA, Multiblock Integration, and Incremental Workflows {#v07}

**Theme:** Foundations, methods and teaching.

**Primary API topics:** `pca_multiblock`, `pca_incremental_init`, `pca_incremental_update`, `pca_incremental_finalize`.

## V07-01 | Intermediate {#v07-01}

**Question.** In a balanced two-level water factor, the fitted main effect explains 8% of total response scatter and PC1 explains 100% of the water-effect scatter. Is the main effect necessarily dominant?

**Solution.** No. The main-effect matrix has rank at most one because there is only one contrast between two water levels. Its internal variance fraction is therefore naturally 100% if nonzero. The amount relative to the total is 8%, with inferential interpretation requiring the appropriate design-based evidence.

## V07-02 | Intermediate {#v07-02}

**Question.** Two response blocks contain three and six unit-variance columns. Before block normalization, which contributes more total scatter?

**Solution.** The six-column block contributes twice as much because the total squared norm is $(n-1)p_b$. Frobenius normalization gives each nonconstant block unit total scatter, but the mass of a particular consensus loading depends on the combined covariance structure.

## V07-03 | Intermediate {#v07-03}

**Question.** Why does dropping the between-batch correction in incremental covariance fail for a seasonal sensor stream?

**Solution.** The omitted term is proportional to the outer product of the mean shift between batches. If the crop grows over time, batches may have markedly different means. The within-batch scatter alone misses that systematic variation, even when each batch covariance is calculated accurately.

## V07-04 | Advanced {#v07-04}

**Question.** Reverse the rows of only the Ca/Mg measurement block while leaving their names in the reversed order. How should the pipeline react?

**Solution.** `identical(rownames(blocks$NPK),rownames(blocks$CaMg)[nrow(x):1])` is false for the unique registry IDs. Reject the concatenation or reorder by an exact verified ID match. Equal row counts are insufficient evidence of agreement.

## V07-05 | Advanced {#v07-05}

**Question.** Repeat the stream example with reversed batch order. Compare the covariance and the eigenvalues, without requiring identical signed loading vectors.

**Solution.** Initialize a fresh state, loop over the reversed batch list and compare `state$M2/(state$n-1)` to `cov(x)` using a scale-appropriate numerical tolerance. The combined covariance should agree to rounding. For repeated eigenvalues compare the corresponding projectors. Do not demand bitwise identity from different summation orders.

*Source context may be needed; consult the original chapter.*


# V08 | Exploration and Communication: Tours, Publication-Ready Figures, Tables, and Reproducible Reports {#v08}

**Theme:** Foundations, methods and teaching.

**API context:** consult the source chapter and the package reference manual.

## V08-01 | Foundation {#v08-01}

**Question.** A reader sees two points overlap in PC1 and PC2. Must their four-variable standardized vectors be identical?

**Solution.** No. Their difference can lie in the complementary space. The squared full distance equals the squared projected distance plus the omitted squared distance. A second frozen view or the original full distance is needed.

## V08-02 | Foundation {#v08-02}

**Question.** A biplot multiplies each variable vector by three. What happens to the row-variable cross inner products?

**Solution.** They are multiplied by three; divide by that factor to recover the approximation in the original factorization. The multiplier does not change the fitted eigenvalues or the underlying contribution of a variable.

## V08-03 | Intermediate {#v08-03}

**Question.** Is a hull drawn around treatment observations a 95% confidence region for the treatment mean?

**Solution.** No. It describes the convex envelope of the observed coordinates. Its size depends on the sample and extreme points. Mean uncertainty requires a valid sampling or experimental model and an appropriate estimator.

## V08-04 | Advanced {#v08-04}

**Question.** Calculate the nominal raster size for a single-column figure of 85 by 65 mm at 600 dpi.

**Solution.** `round(c(85,65)/25.4*600)` gives 2008 by 1535 pixels. The number of pixels is 3,082,280. The actual device may round differently by a pixel; inspect the exported raster dimensions.

## V08-05 | Advanced {#v08-05}

**Question.** In the G07 reference, compare the pair-distance identity at rank two with that at full rank.

**Solution.** Use `max(abs(as.vector(dist(z))-as.vector(dist(T))))` after the biplot example; it should be close to zero. At rank two, `d_all^2-d_2^2` equals the squared distance in the remaining score columns. The identity depends on preserving the full orthogonal score metric.

*Source context may be needed; consult the original chapter.*


# V09 | Choosing the Right PCA: Method Comparison, Failure Modes, State of the Art, and Validation {#v09}

**Theme:** Foundations, methods and teaching.

**API context:** consult the source chapter and the package reference manual.

## V09-01 | Intermediate {#v09-01}

**Question.** Two engines return the same projector but opposite signs for PC1 and PC2. Should the comparison be marked as a numerical failure?

**Solution.** No. Simultaneous reversal of a loading and its score leaves reconstruction unchanged. Projectors are sign invariant. Compare spectra, projectors and consistent reconstruction identities.

## V09-02 | Intermediate {#v09-02}

**Question.** In G03, do adjusted treatment means restore the five missing plot observations?

**Solution.** No. The adjusted profiles are predictions for a declared common reference distribution. They do not supply independent plot observations or restore the original replication count. Their uncertainty depends on the fitted model and design.

*Source context may be needed; consult the original chapter.*

## V09-03 | Intermediate {#v09-03}

**Question.** Why is minimizing complete-row reconstruction error over ranks not a good criterion for predicting missing measurements?

**Solution.** A projection uses all entries of a complete row. Nested orthogonal subspaces can only reduce its reconstruction error as rank grows. Missing-cell prediction requires withholding the target entry from the process that estimates the latent coordinates, along with a leakage-free training procedure.

## V09-04 | Advanced {#v09-04}

**Question.** Compute the maximum possible centered rank in G12 and verify the empirical rank using base R.

**Solution.** `x <- get_case("G12")$x; c(bound=min(nrow(x)-1,ncol(x)),observed=qr(scale(x))$rank)` should give 31 under a suitable numerical tolerance. A covariance regularizer may produce positive eigenvalues outside that data rank, but they reflect the chosen target.

*Source context may be needed; consult the original chapter.*

## V09-05 | Advanced {#v09-05}

**Question.** In a 120-simulation study, 114 intervals are emitted and 113 cover the target. Compute emission, conditional coverage and joint emission-and-coverage.

**Solution.** `c(emission=114/120,conditional=113/114,joint=113/120)` yields 0.95, approximately 0.9912 and approximately 0.9417. All three describe distinct properties. The joint rate is not a conditional confidence level.


# V10 | Teaching PCA with pcaLab: From Visual Rotation to Advanced Component Reasoning {#v10}

**Theme:** Foundations, methods and teaching.

**API context:** consult the source chapter and the package reference manual.

## V10-01 | Foundation {#v10-01}

**Question.** The first eigenvector in a student's output is the negative of the reference. How should the student verify whether the result is equivalent?

**Solution.** Check that the eigenvalues agree and that both loadings and corresponding scores are reversed together. Their product in reconstruction is unchanged. Alternatively compare the rank-one projector $vv^\top$.

## V10-02 | Foundation {#v10-02}

**Question.** Why does converting yield from t/ha to kg/ha change covariance PCA without changing the biological measurements?

**Solution.** The new covariance is $DSD$, with the first variance multiplied by one million and covariances with other columns by one thousand. The covariance metric weights numerical scales. Standardization cancels positive unit conversions, so the correlation geometry remains unchanged.

## V10-03 | Intermediate {#v10-03}

**Question.** Is the plane formed by PC1 and PC2 necessarily unstable when PC1 rotates by nearly 40 degrees?

**Solution.** Not necessarily. In the constructed leading-block perturbation, both axes rotate within the same plane, so its projector remains unchanged. A perturbation coupling the leading block to the third direction could alter the plane as well.

## V10-04 | Advanced {#v10-04}

**Question.** For the four-row exact example, compute the residual sum of squares after retaining PC1.

**Solution.** The error is $(4-1)\lambda_2=3(4-\sqrt{104}/3)=12-\sqrt{104}$, approximately 1.80196. Verify with `sum((Z-Z%*%ee$vectors[,1,drop=FALSE]%*%t(ee$vectors[,1,drop=FALSE]))^2)`.

*Source context may be needed; consult the original chapter.*

## V10-05 | Advanced {#v10-05}

**Question.** Use G02 to compare the centroid of one treatment with the projection of its mean in the frozen individual fit.

**Solution.** Run the centroid recipe and inspect `mt` and `scale(mx,center=mu,scale=sc)%*%V`. They agree because averaging commutes with an affine transformation. A new fit to the matrix `mx` is not constrained to use the same center, scale or loading matrix.

*Source context may be needed; consult the original chapter.*


# V11 | Clustering on PCA Scores {#v11}

**Theme:** Foundations, methods and teaching.

**API context:** consult the source chapter and the package reference manual.

## V11-01 | Intermediate {#v11-01}

**Question.** Why can the one-dimensional G09 solution have the highest silhouette but the lowest known-label recovery among the four candidates?

**Solution.** The silhouette measures internal dissimilarity in the chosen projected metric. A lower-dimensional projection can suppress distances that distinguish the true generating groups and still produce compact groups under its own metric. ARI uses external known labels and measures a different criterion. Neither quantity should be substituted for the other.

*Source context may be needed; consult the original chapter.*

## V11-02 | Intermediate {#v11-02}

**Question.** Two groups each contain five observations and their centroids are three units apart in the score metric. Compute the increase in within-cluster squared scatter when they merge under Ward's criterion.

**Solution.** The increase is $5\times5/(5+5)\times3^2=22.5$ in squared score units. This is the Euclidean objective increment, not necessarily the numerical height displayed by every Ward implementation.

## V11-03 | Intermediate {#v11-03}

**Question.** A pair shares a group in 12 replicates and both members are eligible in 15 of 50 attempted replicates. What should be reported?

**Solution.** The conditional consensus is 12/15=0.8, support is 15, and support relative to all attempts is 15/50=0.3. The unconditional fraction of attempted replicates that coassign the pair is 12/50=0.24. These denominators answer distinct questions.

## V11-04 | Advanced {#v11-04}

**Question.** Verify label-invariance of the adjusted Rand index for two equivalent partitions with different numerical labels.

**Solution.** Form `tab <- table(c(1,1,2,2),c(7,7,3,3))`. With `I <- sum(choose(tab,2)); A <- sum(choose(rowSums(tab),2)); B <- sum(choose(colSums(tab),2)); M <- choose(sum(tab),2)`, evaluate `(I-A*B/M)/((A+B)/2-A*B/M)`. It equals one. The formula uses pair counts, not direct equality of numeric labels.

## V11-05 | Advanced {#v11-05}

**Question.** Compare G09 pair distances for ranks two and four. Which identity should pass regardless of the particular sign orientation chosen by the SVD?

**Solution.** After the rank recipe, compare `as.vector(dist(z))^2-as.vector(dist(T[,1:2]))^2` with `as.vector(dist(T[,3:4]))^2`. They agree to a suitable numerical tolerance. At full rank the score distances equal the processed Euclidean distances; at rank two the omitted coordinates account for the difference.

*Source context may be needed; consult the original chapter.*


# V12 | Data contracts, identifiers and experimental metadata {#v12}

**Theme:** Data and experimental designs.

**Primary API topics:** `pca_preprocess`, `pca_doctor`, `pca_data`, `pca_validate_data`.

## V12-01 | Foundation {#v12-01}

**Question.** A response table has four IDs A, B, C and D and a metadata table has D, C, B and A. Its treatment column is `control, high, high, control`. Determine the aligned treatment vector and explain why checking only the number of treatment rows cannot prove alignment.

**Solution.** Match A to the fourth metadata row, B to the third, C to the second and D to the first. In this particular symmetric example the aligned vector is `control, high, high, control`, exactly the same as the positional vector. This does not mean that position is reliable: the labels happen to be symmetric under the reversal. Change the second label to a third treatment and the problem becomes visible. A robust identity test must compare the identifiers themselves, not merely the group values, because two distinct observations can share a treatment. Even a wrong join can leave the treatment vector unchanged while misassigning another metadata field, such as a block or harvest date.

## V12-02 | Intermediate {#v12-02}

**Question.** Suppose a table has 24 rows and four active variables. Five missing cells lie in three distinct rows. How many complete rows remain? Can you infer whether the remaining design is balanced?

**Solution.** There are 21 complete rows because listwise deletion operates on distinct rows rather than cells. The number of affected cells is five and the number of affected observations is three. Balance cannot be inferred without their treatment and block identifiers. If all three rows belong to the same treatment, the remaining sample has different replication across treatments. If they are in different blocks, the incidence pattern changes differently. Recalculate the treatment-by-block count table before any model fit. If the rows were originally technical replicates, the number of lost independent units may differ from the number of rows. The missingness mechanism remains an additional scientific assumption.

## V12-03 | Intermediate {#v12-03}

**Question.** A researcher duplicates a standardized nutrient column under a second name. Does the distance between two observations necessarily double? What does the duplication do to the geometry?

**Solution.** If the original squared distance is $d^2=\sum_j(z_{ij}-z_{kj})^2$, the duplicate adds precisely one copy of the squared difference for that column. The new distance is $\sqrt{d^2+(z_{ih}-z_{kh})^2}$, not generally twice the original. If the two observations differ only along the duplicated variable, their squared distance doubles and their distance increases by a factor of $\sqrt 2$. The covariance gains a redundant direction and may become singular. The operation changes the metric even after unit-variance scaling. Investigate whether the duplication reflects an error or an intentional weighting of a measured construct before fitting.

## V12-04 | Advanced {#v12-04}

**Question.** Modify the Case A code so that one metadata identifier is absent and another occurs twice. Predict the result, then verify it locally. Why is a silent merge inappropriate?

**Solution.** The contract must reject the invalid metadata because its keys are not unique and do not exactly match the response IDs. One can construct the negative control with `bad <- m; bad$observation_id[2] <- bad$observation_id[1]`. Use `inherits(try(pca_data(g[xcols], observation_id=g$observation_id, metadata=bad), silent=TRUE), "try-error")` in an assertion. A silent merge can either duplicate an observation or drop an unmatched row; both change the data and their scientific interpretation. The valid repair is to retrieve the correct key relation, not choose an arbitrary row to retain. This is a case where stopping with a clear error is preferable to a numeric result.

*Source context may be needed; consult the original chapter.*

## V12-05 | Advanced {#v12-05}

**Question.** Construct two analyses of G07, one with yield supplementary and one with yield active. State the different scientific questions and design a comparison that does not claim causal inference.

**Solution.** In the first analysis define the active columns as the five nutrient concentrations, fit a standardized PCA and correlate yield with the resulting scores. This asks how yield is associated with nutrient variation defined independently of yield. In the second append yield to the active columns and fit again, asking how the six variables jointly vary. Record the active column names, the variance denominator and the retained dimensions for each. Compare the induced score subspaces on the same 72 observation IDs using centered scores, acknowledging different geometries. The association of yield with the second ordination is not independent evidence because yield participates in constructing the axes. Neither analysis identifies a causal nutrient effect from observational association. A fertilizer recommendation would require additional agronomic evidence and appropriate experimental inference.

*Source context may be needed; consult the original chapter.*


# V13 | Experimental design, units and exchangeability {#v13}

**Theme:** Data and experimental designs.

**Primary API topics:** `pca_design`, `pca_validate_design`, `pca_design_audit`, `pca_object_audit`, `pca_upgrade_fit`, `pca_attach_design`.

## V13-01 | Foundation {#v13-01}

**Question.** A trial uses four nitrogen treatments in six blocks, with three leaves sampled per plot. Assuming one independently assigned plot per treatment/block cell, how many plots and readings are recorded? What is the replication unit for the nitrogen contrast?

**Solution.** There are 24 treatment/block plots and 72 leaf readings if every plot contributes three leaves. The nitrogen assignment occurs at plot level, so there are 24 experimental units, six per treatment. The leaves are subsamples. If the leaf responses are used to define a plot-level multivariate response, their aggregation or hierarchical modeling should be declared before fitting. Adding three technical readings to each plot can improve measurement precision, but cannot create 72 independent treatment assignments. The design should use distinct observation IDs for readings and a plot ID repeated within each plot if the subsamples are kept as rows.

## V13-02 | Intermediate {#v13-02}

**Question.** In a balanced split plot with four blocks, two irrigation regimes and three cultivars, give the replication counts for the two factors and the conventional degrees of freedom for the water error stratum.

**Solution.** There are eight whole plots, four per water regime, and 24 subplots, each of which receives a cultivar within its whole plot. The conventional whole-plot error degrees of freedom are $(4-1)(2-1)=3$, not the total residual degrees of freedom of a flat one-way model. Cultivar and interaction are evaluated at the lower stratum in the standard balanced design. The precise inferential procedure depends on the model and actual randomization. The design contract must declare both levels and the whole-plot factor; representing every subplot as independently irrigated would misstate the assignment history.

## V13-03 | Intermediate {#v13-03}

**Question.** Twelve plots are measured five times. Under the illustrative equal-correlation model in Part II, let the intraclass correlation be 0.6. Compute the design effect for the grand mean and explain why it should not be reported as an estimate from G06.

**Solution.** The design effect is $1+(5-1)0.6=3.4$. The equivalent independent-row count for this particular mean and model is $60/3.4\approx17.65$, which is not a count of independently randomized plots. The actual number of plots remains 12. The illustrative correlation is stipulated, not estimated, and different traits and directions may have different dependence. G06 has a synthetic plot effect but no claim of this exact residual correlation. The result demonstrates a mechanism of information loss under dependence; it is not an estimated correction to apply mechanically to the dataset.

*Source context may be needed; consult the original chapter.*

## V13-04 | Advanced {#v13-04}

**Question.** Using G03, construct an incidence table and explain why five missing cells do not imply that treatment contrasts are nonestimable. What additional check is needed?

**Solution.** Use `with(get_case("G03"), table(block,trt))`, retaining all observed block and treatment levels. The five omitted cells can leave a connected bipartite graph, so an additive treatment-plus-block model may retain full rank. Construct the fixed model matrix with `model.matrix(~factor(trt)+factor(block), data=...)` and compare `qr(H)$rank` with `ncol(H)`. The independent reference in chapter 15 confirms rank 10 for 10 columns in G03. A deliberately disconnected variant loses one rank. Even with full rank, inspect residual degrees of freedom and the scientific plausibility of the additive model; estimability alone is not evidence of adequate precision.

*Source context may be needed; consult the original chapter.*

## V13-05 | Advanced {#v13-05}

**Question.** A colleague constructs a unit bootstrap for G05 and receives an error. Should the error be suppressed? Propose a transparent response.

**Solution.** No. The declared whole-plot structure means that independent lower-level unit sampling would break shared whole-plot dependence. Check whether a whole-plot plan has sufficient units per stratum; in G05 the block-by-water strata contain one whole plot, so this scheme is also degenerate under the current implementation. Consider whether exchangeable block sampling represents the scientific population, noting the four observed blocks and resulting limitations. Otherwise seek a design-specific randomization or parametric model outside the currently validated interface. Record the failure rather than quietly switch to iid rows. The goal is a valid sampling reference, not a successful function call at any cost.

*Source context may be needed; consult the original chapter.*


# V14 | Individual PCA and observed treatment profiles {#v14}

**Theme:** Data and experimental designs.

**Primary API topics:** `pca_experiment`, `pca_experiment_scores`, `pca_aggregate`.

## V14-01 | Intermediate {#v14-01}

**Question.** In the hand example with A observations $(0,0),(0,4)$ and B observations $(2,0),(2,4)$, compute the first row-level variance fraction and explain why the mean-level first direction differs.

**Solution.** The total centered products are 4 and 16 on the diagonal; the sample covariance divides each by three. The first eigenvector is along the second coordinate, and its fraction is $16/(4+16)=0.8$. The mean profiles differ only in the first coordinate, so that is the sole direction of the between-profile covariance. The row geometry is dominated by within-treatment dispersion; the mean geometry intentionally excludes it. A standardized mean PCA on both columns cannot be performed because the second column has zero mean-level variance. This example separates a mathematical rank constraint from a scientifically meaningful choice of active variables.

*Source context may be needed; consult the original chapter.*

## V14-02 | Foundation {#v14-02}

**Question.** A trial has 20 traits and four treatment profiles. How many nonzero components can be retained? If the first three explain 100% of variance, what can be concluded?

**Solution.** The centered profile matrix has rank at most three. If all three nonzero dimensions are retained, 100% of the observed profile variance is necessarily reconstructed up to numerical precision. This says nothing about a low-dimensional biological model for the original plot measurements, because there may be substantial within-treatment variation and the four profiles are estimated. Report the rank and active row count, and avoid interpreting the inevitable cumulative fraction as evidence of predictive adequacy. A row-level PCA and a design-aware bootstrap of estimated profiles address different questions.

## V14-03 | Intermediate {#v14-03}

**Question.** Calculate the ordinary and weighted mean of the three measurements 2, 5 and 9 with weights 1, 2 and 3. Show the invariance to multiplying the weights by 10.

**Solution.** The ordinary mean is $16/3\approx5.333$. The weighted mean is $(2+10+27)/(1+2+3)=39/6=6.5$. Multiplying each weight by 10 gives numerator 390 and denominator 60, again 6.5. The weighting emphasizes the higher measurement because it has the larger declared weight. The result is not automatically more accurate than the ordinary mean; it depends on why those weights were assigned. The weight normalization occurs inside the cell. It does not give the resulting treatment profile a PCA row weight of six or 60.

## V14-04 | Intermediate {#v14-04}

**Question.** Two plots in the same cell contribute 2, 4 and 10, with the first two readings from plot A and the third from plot B. Compute equal-row and equal-unit averages. Explain which count should be retained in the metadata.

**Solution.** Equal-row averaging gives $16/3\approx5.333$ and equal-unit averaging gives $[(2+4)/2+10]/2=6.5$. The output should retain both the three measurement rows and the two independent units, together with the membership and weighting rule. A user should not report three independent treatment replicates. If the two readings from A are technical repeats, equal units may represent a plot-level target; if they represent a different sampling-area weighting, other weights may be justified. The scientific estimand determines the choice.

## V14-05 | Intermediate {#v14-05}

**Question.** For the values 1 and 9, compare the arithmetic mean followed by `log1p` with the average of transformed values. How does this affect a centroid projected into a frozen log-transformed geometry?

**Solution.** The arithmetic mean is 5, so its transformed value is $\log 6\approx1.79176$. The average of transformed values is $(\log2+\log10)/2\approx1.49787$. The difference is about 0.29389. With an affine centering and scaling step after transformation, a projection of the transformed arithmetic mean need not equal the mean of projected transformed rows. Jensen's inequality predicts the direction of the scalar log gap, but component loadings can have positive and negative signs, so the direction of the score gap depends on the full multivariate geometry. Preserve both quantities and interpret the difference as a consequence of the aggregation order, not automatically a software error.


# V15 | Model-adjusted means and incomplete blocks {#v15}

**Theme:** Data and experimental designs.

**Primary API topics:** `pca_adjusted_means`.

## V15-01 | Intermediate {#v15-01}

**Question.** In a complete balanced experiment with five treatments and six blocks, how many model parameters does the additive intercept-plus-contrast model contain and how many residual degrees of freedom remain? Explain why the ordinary and equal-block adjusted treatment means agree.

**Solution.** There is one intercept, four treatment contrasts and five block contrasts, giving ten parameters. Thirty observations leave 20 residual degrees of freedom under full rank. Every treatment appears in the same six blocks, and the additive model's normal equations make the residual sums by treatment and block vanish. Averaging the fitted values over the same equally weighted block distribution therefore gives the observed arithmetic treatment mean. This statement depends on the complete balanced additive design and equal reference weights. It is not valid for arbitrary interactions, unequal sampling weights or missing cells.

## V15-02 | Intermediate {#v15-02}

**Question.** For a bipartite graph with five treatment vertices, six block vertices and two disconnected components, determine the rank of the full additive incidence representation and the rank deficiency of the reference-coded design.

**Solution.** The full incidence rank is $5+6-2=9$. The usual intercept-plus-treatment-plus-block model has $5+6-1=10$ columns, so one additional alias remains. A shift in the treatment effects of one component can be offset by the opposite block shift without changing any fitted observed value. Cross-component treatment contrasts are not identified. A generalized inverse chooses one numerical solution but cannot supply information that was absent from the experimental layout.

## V15-03 | Intermediate {#v15-03}

**Question.** Two marginal estimates have standard errors 0.20 and 0.30, and their estimated covariance is 0.02 in squared response units. Compute the standard error of their difference.

**Solution.** The variance of the difference is $0.20^2+0.30^2-2(0.02)=0.09$, giving a standard error of 0.30. Treating the estimates as independent would yield $\sqrt{0.13}\approx0.361$, a different result. The covariance may arise because the two adjusted means share fitted nuisance parameters. This simple example illustrates why marginal error bars alone cannot quantify the uncertainty of a multivariate profile contrast or PCA score. The full joint dependence and the transformation of the estimates matter.

## V15-04 | Advanced {#v15-04}

**Question.** In G03, compare the ordinary and adjusted V1 profiles using the Case B code. What must be verified before claiming that the adjustment improves the scientific interpretation?

**Solution.** Verify complete response data, correct observation and design keys, full fixed design rank, positive residual degrees of freedom, the adequacy of the additive block model, and the reference-grid weighting. Compare profiles by treatment labels and inspect response-specific diagnostics and precision. The adjustment estimates a common-grid model prediction rather than the empirical observed mixture of blocks. It may better represent a scientifically chosen target, but an observed difference does not prove that one estimator is closer to an unknown true treatment effect. Report the model assumptions and uncertainty; do not choose adjustment because the resulting ordination is visually more separated.

*Source context may be needed; consult the original chapter.*

## V15-05 | Advanced {#v15-05}

**Question.** A plot-level repeated-measures trial is fitted with a plot random intercept and no serial residual structure. The model converges. Does this establish adequate temporal inference or PCA score intervals?

**Solution.** No. A random intercept captures a shared unit-level deviation but need not describe serial residual correlation, changing variance over time or random slopes. Convergence is necessary but insufficient for model adequacy. Examine the temporal residual structure, scientific sampling schedule and appropriate covariance models. Marginal model standard errors concern the estimated response profiles and are not intervals for fitted PCA directions. If the current backend cannot represent the required covariance, use a separately justified modeling workflow. Any subsequent resampling must preserve the experimental units, model estimand and profile reference grid.


# V16 | ASCA and within-between experimental decomposition {#v16}

**Theme:** Data and experimental designs.

**Primary API topics:** `pca_asca`, `pca_within_between`, `pca_asca_scores`.

## V16-01 | Intermediate {#v16-01}

**Question.** A balanced factorial has three nitrogen levels, two water levels and four replicates per cell. How many rows and total standardized inertia are available if four nonconstant traits are scaled using sample standard deviations? State the maximum rank of each fitted treatment effect.

**Solution.** There are $3\times2\times4=24$ rows and total standardized inertia $(24-1)4=92$. The nitrogen effect has at most two independent contrasts and rank at most two; water has one contrast and rank at most one; interaction has $(3-1)(2-1)=2$ contrasts and rank at most two. If water's single component explains all water-effect inertia, that reflects the rank bound. The fraction of total inertia attributable to water is a separate quantity. Neither fraction is a p-value. The residual matrix has its own dimension and possible structure.

## V16-02 | Intermediate {#v16-02}

**Question.** An orthogonal effect has squared singular values 15 and 5, and the centered total response inertia is 80. Calculate the first component's variance fraction within the effect and its contribution to total inertia.

**Solution.** The effect inertia is 20, so the first component accounts for $15/20=75\%$ within the effect. Its fraction of total inertia is $15/80=18.75\%$. The total effect accounts for $20/80=25\%$. These three values have different denominators and should be labeled explicitly. If a component plot shows 75% for the first effect direction, it does not mean that direction captures 75% of all observed response variation. In a nonorthogonal decomposition, further caution is necessary because term-matrix norms need not form a disjoint total partition.

## V16-03 | Intermediate {#v16-03}

**Question.** Two fitted effect matrices have squared norms 12 and 8, with Frobenius inner product 3. What is the squared norm of their sum? Why can their separate percentages not simply be treated as a disjoint partition?

**Solution.** The squared norm of the sum is $12+8+2(3)=26$. The cross term contributes six units, which would be omitted by treating the matrices as orthogonal. Their individual squared norms sum to 20, not 26. In a nonorthogonal experimental design the effect decomposition can reconstruct the observed fitted matrix while cross-products remain. A hypothesis-specific projector comparison and a descriptive fitted-term norm answer distinct questions. Do not force their percentages to sum to 100% by normalizing them against an arbitrary subtotal without explaining the changed denominator.

## V16-04 | Advanced {#v16-04}

**Question.** In G06, a student claims that 68.37% of variation is caused by treatment because that is the between-plot fraction. Identify the error and propose a better interpretation.

**Solution.** The between component contains the observed plot means in the common standardized geometry, repeated by the number of rows for each plot. It includes stable treatment differences, intrinsic plot heterogeneity and any other source of persistent differences. It is not a treatment-effect matrix estimated by a specified experimental model. The correct interpretation is that about 68.37% of the row-level standardized inertia lies between observed plot averages in this synthetic dataset. To estimate treatment effects, use an appropriate model for treatment, time and dependence; to assess uncertainty, use a justified design-aware procedure. The decomposition is descriptive even when its algebraic closure is exact.

*Source context may be needed; consult the original chapter.*

## V16-05 | Advanced {#v16-05}

**Question.** A split-plot ASCA plot shows two well-separated augmented water groups. Can this be described as a statistically significant water effect? What is required to justify inference?

**Solution.** No. The effect matrix was constructed using the water labels, and the augmented scores project a specified reference onto those fitted loadings. Their separation is not an independent hypothesis test or confidence region. Water was assigned to whole plots, so the inferential reference must respect the whole-plot stratum and blocking. A suitable model or design-specific randomization test must be justified and validated. The current mixed ASCA backend does not implement mixed-model permutations. Report exploratory effect patterns and model diagnostics, distinguish observed treatment effects from uncertainty, and do not substitute an unrestricted subplot permutation for the required inference.


# V17 | Frozen projections, centroids and comparable levels {#v17}

**Theme:** Data and experimental designs.

**Primary API topics:** `pca_group`, `pca_supplementary`, `pca_project_replicates`, `pca_project_centroids`, `pca_compare_levels`.

## V17-01 | Intermediate {#v17-01}

**Question.** Let a frozen affine score map use any centering vector and scale matrix. Show that the equally weighted projected centroid of three observations equals the score of their arithmetic mean.

**Solution.** The score of each row is its centered and scaled vector multiplied by the retained loading matrix. Summing three scores and dividing by three gives the average of the rows minus the same reference center, followed by the common scale and loading operations. The centering vector appears three times and its normalized sum is itself. Thus the operations commute with averaging. The result requires the same map and normalized weights. It does not hold when each row is projected into a separately fitted reference. The identity is a useful local test of the ordinary or weighted observed-profile projection routines.

## V17-02 | Intermediate {#v17-02}

**Question.** Two standardized supplementary observations differ only in a discarded direction by five units. What is their two-dimensional score distance and what is their full standardized distance?

**Solution.** If the difference is orthogonal to the retained subspace, the projected difference is zero, so the score distance is zero. The full standardized distance is five. The discarded squared distance is 25 and the retained squared distance is zero. Therefore an identical position in a two-dimensional score plot does not imply identical multivariate responses. Check residual information and the original variables, particularly if the scientific comparison depends on a trait poorly represented by the retained axes.

## V17-03 | Intermediate {#v17-03}

**Question.** A profile is the original-scale mean of values 1 and 9 and the reference uses `log1p`. Calculate the transformed mean and mean of transformed values, and explain the sign of the difference before projection.

**Solution.** The original mean is 5 and its transform is $\log6\approx1.79176$. The mean of transforms is approximately 1.49787, giving a difference (mean of transformed values minus transformation of the mean) of approximately -0.29389. The logarithm is concave on its domain, so the weighted average of logs does not exceed the log of the weighted average. After centering, scaling and multivariate projection, the gap can have either sign on a component because the loadings combine several coordinates. Do not force the projected centroid to equal the active transformed mean by silently changing the aggregation definition.

## V17-04 | Advanced {#v17-04}

**Question.** Two centered score spaces have canonical cosines 1 and 0.8. Calculate the principal angles and mean squared canonical cosine. What does the comparison tell you?

**Solution.** The first angle is zero and the second is $\arccos(0.8)\approx36.87^\circ$. The average squared cosine is $(1^2+0.8^2)/2=0.82$. One direction is shared exactly, while the other differs substantially. This describes the relationship of two retained score subspaces on the same observations. It does not establish that one fit predicts better or that its scientific estimand is preferable. A rotation of axes inside either space does not change the principal angles. Report both the largest angle and overlap rather than interpret a single pairwise axis correlation as the entire comparison.

## V17-05 | Advanced {#v17-05}

**Question.** A monitoring study fits a separate PCA at each date, then connects the score of a plot across dates. What is the main interpretive problem and how can the analysis be repaired?

**Solution.** Independently fitted references can have different centers, scales, directions and sign conventions. Their scores are not coordinates in one fixed metric. The line can reflect both biological change and a change in coordinate system. Fit a reference to a declared baseline or training population, freeze its preprocessing and directions, and project every later measurement into that reference. Join scores by plot and time identifiers, retain dependence information, and report reconstruction diagnostics for later observations. A separate sequence of date-specific PCAs can still be useful for studying changing covariance, but it must be labeled as a different analysis with an appropriate subspace comparison rather than presented as a single frozen trajectory.


# V18 | Dimensionality selection and validation leakage {#v18}

**Theme:** Dimensionality, inference and variables.

**Primary API topics:** `pca_ncomp`, `pca_parallel`, `pca_cv`, `pca_broken_stick`.

## V18-01 | Intermediate {#v18-01}

**Question.** A four-variable correlation spectrum is $(2.2,1.0,0.6,0.2)$. Give the strict Kaiser recommendation and the smallest ranks for 80 and 90 percent inertia. Explain why they differ.

**Solution.** Kaiser selects one because the second root equals one rather than exceeding it. The cumulative shares are 0.55, 0.80, 0.95 and 1.00; the corresponding ranks are two and three. They are answers to different descriptive criteria, not conflicting hypothesis tests.

## V18-02 | Intermediate {#v18-02}

**Question.** A researcher first scales a complete dataset, then masks nutrient cells for validation. What changes if scaling is recomputed from observed cells only?

**Solution.** The training mean and standard deviation cease to depend on the held-out entries. Predictions must be transformed back consistently, and errors should be compared in a common declared scale. The full-matrix version assesses conditional reconstruction in a known geometry, not prediction of genuinely absent entries.

## V18-03 | Intermediate {#v18-03}

**Question.** A trial contains eight cultivar means and 25 traits. What is the maximum centered rank? Does a root exceeding one demonstrate treatment effects?

**Solution.** The maximum is seven, potentially smaller if the profiles are dependent. A root above one in a standardized profile matrix is a descriptive criterion about covariance across means. Treatment-effect significance requires inference under the experimental design; the root alone does not provide it.

## V18-04 | Advanced {#v18-04}

**Question.** In the G07 independent partial-prediction example, compare the error at ranks three and four. Would complete-row reconstruction lead to the same decision?

**Solution.** The withheld-Mg MSE rises from about 0.216 to 0.584, while the complete-row MSE falls from about 0.033 to 0.012. The rank-four representation is better for reconstruction using all coordinates but worse for predicting the omitted assay in that split. The result must be repeated on appropriate outer units for deployment claims.

*Source context may be needed; consult the original chapter.*

## V18-05 | Advanced {#v18-05}

**Question.** Suppose the leading two directions exchange order in resampled datasets while the two-dimensional space remains similar. Which stability diagnostic is appropriate?

**Solution.** Compare principal angles of the two-dimensional spaces, together with the eigengap at the boundary. A sign- and order-aligned individual-axis similarity describes a different target; it cannot establish axis identification if roots are nearly tied. Retain the distinction between a stable plane and stable individual axes.


# V19 | Permutation inference and variable associations {#v19}

**Theme:** Dimensionality, inference and variables.

**Primary API topics:** `pca_test`, `pca_boot`, `pca_stability`, `pca_associate`.

## V19-01 | Intermediate {#v19-01}

**Question.** For a two-variable correlation matrix with off-diagonal value minus 0.4, calculate its roots, Psi and Phi. What does changing the sign of the correlation do to these statistics?

**Solution.** The roots are 1.4 and 0.6. Psi is $0.16+0.16=0.32$ and Phi is $\sqrt{0.32/2}=0.4$. The global statistics are unchanged by the sign reversal; the leading eigenvector changes from a contrast to a common direction. The correlation sign remains scientifically relevant.

## V19-02 | Intermediate {#v19-02}

**Question.** A reference experiment uses 199 permutations and one exceedance. Calculate the corrected p-value. Can an adjusted p-value of zero legitimately result from this procedure?

**Solution.** The corrected value is $(1+1)/(199+1)=0.01$. No finite-reference p-value is zero under the correction. A standard BH adjustment of positive p-values is also positive; displayed rounding should not be mistaken for exact zero.

## V19-03 | Intermediate {#v19-03}

**Question.** In a complete block trial, a researcher permutes every nutrient column independently within each block and calls the resulting global root test a treatment randomization test. Identify the error.

**Solution.** The operation preserves each column's block distribution but destroys multivariate pairing within plots. A treatment randomization under the appropriate sharp null would preserve each plot's response vector and reassign treatment labels according to the design. The statistic must also measure the treatment effect. The columnwise reference has a different null target.

## V19-04 | Advanced {#v19-04}

**Question.** A centered standardized dataset has 20 rows and 50 variables. If the available-root Psi calculation uses 19 roots, how many terms are missing from the full spectral sum?

**Solution.** There are 31 omitted structural zeros; each contributes one to the full sum of squared departures from one. Add 31 to the available-root Psi to obtain the complete matrix departure, assuming the compact roots include all nonzero directions. The same constant shift in every null and observed statistic would leave comparisons unchanged.

## V19-05 | Advanced {#v19-05}

**Question.** A variable has a high contribution and a combined association flag, but no permutation or bootstrap object was supplied. May the researcher call its loading significant and stable?

**Solution.** No. The flag can reflect the descriptive above-average contribution rule when optional evidence is missing. Report the magnitude and descriptive flag, explicitly noting that significance and stability were not assessed. Even with optional evidence, the flag is a composite screening rule, not a standalone test.


# V20 | Eigenvectors, correlations and contribution geometry {#v20}

**Theme:** Dimensionality, inference and variables.

**Primary API topics:** `pca_variable_metrics`.

## V20-01 | Intermediate {#v20-01}

**Question.** For a standardized root 2.5 and eigenvector coefficient 0.4, calculate the contribution percentage, correlation loading and squared correlation.

**Solution.** Contribution is $100(0.4)^2=16$ percent. The correlation loading is $\sqrt{2.5}(0.4)\approx0.63246$. Its square is 0.4, so 40 percent of that trait's own standardized variance is represented by this axis. The two percentages have different denominators.

## V20-02 | Intermediate {#v20-02}

**Question.** In covariance PCA a trait has processed standard deviation two, root four and coefficient 0.3. What is its correlation loading? Compare it with the covariance-loading convention.

**Solution.** The standardized-score covariance loading is $\sqrt4(0.3)=0.6$. Dividing by the trait standard deviation two gives correlation 0.3. The contribution is nine percent, and the squared correlation is 0.09. The numerical coincidence between coefficient and correlation is specific to these values, not a general identity.

## V20-03 | Intermediate {#v20-03}

**Question.** A standardized trait has score correlations 0.8 and 0.3 on the two selected axes. What is its communality and residual variance? If the selected eigenvalues sum to four, what is its weighted contribution?

**Solution.** Communality is $0.64+0.09=0.73$; residual variance is 0.27. Its share of selected standardized inertia is $100(0.73)/4=18.25$ percent. No claim about statistical significance follows from these quantities.

## V20-04 | Intermediate {#v20-04}

**Question.** Two variables each have communality 0.9 in a plane. Bound the absolute omitted correlation. Repeat with communalities 0.9 and 0.2.

**Solution.** The Cauchy–Schwarz bounds are $\sqrt{0.1\cdot0.1}=0.1$ and $\sqrt{0.1\cdot0.8}\approx0.28284$. The second pair permits substantially more omitted correlation. The bound follows from sample geometry, not from a sampling confidence calculation.

## V20-05 | Advanced {#v20-05}

**Question.** Why can an arbitrary rotation of two unequal-root axes preserve mean axis contributions but invalidate the original eigenvalue-weighted formula applied to rotated columns?

**Solution.** The projector and each row's squared length in the basis are invariant under orthogonal rotation. However, rotated score covariance generally contains cross terms. Captured variance must be calculated from the full projected covariance; attaching the original eigenvalues to rotated columns ignores these terms. If both roots are equal, the rotated basis remains an eigenbasis and this issue disappears.


# V21 | Ovalles-Collins screening and cutoff sensitivity {#v21}

**Theme:** Dimensionality, inference and variables.

**Primary API topics:** `pca_ovalles_collins`, `pca_oc_sensitivity`.

## V21-01 | Intermediate {#v21-01}

**Question.** A variable has coefficient magnitude 0.38 on an axis with eigenvalue 2.5. Determine whether it passes cutoffs 0.50 and 0.70.

**Solution.** Its critical cutoff is $0.38\sqrt{2.5}\approx0.60083$. It passes 0.50 and fails 0.70. Its contribution percentage is $100(0.38)^2=14.44$; the percentage thresholds are 10 and 19.6, which give the same decisions.

## V21-02 | Intermediate {#v21-02}

**Question.** A variable has critical cutoff exactly 0.70. Find its continuous interval fraction and its selected status at 0.70.

**Solution.** The interval fraction is one because all cutoffs below the upper endpoint are selected and the endpoint has zero length. At 0.70 the strict comparison fails. This is not a contradiction; it distinguishes length from membership at a boundary.

## V21-03 | Intermediate {#v21-03}

**Question.** On two selected axes, a trait has absolute score correlations 0.63 and 0.58. Compute the any-axis and all-axis continuous interval fractions.

**Solution.** The any-axis critical value is 0.63, giving $(0.63-0.50)/0.20=0.65$. The all-axis critical value is 0.58, giving 0.40. At cutoff 0.60 the trait is selected on one axis but not on both.

## V21-04 | Intermediate {#v21-04}

**Question.** An axis has eigenvalue 0.75. At cutoff 0.50, what is the largest possible number of selected variable-axis pairs according to the strict count bound?

**Solution.** Each selected squared correlation exceeds 0.25, so three selected pairs would sum to more than 0.75, which is impossible. At most two can be selected, also bounded by the actual number of variables. At cutoff 0.70, at most one can be selected. The bound is necessary, not a guarantee of attaining that number.

## V21-05 | Advanced {#v21-05}

**Question.** A resampling plan attempted 500 draws, 350 were eligible for a particular axis, and 245 of the eligible draws selected a trait at 0.60. Contrast these quantities with a continuous cutoff-interval fraction of 0.70.

**Solution.** Conditional bootstrap selection frequency is 245/350=0.70, eligibility support is 350/500=0.70, and the joint selection-and-eligibility fraction is 245/500=0.49. The deterministic interval fraction 0.70 describes the length of selected cutoff values in a single fitted geometry. The equal numbers do not imply the same statistical quantity.


# V22 | Variable ranking, redundancy and consensus {#v22}

**Theme:** Dimensionality, inference and variables.

**Primary API topics:** `pca_variable_rank`, `pca_variable_redundancy`, `pca_variable_consensus`.

## V22-01 | Intermediate {#v22-01}

**Question.** A variable captures 0.7 units of standardized variance and the selected roots sum to 3.5. Calculate its weighted subspace contribution and communality. Does ranking both values as independent criteria add evidence?

**Solution.** The weighted share is $100(0.7)/3.5=20$ percent and communality is 0.7. In correlation PCA they are proportional across variables, so ranking both separately double-counts the same ordering. The quantities still convey different denominators.

## V22-02 | Intermediate {#v22-02}

**Question.** Four variables have persistence values 1, 1, 0.5 and 0. Their weighted contribution ranks are 2, 1, 4 and 3. Find the within-fit consensus scores and ranks.

**Solution.** Persistence ranks are 1.5, 1.5, 3 and 4. Averaging with the contribution ranks gives 1.75, 1.25, 3.5 and 3.5. Ordering the averages gives ranks 2, 1, 3.5 and 3.5. The tied third and fourth scores should not be given artificial distinct ranks.

## V22-03 | Intermediate {#v22-03}

**Question.** Variables A and B have correlation minus 0.93; B and C have correlation 0.91; A and C have absolute correlation 0.70. At threshold 0.90, can all three be in one complete-linkage group?

**Solution.** No. Although two pairs meet the absolute-correlation threshold, the A–C pair fails. Complete linkage requires every within-group pair to meet the threshold, up to roundoff. This hypothetical set of correlations need not correspond to a valid correlation matrix; the grouping conclusion is conditional on the stated dissimilarities. A real analysis must also check the matrix and the data from which it was derived.

## V22-04 | Advanced {#v22-04}

**Question.** In three fits derived from the same experiment a variable has within-fit consensus ranks 1, 3 and 2 and passes the cutoff in two fits. Calculate its mean rank and selected fraction. Is the fraction a bootstrap frequency?

**Solution.** The mean rank is two and the selected fraction is two thirds. They describe the declared fits. The fits are not independent resamples; the fraction is not a bootstrap selection frequency, confidence level or p-value. For sampling uncertainty use an appropriate explicit plan and eligible draws.

## V22-05 | Advanced {#v22-05}

**Question.** A team selects a five-assay panel by ranking and redundancy screening on all observations, then reports a prediction error on a held-out subset using that panel. Identify the leakage and propose a correction.

**Solution.** The panel was selected using information from the held-out subset, so the evaluation is no longer independent of the selection procedure. Select the panel inside each training split, learning scaling and any other preprocessing there. Evaluate on held-out units using the frozen panel and transformation. If a final panel is chosen after comparing alternatives, assess its performance on a genuinely untouched evaluation set or a properly nested protocol.


# V23 | Design-aware bootstrap plans and sampling maps {#v23}

**Theme:** Bootstrap and uncertainty.

**Primary API topics:** `pca_boot_plan`, `pca_boot_sample`, `pca_boot_design`, `pca_boot_control`.

## V23-01 | Intermediate {#v23-01}

**Question.** Six exchangeable blocks are resampled six times with replacement. Find the expected number of distinct source blocks and the probability that block B1 is never selected. Explain why six sampled copies do not imply six distinct blocks.

**Solution.** The probability that B1 is absent is $(5/6)^6$, approximately 0.3349. Each block's indicator of presence has expectation $1-(5/6)^6$. Summing the six expectations gives 3.990612. The total multiplicity is always six, but several copies can come from the same source block. A duplicated source block is not another independent observation in the original field study. The map must preserve both the source and new identities.

## V23-02 | Intermediate {#v23-02}

**Question.** A study includes eight plots, each observed on five dates. Under a simple random-intercept model, the plot effect variance is 4 and the independent error variance is 1. Compare the variance of the grand mean with the row-independent approximation.

**Solution.** The first term is $4/8=0.5$ and the second is $1/40=0.025$, giving 0.525. The row-independent approximation uses $5/40=0.125$. Their ratio is 4.2, equal to $1+(5-1)0.8$. The discrepancy stems from the shared plot effect. This example does not imply that all multivariate metrics have the same inflation factor; different directions can have different within- and between-unit covariance.

## V23-03 | Intermediate {#v23-03}

**Question.** A G03 draw contains six copies of B1 and no other source block. Does the sampled block factor have six levels? Is the T1 treatment profile estimable by the original full treatment model?

**Solution.** The copied block IDs are six distinct levels, because each copy is relabeled. The T1 treatment is absent in B1 and therefore absent in the draw. Relabeling does not create missing treatment observations. The original target cannot be estimated for the full treatment set; the analysis must retain the failed attempt. All five analogous incomplete-block-only events occur with total probability $5/6^6$ under uniform block resampling.

*Source context may be needed; consult the original chapter.*

## V23-04 | Advanced {#v23-04}

**Question.** In the split-plot example, one whole plot exists in each block-by-water stratum. A colleague suggests setting the stratum to water alone. Why is that not an equivalent correction of the error?

**Solution.** It would allow whole plots from different blocks to be drawn together independently and alter how block-level dependence is preserved. The target changes from conditional within-block empirical sampling to a different law. A block-copy scheme preserves block relationships if a population of exchangeable blocks is defensible; a model-based method might be needed for a fixed-block target. Neither follows automatically from changing a grouping variable to make an error disappear.

## V23-05 | Advanced {#v23-05}

**Question.** A final analysis requests 500 attempts, 485 refits succeed, 480 alignments succeed and 385 first axes are eligible. The interval requires at least 100 values and an eligible fraction of 0.8 of attempts. Should the interval be reported under that rule?

**Solution.** The eligible count is 385, but the fraction of all attempts is 0.77, below 0.8. The interval is suppressed even though the fraction among aligned draws is about 0.8021 and the count exceeds 100. This is precisely why the denominator must be fixed at all attempts for the sufficiency decision. The analyst should report the descriptive summaries and the failure and ambiguity counts, then consider whether a stable subspace answers the scientific question better than the axis.


# V24 | Optimal alignment, Procrustes and spectral ambiguity {#v24}

**Theme:** Bootstrap and uncertainty.

**Primary API topics:** `pca_align_draw`, `pca_boot_align`.

## V24-01 | Intermediate {#v24-01}

**Question.** Let a draw have loadings $[-e_2,e_1]$ and eigenvalues 2.2 and 1.8. The reference is $[e_1,e_2]$. Find the assignment, signs and matched eigenvalues. What is the angle between the original leading one-dimensional subspaces?

**Solution.** The reference first column corresponds to draw column two with positive sign; reference column two corresponds to draw column one with negative sign. The matched eigenvalues are 1.8 and 2.2. The original first spectral lines are orthogonal, so the angle is 90 degrees. The matched directions are identical to the reference; the two-dimensional projector is also identical. The three statements concern different geometries and are not contradictory.

## V24-02 | Intermediate {#v24-02}

**Question.** A reference spectrum is 2.0, 1.95, 0.04 and 0.01. Under a relative gap threshold of 0.05, which of the first two reference axes passes its local-gap requirement? Does the reference leading plane pass its boundary requirement?

**Solution.** The first adjacent gap is 0.025. The next is approximately 0.9795. PC1 fails because its local gap is 0.025; PC2 also fails because its local gap is the smaller of 0.025 and 0.9795. The boundary after PC2 is 0.9795 and passes. The draw-specific gates must still be checked. An individual interval should be withheld under the stated rule even if the plane is eligible.

## V24-03 | Intermediate {#v24-03}

**Question.** Two leading planes have principal angles 0 and 30 degrees. Find their mean squared cosine, largest angle and projector distance.

**Solution.** The squared cosines are one and three quarters. Their mean is 0.875 and the maximum angle is 30 degrees. The squared projector distance is twice the sum of one minus these cosines squared, which is 0.5. The distance is therefore approximately 0.7071. The numerical values are invariant under orthogonal rotations inside each plane. They do not specify the contribution of a particular variable, which requires the loadings themselves.

## V24-04 | Advanced {#v24-04}

**Question.** An aligned draw has rotated score covariance with diagonal entries 1.5 and 1.5, and off-diagonal entries 0.5. Can the two rotated coordinates be assigned eigenvalues 1.5 and 1.5? What are the actual eigenvalues of their covariance?

**Solution.** No. The eigenvalues of this symmetric matrix are two and one. The rotated coordinates each have variance 1.5 but are correlated. A Procrustes rotation changes the basis representation and leaves the covariance eigenvalues invariant, rather than forcing the new coordinates to remain principal directions. Report the full covariance or refer to the original spectral axes for eigenvalue-based metrics.

## V24-05 | Advanced {#v24-05}

**Question.** In 400 attempts, 390 refits succeed, 380 alignments succeed, PC1 passes in 310 draws, and the leading plane passes its boundary gate in 360. The threshold requires 80 percent of all attempts. Which target satisfies the fraction requirement? What can be concluded about angular stability?

**Solution.** The axis passes in 77.5 percent and the plane in 90 percent of all attempts. Only the plane satisfies the fraction requirement, assuming the absolute count requirement is also met. The boundary gate does not impose a maximum angle; the observed principal-angle distribution must be examined independently. These counts by themselves do not prove that the plane is concentrated within a particular angular tolerance, nor do they establish confidence interval coverage.


# V25 | Bootstrap intervals for contributions and communalities {#v25}

**Theme:** Bootstrap and uncertainty.

**Primary API topics:** `pca_boot_variable_metrics`.

## V25-01 | Intermediate {#v25-01}

**Question.** A three-variable covariance PCA has a first eigenvalue of 4, with first-axis coefficients $(1/\sqrt{2},1/\sqrt{2},0)$ and a second eigenvalue of 1, with second-axis coefficients $(0,0,1)$. Find the contribution of variable three to PC2, its subspace contribution and its mean-axis contribution.

**Solution.** Its PC2 contribution is 100 percent because the squared coefficient is one. Its captured variance is one, and total retained variance is five, giving a subspace contribution of 20 percent. The mean of the two axis contributions is 50 percent. These answers differ because the subspace contribution weights by eigenvalues and the mean-axis contribution gives equal weight to retained axes. A communality cannot be calculated without knowing the variable variance, although in this particular orthonormal basis the third variable has no remaining-axis coefficient and its variance is one.

## V25-02 | Intermediate {#v25-02}

**Question.** Five eligible values are 10, 12, 14, 20 and 24. Calculate the type-7 95 percent percentile endpoints, then explain what a default count requirement of 100 would do.

**Solution.** The lower rank is 1.1, yielding 10.2, and the upper rank is 4.9, yielding 23.6. The mean is 16. With the default absolute count requirement the endpoints are withheld. Finite descriptive summaries may remain available, but one should report the count of five and not claim a reliable confidence interval.

## V25-03 | Intermediate {#v25-03}

**Question.** A simulation emits intervals in 900 out of 1,000 datasets; 855 contain the known target. Calculate the emission rate, conditional coverage and joint probability of emission and coverage.

**Solution.** The emission rate is 90 percent; conditional coverage is 855/900 or 95 percent; the joint probability estimate is 855/1,000 or 85.5 percent. The conditional number alone conceals the 100 datasets with no reported interval. Both rates are properties of the complete simulation procedure under its specified model, not general guarantees for other designs.

## V25-04 | Advanced {#v25-04}

**Question.** A reference has nearly tied first two eigenvalues but a clear gap after the second. All 499 bootstrap draws are valid and aligned, but no individual axis is eligible. May one replace the missing contribution limits by zero and interpret the leading-plane communality as a contribution to PC1?

**Solution.** No. A missing limit denotes an unreported target under the eligibility rule. Zero would be a particular observed contribution value with a different meaning. A leading-plane communality refers to the fraction of one variable's variance captured by the joint spectral prefix, not the share of a single axis. Report the plane metrics and its stability diagnostics, and explain why individual-axis interpretation is withheld.

## V25-05 | Advanced {#v25-05}

**Question.** Two nutrients have overlapping marginal contribution intervals. Their paired differences across eligible draws are mostly positive. Is a formal significance claim justified by either observation alone?

**Solution.** No. The overlap of marginal intervals does not test a paired difference, and the conditional distribution of the paired differences is descriptive unless a calibrated inferential procedure has been established. The analysis should report paired differences using the common set of eligible attempts, the chosen percentile method and all denominators. Formal claims about multiple ranks or contrasts require additional validation.


# V26 | Bootstrap Ovalles-Collins frequencies and margins {#v26}

**Theme:** Bootstrap and uncertainty.

**Primary API topics:** `pca_boot_oc`.

## V26-01 | Intermediate {#v26-01}

**Question.** A standardized PCA eigenaxis has eigenvalue 1.44 and coefficient magnitude 0.50 for a variable. Compute the absolute correlation and determine whether it passes the strict original cutoff and cutoff 0.60.

**Solution.** The square root of the eigenvalue is 1.2. The absolute correlation is 0.60. The original cutoff of 0.50 is passed. The cutoff of 0.60 is not passed at the exact theoretical equality because the rule is strict. In computation, examine the unrounded coefficient and threshold to diagnose roundoff near equality. Do not change the comparison to greater than or equal simply to make a rounded table consistent.

## V26-02 | Intermediate {#v26-02}

**Question.** Two runs have 300 attempts each. The first has 270 eligible draws and 216 selected. The second has 90 eligible draws and 72 selected. Compute the conditional frequencies and explain the difference in reporting.

**Solution.** Both frequencies are 0.80. The eligible fractions are 0.90 and 0.30. The first meets the default fraction and count requirements, while the second meets neither. The second descriptive frequency may still be displayed with the insufficiency flag, but percentile limits are suppressed. Its 72 selected draws are not divided by 300 and labeled an ordinary selection frequency; most draws lack a meaningful axis decision.

## V26-03 | Intermediate {#v26-03}

**Question.** A common set contains 100 draws with 10 neither, 20 first only, 40 second only and 30 both. Find the any and all frequencies, and explain why the product of the marginals is not valid.

**Solution.** The any frequency is 90/100 and the all frequency is 30/100. The marginals on that same set are 0.50 and 0.70. Their product is 0.35, not 0.30, because the decision indicators are not independent. The counts arise from the same fitted multivariate geometry. If additional draws are eligible for just one axis, use the common set for these calculations, not the larger marginal denominator.

## V26-04 | Advanced {#v26-04}

**Question.** Can a standardized variable pass the all rule on three orthogonal eigenaxes at cutoff 0.70?

**Solution.** No. Each squared absolute correlation would have to exceed 0.49. Their sum would then exceed 1.47, whereas a variable's squared correlations with orthogonal standardized scores sum to at most one. This geometric impossibility is distinct from failure due to small sample size or an ineligible axis. The all-axis rule is not a sensible universal requirement for retaining a variable.

## V26-05 | Advanced {#v26-05}

**Question.** An analysis reports a frequency of one in 30 eligible draws, with a plug-in Monte Carlo standard error of zero. Is the decision certain? What if the reference eigengap fails the eligibility rule for every draw?

**Solution.** The zero plug-in standard error at an endpoint does not establish certainty; a rare nonselection event may not appear in a finite simulation. The eligible count and total attempts must be reported, and the default minimum count of 100 is not met. If the reference gap fails for every draw, the denominator is zero and the frequency is undefined rather than one or zero. The analyst should consider a scientifically appropriate subspace target and report the ambiguity explicitly.


# V27 | Hierarchical clustering and geometry of distances {#v27}

**Theme:** Clustering and validation.

**Primary API topics:** `pca_cluster`, `pca_cluster_boundary`, `pca_cluster_labels`, `pca_cluster_hierarchical`.

## V27-01 | Intermediate {#v27-01}

**Question.** Two standardized rows differ by coordinates $(3,4,12)$ in a full orthonormal basis. What is the Euclidean distance when the first two directions are retained? What is lost, and what claim cannot be made from the reduced plot?

**Solution.** The full squared distance is $9+16+144=169$, so the full distance is 13. The two-axis squared distance is 25 and the plotted distance is 5. The omitted squared distance is 144, which represents 85.2 percent of this pair's original squared distance. The fraction is specific to the pair; it is not the explained variance percentage of the fitted dataset. The two rows may appear close on the plot even though they differ substantially in the omitted direction. A statement that they are similar in all measured traits is therefore unjustified. Compare pairwise full and reduced distances or show the third axis when it represents a scientifically important trait contrast.

## V27-02 | Intermediate {#v27-02}

**Question.** Group A has two observations with centroid 1; group B has three with centroid 6. In one Euclidean dimension, calculate the increase of within-group sum of squares if they merge. Does the existing within-group scatter enter the increase?

**Solution.** The coefficient is $2(3)/(2+3)=6/5$. The centroid separation is 5 and its square is 25, so the increase is 30. The existing within-group sums of squares cancel from the increment; they still contribute to the new total within-group inertia. Under the SciPy Ward height convention, the height is $\sqrt{2(30)}\approx7.746$. This illustrates why a merge between large groups may have a substantial Ward height even if their centroid separation is not large. It also explains why a numerical tree height cannot be interpreted simply as the distance between centroid coordinates.

## V27-03 | Intermediate {#v27-03}

**Question.** Suppose A has two points, B has six, and their average-linkage distances to C are 3 and 7 respectively. Calculate the UPGMA and WPGMA updates after merging A and B.

**Solution.** The UPGMA update weights by size, giving $(2\cdot3+6\cdot7)/8=6$. WPGMA assigns equal weights to the predecessor clusters, giving $(3+7)/2=5$. If another candidate merge has dissimilarity 5.5, the two rules can prefer different next merges. The example assumes the original distances are the appropriate predecessor dissimilarities for each rule. An identical first merge does not establish agreement later in the tree. Always record the precise linkage name rather than simply writing "average method."

## V27-04 | Intermediate {#v27-04}

**Question.** The labels for six observations under two fitted cuts are $(1,1,2,2,3,3)$ and $(7,7,4,4,9,9)$. Are these two cuts different? Could their original trees differ?

**Solution.** Each unordered pair has the same co-membership decision in both cuts. Therefore the two partitions are identical, despite different integer codes, and the adjusted Rand index is one. The trees can still differ below or above the cut, including the order of within-group merges or subsequent joins. Compare merge matrices and heights for tree equivalence after resolving leaf conventions; compare pair membership for cut equivalence. A report that calculates the percentage of equal numerical labels without matching them would incorrectly conclude that no observations agree.

## V27-05 | Intermediate {#v27-05}

**Question.** A trial has 50 treatments in eight blocks and three repeated readings of each plot. The intended target is treatment response. Would clustering all 1,200 readings solve the same question as clustering 50 estimated means? Calculate the condensed distance storage for 1,200 rows and for 50 rows.

**Solution.** There are $1200\cdot1199/2=719400$ distances, requiring 5,755,200 bytes at eight bytes per double. For 50 rows there are 1,225 distances, requiring 9,800 bytes. These are the vectors alone, not full workspace. The reading-level analysis weights repeatedly measured plots more heavily if readings are not balanced and may emphasize time or local effects. The treatment-profile analysis instead describes similarity of treatment response estimates. If the experiment supports a marginal treatment profile, use the corresponding design-based adjustment or explicit aggregation policy, retaining time as part of the profile if scientifically necessary. Neither approach can be chosen on memory alone. For uncertainty, resample the relevant experimental units rather than independent readings, using the design-aware bootstrap tutorial.


# V28 | Partition and density clustering with noise {#v28}

**Theme:** Clustering and validation.

**Primary API topics:** `pca_cluster_partition`, `pca_cluster_density`.

## V28-01 | Intermediate {#v28-01}

**Question.** For observations 0, 1, 2, 12, find the best one-center squared-loss solution and an absolute-distance medoid. Explain how the extreme changes each.

**Solution.** The arithmetic mean is $15/4=3.75$. Its squared loss is $14.0625+7.5625+3.0625+68.0625=92.75$. The sums of absolute distances at observed representatives 0, 1, 2 and 12 are 15, 13, 13 and 33. Either 1 or 2 is a medoid under a tied absolute-distance objective. Neither equals the mean. Removing 12 changes the mean to 1 and the unique absolute-distance medoid to 1, but removal is not justified by the calculation itself. The example demonstrates sensitivity to loss, not a universal superiority of medoids.

## V28-02 | Intermediate {#v28-02}

**Question.** In one dimension let positions be 0, 0.1, 0.2, 0.5 and 2.0, with epsilon 0.21 and minPts 3 including self. Identify cores, borders and noise.

**Solution.** The first three points all have each other within 0.21, so each has three neighbors including itself and is a core. The point 0.5 is 0.3 away from its nearest core, so it is not a border point under this radius. The point 2.0 is also isolated. There is one detected group and two noise points. Coverage is 3/5 or 0.6. Silhouette is undefined because there is only one positive group, not because its quality is zero. A code that treated the two isolated points as a second group would produce a meaningless separation diagnostic.

## V28-03 | Intermediate {#v28-03}

**Question.** Candidate A assigns 20 of 100 rows and has conditional silhouette 0.80. Candidate B assigns 90 rows and has conditional silhouette 0.45. Can A be declared better?

**Solution.** A evaluates 20 percent of the sample, while B evaluates 90 percent. The two silhouettes summarize different sets of rows. A may identify particularly dense cores but rejects 80 rows; B may accommodate more realistic boundary profiles. A comparison requires a decision criterion for rejection and possibly a matched-row diagnostic. If the scientific goal is screening rather than full classification, a reject option can be valuable, but it is necessary to report the rejected rows and investigate their relevance. A higher conditional silhouette alone does not establish superiority.

## V28-04 | Advanced {#v28-04}

**Question.** Multiply all score coordinates by three. What happens to k-means WSS, the optimal labels, and a DBSCAN radius that reproduces the same neighborhoods?

**Solution.** Each squared distance is multiplied by nine, so every candidate partition has nine times its former WSS. Its global minimizers are unchanged, apart from algorithmic ties or numerical effects. DBSCAN needs radius three times the original, while minPts is unchanged. The scaled neighborhood graph is identical in exact arithmetic. Multiplying each coordinate by a different factor does not permit this simple adjustment; it changes direction-specific distances. This is why numerical radius values should be interpreted in the reported score geometry, not transferred blindly across analyses.

## V28-05 | Advanced {#v28-05}

**Question.** Suppose 5 of 1,000 rows form a small distinctive group. A simple random subsample of 50 without replacement is drawn. Write the probability that it contains no rare row and explain its practical implication.

**Solution.** The probability is $\binom{995}{50}/\binom{1000}{50}$, approximately 0.77. A single sample can therefore omit the rare group quite often. Several independent subsamples lower the chance of missing it every time, but do not guarantee that a medoid is ultimately assigned to it. The full objective might favor representing the much larger group. Record sample settings and inspect rare profiles separately; a computational approximation may be unsuitable if preservation of rare types is central to the question.


# V29 | Gaussian mixtures and fuzzy membership {#v29}

**Theme:** Clustering and validation.

**Primary API topics:** `pca_cluster_probabilistic`, `pca_cluster_fuzzy`.

## V29-01 | Intermediate {#v29-01}

**Question.** Two components have weights 0.7 and 0.3. Their fitted densities at one row are 0.02 and 0.05. Calculate the responsibilities.

**Solution.** The weighted densities are 0.014 and 0.015, so their sum is 0.029. Responsibilities are 0.014/0.029, about 0.483, and 0.015/0.029, about 0.517. The larger density of component two offsets its smaller mixing weight. Maximum membership assigns the row to component two, but the margin is only about 0.034. The row is close to the classification boundary under this fitted model. These conditional responsibilities are not confidence intervals for the mixing weights and do not prove that the underlying biological type is known.

## V29-02 | Intermediate {#v29-02}

**Question.** A row is at distances 1 and 3 from two fixed centers, with m=2. Compute its memberships and compare with m=3.

**Solution.** For m=2 the unnormalized weights are $1^{-2}=1$ and $3^{-2}=1/9$, giving memberships 0.9 and 0.1. For m=3 the exponent becomes -1, giving weights 1 and 1/3 and memberships 0.75 and 0.25. Larger m flattens the degrees for fixed centers. In a refitted model the centers may change too, so the observed sensitivity includes both effects. There is no likelihood or Gaussian component covariance in this calculation.

## V29-03 | Intermediate {#v29-03}

**Question.** Compare the membership rows (0.6,0.4,0) and (0.6,0.2,0.2).

**Solution.** Both have ambiguity 0.4. The margins are 0.2 and 0.4. With the convention $0\log0=0$, their entropies in natural units are about 0.673 and 0.950. Dividing by $\log3$ gives approximately 0.613 and 0.865. The second row has a more evenly distributed residual mass even though the gap between its two largest values is larger. The indicators answer distinct questions. A report should not assume that a larger margin always implies smaller entropy when there are more than two groups.

## V29-04 | Intermediate {#v29-04}

**Question.** For four rows let memberships be (0.55,0.1,0.35), (0.6,0.1,0.3), (0.1,0.55,0.35) and (0.1,0.6,0.3). Find soft mass and hard counts.

**Solution.** The component masses are 1.35, 1.35 and 1.30, summing to four. The hard counts are 2, 2 and 0. All three columns have positive mass, but the third never wins a maximum-membership decision. Model count is three and observed hard count is two. A validation metric for the maximum-membership partition therefore sees two hard groups. Do not remove the third component solely on the basis of hard count without examining model fit and the original scientific purpose.

## V29-05 | Intermediate {#v29-05}

**Question.** Two models on the same 100 rows have log likelihoods -300 and -290, with 8 and 16 free parameters respectively. Compute BIC under the maximizing convention.

**Solution.** For model one, BIC is $-600-8\log100\approx-636.84$. For model two it is $-580-16\log100\approx-653.68$. The first is preferred by the criterion despite the second having the higher likelihood. A minimizing-sign implementation would return the negatives and still prefer the first. The comparison presupposes identical observation sets and response space. The asymptotic BIC interpretation can be complicated for mixtures with boundary weights or singular covariance, so the numerical selection is not a guarantee of recovering the true biological groups.


# V30 | Cluster validation and candidate comparison {#v30}

**Theme:** Clustering and validation.

**Primary API topics:** `pca_cluster_compare`, `pca_cluster_evaluate`, `pca_cluster_report`, `pca_cluster_validate`, `pca_cluster_grid`.

## V30-01 | Intermediate {#v30-01}

**Question.** A plot has mean distance 2 to other members of its own group and mean distances 5 and 3 to two other groups. Calculate its width.

**Solution.** The nearest alternative by mean distance has b=3, not 5. The width is $(3-2)/3=1/3$. If its own mean distance were 4 with alternatives unchanged, the width would be $(3-4)/4=-0.25$. A negative value is a flag to inspect this plot, not automatically an error in assignment. The fitted algorithm may use a different objective; a legitimate boundary profile can have negative width.

## V30-02 | Intermediate {#v30-02}

**Question.** Suppose n=20, k=3, within sum of squares 12 and total sum of squares 60. Compute CH.

**Solution.** Between inertia is 48. The numerator is 48/2=24 and denominator 12/17, so CH is 34. This is not an F test with 2 and 17 degrees of freedom because group membership was estimated from the data. If n or k changes, CH changes even if a raw ratio B/W remains the same. Report its definition and sample geometry.

## V30-03 | Intermediate {#v30-03}

**Question.** Compare partitions A=(1,1,2,2) and B=(1,2,1,2).

**Solution.** The 2 by 2 contingency table has all four cells equal to one. Thus C=0, the row and column pair totals are both 2, and M=6. The expected common positive pairs under the fixed-marginal model are 4/6. The denominator is 2-4/6=4/3. The ARI is $(-2/3)/(4/3)=-0.5$. The negative value is valid. Renaming B's labels cannot change these counts. Agreement is not the fraction of identical integer labels.

## V30-04 | Intermediate {#v30-04}

**Question.** Partition A has two equally sized groups and partition B splits each into two equally sized subgroups, with no crossing. Find VI.

**Solution.** A has entropy $\log2$, B has entropy $\log4$, and knowing B determines A. Mutual information is therefore $\log2$. VI is $\log4-\log2=\log2$, approximately 0.693 natural units. The partitions are not identical even though B perfectly refines A. This illustrates why a comparison can detect changes in resolution without interpreting them as misclassification. It is only defined here on the same original rows.

## V30-05 | Intermediate {#v30-05}

**Question.** For k=1,2,3 the observed Gap values are 0.10, 0.50, 0.54 and the standard errors for k=2 and 3 are 0.06 and 0.08. Which k is selected by the smallest-k one-SE rule?

**Solution.** For k=1 compare 0.10 with $0.50-0.06=0.44$; the criterion fails. For k=2 compare 0.50 with $0.54-0.08=0.46$; it succeeds, so k=2 is selected. The maximum Gap itself occurs at k=3, but the rule intentionally favors the simpler adequate resolution under this reference. It does not supply a p value and its result depends on the null simulation and Monte Carlo settings.


# V31 | Bootstrap clustering stability and coassociation {#v31}

**Theme:** Clustering and validation.

**Primary API topics:** `pca_cluster_stability`, `pca_boot_cluster`, `pca_cluster_consensus`.

## V31-01 | Intermediate {#v31-01}

**Question.** Let rows A, B, C, D have labels across three attempts as A=(1,1,2), B=(1,2,2), C=(2,2,1), D=(0,1,NA). Find the coassociation of A and B, and A and D.

**Solution.** A and B are jointly grouped in all three attempts and together in attempts one and three, giving 2/3. A and D are jointly grouped only in the second attempt and together then, giving one with support one. Noise in the first attempt and absence in the third do not contribute to the grouped denominator. Under a minimum support of two, A and D is missing rather than one. This contrast shows why a consensus matrix must be read alongside its support matrix.

## V31-02 | Intermediate {#v31-02}

**Question.** An observation appears three times in a resample with labels 2,2,3. Its partner appears once with label 2. How does this attempt enter pair counts?

**Solution.** Both original rows are present, so the sampled pair count increases by one. The first original row has conflicting assignments and its label is unavailable. Thus the jointly available, grouped and coassigned counts do not increase. Selecting the majority label would define a different mapping policy; the package deliberately avoids it. Retain the conflict in the ledger rather than treating it as a negative agreement. If all three copies had label 2, the pair would contribute one to each count, not three, because the consensus estimand concerns pairs of original identities.

## V31-03 | Intermediate {#v31-03}

**Question.** A reference group has available rows A,B,C,D in one attempt. The candidate groups are {A,B,E} and {C,F}; D is labeled noise. Calculate best Jaccard.

**Solution.** For the first candidate the intersection is {A,B}, size two, and union {A,B,C,D,E}, size five, giving 0.4. The second has intersection {C}, size one, and union {A,B,C,D,F}, size five, giving 0.2. The best value is 0.4. D is available but noise and therefore remains in the reference subset, lowering overlap. If D had been absent, the first union would have size four and the ratio would be 0.5. Availability and noise are distinct states.

## V31-04 | Advanced {#v31-04}

**Question.** For n=100 iid rows and B=200 attempts with complete grouping and no conflicts, approximate the expected number of attempts in which two given rows both occur.

**Solution.** The joint inclusion probability is $1-2(99/100)^{100}+(98/100)^{100}$, approximately 0.401. The expected count is about 80, not 200. Actual counts fluctuate. If a pair is grouped in only 40 of those jointly sampled attempts due to noise, the coassociation denominator is 40. A conditional estimate based on 40 observations has greater Monte Carlo variation than one based on 80, even if both fractions are numerically equal. This is one reason to report support and to increase attempts for precise pair-level summaries.

## V31-05 | Advanced {#v31-05}

**Question.** A row has two eligible reference peers. Their coassigned counts and grouped counts are (9,10) and (2,20). Compare the mean pairwise consensus with the pooled estimate.

**Solution.** The pairwise fractions are 0.9 and 0.1; their unweighted mean is 0.5. The pooled estimate is $(9+2)/(10+20)=11/30\approx0.367$. The package uses the pooled count definition for membership stability. It weights the more frequently eligible pair more heavily. Neither quantity is a posterior membership probability. A singleton group has no peer and the estimate is undefined. A scientific report should state which definition is used.


# V32 | Scientific figures for experimental scores {#v32}

**Theme:** Scientific graphics and applications.

**Primary API topics:** `pca_experiment_plot_data`, `pca_plot_experiment`, `pca_plot_experiment_compare`.

## V32-01 | Intermediate {#v32-01}

**Question.** A complete trial has eight treatments, five plots per treatment, and twelve responses. The first two individual PCs explain 58% and the first two mean-profile PCs explain 81%. Which analysis has forty active rows? What is the maximal rank for the centered means PCA? Can the greater fraction establish better treatment discrimination?

**Solution.** The individual solution has forty rows. The mean solution has eight, and its centered rank cannot exceed seven or the number of nonconstant independent response columns. The fractions refer to different matrices, so comparing their magnitudes as measures of inferential performance is invalid. If discrimination is the goal, design a validation exercise with held-out units or appropriate inferential contrasts. A plot of eight diamonds and forty supplementary circles can communicate treatment profiles, provided the caption specifies that only the diamonds determined the eigenvectors.

## V32-02 | Intermediate {#v32-02}

**Question.** Suppose two rows are $(2,4)$ and $(6,8)$. With fixed center $(1,2)$, scale $(2,2)$, and first direction $(1,1)/\sqrt{2}$, calculate the two scores and the projected mean.

**Solution.** The standardized rows are $(0.5,1)$ and $(2.5,3)$, so the scores are $1.5/\sqrt{2}$ and $5.5/\sqrt{2}$. Their mean is $3.5/\sqrt{2}$. The raw mean is $(4,6)$, standardized to $(1.5,2)$, giving the same score. The result follows from linearity of the fixed affine map and fails in general when nonlinear transformation is inserted before centering. It also assumes the same group weights are used in both averages.

## V32-03 | Intermediate {#v32-03}

**Question.** A treatment has only three displayed scores, $(0,0)$, $(1,1)$ and $(2,2)$. Should an ellipse be drawn? Would jittering the scores solve the statistical issue?

**Solution.** Their centered two-dimensional covariance is rank one; no nondegenerate ellipse exists. A convex hull has zero area. Jitter may help display exactly overlapping points when clearly labeled, but it must not be used to estimate covariance or construct a false region. Draw the points and report the region as unavailable. Inspect `region_audit` and the underlying input identities. The remedy is not to generate unobserved variation.

## V32-04 | Advanced {#v32-04}

**Question.** In an incomplete-block experiment, the researcher wants to connect each observed plot to its fitted treatment marginal mean and label the line a model residual. Is that correct?

**Solution.** No. The segment in a frozen PCA plane compares a raw supplementary observation with a projected adjusted profile. The fitted residual for the plot would be the observed response minus its model prediction at its actual block and covariate settings, possibly transformed in a specifically defined reference geometry. The distance to the marginal profile has a different interpretation. Label the line as a profile link; use model residuals from the appropriate model for residual diagnosis.

## V32-05 | Advanced {#v32-05}

**Question.** Four plots are each measured at days 0, 20 and 40. One plot is missing its day-20 record. How many observed-time segments should be plotted if successive observed occasions are connected? What should happen if a second day-40 measurement is present under the same plot identifier?

**Solution.** The three complete plots contribute six segments, and the incomplete one contributes one, totaling seven. Its segment spans days 0 to 40 and must not be treated as interpolation or a measured intermediate state. The duplicate time key must be resolved according to the measurement design. If the rows are technical replicates, aggregate only under a justified policy and preserve the raw records. If they are different experimental units, restore the correct unit identifier rather than inventing a different time.


# V33 | Cluster figures, membership and consensus maps {#v33}

**Theme:** Scientific graphics and applications.

**Primary API topics:** `pca_cluster_plot_data`, `pca_plot_cluster`, `pca_plot_cluster_compare`.

## V33-01 | Intermediate {#v33-01}

**Question.** Two observations have equal PC1 and PC2 scores, while their PC3 scores differ by three. What distance is visible in the two-dimensional panel? What is their Euclidean distance in a three-component clustering space if other retained dimensions coincide?

**Solution.** The displayed distance is zero, while the three-dimensional distance is three. The overlap does not show that the stored clustering was wrong. If PC3 was used to fit the groups, explain the omitted dimension, provide a projection using PC3 or an interactive view, and evaluate silhouette widths in the original fitting geometry.

## V33-02 | Intermediate {#v33-02}

**Question.** A row has mean distance 1.2 to members of its own cluster and mean distances 0.9 and 2.0 to the two alternative groups. Find its silhouette and explain its meaning.

**Solution.** The nearest alternative mean is 0.9, so the silhouette is $(0.9-1.2)/1.2=-0.25$. The row is on average closer to an alternative cluster. This diagnostic invites investigation; it does not establish an erroneous observation or justify reassignment without considering the objective of the fitted algorithm.

## V33-03 | Intermediate {#v33-03}

**Question.** Two density settings group 28 and 69 of 80 original rows. Their conditional silhouettes are 0.65 and 0.50. Which is universally better?

**Solution.** Neither. Coverage is 35% and 86.25%. The first describes a smaller set of assigned rows with higher conditional cohesion and separation. If the intended target is a complete classification, it leaves many rows unresolved. If the goal is identification of dense cores, it may be useful. Both coverage and silhouette should be shown together, with the fitting parameters and noise retained in the score panel.

## V33-04 | Intermediate {#v33-04}

**Question.** For a pair of rows, there are 100 attempts; both appear in 42, both have valid non-noise labels in 30, and they coassign in 18. Calculate coassociation and explain what to display if the minimum support is 35.

**Solution.** Conditional coassociation is $18/30=0.60$. The support count is 30. Because 30 is below 35, display the consensus value as unavailable and preserve the support count in the support panel. Dividing by 100 would answer a different question; dividing by 42 would treat unavailable or ungrouped cases as evidence against coassociation. Neither substitutes for the documented conditional quantity.

## V33-05 | Advanced {#v33-05}

**Question.** In three draws, A and B receive labels (1,1), (2,2) and (1,0), where zero is noise. Compute their coassociation. Does changing label 2 to label 7 in the second draw affect it?

**Solution.** The first two draws are jointly grouped and coassigned; the third is excluded from the grouped-pair denominator. Coassociation is 2/2=1, with support two. Changing the nominal label in one draw leaves the result unchanged. This small example illustrates why coassociation can avoid label matching for pairwise summaries and why a support matrix remains necessary. With a minimum of three, the consensus cell would be unavailable.


# V34 | Contribution, communality and ranking figures {#v34}

**Theme:** Scientific graphics and applications.

**Primary API topics:** `pca_variable_plot_data`, `pca_plot_variable`, `pca_plot_variable_compare`.

## V34-01 | Intermediate {#v34-01}

**Question.** A standardized PCA axis has eigenvalue 2.25 and one variable has eigenvector coefficient -0.40. Find the correlation loading, contribution and squared correlation.

**Solution.** The correlation is $1.5(-0.40)=-0.60$. Contribution is $100(0.40)^2=16\%$. Squared correlation is $0.36$. The negative sign denotes direction relative to the chosen axis orientation; the contribution is nonnegative. The component represents 36% of the variable's standardized variance, not 16%. These two percentages answer different questions. The calculation requires the correlation PCA geometry.

## V34-02 | Intermediate {#v34-02}

**Question.** Twenty variables contribute to PC1. A variable's contribution is 6%. What is the equal-share reference and can the observed excess be called significant?

**Solution.** The reference is 100/20=5%. The observed contribution is one percentage point above that line. This is descriptive, not a p-value or calibrated selection rule. To quantify uncertainty, use a justified resampling or inferential procedure with an explicit estimand, and report its assumptions and limitations. Do not replace a scientific interpretation by a universal threshold on contribution.

## V34-03 | Intermediate {#v34-03}

**Question.** A variable has correlations 0.6 and -0.7 with the first two orthogonal standardized PCA scores. Calculate its two-axis communality. If another variable has correlation 0.8 with PC1 and zero with PC2, which is better represented by the two-axis subspace?

**Solution.** The first communality is $0.36+0.49=0.85$. The second is $0.64$. The first is better represented by the two-dimensional subspace even though its first-axis association is smaller in magnitude. No conclusion about predictive relevance follows without external evidence. A plot of first-axis contribution alone would omit this distinction.

## V34-04 | Intermediate {#v34-04}

**Question.** A bootstrap has 250 attempts, 235 successful fits and 180 eligible aligned PC2 directions. Minimum eligible count is 100, and minimum fraction is 0.80. What should the graphic show?

**Solution.** There are enough draws by count, but the eligible fraction is 180/250=0.72, below the required 0.80. The summary is insufficient under the specified gate. The observed contribution can still be displayed, with an explicit insufficient-support indication and no interval presented as available. The fraction conditional on successful fits, 180/235, is not the gate's denominator. Report both kinds of diagnostic if useful, but do not exchange them.

## V34-05 | Intermediate {#v34-05}

**Question.** A and B correlate at -0.96, B and C at 0.94, and A and C at -0.70. Can all three belong to one complete-linkage group requiring absolute correlation at least 0.90?

**Solution.** No. The A–C pair fails the threshold, regardless of the other two relationships. Complete linkage considers the largest dissimilarity between groups, so the three-variable cluster cannot satisfy the stated pairwise requirement. The appropriate representative, if any, still requires a scientific decision. Preserve the signed correlations and show how the grouping was obtained.


# V35 | Ovalles-Collins graphics and selection trajectories {#v35}

**Theme:** Scientific graphics and applications.

**Primary API topics:** `pca_oc_plot_data`, `pca_plot_oc`, `pca_plot_oc_compare`.

## V35-01 | Intermediate {#v35-01}

**Question.** An axis has eigenvalue 4 and a variable has coefficient -0.28. At $c=0.50$, calculate the threshold in coefficient, percent contribution and absolute correlation units. Does the variable pass?

**Solution.** The coefficient threshold is $0.50/2=0.25$. The contribution threshold is $100(0.25)^2=6.25\%$, and the correlation threshold is 0.50. The observed coefficient magnitude is 0.28, contribution is 7.84% and absolute correlation is 0.56. Each equivalent form passes. At $c=0.60$ the absolute correlation does not pass; the coefficient threshold becomes 0.30. The negative loading sign describes orientation, not failure of the magnitude criterion.

## V35-02 | Intermediate {#v35-02}

**Question.** A variable has absolute correlation exactly 0.60 and the cutoff is 0.60. A plot rounds both values to two decimals. What is the decision?

**Solution.** Under the strict mathematical rule equality is not selected. In floating-point computation a rounded label alone cannot establish exact equality. Use the stored selection and near-boundary diagnostic computed from full-precision values; the tolerance does not change the strict comparison. If displayed precision obscures the distinction, report more digits or explicitly label the point as near the boundary.

## V35-03 | Intermediate {#v35-03}

**Question.** A variable has absolute correlation 0.64. On a grid from 0.50 to 0.70 in steps of 0.01, how many cutoffs pass under exact arithmetic? What is its continuous persistence?

**Solution.** Cutoffs 0.50 through 0.63 pass, giving fourteen of twenty-one grid values, about 0.667. Continuous persistence is $(0.64-0.50)/0.20=0.70$. The distinction reflects the finite grid and strict inequality. Neither number is an estimate of sampling probability. Use the trajectory plot if the exact transition is important.

## V35-04 | Intermediate {#v35-04}

**Question.** Of 500 attempts, 430 yield a valid fit, 300 are eligible for PC1, and 255 select the variable. Calculate selection frequency and eligibility fraction. Does the minimum fraction 0.80 hold?

**Solution.** Selection frequency is $255/300=0.85$. Eligibility is $300/500=0.60$, which fails the 0.80 gate. The frequency is conditional on the eligible directions and must carry an insufficient-support indicator under this setting. Reporting 255/500=0.51 instead would mix selection with failed or ineligible attempts. The correct response is to investigate the axis diagnostics and report the limitation, not to choose the more appealing denominator.

## V35-05 | Intermediate {#v35-05}

**Question.** The absolute correlations on three mutually orthogonal PCs are claimed to be 0.65, 0.66 and 0.68 for the same standardized variable. Can those numbers arise from the required classical correlation PCA geometry?

**Solution.** Their squared sum is $0.4225+0.4356+0.4624=1.3205$, which exceeds one. They cannot all be valid correlations with orthogonal standardized scores in this geometry. Check whether the quantities are actually eigenvector coefficients, correlations with nonorthogonal rotated directions, or values from different fits. A plotting function cannot repair inconsistent inputs by normalizing them silently. The audit must establish the metric's identity before applying the rule.


# V36 | Interactive three-dimensional PCA and projections {#v36}

**Theme:** Scientific graphics and applications.

**Primary API topics:** `pca_3d_data`, `pca_plot_3d`, `pca_plot_3d_static`.

## V36-01 | Intermediate {#v36-01}

**Question.** Three treatment mean profiles each contain 12 traits. A colleague asks for three informative axes and argues that the number of traits permits them. What is the maximum centered rank? What is the appropriate representation?

**Solution.** Centering imposes a sum-to-zero constraint on each column. Therefore the row space has dimension at most $3-1=2$, independently of the number of traits. A third singular value must be zero up to numerical roundoff. Use the two informative axes, after checking actual rank, and explain why three-dimensional rendering is not appropriate. The independent rank figure provides a numerical example of this constraint. Adding original repetitions changes the analysis unit and cannot be treated as a purely graphical remedy.

## V36-02 | Intermediate {#v36-02}

**Question.** Two score rows are $(1,2,0)$ and $(1,2,4)$. Calculate the distance in the PC1-PC2 panel and the three-dimensional distance. Would assigning them to different clusters be incompatible with the panel?

**Solution.** The first two coordinate differences are zero, so the planar distance is zero. The third difference is four, so the full displayed distance is four. Different cluster assignments are entirely possible. A cluster algorithm may also use further coordinates not displayed. A projection is not an injective map for general point clouds and cannot by itself invalidate a partition.

## V36-03 | Intermediate {#v36-03}

**Question.** A processed observation has scores $(2,-1,0.5)$ and a variable has eigenvector entries $(0.4,0.1,-0.2)$. Its ray is displayed with multiplier three. Calculate the reconstructed contribution of these axes and the displayed inner product.

**Solution.** The processed reconstruction is $2(0.4)-0.1-0.5(0.2)=0.6$. Multiplication of the ray by three produces $(1.2,0.3,-0.6)$ and the inner product becomes 1.8. Divide by the recorded multiplier to recover 0.6. Neither 1.8 nor 0.6 is a correlation coefficient. The latter is a reconstructed processed measurement on the selected subspace.

## V36-04 | Advanced {#v36-04}

**Question.** A bootstrap analyst obtains almost identical two-dimensional subspaces but individual PC1 and PC2 directions switch between fits. Is it appropriate to align a rotated two-dimensional basis and call the resulting axes independent principal components?

**Solution.** No. The aligned basis may be appropriate for comparing the joint subspace, but an arbitrary rotation of two unequal-eigenvalue directions does not preserve diagonal score covariance. If the eigenvalues tie, the directions are not uniquely identifiable. Report principal angles or projector distances for the joint subspace and be cautious about axis-specific estimates. Rotating a camera is unrelated to the statistical alignment of eigenvectors.

## V36-05 | Advanced {#v36-05}

**Question.** A figure was clustered on four PCs, visualized on three, and then exported with a cube aspect. A reviewer asks for evidence that group distances are preserved. Which checks are sufficient?

**Solution.** Retain the full input distance table or recompute it from the four stored columns and confirm the original assignments are unchanged. Compare it with distances in the three selected columns and quantify the lost fourth-coordinate contribution. The square root of the sum of squared coordinate differences gives the correct distance in each geometry. The cube screen distances are not a measure of either. Provide equal-unit orthogonal projections and, if relevant, a separate validation of the clustering in the full fitted input. The figure alone cannot certify the distance claim.


# V37 | Editorial styles, export and graphical audit {#v37}

**Theme:** Scientific graphics and applications.

**Primary API topics:** `pca_plot`, `pca_export_plot`, `pca_theme_publication`, `pca_tour`, `pca_tour_compare`, `pca_plot_style`, `pca_plot_palette`, `pca_style_plot`, `pca_export_figure`, `pca_export_batch`, `pca_graphic_audit`.

## V37-01 | Foundation {#v37-01}

**Question.** Compute the requested dimensions for an 85 by 65 mm PNG at 600 dpi. How would the pixel count change at 1200 dpi?

**Solution.** The dimensions are $\operatorname{round}(85\times600/25.4)=2008$ and $\operatorname{round}(65\times600/25.4)=1535$. The pixel count is 3,082,280. At 1200 dpi the expected dimensions are 4016 by 3071, or 12,333,136 pixels. The ratio is close to four, with small rounding differences. These are requested dimensions, not measured peak RAM. The figure's physical size remains 85 by 65 mm.

## V37-02 | Foundation {#v37-02}

**Question.** A 180 by 120 mm figure is exported with nominal 11-point text, then placed at 90 mm width in a manuscript. Assuming uniform scaling, what is its nominal effective text size?

**Solution.** The linear scale factor is $90/180=0.5$. The nominal effective size becomes 5.5 points. Even if the original artwork was readable, the reduced text may not be. Design a single-column version at the actual target size with a suitable font size. Do not merely rely on the original manifest. The appropriate layout may have fewer panels or a different legend arrangement.

## V37-03 | Intermediate {#v37-03}

**Question.** A raster export has a correct header and requested dimensions. A colleague asserts that all labels are readable and that the figure is accessible. Is the inference valid?

**Solution.** No. The automated header and dimension checks establish only a limited property of the file. Open the complete image, inspect the labels at publication size, compare color and grayscale versions, and check the correspondence between legend and data. A color-vision simulation may be useful but does not certify readability for every reader. Include redundant encodings when possible and retain the data table.

## V37-04 | Intermediate {#v37-04}

**Question.** Three export requests are made; one PDF already exists, one new PNG is accepted, and an SVG fails because Cairo is unavailable. How should the result be recorded?

**Solution.** Record three attempts, one successful new file, and two failures with different reasons. Do not delete or overwrite the existing PDF to force a success. Preserve it as previous evidence and choose a new path if a replacement is necessary. For the SVG, install or use an appropriate device in a controlled environment, or provide an accepted alternative format. A batch ledger should preserve the distinction; there is no reason to describe the full batch as validated.

## V37-05 | Intermediate {#v37-05}

**Question.** The author has a color plot of five treatment clusters. T3 is absent in a second panel, and the automatic palette assigns T4 the original T3 color. What correction is scientifically important?

**Solution.** Define the category universe once and maintain the mapping across panels, including absent categories when needed. Add direct labels or distinct point symbols. A reader must not infer that the same color indicates a different treatment in a related panel. This correction changes presentation only; the cluster assignments and score geometry must remain unchanged. If color instead encodes membership strength, preserve the numeric scale and its legend rather than applying this categorical solution.


# V38 | Explorer and interactive agronomy laboratory {#v38}

**Theme:** Scientific graphics and applications.

**Primary API topics:** `pca_teach_app`, `pca_explorer_analyze`, `pca_explorer_app`, `pca_teach_lab_data`, `pca_teach_lab_app`.

## V38-01 | Foundation {#v38-01}

**Question.** A CSV contains columns named plot, treatment, block, yield and nitrogen. The plot number is an integer and the block label can also be converted to an integer. Which columns should enter the response matrix for a PCA of agronomic measurements?

**Solution.** Select yield and nitrogen as the active responses, provided those are the scientific targets. Use plot as a unique identity and treatment and block as metadata. A numeric identifier does not represent a quantitative biological trait. Including it can introduce arbitrary structure into the covariance matrix. Record the units and preprocessing of the two true responses. A centered two-variable analysis cannot support three informative axes.

## V38-02 | Intermediate {#v38-02}

**Question.** Why does converting yield from tonnes per hectare to kilograms per hectare leave correlation PCA unchanged but alter covariance PCA?

**Solution.** Let the converted variable be $y'=1000y$. Its centered values and sample standard deviation both multiply by one thousand. Their ratio is unchanged. Therefore the standardized column remains the same and the sample correlation matrix is invariant. In covariance PCA the yield variance multiplies by one million and the associated covariances by one thousand. Unless the original geometry is specially structured, the eigensystem changes. The independent spectrum figure shows the effect for the constructed example.

## V38-03 | Intermediate {#v38-03}

**Question.** For a two-variable standardized covariance matrix with correlation 0.6, compute the Rayleigh quotient in direction $(1,1)/\sqrt{2}$ and in direction $(1,-1)/\sqrt{2}$.

**Solution.** The covariance matrix has diagonal entries one and off-diagonal entries 0.6. The variance in the first direction is $(1+1+2(0.6))/2=1.6$. The second is $(1+1-2(0.6))/2=0.4$. The first direction is a maximum and the second a minimum over unit vectors. The sum of the two eigenvalues is the total standardized variance of two. The result concerns the chosen plane, not the entire covariance matrix of a larger dataset.

## V38-04 | Intermediate {#v38-04}

**Question.** The user changes the number of clusters from three to four in the Explorer but does not run a new analysis. The old partition remains displayed. Which result should be exported?

**Solution.** The currently committed snapshot remains the scientific source of the displayed result. Exporting it should preserve the three-cluster settings. If four clusters are intended, explicitly run the analysis again and verify the new committed settings and stage ledger. Draft controls are not evidence that a new estimate has been produced. If the new analysis fails, inspect the failure and do not describe the result as a successful four-cluster analysis.

## V38-05 | Intermediate {#v38-05}

**Question.** A teaching bootstrap produces a selection frequency of 0.8 among eligible attempts. Does this establish an 80% probability that the trait is truly important?

**Solution.** No. The frequency concerns a specified criterion, dataset, resampling plan and alignment eligibility rule. It is an empirical fraction among a documented set of eligible attempts, not a posterior probability or a test of significance. Report the denominator, failures, cutoff and uncertainty about the target direction. In a classroom demonstration with few attempts, the simulation variability is especially important. Agronomic importance also requires substantive evidence about the trait, not merely a loading magnitude.


# V39 | Reproducible reports and benchmark evidence {#v39}

**Theme:** Scientific graphics and applications.

**Primary API topics:** `pca_compare`, `pca_table`, `pca_report`, `pca_export_table`, `pca_simulate`, `pca_example_agronomy`, `pca_capabilities`, `pca_report_data`, `pca_report_render`.

## V39-01 | Intermediate {#v39-01}

**Question.** A simulation produces 120 datasets, emits 114 intervals and covers the truth in 113. Calculate emission, conditional coverage and joint emission and coverage.

**Solution.** Emission is $114/120=0.95$. Conditional coverage is $113/114\approx0.99123$. Joint emission and coverage is $113/120\approx0.94167$. Their product identity holds. The conditional result excludes the six cases with no emitted interval and must not be reported as unconditional coverage. Report both denominators and the rule used to decide whether to emit.

## V39-02 | Intermediate {#v39-02}

**Question.** How many independent datasets are needed to achieve a planning Monte Carlo standard error of at most 0.005 at a proportion of 0.95?

**Solution.** Solve $\sqrt{0.95(0.05)/M}\leq0.005$. Squaring gives $M\geq0.0475/0.000025=1900$. This is a planning calculation for a simple independent proportion. If conditional emission is below one, the number of eligible datasets can be smaller than $M$ and a larger overall simulation may be needed. The number of bootstrap attempts within each dataset is an additional choice.

## V39-03 | Intermediate {#v39-03}

**Question.** Two methods return the same leading two-dimensional projector at an exact tie but different individual eigenvectors. Is this a numerical regression?

**Solution.** Not necessarily. At an exact tie, any orthonormal basis of the tied eigenspace is valid. Compare the joint projector, relevant eigenvalues, orthogonality and reconstruction identities. Individual axis-specific quantities may differ because their directions are not identified. A benchmark that requires a particular arbitrary basis would reject legitimate implementations. A rotation is not proof of a scientific difference unless the estimand concerns an identifiable direction.

## V39-04 | Advanced {#v39-04}

**Question.** A density method groups 100 of 120 simulated rows and reports an ARI computed only on those rows. Another method groups all 120. Can the ARI values alone determine which method better recovers the full classification?

**Solution.** No. The density method's coverage is $100/120=0.8333$. The ARI applies to a different subset than the full-coverage method's ARI. Report conditional performance and coverage together, and evaluate a prespecified full-data loss or a common subset when appropriate. The treatment of noise is part of the methodological decision. Do not silently recode all noise as one coherent group.

## V39-05 | Advanced {#v39-05}

**Question.** An HTML report is rendered successfully, but its figure ledger contains one failed figure. Does the output establish that the analysis and all graphics are validated?

**Solution.** No. Rendering and analysis are separate stages. Inspect the figure failure, the analytical stage ledger, dependency availability and the underlying estimates. The successful document may still be useful as a partial report, provided its missing figure and scope are explicit. Re-render only after resolving the figure issue or intentionally omitting it with a documented rationale. Preserve the original analysis snapshot so that the correction does not change the estimates.


# Source locator

The chapter identifiers match the original vignette filenames. The inventory CSV records the precise question and solution line numbers and the source hashes are in `chapter_inventory.json`.

- [v00](#v00): v00-start-here-integrated-workflow.Rmd
- [v01](#v01): v01-foundations-eigen-svd-and-reconstruction.Rmd
- [v02](#v02): v02-classical-preprocessing-interpretation.Rmd
- [v03](#v03): v03-dimension-inference-bootstrap-stability.Rmd
- [v04](#v04): v04-diagnostics-robust-sparse-rpca.Rmd
- [v05](#v05): v05-missing-probabilistic-high-dimensional.Rmd
- [v06](#v06): v06-nonlinear-generalized-special-geometries.Rmd
- [v07](#v07): v07-structured-experimental-streaming-pca.Rmd
- [v08](#v08): v08-tours-publication-reporting.Rmd
- [v09](#v09): v09-method-choice-limitations-validation.Rmd
- [v10](#v10): v10-teaching-lab-course-sequence.Rmd
- [v11](#v11): v11-clustering.Rmd
- [v12](#v12): v12-data-contracts.Rmd
- [v13](#v13): v13-design-contracts.Rmd
- [v14](#v14): v14-observations-and-means.Rmd
- [v15](#v15): v15-adjusted-profiles.Rmd
- [v16](#v16): v16-effect-decomposition.Rmd
- [v17](#v17): v17-supplementary-projections.Rmd
- [v18](#v18): v18-dimension-selection.Rmd
- [v19](#v19): v19-permutation-inference.Rmd
- [v20](#v20): v20-variable-geometry.Rmd
- [v21](#v21): v21-ovalles-collins.Rmd
- [v22](#v22): v22-ranking-and-redundancy.Rmd
- [v23](#v23): v23-design-bootstrap.Rmd
- [v24](#v24): v24-alignment-and-subspaces.Rmd
- [v25](#v25): v25-bootstrap-variable-uncertainty.Rmd
- [v26](#v26): v26-bootstrap-oc.Rmd
- [v27](#v27): v27-hierarchical-clustering.Rmd
- [v28](#v28): v28-partition-density-clustering.Rmd
- [v29](#v29): v29-soft-clustering.Rmd
- [v30](#v30): v30-cluster-validation.Rmd
- [v31](#v31): v31-cluster-bootstrap-consensus.Rmd
- [v32](#v32): v32-experimental-graphics.Rmd
- [v33](#v33): v33-cluster-graphics.Rmd
- [v34](#v34): v34-variable-graphics.Rmd
- [v35](#v35): v35-oc-graphics.Rmd
- [v36](#v36): v36-interactive-3d.Rmd
- [v37](#v37): v37-editorial-export.Rmd
- [v38](#v38): v38-explorer-and-teaching.Rmd
- [v39](#v39): v39-scientific-reports-benchmarks.Rmd
