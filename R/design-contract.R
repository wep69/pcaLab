# Experimental design metadata; deliberately no inference or resampling here.
.pca_design_columns <- function(x, label, metadata, scalar = FALSE) {
  if (!is.character(x) || anyNA(x) || any(!nzchar(trimws(x))) ||
      anyDuplicated(x) || (scalar && length(x) > 1L) ||
      !all(x %in% names(metadata)) || "observation_id" %in% x)
    .pca_stop(label, " must name existing, distinct metadata columns other than observation_id.")
  unname(x)
}

.pca_design_values <- function(x, label) {
  if (!(is.factor(x) || is.character(x) || is.numeric(x) || is.logical(x)) ||
      is.complex(x) || !is.null(dim(x)) || anyNA(x) ||
      (is.numeric(x) && any(!is.finite(x))) || any(!nzchar(trimws(as.character(x)))))
    .pca_stop("Invalid or missing values in design column: ", label)
  as.character(x)
}

# Count observed combinations without materializing the Cartesian product.
.pca_design_cells <- function(metadata, columns, units) {
  if (!length(columns)) return(NULL)
  z <- metadata[, columns, drop = FALSE]
  # Group by exact integer codes; separators cannot collide with user labels.
  codes <- lapply(z, function(x) match(x, unique(x)))
  key <- do.call(paste, c(unname(codes), sep = ":"))
  keys <- unique(key)
  idx <- match(key, keys)
  tab <- z[match(keys, key), , drop = FALSE]
  rownames(tab) <- NULL
  tab$n_observations <- tabulate(idx, length(keys))
  pairs <- unique(data.frame(cell = idx, unit = units))
  tab$n_units <- tabulate(pairs$cell, length(keys))
  expected <- prod(vapply(z, function(x) length(unique(x)), integer(1)))
  list(columns = columns, counts = tab, expected_cells = expected,
       observed_cells = length(keys), missing_cells = expected - length(keys),
       balanced_units = expected == length(keys) && length(unique(tab$n_units)) == 1L)
}

.pca_design_constant <- function(metadata, columns, units, label) {
  for (nm in columns) {
    pairs <- unique(data.frame(unit = units, value = metadata[[nm]]))
    if (anyDuplicated(pairs$unit)) .pca_stop(label, ": '", nm, "' varies within its declared unit.")
  }
}

#' Register an experimental design for PCA workflows
#'
#' @description Records the observed design, independent-unit identifiers and
#' declared factor relationships. No randomization or exchangeability is inferred.
#' @param data A pca_data contract or keyed observation metadata data frame.
#' @param treatment Character vector of categorical treatment column names.
#' @param block Optional block column name.
#' @param design Design label: CRD, RCBD, factorial, split_plot, repeated or custom.
#' @param unit Optional globally unique experimental-unit ID column. If absent,
#' each observation is assumed to be a separate unit, explicitly recorded.
#' @param time Optional numeric, Date, or ordered-factor time column.
#' @param fixed,random Character vectors naming fixed and random factors.
#' @param within Character vector of treatment factors varying within units.
#' @param nested Named list mapping child columns to parent columns.
#' @param crossed List of character vectors naming declared crossed factors.
#' @param replicate Optional replicate-label column, not an independence claim.
#' @param whole_plot Optional globally unique whole-plot ID column.
#' @param whole_plot_factors Treatment factors constant within whole plots.
#' @details Observed levels only are counted. Balance does not certify independence,
#' estimability or orthogonality. The contract does not choose the error stratum or
#' alter PCA/ASCA engines. Qualify reused nested/whole-plot IDs by their parent.
#' @references Camacho J, Ezenarro J, Schorn-Garcia D, Westerhuis JA (2026).
#' Journal of Chemometrics 40, e70151. doi:10.1002/cem.70151.
#' @return A versioned S3 pca_design object with metadata, declarations and audit.
#' @examples
#' m <- data.frame(observation_id = letters[1:6],
#'   trt = rep(c("A", "B"), 3), block = rep(1:3, each = 2))
#' pca_design(m, "trt", block = "block", design = "RCBD")
#'
#' m <- data.frame(observation_id = letters[1:8],
#'   plot = rep(1:4, each = 2), trt = rep(c("A", "B"), each = 4),
#'   day = rep(c(0, 30), 4))
#' pca_design(m, "trt", unit = "plot", time = "day", design = "repeated")
#'
#' m <- expand.grid(A = c("low", "high"), B = c("dry", "wet"), rep = 1:2)
#' m$observation_id <- paste0("p", seq_len(nrow(m)))
#' pca_design(m[-1, ], c("A", "B"), design = "factorial",
#'   crossed = list(c("A", "B")))
#' @export
pca_design <- function(data, treatment, block = NULL,
                       design = c("CRD", "RCBD", "factorial", "split_plot", "repeated", "custom"),
                       unit = NULL, time = NULL, fixed = treatment, random = character(),
                       within = character(), nested = list(), crossed = list(),
                       replicate = NULL, whole_plot = NULL, whole_plot_factors = character()) {
  design <- match.arg(design)
  if (inherits(data, "pca_data")) {
    pca_validate_data(data)
    data <- data$metadata
  }
  if (!is.data.frame(data) || nrow(data) < 2L || !"observation_id" %in% names(data) ||
      anyNA(names(data)) || any(!nzchar(trimws(names(data)))) || anyDuplicated(names(data)))
    .pca_stop("data must be a pca_data object or keyed metadata with unique column names.")
  ids <- .pca_check_ids(data$observation_id, nrow(data), "Observation identifiers")
  metadata <- .pca_key_metadata(data, ids, "observation_id", "Observation metadata")
  # Reserved audit column names cannot be used as design factors.
  scalar <- function(x, label) {
    if (is.null(x)) return(character())
    .pca_design_columns(x, label, metadata, TRUE)
  }
  treatment <- .pca_design_columns(treatment, "treatment", metadata)
  if (!length(treatment)) .pca_stop("At least one treatment column is required.")
  block <- scalar(block, "block"); unit <- scalar(unit, "unit")
  time <- scalar(time, "time"); replicate <- scalar(replicate, "replicate")
  whole_plot <- scalar(whole_plot, "whole_plot")
  fixed <- .pca_design_columns(fixed, "fixed", metadata)
  random <- .pca_design_columns(random, "random", metadata)
  within <- .pca_design_columns(within, "within", metadata)
  whole_plot_factors <- .pca_design_columns(whole_plot_factors, "whole_plot_factors", metadata)
  roles <- c(treatment, block, unit, time, replicate, whole_plot)
  if (anyDuplicated(roles)) .pca_stop("Treatment, block, unit, time, replicate and whole_plot roles must be distinct.")
  if (length(intersect(fixed, random))) .pca_stop("Fixed and random factors must be disjoint.")
  if (!all(treatment %in% c(fixed, random))) .pca_stop("Declare each treatment factor as fixed or random.")
  if (!all(within %in% treatment) || !all(whole_plot_factors %in% setdiff(treatment, within)))
    .pca_stop("within and whole_plot_factors must be compatible subsets of treatment.")
  if (design == "RCBD" && !length(block)) .pca_stop("RCBD requires a block column.")
  if (design == "factorial" && length(treatment) < 2L) .pca_stop("Factorial design requires at least two treatment factors.")
  if ((design == "repeated" || length(time) || length(within) || length(whole_plot)) && !length(unit))
    .pca_stop("Repeated or hierarchical designs require explicit unit identifiers.")
  if (design == "repeated" && !length(time)) .pca_stop("Repeated design requires a time column.")
  if (design == "split_plot" && (!length(whole_plot) || !length(whole_plot_factors) ||
      !length(setdiff(treatment, whole_plot_factors))))
    .pca_stop("Split-plot design requires whole_plot and both whole-plot and subplot treatment factors.")
  if (length(whole_plot_factors) && !length(whole_plot)) .pca_stop("whole_plot_factors requires whole_plot.")
  if (!is.list(nested) || (length(nested) && (is.null(names(nested)) || anyNA(names(nested)) || anyDuplicated(names(nested)))) ||
      !is.list(crossed)) .pca_stop("nested must be a named list and crossed a list of factor sets.")
  children <- if (length(nested)) .pca_design_columns(names(nested), "nested children", metadata) else character()
  nested <- lapply(seq_along(nested), function(i) {
    p <- .pca_design_columns(nested[[i]], "nested parents", metadata)
    if (!length(p) || children[i] %in% p) .pca_stop("Invalid nesting declaration.")
    p
  })
  names(nested) <- if (length(children)) children else NULL
  # Reject cycles in the declared hierarchy.
  for (child in children) {
    seen <- character(); frontier <- nested[[child]]
    while (length(frontier)) {
      if (child %in% frontier) .pca_stop("Cyclic nesting declaration.")
      seen <- union(seen, frontier)
      frontier <- setdiff(unlist(nested[intersect(frontier, children)], use.names = FALSE), seen)
    }
  }
  crossed <- unname(lapply(crossed, function(x) {
    x <- .pca_design_columns(x, "crossed factors", metadata)
    if (length(x) < 2L) .pca_stop("Each crossed declaration needs at least two factors.")
    x
  }))
  for (child in children) if (any(vapply(crossed, function(x) child %in% x && any(nested[[child]] %in% x), logical(1))))
    .pca_stop("A directly nested child and parent cannot also be declared crossed.")
  declared <- unique(c(roles, fixed, random, children, unlist(nested, use.names = FALSE), unlist(crossed, use.names = FALSE)))
  if (any(declared %in% c("n_units", "n_observations"))) .pca_stop("Reserved design column name.")
  # Keep original metadata types (including time order), but validate all declarations.
  for (nm in setdiff(declared, time)) .pca_design_values(metadata[[nm]], nm)
  if (length(time)) {
    t <- metadata[[time]]
    if (!(is.numeric(t) || inherits(t, "Date") || is.ordered(t)) || is.complex(t) ||
        !is.null(dim(t)) || anyNA(t) || (!is.ordered(t) && any(!is.finite(as.numeric(t)))))
      .pca_stop("time must be finite numeric, Date or an ordered factor.")
  }
  units <- if (length(unit)) .pca_design_values(metadata[[unit]], unit) else ids
  .pca_design_constant(metadata, c(setdiff(treatment, within), block, whole_plot, replicate), units, "Between-unit design")
  if (length(whole_plot)) .pca_design_constant(metadata, c(whole_plot_factors, block), as.character(metadata[[whole_plot]]), "Whole-plot design")
  for (child in children) .pca_design_constant(metadata, nested[[child]], as.character(metadata[[child]]), paste("Nesting of", child))
  occasion_data <- data.frame(unit_id = units, stringsAsFactors = FALSE)
  for (i in seq_along(c(time, within))) occasion_data[[paste0("occasion_", i)]] <- metadata[[c(time, within)[i]]]
  occasions <- unique(occasion_data)
  # Use exact row tuples, not row counts, to distinguish repeated occasions and subsamples.
  repeated_units <- anyDuplicated(occasions[[1L]]) > 0L
  subsamples <- nrow(occasions) < nrow(metadata)
  visit_counts <- tabulate(match(occasions[[1L]], unique(units)), length(unique(units)))
  names(visit_counts) <- unique(units)
  cell <- .pca_design_cells(metadata, treatment, units)
  block_cell <- if (length(block)) .pca_design_cells(metadata, c(block, treatment), units) else NULL
  occasion_cell <- if (length(c(time, within))) .pca_design_cells(metadata, c(treatment, time), units) else NULL
  crossed_audit <- lapply(crossed, function(x) .pca_design_cells(metadata, x, units))
  flags <- character()
  if (!length(unit)) flags <- c(flags, "unit_assumed_from_observation_id")
  if (repeated_units) flags <- c(flags, "repeated_occasions")
  if (length(c(time, within)) && length(unique(visit_counts)) > 1L) flags <- c(flags, "unequal_occasions_per_unit")
  if (subsamples) flags <- c(flags, "multiple_rows_per_unit_occasion")
  if (!cell$balanced_units) flags <- c(flags, "treatment_cell_imbalance_or_absence")
  if (!is.null(block_cell) && !block_cell$balanced_units) flags <- c(flags, "block_treatment_imbalance_or_absence")
  if (any(vapply(crossed_audit, function(x) x$missing_cells > 0, logical(1)))) flags <- c(flags, "incomplete_crossing")
  if (!is.null(occasion_cell) && !occasion_cell$balanced_units) flags <- c(flags, "occasion_cell_imbalance_or_absence")
  if (length(whole_plot)) flags <- c(flags, "whole_plot_dependence")
  if (length(random)) flags <- c(flags, "random_factors_declared")
  whole_plot_audit <- if (length(whole_plot)) {
    wp <- as.character(metadata[[whole_plot]])
    pairs <- unique(data.frame(whole_plot_id = wp, unit_id = units, stringsAsFactors = FALSE))
    list(n_whole_plots = length(unique(wp)),
         subplot_counts = as.data.frame(table(whole_plot_id = pairs$whole_plot_id), stringsAsFactors = FALSE),
         assignment_cells = .pca_design_cells(metadata, c(block, whole_plot_factors), wp))
  } else NULL
  audit <- list(n_observations = nrow(metadata), n_units = length(unique(units)),
                unit_counts = as.data.frame(table(unit_id = units), stringsAsFactors = FALSE),
                repeated_occasions = repeated_units, occasions_per_unit = visit_counts, potential_pseudoreplication = subsamples,
                treatment_cells = cell, block_cells = block_cell, occasion_cells = occasion_cell, crossed_cells = crossed_audit,
                whole_plot = whole_plot_audit,
                classical_rcbd_layout = if (design == "RCBD") block_cell$missing_cells == 0 &&
                  all(block_cell$counts$n_units == 1L) && !repeated_units && !subsamples else NA,
                row_iid_blocked_by_structure = anyDuplicated(units) > 0L || length(block) > 0L || length(whole_plot) > 0L || length(random) > 0L || length(children) > 0L,
                row_iid_requires_review = TRUE,
                exchangeability = "not_assessed", flags = flags)
  structure(list(schema_version = 1L, metadata = metadata, design = design,
                 treatment = treatment, block = block, unit = unit, time = time,
                 fixed = fixed, random = random, within = within, nested = nested, crossed = crossed,
                 replicate = replicate, whole_plot = whole_plot, whole_plot_factors = whole_plot_factors,
                 unit_id = units, audit = audit), class = "pca_design")
}

#' Validate a design contract
#' @param object A pca_design object.
#' @param data Optional pca_data contract or keyed metadata to check against it.
#' @return The unchanged object invisibly, or an error if stale or incompatible.
#' @examples
#' m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
#' d <- pca_design(m, "trt")
#' pca_validate_design(d)
#' pca_validate_design(d, m[4:1, ])
#' x <- pca_data(matrix(1:8, 4), observation_id = letters[1:4], metadata = m)
#' pca_validate_design(d, x)
#'
#' # Negative control: a metadata table omitting one known observation.
#' m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
#' d <- pca_design(m, "trt")
#' stopifnot(inherits(try(pca_validate_design(d, m[-1, ]),
#'                       silent = TRUE), "try-error"))
#' @export
pca_validate_design <- function(object, data = NULL) {
  if (!inherits(object, "pca_design") || !is.list(object) || !identical(object$schema_version, 1L))
    .pca_stop("Expected a pca_design object with schema version 1.")
  fields <- setdiff(names(formals(pca_design)), "data")
  required <- c("schema_version", "metadata", fields, "unit_id", "audit")
  if (!all(required %in% names(object)) || anyDuplicated(names(object))) .pca_stop("Invalid design contract fields.")
  rebuilt <- do.call(pca_design, c(list(data = object$metadata), object[fields]))
  if (!identical(rebuilt, object)) .pca_stop("Stale or noncanonical pca_design contract.")
  if (!is.null(data)) {
    if (inherits(data, "pca_data")) { pca_validate_data(data); data <- data$metadata }
    data <- .pca_key_metadata(data, object$metadata$observation_id, "observation_id", "Design comparison metadata")
    if (!all(names(object$metadata) %in% names(data)) ||
        !.pca_same_metadata(data[, names(object$metadata), drop = FALSE], object$metadata))
      .pca_stop("Design metadata do not match the supplied data by observation ID.")
  }
  invisible(object)
}

#' Extract design audit
#' @param object A pca_design object.
#' @return A list of counts, flags and observed design diagnostics.
#' @examples
#' m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, 3))
#' pca_design_audit(pca_design(m, "trt"))$treatment_cells
#' m$block <- rep(1:3, each = 2)
#' pca_design_audit(pca_design(m[-1, ], "trt", "block", "RCBD"))$block_cells
#' m$plot <- rep(1:3, each = 2); m$trt <- rep(1:3, each = 2)
#' pca_design_audit(pca_design(m, "trt", unit = "plot"))$potential_pseudoreplication
#' @export
pca_design_audit <- function(object) {
  pca_validate_design(object)
  object$audit
}

#' @rdname pca_design
#' @param x A design contract.
#' @param ... Unused.
#' @export
print.pca_design <- function(x, ...) {
  pca_validate_design(x)
  cat("PCA design contract: ", x$design, "; ", x$audit$n_observations,
      " observations; ", x$audit$n_units, " declared units\n", sep = "")
  cat("Exchangeability: not assessed\n")
  if (length(x$audit$flags)) cat("Flags: ", paste(x$audit$flags, collapse = ", "), "\n", sep = "")
  invisible(x)
}
