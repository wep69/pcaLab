# Experimental PCA: individual or aggregated descriptive geometry. No factor adjustment.
#' Fit PCA of individual observations or treatment means
#'
#' Fits centered classical PCA to individual rows or observed treatment/time
#' profiles, optionally adjusted by explicit linear models. Does not test effects.
#' @param data A validated pca_data contract with complete, nonconstant variables.
#' @param design A compatible pca_design contract.
#' @param level "individual", "means", "weighted_means" or "adjusted_means".
#' @param method PCA engine; currently only "classical" is implemented here.
#' @param center Must be TRUE for this workflow.
#' @param scale Scaling method accepted by pca_preprocess; defaults to unit variance.
#' @param ncomp Optional positive integer not exceeding the structural rank limit.
#' @param transform Element-wise transformation accepted by pca_fit, after aggregation.
#' @param weights Within-cell weights for level="weighted_means"; see pca_aggregate.
#' @param unit_policy Policy for multiple rows per unit/cell; see pca_aggregate.
#' @param formula,random,marginal_weights,at Model settings for adjusted_means; see pca_adjusted_means.
#' @return A pca_fit with data and design contracts and descriptive analysis metadata.
#' @details Individual rows or aggregate profiles have equal PCA weight.
#' Means are calculated on the original response scale before transformation.
#' No missing rows are dropped. Repeated measurements are not independent
#' replicates. Existing row-wise resampling routines are disabled.
#' For mean fits, the original data, design and membership are stored in
#' fit$extra$aggregation; fitted data are aggregate profiles. Adjusted profiles
#' retain fit$extra$adjustment instead.
#' @examples
#' m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
#' d <- pca_data(iris[, 1:4], metadata = m)
#' f <- pca_experiment(d, pca_design(d, "trt"), ncomp = 2)
#' head(pca_experiment_scores(f))
#'
#' m <- expand.grid(trt = c("A", "B", "C"), block = 1:3)
#' m$observation_id <- paste0("plot", seq_len(nrow(m)))
#' X <- cbind(yield = seq_len(nrow(m)), height = c(3, 5, 4, 6, 2, 8, 7, 9, 1))
#' d <- pca_data(X, observation_id = m$observation_id, metadata = m)
#' pca_experiment(d, pca_design(m[9:1, ], "trt", "block", "RCBD"))
#'
#' m <- data.frame(observation_id = letters[1:6], trt = rep(c("A", "B"), each = 3),
#'                 plot = rep(1:2, each = 3), day = rep(1:3, 2))
#' d <- pca_data(cbind(y = 1:6, z = c(2, 4, 3, 6, 5, 8)),
#'               observation_id = m$observation_id, metadata = m)
#' f <- pca_experiment(d, pca_design(d, "trt", unit = "plot", time = "day",
#'                                  design = "repeated"))
#' f$extra$experiment$n_units
#'
#' m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
#' d <- pca_data(iris[, 1:4], metadata = m)
#' pca_experiment(d, pca_design(d, "trt"), level = "means")
#' w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
#' pca_experiment(d, pca_design(d, "trt"), level = "weighted_means", weights = w)
#' @export
pca_experiment <- function(data, design, level = "individual", method = "classical",
                           center = TRUE, scale = TRUE, ncomp = NULL,
                           transform = c("none", "log1p", "sqrt"),
                           weights = NULL, unit_policy = c("error", "equal_units", "equal_rows"),
                           formula = NULL, random = character(),
                           marginal_weights = c("equal", "proportional"), at = list()) {
  pca_validate_data(data)
  pca_validate_design(design, data)
  if (!is.character(level) || length(level) != 1L || is.na(level) ||
      !level %in% c("individual", "means", "weighted_means", "adjusted_means"))
    .pca_stop("Unsupported level; choose individual, means, weighted_means or adjusted_means.")
  unit_policy <- match.arg(unit_policy)
  if (identical(level, "weighted_means") && is.null(weights)) .pca_stop("weighted_means requires weights.")
  if (!identical(level, "weighted_means") && !is.null(weights)) .pca_stop("weights requires level='weighted_means'.")
  if (identical(level, "individual") && unit_policy != "error") .pca_stop("unit_policy applies only to mean levels.")
  if (!identical(method, "classical")) .pca_stop("Only method='classical' is implemented for experimental PCA.")
  if (!identical(center, TRUE)) .pca_stop("Experimental PCA requires center=TRUE.")
  if (anyNA(data$data)) .pca_stop("Experimental PCA requires complete data; no observations are removed automatically.")
  if (level != "adjusted_means" && (!is.null(formula) || length(random) || length(at) || !missing(marginal_weights)))
    .pca_stop("Model arguments require level='adjusted_means'.")
  if (level == "adjusted_means" && (is.null(formula) || unit_policy != "error"))
    .pca_stop("Adjusted means require a fixed formula and default unit_policy.")
  original_n <- nrow(data$data)
  aggregation <- NULL
  adjustment <- NULL
  if (level == "adjusted_means") {
    adjustment <- pca_adjusted_means(data,design,formula,random,match.arg(marginal_weights),at)
    data <- adjustment$data
  } else if (level != "individual") {
    aggregation <- pca_aggregate(data, design, weights, unit_policy)
    data <- aggregation$data
  }
  if (any(data$audit$constant)) .pca_stop("Experimental PCA requires nonconstant variables at the fitted level; review the data audit.")
  transform <- match.arg(transform)
  kmax <- .pca_rank_limit(data$data, centered = TRUE)
  if (!is.null(ncomp) && (!is.numeric(ncomp) || is.complex(ncomp) || length(ncomp) != 1L ||
      !is.finite(ncomp) || ncomp != floor(ncomp) || ncomp < 1 || ncomp > kmax))
    .pca_stop("ncomp must be a positive integer no greater than ", kmax, ".")
  fit <- pca_fit(data, method = method, center = center, scale = scale,
                 ncomp = ncomp, transform = transform)
  processed_sd <- apply(fit$processed_data, 2L, stats::sd)
  if (!is.finite(fit$extra$total_variance) || fit$extra$total_variance <= 0 ||
      any(!is.finite(processed_sd) | processed_sd <= 0))
    .pca_stop("Experimental PCA requires positive finite variance in every processed variable.")
  if (any(c(".pca_unit_id", colnames(fit$scores)) %in% names(data$metadata)))
    .pca_stop("Metadata names conflict with experimental score output; rename them explicitly.")
  if (level == "individual") fit <- pca_attach_design(fit, design, data)
  else if (level == "adjusted_means") fit$extra$adjustment <- adjustment
  else fit$extra$aggregation <- aggregation
  if (!identical(rownames(fit$scores), rownames(data$data))) .pca_stop("Unexpected loss of score row identity.")
  fit$extra$experiment <- list(schema_version = 1L, level = level,
    estimand = if (level == "individual") "total_observed_row_variation" else if (level == "adjusted_means") "between_adjusted_cell_profiles" else "between_observed_cell_profiles",
    row_weighting = if (level == "individual") "equal_rows" else "equal_profiles",
    n_observations = original_n, n_fitted_rows = nrow(data$data), n_units = design$audit$n_units,
    adjustment = if (level == "adjusted_means") "model_marginal_means" else "none", inference = "not_assessed", resampling = "not_implemented",
    design_flags = design$audit$flags)
  fit
}

#' Retrieve PCA scores linked to experimental metadata
#' @param fit A fit created by pca_experiment.
#' @return Data frame with observation_id, declared unit IDs, metadata and PC
#'   scores for individual fits; observed cell metadata and counts for mean fits.
#' @details The reserved output column .pca_unit_id is used only for individual fits.
#' Metadata columns conflicting with this or component names must be renamed
#' explicitly before fitting; no names are silently overwritten.
#' @examples
#' m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
#' d <- pca_data(iris[, 1:4], metadata = m)
#' f <- pca_experiment(d, pca_design(d, "trt"), ncomp = 2)
#' head(pca_experiment_scores(f))
#'
#' m <- expand.grid(trt = c("A", "B"), block = 1:3)
#' m$observation_id <- letters[1:6]
#' d <- pca_data(cbind(y = 1:6, z = c(1, 4, 3, 2, 6, 5)),
#'               observation_id = m$observation_id, metadata = m)
#' f <- pca_experiment(d, pca_design(m[6:1, ], "trt", "block", "RCBD"))
#' pca_experiment_scores(f)
#'
#' m$plot <- rep(1:2, each = 3); m$trt <- rep(c("A", "B"), each = 3)
#' m$day <- rep(1:3, 2)
#' d <- pca_data(d$data, metadata = m)
#' f <- pca_experiment(d, pca_design(d, "trt", unit = "plot", time = "day",
#'                                  design = "repeated"))
#' table(pca_experiment_scores(f)$.pca_unit_id)
#'
#' m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
#' d <- pca_data(iris[, 1:4], metadata = m)
#' pca_experiment_scores(pca_experiment(d, pca_design(d, "trt"), level = "means"))
#' @export
pca_experiment_scores <- function(fit) {
  if (!.pca_is_experiment(fit)) .pca_stop("Expected a pca_experiment fit.")
  if (!identical(pca_object_audit(fit)$status, "current_schema")) .pca_stop("Invalid experimental fit contract.")
  d <- fit$preprocessing$data_contract
  pca_validate_data(d)
  ids <- rownames(fit$scores)
  if (!identical(ids, rownames(d$data)) || anyDuplicated(ids)) .pca_stop("Invalid experimental score row identity.")
  if (fit$extra$experiment$level %in% c("means", "weighted_means", "adjusted_means")) {
    if (any(colnames(fit$scores) %in% names(d$metadata))) .pca_stop("Metadata conflict.")
    return(data.frame(d$metadata, fit$scores, row.names = NULL, check.names = FALSE))
  }
  if (!identical(fit$extra$experiment$level, "individual")) .pca_stop("Unsupported experimental level.")
  g <- fit$extra$design_contract
  pca_validate_design(g, d)
  ix <- match(ids, g$metadata$observation_id)
  if (anyNA(ix)) .pca_stop("Missing experimental unit metadata.")
  if (any(c(".pca_unit_id", colnames(fit$scores)) %in% names(d$metadata)))
    .pca_stop("Metadata names conflict with experimental score output; rename them explicitly.")
  data.frame(d$metadata, .pca_unit_id = g$unit_id[ix], fit$scores,
             row.names = NULL, check.names = FALSE)
}

.pca_is_experiment <- function(x) {
  inherits(x, "pca_fit") && !is.null(x$extra$experiment)
}

.pca_require_nonexperimental_resampling <- function(x, caller) {
  if (inherits(x, "pca_fit") && !is.null(x$extra$structured_effect))
    .pca_stop(caller, ": row-wise inference on structured effect matrices is not supported.")
  if (.pca_is_experiment(x) || (inherits(x, "pca_fit") && !is.null(x$extra$design_contract)))
    .pca_stop(caller, ": legacy row-wise resampling is incompatible with experimental fits; use design-aware pca_boot_plan/pca_boot_design for case bootstrap (not permutation inference).")
  invisible(TRUE)
}
