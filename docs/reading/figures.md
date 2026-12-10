# Figure catalogue

[Collection index](index.html)

All figure references are listed in source order. Scientific illustrations preserve their original captions and evidence scope. Repeated use of a figure is intentional.

## v00: Principal Component Analysis: From Mathematical Foundations to Advanced Agricultural and Experimental Applications with pcaLab

[View chapter](v00-start-here-integrated-workflow.html)

- `figures09D/pcaLab_00.svg`: Visual overview. Integrated workflow infographic, preserved from 09D; conceptual diagram.
- `figuresR02/01-raw-traits.svg`: Figure 1. G01 yield and height, measured on simulated experimental units. Independent Python reference.
- `figuresR02/02-projection.svg`: Figure 2. Orthogonal projection of two standardized traits from G01. Grey lines connect each observation to its projection. Independent Python reference.
- `figuresR02/03-rayleigh.svg`: Figure 3. Sample variance as a function of rotation angle for G01's two standardized traits. Independent Python reference.
- `figuresR02/04-scree.svg`: Figure 4. Full G07 correlation-PCA spectrum. The horizontal line at one is descriptive, not a significance threshold. Independent Python reference.
- `figuresR02/05-reconstruction.svg`: Figure 5. Standardized training reconstruction error by retained rank for G07. Independent Python reference.
- `figuresR02/06-scaling.svg`: Figure 6. Effect of converting G01 yield from t/ha to kg/ha. The two correlation-PCA bars agree; the covariance-PCA bars depend on units. Independent Python reference.
- `figuresR02/07-soil-correlation.svg`: Figure 7. Marginal Pearson correlations of five synthetic G08 soil variables. Independent Python reference.
- `figuresR02/08-diagnostics.svg`: Figure 8. Score and orthogonal distances for the contaminated synthetic G10 matrix. Independent Python reference.
- `figuresR02/09-high-dimensional.svg`: Figure 9. G12 spectrum, with the maximum centered rank indicated. Independent Python reference.
- `figuresR02/10-incidence.svg`: Figure 10. Treatment-by-block incidence in G02 and G03. Zero indicates an absent experimental row. Independent Python reference.
- `figuresR02/11-individual-scores.svg`: Figure 11. Individual active scores of G02, with supplementary treatment labels. Independent Python reference.
- `figuresR02/12-means-projection.svg`: Figure 12. The same G02 observations projected into the frozen mean-trained geometry; open diamonds are active means. Independent Python reference.
- `figuresR02/13-adjustment.svg`: Figure 13. Equal-block adjusted profiles minus arithmetic means in G03. Independent least-squares reference, unitless values.
- `figuresR02/14-trajectories.svg`: Figure 14. Repeated-measurement trajectories within each plot of G06, using one classical standardized PCA. Independent Python reference.
- `figuresR02/15-contribution.svg`: Figure 15. PC1 contributions in G07. The dashed line is the equal-share reference for five variables, not a significance threshold. Independent Python reference.
- `figuresR02/16-correlations.svg`: Figure 16. The G07 correlation circle in the first two components. Independent Python reference.
- `figuresR02/17-oc-cutoffs.svg`: Figure 17. Number of G07 variables passing the strict rule over a range of cutoffs, for the first three axes. Independent Python reference.
- `figuresR02/18-near-tie.svg`: Figure 18. Rotation of the leading direction in an illustrative symmetric two-by-two block for a fixed off-diagonal perturbation of 0.05. Algebraic Python reference.
- `figuresR02/19-coverage.svg`: Figure 19. Conditional coverage and joint emission-and-coverage proportions from the independent 09A pilot; the nominal line is 0.95. No pcaLab execution is represented.
- `figuresR02/20-ward-scores.svg`: Figure 20. Ward clustering of G09 on its first two standardized PCA scores, with three requested groups. Independent SciPy reference.
- `figuresR02/21-ward-tree.svg`: Figure 21. Ward hierarchy for the same G09 score geometry. Independent SciPy reference.
- `figuresR02/22-silhouette.svg`: Figure 22. Silhouettes sorted within the assigned groups of the G09 Ward partition. Dashed line marks their mean. Independent Python reference.
- `figuresR02/23-three-projections.svg`: Figure 23. Three pairwise projections of the same G09 score coordinates, with labels from the two-axis Ward partition. Independent Python reference.

## v01: PCA Foundations: Rotation, Eigenvalues, Eigenvectors, SVD, and Reconstruction

[View chapter](v01-foundations-eigen-svd-and-reconstruction.html)

- `figures09D/pcaLab_01.svg`: Original infographic for v01, preserved from 09D.
- `figuresR03/01-01-projection.svg`: Figure 1. Orthogonal projections of four centered rows; dashed segments are reconstruction residuals. Source: Exact four-row teaching matrix. Independent Python reference.
- `figuresR03/01-02-rayleigh.svg`: Figure 2. The Rayleigh quotient reaches the largest eigenvalue at the leading axis. Source: Four-row teaching matrix. Independent Python reference.
- `figuresR03/01-03-g01-spectrum.svg`: Figure 3. The four ordered eigenvalues of standardized synthetic crop traits. Source: G01, sample correlation PCA. Independent Python reference.
- `figuresR03/01-04-rank-loss.svg`: Figure 4. Exact truncated-SVD training loss for G01; not prediction error. Source: G01. Independent Python reference.
- `figuresR03/01-05-near-tie.svg`: Figure 5. An internal planar perturbation rotates PC1 while leaving the two-dimensional projector unchanged. Source: Exact matrix diag(1.6,1.58,0.4) plus symmetric off-diagonal perturbation. Independent Python reference.

## v02: Classical PCA in Practice: Preprocessing, Scores, Loadings, Biplots, Prediction, and Supplementary Information

[View chapter](v02-classical-preprocessing-interpretation.html)

- `figures09D/pcaLab_02.svg`: Original infographic for v02, preserved from 09D.
- `figuresR03/02-01-trait-scales.svg`: Figure 1. Marginal standard deviations in original, heterogeneous units; not directly comparable physical magnitudes. Source: G01. Independent Python reference.
- `figuresR03/02-03-scores.svg`: Figure 2. Treatment labels are overlaid after fitting standardized G01 traits. Source: G01. Independent Python reference.
- `figuresR03/02-02-scaling-spectrum.svg`: Figure 3. Different variance shares after covariance and correlation PCA on five nutrient concentrations. Source: G07. Independent Python reference.
- `figuresR03/02-04-circle.svg`: Figure 4. Correlations between active nutrient variables and scores, not unit eigenvectors. Source: G07. Independent Python reference.
- `figuresR03/02-05-weighted-spectrum.svg`: Figure 5. Observation weights with unit variable weights; the scale is estimated before weighted recentering. Source: G02, illustrative weights. Independent Python reference.

## v03: How Many Components? Dimensionality, Permutation Inference, Bootstrap, and Stability

[View chapter](v03-dimension-inference-bootstrap-stability.html)

- `figures09D/pcaLab_03.svg`: Original infographic for v03, preserved from 09D.
- `figuresR03/03-02-broken-stick.svg`: Figure 1. Broken-stick expectations versus observed variance shares; not a significance test. Source: G01. Independent Python reference.
- `figuresR03/03-01-parallel.svg`: Figure 2. 499 independent column permutations, fixed seed; descriptive independent reference, not pca_test. Source: G01 synthetic rows; exchangeability only for illustration. Independent Python reference.
- `figuresR03/03-03-masked-cv.svg`: Figure 3. Common random masks; preprocessing uses observed cells only. Thirty attempts; accepted masks have no fully absent row or column. Source: G07, independent iterative SVD baseline. Independent Python reference.
- `figuresR03/03-04-bootstrap-angles.svg`: Figure 4. 250 iid row bootstrap samples per fixture. Axis sign is ignored; plane uses the largest principal angle. Source: 09A separated covariance fixture and G11. Independent Python reference.
- `figuresR03/03-05-coverage.svg`: Figure 5. Previously executed 09A pilot: conditional coverage and joint emission/coverage have different denominators. Source: 09A pilot_summary.csv. Independent Python reference.

## v04: Difficult Observations: Diagnostics, ROBPCA, Cellwise PCA, Sparse PCA, and RPCA

[View chapter](v04-diagnostics-robust-sparse-rpca.html)

- `figures09D/pcaLab_04.svg`: Original infographic for v04, preserved from 09D.
- `figuresR03/04-01-diagnostics.svg`: Figure 1. Projection into clean reference, preserving the injected row; dashed chi-square reference is heuristic. Source: G10 and its matched clean 09A fixture. Independent Python reference.
- `figuresR03/04-03-residuals.svg`: Figure 2. Cellwise residuals from the frozen clean rank-two fit; signs and magnitude retained. Source: G10. Independent Python reference.
- `figuresR03/04-02-spectrum-contamination.svg`: Figure 3. Independent classical covariance PCA before and after injection; both fits use their own means. Source: G10 and matched clean fixture. Independent Python reference.
- `figuresR03/04-05-influence.svg`: Figure 4. Deletion used only for sensitivity measurement; no row is removed from the dataset. Source: G10. Independent Python reference.
- `figuresR03/04-04-threshold.svg`: Figure 5. Soft-thresholded and renormalized PC1 only; not a sparse PCA fit or a pcaLab output. Source: G07. Independent Python reference.

## v05: Incomplete and High-Dimensional Data: NIPALS, EM, PPCA, Bayesian, Shrinkage, and Randomized PCA

[View chapter](v05-missing-probabilistic-high-dimensional.html)

- `figures09D/pcaLab_05.svg`: Original infographic for v05, preserved from 09D.
- `figuresR03/05-01-missing-pattern.svg`: Figure 1. Artificial random masking of 45 known cells; red indicates held-out, not natural missingness. Source: G07. Independent Python reference.
- `figuresR03/05-02-heldout.svg`: Figure 2. Only artificially masked known cells are scored; training-only means and scales. Source: G07 independent rank-two iterative SVD. Independent Python reference.
- `figuresR03/05-03-highdim-rank.svg`: Figure 3. G12 has n=32, p=80; the sample correlation matrix has at most 31 nonzero eigenvalues. Source: G12. Independent Python reference.
- `figuresR03/05-04-shrinkage.svg`: Figure 4. Illustrative isotropic target; not corpcor output. Full covariance rank does not increase centered score rank. Source: G12. Independent Python reference.
- `figuresR03/05-05-randomized.svg`: Figure 5. Ten independent random sketches per parameter combination; reorthogonalized range finder, not pcaLab timing. Source: G12. Independent Python reference.

## v06: Beyond Ordinary Euclidean PCA: Kernel, Nonlinear, Logistic, GLM, Compositional, Functional, Dynamic, and Multilevel PCA

[View chapter](v06-nonlinear-generalized-special-geometries.html)

- `figures09D/pcaLab_06.svg`: Beyond ordinary Euclidean PCA: scientific teaching infographic, diagram and interpretation guide.
- `figuresR04/v06-01.svg`: RBF kernel coordinates. A deterministic closed curve, RBF sigma=0.5; coordinates are feature-space scores. Independent Python reference; not executed in pcaLab.
- `figuresR04/v06-02.svg`: Log-ratio distance versus closed-share distance. Constructed closure of five measured nutrients, used only to illustrate ratios; not a claim of exhaustive composition. Independent Python reference; not executed in pcaLab.
- `figuresR04/v06-03.svg`: Within and between plot scatter. Common standardized G06 metric. Repeated observations are not independent plots. Independent Python reference; not executed in pcaLab.
- `figuresR04/v06-04.svg`: One plot through time. Observed order for one synthetic plot; no cross-plot lag pairs. Independent Python reference; not executed in pcaLab.
- `figuresR04/v06-05.svg`: Functional principal directions. Constructed curves on an irregular grid; trapezoidal metric, no pointwise standardization. Independent Python reference; not executed in pcaLab.

## v07: Structured PCA: ASCA, Multiblock Integration, and Incremental Workflows

[View chapter](v07-structured-experimental-streaming-pca.html)

- `figures09D/pcaLab_07.svg`: Structured, experimental and incremental PCA: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/experimental-levels.svg`: Reference variance fractions for individual and profile-level PCA.
- `figuresR04/v07-01.svg`: Balanced factorial effect scatter. Orthogonal balanced fixed-factor decomposition on the same standardized scale. Independent Python reference; not executed in pcaLab.
- `figuresR04/v07-02.svg`: Interaction-effect scores. PCA of the interaction effect matrix; repeated fitted profiles overlap. Independent Python reference; not executed in pcaLab.
- `figuresR04/v07-03.svg`: Block coefficient mass. Two illustrative nutrient blocks, each Frobenius normalized; coefficient mass is not causal influence. Independent Python reference; not executed in pcaLab.
- `figuresR04/v07-04.svg`: Streaming covariance versus batch covariance. Six batches; maximum absolute discrepancy at each prefix. Independent Python reference; not executed in pcaLab.
- `figuresR04/v07-05.svg`: Streaming and batch eigenvalues. Full covariance scale; eigenvalues of final accumulated scatter versus full batch. Independent Python reference; not executed in pcaLab.

## v08: Exploration and Communication: Tours, Publication-Ready Figures, Tables, and Reproducible Reports

[View chapter](v08-tours-publication-reporting.html)

- `figures09D/pcaLab_08.svg`: Exploration and reproducible communication: scientific teaching infographic, diagram and interpretation guide.
- `figuresR04/v08-01.svg`: PC1–PC2 reference plane. G02 individual standardized responses; treatment labels supplementary. Independent Python reference; not executed in pcaLab.
- `figuresR04/v08-02.svg`: PC1–PC3 alternative plane. Same frozen coordinate system; no refit or test. Independent Python reference; not executed in pcaLab.
- `figuresR04/v08-03.svg`: Correlation circle, not score-space arrows. Correlations of active nutrients with standardized PCA scores. Independent Python reference; not executed in pcaLab.
- `figuresR04/v08-04.svg`: Distances omitted by the displayed plane. All pairs in G07; diagonal is equality of full and displayed distances. Independent Python reference; not executed in pcaLab.
- `figuresR04/v08-05.svg`: Raster size at fixed physical dimensions. Calculated from 180 × 120 mm; not a measured file size or memory use. Independent Python reference; not executed in pcaLab.

## v09: Choosing the Right PCA: Method Comparison, Failure Modes, State of the Art, and Validation

[View chapter](v09-method-choice-limitations-validation.html)

- `figures09D/pcaLab_09.svg`: Choosing the right PCA: scientific teaching infographic, diagram and interpretation guide.
- `figuresR04/v09-01.svg`: Observed and adjusted treatment profiles. Equal-block fixed-model predictions vs observed group means, generic response V1. Independent Python reference; not executed in pcaLab.
- `figuresR04/v09-02.svg`: Sensitivity to the injected observation. Temporary omission only; full-data and omit-first covariance eigenvalues. Independent Python reference; not executed in pcaLab.
- `figuresR04/v09-03.svg`: High-dimensional rank ceiling. G12 has 32 rows and 80 columns; pad exact unobserved spectral directions with zero. Independent Python reference; not executed in pcaLab.
- `figuresR04/v09-04.svg`: Held-out row reconstruction. Training transformation frozen; all features observed at projection. Not missing-cell prediction. Independent Python reference; not executed in pcaLab.
- `figuresR04/v09-05.svg`: Held-out residual by active variable. Rank-two frozen fit; residuals evaluated only on the held-out rows. Independent Python reference; not executed in pcaLab.

## v10: Teaching PCA with pcaLab: From Visual Rotation to Advanced Component Reasoning

[View chapter](v10-teaching-lab-course-sequence.html)

- `figures09D/pcaLab_10.svg`: Teaching PCA with pcaLab: scientific teaching infographic, diagram and interpretation guide.
- `figuresR04/v10-01.svg`: Rayleigh quotient by projection angle. Exact four-row example; maximum approaches the leading eigenvalue. Independent Python reference; not executed in pcaLab.
- `figuresR04/v10-02.svg`: Changing units changes covariance PCA. Yield converted from t/ha to kg/ha; correlation PCA is invariant. Independent Python reference; not executed in pcaLab.
- `figuresR04/v10-03.svg`: Reconstruction error by rank. G01 standardized matrix; training residual squared Frobenius norm. Independent Python reference; not executed in pcaLab.
- `figuresR04/v10-04.svg`: First-axis rotation near an eigenvalue tie. Fixed off-diagonal perturbation 0.05; plane unchanged by construction. Independent Python reference; not executed in pcaLab.
- `figuresR04/v10-05.svg`: Plot scores and treatment centroids. G02; centroids computed in the same individual-fit coordinate system. Independent Python reference; not executed in pcaLab.

## v11: Clustering on PCA Scores

[View chapter](v11-clustering.html)

- `figures09D/pcaLab_11.svg`: Clustering on PCA scores: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/coassociation.svg`: Independent arithmetic example: numerator and denominator in each cell.
- `figuresR04/v11-01.svg`: Known synthetic groups in the PC1–PC2 plane. Truth labels displayed for validation, not used to fit PCA or clusters. Independent Python reference; not executed in pcaLab.
- `figuresR04/v11-02.svg`: Ward hierarchy on the retained plane. Independent SciPy Ward linkage; tree cut at three groups. Independent Python reference; not executed in pcaLab.
- `figuresR04/v11-03.svg`: Known-label recovery by retained rank. K-means with fixed K=3; ARI is an external diagnostic only because truth is available. Independent Python reference; not executed in pcaLab.
- `figuresR04/v11-04.svg`: Silhouette distribution for the two-axis solution. Individual silhouette values, not just the mean. Independent Python reference; not executed in pcaLab.
- `figuresR04/v11-05.svg`: Density clustering coverage across radius. Independent DBSCAN; minimum neighborhood size five; radius in the two-axis score metric. Independent Python reference; not executed in pcaLab.

## v12: Data contracts, identifiers and experimental metadata

[View chapter](v12-data-contracts.html)

- `figures09D/pcaLab_12.svg`: Data contracts and metadata: scientific teaching infographic, diagram and interpretation guide.
- `figuresR05/v12_01.svg`: Identifier alignment: keyed versus positional. G01: correct keyed labels and position-based labels after a deterministic shuffle. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v12_02.svg`: Yield means after a metadata error. G01: wrong labels change summaries without changing the response matrix. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v12_03.svg`: Injected missing cells. Illustrative copy of G01; five missing response cells, original CSV unchanged. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v12_05.svg`: Column audit before scaling. G01: raw sample standard deviations in different units; not comparable as scientific effect sizes. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v12_04.svg`: Active nutrients, supplementary yield. G07: color indicates supplementary yield; yield does not enter fitted axes. Independent Python reference, not an executed pcaLab result.

## v13: Experimental design, units and exchangeability

[View chapter](v13-design-contracts.html)

- `figures09D/pcaLab_13.svg`: Experimental design and exchangeability: scientific teaching infographic, diagram and interpretation guide.
- `figuresR05/v13_01.svg`: G02: treatment by block incidence. G02: counts in observed treatment/block cells; white indicates absence. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v13_02.svg`: G03: treatment by block incidence. G03: counts in observed treatment/block cells; white indicates absence. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v13_03.svg`: Split-plot hierarchy. G05: 8 whole plots, each containing 3 cultivar subplots. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v13_04.svg`: Repeated measurement schedules. G06: each plotted line is one plot, not five independent experimental units. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v13_05.svg`: Rows and relevant randomization units. G02, G05 and G06: counts; the water-level unit in G05 is the whole plot. Independent Python reference, not an executed pcaLab result.

## v14: Individual PCA and observed treatment profiles

[View chapter](v14-observations-and-means.html)

- `figures09D/pcaLab_14.svg`: Individual PCA and treatment profiles: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/experimental-levels.svg`: Reference variance fractions for individual and profile-level PCA.
- `figuresR05/v14_01.svg`: Individual geometry with observed group labels. G02: equal-row standardized PCA; groups are supplementary. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v14_05.svg`: Within and between row-level inertia. G02: decomposition in a single frozen standardized row geometry. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v14_02.svg`: Equal-profile PCA. G02: five observed means fitted with equal profile weights. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v14_03.svg`: Different denominators of explained variance. G02: cumulative variance in separately standardized geometries. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v14_04.svg`: Effect of illustrative within-cell weights. G02: weighted minus ordinary observed means in original generic units. Independent Python reference, not an executed pcaLab result.

## v15: Model-adjusted means and incomplete blocks

[View chapter](v15-adjusted-profiles.html)

- `figures09D/pcaLab_15.svg`: Model-adjusted profiles: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/experimental-levels.svg`: Reference variance fractions for individual and profile-level PCA.
- `figuresR05/v15_02.svg`: Observed and adjusted profiles. G03: V1 estimates for the same five treatment labels. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v15_03.svg`: Adjustment matrix. G03: equal-block marginal predictions minus observed means. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v15_05.svg`: Residual versus fitted for V1. G03: independent ordinary least squares, one response; diagnostic, not an exclusion rule. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v15_01.svg`: Disconnected teaching variant. Subset of G02 retaining every level but no path across the two components. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v15_04.svg`: Design matrix singular values. G03 and disconnected variant: estimability before PCA. Independent Python reference, not an executed pcaLab result.

## v16: ASCA and within-between experimental decomposition

[View chapter](v16-effect-decomposition.html)

- `figures09D/pcaLab_16.svg`: ASCA and within-between decomposition: scientific teaching infographic, diagram and interpretation guide.
- `figuresR05/v16_01.svg`: Effect inertia in the balanced factorial. G04 standardized responses; orthogonal sum of squares. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v16_02.svg`: Nitrogen and water interaction in yield. G04: observed means in original synthetic yield units. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v16_03.svg`: Nitrogen effect and residual augmentation. G04: unchanged nitrogen effect loadings; gray points add residuals, not confidence regions. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v16_04.svg`: Residual matrix after factorial fit. G04: standardized response residuals; signed colors indicate deviations. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v16_05.svg`: Repeated-measurement inertia. G06: within/between partition using equal measurement rows. Independent Python reference, not an executed pcaLab result.

## v17: Frozen projections, centroids and comparable levels

[View chapter](v17-supplementary-projections.html)

- `figures09D/pcaLab_17.svg`: Frozen projections and centroids: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/experimental-levels.svg`: Reference variance fractions for individual and profile-level PCA.
- `figuresR05/v17_01.svg`: Replicates projected into the mean reference. G02: hollow points are supplementary original plots; filled points are active means. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v17_02.svg`: Nonlinear transformation and centroid discrepancy. G02 log1p: lines connect active transformed means to average projected transformed rows. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v17_03.svg`: Individual reference with supplementary centroids. G02: points are active plots, crosses are projected original-scale means. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v17_04.svg`: Frozen day-zero trajectory. G06: day-zero PCA; later observations projected without refitting. Independent Python reference, not an executed pcaLab result.
- `figuresR05/v17_05.svg`: Reconstruction loss by occasion. G06: two-axis day-zero geometry; individual plot losses shown. Independent Python reference, not an executed pcaLab result.

## v18: Dimensionality selection and validation leakage

[View chapter](v18-dimension-selection.html)

- `figures09D/pcaLab_18.svg`: Dimensionality selection and leakage: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/spectra.svg`: Independent NumPy reference spectra from the 09A fixed matrices.
- `figuresR06/v18_01.svg`: G07: distinct ordered-root references. 399 independent references of each type; quantile type 8 equivalent. No R RNG equivalence. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v18_02.svg`: Rank recommendations are not interchangeable. Deterministic criteria; broken-stick uses available rank as in current implementation. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v18_03.svg`: G07: masking and preprocessing. Same masks, comparison in common training-cell scale. Error bars are descriptive SE across masks; convergence rule differs from R. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v18_04.svg`: Different reconstruction questions. Frozen fit on 50 training rows, 22 evaluation rows. Mg is withheld in partial projection. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v18_05.svg`: G12: high-dimensional rank ceiling. 32 rows, 80 variables; 31 nonzero directions and 49 structural zeros. MP edge is heuristic. Independent Python reference, not an executed pcaLab result.

## v19: Permutation inference and variable associations

[View chapter](v19-permutation-inference.html)

- `figures09D/pcaLab_19.svg`: Permutation inference and associations: scientific teaching infographic, diagram and interpretation guide.
- `figuresR06/v19_05.svg`: Monte Carlo resolution. Minimum is 1/(B+1), not zero. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v19_01.svg`: G07: global permutation reference. 999 null matrices with preserved marginals; no experimental treatment test. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v19_02.svg`: G07: rank-of-roots null. Boxplots show the distribution of each ordered root, not simultaneous confidence bands. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v19_03.svg`: G07: variable-by-axis inference. BH within each component, separately for the correlation family. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v19_04.svg`: G02: exchangeability changes the reference. Two illustrative column-permutation references, neither a calibrated treatment test. Independent Python reference, not an executed pcaLab result.

## v20: Eigenvectors, correlations and contribution geometry

[View chapter](v20-variable-geometry.html)

- `figures09D/pcaLab_20.svg`: Eigenvectors, correlations and contributions: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/oc-threshold.svg`: Analytically computed contribution thresholds for three positive eigenvalues.
- `figuresR06/v20_01.svg`: G07: contribution and representation. Unit eigenvector contributions sum to 100; squared correlations describe each variable. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v20_02.svg`: G07: metric choice changes variance shares. Covariance shares depend on original units; correlation shares weight standardized traits. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v20_03.svg`: G07: representation quality by trait. Sum of squared score correlations on PCs 1 and 2, not a fraction of total matrix variance. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v20_04.svg`: G07: residual correlation after two PCs. Diagonal is unrepresented variance; off-diagonal is omitted correlation. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v20_05.svg`: Axis contributions depend on the basis. Rotations are illustrative; for unequal roots these are not alternative eigenvectors. Plane projector stays fixed. Independent Python reference, not an executed pcaLab result.

## v21: Ovalles-Collins screening and cutoff sensitivity

[View chapter](v21-ovalles-collins.html)

- `figures09D/pcaLab_21.svg`: Ovalles–Collins screening: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/oc-threshold.svg`: Analytically computed contribution thresholds for three positive eigenvalues.
- `figuresR06/v21_01.svg`: Ovalles–Collins threshold by root. G07 fixed correlation PCA; original c=0.50 and sensitivity extension through 0.70. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v21_02.svg`: G07: strict selection over the cutoff interval. Each row is one variable-axis pair; cutoff changes do not refit the PCA. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v21_03.svg`: G07: variable-level persistence. Length fraction for selection on at least one of the two axes, not probability. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v21_04.svg`: G07: selection counts have different denominators. The unique-variable union must not be confused with the number of selected pairs. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v21_05.svg`: G02: selection depends on the experimental level. Same source, different standardized matrices and estimands; no inference. Independent Python reference, not an executed pcaLab result.

## v22: Variable ranking, redundancy and consensus

[View chapter](v22-ranking-and-redundancy.html)

- `figures09D/pcaLab_22.svg`: Ranking, redundancy and consensus: scientific teaching infographic, diagram and interpretation guide.
- `figuresR06/v22_01.svg`: G08: different rank targets. The consensus uses weighted contribution and persistence, not mean-axis rank. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v22_05.svg`: G08: leave-one-row rank sensitivity. 80 deterministic omission refits; not bootstrap intervals and no observations permanently deleted. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v22_02.svg`: G08: redundancy screening input. Absolute correlations define the linkage distance, but preserve the signed matrix for interpretation. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v22_03.svg`: A high-correlation chain is not a clique. Constructed PSD correlation matrix; A–B and B–C are high, A–C is low. Ties may change which pair merges. Independent Python reference, not an executed pcaLab result.
- `figuresR06/v22_04.svg`: G02: cross-level descriptive consensus. Equal weight per fit, identical variables, two selected axes. No alignment or probabilistic interpretation. Independent Python reference, not an executed pcaLab result.

## v23: Design-aware bootstrap plans and sampling maps

[View chapter](v23-design-bootstrap.html)

- `figures09D/pcaLab_23.svg`: Design-aware bootstrap plans: scientific teaching infographic, diagram and interpretation guide.
- `figuresR07/v23_01.svg`: Distribution of distinct source blocks. 999 independent NumPy draws of six source blocks, with replacement.
- `figuresR07/v23_02.svg`: Number of rows under block-copy sampling of G03.
- `figuresR07/v23_03.svg`: Original treatment support and additive-design rank, G03. Independent diagnostic, not a pcaLab refit.
- `figuresR07/v23_04.svg`: Distributions of the scalar mean yield under stratified unit sampling and row IID. The latter is a deliberately inappropriate contrast for this longitudinal structure.
- `figuresR07/v23_05.svg`: One source plot and an overlapping duplicate copy. A new identifier is needed even when the trajectory values are identical.

## v24: Optimal alignment, Procrustes and spectral ambiguity

[View chapter](v24-alignment-and-subspaces.html)

- `figures09D/pcaLab_24.svg`: Optimal alignment and stable subspaces: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/spectra.svg`: Independent NumPy reference spectra from the 09A fixed matrices.
- `figuresR07/v24_01.svg`: Reference sample eigenvalues of the separated, near-tied and G07 matrices.
- `figuresR07/v24_02.svg`: Distribution of the matched first-axis angle across 499 draws per constructed matrix.
- `figuresR07/v24_03.svg`: Distribution of the maximum principal angle of the original leading planes.
- `figuresR07/v24_04.svg`: Eligibility of PC1 and of the leading two-dimensional plane relative to all attempts.
- `figuresR07/v24_05.svg`: Score covariance after the 35-degree Procrustes alignment; off-diagonal covariance is not a computational failure.

## v25: Bootstrap intervals for contributions and communalities

[View chapter](v25-bootstrap-variable-uncertainty.html)

- `figures09D/pcaLab_25.svg`: Bootstrap uncertainty of variable metrics: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/coverage.svg`: Conditional coverage and joint interval emission and coverage in the 09A Python pilot.
- `figuresR07/v25_01.svg`: Reference PC1 contribution estimates and pointwise conditional percentiles from G07.
- `figuresR07/v25_02.svg`: Leading-plane communality estimates and pointwise conditional percentiles. The target differs from contribution to PC1.
- `figuresR07/v25_03.svg`: Dependence between nitrogen and phosphorus contribution values across eligible draws. Each PC1 contribution vector sums to 100 percent.
- `figuresR07/v25_04.svg`: Empirical distributions of V1 leading-plane communality under the separated and near-tied constructed references.
- `figuresR07/v25_05.svg`: Counts of attempts and eligible G07 targets. Counts for the near-tie case are tabulated in chapter 24.

## v26: Bootstrap Ovalles-Collins frequencies and margins

[View chapter](v26-bootstrap-oc.html)

- `figures09D/pcaLab_26.svg`: Bootstrap Ovalles–Collins frequencies: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/coverage.svg`: Conditional coverage and joint interval emission and coverage in the 09A Python pilot.
- `figuresR07/v26_01.svg`: Sensitivity curves for phosphorus in the G07 reference. The four curves have their explicitly stated eligibility denominators.
- `figuresR07/v26_02.svg`: Distribution of phosphorus's absolute correlation margins at cutoff 0.60 for the individually eligible axes.
- `figuresR07/v26_03.svg`: Draw-specific eigenvector thresholds at cutoff 0.60 as functions of the matched eigenvalues.
- `figuresR07/v26_04.svg`: Joint selection patterns for phosphorus at cutoff 0.60, evaluated only on the 498 jointly eligible attempts.
- `figuresR07/v26_05.svg`: Eligible counts by axis and common set in the separated, near-tied and G07 reference experiments. No eligible draw means an undefined frequency, not zero selection.

## v27: Hierarchical clustering and geometry of distances

[View chapter](v27-hierarchical-clustering.html)

- `figures09D/pcaLab_27.svg`: Hierarchical clustering: scientific teaching infographic, diagram and interpretation guide.
- `figuresR08/v27_01.svg`: Figure R08-27.1. Ward hierarchy.
- `figuresR08/v27_03.svg`: Figure R08-27.3. Cophenetic fidelity.
- `figuresR08/v27_05.svg`: Figure R08-27.5. Merge height profiles.
- `figuresR08/v27_02.svg`: Figure R08-27.2. Linkage under contamination.
- `figuresR08/v27_04.svg`: Figure R08-27.4. Distinct clustering targets.

## v28: Partition and density clustering with noise

[View chapter](v28-partition-density-clustering.html)

- `figures09D/pcaLab_28.svg`: Partition and density clustering: scientific teaching infographic, diagram and interpretation guide.
- `figuresR08/v28_01.svg`: Figure R08-28.1. Partition candidate curves.
- `figuresR08/v28_02.svg`: Figure R08-28.2. Centroid and medoid partitions.
- `figuresR08/v28_03.svg`: Figure R08-28.3. Density sensitivity.
- `figuresR08/v28_04.svg`: Figure R08-28.4. Noise and neighborhoods.
- `figuresR08/v28_05.svg`: Figure R08-28.5. High-dimensional sensitivity.

## v29: Gaussian mixtures and fuzzy membership

[View chapter](v29-soft-clustering.html)

- `figures09D/pcaLab_29.svg`: Gaussian mixtures and fuzzy membership: scientific teaching infographic, diagram and interpretation guide.
- `figuresR08/v29_01.svg`: Figure R08-29.1. Soft membership maps.
- `figuresR08/v29_02.svg`: Figure R08-29.2. Ambiguity in near-tie geometry.
- `figuresR08/v29_03.svg`: Figure R08-29.3. Fuzzifier sensitivity.
- `figuresR08/v29_05.svg`: Figure R08-29.5. Decision ambiguity.
- `figuresR08/v29_04.svg`: Figure R08-29.4. Ambiguity and contamination.

## v30: Cluster validation and candidate comparison

[View chapter](v30-cluster-validation.html)

- `figures09D/pcaLab_30.svg`: Cluster validation and comparison: scientific teaching infographic, diagram and interpretation guide.
- `figuresR08/v30_01.svg`: Figure R08-30.1. External versus internal criteria.
- `figuresR08/v30_02.svg`: Figure R08-30.2. Contingency table.
- `figuresR08/v30_03.svg`: Figure R08-30.3. Coverage and silhouette.
- `figuresR08/v30_04.svg`: Figure R08-30.4. Criteria disagreement.
- `figuresR08/v30_05.svg`: Figure R08-30.5. Agreement among candidates.

## v31: Bootstrap clustering stability and coassociation

[View chapter](v31-cluster-bootstrap-consensus.html)

- `figures09D/pcaLab_31.svg`: Bootstrap clustering and coassociation: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/coassociation.svg`: Independent arithmetic example: numerator and denominator in each cell.
- `figuresR08/v31_01.svg`: Figure R08-31.1. Fixed geometry and PCA refitting.
- `figuresR08/v31_02.svg`: Figure R08-31.2. Pair eligibility counts.
- `figuresR08/v31_03.svg`: Figure R08-31.3. Whole-block resampling.
- `figuresR08/v31_04.svg`: Figure R08-31.4. Groupwise Jaccard.
- `figuresR08/v31_05.svg`: Figure R08-31.5. Noise-rich consensus.

## v32: Scientific figures for experimental scores

[View chapter](v32-experimental-graphics.html)

- `figures09D/pcaLab_32.svg`: Experimental score graphics: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/experimental-levels.svg`: Reference variance fractions for individual and profile-level PCA.
- `figuresR09/R09-32-01.svg`: Figure R09-32.1. Same trial, different active geometry.
- `figuresR09/R09-32-02.svg`: Figure R09-32.2. Observed hulls and descriptive 95% ellipses.
- `figuresR09/R09-32-03.svg`: Figure R09-32.3. Incomplete blocks: adjusted profiles and raw projections.
- `figuresR09/R09-32-04.svg`: Figure R09-32.4. Repeated observations: plot-specific trajectories.
- `figuresR09/R09-32-05.svg`: Figure R09-32.5. Nonlinear preprocessing changes the centroid identity.

## v33: Cluster figures, membership and consensus maps

[View chapter](v33-cluster-graphics.html)

- `figures09D/pcaLab_33.svg`: Cluster figures and consensus maps: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/coassociation.svg`: Independent arithmetic example: numerator and denominator in each cell.
- `figuresR09/R09-33-01.svg`: Figure R09-33.1. Ward groups in the fitted score space.
- `figuresR09/R09-33-02.svg`: Figure R09-33.2. Silhouettes expose ambiguous observations.
- `figuresR09/R09-33-03.svg`: Figure R09-33.3. Density labels change with neighbourhood radius.
- `figuresR09/R09-33-04.svg`: Figure R09-33.4. Refitted bootstrap: coassociation.
- `figuresR09/R09-33-05.svg`: Figure R09-33.5. Refitted bootstrap: pair support.

## v34: Contribution, communality and ranking figures

[View chapter](v34-variable-graphics.html)

- `figures09D/pcaLab_34.svg`: Contribution and ranking figures: scientific teaching infographic, diagram and interpretation guide.
- `figuresR09/R09-34-01.svg`: Figure R09-34.1. Signed coefficients are not correlations.
- `figuresR09/R09-34-02.svg`: Figure R09-34.2. Ranked contribution and cumulative share.
- `figuresR09/R09-34-03.svg`: Figure R09-34.3. Communality of the first two components.
- `figuresR09/R09-34-04.svg`: Figure R09-34.4. Conditional bootstrap contribution intervals.
- `figuresR09/R09-34-05.svg`: Figure R09-34.5. Redundancy is not identical to importance.

## v35: Ovalles-Collins graphics and selection trajectories

[View chapter](v35-oc-graphics.html)

- `figures09D/pcaLab_35.svg`: Ovalles–Collins graphics: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/oc-threshold.svg`: Analytically computed contribution thresholds for three positive eigenvalues.
- `figuresR09/R09-35-01.svg`: Figure R09-35.1. Ovalles–Collins cutoffs in coefficient units.
- `figuresR09/R09-35-02.svg`: Figure R09-35.2. Selection margins show the distance from the rule.
- `figuresR09/R09-35-03.svg`: Figure R09-35.3. Selection sensitivity across the cutoff grid.
- `figuresR09/R09-35-04.svg`: Figure R09-35.4. Bootstrap selection trajectories.
- `figuresR09/R09-35-05.svg`: Figure R09-35.5. Bootstrap margins and eligibility.

## v36: Interactive three-dimensional PCA and projections

[View chapter](v36-interactive-3d.html)

- `figures09D/pcaLab_36.svg`: Interactive three-dimensional PCA: scientific teaching infographic, diagram and interpretation guide.
- `figuresR10/R10_36_1.svg`: Figure R10-36.1. Three score directions (display aspect adjusted).
- `figuresR10/R10_36_2.svg`: Figure R10-36.2. Orthogonal panels of the same coordinates.
- `figuresR10/R10_36_3.svg`: Figure R10-36.3. Supplementary group centroids on observation geometry.
- `figuresR10/R10_36_4.svg`: Figure R10-36.4. Ray scaling changes the drawing, not the reconstruction.
- `figuresR10/R10_36_5.svg`: Figure R10-36.5. Centered profile PCA has rank at most n − 1.

## v37: Editorial styles, export and graphical audit

[View chapter](v37-editorial-export.html)

- `figures09D/pcaLab_37.svg`: Editorial styles and audited export: scientific teaching infographic, diagram and interpretation guide.
- `figuresR10/R10_37_1.svg`: Figure R10-37.1. Physical width determines raster dimensions.
- `figuresR10/R10_37_2.svg`: Figure R10-37.2. Pixel buffer size grows quadratically with dpi.
- `figuresR10/R10_37_3.svg`: Figure R10-37.3. Redundant group encoding survives grayscale.
- `figuresR10/R10_37_4.svg`: Figure R10-37.4. Axis scaling can change apparent cluster shape.
- `figuresR10/R10_37_5.svg`: Figure R10-37.5. Point size is a physical specification, not a legibility guarantee.

## v38: Explorer and interactive agronomy laboratory

[View chapter](v38-explorer-and-teaching.html)

- `figures09D/pcaLab_38.svg`: Explorer and interactive agronomy laboratory: scientific teaching infographic, diagram and interpretation guide.
- `figuresR10/R10_38_1.svg`: Figure R10-38.1. Unit conversion affects covariance but not correlation PCA.
- `figuresR10/R10_38_2.svg`: Figure R10-38.2. Rayleigh variance in the first two processed variables.
- `figuresR10/R10_38_3.svg`: Figure R10-38.3. Optimal reconstruction error decreases with rank.
- `figuresR10/R10_38_4.svg`: Figure R10-38.4. Injected extreme row remains in the analysis.
- `figuresR10/R10_38_5.svg`: Figure R10-38.5. Near ties amplify directional sensitivity.

## v39: Reproducible reports and benchmark evidence

[View chapter](v39-scientific-reports-benchmarks.html)

- `figures09D/pcaLab_39.svg`: Scientific reports and benchmark evidence: scientific teaching infographic, diagram and interpretation guide.
- `figures09B/coverage.svg`: Conditional coverage and joint interval emission and coverage in the 09A Python pilot.
- `figuresR10/R10_39_1.svg`: Figure R10-39.1. Independent geometry oracles: contrasting spectra.
- `figuresR10/R10_39_2.svg`: Figure R10-39.2. Clustering quality must be interpreted with coverage.
- `figuresR10/R10_39_3.svg`: Figure R10-39.3. Pilot uncertainty: report all three denominators.
- `figuresR10/R10_39_4.svg`: Figure R10-39.4. Pilot interval widths among emitted intervals.
- `figuresR10/R10_39_5.svg`: Figure R10-39.5. Planning Monte Carlo precision, not bootstrap B.
