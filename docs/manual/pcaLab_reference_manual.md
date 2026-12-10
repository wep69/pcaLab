# pcaLab reference manual

Development edition 0.8.0.9021. Static reading edition; examples not executed.


## Core PCA


### pca_fit

Fit Principal Component Analysis and advanced variants

Source: `R/fit.R:34`. Primary vignette: `v02-classical-preprocessing-interpretation`.


**Description**

A unified interface for classical and advanced PCA engines.


**Usage**


```r
pca_fit(
  data,
  method = c("classical", "weighted", "nipals", "em", "ppca", "bayesian", "robust",
    "cellwise", "sparse", "robust_sparse", "rpca", "kernel", "nlpca", "shrinkage",
    "logistic", "glmpca", "compositional", "functional", "dynamic", "multilevel",
    "multiblock", "randomized", "incremental"),
  center = TRUE,
  scale = FALSE,
  ncomp = NULL,
  transform = c("none", "log1p", "sqrt"),
  weights = NULL,
  ...
)

print.pca_fit(x, ...)

summary.pca_fit(object, ...)

print.summary.pca_fit(x, ...)

fitted.pca_fit(object, ...)

residuals.pca_fit(object, original_scale = TRUE, ...)

predict.pca_fit(object, newdata, ncomp = object$ncomp, ...)

plot.pca_fit(x, ...)
```


**Arguments**

- `data`: Numeric matrix/data frame, or a `pca_data` object for ordinary matrix engines. Specialized engines use their documented input.

- `method`: PCA engine. See `pca_capabilities()`.

- `center`: Logical; center variables before fitting.

- `scale`: Scaling method accepted by `pca_preprocess()`.

- `ncomp`: Number of retained components. `NULL` uses the maximum meaningful rank for most engines.

- `transform`: Optional element-wise preprocessing transformation: `"none"`, `"log1p"`, or `"sqrt"`. Specialized data-type engines may require `"none"`.

- `weights`: Optional observation weights for weighted PCA.

- `...`: Engine-specific arguments.

- `x`: A `pca_fit` object.

- `object`: A `pca_fit` object.

- `original_scale`: Return residuals in the original measurement scale.

- `newdata`: New observations with the original variables. Named columns must match the training variables; unnamed matrices are allowed only for the canonical V1, V2, ... naming convention.


**Returns**

An object of class `pca_fit`.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
# Classical standardized PCA on Fisher's iris measurements
fit <- pca_fit(iris[, 1:4], method = "classical", center = TRUE, scale = TRUE)
summary(fit)
head(predict(fit, iris[1:5, 1:4]))

# Observation-weighted PCA
pca_fit(iris[, 1:4], method = "weighted", ncomp = 2,
        weights = seq_len(nrow(iris)))

# Compositional PCA on a small parts matrix
parts <- matrix(c(1, 2, 3, 2, 5, 4, 4, 3, 2), nrow = 3, byrow = TRUE)
pca_fit(parts, method = "compositional", coordinate = "ilr", ncomp = 2)

# Synthetic agronomy with heterogeneous physical units.
ex <- pca_example_agronomy(seed = 7)
fa <- pca_fit(ex$data, scale = TRUE, ncomp = 2)
summary(fa)
```


### pca_data

Construct a validated PCA data contract

Source: `R/data-contract.R:56`. Primary vignette: `v12-data-contracts`.


**Description**

Stores a numeric response matrix and keyed observation and variable metadata. Metadata are matched by identifier, not by row position. This contract does not yet define experimental units or exchangeability.


**Usage**


```r
pca_data(data, observation_id = NULL, metadata = NULL,
  variable_metadata = NULL, missing = c("keep", "fail"),
  constant = c("flag", "fail"))
print.pca_data(x, ...)
```


**Arguments**

- `data`: Numeric matrix or data frame, at least two rows and one column.

- `observation_id`: Optional unique row identifiers; defaults to row names or generated identifiers.

- `metadata`: Optional data frame with key `observation_id`.

- `variable_metadata`: Optional data frame with key `variable_id` matching the response column names.

- `missing`: Policy `"keep"` or `"fail"`; no rows are removed.

- `constant`: Policy `"flag"` or `"fail"` for constant variables or variables with fewer than two observed values. Entirely missing variables are always rejected.

- `x`: A `pca_data` object.

- `...`: Unused.


**Returns**

A versioned S3 `pca_data` object with matrix `data`, aligned `metadata`, `variable_metadata`, policies and diagnostic `audit`. The print method returns it invisibly.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
d <- pca_data(iris[, 1:4])
pca_validate_data(d)
f <- pca_fit(d, scale = TRUE, ncomp = 2)

X <- matrix(1:12, 4, dimnames = list(letters[1:4], c("N", "P", "K")))
m <- data.frame(observation_id = rev(letters[1:4]), block = c(2, 2, 1, 1))
pca_data(X, metadata = m)$metadata

X[1, 1] <- NA_real_
pca_data(X, missing = "keep")$audit
```


### pca_validate_data

Validate a PCA data contract

Source: `R/data-contract.R:104`. Primary vignette: `v12-data-contracts`.


**Description**

Checks schema, identifiers, metadata alignment, policies, and audit consistency at the public boundary.


**Usage**


```r
pca_validate_data(object)
```


**Arguments**

- `object`: A `pca_data` object.


**Returns**

The unchanged object, invisibly; invalid or stale contracts error.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_validate_data(pca_data(iris[, 1:4]))

X <- matrix(1:8, 4)
pca_validate_data(pca_data(X, observation_id = letters[1:4]))

X[1, 1] <- NA_real_
pca_validate_data(pca_data(X, missing = "keep"))

# Reject a duplicated observation key rather than silently merging rows.
x <- matrix(1:8, nrow = 4)
d <- pca_data(x, observation_id = letters[1:4])
d$metadata$observation_id[2] <- d$metadata$observation_id[1]
stopifnot(inherits(try(pca_validate_data(d), silent = TRUE), "try-error"))
```


### pca_design

Register an experimental design for PCA workflows

Source: `R/design-contract.R:84`. Primary vignette: `v13-design-contracts`.


**Description**

Records the experimental structure without fitting a model or establishing exchangeability. No observations are deleted.


**Usage**


```r
pca_design(data, treatment, block = NULL,
  design = c("CRD", "RCBD", "factorial", "split_plot", "repeated", "custom"),
  unit = NULL, time = NULL, fixed = treatment, random = character(),
  within = character(), nested = list(), crossed = list(),
  replicate = NULL, whole_plot = NULL, whole_plot_factors = character())
print.pca_design(x, ...)
```


**Arguments**

- `data`: A `pca_data` contract or metadata data frame with unique `observation_id` keys.

- `treatment`: Names of categorical treatment columns; numeric labels are treated as levels, not continuous effects.

- `block`: Optional block column.

- `design`: Design label: completely randomized (CRD), randomized complete block (RCBD), factorial, split-plot, repeated measures or custom.

- `unit`: Optional column with globally unique experimental-unit labels (repeated rows of a unit share its label). If absent, observation identifiers are assumed to identify units, and this assumption is flagged.

- `time`: Optional finite numeric, Date or ordered-factor time column.

- `fixed,random`: Names of disjoint fixed and random factors. Each treatment factor must be declared in one of these.

- `within`: Treatment factors permitted to vary within experimental units.

- `nested`: Named list mapping globally identified child levels to one or more parent columns. Qualify reused child labels by their parents before constructing the contract.

- `crossed`: List of character vectors of declared crossed factors. Missing observed combinations are flagged.

- `replicate`: Optional replicate label, constant within unit. Labels do not establish independence.

- `whole_plot`: Optional globally identified whole-plot column. Subplot units must belong to one whole plot.

- `whole_plot_factors`: Treatment factors assigned at whole-plot level.

- `x`: A design contract.

- `...`: Unused.


**Details**

Cell counts are based on observed levels only; entirely absent planned levels require a separate design manifest. Unit balance is based on counts of distinct declared units per cell, not numbers of measurements. Multiple rows at a unit/time/within-treatment occasion are flagged as potential subsampling or pseudoreplication. Equal counts do not establish independence, randomization, estimability or orthogonality. The split-plot contract records whole-plot assignments but does not select the error stratum or generate permutations. A time-varying treatment must be declared in `within`. The contract does not modify the existing PCA or ASCA engines.


**Returns**

A versioned S3 `pca_design` object with keyed metadata, factor declarations, unit identifiers and an audit. Print returns the object invisibly.


**References**

Camacho J, Ezenarro J, Schorn-Garcia D, Westerhuis JA (2026). From Design of Experiments to Analysis of Variance of Multivariate Data: A Tutorial Review on ANOVA Simultaneous Component Analysis. Journal of Chemometrics 40, e70151. <https://doi.org/10.1002/cem.70151>.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
m <- data.frame(observation_id = letters[1:6],
  trt = rep(c("A", "B"), 3), block = rep(1:3, each = 2))
pca_design(m, "trt", block = "block", design = "RCBD")

m <- data.frame(observation_id = letters[1:8],
  plot = rep(1:4, each = 2), trt = rep(c("A", "B"), each = 4),
  day = rep(c(0, 30), 4))
pca_design(m, "trt", unit = "plot", time = "day", design = "repeated")

m <- expand.grid(A = c("low", "high"), B = c("dry", "wet"), rep = 1:2)
m$observation_id <- paste0("p", seq_len(nrow(m)))
pca_design(m[-1, ], c("A", "B"), design = "factorial",
  crossed = list(c("A", "B")))
```


### pca_validate_design

Validate an experimental design contract

Source: `R/design-contract.R:232`. Primary vignette: `v13-design-contracts`.


**Description**

Rebuilds the contract to detect stale or noncanonical fields and optionally checks metadata by observation identifier.


**Usage**


```r
pca_validate_design(object, data = NULL)
```


**Arguments**

- `object`: A `pca_design` object.

- `data`: Optional keyed metadata or `pca_data` object to check for matching keys and metadata values. Extra metadata columns are allowed.


**Returns**

The unchanged object invisibly; errors on invalid or incompatible inputs.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
d <- pca_design(m, "trt")
pca_validate_design(d)
pca_validate_design(d, m[4:1, ])
x <- pca_data(matrix(1:8, 4), observation_id = letters[1:4], metadata = m)
pca_validate_design(d, x)

# Negative control: a metadata table omitting one known observation.
m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
d <- pca_design(m, "trt")
stopifnot(inherits(try(pca_validate_design(d, m[-1, ]),
                      silent = TRUE), "try-error"))
```


### pca_design_audit

Extract observed experimental design diagnostics

Source: `R/design-contract.R:261`. Primary vignette: `v13-design-contracts`.


**Description**

Returns observed cell counts, unit counts, occasion counts, layout diagnostics and dependence flags. Exchangeability remains unassessed.


**Usage**


```r
pca_design_audit(object)
```


**Arguments**

- `object`: A `pca_design` object.


**Returns**

A list of audit summaries. `row_iid_blocked_by_structure` flags declared dependence or design constraints; even if false, it does not certify row independence.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, 3))
pca_design_audit(pca_design(m, "trt"))$treatment_cells
m$block <- rep(1:3, each = 2)
pca_design_audit(pca_design(m[-1, ], "trt", "block", "RCBD"))$block_cells
m$plot <- rep(1:3, each = 2); m$trt <- rep(1:3, each = 2)
pca_design_audit(pca_design(m, "trt", unit = "plot"))$potential_pseudoreplication
```


### pca_object_audit

Inspect compatibility of a stored PCA fit

Source: `R/compatibility.R:16`. Primary vignette: `v13-design-contracts`.


**Description**

Inspect compatibility of a stored PCA fit.


**Usage**


```r
pca_object_audit(fit)
```


**Arguments**

- `fit`: A pca_fit object (including legacy S3 fits).


**Details**

Structural checks do not establish numerical validity or safe loading of untrusted serialized objects. Automatic migration is limited to classical and incremental fits with the known layout; other methods require review.


**Returns**

A list of structural issues, backend callbacks and migration status.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_object_audit(pca_fit(iris[, 1:4], ncomp = 2))
f <- pca_fit(iris[, 1:4]); f$schema_version <- NULL; f$version <- "0.1.0"
pca_object_audit(f)
pca_object_audit(pca_fit(iris[, 1:4], method = "incremental", ncomp = 2))
```


### pca_upgrade_fit

Explicitly upgrade the schema of a compatible legacy fit

Source: `R/compatibility.R:109`. Primary vignette: `v13-design-contracts`.


**Description**

Explicitly upgrade the schema of a compatible legacy fit.


**Usage**


```r
pca_upgrade_fit(fit)
```


**Arguments**

- `fit`: A classical or incremental pca_fit object.


**Returns**

A copy with schema metadata added. Numerical fields and creation version are preserved, including historical inference (not revalidated).


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_upgrade_fit(f)
f$schema_version <- NULL; f$version <- "0.1.0"
g <- pca_upgrade_fit(f); identical(f$scores, g$scores)
h <- pca_fit(iris[, 1:4], method = "incremental", ncomp = 2)
pca_upgrade_fit(h)
```


### pca_attach_design

Attach an experimental design to a classical fit without refitting

Source: `R/compatibility.R:135`. Primary vignette: `v13-design-contracts`.


**Description**

Attach an experimental design to a classical fit without refitting.


**Usage**


```r
pca_attach_design(fit, design, data = NULL)
```


**Arguments**

- `fit`: A classical pca_fit object.

- `design`: A validated pca_design object.

- `data`: Optional pca_data contract, required if the original fit was not constructed from one. The raw matrix must exactly match the stored fit.


**Returns**

A copy with keyed contracts attached; no inference is performed.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_fit(d, ncomp = 2)
pca_attach_design(f, pca_design(d, "trt"))
pca_attach_design(pca_fit(d$data, ncomp = 2), pca_design(d, "trt"), d)
m <- m[150:1, ]; pca_attach_design(f, pca_design(m, "trt"))
```


### pca_experiment

Fit PCA of individual observations or treatment means

Source: `R/experiment.R:51`. Primary vignette: `v14-observations-and-means`.


**Description**

Centered classical PCA of individual observations or observed treatment/time cell profiles, with equal weight for each fitted row. Adjusted means require an explicit model; does not test factor effects. Row-wise inference and resampling are disabled.


**Usage**


```r
pca_experiment(data, design, level = "individual", method = "classical",
  center = TRUE, scale = TRUE, ncomp = NULL,
  transform = c("none", "log1p", "sqrt"), weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"),
  formula = NULL, random = character(),
  marginal_weights = c("equal", "proportional"), at = list())
```


**Arguments**

- `data`: Validated pca_data contract with complete, nonconstant variables.

- `design`: Compatible pca_design contract.

- `level`: "individual", "means", "weighted_means" or "adjusted_means".

- `method`: Only "classical" is currently implemented.

- `center`: Must be TRUE.

- `scale`: Scaling method accepted by pca_preprocess; defaults to unit variance.

- `ncomp`: Optional positive integer not exceeding the structural rank limit.

- `transform`: Element-wise transformation accepted by pca_fit, applied after aggregation.

- `weights`: Within-cell weights for weighted_means; see `pca_aggregate`.

- `formula, random, marginal_weights, at`: Model settings for adjusted_means; see `pca_adjusted_means`.

- `unit_policy`: Handling of multiple rows in a unit and cell; see `pca_aggregate`.


**Details**

Mean profiles are calculated on the original scale before transformations. All treatment factors and any declared time define cells. No absent cells are imputed. The original data, design, and membership are kept in `fit$extra$aggregation`. Weighting observations within cells is not weighted PCA across cells. Adjusted means are stored separately in `fit$extra$adjustment`; all fitted profiles receive equal PCA weight.


**Returns**

A pca_fit object.


**Examples**

6 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_experiment(d, pca_design(d, "trt"), ncomp = 2)
head(pca_experiment_scores(f))

m <- expand.grid(trt = c("A", "B", "C"), block = 1:3)
m$observation_id <- paste0("plot", seq_len(nrow(m)))
X <- cbind(yield = seq_len(nrow(m)), height = c(3, 5, 4, 6, 2, 8, 7, 9, 1))
d <- pca_data(X, observation_id = m$observation_id, metadata = m)
pca_experiment(d, pca_design(m[9:1, ], "trt", "block", "RCBD"))

m <- data.frame(observation_id = letters[1:6], trt = rep(c("A", "B"), each = 3),
                plot = rep(1:2, each = 3), day = rep(1:3, 2))
d <- pca_data(cbind(y = 1:6, z = c(2, 4, 3, 6, 5, 8)),
              observation_id = m$observation_id, metadata = m)
f <- pca_experiment(d, pca_design(d, "trt", unit = "plot", time = "day",
                                 design = "repeated"))
f$extra$experiment$n_units

# Arithmetic treatment means; compare to individual geometry separately.
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
pca_experiment(d, pca_design(d, "trt"), level = "means")

# Explicit within-cell weights.
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_experiment(d, pca_design(d, "trt"), level = "weighted_means", weights = w)

if (requireNamespace("emmeans", quietly = TRUE)) {
  pca_experiment(d, pca_design(d, "trt"), level = "adjusted_means",
                 formula = ~ trt)
}
```


### pca_aggregate

Aggregate experimental observations into treatment profiles

Source: `R/aggregate.R:32`. Primary vignette: `v14-observations-and-means`.


**Description**

Construct descriptive arithmetic or weighted profiles for observed combinations of all treatment factors and declared time.


**Usage**


```r
pca_aggregate(data, design, weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"))
```


**Arguments**

- `data`: Validated pca_data contract with complete responses.

- `design`: Compatible pca_design contract.

- `weights`: NULL, one numeric metadata column name, or a positive finite numeric vector named by all observation IDs.

- `unit_policy`: Policy for multiple rows per unit/cell: error (default), equal_units, or equal_rows.


**Details**

Weights are normalized within cells, or within units followed by equal unit weighting under equal_units. No cells are imputed and no observations are discarded. The means are computed on the original response scale. Group IDs follow first appearance and are local to the aggregation. No adjustment for blocks, inference, or claim of independence is made.


**Returns**

An S3 pca_aggregation list with aggregate pca_data contract, cell metadata, membership and effective weights, original data and design, and aggregation settings.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
pca_aggregate(d, pca_design(d, "trt"))$data$data

m <- data.frame(observation_id = letters[1:6], trt = rep(LETTERS[1:3], each=2),
                w = c(1, 3, 2, 1, 4, 1))
d <- pca_data(cbind(y=1:6, z=c(2,5,3,9,8,4)), observation_id=m$observation_id,
              metadata=m)
pca_aggregate(d, pca_design(d,"trt"), weights="w")$membership

m$unit <- c("u1", "u1", "u2", "u3", "u4", "u5")
d <- pca_data(d$data, metadata=m)
pca_aggregate(d, pca_design(d,"trt",unit="unit"), unit_policy="equal_units")$groups
```


### pca_experiment_scores

Retrieve PCA scores linked to experimental metadata

Source: `R/experiment.R:141`. Primary vignette: `v14-observations-and-means`.


**Description**

Returns a data frame with metadata and scores in fitted row order. Individual fits include .pca_unit_id; mean and adjusted-mean fits include cell IDs and observation/unit counts, not individual unit IDs. Conflicting metadata names are rejected rather than overwritten.


**Usage**


```r
pca_experiment_scores(fit)
```


**Arguments**

- `fit`: Fit created by pca_experiment.


**Returns**

A keyed data frame.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_experiment(d, pca_design(d, "trt"), ncomp = 2)
head(pca_experiment_scores(f))

m <- expand.grid(trt = c("A", "B"), block = 1:3)
m$observation_id <- letters[1:6]
d <- pca_data(cbind(y = 1:6, z = c(1, 4, 3, 2, 6, 5)),
              observation_id = m$observation_id, metadata = m)
f <- pca_experiment(d, pca_design(m[6:1, ], "trt", "block", "RCBD"))
pca_experiment_scores(f)

m$plot <- rep(1:2, each = 3); m$trt <- rep(c("A", "B"), each = 3)
m$day <- rep(1:3, 2)
d <- pca_data(d$data, metadata = m)
f <- pca_experiment(d, pca_design(d, "trt", unit = "plot", time = "day",
                                 design = "repeated"))
table(pca_experiment_scores(f)$.pca_unit_id)

# Scores of observed treatment profiles, not individual replicates.
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
pca_experiment_scores(pca_experiment(d, pca_design(d, "trt"), level = "means"))
```


### pca_preprocess

Preprocess data for PCA

Source: `R/preprocess.R:24`. Primary vignette: `v12-data-contracts`.


**Description**

Centers, scales, transforms, audits, and optionally retains missing values.


**Usage**


```r
pca_preprocess(
  data,
  center = TRUE,
  scale = FALSE,
  transform = c("none", "log1p", "sqrt"),
  na_action = c("keep", "omit", "fail")
)
```


**Arguments**

- `data`: Numeric matrix or data frame, or a validated `pca_data` object.

- `center`: Logical; subtract column means.

- `scale`: Scaling method: `FALSE`, `TRUE`, `"none"`, `"uv"`, `"pareto"`,
`"range"`, or `"vast"`.

- `transform`: Optional `"none"`, `"log1p"`, or `"sqrt"` transformation.

- `na_action`: `"keep"`, `"omit"`, or `"fail"`.


**Returns**

A list with processed data and a complete preprocessing audit.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
prep <- pca_preprocess(iris[, 1:4], center = TRUE, scale = "uv")
head(prep$data)
prep$audit

# Preserve covariance units while centering.
ex <- pca_example_agronomy(seed = 7)
pca_preprocess(ex$data, scale = FALSE)$audit
# Explicit nonlinear transformation and missing-row policy.
x <- iris[, 1:4]; x[1, 1] <- NA_real_
pca_preprocess(x, transform = "log1p", scale = TRUE, na_action = "omit")$audit
```


### pca_reconstruct

Reconstruct observations from retained principal components

Source: `R/methods.R:145`. Primary vignette: `v01-foundations-eigen-svd-and-reconstruction`.


**Description**

Reconstruct observations from retained principal components


**Usage**


```r
pca_reconstruct(fit, ncomp = fit$ncomp, original_scale = TRUE)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `ncomp`: Number of components to use.

- `original_scale`: Return reconstruction in original measurement scale.


**Returns**

Reconstructed matrix.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
rec <- pca_reconstruct(fit, ncomp = 2, original_scale = TRUE)
dim(rec)
# rank-2 approximation error in the processed space
sqrt(mean((fit$processed_data - pca_reconstruct(fit, 2, FALSE))^2))

# Full-rank reconstruction in the original units.
full <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 4)
max(abs(as.matrix(iris[, 1:4]) - pca_reconstruct(full)))
```


### pca_doctor

Diagnose whether standard PCA assumptions and data geometry are suitable

Source: `R/preprocess.R:128`. Primary vignette: `v12-data-contracts`.


**Description**

Diagnose whether standard PCA assumptions and data geometry are suitable


**Usage**


```r
pca_doctor(data, scale = TRUE, nonlinear_check = TRUE)
```


**Arguments**

- `data`: Numeric matrix or data frame.

- `scale`: Whether to standardize for the diagnostic PCA.

- `nonlinear_check`: Logical; calculate simple squared-correlation curvature diagnostics.


**Returns**

A structured diagnostic object with findings and suggested PCA families.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_doctor(iris[, 1:4])

# Inspect missingness explicitly.
x <- iris[, 1:4]; x[1, 2] <- NA_real_
pca_doctor(x, nonlinear_check = FALSE)
# Inspect covariance-scale geometry with heterogeneous units.
x <- iris[, 1:4]; x[, 1] <- 100 * x[, 1]
pca_doctor(x, scale = FALSE)
```


### pca_capabilities

Report optional engine capabilities

Source: `R/00-utils.R:251`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

Report optional engine capabilities


**Usage**


```r
pca_capabilities()
```


**Returns**

A data frame describing engines and whether their optional backend is installed.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_capabilities()

# Find engines with installed backends.
subset(pca_capabilities(), available)
# Identify the optional backends needed for unavailable engines.
subset(pca_capabilities(), !available, select = c(method, backend))

# Select an available engine before dispatching an analysis.
caps <- pca_capabilities()
if (any(caps$method == "classical" & caps$available)) {
  pca_fit(iris[, 1:4], method = "classical", ncomp = 2)
}
```


### pca_simulate

Simulate PCA data with known latent structure and optional contamination

Source: `R/simulate.R:31`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

Simulate PCA data with known latent structure and optional contamination


**Usage**


```r
pca_simulate(
  n = 200L,
  p = 10L,
  rank = 3L,
  eigenvalues = NULL,
  noise = 0.3,
  casewise = 0,
  cellwise = 0,
  nonlinear = FALSE,
  seed = 1L
)
```


**Arguments**

- `n`: Number of observations.

- `p`: Number of variables.

- `rank`: Latent rank.

- `eigenvalues`: Latent signal variances.

- `noise`: Standard deviation of isotropic noise.

- `casewise`: Fraction of rows contaminated.

- `cellwise`: Fraction of individual cells contaminated.

- `nonlinear`: If TRUE, append a curved relationship to the first variables.

- `seed`: Random seed.


**Returns**

List with observed data and known truth.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
s <- pca_simulate(n = 150, p = 8, rank = 3,
                   eigenvalues = c(6, 4, 2), noise = 0.2, seed = 1)
dim(s$data)
s$eigenvalues
# recover the planted subspace with classical PCA
fit <- pca_fit(s$data, scale = FALSE)
fit$eigenvalues[1:3]

# Inject casewise contamination for sensitivity analysis.
a <- pca_simulate(n = 80, p = 6, rank = 2, casewise = 0.05, seed = 7)
summary(a$data)
# Increase residual noise while keeping a low-dimensional signal.
b <- pca_simulate(n = 80, p = 6, rank = 2, noise = 1, seed = 7)
dim(b$data)
```


### pca_example_agronomy

Synthetic agronomy dataset for examples and teaching

Source: `R/simulate.R:74`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

This function returns simulated, not empirical, measurements. It is intended
for demonstrations and software tests only.


**Usage**


```r
pca_example_agronomy(seed = 42L)
```


**Arguments**

- `seed`: Random seed.


**Returns**

List with numeric traits and supplementary treatment/block metadata.


**Examples**

5 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
ex <- pca_example_agronomy(seed = 1)
head(ex$data)
table(ex$metadata$treatment)

# Reproduce the same simulated experiment using a fixed seed.
a <- pca_example_agronomy(seed = 12)
stopifnot(identical(a$data, pca_example_agronomy(seed = 12)$data))
# Inspect a different simulated experiment before fitting.
b <- pca_example_agronomy(seed = 22)
summary(b$data)

# Use synthetic treatment means; metadata are supplementary.
ex <- pca_example_agronomy(seed = 7)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
pca_experiment(d, g, level = "means", ncomp = 2, scale = TRUE)
```


## Dimensionality and inference


### pca_ncomp

Select the number of PCA components using multiple criteria

Source: `R/ncomp.R:220`. Primary vignette: `v18-dimension-selection`.


**Description**

Select the number of PCA components using multiple criteria


**Usage**


```r
pca_ncomp(
  x,
  methods = "all",
  cumulative_threshold = 0.9,
  nperm = 199L,
  nboot = 100L,
  cv_folds = 5L,
  seed = NULL
)
```


**Arguments**

- `x`: A `pca_fit` object or numeric data.

- `methods`: Any subset of `"scree"`, `"cumulative"`, `"kaiser"`, `"broken_stick"`,
`"parallel"`, `"permutation"`, `"rmt"`, `"cv"`, `"stability"`, `"ppca_bic"`,
and `"engine_cv"`, or `"all"`. `"engine_cv"` is currently implemented for logistic PCA.

- `cumulative_threshold`: Variance threshold for the cumulative criterion.

- `nperm`: Number of permutations/reference datasets for stochastic criteria.

- `nboot`: Bootstrap resamples for stability criterion.

- `cv_folds`: Number of folds for engine-specific cross-validation when available.

- `seed`: Optional seed.


**Returns**

A consensus object with all recommendations and explicit disagreements.


**Note**

Individual experimental fits currently support only scree and cumulative descriptive criteria.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE)
sel <- pca_ncomp(fit, methods = c("scree", "cumulative", "broken_stick"),
                 nperm = 19, nboot = 20, seed = 1)
sel$recommendations
sel$consensus

# Sensitivity to the cumulative variance target.
pca_ncomp(fit, methods = "cumulative", cumulative_threshold = 0.80)$recommendations
# Parallel analysis on a simulated low-rank example.
s <- pca_simulate(n = 60, p = 5, rank = 2, seed = 7)
pca_ncomp(s$data, methods = "parallel", nperm = 19, seed = 7)$recommendations
```


### pca_parallel

Parallel analysis for PCA

Source: `R/ncomp.R:48`. Primary vignette: `v18-dimension-selection`.


**Description**

Parallel analysis for PCA


**Usage**


```r
pca_parallel(
  x,
  nperm = 499L,
  quantile = 0.95,
  null = c("permutation", "normal"),
  seed = NULL
)
```


**Arguments**

- `x`: A `pca_fit` object or numeric data.

- `nperm`: Number of random reference datasets.

- `quantile`: Reference quantile, usually 0.95.

- `null`: `"permutation"` preserves marginal distributions; `"normal"` simulates independent Gaussian variables.

- `seed`: Optional random seed.


**Returns**

List with observed eigenvalues, null envelopes, and selected dimensionality.


**Note**

Individual experimental fits are rejected until design-aware inference or resampling is implemented.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
# Horn parallel analysis with independent Gaussian reference variables
pa <- pca_parallel(iris[, 1:4], nperm = 49, null = "normal", seed = 1)
pa$k
# Column-wise permutation parallel analysis
pa <- pca_parallel(iris[, 1:4], nperm = 49, null = "permutation", seed = 1)
pa$k

# Sensitivity to the reference quantile, on a synthetic dataset.
s <- pca_simulate(n = 80, p = 6, rank = 2, seed = 7)
pca_parallel(s$data, nperm = 49, quantile = 0.90, seed = 7)$k
```


### pca_cv

Masked cross-validation for PCA dimensionality

Source: `R/ncomp.R:131`. Primary vignette: `v18-dimension-selection`.


**Description**

Masked cross-validation for PCA dimensionality


**Usage**


```r
pca_cv(x, kmax = NULL, repeats = 20L, holdout = 0.1, seed = NULL)
```


**Arguments**

- `x`: A `pca_fit` object or numeric data.

- `kmax`: Maximum number of candidate components.

- `repeats`: Number of random masking repeats.

- `holdout`: Fraction of matrix cells held out per repeat.

- `seed`: Optional random seed.


**Returns**

Cross-validation table and selected component number.


**Note**

Individual experimental fits are rejected until design-aware inference or resampling is implemented.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
cv <- pca_cv(iris[, 1:4], kmax = 4, repeats = 5, seed = 1)
cv$table
cv$k

# Smaller candidate rank and a different held-out fraction.
pca_cv(iris[, 1:4], kmax = 2, repeats = 5, holdout = 0.20, seed = 2)$table
# Simulated latent structure, with a bounded candidate rank.
s <- pca_simulate(n = 60, p = 5, rank = 2, seed = 4)
pca_cv(s$data, kmax = 3, repeats = 5, seed = 4)$table
```


### pca_broken_stick

Broken-stick expected proportions

Source: `R/ncomp.R:21`. Primary vignette: `v18-dimension-selection`.


**Description**

Broken-stick expected proportions


**Usage**


```r
pca_broken_stick(p)
```


**Arguments**

- `p`: Number of components/dimensions.


**Returns**

Expected variance proportions under the broken-stick model.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
bs <- pca_broken_stick(8)
bs
sum(bs)  # proportions sum to one

# Two-dimensional reference.
pca_broken_stick(2)
# Reference in a larger variable space.
head(pca_broken_stick(20))

# Compare observed proportions with the reference at the same dimension.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 4)
cbind(observed = f$eigenvalues / sum(f$eigenvalues),
      reference = pca_broken_stick(4))
```


### pca_test

Permutation tests for global PCA structure, axes, and variable contributions

Source: `R/inference.R:39`. Primary vignette: `v19-permutation-inference`.


**Description**

Implements PCAtest-style Psi, Phi, rank-of-roots, loading-index, and
variable-PC correlation null distributions. Monte Carlo p-values use the
`(b + 1)/(B + 1)` correction so they are never zero.


**Usage**


```r
pca_test(
  x,
  nperm = 999L,
  alpha = 0.05,
  variable_tests = TRUE,
  adjust = "BH",
  seed = NULL
)
```


**Arguments**

- `x`: A `pca_fit` object or numeric data.

- `nperm`: Number of column-wise random permutations.

- `alpha`: Significance level.

- `variable_tests`: Test loading indices and variable-PC correlations.

- `adjust`: Multiple-testing method for variable-level p-values.

- `seed`: Optional seed.


**Returns**

A structured permutation-inference object.


**Note**

Individual experimental fits are rejected until design-aware inference or resampling is implemented.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
tst <- pca_test(fit, nperm = 49, seed = 1)
tst$global
tst$axes

# Global and axis tests only; no variable-level tests.
pca_test(fit, nperm = 19, variable_tests = FALSE, seed = 7)$global
# Alternative multiplicity adjustment for the same variable geometry.
pca_test(fit, nperm = 19, adjust = "holm", seed = 7)$variable_correlation_q
```


### pca_boot

Bootstrap PCA uncertainty with component alignment

Source: `R/inference.R:155`. Primary vignette: `v19-permutation-inference`.


**Description**

Bootstrap PCA uncertainty with component alignment


**Usage**


```r
pca_boot(
  fit,
  nboot = 999L,
  refit = c("same", "classical"),
  conf = 0.95,
  seed = NULL
)
```


**Arguments**

- `fit`: A fitted `pca_fit` object with loadings.

- `nboot`: Number of bootstrap resamples.

- `refit`: `"same"` attempts the same linear engine; `"classical"` evaluates stability of the local PCA geometry.

- `conf`: Confidence level.

- `seed`: Optional seed.


**Returns**

Bootstrap distributions and confidence intervals for eigenvalues, PVE, loadings, and correlations.


**Note**

Legacy processed-row bootstrap. For original-scale refits use `pca_boot_plan` and `pca_boot_design`. Experimental fits are rejected here. Signs are applied consistently; legacy intervals remain uncalibrated and do not screen eigengaps. For design-aware alignment use `pca_boot_align`.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
bt <- pca_boot(fit, nboot = 50, seed = 1)
bt$eigenvalue_ci
bt$sign_stability

# Compare a different nominal interval level.
pca_boot(fit, nboot = 30, conf = 0.90, seed = 2)$eigenvalue_ci
# Covariance geometry, with the classical refit explicitly requested.
f2 <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_boot(f2, nboot = 30, refit = "classical", seed = 3)$sign_stability
```


### pca_boot_plan

Define an explicit case-bootstrap plan for classical PCA

Source: `R/bootstrap-design.R:63`. Primary vignette: `v23-design-bootstrap`.


**Description**

Define an explicit case-bootstrap plan for classical PCA.


**Usage**


```r
pca_boot_plan(fit, scheme, confirm = FALSE)
```


**Arguments**

- `fit`: Centered classical PCA or pca_experiment fit.

- `scheme`: Explicit sampling scheme: iid, stratified, unit, block, whole_plot.

- `confirm`: TRUE only after reviewing exchangeability of sampling units.


**Details**

iid samples rows without design dependence; stratified samples single-row
units within treatment cells; unit samples entire units within between-treatment
and block strata; block samples entire blocks without stratification; whole_plot
samples entire whole plots within block and whole-plot treatment strata.
At least two sampling units per stratum are required. Fixed block strata with
one unit per treatment cannot use unit sampling. Block sampling targets a
population of exchangeable blocks, not conditional inference for fixed blocks.
Arbitrary crossed random effects and unsupported nesting are rejected.


**Returns**

A pca_boot_plan with source fit, sampling groups, strata and assumptions.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
pca_boot_plan(f, "iid", confirm=TRUE)$audit
d <- pca_data(iris[,1:4], metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_plan(f,"stratified",confirm=TRUE)$audit
m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
pca_boot_plan(f,"block",confirm=TRUE)$audit

# Negative control: a sampling design must be explicitly confirmed.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
rejected <- try(pca_boot_plan(f, "iid", confirm = FALSE), silent = TRUE)
stopifnot(inherits(rejected, "try-error"))
```


### pca_boot_control

Configure batched bootstrap execution

Source: `R/bootstrap-execution.R:26`. Primary vignette: `v23-design-bootstrap`.


**Description**

Configure batched bootstrap execution without changing the statistical estimator.


**Usage**


```r
pca_boot_control(workers = 1L, batch_size = 32L,
  max_result_bytes = Inf, keep_projections = TRUE)
```


**Arguments**

- `workers`: Positive integer number of local R processes; one is sequential.

- `batch_size`: Maximum number of attempts transferred per batch.

- `max_result_bytes`: Approximate cumulative task-result budget in bytes (Inf disables).

- `keep_projections`: Retain rotated scores and loadings for each aligned subspace.


**Details**

PSOCK uses an installed copy of the same package version and local library paths. Attempt seeds are assigned before dispatch. There is no automatic retry or fallback on infrastructure errors. The budget is a sum of object.size estimates, not a peak-memory limit; workers duplicate shared input. The compact alignment option retains axes, rotations, covariance and subspace diagnostics, but drops redundant rotated score/loading matrices. Worker thread environment hints may not control all BLAS implementations. Results are intended to agree within numeric tolerance under the same R version, packages, RNG kind and numerical libraries; cross-platform bitwise equality is not promised. Box-Muller normal RNG is not supported in these workflows. Workers must be named explicitly after the dots in clustering calls.


**Returns**

A pca_boot_control object for design refits, alignment and clustering.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_boot_control()
pca_boot_control(workers=2, batch_size=20)
pca_boot_control(keep_projections=FALSE, max_result_bytes=128*1024^2)

# Apply a sequential memory-saving specification to a small refit job.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
ctl <- pca_boot_control(workers = 1, batch_size = 2)
pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                nboot = 5, seed = 42, control = ctl)$ledger
```


### pca_boot_sample

Draw one design-preserving bootstrap sample

Source: `R/bootstrap-design.R:177`. Primary vignette: `v23-design-bootstrap`.


**Description**

Draw one design-preserving bootstrap sample.


**Usage**


```r
pca_boot_sample(plan, seed = NULL)
```


**Arguments**

- `plan`: A plan from pca_boot_plan.

- `seed`: Optional nonnegative integer seed; restores caller RNG state when supplied.


**Details**

Repeated units and lower-level entities receive new identifiers in
each independent sampled copy; all rows of a sampled entity are retained.


**Returns**

Original-scale sampled data, reconstructed design, and source mapping.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4],ncomp=2)
pca_boot_sample(pca_boot_plan(f,"iid",TRUE),seed=1)$map
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),ncomp=2)
pca_boot_sample(pca_boot_plan(f,"stratified",TRUE),seed=2)$data$metadata
m <- expand.grid(day=1:3,plot=1:6); m$trt <- rep(rep(LETTERS[1:2],each=3),each=3)
m$observation_id <- paste0("p",1:18)
d <- pca_data(cbind(y=1:18,z=sin(1:18)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt",unit="plot",time="day",design="repeated"),ncomp=1)
pca_boot_sample(pca_boot_plan(f,"unit",TRUE),seed=3)$design$audit$n_units
```


### pca_boot_design

Refit PCA under a design-preserving case bootstrap

Source: `R/bootstrap-design.R:232`. Primary vignette: `v23-design-bootstrap`.


**Description**

Refit PCA under a design-preserving case bootstrap.


**Usage**


```r
pca_boot_design(plan, nboot = 999L, seed = NULL, keep_fits = FALSE,
  control = NULL)
```


**Arguments**

- `plan`: A validated pca_boot_plan.

- `nboot`: Number of attempted samples (no replacement of failed attempts).

- `seed`: Optional nonnegative integer seed.

- `keep_fits`: Keep complete successful fits in addition to compact geometry.

- `control`: Optional execution settings from `pca_boot_control`.


**Details**

Sequential execution is the default. Use an explicit execution control for local PSOCK workers, batch sizing, and approximate task-result storage limits. See `pca_boot_control`. Refits original-scale aggregation, model means, preprocessing and PCA.
Failed or warning-producing draws are retained in the ledger, not retried.
Eigenvalues, loadings, correlations and scores are in raw draw-specific order.
No confidence intervals or component matching are calculated here. Full fits
can be large; use small nboot during exploratory checks. The bootstrap is
conditional on the specified empirical sampling scheme, not a randomization test.


**Returns**

List of unaligned draws, per-attempt status, sampling maps and settings.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_boot_design(pca_boot_plan(f,"iid",TRUE),nboot=5,seed=1)$ledger
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_design(pca_boot_plan(f,"stratified",TRUE),nboot=5,seed=2)$n_valid
m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
pca_boot_design(pca_boot_plan(f,"block",TRUE),nboot=5,seed=3)$ledger
```


### pca_align_draw

Align one classical PCA bootstrap draw without rotating individual eigenaxes

Source: `R/bootstrap-alignment.R:70`. Primary vignette: `v24-alignment-and-subspaces`.


**Description**

Align one classical PCA bootstrap draw without rotating individual eigenaxes.


**Usage**


```r
pca_align_draw(fit, draw, gap_tol = 0.05, min_similarity = 0.7)
```


**Arguments**

- `fit`: Reference centered classical PCA fit.

- `draw`: One valid compact draw from pca_boot_design.

- `gap_tol`: Relative eigengap at or below which axes are flagged.

- `min_similarity`: Minimum absolute matched eigenvector inner product.


**Details**

Global assignment maximizes the sum of absolute inner products.
Signs and permutations act on loadings, scores and correlations together.
Eigenvalues and PVE are permuted only. Small adjacent gaps (including the
first omitted eigenvalue) flag axes; flagged values remain diagnostic only.
Nested subspaces use original spectral order, not matched order. Procrustes
rotations are separate and return a full score covariance, not eigenvalues.
Thresholds are descriptive diagnostics, not calibrated statistical tests.


**Returns**

Matched axes, eligibility flags and separate nested spectral subspaces.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=1)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]])$axis
f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=2)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]],gap_tol=.1)$subspaces
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=1)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=3)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]],min_similarity=.9)$axis
```


### pca_boot_align

Align design-bootstrap draws and summarize axis and subspace stability

Source: `R/bootstrap-alignment.R:143`. Primary vignette: `v24-alignment-and-subspaces`.


**Description**

Align design-bootstrap draws and summarize axis and subspace stability.


**Usage**


```r
pca_boot_align(boot, gap_tol = 0.05, min_similarity = 0.7, control = NULL)
```


**Arguments**

- `boot`: Raw pca_design_bootstrap from pca_boot_design.

- `gap_tol`: Relative adjacent eigengap diagnostic.

- `min_similarity`: Minimum matched-axis similarity.

- `control`: Optional execution settings from `pca_boot_control`.


**Details**

Sequential execution is the default. Use an explicit execution control for local PSOCK workers, batch sizing, and approximate task-result storage limits. See `pca_boot_control`. Retains attempted indices and distinguishes failed refits, failed
alignment and flagged axes. Fractions report their denominators explicitly.
No intervals, p-values or rotated-axis eigenvalues are produced.


**Returns**

Aligned draws, alignment ledger and diagnostic summaries; raw draws preserved.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=1))$axis_summary
f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=2))$subspace_summary
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),5,seed=3))$ledger
```


### pca_boot_variable_metrics

Bootstrap uncertainty of classical PCA variable metrics

Source: `R/bootstrap-variable.R:104`. Primary vignette: `v25-bootstrap-variable-uncertainty`.


**Description**

Summarize conditional uncertainty for centered classical PCA variable geometry.


**Usage**


```r
pca_boot_variable_metrics(aligned, components = seq_len(aligned$raw$plan$fit$ncomp),
  conf = 0.95, min_valid = 100L, min_fraction = 0.8)
```


**Arguments**

- `aligned`: Output of `pca_boot_align`.

- `components`: Strictly increasing positive retained indices.

- `conf`: Nominal percentile interval level, strictly between zero and one.

- `min_valid`: Minimum eligible draws for reporting intervals, at least two.

- `min_fraction`: Minimum eligible fraction of all attempted draws.


**Details**

Axis summaries use individually eligible matched eigenaxes. For every requested index j, joint metrics use the original leading spectral prefix 1:j, conditioned on a separated boundary, not the matched-axis prefix. The two scopes may use different denominators. Subspace summaries do not imply individual eigenaxis identification. Contributions are percentages; cos2 and communality are proportions. Quantiles use type 7. Intervals are pointwise, conditional on eligibility, with nominal coverage not calibrated. Insufficient draws suppress limits; descriptive summaries and attempt counts remain.


**Returns**

A list with long `axis` and `subspace` tables, attempt ledger and settings. Tables contain reference estimates, means, medians, standard deviations, percentile limits, counts and sufficiency flags.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=1))
pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)$axis
f <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=2))
pca_boot_variable_metrics(a,c(1,3),min_valid=2,min_fraction=0)$subspace
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),10,seed=3))
pca_boot_variable_metrics(a,conf=.90,min_valid=2,min_fraction=0)$axis
```


### pca_boot_oc

Bootstrap sensitivity of the Ovalles-Collins selection rule

Source: `R/bootstrap-variable.R:174`. Primary vignette: `v26-bootstrap-oc`.


**Description**

Recalculate the strict Ovalles-Collins selection rule for each eligible bootstrap eigenaxis.


**Usage**


```r
pca_boot_oc(aligned, components = seq_len(aligned$raw$plan$fit$ncomp),
  step = 0.01, cutoffs = NULL, conf = 0.95, min_valid = 100L,
  min_fraction = 0.8, tolerance = 1e-8)
```


**Arguments**

- `aligned`: Output of `pca_boot_align` for classical correlation PCA.

- `components`: Strictly increasing positive retained indices.

- `step`: Grid increment (default 0.01).

- `cutoffs`: Optional strictly increasing custom grid; endpoints added.

- `conf`: Nominal percentile interval level for thresholds and margins.

- `min_valid`: Minimum eligible draws for reporting intervals, at least two.

- `min_fraction`: Minimum eligible fraction of attempted draws.

- `tolerance`: Geometry tolerance for unit sample variance.


**Details**

The original 0.50 cutoff and extensions up to 0.70 use the draw-specific absolute eigenvector and eigenvalue. Non-correlation draws are excluded and counted separately. Any/all-axis frequencies use complete common eligibility, rather than combining marginal frequencies. Frequencies and Monte Carlo standard errors are conditional descriptive estimates, not tests or sampling-confidence measures for selection probabilities. Limits are pointwise conditional percentile summaries, with nominal coverage not calibrated. Insufficient draws suppress limits, not descriptive frequencies; see the sufficiency flag.


**Returns**

A list with axis-level observed decisions, selection frequencies, threshold and margin intervals; variable-level any/all frequencies on common eligible attempts; grid, ledger and settings.


**References**

Ovalles FA, Collins ME (1988). Variability of Northwest Florida Soils by Principal Component Analysis. Soil Science Society of America Journal, 52, 1430--1435. doi:10.2136/sssaj1988.03615995005200050042x.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=1))
pca_boot_oc(a,min_valid=2,min_fraction=0)$axis
pca_boot_oc(a,components=1,cutoffs=c(.55,.65),min_valid=2,min_fraction=0)$variable
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),10,seed=3))
pca_boot_oc(a,step=.05,min_valid=2,min_fraction=0)$axis
```


### pca_stability

Assess component and subspace stability

Source: `R/inference.R:236`. Primary vignette: `v19-permutation-inference`.


**Description**

Assess component and subspace stability


**Usage**


```r
pca_stability(
  fit,
  nboot = 500L,
  kmax = min(fit$ncomp, 10L),
  seed = NULL,
  refit = c("same", "classical")
)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `nboot`: Number of bootstrap resamples.

- `kmax`: Largest nested subspace dimension assessed.

- `seed`: Optional seed.

- `refit`: Bootstrap refit target: `"same"` for supported engines or `"classical"`
for an explicitly requested local Euclidean-PCA sensitivity analysis.


**Returns**

Stability summaries based on matched loading similarity and principal angles of leading spectral subspaces.


**Note**

Individual experimental fits are rejected until design-aware inference or resampling is implemented.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
st <- pca_stability(fit, nboot = 40, seed = 1)
st$summary

# Assess only the leading one-dimensional subspace.
pca_stability(fit, kmax = 1, nboot = 30, seed = 7)$summary
# Covariance PCA instead of standardized PCA.
f2 <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_stability(f2, nboot = 30, refit = "classical", seed = 7)$summary
```


### pca_associate

Associate original variables with principal components

Source: `R/inference.R:283`. Primary vignette: `v19-permutation-inference`.


**Description**

Associate original variables with principal components


**Usage**


```r
pca_associate(
  fit,
  test = NULL,
  boot = NULL,
  alpha = 0.05,
  min_sign_stability = 0.8
)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `test`: Optional result from `pca_test()`.

- `boot`: Optional result from `pca_boot()`.

- `alpha`: FDR threshold.

- `min_sign_stability`: Minimum bootstrap sign stability for the combined flag.


**Returns**

Long-form variable-by-component table combining effect size, representation, inference, and stability.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
bt <- pca_boot(fit, nboot = 30, seed = 1)
head(pca_associate(fit, boot = bt))

# Descriptive variable-component relationships, without inference.
head(pca_associate(fit))
# Permutation-adjusted associations (small demonstration, not final inference).
tst <- pca_test(fit, nperm = 19, seed = 7)
head(pca_associate(fit, test = tst, alpha = 0.10))
```


### pca_variable_metrics

Exact variable metrics for centered classical PCA

Source: `R/variable-metrics.R:49`. Primary vignette: `v20-variable-geometry`.


**Description**

Recompute and verify exact variable geometry from a stored classical PCA fit without refitting or altering the object.


**Usage**


```r
pca_variable_metrics(fit, components = seq_len(fit$ncomp), tolerance = 1e-8)
```


**Arguments**

- `fit`: Centered, unweighted classical pca_fit, including experimental fits.

- `components`: Strictly increasing retained component indices.

- `tolerance`: Relative numerical tolerance for geometry checks (positive, at most 1e-4).


**Details**

For a centered processed matrix, eigenvector coefficients are unit-length. Covariance loadings are the eigenvectors times the square root of the eigenvalue. Correlation loadings divide these by the processed variable standard deviation; for unit-variance PCA this divisor is one. Axis contributions are 100 times squared eigenvector coefficients. Cos2 is squared correlation. Cumulative cos2 follows the selected axes only. Subspace contributions weight squared eigenvectors by eigenvalues and sum to 100 across variables; mean axis contributions give equal weight to the selected axes. Captured variance is expressed in processed units squared. Constant variables have undefined correlations and communalities. Numerically null axes are rejected; select positive retained axes explicitly. Axis interpretation may be unstable when eigenvalues are close. Results are descriptive, not tests or confidence intervals. Nonclassical and uncentered geometries are rejected. Legacy contribution fields remain proportions, not percentages.


**Returns**

A list with axis and variable tables, component diagnostics and geometry metadata.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_metrics(f, c(1,2))$axis
f <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
pca_variable_metrics(f, c(1,3))$variable
f <- pca_fit(cbind(a=1:5,b=c(2,1,4,2,5),c=rep(3,5)), ncomp=2)
pca_variable_metrics(f, 1)$variable
```


### pca_ovalles_collins

Select variables using the Ovalles-Collins criterion

Source: `R/ovalles-collins.R:31`. Primary vignette: `v21-ovalles-collins`.


**Description**

Apply the strict eigenvector selection criterion of Ovalles and Collins (1988) to the selected axes of a correlation PCA.


**Usage**


```r
pca_ovalles_collins(fit, components = seq_len(fit$ncomp),
                   cutoff = 0.50, tolerance = 1e-8)
```


**Arguments**

- `fit`: Centered unweighted classical PCA of processed variables with unit sample variance, including experimental mean profiles.

- `components`: Strictly increasing retained positive component indices.

- `cutoff`: Finite scalar from 0.50 to 0.70 inclusive. The original is 0.50.

- `tolerance`: Numerical geometry and boundary diagnostic tolerance, positive and at most 1e-4.


**Details**

The threshold on the absolute unit eigenvector is $c/\sqrt{\lambda_h}$. The equivalent correlation loading threshold is $|r_{jh}|>c$ for exactly standardized data, and the threshold in percentage axis contribution is $100c^2/\lambda_h$. The actual decision uses the original strict eigenvector comparison on unrounded values. Equality is not selected. The correlation margin is $\sqrt{\lambda_h}|v_{jh}|-c$; a near-boundary flag is diagnostic and does not change the comparison. Slight floating-point differences between equivalent expressions may arise at the boundary. Cutoffs above 0.50 are an extension, not an original recommendation. Component selection, rotations and subsequent collinearity screening are separate procedures. Individual axes with tied or close eigenvalues may be unstable. No test, p-value, confidence interval or bootstrap estimate is returned. Covariance PCA without unit sample variances, nonclassical PCA, constant variables and numerically null selected axes are rejected. Weighted means as input profiles do not imply weighted PCA. Results refer to the fitted experimental level and processed variables.


**Returns**

A list with `axis` (all selected-axis variable pairs, including nonselected variables, eigenvector and contribution thresholds, margins, strict selection flag and boundary diagnostic), `component` (counts and summed percentage contributions of selected variables), `variable` (counts, any/all selection, strongest axis by absolute standardized loading, first selected-axis order on ties, and maximum margin), and `criterion` (cutoff, source, geometry and scope).


**References**

Ovalles, F. A. and Collins, M. E. (1988). Variability of Northwest Florida Soils by Principal Component Analysis. Soil Science Society of America Journal, 52(5), 1430-1435. <https://doi.org/10.2136/sssaj1988.03615995005200050042x>. Equation 2, p. 1432, and Equation 4 and Table 3, p. 1433.


**See also**

`pca_variable_metrics`


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_ovalles_collins(f, 1:2)$axis
pca_ovalles_collins(f, 1:3, cutoff=0.70)$variable
d <- pca_data(iris[,1:4], metadata=data.frame(
  observation_id=rownames(iris), trt=iris$Species))
e <- pca_experiment(d, pca_design(d,"trt"), level="means", ncomp=2)
pca_ovalles_collins(e, 1, cutoff=0.60)$component
```


### pca_oc_sensitivity

Sensitivity of the Ovalles-Collins variable selection criterion

Source: `R/oc-sensitivity.R:52`. Primary vignette: `v21-ovalles-collins`.


**Description**

Reapply the strict Ovalles-Collins rule over the full cutoff interval without refitting PCA.


**Usage**


```r
pca_oc_sensitivity(fit, components = seq_len(fit$ncomp),
                   step = 0.01, cutoffs = NULL, tolerance = 1e-8)
```


**Arguments**

- `fit`: Centered classical correlation PCA, including experimental mean profiles.

- `components`: Strictly increasing retained positive component indices.

- `step`: Grid increment between 0.0002 and 0.20 when `cutoffs` is NULL. Default 0.01.

- `cutoffs`: Optional strictly increasing finite values in [0.50, 0.70]. Both endpoints are included automatically. Overrides step. At most 1001 grid values including endpoints.

- `tolerance`: Geometry and near-boundary diagnostic tolerance, positive and at most 1e-4.


**Details**

The theoretical critical cutoff is $c^* = \sqrt{\lambda_h}|v_{jh}|$. Selection uses the strict original eigenvector comparison at each cutoff, as in `pca_ovalles_collins`; floating-point arithmetic may cause tiny differences at the critical cutoff. Near-boundary flags are diagnostic only. Persistent means selected at both endpoints, sensitive means selected at 0.50 but not 0.70, and never means not selected at 0.50. Thus a variable exactly at 0.70 is not persistent under exact arithmetic. A variable-level classification uses selection on any requested axis; all-axis fractions and endpoint flags are also returned. Continuous interval fraction is the length of the selected subset divided by 0.20, computed as the clipped theoretical critical cutoff minus 0.50 divided by 0.20. Endpoint equality does not affect length. Grid fraction counts equally weighted grid points and may depend on grid spacing; it is not a probability or confidence measure. Critical cutoffs outside the interval are retained. A crossing can only be a loss as cutoff increases, never an entry. First unselected and last selected grid values are NA if absent. Generated cutoffs are rounded to 15 significant digits to avoid duplicate endpoints. No bootstrap, significance test or refit is performed. Individual axes with close eigenvalues may be unstable. The output is limited to two million axis-cutoff pairs.


**Returns**

A list with `grid`, `axis` (one row per variable-component pair, with axis_id and persistence), `trajectory` (one row per axis_id and cutoff, including margin and strict selection), `variable` (any-axis and all-axis summaries), `component` and `overall` (counts at each cutoff), `selection_matrix` (logical rows indexed by axis_id and columns in grid order), and `criterion` metadata.


**References**

Ovalles, F. A. and Collins, M. E. (1988). Variability of Northwest Florida Soils by Principal Component Analysis. Soil Science Society of America Journal, 52(5), 1430-1435. <https://doi.org/10.2136/sssaj1988.03615995005200050042x>. The sensitivity interval is a package extension.


**See also**

`pca_ovalles_collins`, `pca_variable_metrics`


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_oc_sensitivity(f, 1:3)$axis
pca_oc_sensitivity(f, c(1,3), step=0.03)$component
pca_oc_sensitivity(f, 1:2, cutoffs=c(.51,.59,.68))$variable
```


### pca_variable_rank

Rank variables on selected classical PCA axes

Source: `R/variable-selection.R:21`. Primary vignette: `v22-ranking-and-redundancy`.


**Description**

Rank variables without refitting PCA or deleting variables.


**Usage**


```r
pca_variable_rank(fit, components = seq_len(fit$ncomp),
  criterion = c("contribution", "communality", "mean_contribution",
    "persistence", "consensus"), tolerance = 1e-8)
```


**Arguments**

- `fit`: Centered classical PCA fit.

- `components`: Strictly increasing positive retained component indices.

- `criterion`: Ranking criterion. Persistence and consensus require correlation PCA.

- `tolerance`: Geometry and boundary diagnostic tolerance.


**Details**

Contribution uses eigenvalue-weighted subspace contribution; mean contribution gives equal weight to axes. Communality is the selected-axis sum of squared correlations. Persistence is the continuous Ovalles-Collins interval fraction for selection on any chosen axis. Consensus ranks the mean of the contribution and persistence ranks with equal weights. For correlation PCA, weighted contribution and communality are proportional; communality is reported separately rather than counted twice. Ties use average ranks; display order is the original variable order. Constant variables have undefined communality. No inferential interpretation is warranted.


**Returns**

List containing ranking table, criterion, components, geometry and tie policy. Rank 1 is best.


**See also**

`pca_variable_metrics`, `pca_oc_sensitivity`


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_rank(f, 1:2)$ranking
pca_variable_rank(f, c(1,3), "persistence")$ranking
f2 <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
pca_variable_rank(f2, 1:2, "communality")$ranking
```


### pca_variable_redundancy

Screen redundant variables with complete-linkage absolute correlation

Source: `R/variable-selection.R:68`. Primary vignette: `v22-ranking-and-redundancy`.


**Description**

Cluster nonconstant processed variables by complete linkage using one minus absolute Pearson correlation.


**Usage**


```r
pca_variable_redundancy(fit, components = seq_len(fit$ncomp),
  threshold = 0.90, criterion = c("contribution", "communality",
    "mean_contribution", "persistence", "consensus"),
  tolerance = 1e-8, max_variables = 1000L)
```


**Arguments**

- `fit`: Centered classical PCA fit.

- `components`: Positive retained axes for representative ranking.

- `threshold`: Minimum absolute Pearson correlation within each group, in (0,1].

- `criterion`: Representative ranking criterion; see `pca_variable_rank`.

- `tolerance`: Geometry tolerance.

- `max_variables`: Maximum permitted number of variables before constructing the correlation matrix.


**Details**

The dendrogram is cut at one minus threshold. Every pair in a nonsingleton group must meet the threshold up to roundoff; not all highly correlated pairs need be in the same group. Negative and positive correlations are treated equally. The highest ranked variable represents its group; original variable order breaks exact ties. Constants are explicitly excluded from clustering, not deleted from the fit. Singleton minimum correlation is NA. Results describe the processed observations or mean profiles, not causal or biological redundancy. The analyst must consider domain knowledge before removing variables.


**Returns**

List with membership, group summaries, signed correlation matrix, tree (NULL for one eligible variable), and settings.


**See also**

`pca_variable_rank`


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_redundancy(f, 1:2)$groups
pca_variable_redundancy(f, 1:3, threshold=.6, criterion="persistence")$membership
x <- cbind(a=1:6,b=6:1,c=c(1,3,2,5,4,6))
f2 <- pca_fit(x, scale=TRUE, ncomp=2)
pca_variable_redundancy(f2, 1, threshold=.99)$groups
```


### pca_variable_consensus

Compare descriptive variable rankings across experimental PCA levels

Source: `R/variable-selection.R:128`. Primary vignette: `v22-ranking-and-redundancy`.


**Description**

Combine within-fit consensus ranks and summarize selection on any chosen axis in each fit.


**Usage**


```r
pca_variable_consensus(fits, components = NULL, cutoff = 0.50,
  tolerance = 1e-8)
```


**Arguments**

- `fits`: Uniquely named nonempty list of classical correlation PCA fits. Multiple fits must be experimental and share identical source data and design contracts and ordered variable identities.

- `components`: Common positive retained indices; NULL uses all indices through the minimum retained count. Select positive axes explicitly when needed.

- `cutoff`: Ovalles-Collins cutoff from 0.50 to 0.70.

- `tolerance`: Geometry and boundary tolerance.


**Details**

Fits have equal weights. Within each fit, contribution and persistence have equal weights. Communality is reported but not counted twice because it is proportional to weighted contribution in correlation PCA. The criteria are not independent evidence. No component matching is done: comparisons concern variable summaries in the chosen subspaces. Different transforms and experimental levels may yield different scientific targets and are recorded in detail. Selection fractions count fitted analyses, not independent replications or bootstrap probabilities. No refitting, hypothesis test or automatic removal is performed.


**Returns**

List with ranking, per-fit detail, rank and logical selection matrices, and settings.


**See also**

`pca_variable_rank`, `pca_compare_levels`


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_consensus(list(raw=f), 1:2)$ranking
d <- pca_data(iris[,1:4], metadata=data.frame(
  observation_id=rownames(iris), trt=iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp=2)
m <- pca_experiment(d, g, level="means", ncomp=2)
pca_variable_consensus(list(individual=i, means=m), 1:2)$ranking
pca_variable_consensus(list(individual=i, means=m), 1, cutoff=.70)$detail
```


## Diagnostics and comparison


### pca_diagnose

PCA influence and outlier diagnostics

Source: `R/diagnostics.R:24`. Primary vignette: `v04-diagnostics-robust-sparse-rpca`.


**Description**

PCA influence and outlier diagnostics


**Usage**


```r
pca_diagnose(fit, level = 0.975)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `level`: Reference probability for score-distance and orthogonal-distance cutoffs.


**Returns**

Observation-level diagnostic table.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
head(pca_diagnose(fit))

# Compare descriptive flags at a less restrictive threshold.
head(pca_diagnose(fit, level = 0.90))
# Introduce a synthetic extreme case; inspect rather than remove it.
x <- iris[, 1:4]
x[1, 1] <- 20
head(pca_diagnose(pca_fit(x, scale = TRUE, ncomp = 2)))

# Synthetic agronomy: inspect diagnostic extremes without deleting plots.
ex <- pca_example_agronomy(seed = 7)
f <- pca_fit(ex$data, scale = TRUE, ncomp = 2)
head(pca_diagnose(f))
```


### pca_compare

Compare PCA methods on common metrics

Source: `R/diagnostics.R:88`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

Compare PCA methods on common metrics


**Usage**


```r
pca_compare(
  fits,
  methods = c("classical", "robust", "sparse", "kernel"),
  ncomp = 2L,
  center = TRUE,
  scale = TRUE
)
```


**Arguments**

- `fits`: Named list of `pca_fit` objects, or raw data plus `methods`.

- `methods`: Methods to fit when `fits` is raw data.

- `ncomp`: Number of retained components for new fits.

- `center`: Center variables for new fits.

- `scale`: Scale variables for new fits.


**Returns**

Method comparison table plus pairwise subspace-angle summaries.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
# Compare classical and weighted PCA on common metrics
pca_compare(iris[, 1:4], methods = c("classical", "weighted"))

# Compare previously fitted models at different retained ranks.
a <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
b <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 3)
pca_compare(list(rank2 = a, rank3 = b))
# Compare classical and randomized engines at a common rank.
set.seed(7)
pca_compare(iris[, 1:4], methods = c("classical", "randomized"), ncomp = 2)
```


### pca_supplementary

Project supplementary observations or variables without refitting PCA

Source: `R/diagnostics.R:138`. Primary vignette: `v17-supplementary-projections`.


**Description**

Project supplementary observations or variables without refitting PCA


**Usage**


```r
pca_supplementary(fit, observations = NULL, variables = NULL)
```


**Arguments**

- `fit`: A linear `pca_fit` object.

- `observations`: Optional new observations with original variables.

- `variables`: Optional matrix of supplementary variables measured on the original observations.


**Returns**

Supplementary scores and/or correlations.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 2)
sup <- pca_supplementary(fit,
        observations = iris[1:3, 1:4],
        variables = cbind(ratio = iris$Petal.Length / iris$Petal.Width))
sup$observation_scores
sup$variable_correlations

# Project new observations without refitting the PCA.
pca_supplementary(fit, observations = iris[51:55, 1:4])$observation_scores
# Describe a supplementary variable measured on the active observations.
pca_supplementary(fit, variables = cbind(area = iris$Sepal.Length *
                    iris$Sepal.Width))$variable_correlations
```


### pca_group

Add external group summaries and confidence regions to PCA scores

Source: `R/groups.R:44`. Primary vignette: `v17-supplementary-projections`.


**Description**

PCA itself remains unsupervised; group labels are used only after fitting.


**Usage**


```r
pca_group(
  fit,
  group,
  dims = c(1, 2),
  region = c("mean_chisq", "data_chisq", "bootstrap", "circle_chisq", "none"),
  level = 0.95,
  nboot = 999L,
  npoints = 200L,
  seed = NULL
)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `group`: Group/treatment label with one value per fitted observation.

- `dims`: Two principal-component indices.

- `region`: `"mean_chisq"`, `"data_chisq"`, `"bootstrap"`, `"circle_chisq"`, or `"none"`.

- `level`: Confidence/content level.

- `nboot`: Bootstrap replicates for centroid regions.

- `npoints`: Number of points per region curve.

- `seed`: Optional seed.


**Returns**

Group centroids, sizes, and region coordinates.


**Note**

For individual experimental fits, only none and data_chisq descriptive regions are available.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
grp <- pca_group(fit, iris$Species, region = "data_chisq")
grp$centroids
head(grp$regions)
# group labels remain supplementary to the unsupervised fit

# Centroids only, with no regions.
ex <- pca_example_agronomy(seed = 7)
f_ag <- pca_fit(ex$data, scale = TRUE, ncomp = 2)
pca_group(f_ag, ex$metadata$treatment, region = "none")$centroids
# Descriptive regions in another retained plane.
pca_group(fit, iris$Species, dims = c(1, 3), region = "data_chisq",
          level = 0.80)$regions
```


## Graphics, tours, and reporting


### pca_plot

Publication-ready PCA figures

Source: `R/plots.R:73`. Primary vignette: `v37-editorial-export`.


**Description**

Publication-ready PCA figures


**Usage**


```r
pca_plot(
  fit,
  type = c("scree", "cumulative", "scores", "loadings", "correlation_circle",
    "contributions", "cos2", "biplot", "diagnostics", "bootstrap_loadings", "eigen_ci",
    "inference_axes", "dimension_selection", "trajectory", "eigenfunctions",
    "reconstruction", "scores3d"),
  dims = c(1, 2),
  component = 1L,
  group = NULL,
  labels = FALSE,
  group_region = NULL,
  bootstrap = NULL,
  selection = NULL,
  inference = NULL,
  base_size = 11,
  style = NULL
)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `type`: Figure type: scree, cumulative, scores, loadings, correlation_circle,
contributions, cos2, biplot, diagnostics, bootstrap_loadings, eigen_ci, inference_axes, dimension_selection, trajectory, eigenfunctions, reconstruction, or scores3d.

- `dims`: Component indices used by two-dimensional figures.

- `component`: Component used by one-dimensional variable summaries.

- `group`: Optional supplementary group labels for score plots.

- `labels`: Label observations/variables where meaningful.

- `group_region`: Optional result from `pca_group()`.

- `bootstrap`: Optional result from `pca_boot()` for bootstrap-based plots.

- `selection`: Optional result from `pca_ncomp()` for dimensionality-selection plots.

- `inference`: Optional result from `pca_test()` for inferential plots.

- `base_size`: Publication-theme base font size.

- `style`: Optional specification from `pca_plot_style()`; overrides base_size.


**Returns**

A ggplot object, or a Plotly object for scores3d.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
  pca_plot(fit, type = "scree")
  pca_plot(fit, type = "scores", group = iris$Species)
  pca_plot(fit, type = "loadings", component = 1)
  pca_plot(fit, type = "correlation_circle")
}
```


### pca_export_plot

Export a publication-ready PCA figure

Source: `R/plots.R:299`. Primary vignette: `v37-editorial-export`.


**Description**

Export a publication-ready PCA figure


**Usage**


```r
pca_export_plot(plot, filename, width = 7, height = 5, dpi = 600)
```


**Arguments**

- `plot`: ggplot object.

- `filename`: Output file; extension determines format.

- `width`: Width in inches.

- `height`: Height in inches.

- `dpi`: Resolution for raster formats.


**Returns**

Invisibly returns the normalized path to the saved figure. File creation is a side effect of ggplot2::ggsave.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
  f <- tempfile(fileext = ".png")
  pca_export_plot(pca_plot(fit, type = "scree"), f,
                  width = 5, height = 4, dpi = 150)
  file.exists(f)
}

if (requireNamespace("ggplot2", quietly = TRUE)) {
  # A vector PDF for a manuscript.
  fit <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
  f <- tempfile(fileext = ".pdf")
  pca_export_plot(pca_plot(fit, "scores"), f, width = 5, height = 4)
  stopifnot(file.exists(f)); unlink(f)
  # A raster TIFF for submission (when the device is available).
  if (capabilities("tiff")) {
    f <- tempfile(fileext = ".tiff")
    pca_export_plot(pca_plot(fit, "scree"), f, width = 4, height = 3, dpi = 300)
    stopifnot(file.exists(f)); unlink(f)
  }
}
```


### pca_export_figure

Export a scientific figure using an editorial specification

Source: `R/graphic-export.R:108`. Primary vignette: `v37-editorial-export`.


**Description**

Export a scientific figure using an editorial specification


**Usage**


```r
pca_export_figure(plot, filename, style = pca_plot_style(),
  ncol = 2L, max_pixels = 5e7)
```


**Arguments**

- `plot`: A ggplot, grid grob, list of ggplots (one page), or Plotly widget for HTML only.

- `filename`: Destination filename with supported extension; parent directory must exist.

- `style`: Intended physical dimensions, raster DPI and background from pca_plot_style(). Does not restyle an existing plot.

- `ncol`: Number of columns for a panel list.

- `max_pixels`: Maximum requested raster pixel count, not a RAM limit.


**Details**

Uses base graphics devices through ggplot2; SVG requires Cairo. HTML uses htmlwidgets and Pandoc in self-contained mode; external URLs in user widgets may still require network access. Vector containers can contain raster layers. DPI is requested, not measured. Plotly WebGL is not exported as vector artwork; use static projections. Stages a temporary file in the destination directory and checks its header before publishing.


**Returns**

A one-row export manifest, invisibly. Existing files are rejected in ordinary serial use; concurrent writers are not supported.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
pca_export_figure(p, tempfile(fileext=".pdf"))
pca_export_figure(list(p,p), tempfile(fileext=".pdf"), ncol=2)
if (capabilities("png")) pca_export_figure(p, tempfile(fileext=".png"), pca_plot_style(dpi=100))
}
```


### pca_export_batch

Export a named collection of scientific figures

Source: `R/graphic-export.R:174`. Primary vignette: `v37-editorial-export`.


**Description**

Export a named collection of scientific figures


**Usage**


```r
pca_export_batch(plots, directory, style = pca_plot_style(),
  ncol = 2L, max_pixels = 5e7)
```


**Arguments**

- `plots`: Uniquely named list; each name is a destination filename including extension, without directory components.

- `directory`: Existing destination directory.

- `style`: Shared editorial specification.

- `ncol`: Number of columns for panel lists.

- `max_pixels`: Maximum raster pixel count per output.


**Returns**

List with a per-attempt ledger, successful export manifests and captured warnings. A failed item does not prevent subsequent items. Existing files are rejected; concurrent writers are not supported.


**Examples**

5 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
d <- tempfile(); dir.create(d)
pca_export_batch(list("scree.pdf"=p), d)
pca_export_batch(list("panel.pdf"=list(p,p)), d)
pca_export_batch(list("second.pdf"=p,"third.pdf"=p), d)
}

# Collision is logged; a subsequent valid item is still attempted.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p <- pca_plot(pca_fit(iris[, 1:4], ncomp = 2), "scree")
  d <- tempfile(); dir.create(d)
  pca_export_batch(list("existing.pdf" = p), d)
  pca_export_batch(list("existing.pdf" = p, "new.pdf" = p), d)
  unlink(d, recursive = TRUE)
}
```


### pca_graphic_audit

Inspect a scientific figure file without rendering it

Source: `R/graphic-export.R:72`. Primary vignette: `v37-editorial-export`.


**Description**

Inspect a scientific figure file without rendering it


**Usage**


```r
pca_graphic_audit(filename, style = NULL)
```


**Arguments**

- `filename`: Path to a PDF, SVG, PNG, TIFF or HTML figure.

- `style`: Optional intended editorial specification.


**Details**

This is a header-level check, not full decoding, font embedding, DPI, accessibility, vector purity or offline-browser certification. Classic TIFF only; unsupported TIFF variants fail the signature check. Pixel comparisons allow one pixel for device rounding.


**Returns**

One-row data frame with signature, file size, MD5, raster dimensions and dimension comparison. Manual inspection is always required.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
f <- tempfile(fileext=".pdf"); pca_export_figure(p,f)
pca_graphic_audit(f)
if (capabilities("png")) {
s <- pca_plot_style(dpi=100); g <- tempfile(fileext=".png")
pca_export_figure(p,g,s); pca_graphic_audit(g,s)
}
h <- tempfile(fileext=".html"); writeLines("<html><body>Example</body></html>",h)
pca_graphic_audit(h)
}

# Header-level negative control, independent of a graphics backend.
f <- tempfile(fileext = ".pdf")
writeLines("not a PDF", f)
stopifnot(!pca_graphic_audit(f)$signature_ok)
unlink(f)
```


### pca_theme_publication

Publication theme used by pcaLab

Source: `R/plots.R:23`. Primary vignette: `v37-editorial-export`.


**Description**

Publication theme used by pcaLab


**Usage**


```r
pca_theme_publication(base_size = 11, base_family = "")
```


**Arguments**

- `base_size`: Base font size.

- `base_family`: Font family; empty uses the graphics-device default.


**Returns**

A ggplot2 theme object for use with ggplot2 graphics.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width)) +
    ggplot2::geom_point() +
    pca_theme_publication(12)
}

if (requireNamespace("ggplot2", quietly = TRUE)) {
  # Compact figure for a single-column layout.
  p <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width)) +
    ggplot2::geom_point()
  p + pca_theme_publication(base_size = 9)
  # Larger typography for a presentation.
  p + pca_theme_publication(base_size = 16, base_family = "sans")
}
```


### pca_plot_style

Editorial presets for scientific PCA figures

Source: `R/plot-style.R:22`. Primary vignette: `v37-editorial-export`.


**Description**

Create a local editorial specification. Does not set a global theme, open a device or enforce journal requirements.


**Usage**


```r
pca_plot_style(preset = c("double_column", "single_column", "presentation"),
  base_size = NULL, base_family = "", palette = c("accessible", "grayscale"),
  legend_position = c("right", "bottom", "none"), width_mm = NULL,
  height_mm = NULL, dpi = NULL)
```


**Arguments**

- `preset`: Target layout. Double column: 180 x 120 mm, 11 pt, 600 dpi. Single column: 85 x 65 mm, 9 pt, 600 dpi. Presentation: 254 x 142.875 mm, 16 pt, 150 dpi.

- `base_size`: Optional font size in points.

- `base_family`: Font family; empty uses the device default.

- `palette`: Categorical palette.

- `legend_position`: Legend location.

- `width_mm,height_mm`: Intended output dimensions in millimetres.

- `dpi`: Raster resolution.


**Details**

Dimensions are recommendations and can be supplied to the existing export function. Verify font availability and journal specifications locally. Raster pixel dimensions are rounded. Vector resolution is not governed by dpi.


**Returns**

A versioned list of class `pca_plot_style`, including intended inches and pixels.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_plot_style("single_column")
pca_plot_style("double_column", palette = "grayscale", dpi = 300)
pca_plot_style("presentation", legend_position = "bottom")
```


### pca_plot_palette

Named categorical palette for consistent scientific graphics

Source: `R/plot-style.R:68`. Primary vignette: `v37-editorial-export`.


**Description**

Return named categorical colours.


**Usage**


```r
pca_plot_palette(levels, palette = c("accessible", "grayscale"))
```


**Arguments**

- `levels`: Unique nonempty character category labels in intended order.

- `palette`: Okabe-Ito-based palette with three darkened colours, or grayscale.


**Details**

Three colours are darkened relative to the legacy palette for contrast against white. Supply the full category universe and subset the result to keep colours consistent across figures. For more than eight groups an HCL fallback (or grayscale) is used with a warning; colour discrimination is not guaranteed. Use shapes, direct labels or facets as well. Grayscale is a print-oriented option, not a guarantee of contrast.


**Returns**

A named character vector of hexadecimal colours.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_plot_palette(c("Control", "Treatment"))
pca_plot_palette(letters[1:4], "grayscale")
pca_plot_palette(c("A", "B", "C"))[c("C", "A")]
```


### pca_style_plot

Apply a local editorial style to a ggplot or Plotly figure

Source: `R/plot-style.R:122`. Primary vignette: `v37-editorial-export`.


**Description**

Apply a local theme or interactive layout without changing the input data or statistical model.


**Usage**


```r
pca_style_plot(plot, style = pca_plot_style(), categories = NULL,
  aesthetics = c("colour", "fill"))
```


**Arguments**

- `plot`: A ggplot or Plotly object.

- `style`: A specification from `pca_plot_style()`.

- `categories`: Optional full category universe for discrete scales (ggplot only).

- `aesthetics`: Discrete aesthetics to replace, from colour, fill and shape.


**Details**

By default existing scales are preserved. Explicit category scales replace the corresponding existing discrete scales; use only with discrete aesthetics and include every observed category. Existing scales are trained before replacement to reject continuous aesthetics and omitted observed categories. Plotly styling sets layout only; trace colour assignment must occur at construction. Interactive font sizes use an approximate conversion from points to CSS pixels. Interactive output remains responsive; physical dimensions are not enforced.


**Returns**

A styled plot of the same backend.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width)) + ggplot2::geom_point()
  pca_style_plot(p, pca_plot_style("single_column"))
  g <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width, colour = Species)) + ggplot2::geom_point()
  pca_style_plot(g, pca_plot_style(palette = "grayscale"), levels(iris$Species), "colour")
}
if (requireNamespace("plotly", quietly = TRUE)) {
  p <- plotly::plot_ly(iris, x = ~Sepal.Length, y = ~Sepal.Width, type = "scatter", mode = "markers")
  pca_style_plot(p, pca_plot_style("presentation"))
}
```


### pca_experiment_plot_data

Prepare experimental PCA plot data

Source: `R/plot-experiment.R:74`. Primary vignette: `v32-experimental-graphics`.


**Description**

Prepare experimental PCA plot data using frozen experimental PCA geometry.


**Usage**


```r
pca_experiment_plot_data(fit, dims = c(1L, 2L),
  view = c("active", "combined", "observations", "profiles"),
  profile = c("projected_mean", "score_centroid"), group = NULL,
  weights = NULL, unit_policy = c("error", "equal_units", "equal_rows"),
  links = FALSE, trajectory = FALSE, region = c("none", "hull", "ellipse"),
  mass = 0.95)
```


**Arguments**

- `fit`: Classical experimental PCA fit.

- `dims`: Two distinct retained component indices.

- `view`: Active rows, combined observations and profiles, observations only, or profiles only.

- `profile`: Projected original-scale means (or fitted adjusted profiles), or centroids of projected scores.

- `group`: Treatment/time columns; NULL uses treatment factors; character(0) pools categories.

- `weights,unit_policy`: Aggregation settings for supplementary profiles of individual fits.

- `links`: Connect observations to their displayed profile in combined view.

- `trajectory`: Connect successive observed occasions within each unit; reject duplicate unit/time.

- `region`: None, convex hull or descriptive covariance ellipse of displayed observations.

- `mass`: Nominal Gaussian content for ellipse, not a confidence level.


**Details**

No refitting. Raw supplementary observations are not adjusted residuals. Score centroids need not coincide with projected original-scale means. Ellipses use sample covariance and a chi-squared quantile with two degrees of freedom; they are descriptive, not confidence regions, and require full two-dimensional rank. Trajectories join successive observed occasions, including across gaps.


**Returns**

Keyed points, links, trajectories, regions, region audit and geometry metadata.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_experiment_plot_data(i, region = "hull")$region_audit
pca_experiment_plot_data(m, view = "combined", links = TRUE)$links
pca_experiment_plot_data(i, view = "profiles", profile = "score_centroid")$points
```


### pca_plot_experiment

Plot experimental PCA scores and profiles

Source: `R/plot-experiment.R:163`. Primary vignette: `v32-experimental-graphics`.


**Description**

Plot experimental PCA scores and profiles using frozen experimental PCA geometry.


**Usage**


```r
pca_plot_experiment(fit, ..., style = pca_plot_style(),
  labels = c("none", "profiles", "all"))
```


**Arguments**

- `fit`: Classical experimental PCA fit.

- `...`: Arguments to pca_experiment_plot_data.

- `style`: Local editorial style.

- `labels`: Label none, profiles, or all points by ID.


**Details**

Uses equal coordinate aspect ratio. Links are graphical associations, not residuals. Labels may overlap. Regions are descriptive; no inference.


**Returns**

A ggplot object with colour for category and shape for point role.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  pca_plot_experiment(i, region = "ellipse")
  pca_plot_experiment(m, view = "combined", links = TRUE, labels = "profiles")
  pca_plot_experiment(i, view = "profiles", style = pca_plot_style("single_column"))
}
```


### pca_plot_experiment_compare

Compare experimental PCA panels

Source: `R/plot-experiment.R:204`. Primary vignette: `v32-experimental-graphics`.


**Description**

Compare experimental PCA panels using frozen experimental PCA geometry.


**Usage**


```r
pca_plot_experiment_compare(fits, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)
```


**Arguments**

- `fits`: Uniquely named list of fits sharing identical source contracts.

- `...`: Arguments to pca_plot_experiment, common to all panels.

- `style`: Local editorial style.

- `draw`: Draw panels on current device.

- `ncol`: Number of panel columns.


**Details**

Each panel retains its own axis signs, scale and variance denominator. Panels are not superimposed or aligned. Use pca_compare_levels for numerical comparisons.


**Returns**

Named list of ggplot panels (invisible if drawn).


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  pca_plot_experiment_compare(list(individual = i, means = m))
  pca_plot_experiment_compare(list(individual = i, means = m), view = "combined")
  pca_plot_experiment_compare(list(individual = i, means = m), dims = c(2, 1),
    style = pca_plot_style(palette = "grayscale"))
}
```


### pca_variable_plot_data

Prepare variable contribution graphics without refitting

Source: `R/plot-variable.R:38`. Primary vignette: `v34-variable-graphics`.


**Description**

Prepare keyed data for static figures of variable metrics, uncertainty and descriptive selection.


**Usage**


```r
pca_variable_plot_data(object, type = c("dot", "heatmap", "pareto", "rank",
  "redundancy", "consensus", "eligibility"), metric = NULL,
  scope = c("axis", "subspace"), components = NULL,
  criterion = "contribution", threshold = .90, max_cells = 250000L)
```


**Arguments**

- `object`: Centered classical PCA fit, output of `pca_boot_variable_metrics()`, or named list of fits for consensus.

- `type`: Dot, heatmap, Pareto, rank, redundancy, consensus or bootstrap eligibility view.

- `metric`: Axis: eigenvector, covariance_loading, correlation_loading, cos2 or contribution_pct. Subspace: captured_variance, communality, subspace_contribution_pct or mean_axis_contribution_pct. NULL selects percent contribution.

- `scope`: Individual axes or leading spectral subspaces.

- `components`: Strictly increasing available indices. NULL selects all. For rank and redundancy these are the selected axes; subspace graphics use prefixes 1:k.

- `criterion`: Ranking criterion for rank and redundancy.

- `threshold`: Minimum absolute correlation for redundancy grouping.

- `max_cells`: Maximum displayed rows or matrix cells.


**Details**

For bootstrap summaries the point is the original estimate; limits are conditional pointwise percentile intervals. Insufficient eligible draws suppress intervals but not the reference estimates. Heatmaps and Pareto display original estimates only. The eligibility view uses the fraction of all attempts, not a probability of significance. Rank, redundancy and consensus are descriptive and use original fits. No axes are matched across fits.


**Returns**

A list containing keyed data, metric, scope, notes and view-specific diagnostics.


**Examples**

5 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
pca_variable_plot_data(f, "pareto", components=1)
pca_variable_plot_data(f, "heatmap", metric="cos2")
pca_variable_plot_data(f, "redundancy", threshold=.8)

# Conditional interval and eligibility views, using a small demonstration B.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                  nboot = 12, seed = 42))
b <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)
pca_variable_plot_data(b, "dot", metric = "contribution_pct")
pca_variable_plot_data(b, "eligibility")
```


### pca_plot_variable

Scientific variable contribution and uncertainty graphics

Source: `R/plot-variable.R:155`. Primary vignette: `v34-variable-graphics`.


**Description**

Construct ggplot figures for PCA variable metrics and conditional bootstrap intervals.


**Usage**


```r
pca_plot_variable(object, type = c("dot", "heatmap", "pareto", "rank",
  "redundancy", "consensus", "eligibility"), ..., style = pca_plot_style())
```


**Arguments**

- `object`: Input accepted by `pca_variable_plot_data()`.

- `type`: Graphical view.

- `...`: Arguments passed to `pca_variable_plot_data()`.

- `style`: Local editorial style.


**Details**

Dot plots show original estimates with eligible percentile intervals, and open symbols for insufficient bootstrap draws. Missing estimates are not zero. Heatmaps and Pareto show original estimates only. The cumulative Pareto line has no bootstrap interval. See `pca_variable_plot_data()` for numerical data.


**Returns**

A ggplot object.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly=TRUE)) {
  f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
  pca_plot_variable(f,"dot")
  pca_plot_variable(f,"pareto",components=1)
  pca_plot_variable(f,"heatmap",metric="correlation_loading")
}

# Original contributions plus conditional bootstrap intervals.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
  a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                    nboot = 12, seed = 42))
  b <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)
  pca_plot_variable(b, "dot", metric = "contribution_pct")
}
```


### pca_plot_variable_compare

Compare variable graphics in separate panels

Source: `R/plot-variable.R:205`. Primary vignette: `v34-variable-graphics`.


**Description**

Compare figures across distinct PCA fits or bootstrap summaries.


**Usage**


```r
pca_plot_variable_compare(objects, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)
```


**Arguments**

- `objects`: Uniquely named list of at least two fits or bootstrap summaries.

- `...`: Common arguments passed to `pca_plot_variable()`.

- `style`: Local editorial style.

- `draw`: Draw a grid of panels on the current device.

- `ncol`: Number of panel columns.


**Details**

Separate panels retain their own scales and geometry. No component matching or inference across fits is performed.


**Returns**

Named list of ggplots; invisible when draw is TRUE.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly=TRUE)) {
  a <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  b <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
  pca_plot_variable_compare(list(scaled=a,raw=b))
  pca_plot_variable_compare(list(scaled=a,raw=b),type="heatmap",metric="cos2")
  pca_plot_variable_compare(list(scaled=a,raw=b),scope="subspace",components=2)
}
```


### pca_oc_plot_data

Prepare Ovalles-Collins graphical data

Source: `R/plot-oc.R:30`. Primary vignette: `v35-oc-graphics`.


**Description**

Prepare keyed selection, sensitivity and uncertainty tables without refitting.


**Usage**


```r
pca_oc_plot_data(object, type = c("threshold", "margin", "selection",
  "persistence", "trajectory", "frequency", "eligibility", "count"),
  components = NULL, cutoff = 0.50,
  metric = c("abs_eigenvector", "contribution_pct", "abs_correlation"),
  scope = c("axis", "variable"), rule = c("any", "all"),
  step = 0.01, max_cells = 250000L)
```


**Arguments**

- `object`: Classical correlation PCA fit or result of `pca_boot_oc()`.

- `type`: Graphical view. Threshold and margin require axis scope. Persistence and count require an original fit; frequency and eligibility require bootstrap results.

- `components`: Strictly increasing available axis indices, or NULL for all. Joint bootstrap summaries require all axes originally requested.

- `cutoff`: Fixed-view cutoff in [0.50, 0.70]. Must exactly match a stored grid value for bootstrap results.

- `metric`: Threshold display scale: absolute unit eigenvector, percent contribution or absolute correlation.

- `scope`: Per-axis or joint variable summary.

- `rule`: Joint selection rule, any or all axes.

- `step`: Grid increment for deterministic sensitivity, ignored for bootstrap results.

- `max_cells`: Maximum output rows.


**Details**

Original selection uses the strict rule from Ovalles and Collins (1988), DOI 10.2136/sssaj1988.03615995005200050042x. Threshold limits on the contribution scale are monotone transformations of the eigenvector threshold percentiles. With interpolated type-7 quantiles, these transformed bounds need not equal quantiles recalculated on the transformed draws. They are not intervals of variable contribution. Bootstrap original magnitudes are recovered algebraically from stored original margin and threshold; the stored strict selection is preserved. Frequencies are conditional on eligible draws and not p-values. Missing frequencies remain missing; insufficient intervals are suppressed. Persistence measures continuous interval length, not probability. Trajectories connect grid decisions by steps, not exact critical locations between grid points.


**Returns**

List with data, type, metric, notes, bootstrap flag and threshold table where applicable.


**Examples**

5 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_oc_plot_data(f,"threshold",metric="contribution_pct")
pca_oc_plot_data(f,"persistence",scope="variable")
pca_oc_plot_data(f,"trajectory",step=.05)

# Bootstrap support and selection frequency; tiny B is only a smoke example.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                  nboot = 12, seed = 42))
o <- pca_boot_oc(a, cutoffs = c(.50, .60, .70), min_valid = 2, min_fraction = 0)
pca_oc_plot_data(o, "frequency")
pca_oc_plot_data(o, "eligibility", cutoff = .60)
```


### pca_plot_oc

Plot Ovalles-Collins selection and bootstrap sensitivity

Source: `R/plot-oc.R:156`. Primary vignette: `v35-oc-graphics`.


**Description**

Build scientific plots of deterministic and bootstrap Ovalles-Collins summaries.


**Usage**


```r
pca_plot_oc(object, type = c("threshold", "margin", "selection",
  "persistence", "trajectory", "frequency", "eligibility", "count"),
  ..., style = pca_plot_style())
```


**Arguments**

- `object`: Input accepted by `pca_oc_plot_data()`.

- `type`: Graphical view.

- `...`: Arguments to `pca_oc_plot_data()`.

- `style`: Local editorial style.


**Details**

Threshold plots show original points and threshold lines; shading denotes threshold uncertainty, not contribution uncertainty. Margin plots show conditional percentile intervals when eligible. Frequency and support heatmaps distinguish missing cells from zero values. Open symbols denote insufficient support. Trajectories show the evaluated grid only.


**Returns**

A ggplot object.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  pca_plot_oc(f,"threshold",cutoff=.6)
  pca_plot_oc(f,"trajectory")
  pca_plot_oc(f,"persistence")
}

# Conditional selection frequency, not a p-value or posterior probability.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
  a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                    nboot = 12, seed = 42))
  o <- pca_boot_oc(a, cutoffs = c(.50, .60, .70), min_valid = 2, min_fraction = 0)
  pca_plot_oc(o, "frequency")
}
```


### pca_plot_oc_compare

Compare Ovalles-Collins graphics

Source: `R/plot-oc.R:214`. Primary vignette: `v35-oc-graphics`.


**Description**

Compare original and bootstrap graphics or different PCA levels using independent panels.


**Usage**


```r
pca_plot_oc_compare(objects, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)
```


**Arguments**

- `objects`: Uniquely named list of at least two fits or bootstrap summaries.

- `...`: Common arguments to `pca_plot_oc()`.

- `style`: Editorial style.

- `draw`: Draw panels on the current device.

- `ncol`: Number of columns.


**Details**

Axes are not automatically matched; their scientific targets and scales may differ.


**Returns**

Named list of ggplots, invisibly if draw is TRUE.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  g <- pca_fit(iris[1:100,1:4],scale=TRUE,ncomp=2)
  pca_plot_oc_compare(list(full=f,subset=g))
  pca_plot_oc_compare(list(full=f,subset=g),type="margin")
  pca_plot_oc_compare(list(full=f,subset=g),type="persistence")
}
```


### pca_3d_data

Prepare frozen three-dimensional PCA and cluster coordinates

Source: `R/plot-3d.R:43`. Primary vignette: `v36-interactive-3d`.


**Description**

Prepare coordinates, point roles, keyed segments and labels for interactive or static graphics without refitting.


**Usage**


```r
pca_3d_data(object, type = c("scores", "experimental", "biplot",
  "clusters", "trajectory", "loadings"), dims = c(1L, 2L, 3L),
  group = NULL, view = "combined", profile = "projected_mean",
  weights = NULL, unit_policy = "error", links = FALSE,
  metric = c("correlation_loading", "eigenvector", "contribution_pct"),
  vector_scale = 1, max_points = 20000L)
```


**Arguments**

- `object`: Centered classical PCA fit, experimental PCA fit, or stored clustering result for clusters.

- `type`: One of the six graphical families.

- `dims`: Three distinct retained PC indices; for clusters, positions in the actual clustering matrix.

- `group`: For scores and biplot, one category per active row in stored order (names, if supplied, must match row IDs). For experimental and trajectory, treatment/time columns as in `pca_experiment_plot_data()`.

- `view,profile,weights,unit_policy,links`: Experimental projection options as in `pca_experiment_plot_data()`. Use view="observations" for trajectories without profiles.

- `metric`: Variable coordinate metric for loadings.

- `vector_scale`: Positive explicit visual multiplier of eigenvector rays for biplot.

- `max_points`: Maximum number of displayed points, checked before plotting.


**Details**

Classical fit views reject numerically null axes; three mean profiles cannot define three positive centered PCs. Cluster coordinates are the actual clustered columns, not necessarily PCA axes; labels are fitted in the full clustering geometry. Noise is distinct from a group; posterior probabilities, fuzzy degrees and density strengths are descriptive. Experimental observations and profiles retain their active or supplementary roles. Trajectories join observed times within units only. Biplot uses scores and scaled unit eigenvectors: the score-ray inner product divided by vector_scale reconstructs the selected processed subspace. Rays are not correlation loadings. For loadings, undefined correlations are rejected; percentages are nonnegative coordinates, not signed rays. No inference.


**Returns**

A pca_3d_data list with points, segments, categories, axis labels, dimensions, geometry, notes and metric metadata.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
pca_3d_data(f,group=iris$Species)
pca_3d_data(f,"biplot",vector_scale=3)
cl <- pca_cluster_hierarchical(f,k=3)
pca_3d_data(cl,"clusters")

# Three retained axes of six synthetic treatment profiles.
ex <- pca_example_agronomy(seed = 12)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
pca_3d_data(m, "experimental", view = "combined", links = TRUE)
```


### pca_plot_3d

Interactive three-dimensional scientific plots

Source: `R/plot-3d.R:195`. Primary vignette: `v36-interactive-3d`.


**Description**

Use Plotly scatter3d traces, category colours, point roles, hover and segmented paths on frozen coordinates.


**Usage**


```r
pca_plot_3d(object, type = "scores", ..., style = pca_plot_style(),
  alpha = .8, labels = FALSE, aspect = c("data", "cube"))
```


**Arguments**

- `object`: Input for `pca_3d_data()` or a prepared pca_3d_data object.

- `type`: Graphical family; ignored for prepared data.

- `...`: Arguments for data preparation; omit with prepared data.

- `style`: Local editorial style.

- `alpha`: Scalar marker opacity in (0,1].

- `labels`: Show point labels in addition to hover details.

- `aspect`: Data-proportional or cube display. Cube mode does not preserve distance proportions.


**Details**

Rotate and zoom using Plotly controls. Legend toggles traces, not data or clustering. No selection-based refitting. WebGL is required for interactive rendering. The static counterpart uses orthogonal projections, not a screenshot.


**Returns**

A Plotly object.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if(requireNamespace("plotly",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  pca_plot_3d(f,group=iris$Species)
  pca_plot_3d(f,"biplot",vector_scale=3)
  pca_plot_3d(f,"loadings",metric="contribution_pct",labels=TRUE)
}

# Supplementary plot-level points on the treatment-mean geometry.
if (requireNamespace("plotly", quietly = TRUE)) {
  ex <- pca_example_agronomy(seed = 12)
  md <- transform(ex$metadata, observation_id = rownames(ex$data))
  d <- pca_data(ex$data, metadata = md)
  g <- pca_design(d, "treatment", block = "block", design = "RCBD")
  m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
  pca_plot_3d(m, "experimental", view = "combined", links = TRUE)
}
```


### pca_plot_3d_static

Orthogonal static projections of three-dimensional plots

Source: `R/plot-3d.R:245`. Primary vignette: `v36-interactive-3d`.


**Description**

Project the same 3D points and segments onto the three coordinate planes with equal axis units. No refitting.


**Usage**


```r
pca_plot_3d_static(object, type = "scores", ..., style = pca_plot_style(),
  labels = FALSE, draw = FALSE)
```


**Arguments**

- `object`: Input for `pca_3d_data()` or prepared 3D plot data.

- `type`: Graphical family; ignored for prepared data.

- `...`: Arguments for data preparation; omit with prepared data.

- `style`: Local editorial style.

- `labels`: Show point labels.

- `draw`: Draw the three panels on the current device.


**Returns**

Named list of three ggplot objects, invisibly when draw=TRUE.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  pca_plot_3d_static(f,group=iris$Species)
  pca_plot_3d_static(f,"biplot",vector_scale=3)
  pca_plot_3d_static(f,"loadings",metric="correlation_loading")
}

# Same geometry, static alternatives for print without WebGL.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ex <- pca_example_agronomy(seed = 12)
  md <- transform(ex$metadata, observation_id = rownames(ex$data))
  d <- pca_data(ex$data, metadata = md)
  g <- pca_design(d, "treatment", block = "block", design = "RCBD")
  m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
  pca_plot_3d_static(m, "experimental", view = "combined", links = TRUE)
}
```


### pca_tour

Explore high-dimensional data with projection tours anchored to PCA

Source: `R/tour.R:29`. Primary vignette: `v37-editorial-export`.


**Description**

Explore high-dimensional data with projection tours anchored to PCA


**Usage**


```r
pca_tour(
  fit,
  type = c("grand", "guided", "local", "radial", "history"),
  dims = c(1, 2),
  group = NULL,
  angle = pi/8,
  variable = 1L,
  max_frames = 60L,
  save_history = FALSE,
  gif_file = NULL,
  ...
)
```


**Arguments**

- `fit`: A `pca_fit` object with explicit loadings.

- `type`: `"grand"`, `"guided"`, `"local"`, `"radial"`, or `"history"`.

- `dims`: Starting PCA dimensions, usually c(1,2).

- `group`: Optional point grouping for display.

- `angle`: Local-tour angular radius.

- `variable`: Variable index used by radial tour.

- `max_frames`: Maximum interactive frames.

- `save_history`: Return a saved basis history instead of animating.

- `gif_file`: Optional GIF destination; when supplied, render the saved tour history to a GIF.

- `...`: Additional arguments passed to tourr animation/history functions.


**Returns**

A saved tour history when save_history is TRUE or type is history; an invisible normalized GIF path when gif_file is supplied; otherwise the result of tourr::animate_xy.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("tourr", quietly = TRUE)) {
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 4)
  # headless-safe form: save projection histories instead of animating
  h <- pca_tour(fit, type = "grand", max_frames = 20, save_history = TRUE)
  length(h)
  h <- pca_tour(fit, type = "local", max_frames = 20, save_history = TRUE)
  length(h)
  
# BEGIN manual-only (Rd dontrun)
    pca_tour(fit, type = "guided")  # opens an interactive animation
  
# END manual-only

}
```


### pca_tour_compare

Compare PCA view with local and guided tour histories

Source: `R/tour.R:92`. Primary vignette: `v37-editorial-export`.


**Description**

Compare PCA view with local and guided tour histories


**Usage**


```r
pca_tour_compare(fit, dims = c(1, 2), max_bases = 50L, angle = pi/8)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `dims`: PCA dimensions used as the reference projection.

- `max_bases`: Number of saved bases per tour.

- `angle`: Local-tour radius.


**Returns**

A list with pca_basis, local, guided, grand, and note, containing the reference PCA basis, three saved tour histories, and an interpretation note.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("tourr", quietly = TRUE)) {
  set.seed(7)
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 4)
  tc <- pca_tour_compare(fit, max_bases = 10)
  length(tc$local)
  length(tc$grand)
}

if (requireNamespace("tourr", quietly = TRUE)) {
  set.seed(7)
  fit <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 4)
  # Anchor the comparison in a different retained plane.
  pca_tour_compare(fit, dims = c(1, 3), max_bases = 5)$pca_basis
  # Restrict the local tour to smaller rotations.
  pca_tour_compare(fit, max_bases = 5, angle = pi/16)$pca_basis
}
```


### pca_table

Create publication-ready PCA tables

Source: `R/reporting.R:24`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

Create publication-ready PCA tables


**Usage**


```r
pca_table(
  fit,
  type = c("eigenvalues", "loadings", "scores", "variables", "diagnostics",
    "preprocessing", "ncomp", "inference_global", "inference_axes",
    "bootstrap_eigenvalues", "associations"),
  component = 1L,
  selection = NULL,
  inference = NULL,
  bootstrap = NULL,
  association = NULL,
  format = c("data.frame", "gt")
)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `type`: `"eigenvalues"`, `"loadings"`, `"scores"`, `"variables"`,
`"diagnostics"`, `"preprocessing"`, `"ncomp"`, `"inference_global"`,
`"inference_axes"`, `"bootstrap_eigenvalues"`, or `"associations"`.

- `component`: Optional component for variable summaries.

- `selection`: Optional result from `pca_ncomp()` used by `type = "ncomp"`.

- `inference`: Optional result from `pca_test()`.

- `bootstrap`: Optional result from `pca_boot()`.

- `association`: Optional result from `pca_associate()`.

- `format`: `"data.frame"` or `"gt"`.


**Returns**

A data frame or gt table.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
pca_table(fit, type = "eigenvalues")
pca_table(fit, type = "variables", component = 1)

# Observation coordinates rather than variable contributions.
head(pca_table(fit, type = "scores"))
```


### pca_export_table

Export a PCA table

Source: `R/reporting.R:168`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

Export a PCA table


**Usage**


```r
pca_export_table(table, filename, digits = 4L)
```


**Arguments**

- `table`: A data frame, or an object returned by `pca_table(..., format="data.frame")`.

- `filename`: Destination. Supported extensions are csv, tsv, md, tex, xlsx, html, and docx.

- `digits`: Numeric display precision for text formats.


**Returns**

The output path invisibly.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
f <- tempfile(fileext = ".csv")
pca_export_table(pca_table(fit, type = "eigenvalues"), f)
utils::read.csv(f)

# Tab-separated scores for downstream analysis.
f <- tempfile(fileext = ".tsv")
pca_export_table(pca_table(fit, "scores"), f)
head(utils::read.delim(f)); unlink(f)
# Markdown summary with controlled display precision.
f <- tempfile(fileext = ".md")
pca_export_table(pca_table(fit, "eigenvalues"), f, digits = 3)
head(readLines(f)); unlink(f)
```


### pca_report

Generate a reproducible PCA report

Source: `R/reporting.R:89`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

Generate a reproducible PCA report


**Usage**


```r
pca_report(
  fit,
  file = NULL,
  include_diagnostics = TRUE,
  include_variable_table = TRUE,
  inference = NULL,
  selection = NULL,
  bootstrap = NULL
)
```


**Arguments**

- `fit`: A `pca_fit` object.

- `file`: Optional output path. Markdown is always supported; `.html` requires rmarkdown.

- `include_diagnostics`: Include diagnostic table.

- `include_variable_table`: Include a variable summary for the first component.

- `inference`: Optional result from `pca_test()`.

- `selection`: Optional result from `pca_ncomp()`.

- `bootstrap`: Optional result from `pca_boot()`.


**Returns**

Markdown text invisibly, and optionally a written/rendered file.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
f <- tempfile(fileext = ".md")
pca_report(fit, f)
writeLines(head(readLines(f), 6))

# A brief report without diagnostics or variable details.
pca_report(fit, include_diagnostics = FALSE, include_variable_table = FALSE)
# Include a descriptive component-selection summary.
sel <- pca_ncomp(fit, methods = "cumulative")
pca_report(fit, selection = sel)
```


### pca_report_data

Assemble a scientific report from a committed analysis

Source: `R/scientific-report.R:60`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

Assemble tables, experimental estimands, available results, stage ledger and reproduction context without refitting or rerunning bootstrap. Standalone fits can compute descriptive summaries from stored geometry.


**Usage**


```r
pca_report_data(object, title = "Principal component analysis",
  profile = c("scientific", "teaching"), include_observations = FALSE)
```


**Arguments**

- `object`: A pca_fit or pca_explorer_result from a trusted local analysis.

- `title`: Plain-text report title.

- `profile`: Scientific or teaching interpretation notes.

- `include_observations`: Include observation-level tables. Defaults to FALSE.


**Details**

Original source data are not explicitly exported as a table. Observation-level tables are optional; figures, labels and metadata may still reveal identities. The report object retains fit objects. Stored legacy inference is not revalidated.


**Returns**

A pca_scientific_report with full selected tables, notes, fit and figure sources.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
a <- pca_report_data(f)
b <- pca_report_data(f, profile="teaching", include_observations=TRUE)
e <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4]))
c <- pca_report_data(e, title="Iris analysis")
```


### pca_report_render

Render a snapshot-based scientific report

Source: `R/scientific-report.R:176`. Primary vignette: `v39-scientific-reports-benchmarks`.


**Description**

Render a report without refitting. Uses staging, rejects existing destinations, records figure failures and checks output structure.


**Usage**


```r
pca_report_render(report, file, figures = TRUE, interactive = FALSE,
  max_rows = 20L, digits = 5L, style = pca_plot_style(),
  pdf_engine = c("xelatex", "pdflatex"))
```


**Arguments**

- `report`: A pca_scientific_report.

- `file`: New destination ending in html, docx, pdf or md.

- `figures`: Generate figures from existing estimates. Markdown is text-only.

- `interactive`: Embed a self-contained Plotly score widget in HTML only.

- `max_rows`: Maximum displayed rows per table, from 1 to 1000.

- `digits`: Display precision, 2 to 12 significant digits.

- `style`: Figure editorial settings.

- `pdf_engine`: Installed LaTeX engine: xelatex or pdflatex.


**Details**

HTML and DOCX require rmarkdown and Pandoc; PDF also requires LaTeX. Interactive HTML requires Plotly, htmlwidgets, base64enc and three informative components. Use trusted local results. Word tables are editable; embedded images are not editable statistical objects. Browser and visual validation remain necessary. Concurrent writers are unsupported.


**Returns**

Invisible list containing path, format, byte size, MD5, figure ledger and embedding status.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4], ncomp=2)
a <- pca_report_data(f)
pca_report_render(a, tempfile(fileext=".md"), figures=FALSE)
if (requireNamespace("rmarkdown", quietly=TRUE) && rmarkdown::pandoc_available()) {
  pca_report_render(a, tempfile(fileext=".html"), figures=FALSE)
  pca_report_render(a, tempfile(fileext=".docx"), figures=FALSE)
}
```


## Structured PCA


### pca_asca

ANOVA simultaneous component analysis and extensions

Source: `R/asca.R:173`. Primary vignette: `v16-effect-decomposition`.


**Description**

Fit a simultaneous multivariate effect decomposition and an uncentered SCA on each nonzero-rank effect matrix.


**Usage**


```r
pca_asca(data, formula, design, ncomp = 2L, scale = FALSE,
  nperm = 0L, seed = NULL,
  engine = c("auto", "asca", "asca_plus", "rm_asca_plus"),
  ss_type = c("III", "I", "II"), random = character(),
  permutation_blocks = NULL, exchangeable = FALSE)
```


**Arguments**

- `data`: Numeric response matrix or `pca_data`. Complete finite responses required.

- `formula`: One-sided fixed-effects formula with intercept and hierarchical named terms. Use factors for categorical variables.

- `design`: Design data frame (legacy positional rows) or keyed `pca_design`.

- `ncomp`: Maximum retained components per term, capped at numerical rank.

- `scale`: Global response scaling before decomposition.

- `nperm`: Number of approximate Type III reduced-model residual permutations; zero disables tests.

- `seed`: Optional nonnegative integer seed, restored on exit.

- `engine`: Auto-select by model-matrix orthogonality and random groups, or choose classical ASCA, ASCA+ OLS, or the random-intercept RM-ASCA+ candidate.

- `ss_type`: Hypothesis sums of squares I, II or III for fixed models. Type I uses formula order, II excludes higher-order terms containing the tested term, III adjusts for all remaining terms with sum coding. Mixed models have no hypothesis SS.

- `random`: Explicit random-intercept grouping columns, with globally unique identifiers; requires lme4.

- `permutation_blocks`: Optional single metadata column for within-stratum permutations.

- `exchangeable`: Explicit confirmation that the proposed exchangeability assumptions have been reviewed. Not a validation of them. Required for keyed permutation calls.


**Details**

The legacy seven positional arguments and result fields are retained, but estimates and permutation statistics may change. Fixed effects are estimated jointly using sum coding. Orthogonal designs have additive sums of squares. Nonorthogonal effect norms need not add to total centered SS; the intercept is retained separately and the closure diagnostic includes all matrices. Hypothesis SS and effect SS are distinct. Fixed models return approximate F statistics with the full residual denominator, not parametric p-values. Permutations are Type III only; the reduced model retains all other columns, residual rows are permuted jointly across responses and the F statistic recomputed. Both raw and Holm-adjusted approximate p-values are stored in the hypothesis table. Restricted permutations do not test terms constant within strata. Legacy unkeyed calls with permutations warn unless exchangeable is explicitly confirmed. Repeated, nested and random-factor contract inference is not supported. No calibration or general exchangeability guarantee is claimed. Mixed models estimate each response by REML with random intercepts, report fixed effects, combined conditional random effects and residuals, and do not return hypothesis F or p-values. No automatic outlier removal. Zero-rank effects have NULL fits. Component percentages refer to effect inertia, not total response variance. The PCA fits of effects must not be used for row-wise inference.


**Returns**

A list of class `pca_asca`: effect_matrices, pca, effect_ss, residuals, residual_ss, total_ss, effect_p, permutation_null, effect_table, hypothesis_table, intercept, random_effect, residual_Q, reconstruction_error, nonadditivity, metadata and design information.


**References**

Camacho J, Ezenarro J, Schorn-Garcia D, Westerhuis JA (2026). From Design of Experiments to Analysis of Variance of Multivariate Data: A Tutorial Review on ANOVA Simultaneous Component Analysis. Journal of Chemometrics 40, e70151. <https://doi.org/10.1002/cem.70151>.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
# Balanced factorial: joint effect decomposition
m <- expand.grid(A = factor(1:2), B = factor(1:2), rep = 1:3)
Y <- cbind(y = 2*as.numeric(m$A) + m$rep,
           z = as.numeric(m$B) + m$rep^2)
f <- pca_asca(Y, ~ A * B, m, ncomp = 2)
f$effect_table
# Unbalanced factorial: adjusted hypothesis sums of squares
k <- seq_len(nrow(m))[-1]
f <- pca_asca(Y[k, ], ~ A * B, m[k, ], engine = "asca_plus")
f$hypothesis_table
# Fixed block, restricted approximate permutations
m <- expand.grid(trt = factor(1:3), block = factor(1:4))
set.seed(8)
Y <- cbind(y = as.numeric(m$trt) + rnorm(nrow(m)),
           z = rnorm(nrow(m)))
f <- pca_asca(Y, ~ trt + block, m, nperm = 19, seed = 3,
              permutation_blocks = "block", exchangeable = TRUE)
f$hypothesis_table
```


### pca_asca_scores

ASCA effect and augmented scores

Source: `R/asca.R:325`. Primary vignette: `v16-effect-decomposition`.


**Description**

Project an effect and the effect plus a reference matrix onto the same effect loadings.


**Usage**


```r
pca_asca_scores(fit, term, reference = "residual", exploratory = FALSE)
```


**Arguments**

- `fit`: Current-schema pca_asca object.

- `term`: Nonzero-rank effect name.

- `reference`: "residual", "random" (combined conditional random effects), or another named term.

- `exploratory`: Explicit opt-in for untested or nonsignificant effects or nonstandard references.


**Details**

The result is a descriptive representation of variability and not a confidence region. Mixed models and nonstandard references always require exploratory=TRUE; no validated mixed-model error denominator is inferred. The default nonexploratory mode requires Holm-adjusted approximate p below 0.05 and the fixed-model residual reference; validity still depends on the unverified permutation assumptions.


**Returns**

Effect and augmented score matrices with keyed metadata, reference and inference labels.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
m <- expand.grid(A=factor(1:2), B=factor(1:2), rep=1:3)
Y <- cbind(y=2*as.numeric(m$A)+m$rep,z=as.numeric(m$B)+m$rep^2)
f <- pca_asca(Y,~ A+B,m)
pca_asca_scores(f,"A",exploratory=TRUE)
pca_asca_scores(f,"A",reference="B",exploratory=TRUE)
k <- seq_len(nrow(m))[-1]
f <- pca_asca(Y[k,],~ A+B,m[k,],engine="asca_plus")
pca_asca_scores(f,"B",exploratory=TRUE)
```


### pca_within_between

Common-scale within- and between-unit PCA

Source: `R/asca.R:291`. Primary vignette: `v16-effect-decomposition`.


**Description**

Separate within-unit deviations and between-unit profiles on a single scale, retaining all observations.


**Usage**


```r
pca_within_between(data, design, scale = TRUE, ncomp = 2L)
```


**Arguments**

- `data`: Numeric matrix or pca_data contract.

- `design`: Keyed pca_design with explicit experimental unit.

- `scale`: Global scaling before decomposition.

- `ncomp`: Maximum components per matrix.


**Details**

The total centered matrix equals the sum of the two matrices, whose Frobenius sums of squares are additive. Between-unit means are repeated per observation: units with more observations receive more weight. This is not equal-unit PCA. No resampling or independence claim is made. Zero-rank parts have NULL fits.


**Returns**

A pca_within_between list containing within, between, unit_means, unit_id, metadata, pca, ss, percent, closure and preprocessing.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, each=3),
                plot = rep(1:2, each=3), day = rep(1:3, 2))
d <- pca_data(cbind(y=1:6,z=c(4,2,7,5,8,9)),
              observation_id=m$observation_id, metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g)$ss
# Unequal numbers of occasions
m <- m[-1, ]; d <- pca_data(cbind(y=2:6,z=c(2,7,5,8,9)),
              observation_id=m$observation_id, metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g,scale=FALSE)$percent
# No between-unit variation
m <- data.frame(observation_id=letters[1:4], trt=rep("A",4),
                plot=rep(1:2,each=2),day=rep(1:2,2))
d <- pca_data(cbind(y=c(1,3,1,3),z=c(2,4,2,4)),
              observation_id=m$observation_id,metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g)$pca$between
```


### pca_multiblock

Multiblock PCA by block scaling and concatenation

Source: `R/structured.R:160`. Primary vignette: `v07-structured-experimental-streaming-pca`.


**Description**

Multiblock PCA by block scaling and concatenation


**Usage**


```r
pca_multiblock(
  blocks,
  ncomp = NULL,
  block_scale = c("frobenius", "first_singular", "none"),
  center = TRUE,
  scale = FALSE,
  transform = "none"
)
```


**Arguments**

- `blocks`: Named list of numeric matrices sharing the same observations.

- `ncomp`: Number of consensus components.

- `block_scale`: `"frobenius"`, `"first_singular"`, or `"none"`.

- `center`: Center each block.

- `scale`: Variable scaling within each block.

- `transform`: Optional element-wise transformation applied within each block.


**Returns**

A `pca_fit` object augmented with block scores and block contributions.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
set.seed(2)
soil <- matrix(rnorm(60 * 4), 60, 4)
climate <- matrix(rnorm(60 * 3), 60, 3)
mb <- pca_multiblock(list(soil = soil, climate = climate),
                     block_scale = "frobenius", ncomp = 2)
mb$extra$block_contributions

# Equalize the leading singular value of each block.
pca_multiblock(list(soil = soil, climate = climate),
               block_scale = "first_singular", ncomp = 2)$eigenvalues
# Keep block scales unchanged; compare the resulting geometry.
pca_multiblock(list(soil = soil, climate = climate),
               block_scale = "none", ncomp = 2)$extra$block_contributions
```


### pca_incremental_init

Initialize an incremental PCA state

Source: `R/structured.R:220`. Primary vignette: `v07-structured-experimental-streaming-pca`.


**Description**

Initialize an incremental PCA state


**Usage**


```r
pca_incremental_init(p, center = TRUE, scale = FALSE)
```


**Arguments**

- `p`: Number of variables.

- `center`: Center data in the final model.

- `scale`: Scale data to unit variance in the final model.


**Returns**

An object of class pca_incremental_state with zero observations, running means and cross-product accumulators, centering and scaling flags, and initially unset variable names.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
# Streaming PCA over three chunks
set.seed(9)
X <- matrix(rnorm(600), 150, 4)
st <- pca_incremental_init(4, center = TRUE, scale = TRUE)
st <- pca_incremental_update(st, X[1:50, ])
st <- pca_incremental_update(st, X[51:100, ])
st <- pca_incremental_update(st, X[101:150, ])
fit <- pca_incremental_finalize(st, ncomp = 2)
fit$eigenvalues

# Initialize a covariance-scale stream.
a <- pca_incremental_init(3, scale = FALSE)
a <- pca_incremental_update(a, X[, 1:3])
pca_incremental_finalize(a, ncomp = 2)$eigenvalues
# Initialize a stream for a two-variable instrument.
b <- pca_incremental_init(2, center = TRUE, scale = TRUE)
b <- pca_incremental_update(b, X[, 1:2])
pca_incremental_finalize(b, ncomp = 2)$loadings
```


### pca_incremental_update

Update an incremental PCA state with a batch

Source: `R/structured.R:248`. Primary vignette: `v07-structured-experimental-streaming-pca`.


**Description**

Update an incremental PCA state with a batch


**Usage**


```r
pca_incremental_update(state, batch)
```


**Arguments**

- `state`: Incremental state.

- `batch`: Numeric matrix with the same variables.


**Returns**

The updated pca_incremental_state containing the accumulated observation count, mean and cross-products. Assign the returned object to retain the update.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
set.seed(7)
st <- pca_incremental_init(3, center = TRUE)
st <- pca_incremental_update(st, matrix(rnorm(30), 10, 3))
st$n

# Add a second batch to an existing state.
set.seed(7)
st <- pca_incremental_update(st, matrix(rnorm(45), 15, 3))
st$n
# Accumulate observations in a standardized stream.
a <- pca_incremental_init(2, scale = TRUE)
a <- pca_incremental_update(a, matrix(rnorm(40), 20, 2))
pca_incremental_finalize(a, ncomp = 2)$eigenvalues
```


### pca_incremental_finalize

Finalize an incremental PCA state

Source: `R/structured.R:290`. Primary vignette: `v07-structured-experimental-streaming-pca`.


**Description**

Finalize an incremental PCA state


**Usage**


```r
pca_incremental_finalize(state, ncomp = NULL)
```


**Arguments**

- `state`: Incremental state.

- `ncomp`: Number of components.


**Returns**

A `pca_fit` object containing eigenvectors/eigenvalues; scores are not available without replaying observations.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
set.seed(7)
st <- pca_incremental_init(3, center = TRUE)
st <- pca_incremental_update(st, matrix(rnorm(60), 20, 3))
fit <- pca_incremental_finalize(st, ncomp = 2)
fit$loadings

# Standardized streaming covariance, retaining one direction.
set.seed(7)
x <- matrix(rnorm(90), 30, 3)
a <- pca_incremental_update(pca_incremental_init(3, scale = TRUE), x)
pca_incremental_finalize(a, ncomp = 1)$eigenvalues
# Retain the complete three-dimensional covariance geometry.
pca_incremental_finalize(a, ncomp = 3)$eigenvalues
```


## Interactive research Explorer


### pca_explorer_analyze

Run a reproducible pcaLab Explorer analysis without a browser

Source: `R/explorer.R:88`. Primary vignette: `v38-explorer-and-teaching`.


**Description**

Runs the research workflow independently of Shiny. Core failures stop; optional stages record errors and warnings.


**Usage**


```r
pca_explorer_analyze(data, settings = list())
```


**Arguments**

- `data`: Data frame; selected responses must be complete finite numeric columns (numeric strings accepted).

- `settings`: Named list of Explorer settings. Required: variables (response names).


**Details**

Defaults: centered scaled classical PCA, two components, seed 123, no design, clustering or bootstrap. See the Explorer section of the integrated workflow vignette for settings. Adjusted means use fixed treatment-factor interactions and additive block effects, restricted to independent CRD, RCBD and factorial designs. No arbitrary formulas are evaluated. Bootstrap requires explicit confirmation.


**Returns**

A list with committed settings, source data, fit, optional results, tables, stage ledger, RNG kind and session information.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
a <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4]))
b <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4], cluster="kmeans"))
c <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4],
  design="CRD", treatment="Species", level="means"))
```


### pca_explorer_app

Launch the integrated pcaLab Explorer

Source: `R/explorer.R:188`. Primary vignette: `v38-explorer-and-teaching`.


**Description**

Local interactive research workflow for PCA, experimental profiles, clustering, bootstrap and scientific graphics. Not a hardened public hosting service.


**Usage**


```r
pca_explorer_app(launch.browser = TRUE, ..., run = TRUE)
```


**Arguments**

- `launch.browser`: Open a browser when running the app.

- `...`: Arguments passed to shiny::runApp for local use.

- `run`: If FALSE, return a Shiny application object without starting a server.


**Returns**

A Shiny application when run is FALSE; otherwise the result of runApp.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
# Construct the app without opening a browser or starting a server.
if (requireNamespace("shiny", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  app <- pca_explorer_app(run = FALSE)
  stopifnot(inherits(app, "shiny.appobj"))
}

# BEGIN manual-only (Rd dontrun)
# Launch the interactive app; stop it before running the next example.
pca_explorer_app()
# Run the server locally without opening the browser.
pca_explorer_app(launch.browser = FALSE, host = "127.0.0.1")
# END manual-only
```


## Teaching


### pca_teach_app

Launch the interactive PCA teaching laboratory

Source: `R/teach-app.R:25`. Primary vignette: `v38-explorer-and-teaching`.


**Description**

The application connects geometric rotation, projected variance,
eigenvalues/eigenvectors, scores, loadings, dimensionality selection, and
low-rank reconstruction. It uses only synthetic demonstration data and is
intended for teaching rather than inferential analysis.


**Usage**


```r
pca_teach_app(launch.browser = TRUE, ...)
```


**Arguments**

- `launch.browser`: Passed to `shiny::runApp()`.

- `...`: Additional arguments passed to `shiny::runApp()`.


**Returns**

The result of shiny::runApp after launching the installed teaching application; the call runs the application until it stops.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
# BEGIN manual-only (Rd dontrun)
  pca_teach_app(launch.browser = FALSE)
# END manual-only



# BEGIN manual-only (Rd dontrun)
  # Open the application in the default browser.
  pca_teach_app(launch.browser = TRUE)
  # Local server with an explicit port; stop it before running other examples.
  pca_teach_app(launch.browser = FALSE, host = "127.0.0.1", port = 8765)
# END manual-only
```


### pca_teach_rotation

Teach planar rotation and weighted linear combinations

Source: `R/teaching.R:23`. Primary vignette: `v01-foundations-eigen-svd-and-reconstruction`.


**Description**

Teach planar rotation and weighted linear combinations


**Usage**


```r
pca_teach_rotation(data = NULL, angle = 45)
```


**Arguments**

- `data`: Two-column numeric data; a simple example is generated when NULL.

- `angle`: Rotation angle in degrees.


**Returns**

An object of class pca_teaching. Its data list contains original coordinates, rotated coordinates, the rotation matrix, and the angle in degrees.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_rotation(angle = 37)
t$data$rotation
# pairwise distances are preserved under rotation
as.matrix(dist(t$data$original))
as.matrix(dist(t$data$rotated))

# Identity rotation on two measured variables.
pca_teach_rotation(iris[, 1:2], angle = 0)$data$rotation
# Right-angle rotation exchanges the coordinate directions.
pca_teach_rotation(iris[, 1:2], angle = 90)$data$rotation
```


### pca_teach_variance

Teach variance maximization over projection directions

Source: `R/teaching.R:49`. Primary vignette: `v01-foundations-eigen-svd-and-reconstruction`.


**Description**

Teach variance maximization over projection directions


**Usage**


```r
pca_teach_variance(data = NULL, angles = seq(0, 180, by = 1))
```


**Arguments**

- `data`: Two-column numeric data.

- `angles`: Candidate angles in degrees.


**Returns**

An object of class pca_teaching. Its data frame contains the candidate angles and the sample variances of their projections.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_variance()
head(t$data)
t$data$angle[which.max(t$data$projected_variance)]

# A coarse grid illustrates numerical approximation to the optimum.
pca_teach_variance(angles = seq(0, 180, by = 30))$data
# Two measured variables, on a finer grid.
pca_teach_variance(iris[, 1:2], angles = seq(0, 180, by = 5))$data
```


### pca_teach_eigen

Teach eigenvalues and eigenvectors in PCA

Source: `R/teaching.R:74`. Primary vignette: `v01-foundations-eigen-svd-and-reconstruction`.


**Description**

Teach eigenvalues and eigenvectors in PCA


**Usage**


```r
pca_teach_eigen(data = NULL, scale = FALSE)
```


**Arguments**

- `data`: Numeric data.

- `scale`: Standardize before building the covariance/correlation matrix.


**Returns**

An object of class pca_teaching. Its data list contains the covariance or correlation matrix, eigenvalues, eigenvectors, and norms of the eigen-equation residuals.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_eigen(iris[, 1:4], scale = TRUE)
t$data$eigenvalues
max(t$data$eigen_equation_residual)

# Default two-variable teaching data.
pca_teach_eigen()$data$eigenvalues
# Covariance matrix instead of correlation matrix.
pca_teach_eigen(iris[, 1:4], scale = FALSE)$data$eigenvalues
```


### pca_teach_svd

Teach singular value decomposition and its equivalence to PCA

Source: `R/teaching.R:99`. Primary vignette: `v01-foundations-eigen-svd-and-reconstruction`.


**Description**

Teach singular value decomposition and its equivalence to PCA


**Usage**


```r
pca_teach_svd(data = NULL, scale = FALSE)
```


**Arguments**

- `data`: Numeric data.

- `scale`: Standardize variables.


**Returns**

An object of class pca_teaching. Its data list contains U, D (singular values), V, and the corresponding PCA eigenvalues.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_svd(iris[, 1:4], scale = TRUE)
head(t$data$V)
t$data$eigenvalues

# Default simulated agronomy demonstration.
pca_teach_svd()$data$eigenvalues
# Covariance SVD rather than standardized SVD.
pca_teach_svd(iris[, 1:4], scale = FALSE)$data$eigenvalues
```


### pca_teach_scores

Teach scores

Source: `R/teaching.R:124`. Primary vignette: `v02-classical-preprocessing-interpretation`.


**Description**

Teach scores


**Usage**


```r
pca_teach_scores(fit = NULL)
```


**Arguments**

- `fit`: Optional PCA fit.


**Returns**

An object of class pca_teaching containing the fitted score matrix in its data field.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_scores()
head(t$data)

# Standardized measurements in two retained dimensions.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
head(pca_teach_scores(f)$data)
# Compare scores in a rank-one covariance approximation.
ex <- pca_example_agronomy(seed = 7)
f <- pca_fit(ex$data, scale = FALSE, ncomp = 1)
head(pca_teach_scores(f)$data)
```


### pca_teach_loadings

Teach loadings and variable-component relationships

Source: `R/teaching.R:147`. Primary vignette: `v02-classical-preprocessing-interpretation`.


**Description**

Teach loadings and variable-component relationships


**Usage**


```r
pca_teach_loadings(fit = NULL)
```


**Arguments**

- `fit`: Optional PCA fit.


**Returns**

An object of class pca_teaching. Its data list contains loadings, correlation loadings, contributions, and cos2 as stored in the supplied fit.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_loadings()
t$data$loadings[, 1:2]
t$data$cos2[, 1:2]

# Standardized fit: compare contribution and representation.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
pca_teach_loadings(f)$data$contributions
# Covariance fit: examine the correlation loadings separately.
f <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_teach_loadings(f)$data$correlations
```


### pca_teach_reconstruction

Teach low-rank reconstruction

Source: `R/teaching.R:170`. Primary vignette: `v01-foundations-eigen-svd-and-reconstruction`.


**Description**

Teach low-rank reconstruction


**Usage**


```r
pca_teach_reconstruction(fit = NULL)
```


**Arguments**

- `fit`: Optional PCA fit.


**Returns**

An object of class pca_teaching. Its data frame contains the retained rank k and reconstruction RMSE in processed coordinates.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_reconstruction()
t$data  # RMSE decreases with retained rank

# Complete correlation geometry of four variables.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 4)
pca_teach_reconstruction(f)$data
# Truncated covariance geometry: residual error need not reach zero.
f <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_teach_reconstruction(f)$data
```


### pca_teach_scaling

Teach the effects of scaling

Source: `R/teaching.R:193`. Primary vignette: `v02-classical-preprocessing-interpretation`.


**Description**

Teach the effects of scaling


**Usage**


```r
pca_teach_scaling(data = NULL)
```


**Arguments**

- `data`: Optional numeric data.


**Returns**

An object of class pca_teaching. Its data list contains two-component covariance and correlation PCA fits.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_scaling()
t$data$covariance_pca$eigenvalues
t$data$correlation_pca$eigenvalues

# Measurements in their original units.
pca_teach_scaling(iris[, 1:4])$data$correlation_pca$eigenvalues
# Change the first variable's unit without changing correlations.
x <- iris[, 1:4]; x[, 1] <- 100 * x[, 1]
pca_teach_scaling(x)$data$covariance_pca$eigenvalues
```


### pca_teach_ncomp

Teach component-number selection

Source: `R/teaching.R:216`. Primary vignette: `v03-dimension-inference-bootstrap-stability`.


**Description**

Teach component-number selection


**Usage**


```r
pca_teach_ncomp(data = NULL, nperm = 99L)
```


**Arguments**

- `data`: Optional numeric data.

- `nperm`: Number of reference datasets for the demonstration.


**Returns**

An object of class pca_teaching containing the pca_ncomp result in its data field.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_ncomp(nperm = 19)
t$data$recommendations

# Small simulation with a planted rank-two signal.
s <- pca_simulate(n = 60, p = 5, rank = 2, seed = 7)
pca_teach_ncomp(s$data, nperm = 19)$data$recommendations
# Real measurements, with a different reference ensemble size.
pca_teach_ncomp(iris[, 1:4], nperm = 29)$data$recommendations
```


### pca_teach_biplot

Teach biplot geometry

Source: `R/teaching.R:241`. Primary vignette: `v02-classical-preprocessing-interpretation`.


**Description**

Teach biplot geometry


**Usage**


```r
pca_teach_biplot(fit = NULL, dims = c(1, 2))
```


**Arguments**

- `fit`: Optional PCA fit.

- `dims`: Two components.


**Returns**

An object of class pca_teaching. Its data list contains scores, loadings, and correlation loadings for the requested component indices.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
t <- pca_teach_biplot()
dim(t$data$scores)
dim(t$data$loadings)

# Use a fitted correlation PCA in a non-leading plane.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 3)
pca_teach_biplot(f, dims = c(1, 3))$data$loadings
# Contrast the covariance geometry.
f <- pca_fit(iris[, 1:4], scale = FALSE, ncomp = 2)
pca_teach_biplot(f)$data$correlation_loadings
```


### pca_teach_lab_data

Compute the advanced PCA teaching laboratory

Source: `R/teach-lab.R:33`. Primary vignette: `v38-explorer-and-teaching`.


**Description**

Constructed agronomy examples for teaching PCA geometry, preprocessing, rank, experimental profiles, clustering and variable selection.


**Usage**


```r
pca_teach_lab_data(scenario = c("balanced", "mixed_units", "outlier"),
  standardize = TRUE, angle = 45, rank = 2L, cutoff = 0.50, k = 3L,
  level = c("individual", "means"), nboot = 0L, seed = 123L)
```


**Arguments**

- `scenario`: Constructed balanced block data, unit conversion, or injected extreme yield observation.

- `standardize`: Logical; use correlation rather than covariance PCA.

- `angle`: Projection angle in degrees in the first two processed traits.

- `rank`: Reconstruction rank from 1 to 4.

- `cutoff`: Ovalles-Collins cutoff from 0.50 to 0.70.

- `k`: Number of Ward groups from 2 to 4, using PC1 and PC2.

- `level`: Individual plots or treatment means for the active analysis and bootstrap.

- `nboot`: Zero or 10 to 200 bootstrap attempts.

- `seed`: Integer bootstrap seed.


**Details**

No empirical claims or automatic exclusions. Whole-block bootstrap illustrates an assumed exchangeable-block population; small attempt counts do not establish calibrated inference. OC requires standardized PCA. Scaling comparison uses individual plot data, even when the active geometry is means.


**Returns**

A list of data, design, individual and mean fits, active fit, planar projection, algebra, reconstruction, scaling comparison, clustering, optional OC and bootstrap results, and settings.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
a <- pca_teach_lab_data(angle=90, rank=1)
a$projection$variance
b <- pca_teach_lab_data("mixed_units", standardize=FALSE, rank=2)
b$scaling
c <- pca_teach_lab_data("outlier", cutoff=.65, k=4)
c$reconstruction$rows
```


### pca_teach_lab_app

Launch the advanced interactive PCA teaching laboratory

Source: `R/teach-lab.R:125`. Primary vignette: `v38-explorer-and-teaching`.


**Description**

Nine teaching tabs, constructed agronomy data, interactive projection and reconstruction, experimental PCA, clustering, variable selection, block bootstrap, optional 3D, and exercises with feedback. Requires shiny and ggplot2. The original teaching app and Explorer remain unchanged.


**Usage**


```r
pca_teach_lab_app(launch.browser = TRUE, ..., run = TRUE)
```


**Arguments**

- `launch.browser`: Open a browser when running the application.

- `...`: Arguments passed to shiny::runApp.

- `run`: Return a Shiny application object without launching the server if FALSE.


**Returns**

A Shiny application when run is FALSE; otherwise the result of runApp.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
# Construct the app without opening a browser or starting a server.
if (requireNamespace("shiny", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  app <- pca_teach_lab_app(run = FALSE)
  stopifnot(inherits(app, "shiny.appobj"))
}

# BEGIN manual-only (Rd dontrun)
# Launch the interactive app; stop it before running the next example.
pca_teach_lab_app()
# Run the server locally without opening the browser.
pca_teach_lab_app(launch.browser = FALSE, host = "127.0.0.1")
# END manual-only
```


## Clustering on PCA scores


### pca_cluster

Cluster observations based on PCA scores

Source: `R/clustering.R:173`. Primary vignette: `v27-hierarchical-clustering`.


**Description**

Performs clustering on PCA scores (or any numeric matrix)
using a specified method and optional pre-determined k.

Performs clustering on PCA scores (or any numeric matrix)
using a specified method and optional pre-determined k.


**Usage**


```r
pca_cluster(
  x,
  method = c("kmeans", "pam", "hclust", "mclust", "dbscan", "clara", "hdbscan", "fuzzy"),
  k = NULL,
  dims = NULL,
  nstart = 25,
  ...
)
```


**Arguments**

- `x`: A `pca_fit` object or numeric matrix.

- `method`: Clustering method: `"kmeans"`, `"pam"`,
`"hclust"`, `"mclust"`, `"dbscan"`, `"clara"`, `"hdbscan"`, or `"fuzzy"`.

- `k`: Number of clusters. If `NULL`, a default of 3 is used for partition methods. For density methods leave k NULL.

- `dims`: Integer vector of score/component indices to use.

- `nstart`: Number of random starts for k-means.

- `...`: Additional arguments passed to the method.


**Details**

For method="hclust", named options are forwarded to `pca_cluster_hierarchical`. Default Ward.D2 uses Euclidean distances. A height cut requires k=NULL. The result includes the tree and fitted row IDs. For k-means, PAM and CLARA, see `pca_cluster_partition`. For DBSCAN and HDBSCAN, see `pca_cluster_density`; label zero is noise. For Gaussian mixtures and fuzzy c-means see `pca_cluster_probabilistic` and `pca_cluster_fuzzy`. Soft clustering stability is deferred.


**Returns**

A `pca_cluster` object.

A `pca_cluster` object containing the partition, scores used,
and reference to the PCA fit.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
cl
table(cl$cluster, iris$Species)
cl <- pca_cluster(iris[, 1:4], method = "hclust", k = 3, linkage = "average", distance = "manhattan")
pca_cluster(matrix(c(0, 1, 5, 7), ncol = 1), method = "hclust", linkage = "single", height = 2)
```


### pca_cluster_hierarchical

Hierarchical clustering of fitted PCA rows or a numeric matrix

Source: `R/clustering-hierarchical.R:94`. Primary vignette: `v27-hierarchical-clustering`.


**Description**

Agglomerative hierarchical clustering with explicit distance, linkage, target and cut.


**Usage**


```r
pca_cluster_hierarchical(x, k = NULL, dims = NULL,
  linkage = c("ward.D2", "average", "complete", "single", "mcquitty"),
  distance = c("euclidean", "manhattan", "maximum", "canberra", "minkowski"),
  minkowski_p = 2, height = NULL, space = c("scores", "preprocessed"),
  max_dist_bytes = 512 * 1024^2)
```


**Arguments**

- `x`: A pca_fit object or real numeric matrix/data frame.

- `k`: Number of groups (one through n). Defaults to min(3, n-1) if height is absent.

- `dims`: Distinct positive component indices for score space.

- `linkage`: Ward.D2, average (UPGMA), complete, single or mcquitty (WPGMA).

- `distance`: Euclidean, Manhattan, maximum, Canberra or Minkowski distance.

- `minkowski_p`: Minkowski exponent, at least one (default two).

- `height`: Optional finite nonnegative tree cut height, mutually exclusive with k.

- `space`: Scores (or supplied matrix), or the stored preprocessed variables of a classical fit.

- `max_dist_bytes`: Approximate workspace budget in bytes, four condensed distance vectors; not a guarantee of total process memory.


**Details**

Ward.D2 requires ordinary Euclidean distances. No extra scaling is performed. Experimental means and individual observations are separate targets. Supplementary projections are not assigned to clusters. Ties can depend on input order. The output is descriptive; silhouettes are NA if undefined or the optional cluster package is absent. The cophenetic correlation is NA for constant distances.


**Returns**

A pca_cluster object containing a tree, condensed distances, partition, cut, observation IDs, metadata when available, silhouette widths and cophenetic correlation.


**See also**

`pca_cluster`, `pca_cluster_evaluate`


**Examples**

5 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_hierarchical(f, k = 3)
pca_cluster_hierarchical(iris[, 1:4], k = 3,
  linkage = "average", distance = "manhattan")
z <- matrix(c(0, 1, 5, 7), ncol = 1)
pca_cluster_hierarchical(z, height = 2, linkage = "single")

# Synthetic agronomy: different active units, not equivalent partitions.
ex <- pca_example_agronomy(seed = 12)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
i <- pca_experiment(d, g, level = "individual", ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_cluster_hierarchical(i, k = 3)
pca_cluster_hierarchical(m, k = 3)
```


### pca_cluster_partition

Partition clustering of active PCA rows

Source: `R/clustering-partition-density.R:106`. Primary vignette: `v28-partition-density-clustering`.


**Description**

Fit a hard partition to the supplied matrix or the active rows of a PCA fit.


**Usage**


```r
pca_cluster_partition(x, k = 3L, method = c("kmeans", "pam", "clara"),
    dims = NULL, metric = c("euclidean", "manhattan"),
    space = c("scores", "preprocessed"), nstart = 25L, seed = NULL,
    silhouette = TRUE, max_dist_bytes = 512 * 1024^2, ...)
```


**Arguments**

- `x`: A pca_fit or numeric matrix/data frame.

- `k`: Requested number of groups, less than the row count.

- `method`: K-means, PAM or CLARA.

- `dims`: Distinct positive component indices.

- `metric`: Euclidean or Manhattan; k-means requires Euclidean.

- `space`: Scores or stored preprocessed classical PCA variables.

- `nstart`: Number of random starts for k-means.

- `seed`: Optional local seed, restoring the caller's RNG state.

- `silhouette`: Whether to compute exact silhouettes when feasible.

- `max_dist_bytes`: Approximate four-vector distance workspace budget.

- `...`: Named engine options: k-means algorithm, iter.max, trace;
PAM medoids, do.swap, trace.lev, variant, pamonce;
CLARA samples, sampsize, trace, pamLike, correct.d.


**Details**

No additional scaling. CLARA uses R's RNG and defaults to five samples, with pamLike and correct.d enabled. K-means defaults to 100 iterations. The engine result and active row metadata are retained. The budget is not a total memory bound. Exact silhouette may be omitted for large inputs, with status recorded. Euclidean WSS and CH are not reported for Manhattan geometry. Engine warnings remain visible. Supplementary rows are not assigned. Results are descriptive.


**Returns**

A pca_cluster object with keyed membership, geometry, engine and diagnostics.


**See also**

`pca_cluster_density`, `pca_cluster_hierarchical`


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_cluster_partition(iris[, 1:4], k = 3, seed = 7)
if (requireNamespace("cluster", quietly = TRUE))
  pca_cluster_partition(iris[, 1:4], 3, "pam", metric = "manhattan")
if (requireNamespace("cluster", quietly = TRUE))
  pca_cluster_partition(iris[, 1:4], 3, "clara", seed = 7, samples = 8)

# Cluster treatment means rather than plots; keep the two targets separate.
ex <- pca_example_agronomy(seed = 12)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_cluster_partition(m, k = 2, seed = 42)
```


### pca_cluster_density

Density clustering of active PCA rows

Source: `R/clustering-partition-density.R:178`. Primary vignette: `v28-partition-density-clustering`.


**Description**

Detect density-based groups in the active input geometry using optional package dbscan.


**Usage**


```r
pca_cluster_density(x, method = c("dbscan", "hdbscan"), eps = NULL,
    minPts = 5L, dims = NULL, space = c("scores", "preprocessed"),
    borderPoints = TRUE, silhouette = TRUE, max_dist_bytes = 512 * 1024^2)
```


**Arguments**

- `x`: A pca_fit or numeric matrix/data frame.

- `method`: DBSCAN or HDBSCAN.

- `eps`: Positive finite radius, required only for DBSCAN.

- `minPts`: Minimum points parameter, including the point itself.

- `dims`: Distinct positive component indices.

- `space`: Scores or stored preprocessed classical PCA variables.

- `borderPoints`: Include DBSCAN border points; FALSE requests DBSCAN*. Omit for HDBSCAN.

- `silhouette`: Compute exact silhouette for non-noise rows when feasible.

- `max_dist_bytes`: Approximate distance workspace budget; not a total memory bound.


**Details**

Euclidean distances only. The detected k excludes label zero (noise).
Noise has NA silhouette; conditional silhouette must be interpreted together with coverage. All-noise and one-group results are valid but silhouettes are undefined. HDBSCAN membership strength is not a calibrated posterior probability. No extra scaling or supplementary assignment. A conservative memory guard is applied to HDBSCAN. Results are descriptive.


**Returns**

A pca_cluster object with engine, keyed membership, number of groups, noise count, coverage and diagnostic status.


**See also**

`pca_cluster_partition`, `pca_cluster_hierarchical`


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("dbscan", quietly = TRUE)) {
  z <- rbind(cbind(0:4/20, 0), cbind(3 + 0:4/20, 3), c(10, 10))
  pca_cluster_density(z, eps = 0.3, minPts = 3)
  pca_cluster_density(z, eps = 0.001, minPts = 3)
  pca_cluster_density(z, method = "hdbscan", minPts = 3)
}
```


### pca_cluster_probabilistic

Gaussian mixture clustering of active PCA rows

Source: `R/clustering-soft.R:72`. Primary vignette: `v29-soft-clustering`.


**Description**

Gaussian mixture clustering of active PCA rows.


**Usage**


```r
pca_cluster_probabilistic(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2, ...)
```


**Arguments**

- `x`: A pca_fit or real numeric matrix/data frame.

- `k`: Fixed number of Gaussian mixture components, at least one.

- `dims`: Selected PC indices.

- `space`: Scores or stored preprocessed classical PCA variables.

- `seed`: Optional local RNG seed.

- `silhouette`: Compute descriptive hard-partition silhouette.

- `max_dist_bytes`: Approximate distance workspace budget.

- `...`: Named Mclust options: modelNames, prior, control, initialization,
warn, verbose. Noise initialization and cached BIC fits are not supported.


**Details**

BIC selects covariance structure at fixed k. Posterior membership
is conditional on the fitted model, not sampling uncertainty or a
calibrated prediction guarantee. Engine warnings are not suppressed.
No additional scaling is performed. WSS, CH and silhouettes refer only
to the maximum-membership partition in Euclidean geometry.


**Returns**

A pca_cluster with conditional posterior membership, model_k,
hard cluster count k, entropy, ambiguity, BIC and engine details.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("mclust", quietly = TRUE)) {
pca_cluster_probabilistic(iris[, 1:4], 3, modelNames = "EEE")
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_probabilistic(f, 2, dims = 1:2, modelNames = "EII")
pca_cluster_probabilistic(iris[, 1:4], 1, modelNames = "EEE")
}
```


### pca_cluster_fuzzy

Fuzzy c-means clustering of active PCA rows

Source: `R/clustering-soft.R:134`. Primary vignette: `v29-soft-clustering`.


**Description**

Fuzzy c-means clustering of active PCA rows.


**Usage**


```r
pca_cluster_fuzzy(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), m = 2, nstart = 10L,
    iter.max = 300L, reltol = 1e-8, seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2)
```


**Arguments**

- `x`: A pca_fit or real numeric matrix/data frame.

- `k`: Number of fuzzy groups, at least two and less than row count.

- `dims`: Selected PC indices.

- `space`: Scores or stored preprocessed classical PCA variables.

- `m`: Fuzzifier greater than one.

- `nstart`: Number of random initializations.

- `iter.max`: Maximum iterations per initialization.

- `reltol`: Positive engine stopping tolerance.

- `seed`: Optional local RNG seed.

- `silhouette`: Compute hard-partition silhouette when defined.

- `max_dist_bytes`: Approximate distance workspace budget.


**Details**

Uses e1071 batch c-means with equal row weights and Euclidean
distances. Only finite starts below the iteration cap are eligible;
the lowest recomputed objective is retained. This is not a global optimum
or independent convergence certificate. Fuzzy degrees are not probabilities.
Xie-Beni is undefined for coincident centers. No extra scaling.


**Returns**

A pca_cluster with fuzzy membership, centers, objective, per-start
diagnostics, partition coefficient, modified coefficient and Xie-Beni index.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("e1071", quietly = TRUE)) {
pca_cluster_fuzzy(iris[, 1:4], 3, seed = 7)
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_fuzzy(f, 2, m = 1.5, seed = 8)
pca_cluster_fuzzy(iris[, 1:4], 3, m = 2.5, seed = 9)
}
```


### pca_cluster_validate

Validate a fitted clustering

Source: `R/clustering-validation.R:80`. Primary vignette: `v30-cluster-validation`.


**Description**

Validate a fitted clustering.


**Usage**


```r
pca_cluster_validate(clustering, max_dist_bytes = 512 * 1024^2)
```


**Arguments**

- `clustering`: A fitted pca_cluster object.

- `max_dist_bytes`: Approximate distance workspace budget in bytes.


**Details**

Dunn uses minimum intergroup distance divided by maximum intragroup diameter. Davies-Bouldin uses mean Euclidean centroid distances. WSS, CH and Davies-Bouldin are omitted for density methods and non-Euclidean distances. Noise label zero is excluded from silhouette and Dunn. Undefined metrics are NA. BIC and ICL use the maximization convention for Gaussian mixtures. Fuzzy indices describe membership degrees, not probabilities.


**Returns**

List containing metrics, per-row silhouette, observation identifiers and grouped mask.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_cluster_validate(pca_cluster(iris[,1:4], k=3))$metrics
pca_cluster_validate(pca_cluster_hierarchical(iris[,1:4], k=3,
  linkage="average", distance="manhattan"))$metrics
if (requireNamespace("dbscan", quietly=TRUE))
  pca_cluster_validate(pca_cluster_density(iris[,1:4], eps=.4))$metrics
```


### pca_cluster_grid

Evaluate named clustering candidates

Source: `R/clustering-validation.R:123`. Primary vignette: `v30-cluster-validation`.


**Description**

Evaluate named clustering candidates.


**Usage**


```r
pca_cluster_grid(x, candidates, dims = NULL, space = c("scores", "preprocessed"), seed = NULL, max_dist_bytes = 512 * 1024^2)
```


**Arguments**

- `x`: A pca_fit or numeric matrix/data frame.

- `candidates`: Uniquely named list of argument lists for pca_cluster. Supply method and k, or density parameters; common options belong to the grid.

- `dims`: Selected PC indices.

- `space`: Scores or preprocessed variables.

- `seed`: Optional local RNG seed.

- `max_dist_bytes`: Approximate distance workspace budget per candidate.


**Details**

Each candidate is fitted once. Failures are retained. Density silhouette and Dunn are conditional on grouped rows; coverage must be considered. Rand and ARI are computed on jointly grouped rows, with common coverage and comparability flags. No universal ranking across methods or inference is claimed.


**Returns**

List with evaluation table, fitted candidates, warnings, errors, pairwise agreement and row identities.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_cluster_grid(iris[,1:4], list(a=list(method="kmeans",k=2),
  b=list(method="hclust",k=3)), seed=7)$evaluation
pca_cluster_grid(iris[,1:4], list(a=list(method="hclust",k=2),
  b=list(method="hclust",k=3,linkage="average")))$agreement
if (requireNamespace("dbscan", quietly=TRUE))
  pca_cluster_grid(iris[,1:4], list(a=list(method="dbscan",eps=.3),
    b=list(method="dbscan",eps=.6)))$evaluation
```


### pca_cluster_evaluate

Evaluate clustering across candidate values of k

Source: `R/clustering.R:61`. Primary vignette: `v30-cluster-validation`.


**Description**

Evaluate clustering across candidate values of k.


**Usage**


```r
pca_cluster_evaluate(x, method = c("kmeans", "pam", "hclust", "mclust"), k_range = 2:10, nstart = 25, B = 999, dims = NULL, ...)
```


**Arguments**

- `x`: A pca_fit or numeric matrix.

- `method`: kmeans, pam, hclust, mclust, clara or fuzzy.

- `k_range`: Candidate integers. One is allowed for mixtures only.

- `nstart`: Random starts for k-means and fuzzy c-means.

- `B`: Gap reference simulations; zero disables gap.

- `dims`: Selected PC indices.

- `...`: Named engine options and common space, seed and max_dist_bytes.


**Details**

BIC and ICL are maximized for Gaussian mixtures. Xie-Beni is minimized for fuzzy clustering. Gap is available for Euclidean k-means, PAM and hierarchy without fixed medoids. It simulates all k from one through the maximum candidate; reported gap rows follow requested k. best_k uses the in-range gap recommendation or silhouette (CH if unavailable) for hard methods, BIC for mixtures, and Xie-Beni for fuzzy. Selection uses unrounded values. Use pca_cluster_grid for density.


**Returns**

A pca_cluster_evaluate object with evaluation table, fits, recommendations, gap status and errors.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_cluster_evaluate(iris[,1:4], k_range=2:4, B=0, seed=7)
pca_cluster_evaluate(iris[,1:4], method="hclust", k_range=c(2,4), B=0,
  linkage="complete",distance="manhattan")
if (requireNamespace("mclust",quietly=TRUE))
  pca_cluster_evaluate(iris[,1:4], method="mclust", k_range=1:3,B=0)
```


### pca_cluster_compare

Compare clustering methods in a common input space

Source: `R/clustering.R:220`. Primary vignette: `v30-cluster-validation`.


**Description**

Compare clustering methods in a common input space.


**Usage**


```r
pca_cluster_compare(x, methods = c("kmeans", "pam", "hclust"), k = NULL, dims = NULL, nstart = 25, indices = c("silhouette", "ch", "wss"), ...)
```


**Arguments**

- `x`: A pca_fit or numeric matrix.

- `methods`: Distinct supported method names.

- `k`: Fixed k for non-density candidates; density methods detect k.

- `dims`: Selected PC indices.

- `nstart`: Random starts for k-means and fuzzy c-means.

- `indices`: Metric names, including dunn, davies_bouldin, bic, icl and fuzzy indices. BIC is an alias for bic.

- `...`: Common space, seed, max_dist_bytes, named options or method_options (named list of per-method argument lists).


**Details**

Pairwise agreement uses jointly grouped observations and reports common coverage. No overall ranking across geometries or noise coverages is imposed.


**Returns**

A pca_cluster_compare object with comparison, fits, errors and pairwise Rand/ARI.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_cluster_compare(iris[,1:4], methods=c("kmeans","hclust"), k=3, seed=7)
pca_cluster_compare(iris[,1:4], methods="hclust", k=2, indices=c("dunn","davies_bouldin"))
if (requireNamespace("dbscan",quietly=TRUE))
  pca_cluster_compare(iris[,1:4], methods=c("kmeans","dbscan"),
    method_options=list(dbscan=list(eps=.4,minPts=4)))
```


### pca_cluster_stability

Conditional clustering stability on fixed input geometry

Source: `R/clustering.R:293`. Primary vignette: `v31-cluster-bootstrap-consensus`.


**Description**

Conditional clustering stability on fixed input geometry.


**Usage**


```r
pca_cluster_stability(x, method = "kmeans", k = NULL, dims = NULL,
  nboot = 999, seed = NULL, ..., control = NULL)
```


**Arguments**

- `x`: A nonexperimental PCA fit or numeric matrix.

- `method`: Clustering method.

- `k`: Fixed number of groups; omit for density or height cuts.

- `dims`: Selected dimensions.

- `nboot`: Number of iid row bootstrap attempts.

- `seed`: Optional local RNG seed.

- `...`: Named engine options, plus space, min_pair_count and max_consensus_bytes.

- `control`: Optional execution settings from `pca_boot_control`; use a named argument after `...`.


**Details**

Sequential execution is the default. Use an explicit execution control for local PSOCK workers, batch sizing, and approximate task-result storage limits. See `pca_boot_control`. Resamples rows of fixed geometry, not the original PCA pipeline. The historical cophenetic_correlation field is a correlation of original Euclidean distances and supported consensus dissimilarities, not a tree cophenetic coefficient. Undefined pairs and singleton peer stability are NA. Use pca_boot_cluster for design-aware refits.


**Returns**

A pca_cluster_stability object. Experimental fits require pca_boot_cluster.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_cluster_stability(iris[,1:4],k=3,nboot=5,seed=1)
pca_cluster_stability(iris[,1:4],method="hclust",k=2,nboot=5,seed=2)
if(requireNamespace("dbscan",quietly=TRUE))
  pca_cluster_stability(iris[,1:4],method="dbscan",eps=.5,nboot=5,seed=3)
```


### pca_boot_cluster

Cluster stability after design-aware PCA refitting

Source: `R/bootstrap-cluster.R:194`. Primary vignette: `v31-cluster-bootstrap-consensus`.


**Description**

Cluster stability after design-aware PCA refitting.


**Usage**


```r
pca_boot_cluster(boot, method = "kmeans", k = NULL, dims = NULL,
  space = c("scores", "preprocessed"), seed = NULL, min_pair_count = 1L,
  max_consensus_bytes = 512 * 1024^2, ..., control = NULL)
```


**Arguments**

- `boot`: A pca_design_bootstrap from pca_boot_design.

- `method`: Clustering method accepted by pca_cluster.

- `k`: Fixed number of groups; omit for density or height cuts.

- `dims`: Selected spectral-order score indices.

- `space`: Scores or preprocessed variables (requires keep_fits=TRUE).

- `seed`: Optional local RNG seed for clustering starts.

- `min_pair_count`: Minimum jointly grouped attempts for consensus.

- `max_consensus_bytes`: Approximate workspace budget.

- `...`: Named clustering options, fixed across attempts.

- `control`: Optional execution settings from `pca_boot_control`; use a named argument after `...`.


**Details**

Sequential execution is the default. Use an explicit execution control for local PSOCK workers, batch sizing, and approximate task-result storage limits. See `pca_boot_control`. Uses raw spectral-order scores, not matched axes, and recalculated PCA geometry. Non-Euclidean metrics or axis-dependent covariance models may be sensitive to rotations. For repeated copies with conflicting labels, membership is unknown. Failed PCA or clustering draws are not retried. Presence counts refer to successful clustering attempts. Jaccard and ARI/VI are descriptive; no out-of-bag prediction or prediction strength is computed.


**Returns**

A pca_cluster_stability with conditional consensus and per-attempt ledger.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
f <- pca_fit(iris[,1:4],ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),nboot=5,seed=1)
pca_boot_cluster(b,"kmeans",k=3,seed=2)$jaccard_summary
pca_boot_cluster(b,"hclust",k=3,linkage="average")$agreement
if(requireNamespace("dbscan",quietly=TRUE))
  pca_boot_cluster(b,"dbscan",eps=.5,minPts=4)$ledger
```


### pca_cluster_consensus

Pairwise consensus from bootstrap hard partitions

Source: `R/bootstrap-cluster.R:49`. Primary vignette: `v31-cluster-bootstrap-consensus`.


**Description**

Pairwise consensus from bootstrap hard partitions.


**Usage**


```r
pca_cluster_consensus(partitions, reference = NULL, present = NULL,
  min_pair_count = 1L, max_consensus_bytes = 512 * 1024^2)
```


**Arguments**

- `partitions`: Numeric matrix of nonnegative integer labels (rows are original IDs, columns attempts). Zero is noise; NA is unavailable.

- `reference`: Optional vector of original nonnegative integer labels in row order.

- `present`: Optional logical matrix recording sampling presence, including conflicts.

- `min_pair_count`: Minimum jointly grouped attempts for a reported consensus entry.

- `max_consensus_bytes`: Approximate workspace budget, not a process memory guarantee.


**Details**

Coassociation is conditional on both observations being grouped in the same attempt. Never jointly grouped pairs remain NA. Jaccard includes noise as nonmembership on available rows; ARI and VI (natural logarithms) condition on jointly grouped rows. No label matching is needed for coassociation. The tree is returned only with complete supported off-diagonal dissimilarities. These are descriptive diagnostics, not confidence probabilities.


**Returns**

Consensus, pair denominators, coverage, agreement, group Jaccard and optional average-linkage tree.


**Examples**

4 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
p <- cbind(c(1,1,2),c(2,2,1),c(1,NA,2)); rownames(p) <- letters[1:3]
pca_cluster_consensus(p,c(1,1,2))$consensus_matrix
pca_cluster_consensus(cbind(c(1,0,2),c(1,1,NA)))$grouped_counts
pca_cluster_consensus(cbind(c(1,NA),c(NA,1)))$tree

# Explicit presence differs from available assignments; retain pair support.
p <- cbind(c(1, 1, NA), c(2, 2, 0))
present <- matrix(TRUE, nrow = 3, ncol = 2)
a <- pca_cluster_consensus(p, present = present, min_pair_count = 2)
stopifnot(a$grouped_counts[1, 2] == 2,
          a$consensus_matrix[1, 2] == 1,
          is.na(a$consensus_matrix[1, 3]))
```


### pca_cluster_boundary

Compute cluster boundaries for PCA score plots

Source: `R/clustering.R:364`. Primary vignette: `v27-hierarchical-clustering`.


**Description**

Computes visual cluster boundaries using Mahalanobis ellipses,
convex hulls, or SVM decision surfaces.

Computes visual cluster boundaries using Mahalanobis ellipses,
convex hulls, or SVM decision surfaces.


**Usage**


```r
pca_cluster_boundary(
  x,
  clustering,
  method = c("ellipse", "convex", "svm"),
  level = 0.95,
  dims = 1:2,
  npoints = 200
)
```


**Arguments**

- `x`: A `pca_fit` object or numeric matrix.

- `clustering`: Integer cluster membership vector.

- `method`: Boundary method: `"ellipse"`, `"convex"`, or
`"svm"`.

- `level`: Confidence level for Mahalanobis ellipses (default 0.95).

- `dims`: Integer vector of score/component indices (default 1:2).

- `npoints`: Number of points per ellipse curve.


**Details**

Label zero denotes noise and is rejected; explicitly subset non-noise rows before constructing boundaries.


**Returns**

A `pca_cluster_boundary` object.

A `pca_cluster_boundary` object with boundary data.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
set.seed(7)
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
bd <- pca_cluster_boundary(iris[, 1:4], cl$cluster, method = "ellipse")
nrow(bd$boundaries)

# Convex hulls rather than covariance ellipses.
set.seed(7)
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
pca_cluster_boundary(iris[, 1:4], cl$cluster, method = "convex")
# Change the descriptive ellipse coverage and number of vertices.
pca_cluster_boundary(iris[, 1:4], cl$cluster, method = "ellipse",
                     level = 0.80, npoints = 60)
```


### pca_cluster_labels

Generate observation labels for PCA score plots

Source: `R/clustering.R:471`. Primary vignette: `v27-hierarchical-clustering`.


**Description**

Creates labels for observations based on cluster assignments.

Creates labels for observations based on cluster assignments,
either from observation names, cluster means, group titles, or a custom
external list.


**Usage**


```r
pca_cluster_labels(
  x,
  clustering,
  type = c("observation", "mean", "group", "external"),
  labels = NULL,
  dims = NULL
)
```


**Arguments**

- `x`: A `pca_fit` object or numeric matrix.

- `clustering`: Integer cluster membership vector.

- `type`: Label type: `"observation"`, `"mean"`, `"group"`,
or `"external"`.

- `labels`: Character vector of custom labels (only used when
`type = "external"`).

- `dims`: Integer vector of score/component indices used.


**Returns**

A character vector of labels.

A character vector of labels with one entry per observation.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
set.seed(7)
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
pca_cluster_labels(iris[, 1:4], cl$cluster, type = "group")
pca_cluster_labels(iris[, 1:4], cl$cluster, type = "mean")

# External labels aligned to observations.
pca_cluster_labels(iris[, 1:4], cl$cluster, type = "external",
                   labels = as.character(iris$Species))
```


### pca_cluster_report

Generate a descriptive clustering report

Source: `R/clustering.R:522`. Primary vignette: `v30-cluster-validation`.


**Description**

Generate a descriptive clustering report.


**Usage**


```r
pca_cluster_report(x, clustering = NULL, method = "kmeans", k_range = 2:8, dims = NULL, k_eval_only = FALSE, ...)
```


**Arguments**

- `x`: A pca_fit or numeric matrix.

- `clustering`: Optional fitted pca_cluster or legacy complete label vector.

- `method`: Clustering method.

- `k_range`: Candidate k values.

- `dims`: Selected PC indices.

- `k_eval_only`: Legacy logical flag adding an evaluation note.

- `...`: Engine options and common B, space, seed and max_dist_bytes.


**Details**

Without a supplied fit, fixed-k methods report the selected candidate. Supplied fitted objects and density methods do not run a k search. A legacy label vector is accepted for complete default-geometry partitions only. No bootstrap stability is claimed.


**Returns**

A pca_cluster_report with evaluation and descriptive validation.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
pca_cluster_report(iris[,1:4], k_range=2:3, B=0, seed=7)
pca_cluster_report(iris[,1:4], method="hclust", k_range=2:4, B=0,
  distance="manhattan",linkage="complete")
if (requireNamespace("dbscan",quietly=TRUE))
  pca_cluster_report(iris[,1:4],method="dbscan",eps=.4,minPts=4)
```


### pca_cluster_plot_data

Prepare keyed clustering graphics without refitting

Source: `R/plot-cluster.R:52`. Primary vignette: `v33-cluster-graphics`.


**Description**

Prepare explicit, keyed coordinates and diagnostics from existing results without performing new PCA or clustering.


**Usage**


```r
pca_cluster_plot_data(object, type = c("scores", "dendrogram", "distance",
  "silhouette", "membership", "ambiguity", "outlier", "consensus", "support",
  "jaccard", "agreement", "stability", "noise", "evaluation"),
  dims = c(1L, 2L), region = c("none", "hull", "ellipse"), mass = .95,
  order = c("input", "cluster", "tree"), metric = "silhouette",
  max_cells = 250000L, max_dist_bytes = 512 * 1024^2)
```


**Arguments**

- `object`: A fitted pca_cluster, a consensus/stability result, or a candidate evaluation/grid/comparison result, depending on type.

- `type`: View to prepare. Scores, distance, silhouette, membership, ambiguity and outlier use fitted cluster objects; consensus, support, Jaccard, agreement, stability and noise use bootstrap consensus results. Dendrogram accepts either with a stored tree. Evaluation uses a candidate table.

- `dims`: Two distinct positions in the actual clustered matrix, not indices in the original full PCA.

- `region`: None, convex hull or descriptive covariance ellipse for grouped rows only.

- `mass`: Nominal Gaussian content of an ellipse, not a confidence level.

- `order`: Ordering for square heatmaps; cluster requires reference labels, tree requires a stored tree.

- `metric`: Numeric candidate metric for evaluation; ari, vi or coverage for agreement (default ari when omitted).

- `max_cells`: Maximum number of heatmap cells.

- `max_dist_bytes`: Approximate distance workspace budget.


**Details**

Noise has label zero and is excluded from centers, hulls and ellipses. The score plot is a two-column view of the fitted geometry, not necessarily its entire dimensionality. Centers are arithmetic centers of displayed grouped rows, not engine medoids or mixture parameters. Stored silhouette widths are not recalculated. Unsupported consensus entries remain NA. No assignment is made to supplementary observations. A reference-free consensus has no reference Jaccard or cluster ordering.


**Returns**

A list containing type, data, notes and view-specific coordinates, labels or audit fields.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
z <- iris[seq(1, 150, by = 5), 1:4]
cl <- pca_cluster_hierarchical(z, k = 3)
pca_cluster_plot_data(cl, region = "hull")
pca_cluster_plot_data(cl, type = "dendrogram")
p <- cbind(c(1,1,2), c(2,1,1), c(1,NA,2))
pca_cluster_plot_data(pca_cluster_consensus(p), type = "consensus")
```


### pca_plot_cluster

Scientific figures for clustering and bootstrap consensus

Source: `R/plot-cluster.R:170`. Primary vignette: `v33-cluster-graphics`.


**Description**

Build ggplot2 clustering diagnostics from stored estimates.


**Usage**


```r
pca_plot_cluster(object, type = "scores", ..., style = pca_plot_style(),
  labels = FALSE, centers = TRUE)
```


**Arguments**

- `object`: Stored result compatible with the selected view.

- `type`: View as in pca_cluster_plot_data.

- `...`: Arguments to pca_cluster_plot_data.

- `style`: Local editorial style.

- `labels`: Show row labels in scores, tree or heatmap views.

- `centers`: Show arithmetic centers of grouped rows in the score view.


**Details**

Noise is grey with a separate symbol. Regions are descriptive. Missing consensus entries are grey, not zero. Candidate metrics are shown separately, without universal rankings. No inference or refitting.


**Returns**

A ggplot object.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  cl <- pca_cluster_hierarchical(iris[seq(1,150,by=5),1:4], k=3)
  pca_plot_cluster(cl, region="ellipse")
  pca_plot_cluster(cl, "dendrogram")
  pca_plot_cluster(pca_cluster_consensus(cbind(c(1,1,2),c(1,2,2))), "support")
}
```


### pca_plot_cluster_compare

Separate panels of fitted clustering results

Source: `R/plot-cluster.R:224`. Primary vignette: `v33-cluster-graphics`.


**Description**

Compare stored clustering results in separate panels, including distinct experimental levels.


**Usage**


```r
pca_plot_cluster_compare(objects, ..., style = pca_plot_style(), draw = FALSE,
  ncol = 2L)
```


**Arguments**

- `objects`: Uniquely named list of at least two compatible clustering results.

- `...`: Common arguments to pca_plot_cluster.

- `style`: Local editorial style.

- `draw`: Draw a grid of panels on the current device.

- `ncol`: Number of columns in the drawn layout.


**Details**

No common geometry or label matching is imposed. Cluster colours do not imply cross-panel correspondence. Numerical comparison of partitions requires a common set of row identities.


**Returns**

Named list of ggplot objects; invisible when draw is TRUE.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  z <- iris[seq(1,150,by=5),1:4]
  a <- pca_cluster_hierarchical(z,k=2)
  b <- pca_cluster_hierarchical(z,k=3,linkage="average")
  pca_plot_cluster_compare(list(two=a,three=b))
  pca_plot_cluster_compare(list(two=a,three=b),type="dendrogram")
  pca_plot_cluster_compare(list(two=a,three=b),type="distance",order="tree")
}
```


## Experimental profiles and level comparison


### pca_adjusted_means

Estimate adjusted treatment profiles for PCA

Source: `R/adjusted-means.R:34`. Primary vignette: `v15-adjusted-profiles`.


**Description**

Fits separate Gaussian response models with lm or lmer (REML) and estimates marginal profiles using emmeans. Only observed treatment/time cells are returned.


**Usage**


```r
pca_adjusted_means(data, design, formula, random = character(),
  marginal_weights = c("equal", "proportional"), at = list())
```


**Arguments**

- `data`: Complete pca_data contract.

- `design`: Compatible pca_design contract.

- `formula`: Explicit one-sided fixed formula containing declared fixed factors and treatment/time columns. Plain metadata terms and interactions only.

- `random`: Declared grouping columns for random intercepts.

- `marginal_weights`: Equal or proportional factor weights in the reference grid.

- `at`: Named list of scalar numeric covariate reference values within observed ranges; other numeric covariates default to their overall means.


**Details**

Requires optional emmeans, and lme4 for random intercept models. Treatment and time are categorical; declared block must be modeled. Repeated occasions require a unit intercept; split plots require a whole-plot intercept. Multiple rows per unit/occasion, deficient fixed rank, singular or nonconverged models, model warnings and nonestimable means are rejected. Random intercepts are not a general temporal covariance model. The same explicit model structure is used for all responses. No missing rows are discarded. Adjusted means precede PCA transformations. Model-based marginal SEs are not PCA uncertainty or simultaneous inference. The reference grid can involve unobserved nuisance-factor combinations; inspect design and model assumptions.


**Returns**

A pca_adjustment list with adjusted data contract, observed cell membership, source contracts, settings, marginal estimates, standard errors, diagnostics and backend versions. No fitted model environments are stored.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
if (requireNamespace("emmeans", quietly = TRUE)) {
  m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
  d <- pca_data(iris[,1:4], metadata=m)
  pca_adjusted_means(d, pca_design(d,"trt"), ~trt)$data$data
  m$cov <- rep(1:50,3)
  d <- pca_data(d$data, metadata=m)
  pca_adjusted_means(d,pca_design(d,"trt"),~trt+cov,at=list(cov=25))$means
  m <- expand.grid(trt=LETTERS[1:3], block=1:4); m <- m[-1,]
  m$observation_id <- paste0("p",seq_len(nrow(m)))
  d <- pca_data(cbind(y=seq_len(nrow(m))^2,z=sin(seq_len(nrow(m)))),
                observation_id=m$observation_id,metadata=m)
  pca_adjusted_means(d,pca_design(d,"trt","block","RCBD"),~trt+block)$data$data
}
```


### pca_project_replicates

Project original observations into a fitted mean-profile PCA

Source: `R/level-projection.R:79`. Primary vignette: `v17-supplementary-projections`.


**Description**

Project original observations into a fitted mean-profile PCA.


**Usage**


```r
pca_project_replicates(fit, ncomp = fit$ncomp)
```


**Arguments**

- `fit`: Experimental PCA at means, weighted_means or adjusted_means level.

- `ncomp`: Number of retained components to project.


**Details**

The preprocessing and axes are frozen. Raw repetitions are not
adjusted residuals. For nonlinear transformations the average of projected
scores need not equal the projection of the original-scale mean. No inference.


**Returns**

A list with supplementary scores, active profiles, source membership,
weighted projected score centroids (unadjusted fits only), and geometry metadata.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
head(pca_project_replicates(pca_experiment(d, g, level = "means"))$observations)
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_project_replicates(pca_experiment(d, g, level = "weighted_means",
weights = w), ncomp = 1)$score_centroids
pca_project_replicates(pca_experiment(d, g, level = "means",
transform = "log1p"))$score_centroids
```


### pca_project_centroids

Project treatment centroids into an individual-observation PCA

Source: `R/level-projection.R:116`. Primary vignette: `v17-supplementary-projections`.


**Description**

Project treatment centroids into an individual-observation PCA.


**Usage**


```r
pca_project_centroids(fit, weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"), ncomp = fit$ncomp)
```


**Arguments**

- `fit`: Experimental PCA at individual level.

- `weights`: Optional within-cell weights; see pca_aggregate.

- `unit_policy`: Handling of repeated rows within unit and cell; see pca_aggregate.

- `ncomp`: Number of retained components to project.


**Details**

Means are formed on the original response scale. Score centroids
are computed separately with the same effective weights. They coincide
with projected means only for affine preprocessing (up to rounding).


**Returns**

Active observation scores, supplementary profile scores and weighted
score centroids, membership and geometry metadata.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
pca_project_centroids(pca_experiment(d, g, ncomp = 2))$profiles
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_project_centroids(pca_experiment(d, g, ncomp = 2), weights = w)$profiles
pca_project_centroids(pca_experiment(d, g, transform = "sqrt"),
ncomp = 1)$score_centroids
```


### pca_compare_levels

Compare experimental PCA levels on common source observations

Source: `R/level-projection.R:169`. Primary vignette: `v17-supplementary-projections`.


**Description**

Compare experimental PCA levels on common source observations.


**Usage**


```r
pca_compare_levels(fits, ncomp = NULL, tol = sqrt(.Machine$double.eps))
```


**Arguments**

- `fits`: Named list of at least two classical experimental PCA fits.

- `ncomp`: Common number of retained components (default: minimum retained).

- `tol`: Relative singular-value tolerance for score rank checks.


**Details**

Fits must share identical original data and design contracts.
All original observations are projected into each frozen geometry, then
scores are centered for comparison. Different preprocessing is allowed:
comparison concerns induced score subspaces on these rows, not raw loading
directions. The overlap is sign- and rotation-invariant within the selected
spaces; a near-tied truncation boundary is flagged as potentially unstable. Fit-specific
explained variance has different denominators and is not a performance ranking.
This is descriptive, not a hypothesis test or out-of-sample validation.


**Returns**

Fit summaries, pairwise principal angles in degrees, mean squared
canonical cosine (subspace overlap), and absolute score-correlation matrices.


**Examples**

3 lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.


```r
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_compare_levels(list(individual = i, means = m))$pairs
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
b <- pca_experiment(d, g, level = "weighted_means", weights = w, ncomp = 2)
pca_compare_levels(list(means = m, weighted = b), ncomp = 1)$angles
pca_compare_levels(list(raw = i, transformed = pca_experiment(d, g,
transform = "log1p", ncomp = 2)))$score_correlations
```


## Registered S3 methods

- `print.pca_fit`: pca_fit

- `summary.pca_fit`: pca_fit

- `print.summary.pca_fit`: pca_fit

- `predict.pca_fit`: pca_fit

- `fitted.pca_fit`: pca_fit

- `residuals.pca_fit`: pca_fit

- `plot.pca_fit`: pca_fit

- `print.pca_cluster`: No explicit Rd alias

- `print.pca_cluster_evaluate`: No explicit Rd alias

- `print.pca_cluster_compare`: No explicit Rd alias

- `print.pca_cluster_stability`: No explicit Rd alias

- `print.pca_cluster_report`: No explicit Rd alias

- `print.pca_data`: pca_data

- `print.pca_design`: pca_design
