# Chapter-by-chapter editorial specification

Planning edition. Existing Rmd files remain unchanged. The figure list specifies future output, not completed figures. Reference keys denote candidates to be cited only where substantively used.


## v00 | Start Here: An Integrated pcaLab Workflow from Data Audit to Scientific Reporting

**File:** `v00-start-here-integrated-workflow.Rmd` | **Stage:** 09B-R02 | **Infographic:** `pcaLab_00.svg`

**Scientific question:** How can an agronomist move from a scientific question to a reproducible multivariate report?

**Baseline:** 4,488 words (09B inventory). **Planning target:** 12,000 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G02 G03 G07 G09 G11

**Contrasting cases / integrated workflows:** Individual versus mean; adjusted incomplete blocks; screening and uncertainty; group stability; report

**Quantitative/scientific acceptance:** Trace provenance and reconcile estimands before comparing results

**Planned figures:** workflow;scree;experimental scores;selection;consensus;diagnostics

**Reading links:** none

**Candidate references:** JolliffeCadima2016 BroSmilde2014 Camacho2026 OvallesCollins1988 Fisher2016 Hennig2007

**Previously mapped explicit recipes:** See API ownership matrix.



## v01 | PCA Foundations: Rotation, Eigenvalues, Eigenvectors, SVD, and Reconstruction

**File:** `v01-foundations-eigen-svd-and-reconstruction.Rmd` | **Stage:** 09B-R03 | **Infographic:** `pcaLab_01.svg`

**Scientific question:** Why does a unit direction maximizing variance become an eigenvector?

**Baseline:** 1,781 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G11 G12

**Contrasting cases / integrated workflows:** Two-column hand calculation; standardized field traits; near-tied directions

**Quantitative/scientific acceptance:** Rayleigh quotient, orthogonality, singular values and reconstruction identities

**Planned figures:** projection;variance-angle;eigenspectrum;rank-error;projector

**Reading links:** 00

**Candidate references:** Pearson1901 Hotelling1933 JolliffeCadima2016 Hotelling1933b

**Previously mapped explicit recipes:** pca_reconstruct;pca_teach_rotation;pca_teach_variance;pca_teach_eigen;pca_teach_svd;pca_teach_reconstruction



## v02 | Classical PCA in Practice: Preprocessing, Scores, Loadings, Biplots, Prediction, and Supplementary Information

**File:** `v02-classical-preprocessing-interpretation.Rmd` | **Stage:** 09B-R03 | **Infographic:** `pcaLab_02.svg`

**Scientific question:** When does scaling change the scientific meaning of PCA?

**Baseline:** 2,491 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G07 G02

**Contrasting cases / integrated workflows:** Covariance; correlation; weighted profiles

**Quantitative/scientific acceptance:** Trace equals total variance; frozen preprocessing applied to holdouts

**Planned figures:** distributions;scree;scores;correlation circle;residual

**Reading links:** 01

**Candidate references:** BroSmilde2014 JolliffeCadima2016 Gabriel1971

**Previously mapped explicit recipes:** pca_fit;pca_teach_scores;pca_teach_loadings;pca_teach_scaling;pca_teach_biplot



## v03 | How Many Components? Dimensionality, Permutation Inference, Bootstrap, and Stability

**File:** `v03-dimension-inference-bootstrap-stability.Rmd` | **Stage:** 09B-R03 | **Infographic:** `pcaLab_03.svg`

**Scientific question:** How much dimensionality can be retained without confusing variance with evidence?

**Baseline:** 2,410 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G11 G12

**Contrasting cases / integrated workflows:** Cumulative rule; permutation; bootstrap subspace

**Quantitative/scientific acceptance:** Separate descriptive retention, null testing and sampling variability

**Planned figures:** scree;parallel envelope;CV curve;angle distribution;coverage

**Reading links:** 01 02

**Candidate references:** Horn1965 SaccentiCamacho2015 Camargo2022 Fisher2016

**Previously mapped explicit recipes:** pca_teach_ncomp



## v04 | Difficult Observations: Diagnostics, ROBPCA, Cellwise PCA, Sparse PCA, and RPCA

**File:** `v04-diagnostics-robust-sparse-rpca.Rmd` | **Stage:** 09B-R03 | **Infographic:** `pcaLab_04.svg`

**Scientific question:** How do contamination and sparsity change the fitted geometry?

**Baseline:** 1,163 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G10 G07 G12

**Contrasting cases / integrated workflows:** Clean versus injected row; sparse model; cellwise contamination

**Quantitative/scientific acceptance:** Report model-specific objective and residual definition, no automatic deletion

**Planned figures:** score distance;orthogonal distance;loading sparsity;residual heatmap;sensitivity

**Reading links:** 02

**Candidate references:** Zou2006 Candes2011 Camacho2020 Camacho2021 Camacho2025

**Previously mapped explicit recipes:** pca_diagnose



## v05 | Incomplete and High-Dimensional Data: NIPALS, EM, PPCA, Bayesian, Shrinkage, and Randomized PCA

**File:** `v05-missing-probabilistic-high-dimensional.Rmd` | **Stage:** 09B-R03 | **Infographic:** `pcaLab_05.svg`

**Scientific question:** What can be identified when values are absent or p exceeds n?

**Baseline:** 825 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G12 G07 G01

**Contrasting cases / integrated workflows:** Missing cells; low-rank probabilistic model; high-dimensional approximation

**Quantitative/scientific acceptance:** Held-out observed entries only; no validation leakage; rank ceiling

**Planned figures:** missingness;rank spectrum;reconstruction;error curve;runtime

**Reading links:** 02

**Candidate references:** TippingBishop1999 JolliffeCadima2016 SaccentiCamacho2015

**Previously mapped explicit recipes:** See API ownership matrix.



## v06 | Beyond Ordinary Euclidean PCA: Kernel, Nonlinear, Logistic, GLM, Compositional, Functional, Dynamic, and Multilevel PCA

**File:** `v06-nonlinear-generalized-special-geometries.Rmd` | **Stage:** 09B-R04 | **Infographic:** `pcaLab_06.svg`

**Scientific question:** Which geometry is appropriate for non-Euclidean or non-Gaussian responses?

**Baseline:** 1,051 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G06 G07 G12

**Contrasting cases / integrated workflows:** Temporal features; constructed binary/count data; kernel embedding

**Quantitative/scientific acceptance:** Do not compare incompatible explained-variance definitions

**Planned figures:** kernel scores;binary fit;trajectory;residual;method matrix

**Reading links:** 02 05

**Candidate references:** Scholkopf1998 TippingBishop1999 JolliffeCadima2016

**Previously mapped explicit recipes:** See API ownership matrix.



## v07 | Structured PCA: ASCA, Multiblock Integration, and Incremental Workflows

**File:** `v07-structured-experimental-streaming-pca.Rmd` | **Stage:** 09B-R04 | **Infographic:** `pcaLab_07.svg`

**Scientific question:** How should experimental structure and blocks of variables affect PCA?

**Baseline:** 1,873 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G04 G05 G06

**Contrasting cases / integrated workflows:** Factor effects; variable blocks; incremental updates

**Quantitative/scientific acceptance:** Check decomposition and preprocessing consistency, not interchangeable algorithms

**Planned figures:** effect scores;block map;stream update;spectrum;error

**Reading links:** 02 13

**Candidate references:** Camacho2026 BroSmilde2014

**Previously mapped explicit recipes:** pca_multiblock;pca_incremental_init;pca_incremental_update;pca_incremental_finalize



## v08 | Exploration and Communication: Tours, Publication-Ready Figures, Tables, and Reproducible Reports

**File:** `v08-tours-publication-reporting.Rmd` | **Stage:** 09B-R04 | **Infographic:** `pcaLab_08.svg`

**Scientific question:** How can outputs be communicated without exaggerating what scores establish?

**Baseline:** 1,936 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G02 G07 G09

**Contrasting cases / integrated workflows:** Scientific panel; tour; reproducible report

**Quantitative/scientific acceptance:** Report scaling and units, check export signatures and omissions

**Planned figures:** tour;score plot;biplot;table;report layout

**Reading links:** 02

**Candidate references:** Gabriel1971 BroSmilde2014

**Previously mapped explicit recipes:** See API ownership matrix.



## v09 | Choosing the Right PCA: Method Comparison, Failure Modes, State of the Art, and Validation

**File:** `v09-method-choice-limitations-validation.Rmd` | **Stage:** 09B-R04 | **Infographic:** `pcaLab_09.svg`

**Scientific question:** Which method is justified by the question and data-generating process?

**Baseline:** 2,839 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G03 G10 G12

**Contrasting cases / integrated workflows:** Incomplete design; contamination; high dimension

**Quantitative/scientific acceptance:** Use prespecified diagnostics and comparators; record failure states

**Planned figures:** decision map;comparison matrix;residual;CV;benchmark

**Reading links:** 02 03

**Candidate references:** JolliffeCadima2016 Camacho2020 SaccentiCamacho2015 Camacho2025

**Previously mapped explicit recipes:** See API ownership matrix.



## v10 | Teaching PCA with pcaLab: From Visual Rotation to Advanced Component Reasoning

**File:** `v10-teaching-lab-course-sequence.Rmd` | **Stage:** 09B-R04 | **Infographic:** `pcaLab_10.svg`

**Scientific question:** How can students derive and interpret PCA through experiments?

**Baseline:** 1,676 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G02 G11

**Contrasting cases / integrated workflows:** Manual rotation; unit conversion; near tie

**Quantitative/scientific acceptance:** Check hand calculations and distinguish app illustration from inference

**Planned figures:** projection;eigenvectors;scaling;reconstruction;interactive 3D

**Reading links:** 01

**Candidate references:** Saccenti2024 JolliffeCadima2016

**Previously mapped explicit recipes:** See API ownership matrix.



## v11 | Clustering on PCA Scores

**File:** `v11-clustering.Rmd` | **Stage:** 09B-R04 | **Infographic:** `pcaLab_11.svg`

**Scientific question:** When does clustering in retained PC space help or distort groups?

**Baseline:** 1,967 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G09 G10 G11

**Contrasting cases / integrated workflows:** All PCs; retained PCs; contamination

**Quantitative/scientific acceptance:** Full orthogonal score distances equal processed Euclidean distances

**Planned figures:** scores;dendrogram;silhouette;distance comparison;noise

**Reading links:** 02

**Candidate references:** Rousseeuw1987 HubertArabie1985 Hennig2007

**Previously mapped explicit recipes:** See API ownership matrix.



## v12 | Data contracts, identifiers and experimental metadata

**File:** `v12-data-contracts.Rmd` | **Stage:** 09B-R05 | **Infographic:** `pcaLab_12.svg`

**Scientific question:** How can identifiers prevent incorrect metadata joins?

**Baseline:** 1,136 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G02 G07

**Contrasting cases / integrated workflows:** Shuffled metadata; missing keys; supplementary response

**Quantitative/scientific acceptance:** Join by exact IDs; reject duplicate and absent keys

**Planned figures:** data schema;join diagram;missing map;audit;variable metadata

**Reading links:** 00

**Candidate references:** BroSmilde2014 Camacho2026

**Previously mapped explicit recipes:** pca_preprocess;pca_doctor;pca_data;pca_validate_data



## v13 | Experimental design, units and exchangeability

**File:** `v13-design-contracts.Rmd` | **Stage:** 09B-R05 | **Infographic:** `pcaLab_13.svg`

**Scientific question:** What is the experimental unit and what can be resampled?

**Baseline:** 1,400 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G02 G05 G06

**Contrasting cases / integrated workflows:** Block; whole plot; repeated unit

**Quantitative/scientific acceptance:** Audit observed cells and confirm exchangeability separately

**Planned figures:** design grid;nesting;timeline;unit counts;resampling map

**Reading links:** 12

**Candidate references:** Camacho2026 Fisher2016

**Previously mapped explicit recipes:** pca_design;pca_validate_design;pca_design_audit;pca_object_audit;pca_upgrade_fit;pca_attach_design



## v14 | Individual PCA and observed treatment profiles

**File:** `v14-observations-and-means.Rmd` | **Stage:** 09B-R05 | **Infographic:** `pcaLab_14.svg`

**Scientific question:** How do individual and treatment-profile PCA differ?

**Baseline:** 1,395 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G02 G03

**Contrasting cases / integrated workflows:** Individual; equal-weight means; declared-weight means

**Quantitative/scientific acceptance:** Match reference profiles, rank and preprocessing; distinct estimands

**Planned figures:** scores;centroid links;scree;weights;distance

**Reading links:** 12 13

**Candidate references:** Camacho2026 JolliffeCadima2016

**Previously mapped explicit recipes:** pca_experiment;pca_experiment_scores;pca_aggregate



## v15 | Model-adjusted means and incomplete blocks

**File:** `v15-adjusted-profiles.Rmd` | **Stage:** 09B-R05 | **Infographic:** `pcaLab_15.svg`

**Scientific question:** When are adjusted means estimable in an incomplete design?

**Baseline:** 1,370 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G02 G03 G05

**Contrasting cases / integrated workflows:** Balanced; connected incomplete; intentionally disconnected variant

**Quantitative/scientific acceptance:** Compare fixed-model estimability and reference grid, not p-values alone

**Planned figures:** incidence grid;profiles;adjustment;rank;diagnostics

**Reading links:** 13 14

**Candidate references:** Camacho2026 BroSmilde2014

**Previously mapped explicit recipes:** pca_experiment;pca_adjusted_means



## v16 | ASCA and within-between experimental decomposition

**File:** `v16-effect-decomposition.Rmd` | **Stage:** 09B-R05 | **Infographic:** `pcaLab_16.svg`

**Scientific question:** What variation belongs to effects versus residual structure?

**Baseline:** 1,374 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G04 G05 G06

**Contrasting cases / integrated workflows:** Factorial effect; split plot; within-between

**Quantitative/scientific acceptance:** Distinguish orthogonal balanced decompositions from unbalanced model-dependent effects

**Planned figures:** effect matrix;interaction;scores;residual;variance partition

**Reading links:** 13 15

**Candidate references:** Camacho2026

**Previously mapped explicit recipes:** pca_asca;pca_within_between;pca_asca_scores



## v17 | Frozen projections, centroids and comparable levels

**File:** `v17-supplementary-projections.Rmd` | **Stage:** 09B-R05 | **Infographic:** `pcaLab_17.svg`

**Scientific question:** What happens when new rows are projected into a frozen geometry?

**Baseline:** 1,457 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G02 G03 G06

**Contrasting cases / integrated workflows:** Replicate; centroid; temporal projection

**Quantitative/scientific acceptance:** Same affine transformation; no refit and no new active variance

**Planned figures:** projection;centroid;trajectory;distance;reconstruction

**Reading links:** 14 15

**Candidate references:** Gabriel1971 BroSmilde2014

**Previously mapped explicit recipes:** pca_group;pca_supplementary;pca_project_replicates;pca_project_centroids;pca_compare_levels



## v18 | Dimensionality selection and validation leakage

**File:** `v18-dimension-selection.Rmd` | **Stage:** 09B-R06 | **Infographic:** `pcaLab_18.svg`

**Scientific question:** How should component retention be tuned without using validation information?

**Baseline:** 1,365 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G07 G12

**Contrasting cases / integrated workflows:** Cumulative threshold; nested held-out error; high p

**Quantitative/scientific acceptance:** Fit preprocessing inside training folds and use unit-aware partitions

**Planned figures:** scree;fold diagram;error curve;selection;comparison

**Reading links:** 03 13

**Candidate references:** Horn1965 SaccentiCamacho2015

**Previously mapped explicit recipes:** pca_ncomp;pca_parallel;pca_cv;pca_broken_stick



## v19 | Permutation inference and variable associations

**File:** `v19-permutation-inference.Rmd` | **Stage:** 09B-R06 | **Infographic:** `pcaLab_19.svg`

**Scientific question:** Which null is tested when associations are permuted?

**Baseline:** 960 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G02 G06

**Contrasting cases / integrated workflows:** IID null; blocked null; restricted dependent design

**Quantitative/scientific acceptance:** State null and exchangeability; if unsupported, refuse or give external design-specific procedure

**Planned figures:** permutation map;null distribution;association;multiplicity;diagnostic

**Reading links:** 03 13

**Candidate references:** Camargo2022 Camacho2026

**Previously mapped explicit recipes:** pca_test;pca_boot;pca_stability;pca_associate



## v20 | Eigenvectors, correlations and contribution geometry

**File:** `v20-variable-geometry.Rmd` | **Stage:** 09B-R06 | **Infographic:** `pcaLab_20.svg`

**Scientific question:** What distinguishes eigenvector coefficients, correlations and contributions?

**Baseline:** 1,182 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G07 G11

**Contrasting cases / integrated workflows:** Covariance; standardized; nearly tied axes

**Quantitative/scientific acceptance:** Sum contributions to 100 per axis; verify loadings and communality definitions

**Planned figures:** loading;correlation circle;contribution;cos2;joint metric

**Reading links:** 01 02

**Candidate references:** BroSmilde2014 JolliffeCadima2016

**Previously mapped explicit recipes:** pca_variable_metrics



## v21 | Ovalles-Collins screening and cutoff sensitivity

**File:** `v21-ovalles-collins.Rmd` | **Stage:** 09B-R06 | **Infographic:** `pcaLab_21.svg`

**Scientific question:** How does the Ovalles-Collins threshold depend on eigenvalues?

**Baseline:** 1,797 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G08 G07 G11

**Contrasting cases / integrated workflows:** Original 0.50; 0.60; 0.70 and near boundary

**Quantitative/scientific acceptance:** Strict absolute rule; correlation PCA only; no inferential interpretation

**Planned figures:** threshold;margin;contribution;selection map;sensitivity

**Reading links:** 20

**Candidate references:** OvallesCollins1988 BroSmilde2014

**Previously mapped explicit recipes:** pca_ovalles_collins;pca_oc_sensitivity



## v22 | Variable ranking, redundancy and consensus

**File:** `v22-ranking-and-redundancy.Rmd` | **Stage:** 09B-R06 | **Infographic:** `pcaLab_22.svg`

**Scientific question:** Which variables are redundant and which rankings are stable?

**Baseline:** 1,172 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G07 G08 G11

**Contrasting cases / integrated workflows:** Joint contribution; correlated variables; across fits

**Quantitative/scientific acceptance:** Compare compatible geometries and separate redundancy from importance

**Planned figures:** rank;correlation;redundancy;consensus;tie

**Reading links:** 20 21

**Candidate references:** OvallesCollins1988 JolliffeCadima2016

**Previously mapped explicit recipes:** pca_variable_rank;pca_variable_redundancy;pca_variable_consensus



## v23 | Design-aware bootstrap plans and sampling maps

**File:** `v23-design-bootstrap.Rmd` | **Stage:** 09B-R07 | **Infographic:** `pcaLab_23.svg`

**Scientific question:** Which bootstrap scheme matches the target population?

**Baseline:** 1,456 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G02 G06

**Contrasting cases / integrated workflows:** IID; whole-block; whole-unit

**Quantitative/scientific acceptance:** Keep all repeated rows together and account for failed draws

**Planned figures:** unit diagram;sample counts;plan;ledger;eligibility

**Reading links:** 13 14

**Candidate references:** Fisher2016 Camacho2026 Fisher2016Correction

**Previously mapped explicit recipes:** pca_boot_plan;pca_boot_sample;pca_boot_design;pca_boot_control



## v24 | Optimal alignment, Procrustes and spectral ambiguity

**File:** `v24-alignment-and-subspaces.Rmd` | **Stage:** 09B-R07 | **Infographic:** `pcaLab_24.svg`

**Scientific question:** How can component matching respect sign and near ties?

**Baseline:** 1,149 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G11 G12

**Contrasting cases / integrated workflows:** Sign reversal; permutation; rotation within close eigenspace

**Quantitative/scientific acceptance:** Projector invariance and one-to-one matching; rotated axes not raw eigenvectors

**Planned figures:** congruence;assignment;angle;projector;eligibility

**Reading links:** 20 23

**Candidate references:** Schonemann1966 Fisher2016 Fisher2016Correction

**Previously mapped explicit recipes:** pca_align_draw;pca_boot_align



## v25 | Bootstrap intervals for contributions and communalities

**File:** `v25-bootstrap-variable-uncertainty.Rmd` | **Stage:** 09B-R07 | **Infographic:** `pcaLab_25.svg`

**Scientific question:** How should uncertainty in contribution be summarized?

**Baseline:** 1,150 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G11 G02

**Contrasting cases / integrated workflows:** Separated; near tie; block bootstrap

**Quantitative/scientific acceptance:** Record valid denominator and separate emission from conditional coverage

**Planned figures:** interval;coverage;eligibility;communality;MCSE

**Reading links:** 23 24

**Candidate references:** Fisher2016 JolliffeCadima2016 Fisher2016Correction

**Previously mapped explicit recipes:** pca_boot_variable_metrics



## v26 | Bootstrap Ovalles-Collins frequencies and margins

**File:** `v26-bootstrap-oc.Rmd` | **Stage:** 09B-R07 | **Infographic:** `pcaLab_26.svg`

**Scientific question:** What does bootstrap selection frequency mean?

**Baseline:** 1,222 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G08 G11 G02

**Contrasting cases / integrated workflows:** Strong margin; near cutoff; ineligible axes

**Quantitative/scientific acceptance:** Frequency among eligible draws is not posterior probability

**Planned figures:** frequency;cutoff;margin;valid count;coverage

**Reading links:** 21 25

**Candidate references:** OvallesCollins1988 Fisher2016 Fisher2016Correction

**Previously mapped explicit recipes:** pca_boot_oc



## v27 | Hierarchical clustering and geometry of distances

**File:** `v27-hierarchical-clustering.Rmd` | **Stage:** 09B-R08 | **Infographic:** `pcaLab_27.svg`

**Scientific question:** How do linkage choices change hierarchical clusters?

**Baseline:** 1,215 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G09 G10 G02

**Contrasting cases / integrated workflows:** Ward.D2; complete; average linkage

**Quantitative/scientific acceptance:** Euclidean Ward.D2 only; match labels by IDs

**Planned figures:** dendrogram;distance;silhouette;scores;cluster size

**Reading links:** 11

**Candidate references:** Rousseeuw1987 Hennig2007

**Previously mapped explicit recipes:** pca_cluster;pca_cluster_boundary;pca_cluster_labels;pca_cluster_hierarchical



## v28 | Partition and density clustering with noise

**File:** `v28-partition-density-clustering.Rmd` | **Stage:** 09B-R08 | **Infographic:** `pcaLab_28.svg`

**Scientific question:** When should partition or density clustering be selected?

**Baseline:** 1,069 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G09 G10 G12

**Contrasting cases / integrated workflows:** K-means/PAM; density noise; high-dimensional sensitivity

**Quantitative/scientific acceptance:** Report parameters, noise and initialization; do not score noise as ordinary cluster

**Planned figures:** scores;silhouette;k curve;noise;runtime

**Reading links:** 11 27

**Candidate references:** Ester1996 Rousseeuw1987

**Previously mapped explicit recipes:** pca_cluster_partition;pca_cluster_density



## v29 | Gaussian mixtures and fuzzy membership

**File:** `v29-soft-clustering.Rmd` | **Stage:** 09B-R08 | **Infographic:** `pcaLab_29.svg`

**Scientific question:** What differs between mixture probabilities and fuzzy memberships?

**Baseline:** 1,000 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G09 G11 G10

**Contrasting cases / integrated workflows:** Separated groups; overlapping fixture; contamination

**Quantitative/scientific acceptance:** Check row sums and uncertainty definitions; no claim of posterior equivalence

**Planned figures:** membership;entropy;scores;uncertainty;overlap

**Reading links:** 11

**Candidate references:** Hennig2007 JolliffeCadima2016

**Previously mapped explicit recipes:** pca_cluster_probabilistic;pca_cluster_fuzzy



## v30 | Cluster validation and candidate comparison

**File:** `v30-cluster-validation.Rmd` | **Stage:** 09B-R08 | **Infographic:** `pcaLab_30.svg`

**Scientific question:** Which cluster criteria answer the intended question?

**Baseline:** 1,220 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G09 G10 G11

**Contrasting cases / integrated workflows:** Truth-known ARI; silhouette without truth; comparison excluding noise

**Quantitative/scientific acceptance:** Record overlap support, label invariance and denominator

**Planned figures:** ARI;VI;silhouette;contingency;noise

**Reading links:** 27 28 29

**Candidate references:** HubertArabie1985 Rousseeuw1987

**Previously mapped explicit recipes:** pca_cluster_compare;pca_cluster_evaluate;pca_cluster_report;pca_cluster_validate;pca_cluster_grid



## v31 | Bootstrap clustering stability and coassociation

**File:** `v31-cluster-bootstrap-consensus.Rmd` | **Stage:** 09B-R08 | **Infographic:** `pcaLab_31.svg`

**Scientific question:** How can clustering stability be estimated when observations recur unevenly?

**Baseline:** 1,374 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G09 G02 G10

**Contrasting cases / integrated workflows:** IID; block-aware; noise-rich

**Quantitative/scientific acceptance:** Coassociation divided by jointly eligible draws, not total attempts

**Planned figures:** consensus;support;Jaccard;noise;ledger

**Reading links:** 23 30

**Candidate references:** Hennig2007 Fisher2016 Fisher2016Correction

**Previously mapped explicit recipes:** pca_cluster_stability;pca_boot_cluster;pca_cluster_consensus



## v32 | Scientific figures for experimental scores

**File:** `v32-experimental-graphics.Rmd` | **Stage:** 09B-R09 | **Infographic:** `pcaLab_32.svg`

**Scientific question:** How can graphical encodings preserve experimental geometry?

**Baseline:** 1,264 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G02 G03 G06

**Contrasting cases / integrated workflows:** Means and reps; adjusted means; trajectory

**Quantitative/scientific acceptance:** Identity of plotted coordinates and order of time

**Planned figures:** scores;links;centroids;trajectory;comparison

**Reading links:** 14 17

**Candidate references:** Gabriel1971 Camacho2026

**Previously mapped explicit recipes:** pca_experiment_plot_data;pca_plot_experiment;pca_plot_experiment_compare



## v33 | Cluster figures, membership and consensus maps

**File:** `v33-cluster-graphics.Rmd` | **Stage:** 09B-R09 | **Infographic:** `pcaLab_33.svg`

**Scientific question:** How can cluster plots display uncertainty and missing support?

**Baseline:** 1,287 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G09 G10 G02

**Contrasting cases / integrated workflows:** Hard groups; fuzzy membership; consensus

**Quantitative/scientific acceptance:** No fabricated label for noise or supplementary rows

**Planned figures:** dendrogram;silhouette;membership;consensus;support

**Reading links:** 30 31

**Candidate references:** Rousseeuw1987 Hennig2007

**Previously mapped explicit recipes:** pca_cluster_plot_data;pca_plot_cluster;pca_plot_cluster_compare



## v34 | Contribution, communality and ranking figures

**File:** `v34-variable-graphics.Rmd` | **Stage:** 09B-R09 | **Infographic:** `pcaLab_34.svg`

**Scientific question:** How should variable metrics be displayed together?

**Baseline:** 1,028 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G07 G08 G11

**Contrasting cases / integrated workflows:** Signed loading; nonnegative contribution; joint uncertainty

**Quantitative/scientific acceptance:** Keep units and axis eligibility explicit

**Planned figures:** loading;contribution;rank;communality;interval

**Reading links:** 20 25

**Candidate references:** BroSmilde2014 Fisher2016

**Previously mapped explicit recipes:** pca_variable_plot_data;pca_plot_variable;pca_plot_variable_compare



## v35 | Ovalles-Collins graphics and selection trajectories

**File:** `v35-oc-graphics.Rmd` | **Stage:** 09B-R09 | **Infographic:** `pcaLab_35.svg`

**Scientific question:** How can plots reveal sensitivity to Ovalles-Collins cutoffs?

**Baseline:** 1,311 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G08 G11 G02

**Contrasting cases / integrated workflows:** Single cutoff; multiple cutoffs; bootstrap

**Quantitative/scientific acceptance:** Plot threshold on matching metric scale; conditional frequencies and missing eligibility

**Planned figures:** threshold;heatmap;margin;frequency;comparison

**Reading links:** 21 26

**Candidate references:** OvallesCollins1988 Fisher2016

**Previously mapped explicit recipes:** pca_oc_plot_data;pca_plot_oc;pca_plot_oc_compare



## v36 | Interactive three-dimensional PCA and projections

**File:** `v36-interactive-3d.Rmd` | **Stage:** 09B-R10 | **Infographic:** `pcaLab_36.svg`

**Scientific question:** When is a third axis genuinely informative?

**Baseline:** 1,162 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G02 G06 G11

**Contrasting cases / integrated workflows:** Three informative components; trajectory; rank-two rejection

**Quantitative/scientific acceptance:** Check positive rank, explicit vector scaling and pair projections

**Planned figures:** 3D scores;3D vectors;XY;XZ;YZ

**Reading links:** 17 20 32

**Candidate references:** Gabriel1971 JolliffeCadima2016

**Previously mapped explicit recipes:** pca_3d_data;pca_plot_3d;pca_plot_3d_static



## v37 | Editorial styles, export and graphical audit

**File:** `v37-editorial-export.Rmd` | **Stage:** 09B-R10 | **Infographic:** `pcaLab_37.svg`

**Scientific question:** How can graphical outputs meet a journal specification?

**Baseline:** 1,907 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G02 G09

**Contrasting cases / integrated workflows:** Vector; raster; HTML

**Quantitative/scientific acceptance:** Verify dimensions, signatures and external-resource caveats

**Planned figures:** SVG preview;PDF;TIFF;PNG;manifest

**Reading links:** 08 32

**Candidate references:** Gabriel1971 BroSmilde2014

**Previously mapped explicit recipes:** pca_plot;pca_export_plot;pca_theme_publication;pca_tour;pca_tour_compare;pca_plot_style;pca_plot_palette;pca_style_plot;pca_export_figure;pca_export_batch;pca_graphic_audit



## v38 | Explorer and interactive agronomy laboratory

**File:** `v38-explorer-and-teaching.Rmd` | **Stage:** 09B-R10 | **Infographic:** `pcaLab_38.svg`

**Scientific question:** How can interactive analyses remain reproducible?

**Baseline:** 1,194 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G01 G02 G07

**Contrasting cases / integrated workflows:** Explorer configuration; pedagogical lab; failed analysis

**Quantitative/scientific acceptance:** Compare saved settings and results; no automatic rerun of heavy jobs

**Planned figures:** UI diagram;data audit;scores;bootstrap;ledger

**Reading links:** 10 13

**Candidate references:** Saccenti2024 Camacho2026

**Previously mapped explicit recipes:** pca_teach_app;pca_explorer_analyze;pca_explorer_app;pca_teach_lab_data;pca_teach_lab_app



## v39 | Reproducible reports and benchmark evidence

**File:** `v39-scientific-reports-benchmarks.Rmd` | **Stage:** 09B-R10 | **Infographic:** `pcaLab_39.svg`

**Scientific question:** How can a report distinguish evidence, diagnostics and pending validation?

**Baseline:** 1,618 words (09B inventory). **Planning target:** 6,600 words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.

**Datasets:** G02 G03 G11

**Contrasting cases / integrated workflows:** Scientific report; teaching report; benchmark failure

**Quantitative/scientific acceptance:** Preserve ledger, compare independent fixtures, disclose nonexecution

**Planned figures:** report;geometry benchmark;coverage;timing template;manifest

**Reading links:** 08 25 37 38

**Candidate references:** Fisher2016 Camacho2026 JolliffeCadima2016 Fisher2016Correction

**Previously mapped explicit recipes:** pca_compare;pca_table;pca_report;pca_export_table;pca_simulate;pca_example_agronomy;pca_capabilities;pca_report_data;pca_report_render

