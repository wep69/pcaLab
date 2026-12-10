# Data contracts. Keep S3 dispatch and validate again at every public boundary.
.pca_check_ids <- function(ids, n, label) {
  if (!(is.character(ids) || is.factor(ids) || is.numeric(ids)) ||
      is.complex(ids) || !is.null(dim(ids)) || length(ids) != n || anyNA(ids) ||
      (is.numeric(ids) && any(!is.finite(ids))))
    .pca_stop(label, " must contain ", n, " non-missing identifiers.")
  ids <- as.character(ids)
  if (any(!nzchar(trimws(ids))) || anyDuplicated(ids))
    .pca_stop(label, " must be non-empty and unique.")
  ids
}

.pca_key_metadata <- function(metadata, ids, key, label) {
  if (is.null(metadata)) return(data.frame(stats::setNames(list(ids), key), check.names = FALSE))
  if (!is.data.frame(metadata) || anyNA(names(metadata)) ||
      any(!nzchar(names(metadata))) || anyDuplicated(names(metadata)) || !key %in% names(metadata))
    .pca_stop(label, " must be a data frame with unique names and key '", key, "'.")
  keys <- .pca_check_ids(metadata[[key]], nrow(metadata), label)
  if (length(keys) != length(ids) || !setequal(keys, ids))
    .pca_stop(label, " keys must exactly match the data identifiers.")
  metadata <- as.data.frame(metadata[match(ids, keys), , drop = FALSE])
  metadata[[key]] <- ids
  rownames(metadata) <- NULL
  metadata
}

# Value comparison for keyed metadata: columns, order and values (including
# factor levels) must agree, but auxiliary attributes such as the 'out.attrs'
# left by expand.grid() are irrelevant and must not cause false mismatches.
.pca_same_metadata <- function(a, b) {
  if (!is.data.frame(a) || !is.data.frame(b) || !identical(names(a), names(b)) ||
      nrow(a) != nrow(b)) return(FALSE)
  same_column <- function(x, y) {
    if (is.factor(x) || is.factor(y))
      return(is.factor(x) && is.factor(y) && identical(levels(x), levels(y)) &&
               identical(unname(as.integer(x)), unname(as.integer(y))))
    if (is.numeric(x) || is.numeric(y))
      return(is.numeric(x) && is.numeric(y) &&
               identical(unname(as.numeric(x)), unname(as.numeric(y))))
    if (is.character(x) || is.character(y))
      return(is.character(x) && is.character(y) &&
               identical(unname(as.character(x)), unname(as.character(y))))
    identical(unname(as.vector(x)), unname(as.vector(y)))
  }
  all(vapply(names(a), function(nm) same_column(a[[nm]], b[[nm]]), logical(1)))
}

#' Construct a validated PCA data contract
#'
#' Stores a numeric response matrix and keyed observation/variable metadata.
#' Metadata are matched by identifier, never silently joined by row position.
#' This contract does not yet define experimental units or exchangeability.
#' @param data Numeric matrix or data frame, at least two rows and one column.
#' @param observation_id Optional unique row identifiers; defaults to row names
#'   or generated identifiers when absent.
#' @param metadata Optional data frame with key `observation_id`.
#' @param variable_metadata Optional data frame with key `variable_id` matching
#'   the response column names.
#' @param missing Policy `"keep"` or `"fail"`; no rows are removed.
#' @param constant Policy `"flag"` or `"fail"` for constant variables or
#'   variables with fewer than two observed values. Entirely missing variables
#'   are always rejected.
#' @return A versioned S3 `pca_data` object with matrix `data`, aligned
#'   `metadata`, `variable_metadata`, policies and diagnostic `audit`.
#' @examples
#' d <- pca_data(iris[, 1:4])
#' pca_validate_data(d)
#' f <- pca_fit(d, scale = TRUE, ncomp = 2)
#'
#' X <- matrix(1:12, 4, dimnames = list(letters[1:4], c("N", "P", "K")))
#' m <- data.frame(observation_id = rev(letters[1:4]), block = c(2, 2, 1, 1))
#' pca_data(X, metadata = m)$metadata
#'
#' X[1, 1] <- NA_real_
#' pca_data(X, missing = "keep")$audit
#' @export
pca_data <- function(data, observation_id = NULL, metadata = NULL,
                     variable_metadata = NULL, missing = c("keep", "fail"),
                     constant = c("flag", "fail")) {
  missing <- match.arg(missing)
  constant <- match.arg(constant)
  if (!is.matrix(data) && !is.data.frame(data))
    .pca_stop("data must be a numeric matrix or data frame.")
  X <- .pca_as_numeric_matrix(data, allow_na = missing == "keep")
  if (any(is.nan(X))) .pca_stop("NaN is not a missing-value code in pca_data; use NA explicitly.")
  if (!is.null(observation_id)) rownames(X) <- .pca_check_ids(observation_id, nrow(X), "Observation identifiers")
  rownames(X) <- .pca_check_ids(rownames(X), nrow(X), "Observation identifiers")
  colnames(X) <- .pca_check_ids(colnames(X), ncol(X), "Variable identifiers")
  observed <- colSums(!is.na(X))
  if (any(observed == 0L)) .pca_stop("Variables containing only missing values are not supported.")
  constant_flag <- vapply(seq_len(ncol(X)), function(j) {
    z <- X[!is.na(X[, j]), j]
    length(z) < 2L || all(z == z[1L])
  }, logical(1))
  if (constant == "fail" && any(constant_flag))
    .pca_stop("Constant or insufficiently observed variables: ", paste(colnames(X)[constant_flag], collapse = ", "))
  meta <- .pca_key_metadata(metadata, rownames(X), "observation_id", "Observation metadata")
  vmeta <- .pca_key_metadata(variable_metadata, colnames(X), "variable_id", "Variable metadata")
  audit <- data.frame(variable_id = colnames(X), observed = unname(observed),
                      missing = unname(nrow(X) - observed), constant = constant_flag,
                      stringsAsFactors = FALSE)
  structure(list(schema_version = 1L, data = X, metadata = meta,
                 variable_metadata = vmeta, missing = missing, constant = constant,
                 audit = audit), class = "pca_data")
}

#' Validate a PCA data contract
#' @param object A `pca_data` object.
#' @return The unchanged object, invisibly; invalid or stale contracts error.
#' @examples
#' pca_validate_data(pca_data(iris[, 1:4]))
#'
#' X <- matrix(1:8, 4)
#' pca_validate_data(pca_data(X, observation_id = letters[1:4]))
#'
#' X[1, 1] <- NA_real_
#' pca_validate_data(pca_data(X, missing = "keep"))
#'
#' # Reject a duplicated observation key rather than silently merging rows.
#' x <- matrix(1:8, nrow = 4)
#' d <- pca_data(x, observation_id = letters[1:4])
#' d$metadata$observation_id[2] <- d$metadata$observation_id[1]
#' stopifnot(inherits(try(pca_validate_data(d), silent = TRUE), "try-error"))
#' @export
pca_validate_data <- function(object) {
  if (!inherits(object, "pca_data") || !is.list(object) || !identical(object$schema_version, 1L))
    .pca_stop("Expected a pca_data object with schema version 1.")
  required <- c("schema_version", "data", "metadata", "variable_metadata", "missing", "constant", "audit")
  if (!all(required %in% names(object)) || anyDuplicated(names(object)) ||
      !is.matrix(object$data) || is.null(rownames(object$data)) || is.null(colnames(object$data)) ||
      !identical(length(object$missing), 1L) || !identical(length(object$constant), 1L) ||
      !object$missing %in% c("keep", "fail") || !object$constant %in% c("flag", "fail"))
    .pca_stop("Invalid pca_data fields or policies.")
  checked <- pca_data(object$data, metadata = object$metadata,
                      variable_metadata = object$variable_metadata,
                      missing = object$missing, constant = object$constant)
  if (!all(vapply(required, function(n) identical(checked[[n]], object[[n]]), logical(1))))
    .pca_stop("Stale or noncanonical pca_data contract; reconstruct using pca_data().")
  invisible(object)
}

#' @export
#' @rdname pca_data
#' @param x A `pca_data` object.
#' @param ... Unused.
print.pca_data <- function(x, ...) {
  pca_validate_data(x)
  cat("PCA data contract (schema ", x$schema_version, "): ", nrow(x$data),
      " observations x ", ncol(x$data), " variables\n", sep = "")
  cat("Missing cells: ", sum(x$audit$missing), "; flagged variables: ", sum(x$audit$constant), "\n", sep = "")
  invisible(x)
}
