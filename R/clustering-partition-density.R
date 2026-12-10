# Partition and density clustering use the active rows and frozen input geometry.
.pca_cluster_int <- function(x, name, lower = 1, upper = .Machine$integer.max) {
  if (!is.numeric(x) || is.complex(x) || length(x) != 1L || !is.finite(x) ||
      x != floor(x) || x < lower || x > upper)
    .pca_stop(name, " must be an integer in [", lower, ", ", upper, "].")
  as.integer(x)
}

.pca_cluster_options <- function(opts, allowed) {
  if (length(opts) && (is.null(names(opts)) || any(!nzchar(names(opts))) ||
      anyDuplicated(names(opts)) || any(!names(opts) %in% allowed)))
    .pca_stop("Unsupported or unnamed engine options. Allowed: ", paste(allowed, collapse = ", "), ".")
  opts
}

.pca_cluster_rng <- function(seed, fun) {
  if (is.null(seed)) return(fun())
  seed <- .pca_cluster_int(seed, "seed", 0)
  had <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  if (had) old <- get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  on.exit(if (had) assign(".Random.seed", old, envir = .GlobalEnv) else
    if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE))
      rm(".Random.seed", envir = .GlobalEnv), add = TRUE)
  set.seed(seed)
  fun()
}

.pca_cluster_budget <- function(n, max_dist_bytes) {
  if (!is.numeric(max_dist_bytes) || is.complex(max_dist_bytes) || length(max_dist_bytes) != 1L ||
      !is.finite(max_dist_bytes) || max_dist_bytes <= 0) .pca_stop("max_dist_bytes must be positive and finite.")
  4 * 8 * as.double(n) * (n - 1) / 2 <= max_dist_bytes
}

.pca_partition_result <- function(a, engine, method, grp, metric, space, requested_k,
    params, silhouette, max_dist_bytes, seed = NULL) {
  sc <- a$sc; n <- nrow(sc)
  if (!is.numeric(grp) || length(grp) != n || anyNA(grp) || any(!is.finite(grp)) ||
      any(grp < 0 | grp != floor(grp))) .pca_stop("Engine returned an invalid partition.")
  grp <- as.integer(grp); density <- method %in% c("dbscan", "hdbscan")
  if (!density && (any(grp == 0L) || length(unique(grp)) != requested_k))
    .pca_stop("Engine did not return the requested nonempty groups.")
  valid <- grp > 0L; nk <- length(unique(grp[valid])); nv <- sum(valid)
  if (!is.logical(silhouette) || length(silhouette) != 1L || is.na(silhouette))
    .pca_stop("silhouette must be TRUE or FALSE.")
  within_budget <- .pca_cluster_budget(nv, max_dist_bytes)
  sw <- rep(NA_real_, n)
  status <- if (!silhouette) "disabled" else if (nk < 2L || nk >= nv) "undefined" else
    if (!within_budget) "distance_budget_exceeded" else if (!requireNamespace("cluster", quietly = TRUE))
      "optional_package_missing" else "computed"
  if (status == "computed") {
    z <- sc[valid, , drop = FALSE]; d <- stats::dist(z, method = metric)
    if (any(!is.finite(d))) .pca_stop("Nonfinite distances; inspect input magnitudes.")
    sw[valid] <- .pca_cluster_silhouette(grp[valid], z, d)
  }
  membership <- data.frame(observation_id = rownames(sc), cluster = grp, is_noise = !valid)
  if (method == "hdbscan") {
    membership$membership_strength <- engine$membership_prob
    membership$outlier_score <- engine$outlier_scores
  }
  structure(list(method = method, k = nk, requested_k = requested_k, cluster = grp,
    scores = sc, fit = a$fit, silhouette_per_obs = sw, silhouette_status = status,
    silhouette_n = if (status == "computed") nv else 0L,
    n = n, dims = a$dims, distance_method = metric,
    space = if (is.null(a$fit)) "supplied_matrix" else space,
    level = a$level, observation_id = rownames(sc), metadata = a$metadata,
    membership = membership, n_noise = sum(!valid), coverage = mean(valid),
    parameters = params, seed = seed, engine = engine,
    wss = if (!density && metric == "euclidean") .pca_cluster_wss(grp, sc) else NA_real_,
    ch = if (!density && metric == "euclidean") .pca_cluster_ch(grp, sc) else NA_real_,
    inference = "descriptive_only"), class = "pca_cluster")
}

#' Partition clustering of active PCA rows
#' @param x A pca_fit or numeric matrix/data frame.
#' @param k Requested number of nonempty groups (less than the row count).
#' @param method K-means, PAM or CLARA.
#' @param dims Selected PC indices.
#' @param metric Euclidean or Manhattan (k-means requires Euclidean).
#' @param space Scores or stored preprocessed classical PCA variables.
#' @param nstart Random starts for k-means.
#' @param seed Optional local RNG seed; restores the caller's RNG state.
#' @param silhouette Compute exact silhouette when defined and within budget.
#' @param max_dist_bytes Approximate four-vector distance workspace budget.
#' @param ... Named engine options: k-means algorithm, iter.max, trace;
#'   PAM medoids, do.swap, trace.lev, variant, pamonce;
#'   CLARA samples, sampsize, trace, pamLike, correct.d.
#' @return A pca_cluster object with engine result and keyed membership.
#' @details No additional standardization. CLARA samples using R's RNG;
#'   exact silhouette is skipped if the budget is exceeded. This budget is
#'   not a bound on total memory. Engine warnings remain visible.
#' @examples
#' pca_cluster_partition(iris[, 1:4], k = 3, seed = 7)
#' if (requireNamespace("cluster", quietly = TRUE))
#'   pca_cluster_partition(iris[, 1:4], 3, "pam", metric = "manhattan")
#' if (requireNamespace("cluster", quietly = TRUE))
#'   pca_cluster_partition(iris[, 1:4], 3, "clara", seed = 7, samples = 8)
#'
#' # Cluster treatment means rather than plots; keep the two targets separate.
#' ex <- pca_example_agronomy(seed = 12)
#' md <- transform(ex$metadata, observation_id = rownames(ex$data))
#' d <- pca_data(ex$data, metadata = md)
#' g <- pca_design(d, "treatment", block = "block", design = "RCBD")
#' m <- pca_experiment(d, g, level = "means", ncomp = 2)
#' pca_cluster_partition(m, k = 2, seed = 42)
#' @export
pca_cluster_partition <- function(x, k = 3L, method = c("kmeans", "pam", "clara"),
    dims = NULL, metric = c("euclidean", "manhattan"), space = c("scores", "preprocessed"),
    nstart = 25L, seed = NULL, silhouette = TRUE, max_dist_bytes = 512 * 1024^2, ...) {
  method <- match.arg(method); metric <- match.arg(metric); space <- match.arg(space)
  a <- .pca_hierarchy_input(x, dims, space); sc <- a$sc; n <- nrow(sc)
  k <- .pca_cluster_int(k, "k", 1, n - 1L)
  if (k > nrow(unique(sc))) .pca_stop("k exceeds the number of distinct rows.")
  nstart <- .pca_cluster_int(nstart, "nstart")
  budget <- .pca_cluster_budget(n, max_dist_bytes)
  opts <- list(...)
  if (method == "kmeans") {
    if (metric != "euclidean") .pca_stop("K-means requires Euclidean geometry.")
    opts <- .pca_cluster_options(opts, c("algorithm", "iter.max", "trace"))
    if (is.null(opts$iter.max)) opts$iter.max <- 100L
    opts$iter.max <- .pca_cluster_int(opts$iter.max, "iter.max")
    args <- c(list(x = sc, centers = k, nstart = nstart), opts)
    engine <- .pca_cluster_rng(seed, function() do.call(stats::kmeans, args))
    if (!is.null(engine$ifault) && engine$ifault != 0L)
      .pca_stop("K-means returned ifault=", engine$ifault, "; change initialization or iteration settings.")
    grp <- engine$cluster
  } else if (method == "pam") {
    .pca_require("cluster", "PAM")
    if (!budget) .pca_stop("PAM distance workspace exceeds max_dist_bytes; consider CLARA.")
    opts <- .pca_cluster_options(opts, c("medoids", "do.swap", "trace.lev", "variant", "pamonce"))
    args <- c(list(x = sc, k = k, metric = metric, stand = FALSE,
      keep.diss = FALSE, keep.data = FALSE), opts)
    engine <- .pca_cluster_rng(seed, function() do.call(cluster::pam, args))
    grp <- engine$clustering
  } else {
    .pca_require("cluster", "CLARA")
    opts <- .pca_cluster_options(opts, c("samples", "sampsize", "trace", "pamLike", "correct.d"))
    if (is.null(opts$samples)) opts$samples <- 5L
    if (is.null(opts$sampsize)) opts$sampsize <- min(n, 40 + 2 * k)
    opts$samples <- .pca_cluster_int(opts$samples, "samples")
    opts$sampsize <- .pca_cluster_int(opts$sampsize, "sampsize", k + 1L, n)
    if (!.pca_cluster_budget(opts$sampsize, max_dist_bytes)) .pca_stop("CLARA sample workspace exceeds max_dist_bytes.")
    if (is.null(opts$pamLike)) opts$pamLike <- TRUE
    if (is.null(opts$correct.d)) opts$correct.d <- TRUE
    args <- c(list(x = sc, k = k, metric = metric, stand = FALSE, rngR = TRUE,
      keep.data = FALSE), opts)
    engine <- .pca_cluster_rng(seed, function() do.call(cluster::clara, args))
    grp <- engine$clustering
  }
  params <- c(list(metric = metric, nstart = if (method == "kmeans") nstart else NULL), opts)
  .pca_partition_result(a, engine, method, grp, metric, space, k, params,
    silhouette, max_dist_bytes, seed)
}

#' Density clustering of active PCA rows
#' @param x A pca_fit or numeric matrix/data frame.
#' @param method DBSCAN or HDBSCAN.
#' @param eps Positive Euclidean radius, required for DBSCAN only.
#' @param minPts Minimum points parameter (including the point itself).
#' @param dims Selected PC indices.
#' @param space Scores or stored preprocessed classical PCA variables.
#' @param borderPoints Include DBSCAN border points; FALSE requests DBSCAN*.
#' @param silhouette Compute exact silhouette for non-noise rows when feasible.
#' @param max_dist_bytes Approximate workspace budget (not a total memory bound).
#' @return A pca_cluster object. Label zero denotes noise, never a cluster.
#' @details Euclidean geometry; k is detected rather than supplied. Noise has
#'   NA silhouette. The coverage and number of evaluated rows accompany the
#'   conditional silhouette; it is not comparable without considering coverage.
#'   HDBSCAN membership strength is not a calibrated posterior probability.
#'   No extra scaling or assignment of supplementary rows is performed.
#' @examples
#' if (requireNamespace("dbscan", quietly = TRUE)) {
#'   z <- rbind(cbind(0:4/20, 0), cbind(3 + 0:4/20, 3), c(10, 10))
#'   pca_cluster_density(z, eps = 0.3, minPts = 3)
#'   pca_cluster_density(z, eps = 0.001, minPts = 3)
#'   pca_cluster_density(z, method = "hdbscan", minPts = 3)
#' }
#' @export
pca_cluster_density <- function(x, method = c("dbscan", "hdbscan"), eps = NULL,
    minPts = 5L, dims = NULL, space = c("scores", "preprocessed"),
    borderPoints = TRUE, silhouette = TRUE, max_dist_bytes = 512 * 1024^2) {
  method <- match.arg(method); space <- match.arg(space)
  a <- .pca_hierarchy_input(x, dims, space); sc <- a$sc
  minPts <- .pca_cluster_int(minPts, "minPts", 2, nrow(sc))
  budget <- .pca_cluster_budget(nrow(sc), max_dist_bytes)
  if (!is.logical(borderPoints) || length(borderPoints) != 1L || is.na(borderPoints))
    .pca_stop("borderPoints must be TRUE or FALSE.")
  if (method == "dbscan") {
    if (!is.numeric(eps) || is.complex(eps) || length(eps) != 1L || !is.finite(eps) || eps <= 0)
      .pca_stop("DBSCAN requires a positive finite eps.")
  } else {
    if (!is.null(eps) || !missing(borderPoints)) .pca_stop("eps and borderPoints apply only to DBSCAN.")
    if (!budget) .pca_stop("HDBSCAN conservative distance workspace exceeds max_dist_bytes.")
  }
  .pca_require("dbscan", method)
  engine <- if (method == "dbscan") dbscan::dbscan(sc, eps = eps, minPts = minPts, borderPoints = borderPoints) else
    dbscan::hdbscan(sc, minPts = minPts)
  params <- list(eps = eps, minPts = minPts, borderPoints = if (method == "dbscan") borderPoints else NULL)
  .pca_partition_result(a, engine, method, engine$cluster, "euclidean", space,
    NULL, params, silhouette, max_dist_bytes)
}
