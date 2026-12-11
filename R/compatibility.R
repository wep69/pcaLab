# Explicit compatibility layer; never refit or silently change stored estimates.
.pca_fit_version <- function() "0.9.6"

#' Inspect compatibility of a stored PCA fit
#' @param fit A pca_fit object (including legacy S3 fits).
#' @return A list of structural issues, backend callbacks and migration status.
#' @details Structural checks do not establish numerical validity or safe loading
#' of untrusted serialized objects. Automatic migration is limited to classical
#' and incremental fits with the known layout; other methods require review.
#' @examples
#' pca_object_audit(pca_fit(iris[, 1:4], ncomp = 2))
#' f <- pca_fit(iris[, 1:4]); f$schema_version <- NULL; f$version <- "0.1.0"
#' pca_object_audit(f)
#' pca_object_audit(pca_fit(iris[, 1:4], method = "incremental", ncomp = 2))
#' @export
pca_object_audit <- function(fit) {
  if (!inherits(fit, "pca_fit") || !is.list(fit)) .pca_stop("Expected a pca_fit object.")
  issues <- character()
  add <- function(x) issues <<- c(issues, x)
  schema <- fit$schema_version
  if (!is.null(schema) && !identical(schema, 1L)) add("Unknown fit schema.")
  version <- fit$version
  if (!is.character(version) || length(version) != 1L || is.na(version) ||
      !version %in% c("0.1.0", "0.1.0.9001", "0.1.0.9002", "0.2.0", "0.2.0.9001", "0.2.0.9002", "0.2.0.9003", "0.2.0.9004", "0.3.0", "0.3.0.9001", "0.3.0.9002", "0.3.0.9003", "0.4.0", "0.4.0.9001", "0.4.0.9002", "0.4.0.9003", "0.5.0", "0.5.0.9001", "0.5.0.9002", "0.5.0.9003", "0.5.0.9004", "0.6.0", "0.6.0.9001", "0.6.0.9002", "0.6.0.9003", "0.6.0.9004", "0.6.0.9005", "0.6.0.9006", "0.7.0", "0.7.0.9001", "0.7.0.9002", "0.8.0", "0.8.0.9001", "0.8.0.9002", "0.8.0.9003", "0.8.0.9004", "0.8.0.9005", "0.8.0.9006", "0.8.0.9007", "0.8.0.9008", "0.8.0.9009", "0.8.0.9010", "0.8.0.9012", "0.8.0.9013", "0.8.0.9014", "0.8.0.9015", "0.8.0.9016", "0.8.0.9017", "0.8.0.9018", "0.8.0.9019", "0.8.0.9020", "0.8.0.9021", "0.8.0.9022", "0.8.0.9023", "0.8.0.9024", "0.8.0.9025", "0.8.0.9026", "0.8.0.9027", .pca_fit_version())) add("Unknown creation version.")
  if (anyDuplicated(names(fit))) add("Duplicated fit fields.")
  if (!all(c("version", "method", "ncomp", "data", "processed_data", "scores", "loadings", "eigenvalues", "extra", "preprocessing") %in% names(fit))) add("Missing fit fields.")
  if (!is.character(fit$method) || length(fit$method) != 1L || is.na(fit$method)) add("Invalid method.")
  k <- fit$ncomp
  good_k <- is.numeric(k) && !is.complex(k) && length(k) == 1L && is.finite(k) && k >= 1 && k == floor(k)
  numeric_matrix <- function(x) is.matrix(x) && is.numeric(x) && !is.complex(x)
  if (!good_k) add("Invalid retained rank.")
  if (!numeric_matrix(fit$scores) || (good_k && ncol(fit$scores) != k)) add("Invalid score dimensions.")
  if (!is.numeric(fit$eigenvalues) || is.complex(fit$eigenvalues) ||
      (good_k && length(fit$eigenvalues) != k)) add("Invalid eigenvalue dimensions.")
  if (!numeric_matrix(fit$processed_data)) add("Invalid processed matrix.")
  if (!is.null(fit$loadings) && (!numeric_matrix(fit$loadings) || (good_k && ncol(fit$loadings) != k))) add("Invalid loading dimensions.")
  if (!is.list(fit$extra) || !is.list(fit$preprocessing)) add("Missing preprocessing or engine metadata.")
  callbacks <- if (is.list(fit$extra)) names(fit$extra)[vapply(fit$extra, is.function, logical(1))] else character()
  simple <- identical(fit$method, "classical") || identical(fit$method, "incremental")
  if (simple && !length(issues)) {
    prep <- fit$preprocessing
    p <- ncol(fit$processed_data)
    ids_ok <- function(x, n) is.character(x) && length(x) == n && !anyNA(x) && all(nzchar(trimws(x))) && !anyDuplicated(x)
    if (is.null(fit$loadings) || nrow(fit$loadings) != p || nrow(fit$scores) != nrow(fit$processed_data)) add("Incompatible linear geometry.")
    if (!ids_ok(prep$variable_names, p) || !identical(prep$variable_names, colnames(fit$processed_data)) ||
        !identical(prep$variable_names, rownames(fit$loadings))) add("Incompatible variable identity.")
    if (any(!is.finite(fit$eigenvalues)) || any(fit$eigenvalues < 0) ||
        any(!is.finite(fit$scores)) || any(!is.finite(fit$loadings)) || any(!is.finite(fit$processed_data))) add("Nonfinite or invalid stored estimates.")
    if (!is.character(prep$transform) || length(prep$transform) != 1L || !prep$transform %in% c("none", "log1p", "sqrt")) add("Unsupported stored transformation.")
    for (field in c("center_vector", "scale_vector")) {
      v <- prep[[field]]
      if (!is.null(v) && (!is.numeric(v) || is.complex(v) || length(v) != p || any(!is.finite(v)) ||
          (field == "scale_vector" && any(v <= 0)))) add(paste("Invalid", field))
    }
    if (identical(fit$method, "classical") && (!numeric_matrix(fit$data) || !identical(dimnames(fit$data), dimnames(fit$processed_data)) ||
        !ids_ok(rownames(fit$data), nrow(fit$processed_data)) || any(!is.finite(fit$data)))) add("Incompatible observation identity.")
  }
  contract <- if (is.list(fit$preprocessing)) fit$preprocessing$data_contract else NULL
  design <- if (is.list(fit$extra)) fit$extra$design_contract else NULL
  if (!is.null(contract)) {
    err <- tryCatch({pca_validate_data(contract); NULL}, error = conditionMessage)
    if (!is.null(err)) add(paste("Data contract:", err))
    else if (identical(fit$method, "classical") && !identical(contract$data, fit$data)) add("Data contract does not match fitted matrix.")
  }
  if (!is.null(design)) {
    err <- tryCatch({if (is.null(contract)) stop("Missing data contract."); pca_validate_design(design, contract); NULL}, error = conditionMessage)
    if (!is.null(err)) add(paste("Design contract:", err))
    else if (!identical(fit$extra$design_row_index, match(rownames(contract$data), design$metadata$observation_id))) add("Stale design row index.")
  }
  a <- if (is.list(fit$extra)) fit$extra$aggregation else NULL
  e <- if (is.list(fit$extra)) fit$extra$experiment else NULL
  if (!is.null(a) || (is.list(e) && isTRUE(e$level %in% c("means", "weighted_means")))) {
    err <- tryCatch({
      if (is.null(contract) || !is.null(design) || !is.list(e) ||
          !isTRUE(e$level %in% c("means", "weighted_means"))) stop("Inconsistent mean-fit metadata.")
      .pca_validate_aggregation(a, contract)
      if (!identical(e$level == "weighted_means", !is.null(a$weights))) stop("Inconsistent mean-fit weights.")
      NULL
    }, error = conditionMessage)
    if (!is.null(err)) add(paste("Aggregation contract:", err))
  }
  adj <- if (is.list(fit$extra)) fit$extra$adjustment else NULL
  if (!is.null(adj) || (is.list(e) && identical(e$level,"adjusted_means"))) {
    err <- tryCatch({
      if (is.null(contract) || !is.null(design) || !is.null(a) || !is.list(e) ||
          !identical(e$level,"adjusted_means")) stop("Inconsistent adjusted-fit metadata.")
      .pca_validate_adjustment(adj,contract); NULL
    }, error=conditionMessage)
    if (!is.null(err)) add(paste("Adjustment contract:",err))
  }
  status <- if (length(issues)) "invalid_or_unknown" else if (!simple || length(callbacks)) "manual_review" else if (is.null(schema)) "eligible" else "current_schema"
  list(creation_version = version, schema_version = schema, method = fit$method,
       status = status, issues = issues, callbacks = callbacks,
       runtime_verified = FALSE, legacy_inference_revalidated = FALSE)
}

#' Explicitly upgrade the schema of a compatible legacy fit
#' @param fit A classical or incremental pca_fit object.
#' @return A copy with schema metadata added. Numerical fields and creation
#' version are preserved, including historical inference (not revalidated).
#' @examples
#' f <- pca_fit(iris[, 1:4], ncomp = 2)
#' pca_upgrade_fit(f)
#' f$schema_version <- NULL; f$version <- "0.1.0"
#' g <- pca_upgrade_fit(f); identical(f$scores, g$scores)
#' h <- pca_fit(iris[, 1:4], method = "incremental", ncomp = 2)
#' pca_upgrade_fit(h)
#' @export
pca_upgrade_fit <- function(fit) {
  a <- pca_object_audit(fit)
  if (!a$status %in% c("eligible", "current_schema"))
    .pca_stop("Fit cannot be automatically upgraded: ", a$status, ". ", paste(a$issues, collapse = "; "))
  if (a$status == "current_schema") return(fit)
  fit$schema_version <- 1L
  fit$schema_migration <- list(from = a$creation_version, to = 1L,
                               by_version = .pca_fit_version(), estimates_changed = FALSE,
                               inference_revalidated = FALSE)
  fit
}

#' Attach an experimental design to a classical fit without refitting
#' @param fit A classical pca_fit object.
#' @param design A validated pca_design object.
#' @param data Optional pca_data contract, required if the original fit was
#' not constructed from one. The raw matrix must exactly match the stored fit.
#' @return A copy with keyed contracts attached; no inference is performed.
#' @examples
#' m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
#' d <- pca_data(iris[, 1:4], metadata = m)
#' f <- pca_fit(d, ncomp = 2)
#' pca_attach_design(f, pca_design(d, "trt"))
#' pca_attach_design(pca_fit(d$data, ncomp = 2), pca_design(d, "trt"), d)
#' m <- m[150:1, ]; pca_attach_design(f, pca_design(m, "trt"))
#' @export
pca_attach_design <- function(fit, design, data = NULL) {
  if (!inherits(fit, "pca_fit") || !identical(fit$method, "classical")) .pca_stop("Design attachment currently supports classical fits only.")
  if (!is.null(fit$extra$aggregation) || !is.null(fit$extra$adjustment)) .pca_stop("An aggregated fit retains its source design; refit to change it.")
  fit <- pca_upgrade_fit(fit)
  original <- fit$preprocessing$data_contract
  if (is.null(data)) data <- original
  pca_validate_data(data)
  if (!is.null(original) && !identical(original, data)) .pca_stop("Supplied contract differs from the original fit contract.")
  if (!identical(data$data, fit$data) || !identical(rownames(data$data), rownames(fit$processed_data)))
    .pca_stop("Contract matrix and observation order must exactly match the fitted raw data; refit explicitly if needed.")
  pca_validate_design(design, data)
  if (!is.null(fit$extra$design_contract) && !identical(fit$extra$design_contract, design))
    .pca_stop("A different design is already attached; create a new fit explicitly.")
  fit$preprocessing$data_contract <- data
  fit$preprocessing$retained_observation_ids <- rownames(data$data)
  fit$preprocessing$retained_metadata <- data$metadata
  fit$extra$design_contract <- design
  fit$extra$design_row_index <- match(rownames(data$data), design$metadata$observation_id)
  fit
}
