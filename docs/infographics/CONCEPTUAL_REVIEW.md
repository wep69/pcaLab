# Conceptual review of the 40 frozen teaching infographics

Editorial companion, 09E.8. The original SVGs are unchanged; notes delimit the scope of the original expressions and prevent overinterpretation. No native R execution or independent exhaustive scientific peer review was performed.

## 01 / v00: From data audit to scientific reporting

- Key relation: DATA → DESIGN → PCA → DIAGNOSTICS → REPORT
- Original interpretation limit: A score plot alone does not establish treatment significance.
- Editorial clarification: Identify the scientific target and the design before analysis; clustering and score graphics do not test effects.
- API: pca_data · pca_experiment · pca_explorer_analyze · pca_report_render
- Source: `v00-start-here-integrated-workflow.Rmd`

## 02 / v01: PCA foundations: rotation, eigenvectors and SVD

- Key relation: S = XcᵀXc/(n−1); S v = λ v; Xc = U D Vᵀ
- Original interpretation limit: A low-rank reconstruction is not automatically a predictive model.
- Editorial clarification: The covariance formula uses n−1 for centered sample data; eigenvectors have arbitrary sign, and rank-k training loss is not prediction error.
- API: pca_teach_rotation · pca_teach_eigen · pca_teach_svd
- Source: `v01-foundations-eigen-svd-and-reconstruction.Rmd`

## 03 / v02: Classical PCA in practice

- Key relation: Z = (X − μ)/s; T = ZV; λh = dh²/(n−1)
- Original interpretation limit: Large loadings alone do not prove causal or biological importance.
- Editorial clarification: Standardization requires nonzero scales. The displayed spectrum identity assumes centered classical PCA with the sample denominator.
- API: pca_doctor · pca_preprocess · pca_fit · pca_supplementary
- Source: `v02-classical-preprocessing-interpretation.Rmd`

## 04 / v03: Dimensionality, inference and stability

- Key relation: Cumulative PVE(k) = Σ(h≤k) λh / Σ(all h) λh
- Original interpretation limit: Thresholds for retained variance are conventions, not significance tests.
- Editorial clarification: Use the full relevant spectrum for the PVE denominator; rank selection and null testing have distinct goals.
- API: pca_ncomp · pca_parallel · pca_cv · pca_stability
- Source: `v03-dimension-inference-bootstrap-stability.Rmd`

## 05 / v04: Difficult observations and alternative PCA

- Key relation: X = T Vᵀ + E; inspect score distance and orthogonal distance
- Original interpretation limit: Do not delete valid observations automatically because of a diagnostic flag.
- Editorial clarification: The reconstruction identity is schematic in the fitted geometry; residual and score distances depend on the fitted model.
- API: pca_diagnose · pca_fit · pca_compare
- Source: `v04-diagnostics-robust-sparse-rpca.Rmd`

## 06 / v05: Incomplete and high-dimensional data

- Key relation: PPCA: x = μ + Wz + ε; z ~ N(0,I), ε ~ N(0,σ²I)
- Original interpretation limit: Imputed entries are model-based estimates, not observed measurements.
- Editorial clarification: PPCA assumes a Gaussian latent model with isotropic noise. Missingness and high-dimensional inference require separate checks.
- API: pca_fit · pca_cv · pca_ncomp
- Source: `v05-missing-probabilistic-high-dimensional.Rmd`

## 07 / v06: Beyond ordinary Euclidean PCA

- Key relation: Representation and loss determine what a component means
- Original interpretation limit: Do not interpret all engine-specific outputs as classical eigenvalues.
- Editorial clarification: Engine-specific components and losses are not interchangeable; compositional logratios require a justified zero policy.
- API: pca_fit · pca_capabilities · pca_compare
- Source: `v06-nonlinear-generalized-special-geometries.Rmd`

## 08 / v07: Structured, experimental and incremental PCA

- Key relation: X = grand mean + modeled effects + residuals (ASCA)
- Original interpretation limit: ASCA decomposition alone is not a permutation test of effects.
- Editorial clarification: The ASCA additive decomposition depends on the fitted design model; unbalanced effects need not be orthogonal.
- API: pca_asca · pca_multiblock · pca_incremental_update
- Source: `v07-structured-experimental-streaming-pca.Rmd`

## 09 / v08: Exploration and reproducible communication

- Key relation: Projection → interpretation → reproducible figure or table
- Original interpretation limit: A visually striking projection is not proof of a population pattern.
- Editorial clarification: Exploratory tours require records of projections and scales; graphical export is not inference.
- API: pca_tour · pca_plot · pca_table · pca_export_plot
- Source: `v08-tours-publication-reporting.Rmd`

## 10 / v09: Choosing the right PCA

- Key relation: Question + geometry + assumptions + validation = defensible choice
- Original interpretation limit: An uncorrelated pair of scores need not be statistically independent.
- Editorial clarification: Comparability depends on common geometry, loss and target; uncorrelated is not equivalent to independent.
- API: pca_capabilities · pca_compare · pca_doctor
- Source: `v09-method-choice-limitations-validation.Rmd`

## 11 / v10: Teaching PCA with pcaLab

- Key relation: max(vᵀSv) subject to vᵀv = 1
- Original interpretation limit: The teaching experiment is synthetic; no field inference is implied.
- Editorial clarification: The Rayleigh optimization assumes a symmetric covariance matrix and a unit direction; tied eigenvalues can yield multiple solutions.
- API: pca_teach_app · pca_teach_lab_data · pca_teach_lab_app
- Source: `v10-teaching-lab-course-sequence.Rmd`

## 12 / v11: Clustering on PCA scores

- Key relation: d(i,j) = √[Σh (tih − tjh)²] for Euclidean score distance
- Original interpretation limit: A cluster solution does not establish treatment effects or species identities.
- Editorial clarification: Euclidean distances shown use the specified score coordinates without additional axis weighting.
- API: pca_cluster · pca_cluster_evaluate · pca_cluster_stability
- Source: `v11-clustering.Rmd`

## 13 / v12: Data contracts and metadata

- Key relation: Each observation key maps to exactly one response row
- Original interpretation limit: Row order alone is not a reliable join key.
- Editorial clarification: Observation keys must be unique in the response table; repeated measurements can share experimental-unit IDs.
- API: pca_data · pca_validate_data · pca_doctor
- Source: `v12-data-contracts.Rmd`

## 14 / v13: Experimental design and exchangeability

- Key relation: Measurement rows, experimental units and resampling units may differ
- Original interpretation limit: A large number of subsamples cannot replace independent experimental replication.
- Editorial clarification: Randomization and sampling assumptions, not metadata alone, determine admissible resampling.
- API: pca_design · pca_validate_design · pca_design_audit · pca_boot_plan
- Source: `v13-design-contracts.Rmd`

## 15 / v14: Individual PCA and treatment profiles

- Key relation: Centered rank ≤ min(p, n_active − 1)
- Original interpretation limit: Higher PVE for means does not prove that the means model is better.
- Editorial clarification: The centered rank upper bound is not a guarantee of that rank; treatment means have a distinct covariance target.
- API: pca_experiment · pca_aggregate · pca_experiment_scores
- Source: `v14-observations-and-means.Rmd`

## 16 / v15: Model-adjusted profiles

- Key relation: y = μ + treatment + block + ε (additive example)
- Original interpretation limit: An adjusted mean is a model-based estimate, not a directly observed replicate.
- Editorial clarification: The additive model is an example, not a universal adjustment. Incomplete designs need estimability and model checks.
- API: pca_adjusted_means · pca_experiment
- Source: `v15-adjusted-profiles.Rmd`

## 17 / v16: ASCA and within-between decomposition

- Key relation: X = X_between + X_within (group decomposition)
- Original interpretation limit: Do not interpret effect-specific explained variance as total variance explained.
- Editorial clarification: Within-between decomposition uses group centering on common rows. ASCA terms and residuals depend on contrasts and model.
- API: pca_asca · pca_asca_scores · pca_within_between
- Source: `v16-effect-decomposition.Rmd`

## 18 / v17: Frozen projections and centroids

- Key relation: T_new = Z_new V_ref
- Original interpretation limit: Do not compare raw PC coordinates from unrelated fits without a common reference.
- Editorial clarification: Projection of a mean commutes with affine preprocessing, not arbitrary nonlinear transformations.
- API: pca_project_replicates · pca_project_centroids · pca_compare_levels
- Source: `v17-supplementary-projections.Rmd`

## 19 / v18: Dimensionality selection and leakage

- Key relation: Choose k using the intended generalization criterion
- Original interpretation limit: A single cumulative variance target is not a universally valid rank selection rule.
- Editorial clarification: All data-dependent preprocessing and rank tuning must be performed within the appropriate training split.
- API: pca_ncomp · pca_cv · pca_parallel · pca_broken_stick
- Source: `v18-dimension-selection.Rmd`

## 20 / v19: Permutation inference and associations

- Key relation: p = (1 + number of null statistics ≥ observed)/(B + 1)
- Original interpretation limit: Descriptive loading magnitude is not a p-value.
- Editorial clarification: The plus-one expression applies to a Monte Carlo randomization test under the stated exchangeability scheme; B denotes valid sampled null statistics, and failed draws require explicit reporting. Exact enumeration has its own denominator.
- API: pca_test · pca_associate · pca_parallel
- Source: `v19-permutation-inference.Rmd`

## 21 / v20: Eigenvectors, correlations and contributions

- Key relation: Contribution_jh = 100 v_jh²; r_jh = √λh v_jh (correlation PCA)
- Original interpretation limit: For covariance PCA, divide √λh v_jh by the variable standard deviation.
- Editorial clarification: Correlation loading identity assumes unit-variance active columns and positive classical eigenvalues. Zero-variance columns are not interpretable.
- API: pca_variable_metrics · pca_teach_loadings
- Source: `v20-variable-geometry.Rmd`

## 22 / v21: Ovalles–Collins screening

- Key relation: ∣v_jh∣ > c/√λh ⇔ 100 v_jh² > 100 c²/λh
- Original interpretation limit: The criterion is a descriptive screening rule, not a significance test.
- Editorial clarification: The strict Ovalles-Collins threshold is algebraically equivalent in the two stated units for positive eigenvalues; the implementation also reports numerical boundary diagnostics. It is not a significance test.
- API: pca_ovalles_collins · pca_oc_sensitivity
- Source: `v21-ovalles-collins.Rmd`

## 23 / v22: Ranking, redundancy and consensus

- Key relation: Weighted contribution_j = Σh λh (100 v_jh²) / Σh λh
- Original interpretation limit: Statistical redundancy does not establish biological equivalence.
- Editorial clarification: The weighted contribution denominator is the sum of eigenvalues for the declared component set, not necessarily the full spectrum.
- API: pca_variable_rank · pca_variable_redundancy · pca_variable_consensus
- Source: `v22-ranking-and-redundancy.Rmd`

## 24 / v23: Design-aware bootstrap plans

- Key relation: B attempted = B valid + B failed
- Original interpretation limit: Bootstrap schemes are not automatically justified by the design labels.
- Editorial clarification: Attempt accounting assumes mutually exclusive success/failure statuses. Eligibility of an individual axis or metric is a separate count.
- API: pca_boot_plan · pca_boot_sample · pca_boot_design
- Source: `v23-design-bootstrap.Rmd`

## 25 / v24: Optimal alignment and stable subspaces

- Key relation: cos(θi) = singular values of Vrefᵀ Vboot
- Original interpretation limit: Similarity and gap tolerances are diagnostics, not calibrated tests.
- Editorial clarification: Principal angles require orthonormal bases in the same variable geometry. Rotated bases need not retain diagonal score covariance.
- API: pca_align_draw · pca_boot_align
- Source: `v24-alignment-and-subspaces.Rmd`

## 26 / v25: Bootstrap uncertainty of variable metrics

- Key relation: Percentile interval = [Qα/2, Q1−α/2] of eligible draws
- Original interpretation limit: Nominal coverage is not guaranteed by percentile construction.
- Editorial clarification: Percentile intervals are conditional on eligible draws and use the declared quantile convention; nominal coverage must be assessed separately.
- API: pca_boot_variable_metrics · pca_plot_variable
- Source: `v25-bootstrap-variable-uncertainty.Rmd`

## 27 / v26: Bootstrap Ovalles–Collins frequencies

- Key relation: π̂_jh(c) = selected eligible draws / eligible draws
- Original interpretation limit: Selection frequency is not a p-value or posterior inclusion probability.
- Editorial clarification: The selection frequency is conditional on nonzero eligible support; a missing denominator is not zero selection frequency.
- API: pca_boot_oc · pca_boot_align
- Source: `v26-bootstrap-oc.Rmd`

## 28 / v27: Hierarchical clustering

- Key relation: Ward: merge minimizing increase in within-cluster sum of squares
- Original interpretation limit: Do not apply Ward.D2 to arbitrary dissimilarities without checking compatibility.
- Editorial clarification: For R hclust(method="ward.D2"), supply Euclidean distances; the algorithm handles squaring. Do not pre-square them. The source wording describes the geometry, not the input convention.
- API: pca_cluster_hierarchical · pca_cluster_grid · pca_plot_cluster
- Source: `v27-hierarchical-clustering.Rmd`

## 29 / v28: Partition and density clustering

- Key relation: K-means minimizes within-cluster squared Euclidean distances
- Original interpretation limit: The same value of k does not make different algorithms equivalent.
- Editorial clarification: K-means targets within-cluster sums of squares; PAM/CLARA and density methods have distinct objectives and noise policies.
- API: pca_cluster_partition · pca_cluster_density · pca_cluster_validate
- Source: `v28-partition-density-clustering.Rmd`

## 30 / v29: Gaussian mixtures and fuzzy membership

- Key relation: For each row, Σg membership_ig = 1 (normalized memberships)
- Original interpretation limit: Membership is not the same as bootstrap classification stability.
- Editorial clarification: Normalized fuzzy memberships are not posterior probabilities. Gaussian mixture probabilities are conditional on the fitted model.
- API: pca_cluster_probabilistic · pca_cluster_fuzzy · pca_plot_cluster
- Source: `v29-soft-clustering.Rmd`

## 31 / v30: Cluster validation and comparison

- Key relation: s(i) = (b(i) − a(i))/max(a(i), b(i))
- Original interpretation limit: No single validation index establishes the existence of biological groups.
- Editorial clarification: The silhouette expression is for an assigned observation with defined distances and comparison groups; apply the documented singleton/undefined conventions.
- API: pca_cluster_validate · pca_cluster_evaluate · pca_cluster_compare
- Source: `v30-cluster-validation.Rmd`

## 32 / v31: Bootstrap clustering and coassociation

- Key relation: Cij = co-clustered eligible draws / jointly eligible draws
- Original interpretation limit: Coassociation zero is not equivalent to a pair with no support.
- Editorial clarification: Coassociation requires positive joint eligible counts. An unsupported pair is missing, not zero.
- API: pca_boot_cluster · pca_cluster_consensus · pca_cluster_stability
- Source: `v31-cluster-bootstrap-consensus.Rmd`

## 33 / v32: Experimental score graphics

- Key relation: Supplementary projection never changes the fitted eigenspectrum
- Original interpretation limit: Descriptive ellipses are not confidence regions for treatment means.
- Editorial clarification: Descriptive regions are not confidence regions; comparisons should identify active and projected observations.
- API: pca_experiment_plot_data · pca_plot_experiment · pca_plot_experiment_compare
- Source: `v32-experimental-graphics.Rmd`

## 34 / v33: Cluster figures and consensus maps

- Key relation: Coassociation map + support map + method metadata
- Original interpretation limit: Arithmetic centers in a plot are not necessarily medoids or mixture parameters.
- Editorial clarification: Consensus and support maps answer different questions; keep missing support distinct from low agreement.
- API: pca_cluster_plot_data · pca_plot_cluster · pca_plot_cluster_compare
- Source: `v33-cluster-graphics.Rmd`

## 35 / v34: Contribution and ranking figures

- Key relation: Σj contribution_jh = 100% for each normalized axis
- Original interpretation limit: Ranks can change with preprocessing and the retained component set.
- Editorial clarification: The sum-to-100 identity requires a normalized axis; interval endpoints do not generally sum to 100.
- API: pca_variable_plot_data · pca_plot_variable · pca_plot_variable_compare
- Source: `v34-variable-graphics.Rmd`

## 36 / v35: Ovalles–Collins graphics

- Key relation: For λ = 2, c = 0.60: threshold = 18% contribution
- Original interpretation limit: Transformed percentile endpoints can differ from percentiles recomputed after transformation.
- Editorial clarification: For a positive eigenvalue of 2 and cutoff 0.60, the contribution threshold is 18%. Strict selection excludes equality.
- API: pca_oc_plot_data · pca_plot_oc · pca_plot_oc_compare
- Source: `v35-oc-graphics.Rmd`

## 37 / v36: Interactive three-dimensional PCA

- Key relation: Centered rank ≥ 3 requires at least four active rows and three variables
- Original interpretation limit: Do not fabricate a third axis for a rank-two PCA of three treatment means.
- Editorial clarification: Four active rows and three variables are necessary but not sufficient for three positive centered eigenvalues.
- API: pca_3d_data · pca_plot_3d · pca_plot_3d_static
- Source: `v36-interactive-3d.Rmd`

## 38 / v37: Editorial styles and audited export

- Key relation: 180 mm × 120 mm at 600 dpi ≈ 4252 × 2835 px
- Original interpretation limit: A PDF or SVG file can contain raster elements; a valid header is not visual certification.
- Editorial clarification: Pixel dimensions are rounded nominal values; inspect physical dimensions, file contents, fonts and readability after export.
- API: pca_plot_style · pca_export_figure · pca_graphic_audit
- Source: `v37-editorial-export.Rmd`

## 39 / v38: Explorer and interactive agronomy laboratory

- Key relation: Input snapshot → settings → results → reproducible script
- Original interpretation limit: The application is designed for local execution; public hosting needs additional review.
- Editorial clarification: Teaching scenarios are synthetic; the local Explorer requires native application testing before claims about deployment.
- API: pca_explorer_app · pca_explorer_analyze · pca_teach_lab_app
- Source: `v38-explorer-and-teaching.Rmd`

## 40 / v39: Scientific reports and benchmark evidence

- Key relation: Conditional coverage = 113/114; emission and coverage = 113/120
- Original interpretation limit: The small independent Monte Carlo pilot is not general bootstrap calibration.
- Editorial clarification: 113/114 is conditional coverage among emitted intervals; 113/120 is the joint emission-and-coverage fraction, not conditional coverage. The small independent pilot does not establish general calibration.
- API: pca_report_data · pca_report_render · pca_report
- Source: `v39-scientific-reports-benchmarks.Rmd`
