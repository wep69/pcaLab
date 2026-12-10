# Hierarchical clustering: explicit metric, linkage and fitted level.
.pca_cluster_matrix <- function(x, dims = NULL, unique_ids = TRUE) {
  sc <- .pca_as_numeric_matrix(x, allow_na = FALSE)
  if (unique_ids && (anyNA(rownames(sc)) || any(!nzchar(rownames(sc))) || anyDuplicated(rownames(sc))))
    .pca_stop("Clustering requires unique nonempty row identifiers.")
  if (!is.null(dims)) {
    if (!is.numeric(dims) || is.complex(dims) || !length(dims) ||
        any(!is.finite(dims)) || any(dims != floor(dims)) ||
        any(dims < 1 | dims > ncol(sc)) || anyDuplicated(dims))
      .pca_stop("dims must contain distinct positive integer column indices within the input.")
    sc <- sc[, dims, drop = FALSE]
  }
  sc
}

.pca_hierarchy_input <- function(x, dims, space) {
  fit <- if (inherits(x, "pca_fit")) x else NULL
  if (space == "preprocessed") {
    if (is.null(fit) || !identical(fit$method, "classical") || is.null(fit$processed_data))
      .pca_stop("space='preprocessed' requires a classical PCA fit with stored processed data.")
    sc <- fit$processed_data
    if (!is.null(dims)) .pca_stop("dims selects PCs only; omit it for preprocessed variables.")
    if (!identical(rownames(sc), rownames(fit$scores))) .pca_stop("Processed data and scores have different row identities.")
  } else sc <- if (is.null(fit)) x else fit$scores
  sc <- .pca_cluster_matrix(sc, dims)
  meta <- NULL
  level <- if (is.null(fit)) "supplied_matrix" else "fitted_rows"
  if (!is.null(fit) && .pca_is_experiment(fit)) {
    meta <- pca_experiment_scores(fit)
    if (!identical(as.character(meta$observation_id), rownames(sc))) .pca_stop("Experimental metadata and clustering rows differ.")
    meta <- meta[, setdiff(names(meta), colnames(fit$scores)), drop = FALSE]
    level <- fit$extra$experiment$level
  }
  list(sc = sc, fit = fit, metadata = meta, level = level,
       dims = if (space == "scores") if (is.null(dims)) seq_len(ncol(sc)) else as.integer(dims) else NULL)
}

.pca_hierarchy_tree <- function(sc, linkage, distance, minkowski_p, max_dist_bytes) {
  if (linkage == "ward.D2" && distance != "euclidean")
    .pca_stop("Ward.D2 requires ordinary Euclidean distances.")
  if (!is.numeric(minkowski_p) || is.complex(minkowski_p) || length(minkowski_p) != 1L ||
      !is.finite(minkowski_p) || minkowski_p < 1) .pca_stop("minkowski_p must be finite and at least 1.")
  if (distance != "minkowski" && minkowski_p != 2) .pca_stop("minkowski_p applies only to Minkowski distances.")
  if (!is.numeric(max_dist_bytes) || is.complex(max_dist_bytes) || length(max_dist_bytes) != 1L ||
      !is.finite(max_dist_bytes) || max_dist_bytes <= 0) .pca_stop("max_dist_bytes must be positive and finite.")
  bytes <- 8 * as.double(nrow(sc)) * (nrow(sc) - 1) / 2
  if (bytes * 4 > max_dist_bytes) .pca_stop("Estimated distance workspace exceeds max_dist_bytes; reduce fitted rows or raise the explicit budget.")
  d <- stats::dist(sc, method = distance, p = minkowski_p)
  if (any(!is.finite(d))) .pca_stop("Nonfinite distances; inspect input magnitudes.")
  tree <- stats::hclust(d, method = linkage)
  if (any(!is.finite(tree$height))) .pca_stop("Nonfinite merge heights; inspect input magnitudes.")
  list(tree = tree, distance = d, distance_bytes = bytes)
}

#' Hierarchical clustering of fitted PCA rows or a numeric matrix
#' @param x A pca_fit or a real numeric matrix/data frame.
#' @param k Number of groups, from one to the number of rows. Defaults to
#'   min(3, n-1) if height is absent.
#' @param dims Distinct positive component indices for score space.
#' @param linkage Ward.D2, average (UPGMA), complete, single or mcquitty (WPGMA).
#' @param distance Euclidean, Manhattan, maximum, Canberra or Minkowski distance.
#' @param minkowski_p Minkowski exponent, at least one (default two).
#' @param height Optional nonnegative tree cut height, mutually exclusive with k.
#' @param space Scores (or the supplied numeric matrix), or the stored
#'   preprocessed variables of a classical fit.
#' @param max_dist_bytes Approximate workspace budget in bytes (four condensed
#'   distance vectors); not a guarantee of total process memory usage.
#' @return A pca_cluster object with tree, distances, cut, row IDs, metadata,
#'   silhouette widths and descriptive cophenetic correlation.
#' @details Ward.D2 requires ordinary Euclidean distances. No additional
#'   scaling is performed. Experimental means and individual rows are
#'   distinct clustering targets. Supplementary projections are not assigned
#'   cluster membership. Ties may depend on input row order. A tree cut is
#'   descriptive, not a hypothesis test. Silhouettes are NA when undefined
#'   or the optional cluster package is absent.
#' @examples
#' f <- pca_fit(iris[, 1:4], ncomp = 2)
#' pca_cluster_hierarchical(f, k = 3)
#' pca_cluster_hierarchical(iris[, 1:4], k = 3,
#'   linkage = "average", distance = "manhattan")
#' z <- matrix(c(0, 1, 5, 7), ncol = 1)
#' pca_cluster_hierarchical(z, height = 2, linkage = "single")
#'
#' # Synthetic agronomy: different active units, not equivalent partitions.
#' ex <- pca_example_agronomy(seed = 12)
#' md <- transform(ex$metadata, observation_id = rownames(ex$data))
#' d <- pca_data(ex$data, metadata = md)
#' g <- pca_design(d, "treatment", block = "block", design = "RCBD")
#' i <- pca_experiment(d, g, level = "individual", ncomp = 2)
#' m <- pca_experiment(d, g, level = "means", ncomp = 2)
#' pca_cluster_hierarchical(i, k = 3)
#' pca_cluster_hierarchical(m, k = 3)
#' @export
pca_cluster_hierarchical <- function(x, k = NULL, dims = NULL,
    linkage = c("ward.D2", "average", "complete", "single", "mcquitty"),
    distance = c("euclidean", "manhattan", "maximum", "canberra", "minkowski"),
    minkowski_p = 2, height = NULL, space = c("scores", "preprocessed"),
    max_dist_bytes = 512 * 1024^2) {
  linkage <- match.arg(linkage); distance <- match.arg(distance); space <- match.arg(space)
  a <- .pca_hierarchy_input(x, dims, space); sc <- a$sc; n <- nrow(sc)
  if (!is.null(height)) {
    if (!is.null(k)) .pca_stop("Specify k or height, not both.")
    if (!is.numeric(height) || is.complex(height) || length(height) != 1L ||
        !is.finite(height) || height < 0) .pca_stop("height must be finite and nonnegative.")
  } else {
    if (is.null(k)) k <- min(3L, n - 1L)
    if (!is.numeric(k) || is.complex(k) || length(k) != 1L || !is.finite(k) ||
        k != floor(k) || k < 1 || k > n) .pca_stop("k must be an integer between 1 and the number of rows.")
  }
  h <- .pca_hierarchy_tree(sc, linkage, distance, minkowski_p, max_dist_bytes)
  grp <- if (is.null(height)) stats::cutree(h$tree, k = as.integer(k)) else stats::cutree(h$tree, h = height)
  grp <- as.integer(grp)
  coph <- as.numeric(stats::cophenetic(h$tree)); dv <- as.numeric(h$distance)
  sdv <- if (length(dv) > 1L) stats::sd(dv) else NA_real_
  sdc <- if (length(coph) > 1L) stats::sd(coph) else NA_real_
  cc <- if (is.finite(sdv) && is.finite(sdc) && sdv > 0 && sdc > 0) stats::cor(dv, coph) else NA_real_
  structure(list(method = "hclust", k = length(unique(grp)), cluster = grp,
    scores = sc, fit = a$fit, silhouette_per_obs = .pca_cluster_silhouette(grp, sc, h$distance),
    n = n, dims = a$dims, tree = h$tree, distance = h$distance,
    linkage = linkage, distance_method = distance, minkowski_p = minkowski_p,
    cut = list(k = k, height = height), space = if (is.null(a$fit)) "supplied_matrix" else space,
    level = a$level, observation_id = rownames(sc), metadata = a$metadata,
    membership = data.frame(observation_id = rownames(sc), cluster = grp),
    cophenetic_correlation = cc, distance_bytes = h$distance_bytes,
    inference = "descriptive_only"), class = "pca_cluster")
}

# Compatibility adapter: the public evaluator now handles all fixed-k methods.
.pca_hierarchy_evaluate <- function(x, k_range, B, dims, ...) {
  pca_cluster_evaluate(x, method = "hclust", k_range = k_range, B = B, dims = dims, ...)
}
