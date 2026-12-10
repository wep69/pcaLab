# Package index

## Package overview

- [`pcaLab-package`](https://wep69.github.io/pcaLab/reference/pcaLab-package.md)
  [`pcaLab`](https://wep69.github.io/pcaLab/reference/pcaLab-package.md)
  : pcaLab: Teaching, Inference, Robustness, and Advanced Principal
  Component Analysis

## Core PCA and data contracts

- [`pca_fit()`](https://wep69.github.io/pcaLab/reference/pca_fit.md)
  [`print(`*`<pca_fit>`*`)`](https://wep69.github.io/pcaLab/reference/pca_fit.md)
  [`summary(`*`<pca_fit>`*`)`](https://wep69.github.io/pcaLab/reference/pca_fit.md)
  [`print(`*`<summary.pca_fit>`*`)`](https://wep69.github.io/pcaLab/reference/pca_fit.md)
  [`fitted(`*`<pca_fit>`*`)`](https://wep69.github.io/pcaLab/reference/pca_fit.md)
  [`residuals(`*`<pca_fit>`*`)`](https://wep69.github.io/pcaLab/reference/pca_fit.md)
  [`predict(`*`<pca_fit>`*`)`](https://wep69.github.io/pcaLab/reference/pca_fit.md)
  [`plot(`*`<pca_fit>`*`)`](https://wep69.github.io/pcaLab/reference/pca_fit.md)
  : Fit Principal Component Analysis and advanced variants
- [`pca_preprocess()`](https://wep69.github.io/pcaLab/reference/pca_preprocess.md)
  : Preprocess data for PCA
- [`pca_reconstruct()`](https://wep69.github.io/pcaLab/reference/pca_reconstruct.md)
  : Reconstruct observations from retained principal components
- [`pca_data()`](https://wep69.github.io/pcaLab/reference/pca_data.md)
  [`print(`*`<pca_data>`*`)`](https://wep69.github.io/pcaLab/reference/pca_data.md)
  : Construct a validated PCA data contract
- [`pca_validate_data()`](https://wep69.github.io/pcaLab/reference/pca_validate_data.md)
  : Validate a PCA data contract
- [`pca_object_audit()`](https://wep69.github.io/pcaLab/reference/pca_object_audit.md)
  : Inspect compatibility of a stored PCA fit
- [`pca_upgrade_fit()`](https://wep69.github.io/pcaLab/reference/pca_upgrade_fit.md)
  : Explicitly upgrade the schema of a compatible legacy fit
- [`pca_doctor()`](https://wep69.github.io/pcaLab/reference/pca_doctor.md)
  : Diagnose whether standard PCA assumptions and data geometry are
  suitable
- [`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)
  : Report optional engine capabilities
- [`pca_simulate()`](https://wep69.github.io/pcaLab/reference/pca_simulate.md)
  : Simulate PCA data with known latent structure and optional
  contamination
- [`pca_example_agronomy()`](https://wep69.github.io/pcaLab/reference/pca_example_agronomy.md)
  : Synthetic agronomy dataset for examples and teaching

## Experimental designs and supplementary profiles

- [`pca_design()`](https://wep69.github.io/pcaLab/reference/pca_design.md)
  [`print(`*`<pca_design>`*`)`](https://wep69.github.io/pcaLab/reference/pca_design.md)
  : Register an experimental design for PCA workflows
- [`pca_validate_design()`](https://wep69.github.io/pcaLab/reference/pca_validate_design.md)
  : Validate an experimental design contract
- [`pca_design_audit()`](https://wep69.github.io/pcaLab/reference/pca_design_audit.md)
  : Extract observed experimental design diagnostics
- [`pca_attach_design()`](https://wep69.github.io/pcaLab/reference/pca_attach_design.md)
  : Attach an experimental design to a classical fit without refitting
- [`pca_experiment()`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)
  : Fit PCA of individual observations or treatment means
- [`pca_experiment_scores()`](https://wep69.github.io/pcaLab/reference/pca_experiment_scores.md)
  : Retrieve PCA scores linked to experimental metadata
- [`pca_aggregate()`](https://wep69.github.io/pcaLab/reference/pca_aggregate.md)
  : Aggregate experimental observations into treatment profiles
- [`pca_adjusted_means()`](https://wep69.github.io/pcaLab/reference/pca_adjusted_means.md)
  : Estimate adjusted treatment profiles for PCA
- [`pca_project_replicates()`](https://wep69.github.io/pcaLab/reference/pca_project_replicates.md)
  : Project original observations into a fitted mean-profile PCA
- [`pca_project_centroids()`](https://wep69.github.io/pcaLab/reference/pca_project_centroids.md)
  : Project treatment centroids into an individual-observation PCA
- [`pca_compare_levels()`](https://wep69.github.io/pcaLab/reference/pca_compare_levels.md)
  : Compare experimental PCA levels on common source observations
- [`pca_supplementary()`](https://wep69.github.io/pcaLab/reference/pca_supplementary.md)
  : Project supplementary observations or variables without refitting
  PCA
- [`pca_group()`](https://wep69.github.io/pcaLab/reference/pca_group.md)
  : Add external group summaries and confidence regions to PCA scores

## Structured and incremental PCA

- [`pca_asca()`](https://wep69.github.io/pcaLab/reference/pca_asca.md) :
  ANOVA simultaneous component analysis and extensions
- [`pca_asca_scores()`](https://wep69.github.io/pcaLab/reference/pca_asca_scores.md)
  : ASCA effect and augmented scores
- [`pca_within_between()`](https://wep69.github.io/pcaLab/reference/pca_within_between.md)
  : Common-scale within- and between-unit PCA
- [`pca_multiblock()`](https://wep69.github.io/pcaLab/reference/pca_multiblock.md)
  : Multiblock PCA by block scaling and concatenation
- [`pca_incremental_init()`](https://wep69.github.io/pcaLab/reference/pca_incremental_init.md)
  : Initialize an incremental PCA state
- [`pca_incremental_update()`](https://wep69.github.io/pcaLab/reference/pca_incremental_update.md)
  : Update an incremental PCA state with a batch
- [`pca_incremental_finalize()`](https://wep69.github.io/pcaLab/reference/pca_incremental_finalize.md)
  : Finalize an incremental PCA state

## Dimensionality, diagnostics and inference

- [`pca_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_ncomp.md)
  : Select the number of PCA components using multiple criteria
- [`pca_parallel()`](https://wep69.github.io/pcaLab/reference/pca_parallel.md)
  : Parallel analysis for PCA
- [`pca_cv()`](https://wep69.github.io/pcaLab/reference/pca_cv.md) :
  Masked cross-validation for PCA dimensionality
- [`pca_broken_stick()`](https://wep69.github.io/pcaLab/reference/pca_broken_stick.md)
  : Broken-stick expected proportions
- [`pca_test()`](https://wep69.github.io/pcaLab/reference/pca_test.md) :
  Permutation tests for global PCA structure, axes, and variable
  contributions
- [`pca_associate()`](https://wep69.github.io/pcaLab/reference/pca_associate.md)
  : Associate original variables with principal components
- [`pca_diagnose()`](https://wep69.github.io/pcaLab/reference/pca_diagnose.md)
  : PCA influence and outlier diagnostics
- [`pca_compare()`](https://wep69.github.io/pcaLab/reference/pca_compare.md)
  : Compare PCA methods on common metrics

## Variable metrics and Ovalles-Collins

- [`pca_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_variable_metrics.md)
  : Exact variable metrics for centered classical PCA
- [`pca_ovalles_collins()`](https://wep69.github.io/pcaLab/reference/pca_ovalles_collins.md)
  : Select variables using the Ovalles-Collins criterion
- [`pca_oc_sensitivity()`](https://wep69.github.io/pcaLab/reference/pca_oc_sensitivity.md)
  : Sensitivity of the Ovalles-Collins variable selection criterion
- [`pca_variable_rank()`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)
  : Rank variables on selected classical PCA axes
- [`pca_variable_redundancy()`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)
  : Screen redundant variables with complete-linkage absolute
  correlation
- [`pca_variable_consensus()`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)
  : Compare descriptive variable rankings across experimental PCA levels

## Bootstrap, alignment and stability

- [`pca_boot()`](https://wep69.github.io/pcaLab/reference/pca_boot.md) :
  Bootstrap PCA uncertainty with component alignment
- [`pca_boot_plan()`](https://wep69.github.io/pcaLab/reference/pca_boot_plan.md)
  : Define an explicit case-bootstrap plan for classical PCA
- [`pca_boot_control()`](https://wep69.github.io/pcaLab/reference/pca_boot_control.md)
  : Configure batched bootstrap execution
- [`pca_boot_sample()`](https://wep69.github.io/pcaLab/reference/pca_boot_sample.md)
  : Draw one design-preserving bootstrap sample
- [`pca_boot_design()`](https://wep69.github.io/pcaLab/reference/pca_boot_design.md)
  : Refit PCA under a design-preserving case bootstrap
- [`pca_align_draw()`](https://wep69.github.io/pcaLab/reference/pca_align_draw.md)
  : Align one classical PCA bootstrap draw without rotating individual
  eigenaxes
- [`pca_boot_align()`](https://wep69.github.io/pcaLab/reference/pca_boot_align.md)
  : Align design-bootstrap draws and summarize axis and subspace
  stability
- [`pca_boot_variable_metrics()`](https://wep69.github.io/pcaLab/reference/pca_boot_variable_metrics.md)
  : Bootstrap uncertainty of classical PCA variable metrics
- [`pca_boot_oc()`](https://wep69.github.io/pcaLab/reference/pca_boot_oc.md)
  : Bootstrap sensitivity of the Ovalles-Collins selection rule
- [`pca_stability()`](https://wep69.github.io/pcaLab/reference/pca_stability.md)
  : Assess component and subspace stability

## Clustering and consensus

- [`pca_cluster()`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)
  [`print(`*`<pca_cluster>`*`)`](https://wep69.github.io/pcaLab/reference/pca_cluster.md)
  : Cluster observations based on PCA scores
- [`pca_cluster_hierarchical()`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)
  : Hierarchical clustering of fitted PCA rows or a numeric matrix
- [`pca_cluster_partition()`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md)
  : Partition clustering of active PCA rows
- [`pca_cluster_density()`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md)
  : Density clustering of active PCA rows
- [`pca_cluster_probabilistic()`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)
  : Gaussian mixture clustering of active PCA rows
- [`pca_cluster_fuzzy()`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md)
  : Fuzzy c-means clustering of active PCA rows
- [`pca_cluster_validate()`](https://wep69.github.io/pcaLab/reference/pca_cluster_validate.md)
  : Validate a fitted clustering
- [`pca_cluster_grid()`](https://wep69.github.io/pcaLab/reference/pca_cluster_grid.md)
  : Evaluate named clustering candidates
- [`pca_cluster_evaluate()`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)
  [`print(`*`<pca_cluster_evaluate>`*`)`](https://wep69.github.io/pcaLab/reference/pca_cluster_evaluate.md)
  : Evaluate clustering across candidate values of k
- [`pca_cluster_compare()`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)
  [`print(`*`<pca_cluster_compare>`*`)`](https://wep69.github.io/pcaLab/reference/pca_cluster_compare.md)
  : Compare clustering methods in a common input space
- [`pca_cluster_stability()`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)
  [`print(`*`<pca_cluster_stability>`*`)`](https://wep69.github.io/pcaLab/reference/pca_cluster_stability.md)
  : Conditional clustering stability on fixed input geometry
- [`pca_boot_cluster()`](https://wep69.github.io/pcaLab/reference/pca_boot_cluster.md)
  : Cluster stability after design-aware PCA refitting
- [`pca_cluster_consensus()`](https://wep69.github.io/pcaLab/reference/pca_cluster_consensus.md)
  : Pairwise consensus from bootstrap hard partitions
- [`pca_cluster_boundary()`](https://wep69.github.io/pcaLab/reference/pca_cluster_boundary.md)
  : Compute cluster boundaries for PCA score plots
- [`pca_cluster_labels()`](https://wep69.github.io/pcaLab/reference/pca_cluster_labels.md)
  : Generate observation labels for PCA score plots
- [`pca_cluster_report()`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)
  [`print(`*`<pca_cluster_report>`*`)`](https://wep69.github.io/pcaLab/reference/pca_cluster_report.md)
  : Generate a descriptive clustering report

## Scientific graphics and interactive geometry

- [`pca_plot()`](https://wep69.github.io/pcaLab/reference/pca_plot.md) :
  Publication-ready PCA figures
- [`pca_theme_publication()`](https://wep69.github.io/pcaLab/reference/pca_theme_publication.md)
  : Publication theme used by pcaLab
- [`pca_plot_style()`](https://wep69.github.io/pcaLab/reference/pca_plot_style.md)
  : Editorial presets for scientific PCA figures
- [`pca_plot_palette()`](https://wep69.github.io/pcaLab/reference/pca_plot_palette.md)
  : Named categorical palette for consistent scientific graphics
- [`pca_style_plot()`](https://wep69.github.io/pcaLab/reference/pca_style_plot.md)
  : Apply a local editorial style to a ggplot or Plotly figure
- [`pca_experiment_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_experiment_plot_data.md)
  : Prepare experimental PCA plot data
- [`pca_plot_experiment()`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment.md)
  : Plot experimental PCA scores and profiles
- [`pca_plot_experiment_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_experiment_compare.md)
  : Compare experimental PCA panels
- [`pca_cluster_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_cluster_plot_data.md)
  : Prepare keyed clustering graphics without refitting
- [`pca_plot_cluster()`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster.md)
  : Scientific figures for clustering and bootstrap consensus
- [`pca_plot_cluster_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_cluster_compare.md)
  : Separate panels of fitted clustering results
- [`pca_variable_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_variable_plot_data.md)
  : Prepare variable contribution graphics without refitting
- [`pca_plot_variable()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable.md)
  : Scientific variable contribution and uncertainty graphics
- [`pca_plot_variable_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_variable_compare.md)
  : Compare variable graphics in separate panels
- [`pca_oc_plot_data()`](https://wep69.github.io/pcaLab/reference/pca_oc_plot_data.md)
  : Prepare Ovalles-Collins graphical data
- [`pca_plot_oc()`](https://wep69.github.io/pcaLab/reference/pca_plot_oc.md)
  : Plot Ovalles-Collins selection and bootstrap sensitivity
- [`pca_plot_oc_compare()`](https://wep69.github.io/pcaLab/reference/pca_plot_oc_compare.md)
  : Compare Ovalles-Collins graphics
- [`pca_3d_data()`](https://wep69.github.io/pcaLab/reference/pca_3d_data.md)
  : Prepare frozen three-dimensional PCA and cluster coordinates
- [`pca_plot_3d()`](https://wep69.github.io/pcaLab/reference/pca_plot_3d.md)
  : Interactive three-dimensional scientific plots
- [`pca_plot_3d_static()`](https://wep69.github.io/pcaLab/reference/pca_plot_3d_static.md)
  : Orthogonal static projections of three-dimensional plots
- [`pca_tour()`](https://wep69.github.io/pcaLab/reference/pca_tour.md) :
  Explore high-dimensional data with projection tours anchored to PCA
- [`pca_tour_compare()`](https://wep69.github.io/pcaLab/reference/pca_tour_compare.md)
  : Compare PCA view with local and guided tour histories

## Export and reproducible reporting

- [`pca_export_plot()`](https://wep69.github.io/pcaLab/reference/pca_export_plot.md)
  : Export a publication-ready PCA figure
- [`pca_export_figure()`](https://wep69.github.io/pcaLab/reference/pca_export_figure.md)
  : Export a scientific figure using an editorial specification
- [`pca_export_batch()`](https://wep69.github.io/pcaLab/reference/pca_export_batch.md)
  : Export a named collection of scientific figures
- [`pca_graphic_audit()`](https://wep69.github.io/pcaLab/reference/pca_graphic_audit.md)
  : Inspect a scientific figure file without rendering it
- [`pca_table()`](https://wep69.github.io/pcaLab/reference/pca_table.md)
  : Create publication-ready PCA tables
- [`pca_export_table()`](https://wep69.github.io/pcaLab/reference/pca_export_table.md)
  : Export a PCA table
- [`pca_report()`](https://wep69.github.io/pcaLab/reference/pca_report.md)
  : Generate a reproducible PCA report
- [`pca_report_data()`](https://wep69.github.io/pcaLab/reference/pca_report_data.md)
  : Assemble a scientific report from a committed analysis
- [`pca_report_render()`](https://wep69.github.io/pcaLab/reference/pca_report_render.md)
  : Render a snapshot-based scientific report

## Explorer and teaching

- [`pca_teach_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_app.md)
  : Launch the interactive PCA teaching laboratory
- [`pca_teach_rotation()`](https://wep69.github.io/pcaLab/reference/pca_teach_rotation.md)
  : Teach planar rotation and weighted linear combinations
- [`pca_teach_variance()`](https://wep69.github.io/pcaLab/reference/pca_teach_variance.md)
  : Teach variance maximization over projection directions
- [`pca_teach_eigen()`](https://wep69.github.io/pcaLab/reference/pca_teach_eigen.md)
  : Teach eigenvalues and eigenvectors in PCA
- [`pca_teach_svd()`](https://wep69.github.io/pcaLab/reference/pca_teach_svd.md)
  : Teach singular value decomposition and its equivalence to PCA
- [`pca_teach_scores()`](https://wep69.github.io/pcaLab/reference/pca_teach_scores.md)
  : Teach scores
- [`pca_teach_loadings()`](https://wep69.github.io/pcaLab/reference/pca_teach_loadings.md)
  : Teach loadings and variable-component relationships
- [`pca_teach_reconstruction()`](https://wep69.github.io/pcaLab/reference/pca_teach_reconstruction.md)
  : Teach low-rank reconstruction
- [`pca_teach_scaling()`](https://wep69.github.io/pcaLab/reference/pca_teach_scaling.md)
  : Teach the effects of scaling
- [`pca_teach_ncomp()`](https://wep69.github.io/pcaLab/reference/pca_teach_ncomp.md)
  : Teach component-number selection
- [`pca_teach_biplot()`](https://wep69.github.io/pcaLab/reference/pca_teach_biplot.md)
  : Teach biplot geometry
- [`pca_explorer_analyze()`](https://wep69.github.io/pcaLab/reference/pca_explorer_analyze.md)
  : Run a reproducible pcaLab Explorer analysis without a browser
- [`pca_explorer_app()`](https://wep69.github.io/pcaLab/reference/pca_explorer_app.md)
  : Launch the integrated pcaLab Explorer
- [`pca_teach_lab_data()`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_data.md)
  : Compute the advanced PCA teaching laboratory
- [`pca_teach_lab_app()`](https://wep69.github.io/pcaLab/reference/pca_teach_lab_app.md)
  : Launch the advanced interactive PCA teaching laboratory
