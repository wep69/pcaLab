# Descriptive aggregation of treatment profiles; no model adjustment.
#' Aggregate experimental observations into treatment profiles
#' @param data A validated pca_data contract with complete responses.
#' @param design A compatible pca_design contract.
#' @param weights NULL (arithmetic means), one metadata column name, or a
#' positive finite numeric vector named by all observation IDs.
#' @param unit_policy Handling of multiple rows in the same unit and cell:
#' error (default), equal_units (average within unit first), or equal_rows
#' (explicitly retain row weighting, possibly unequal across units).
#' @return A list with an aggregate data contract, group metadata, membership
#' with effective weights, original contracts, and aggregation settings.
#' @details Cells are observed combinations of all treatment factors and the
#' declared time column. No absent cells are imputed. Weights act within cells
#' only, not between cells. With equal_units, weights act within each unit and
#' unit means have equal weight. Means are formed on the original response
#' scale before any PCA transformation. No block adjustment or inference.
#' @examples
#' d <- pca_data(iris[, 1:4], metadata = data.frame(
#'   observation_id = rownames(iris), trt = iris$Species))
#' pca_aggregate(d, pca_design(d, "trt"))$data$data
#'
#' m <- data.frame(observation_id = letters[1:6], trt = rep(LETTERS[1:3], each=2),
#'                 w = c(1, 3, 2, 1, 4, 1))
#' d <- pca_data(cbind(y=1:6, z=c(2,5,3,9,8,4)), observation_id=m$observation_id,
#'               metadata=m)
#' pca_aggregate(d, pca_design(d,"trt"), weights="w")$membership
#'
#' m$unit <- c("u1", "u1", "u2", "u3", "u4", "u5")
#' d <- pca_data(d$data, metadata=m)
#' pca_aggregate(d, pca_design(d,"trt",unit="unit"), unit_policy="equal_units")$groups
#' @export
pca_aggregate <- function(data, design, weights = NULL,
                          unit_policy = c("error", "equal_units", "equal_rows")) {
  unit_policy <- match.arg(unit_policy)
  pca_validate_data(data); pca_validate_design(design, data)
  X <- data$data
  if (anyNA(X)) .pca_stop("Aggregation requires complete responses; no observations are dropped.")
  ids <- rownames(X)
  m <- data$metadata
  units <- design$unit_id[match(ids, design$metadata$observation_id)]
  columns <- unique(c(design$treatment, design$time))
  reserved <- c("observation_id", ".pca_group_id", ".pca_unit_id", "n_observations", "n_units")
  if (any(columns %in% reserved)) .pca_stop("Grouping columns conflict with reserved output names.")
  z <- m[, columns, drop = FALSE]
  key <- do.call(paste, c(unname(lapply(z, function(x) match(x, unique(x)))), sep = ":"))
  idx <- match(key, unique(key))
  ng <- length(unique(idx))
  if (ng < 2L) .pca_stop("At least two observed treatment/time cells are required.")
  group_ids <- sprintf("Group%06d", seq_len(ng))
  groups <- z[match(seq_len(ng), idx), , drop = FALSE]
  rownames(groups) <- NULL
  groups <- data.frame(observation_id = group_ids, groups, check.names = FALSE,
                       stringsAsFactors = FALSE)
  groups$n_observations <- tabulate(idx, ng)
  groups$n_units <- tabulate(unique(data.frame(cell = idx, unit = units))$cell, ng)
  duplicated_unit <- anyDuplicated(data.frame(cell = idx, unit = units)) > 0L
  if (duplicated_unit && unit_policy == "error")
    .pca_stop("Multiple rows per unit and cell: choose unit_policy='equal_units' or 'equal_rows' explicitly.")
  w <- if (is.null(weights)) rep(1, nrow(X)) else if (is.character(weights) &&
      length(weights) == 1L && !is.na(weights) && weights %in% names(m)) m[[weights]] else {
    if (!is.numeric(weights) || is.complex(weights) || !is.null(dim(weights)) ||
        is.null(names(weights)) || anyDuplicated(names(weights)) ||
        length(weights) != length(ids) || !setequal(names(weights), ids))
      .pca_stop("weights must name a metadata column or be a numeric vector keyed by observation ID.")
    unname(weights[match(ids, names(weights))])
  }
  if (!is.numeric(w) || is.complex(w) || !is.null(dim(w)) || length(w) != nrow(X) ||
      any(!is.finite(w)) || any(w <= 0)) .pca_stop("Aggregation weights must be positive finite real numbers.")
  w <- as.numeric(w)
  normalize <- function(x) {
    a <- x / max(x); a <- a / sum(a)
    if (any(!is.finite(a) | a <= 0)) .pca_stop("Weights exceed numerical precision; respecify them.")
    a
  }
  effective <- numeric(nrow(X))
  Y <- matrix(NA_real_, ng, ncol(X), dimnames = list(group_ids, colnames(X)))
  for (g in seq_len(ng)) {
    j <- which(idx == g)
    if (unit_policy == "equal_units") {
      uu <- split(j, match(units[j], unique(units[j])))
      for (u in uu) effective[u] <- normalize(w[u]) / length(uu)
    } else effective[j] <- normalize(w[j])
    cell <- X[j, , drop = FALSE]
    Y[g, ] <- colSums(cell * effective[j])
    same <- vapply(seq_len(ncol(cell)), function(k) all(cell[, k] == cell[1L, k]), logical(1))
    Y[g, same] <- cell[1L, same]
  }
  if (any(!is.finite(Y))) .pca_stop("Nonfinite aggregated responses.")
  aggregate <- pca_data(Y, metadata = groups, variable_metadata = data$variable_metadata,
                        missing = "fail", constant = "flag")
  membership <- data.frame(observation_id = ids, .pca_group_id = group_ids[idx],
                           .pca_unit_id = units, input_weight = w,
                           effective_weight = effective, stringsAsFactors = FALSE)
  structure(list(schema_version = 1L, data = aggregate, groups = groups,
                 membership = membership, source_data = data, source_design = design,
                 weights = weights, unit_policy = unit_policy, grouping_columns = columns,
                 aggregation_scale = "original_response", adjustment = "none"),
            class = "pca_aggregation")
}

.pca_validate_aggregation <- function(a, contract) {
  if (!inherits(a, "pca_aggregation") || !identical(a$schema_version, 1L))
    .pca_stop("Invalid aggregation contract.")
  rebuilt <- pca_aggregate(a$source_data, a$source_design, a$weights, a$unit_policy)
  if (!identical(a, rebuilt) || !identical(contract, a$data))
    .pca_stop("Stale aggregation contract or mismatched aggregate data.")
  invisible(TRUE)
}
