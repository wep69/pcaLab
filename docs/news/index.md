# Changelog

## pcaLab 0.9.6

- Documentation only; no code or statistical behaviour changed.

- README: the version is no longer hard-coded (dynamic release badge)
  and the installation examples use pcaLab\_.tar.gz, so the text cannot
  go stale at the next release. The release-tarball route now points to
  the Releases page instead of a fixed tag URL. \# pcaLab 0.9.5

- Documentation and metadata only; no code or statistical behaviour
  changed.

- README: the license link is now an absolute URL. The relative LICENSE
  link was reported as an invalid file URI by the R-devel check, because
  LICENSE is excluded from the source tarball.

- inst/WORDLIST added with the three technical terms the CRAN spell
  check flagged in DESCRIPTION: NIPALS, cellwise and multiblock. \#
  pcaLab 0.9.4

- Documentation only; no code or statistical behaviour changed.

- README rewritten: installation through emotes, pak, devtools, a
  release tarball, a local clone and a local source tree, plus five
  self-contained examples that run on their own.

- inst/CITATION now reports the actual package version instead of the
  stale

- Documentation and metadata only; no code or statistical behaviour
  changed.

- URL and BugReports fields added to DESCRIPTION.

- The dead documentation link in the README was replaced by the
  repository and site roots, and a bibliography entry lost a proceedings
  URL that now redirects (HTTP 301).

- and lines wider than the check thresholds were wrapped in six Rd
  files.

- A cran-comments.md file documents the check results and the rationale
  for the remaining notes.

- R CMD check –as-cran on this version reports 0 ERROR, 0 WARNING and 2
  NOTEs (new submission; global-environment assignments in PSOCK
  workers). \# pcaLab 0.9.2 (10A follow-up fixes)

- Documentation: the bootstrap percentile limits are now described as
  approximate rather than uncalibrated. A calibration study with 1000
  replications per scenario measured conditional coverage from 0.932 to
  0.985 for a nominal 0.95; the separated-axis scenario covered 0.932
  (95% CI 0.916–0.948). The pca_boot_variable_metrics() and
  pca_boot_oc() documentation and the returned settings record the
  measured calibration.

- Vignettes: every chapter now states that its code is illustrative and
  is not evaluated by the build; the 49 fragments that rely on objects
  defined in the surrounding text are labeled explicitly.

- Bibliography: two orphan entries are now cited (Camacho2025 in the
  sparse PCA chapter and Hotelling1933b, the second part of Hotelling
  1933, in the foundations chapter), and the two Hotelling 1933 entries
  are disambiguated as Part I and Part II.

- Distribution: historical validation material that no code path loads
  is excluded from the tarball through .Rbuildignore. The installed size
  drops by about 34% and the eight non-portable historical paths behind
  the R CMD check NOTE are no longer shipped.

- CRAN metadata: `URL` and `BugReports` added to DESCRIPTION; the dead
  documentation link in the README was replaced by the repository and
  site roots; a proceedings URL that now redirects (HTTP 301) was
  removed from the bibliography.

- Documentation: `\usage` and `\examples` lines wider than the check
  thresholds were wrapped in six Rd files.

- A `cran-comments.md` file documents the check results and the
  rationale for the remaining notes.

- No statistical estimator changed in this release. \# pcaLab 0.9.1 (10A
  local-validation fixes)

- [`pca_data()`](https://wep69.github.io/pcaLab/reference/pca_data.md)
  now keeps data-frame row names as the default observation identifiers,
  as documented, instead of replacing them with generated `Obs<n>`
  names.

- Design validation compares keyed metadata by column values rather than
  by every attribute, so auxiliary attributes such as
  [`expand.grid()`](https://rdrr.io/r/base/expand.grid.html)’s
  `out.attrs` no longer cause false mismatches.

- Gaussian mixture clustering works without attaching `mclust`, because
  [`mclust::Mclust`](https://mclust-org.github.io/mclust/reference/Mclust.html)
  re-evaluates `mclustBIC` in its caller frame.

- Tests: robust comparisons for 1-D `tapply` arrays (R 4.6), named
  consensus vectors, the floating-point margin tolerance, and ggplot2
  \>= 4.0 stroke defaults. No statistical estimators changed.

## pcaLab 0.9.0 (09E.9 validation candidate)

- Consolidate the documentation and freeze the source candidate for
  native validation. Synchronize fit/report creation version metadata;
  retain schema 1 and historical compatibility, with an added regression
  test. No changes to statistical estimators. Native R tests,
  calibration, full build/check and external review remain pending.

## pcaLab 0.8.0.9027 (09E.8)

- Consolidate 40 frozen 09D teaching infographics into a bookmarked
  vector PDF and a searchable standalone HTML catalog. Add conceptual
  clarifications, source and API crosswalks, eight selected arithmetic
  checks and offline portal integration. Original figures, statistical
  code, tests and vignettes are unchanged. Native R validation remains
  pending.

## pcaLab 0.8.0.9026 (09E.7)

- Add the 200-exercise workbook in searchable text PDF and standalone
  HTML, with source locator, editorial difficulty labels and 60
  independent selected numerical checks. Integrate the workbook with the
  offline portal. Original tutorials, estimators and tests are
  unchanged. Native R execution remains pending.

## pcaLab 0.8.0.9025 (09E.6)

- Add the integrated scientific tutorial in standalone HTML (embedded
  original SVGs, MathML) and printable PDF, with companion chapter
  navigation, selected independent numerical checks and local validation
  instructions. Preserve native Rmd, estimators, tests and historical
  editions. Native R and pkgdown execution remain pending.

## pcaLab 0.8.0.9024 (09E.5)

- Reorganize pkgdown configuration, document five registered clustering
  print methods, and supply an offline documentation portal with all 117
  reference topics, 40 reading editions and companion resources. Native
  pkgdown generation and R execution remain pending.

## pcaLab 0.8.0.9023 (09E.4)

- Add a scientific figure atlas with 225 original SVGs indexed into
  eleven thematic families, searchable HTML, vector PDF, source evidence
  and validation instructions. Preserve all statistical code, tests,
  vignettes and forty conceptual infographics. Native R validation
  pending.

## pcaLab 0.8.0.9022 (09E.3)

- Add twelve thematic quick-reference sheets in English (individual and
  consolidated PDFs, HTML, Markdown, R recipes and local validation
  instructions). Preserve statistical code, tests and vignettes. Native
  R execution pending.

## pcaLab 0.8.0.9021 (09E.2)

- Audit contrasts in all 117 public help topics; extend examples for
  experimental targets, 3D views, bootstrap variable/OC graphics and
  defensive validation. Correct the Holm example and seed fixed-geometry
  stability demonstrations. Rebuild the offline reference manual and
  provide a version-specific local example runner. No executable
  estimator changes; R execution pending.

## pcaLab 0.8.0.9020 (09E.1)

- Consolidate the 117-function reference manual in HTML, Markdown and
  PDF. Add 17 return descriptions to Rd and matching roxygen comments.
  Inventory arguments, examples, signatures and S3 methods; record
  outstanding native documentation and pkgdown checks. No executable R
  changes. R validation remains pending.

## pcaLab 0.8.0.9019 (09B-R12)

- Screen public-call signatures across all 40 vignettes, independently
  recalculate selected mathematical examples, audit figure and exercise
  inventories, correct selected bibliographic metadata and clarify a
  log-transform difference. Native R and complete scientific review
  remain pending.

## pcaLab 0.8.0.9018 (09B-R11)

- Integrate all 40 reading editions, API and figure catalogues,
  source-order R recipe extracts, solved exercises, bibliography and
  provenance inventories. Original Rmd and statistical estimators
  preserved. R runtime validation and full scientific review remain
  pending.

## pcaLab 0.8.0.9017 (09B-R10)

- Expand vignettes 36–39: frozen 3D geometry, publication export,
  Explorer and agronomy teaching, snapshot reports and benchmark
  interpretation. Add 20 independent SVGs, an independent interactive
  HTML example, reference data and local validation recipes. Preserve
  the historical 09A driver and supply a version-adapted pilot driver.
  No estimator changes; native R validation remains pending.

## pcaLab 0.8.0.9016 (09B-R09)

- Expand vignettes 32–35: experimental score graphics, clustering and
  consensus graphics, variable contributions, and
  deterministic/bootstrap Ovalles–Collins visualization. Add 20
  independent synthetic SVG figures and numerical tables. R runtime
  validation remains pending. No statistical estimators changed.

## pcaLab 0.8.0.9015 (09B-R08)

- Expand tutorials 27–31 with clustering geometry, partitioning and
  density, probabilistic and fuzzy assignment, candidate validation and
  design-aware consensus. Add 25 independent SVG references, 15 cases
  and 25 solved exercises. Preserve estimators; R validation remains
  pending.

## pcaLab 0.8.0.9014 (09B-R07)

- Expand tutorials 23–26 with design-aware resampling, assignment and
  Procrustes geometry, conditional percentile summaries, and strict
  Ovalles–Collins bootstrap frequencies. Add 20 independent SVG
  references and 20 solved exercises. Preserve estimators; R validation
  remains pending.

## pcaLab 0.8.0.9013 (09B-R06)

- Expand tutorials 18–22 with five independent figures, three cases and
  five worked exercises each. Clarify dimensionality criteria and
  leakage, permutation scope and compact-spectrum Psi, exact variable
  metrics, strict Ovalles–Collins and rank consensus. All five meet the
  editorial length target; no estimator changes. R execution remains
  pending.

## pcaLab 0.8.0.9012 (09B-R05 reconstruction)

- Complete the editorial expansion of tutorials 12–17 from the last
  available R04C source, with six chapters in the target length range,
  30 independent reference figures, 18 cases and 30 worked exercises. No
  estimator changes. The interrupted R05 source could not be recovered;
  0.8.0.9012 distinguishes the reconstruction from the unavailable
  intermediate snapshot. R execution remains pending.

## pcaLab 0.8.0.9010 (09B-R04 complementary)

- Complete the editorial length target for tutorials 06–11, with further
  scientific derivations, teaching activities, independent numerical
  references and limitations. No estimator changes; R execution remains
  pending.

## pcaLab 0.8.0.9009 (09B-R04)

- Expand tutorials 06–11 with 18 cases, 30 solved exercises and 30
  independent scientific figures. Editorial length and R execution gates
  are reported separately. No estimator changes.

## pcaLab 0.8.0.9008 (09B-R03 complementary)

- Extend specialized tutorials 01–05 to satisfy the editorial length
  target of 50–60% of the integrated tutorial. Add independent numerical
  references and exact derivations, without modifying estimators. R
  execution remains pending.

## pcaLab 0.8.0.9007 (09B-R03; specialized tutorials 01–05)

- Rewrite five tutorials with derivations, contrasting cases, solved
  exercises and 25 independent reference figures. Document
  fixed-geometry cross-validation, completion-first PPCA, sample
  covariance normalization and model-specific diagnostics. Length gate
  and R validation remain pending.

## pcaLab 0.8.0.9006 (09B-R02; integrated tutorial)

- Replace the integrated tutorial with thirteen parts, five workflows,
  five solved exercises, 23 independent reference figures and a full
  public API reading map. Preserve other chapters and estimators. R
  execution remains pending.

## pcaLab 0.8.0.9005 (09B-R01; editorial architecture)

- Add a chapter-level editorial specification, reproducible synthetic
  teaching datasets, reference ledger and acceptance gates. Preserve the
  40 existing vignettes and their SVGs; the planned rewriting begins in
  R02. No estimator changes; runtime validation remains pending.

## pcaLab 0.8.0.9004 (09D; scientific infographics)

- Add one editable SVG teaching infographic to each of the 40 English
  vignettes, with an inventory and interpretation safeguards. Preserve
  previous scientific figures, statistical code and help examples.
  Rendering of R chunks remains pending.

## pcaLab 0.8.0.9003 (09C; example audit)

- Expand public help examples to at least three documented use contexts
  per exported function, including optional backends and interactive
  launch instructions. Synchronize modified roxygen examples with Rd
  files. Add a per-topic local R validation runner and an
  example-to-vignette crosswalk. Runtime validation remains pending.

## pcaLab 0.8.0.9002

- Expanded the vignette system to 40 English tutorials, retaining the
  integrated entry point and adding 28 focused chapters.
- Documented the current public API, with independent recipes and
  scientific interpretation safeguards. R examples are not evaluated at
  build time pending local validation.

## pcaLab 0.8.0.9001 (09A; benchmark protocol)

- Add independent numerical benchmark fixtures, synthetic clustering
  cases and a Monte Carlo pilot for conditional bootstrap intervals.
  Include a local R runner comparing classical PCA, experimental
  profiles, optional comparators and PSOCK performance. No estimator
  changes; R execution remains pending.

## pcaLab 0.8.0 (08C; runtime validation pending)

- Add snapshot-based scientific and teaching reports with editable Word
  tables, PDF and self-contained HTML, optional embedded interactive
  score geometry, figure ledger and staged output. Integrate report
  downloads into the Explorer; preserve legacy reporting and teaching
  interfaces.
- Optional base64enc dependency for interactive embedding. No R runtime
  validation yet.

## pcaLab 0.7.0.9002 (08B)

- Add an advanced Shiny teaching laboratory and browser-independent
  calculations, with constructed block experiments, unit conversion, an
  injected observation, planar geometry, eigen/SVD, near ties,
  reconstruction, Ward clustering, OC, whole-block bootstrap, optional
  3D and exercises. Preserve the original teaching app and Explorer. R
  runtime validation remains pending.

## pcaLab 0.7.0.9001 (08A)

- Added a local Shiny Explorer and browser-independent analysis
  snapshots, explicit experimental roles, clustering, design bootstrap,
  OC, scientific figures and reproducible exports. Optional stages
  expose warnings and failures.
- Runtime and browser validation remain pending.

## pcaLab 0.7.0 (07G; R validation pending)

- Add staged scientific figure exports, panel and batch support,
  self-contained Plotly HTML, header-level audits, reproducible gallery
  and manual review checklist. Preserve legacy export interface.

## pcaLab 0.6.0.9006 (07F; R validation pending)

- Add six frozen 3D views with keyed scores, experimental profiles,
  variable rays, clustered coordinates and soft membership hover,
  within-unit trajectories and variable metrics; include three
  orthogonal static projections. Classical fit views reject null axes.
  No refitting or supplementary classification.

## pcaLab 0.6.0.9005 (07E; R validation pending)

- Add eight Ovalles-Collins graphical views with original thresholds,
  conditional bootstrap threshold and margin intervals, selection
  frequency and eligibility, deterministic sensitivity and separate
  comparison panels. No refitting or significance claims.

## pcaLab 0.6.0.9004 (07D; R validation pending)

- Add keyed variable graphics for classical PCA metrics and conditional
  bootstrap intervals, leading spectral subspaces, Pareto, descriptive
  ranks, redundancy, consensus and eligibility. No refitting, axis
  matching or imputation of missing intervals.

## pcaLab 0.6.0.9003 (07C; R validation pending)

- Add fourteen views of fitted clustering, candidate evaluation and
  bootstrap consensus, with keyed plot data, noise-aware regions,
  hierarchical tree segments, explicit support heatmaps and separate
  comparison panels. No refitting or label matching.

## pcaLab 0.6.0.9002 (07B; R validation pending)

- Add keyed experimental score plot data, combined active and
  supplementary profiles, descriptive hulls and covariance ellipses,
  time-ordered unit trajectories and separate comparison panels.
  Preserve frozen axes and source identities.

## pcaLab 0.6.0.9001 (07A; R validation pending)

- Add explicit local editorial presets, named categorical palettes and
  ggplot/Plotly styling. Apply optional style to existing PCA figures;
  preserve numerical estimators. Output dimensions are recommendations,
  not device settings.

## pcaLab 0.6.0 (06E source candidate; R validation pending)

- Add explicit batched execution for design bootstrap, alignment and
  both cluster-stability modes using local PSOCK workers or sequential
  execution. Attempt-indexed seeds, ordered results, explicit
  approximate task-result budget and optional compact aligned subspace
  projections. No automatic infrastructure fallback or nested worker
  pools. R and cross-platform timing validation pending.

## pcaLab 0.5.0.9004 (06D; R validation pending)

- Add design-aware cluster refits on bootstrap PCA scores,
  label-invariant pairwise conditional consensus, reference-group
  Jaccard, ARI and VI. Separate sampled, available and jointly grouped
  denominators. Correct legacy consensus normalization; conflicting
  duplicate memberships are unknown. Fixed geometry legacy API is
  descriptive. No prediction strength or calibrated inference.

## pcaLab 0.5.0.9003 (06C; R validation pending)

- Add conditional pointwise percentile intervals for matched eligible
  axes and boundary-separated leading spectral subspaces. Add
  draw-specific strict Ovalles-Collins selection frequencies, threshold
  and margin intervals, joint any/all decisions and explicit attempt
  denominators. No calibrated coverage or significance claims.

## pcaLab 0.5.0.9002 (06B; R validation pending)

- Add globally optimal signed axis matching, spectral eigengap flags and
  separate nested Procrustes subspace diagnostics. Correct legacy score
  sign and spectral subspace ordering. No calibrated intervals.

## pcaLab 0.5.0.9001 (06A; R validation pending)

- Add explicit iid, treatment-stratified, unit, block and whole-plot
  case-bootstrap plans and raw-scale refits. Preserve sampled identities
  and record failures without retries. Unaligned draws only; alignment,
  intervals and cluster consensus are deferred.
- Preserve legacy bootstrap API; use the new workflow for experimental
  fits.

## pcaLab 0.5.0 (05D source candidate; R validation pending)

- Add variable rankings, complete-linkage absolute-correlation
  redundancy screening, and descriptive experimental-level consensus. No
  automatic deletion or inferential claims.

## pcaLab 0.4.0.9003 (05C)

- Add
  [`pca_oc_sensitivity()`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)
  for the full 0.50-0.70 interval, with custom grids, strict decisions,
  critical cutoffs and axis/variable persistence.
- Distinguish descriptive grid fractions from continuous interval
  fractions and bootstrap probabilities. R validation pending.

## pcaLab 0.4.0.9002 (05B)

- Add
  [`pca_ovalles_collins()`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)
  for strict original eigenvector selection in verified correlation PCA,
  with an explicit 0.50-0.70 extension.
- Return unrounded thresholds, margins, boundary diagnostics and
  component/variable summaries. No inferential claims; bootstrap remains
  planned.
- Preserve 0.4.0.9001 creation-version compatibility. Runtime validation
  pending.

## pcaLab 0.4.0.9001 (05A)

- Add
  [`pca_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)
  for verified centered classical PCA geometry.
- Distinguish eigenvectors, covariance and correlation loadings, axis
  contributions, selected-axis communalities and variance-weighted
  subspace contributions.
- Correct centered classical metric fields for two-row fits, constant
  variables and numerical null axes; legacy contributions retain
  proportion units.
- Preserve previous stored objects and public signatures. R validation
  pending.

## pcaLab 0.4.0 (04D source candidate; R validation pending)

- Add clustering validation and candidate grids with coverage, Dunn,
  Davies-Bouldin, BIC/ICL, fuzzy indices and pairwise agreement.
- Evaluate each candidate once; preserve failures and warnings, apply
  method-specific selection and integrate density reporting.
- Bootstrap stability remains unvalidated and is reserved for phase 06D.

## pcaLab 0.3.0.9003 (development snapshot)

- Add Gaussian mixture and fuzzy c-means clustering with keyed soft
  membership, entropy, ambiguity and margin. Preserve model component
  count separately from hard groups.
- Add multi-start fuzzy diagnostics, partition coefficients and Xie-Beni
  index. Engine validation and candidate selection remain pending.

## pcaLab 0.3.0.9002 (development snapshot)

- Add k-means, PAM and CLARA with explicit input geometry, engine
  settings, row identity and optional local seed.
- Correct DBSCAN routing; add HDBSCAN, detected group count, noise
  coverage and conditional silhouettes.
- Guard distance allocations and legacy density reports/stability; full
  validation and comparisons remain planned. Runtime validation pending.

## pcaLab 0.3.0.9001 (development snapshot)

- Add explicit hierarchical clustering with metric/linkage controls,
  tree cuts, row identity and experimental metadata.
- Use the same hierarchical tree and metric for candidate-k evaluation;
  correct WSS and CH calculations.
- Correct hierarchical report routing. R validation pending.

## pcaLab 0.3.0 (03E source candidate; runtime validation pending)

- Added supplementary replicate and centroid projections into frozen
  experimental PCA geometries, with explicit original-scale profile
  versus score centroid distinction.
- Added common-observation score-subspace comparison using principal
  angles and invariant overlap; no inferential claims or comparison of
  distinct variance denominators.
- Preserved creation-version compatibility through 0.2.0.9004. No new
  dependencies.

## pcaLab 0.2.0.9004 (03D source candidate; runtime validation pending)

- Replaced separate ASCA projections with joint sum-coded fixed effects,
  distinct Type I/II/III hypothesis SS, rank-limited effect SCA and
  nonadditivity diagnostics. Legacy positional arguments retained;
  estimates and null statistic change.
- Added an exploratory random-intercept RM-ASCA+ candidate via optional
  lme4; no mixed-model inference.
- Added common-scale
  [`pca_within_between()`](https://wep69.github.io/pcaLab/reference/pca_within_between.md)
  and explicit
  [`pca_asca_scores()`](https://wep69.github.io/pcaLab/reference/pca_asca_scores.md)
  augmentation; blocked row-wise inference on effect fits.
- Approximate Type III residual permutations require design review;
  within-block permutations do not test block-constant effects. No
  calibration claim.

## pcaLab 0.2.0.9003 (03C source candidate; runtime validation pending)

- Added model-adjusted treatment/time profiles using optional emmeans
  and lme4, with explicit fixed formula and random intercept groups.
- Added adjusted_means level to experimental PCA, structural validation
  and observed-cell provenance. No PCA inference or design-aware
  resampling yet.
- Preserved previous creation versions.

## pcaLab 0.2.0.9002 (03B source candidate; runtime validation pending)

- Added
  [`pca_aggregate()`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)
  for arithmetic and explicitly weighted treatment/time profiles, with
  source row membership and within-cell effective weights.
- Extended
  [`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)
  to means and weighted_means; each fitted profile has equal PCA weight.
  Means precede transformations. Multiple rows per unit/cell require an
  explicit policy.
- Extended
  [`pca_experiment_scores()`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)
  to aggregated profiles; original design and replication remain
  available in the aggregation contract. Legacy row-wise inference
  remains blocked.
- Preserved the 03A creation version in compatibility checks. No new
  mandatory dependencies; R execution pending.

## pcaLab 0.2.0.9001 (03A source candidate; runtime validation pending)

- Added
  [`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)
  for centered classical PCA of all individual observations, with
  explicit equal-row weighting and no adjustment for design effects.
- Added
  [`pca_experiment_scores()`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)
  for keyed scores and unit metadata, with no silent row omission or
  name overwriting.
- Existing row-wise resampling and centroid confidence routines reject
  new experimental fits; descriptive component criteria remain
  available. No claim of design-aware inference is made.
- Preserved prior public signatures and creation-version compatibility
  with 0.2.0. R tests remain pending.

## pcaLab 0.2.0 (02C source candidate; runtime validation pending)

- Added fit schema inspection, conservative explicit migration and keyed
  design attachment for classical fits. Historical estimates and
  creation versions are preserved; specialized engines and
  callback-bearing fits require review.
- Newly created fits record version 0.2.0 and schema 1, including
  streaming fits. S3 remains the production object system.
- Cross-version RDS and API regression checks are supplied separately;
  runtime execution remains pending.

## pcaLab 0.1.0.9002 (development snapshot 02B)

- Added
  [`pca_design()`](https://wep69.github.io/pcaLab/reference/pca_design.md),
  [`pca_validate_design()`](https://wep69.github.io/pcaLab/reference/pca_validate_design.md)
  and
  [`pca_design_audit()`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)
  for keyed experimental metadata, declared units, treatment/block
  layouts, crossing, nesting, split plots and repeated occasions.
- Audits distinguish observations from units, flag potential
  pseudoreplication and report observed cell occupancy without silently
  removing observations. No inference, resampling policy or
  exchangeability is inferred from the contract.
- No changes to existing fit engines or public signatures. R tests and
  build/check remain pending.

## pcaLab 0.1.0.9001 (development snapshot 02A)

- Added a versioned S3 data contract (`pca_data`, `pca_validate_data`)
  with keyed metadata and explicit missing/constant policies. Existing
  fit classes and public formals are retained.
- Ordinary matrix engines accept data contracts through
  `pca_preprocess`; specialized engines retain their documented inputs.
  Contract metadata are not an experimental design or inference
  specification.
- Reject nonnumeric/complex inputs and invalid transformation domains;
  prevent an insufficient number of rows after omission. Ordinary
  predictions now reject mismatched or duplicate variable names and
  reorder correctly named columns; unnamed new data are accepted only
  for the canonical V1,… naming convention. One-row predictions are
  supported in the common projection path. Dense functional and
  compositional input transforms also validate original names before
  projection; other specialized engines still require separate audit.
- R execution, package build/check and scientific regression validation
  remain pending.

## pcaLab 0.1.0

Initial comprehensive development release implementing the 44-block
architecture.

- Unified `pca_fit` interface and `pca_fit` S3 class.
- Classical, weighted, NIPALS, EM, probabilistic, Bayesian, robust,
  cellwise-robust, sparse, robust-sparse, PCP/RPCA, kernel, logistic,
  GLM, compositional, functional, dynamic, multilevel, randomized, and
  incremental engines.
- Dimensionality selection by scree elbow, cumulative variance, Kaiser,
  broken-stick, Horn-style parallel analysis, permutation envelopes,
  masked cross-validation, stability, PPCA-BIC, and consensus.
- PCAtest-inspired permutation inference for global structure, axes,
  loading indices, and variable-component correlations.
- Bootstrap confidence intervals with sign/component alignment and
  subspace stability diagnostics.
- Scores, loadings, correlation loadings, contributions, cos2,
  communalities, reconstruction and residual diagnostics.
- Robust score-distance/orthogonal-distance diagnostics.
- Supplementary groups, centroids, confidence ellipses, bootstrap
  regions, and chi-square confidence circles.
- Publication-ready figures, tables, exporting, reporting, and tour
  integration.
- Expanded educational module covering rotations, variance,
  eigenvalues/eigenvectors, SVD, scores, loadings, reconstruction,
  scaling, component selection, and biplots.
- ASCA, multiblock, dynamic, functional and streaming workflows.
- Twenty-four vignettes, validation scripts, tests, references, and a
  Shiny teaching application.
- Generalized-engine adapters now preserve backend geometry explicitly:
  logistic PCA uses backend scores/loadings, fitted probabilities and
  native cross-validation; GLM-PCA handles its feature-by-observation
  backend orientation and exposes fitted means without inventing an
  invalid classical new-data projection.
- Component-number selection is geometry-aware and prevents automatic
  use of ordinary Gaussian PCA criteria for generalized/nonlinear
  engines where those criteria are not justified.
- The eigenvalue/eigenvector/SVD and generalized-PCA teaching vignettes
  were expanded with derivations, interpretation safeguards,
  rank/stability issues, and reporting guidance.
- Same-engine bootstrap no longer silently falls back to classical PCA
  for unsupported engines; users must explicitly request a classical
  local-geometry sensitivity analysis. Subspace stability now exposes
  the same refit choice.
- Reports and cumulative-variance graphics now guard against presenting
  ordinary explained-variance language for generalized/nonlinear engines
  that do not define that partition.
