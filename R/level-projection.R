# Supplementary geometry for classical experimental fits. No refitting or inference.
.pca_level_source <- function(fit) {
  if (!.pca_is_experiment(fit) || !identical(fit$method, "classical") ||
      !identical(pca_object_audit(fit)$status, "current_schema"))
    .pca_stop("Expected a valid classical pca_experiment fit.")
  level <- fit$extra$experiment$level
  if (identical(level, "individual")) {
    d <- fit$preprocessing$data_contract; g <- fit$extra$design_contract
    pca_validate_data(d); pca_validate_design(g, d)
    return(list(data = d, design = g, level = level))
  }
  if (!isTRUE(level %in% c("means", "weighted_means", "adjusted_means")))
    .pca_stop("Unsupported experimental level.")
  a <- if (level == "adjusted_means") fit$extra$adjustment else fit$extra$aggregation
  list(data = a$source_data, design = a$source_design, level = level, profiles = a)
}

.pca_level_k <- function(fit, ncomp) {
  if (!is.numeric(ncomp) || is.complex(ncomp) || length(ncomp) != 1L ||
      !is.finite(ncomp) || ncomp != floor(ncomp) || ncomp < 1 || ncomp > fit$ncomp)
    .pca_stop("ncomp must be a positive integer within the retained components.")
  as.integer(ncomp)
}

.pca_level_project <- function(fit, X, k) {
  z <- stats::predict(fit, X, ncomp = k)
  if (!identical(rownames(z), rownames(X)) || any(!is.finite(z)))
    .pca_stop("Projection lost row identity or produced nonfinite scores.")
  z
}

.pca_level_table <- function(metadata, scores, membership = NULL) {
  if (!identical(as.character(metadata$observation_id), rownames(scores)))
    .pca_stop("Score and metadata identities differ.")
  reserved <- c(colnames(scores), if (!is.null(membership)) setdiff(names(membership), "observation_id"))
  if (any(reserved %in% names(metadata))) .pca_stop("Metadata conflict with projection output names.")
  if (!is.null(membership)) {
    i <- match(metadata$observation_id, membership$observation_id)
    if (anyNA(i) || anyDuplicated(membership$observation_id)) .pca_stop("Invalid source membership.")
    metadata <- data.frame(metadata, membership[i, setdiff(names(membership), "observation_id"), drop = FALSE],
                           row.names = NULL, check.names = FALSE)
  }
  data.frame(metadata, scores, row.names = NULL, check.names = FALSE)
}

.pca_projected_centroids <- function(scores, a) {
  m <- a$membership[match(rownames(scores), a$membership$observation_id), , drop = FALSE]
  ids <- a$groups$observation_id
  out <- matrix(NA_real_, length(ids), ncol(scores), dimnames = list(ids, colnames(scores)))
  for (i in seq_along(ids)) {
    j <- which(m$.pca_group_id == ids[i])
    if (!length(j) || !isTRUE(all.equal(sum(m$effective_weight[j]), 1, tolerance = 1e-12)))
      .pca_stop("Invalid centroid membership or effective weights.")
    out[i, ] <- colSums(scores[j, , drop = FALSE] * m$effective_weight[j])
  }
  if (any(!is.finite(out))) .pca_stop("Nonfinite projected centroid.")
  out
}

#' Project original observations into a fitted mean-profile PCA
#' @param fit Experimental PCA at means, weighted_means or adjusted_means level.
#' @param ncomp Number of retained components to project.
#' @return A list with supplementary scores, active profiles, source membership,
#' weighted projected score centroids (unadjusted fits only), and geometry metadata.
#' @details The preprocessing and axes are frozen. Raw repetitions are not
#' adjusted residuals. For nonlinear transformations the average of projected
#' scores need not equal the projection of the original-scale mean. No inference.
#' @examples
#' d <- pca_data(iris[, 1:4], metadata = data.frame(
#'   observation_id = rownames(iris), trt = iris$Species))
#' g <- pca_design(d, "trt")
#' head(pca_project_replicates(pca_experiment(d, g, level = "means"))$observations)
#' w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
#' pca_project_replicates(pca_experiment(d, g, level = "weighted_means",
#'   weights = w), ncomp = 1)$score_centroids
#' pca_project_replicates(pca_experiment(d, g, level = "means",
#'   transform = "log1p"))$score_centroids
#' @export
pca_project_replicates <- function(fit, ncomp = fit$ncomp) {
  s <- .pca_level_source(fit); k <- .pca_level_k(fit, ncomp)
  if (s$level == "individual") .pca_stop("A mean-profile fit is required.")
  a <- s$profiles
  z <- .pca_level_project(fit, s$data$data, k)
  active <- fit$scores[, seq_len(k), drop = FALSE]
  obs <- .pca_level_table(s$data$metadata, z, a$membership)
  profiles <- .pca_level_table(a$groups, active)
  centroids <- if (s$level == "adjusted_means") NULL else
    .pca_level_table(a$groups, .pca_projected_centroids(z, a))
  list(observations = obs, profiles = profiles, score_centroids = centroids,
       membership = a$membership, ncomp = k, level = s$level,
       transform = fit$preprocessing$transform,
       geometry = "frozen_mean_profile_axes", observation_role = "supplementary_raw_rows",
       profile_role = "active_fitted_profiles", inference = "not_assessed")
}

#' Project treatment centroids into an individual-observation PCA
#' @param fit Experimental PCA at individual level.
#' @param weights Optional within-cell weights; see pca_aggregate.
#' @param unit_policy Handling of repeated rows within unit and cell; see pca_aggregate.
#' @param ncomp Number of retained components to project.
#' @return Active observation scores, supplementary profile scores and weighted
#' score centroids, membership and geometry metadata.
#' @details Means are formed on the original response scale. Score centroids
#' are computed separately with the same effective weights. They coincide
#' with projected means only for affine preprocessing (up to rounding).
#' @examples
#' d <- pca_data(iris[, 1:4], metadata = data.frame(
#'   observation_id = rownames(iris), trt = iris$Species))
#' g <- pca_design(d, "trt")
#' pca_project_centroids(pca_experiment(d, g, ncomp = 2))$profiles
#' w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
#' pca_project_centroids(pca_experiment(d, g, ncomp = 2), weights = w)$profiles
#' pca_project_centroids(pca_experiment(d, g, transform = "sqrt"),
#'   ncomp = 1)$score_centroids
#' @export
pca_project_centroids <- function(fit, weights = NULL,
                                  unit_policy = c("error", "equal_units", "equal_rows"),
                                  ncomp = fit$ncomp) {
  s <- .pca_level_source(fit); k <- .pca_level_k(fit, ncomp)
  if (s$level != "individual") .pca_stop("An individual-observation fit is required.")
  a <- pca_aggregate(s$data, s$design, weights, match.arg(unit_policy))
  z <- fit$scores[, seq_len(k), drop = FALSE]
  profiles <- .pca_level_project(fit, a$data$data, k)
  list(observations = .pca_level_table(s$data$metadata, z, a$membership),
       profiles = .pca_level_table(a$groups, profiles),
       score_centroids = .pca_level_table(a$groups, .pca_projected_centroids(z, a)),
       membership = a$membership, ncomp = k, level = s$level,
       transform = fit$preprocessing$transform,
       geometry = "frozen_individual_axes", observation_role = "active_rows",
       profile_role = "supplementary_observed_profiles", inference = "not_assessed")
}

.pca_level_basis <- function(z, k, tol) {
  z <- sweep(z, 2L, colMeans(z), "-")
  if (any(!is.finite(z))) .pca_stop("Nonfinite centered scores.")
  s <- svd(z, nu = k, nv = 0L)
  if (length(s$d) < k || s$d[1L] <= 0 || s$d[k] <= tol * s$d[1L])
    .pca_stop("Numerically rank-deficient score space; choose fewer components.")
  s$u[, seq_len(k), drop = FALSE]
}

#' Compare experimental PCA levels on common source observations
#' @param fits Named list of at least two classical experimental PCA fits.
#' @param ncomp Common number of retained components (default: minimum retained).
#' @param tol Relative singular-value tolerance for score rank checks.
#' @return Fit summaries, pairwise principal angles in degrees, mean squared
#' canonical cosine (subspace overlap), and absolute score-correlation matrices.
#' @details Fits must share identical original data and design contracts.
#' All original observations are projected into each frozen geometry, then
#' scores are centered for comparison. Different preprocessing is allowed:
#' comparison concerns induced score subspaces on these rows, not raw loading
#' directions. The overlap is sign- and rotation-invariant within the selected
#' spaces; a near-tied truncation boundary is flagged as potentially unstable. Fit-specific
#' explained variance has different denominators and is not a performance ranking.
#' This is descriptive, not a hypothesis test or out-of-sample validation.
#' @examples
#' d <- pca_data(iris[, 1:4], metadata = data.frame(
#'   observation_id = rownames(iris), trt = iris$Species))
#' g <- pca_design(d, "trt")
#' i <- pca_experiment(d, g, ncomp = 2)
#' m <- pca_experiment(d, g, level = "means", ncomp = 2)
#' pca_compare_levels(list(individual = i, means = m))$pairs
#' w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
#' b <- pca_experiment(d, g, level = "weighted_means", weights = w, ncomp = 2)
#' pca_compare_levels(list(means = m, weighted = b), ncomp = 1)$angles
#' pca_compare_levels(list(raw = i, transformed = pca_experiment(d, g,
#'   transform = "log1p", ncomp = 2)))$score_correlations
#' @export
pca_compare_levels <- function(fits, ncomp = NULL, tol = sqrt(.Machine$double.eps)) {
  if (!is.list(fits) || length(fits) < 2L || is.null(names(fits)) ||
      anyNA(names(fits)) || any(!nzchar(trimws(names(fits)))) || anyDuplicated(names(fits)))
    .pca_stop("fits must be a uniquely named list of at least two experimental fits.")
  if (!is.numeric(tol) || is.complex(tol) || length(tol) != 1L || !is.finite(tol) || tol <= 0 || tol >= 1)
    .pca_stop("tol must lie strictly between zero and one.")
  source <- lapply(fits, .pca_level_source)
  ref <- source[[1L]]
  if (!all(vapply(source, function(s) identical(s$data, ref$data) &&
      identical(s$design, ref$design), logical(1))))
    .pca_stop("Fits must share identical source data and design contracts.")
  if (is.null(ncomp)) ncomp <- min(vapply(fits, function(f) as.numeric(f$ncomp), numeric(1)))
  k <- .pca_level_k(fits[[1L]], ncomp)
  scores <- bases <- vector("list", length(fits)); names(scores) <- names(bases) <- names(fits)
  for (i in seq_along(fits)) {
    f <- fits[[i]]; .pca_level_k(f, k)
    .pca_level_basis(f$scores[, seq_len(k), drop = FALSE], k, tol)
    scores[[i]] <- .pca_level_project(f, ref$data$data, k)
    bases[[i]] <- .pca_level_basis(scores[[i]], k, tol)
  }
  ij <- utils::combn(seq_along(fits), 2L)
  pairs <- angles <- correlations <- vector("list", ncol(ij))
  for (h in seq_len(ncol(ij))) {
    i <- ij[1L, h]; j <- ij[2L, h]
    cc <- pmin(1, pmax(0, svd(crossprod(bases[[i]], bases[[j]]), nu = 0L, nv = 0L)$d))
    deg <- acos(cc) * 180 / pi
    pairs[[h]] <- data.frame(pair_id = h, fit_a = names(fits)[i], fit_b = names(fits)[j],
      overlap = mean(cc^2), max_angle_deg = max(deg), stringsAsFactors = FALSE)
    angles[[h]] <- data.frame(pair_id = h, angle_index = seq_len(k), cosine = cc, angle_deg = deg)
    correlations[[h]] <- abs(stats::cor(scores[[i]], scores[[j]]))
  }
  names(correlations) <- paste0("pair_", seq_len(ncol(ij)))
  # The retained subspace is not identifiable if truncation cuts a tied eigenspace.
  gap <- vapply(fits, function(f) {
    d <- f$extra$singular_values
    if (length(d) <= k || d[k] <= 0) return(NA_real_)
    1 - (d[k + 1L] / d[k])^2
  }, numeric(1))
  summary <- data.frame(fit = names(fits), level = vapply(source, function(s) s$level, character(1)),
    fitted_rows = vapply(fits, function(f) nrow(f$scores), integer(1)),
    transform = vapply(fits, function(f) f$preprocessing$transform, character(1)),
    scaling = vapply(fits, function(f) f$preprocessing$scale_method, character(1)),
    variance_fraction_own_fit = vapply(fits, function(f) sum(f$variance_explained[seq_len(k)]), numeric(1)),
    boundary_relative_eigen_gap = gap,
    boundary_near_tie = ifelse(is.na(gap), NA, gap <= tol),
    row.names = NULL, stringsAsFactors = FALSE)
  list(summary = summary, pairs = do.call(rbind, pairs), angles = do.call(rbind, angles),
       score_correlations = correlations, projected_scores = scores,
       source_ids = rownames(ref$data$data), ncomp = k, tol = tol,
       geometry = "centered_common_observation_score_subspaces", inference = "not_assessed")
}
