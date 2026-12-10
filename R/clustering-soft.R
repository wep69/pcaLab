# Soft clustering: retain engine membership and distinguish its interpretation.
.pca_soft_membership <- function(u, sc, k, tol = 1e-7) {
  if (is.null(dim(u)) && k == 1L) u <- matrix(u, ncol = 1L)
  if (!is.matrix(u) || !is.numeric(u) || is.complex(u) ||
      !identical(dim(u), c(nrow(sc), as.integer(k))) || any(!is.finite(u)) ||
      any(u < -tol | u > 1 + tol) || any(abs(rowSums(u) - 1) > tol))
    .pca_stop("Engine returned invalid soft membership probabilities or degrees.")
  if (!is.null(rownames(u)) && !identical(rownames(u), rownames(sc)))
    .pca_stop("Engine membership rows do not match input row identifiers.")
  # Correct roundoff only, not arbitrary malformed engine results.
  u[u < 0] <- 0; u[u > 1] <- 1
  u <- u / rowSums(u)
  dimnames(u) <- list(rownames(sc), paste0("C", seq_len(k)))
  u
}

.pca_soft_result <- function(a, engine, method, u, space, params, silhouette,
                             max_dist_bytes, seed) {
  k <- ncol(u)
  grp <- max.col(u, ties.method = "first")
  # A component can have positive soft mass but no maximum-membership rows.
  nk <- length(unique(grp))
  if (nk < k) .pca_warn("Some fitted components have no maximum-membership rows; inspect soft mass and model_k.")
  ans <- .pca_partition_result(a, engine, method, grp, "euclidean", space,
    nk, params, silhouette, max_dist_bytes, seed)
  ans$requested_k <- k; ans$model_k <- k
  ans$membership_matrix <- u
  ans$membership_kind <- if (method == "mclust") "conditional_posterior" else "fuzzy_degree"
  maximum <- apply(u, 1L, max)
  entropy <- -rowSums(u * log(pmax(u, .Machine$double.xmin)))
  margin <- if (k == 1L) rep(NA_real_, nrow(u)) else
    apply(u, 1L, function(z) { z <- sort(z, decreasing = TRUE); z[1L] - z[2L] })
  ans$membership$max_membership <- maximum
  ans$membership$ambiguity <- 1 - maximum
  ans$membership$entropy <- entropy
  ans$membership$normalized_entropy <- if (k == 1L) rep(0, nrow(u)) else entropy/log(k)
  ans$membership$margin <- margin
  ans$soft_mass <- data.frame(component = seq_len(k), mass = colSums(u),
    mean_membership = colMeans(u), hard_count = tabulate(grp, nbins = k))
  ans$mean_ambiguity <- mean(1 - maximum)
  ans$mean_entropy <- mean(entropy)
  ans$mean_normalized_entropy <- mean(ans$membership$normalized_entropy)
  ans$classification_rule <- "maximum_membership_first_tie"
  ans
}

#' Gaussian mixture clustering of active PCA rows
#' @param x A pca_fit or real numeric matrix/data frame.
#' @param k Fixed number of Gaussian mixture components, at least one.
#' @param dims Selected PC indices.
#' @param space Scores or stored preprocessed classical PCA variables.
#' @param seed Optional local RNG seed.
#' @param silhouette Compute descriptive hard-partition silhouette.
#' @param max_dist_bytes Approximate distance workspace budget.
#' @param ... Named Mclust options: modelNames, prior, control, initialization,
#'   warn, verbose. Noise initialization and cached BIC fits are not supported.
#' @return A pca_cluster with conditional posterior membership, model_k,
#'   hard cluster count k, entropy, ambiguity, BIC and engine details.
#' @details BIC selects covariance structure at fixed k. Posterior membership
#'   is conditional on the fitted model, not sampling uncertainty or a
#'   calibrated prediction guarantee. Engine warnings are not suppressed.
#'   No additional scaling is performed. WSS, CH and silhouettes refer only
#'   to the maximum-membership partition in Euclidean geometry.
#' @examples
#' if (requireNamespace("mclust", quietly = TRUE)) {
#'   pca_cluster_probabilistic(iris[, 1:4], 3, modelNames = "EEE")
#'   f <- pca_fit(iris[, 1:4], ncomp = 2)
#'   pca_cluster_probabilistic(f, 2, dims = 1:2, modelNames = "EII")
#'   pca_cluster_probabilistic(iris[, 1:4], 1, modelNames = "EEE")
#' }
#' @export
pca_cluster_probabilistic <- function(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2, ...) {
  space <- match.arg(space); a <- .pca_hierarchy_input(x, dims, space); sc <- a$sc
  k <- .pca_cluster_int(k, "k", 1, nrow(sc) - 1L)
  if (k > nrow(unique(sc))) .pca_stop("k exceeds distinct rows.")
  .pca_require("mclust", "Gaussian mixture clustering")
  opts <- .pca_cluster_options(list(...), c("modelNames", "prior", "control", "initialization", "warn", "verbose"))
  if (!is.null(opts$initialization) && !is.list(opts$initialization)) .pca_stop("initialization must be a list.")
  if (!is.null(opts$initialization$noise)) .pca_stop("Gaussian noise components are not supported by this contract.")
  if (is.null(opts$warn)) opts$warn <- TRUE
  if (is.null(opts$verbose)) opts$verbose <- FALSE
  engine <- .pca_cluster_rng(seed, function() {
    # mclust::Mclust re-evaluates the symbol 'mclustBIC' in its caller frame,
    # so that symbol must be visible even when mclust is not attached.
    env <- new.env(parent = environment())
    env$Mclust <- mclust::Mclust
    env$mclustBIC <- mclust::mclustBIC
    eval(as.call(c(list(quote(Mclust), data = sc, G = k), opts)), env)
  })
  if (is.null(engine) || length(engine$G) != 1L || engine$G != k ||
      length(engine$bic) != 1L || !is.finite(engine$bic) ||
      length(engine$loglik) != 1L || !is.finite(engine$loglik))
    .pca_stop("No finite Gaussian mixture fit at requested k; inspect covariance model and data rank.")
  u <- .pca_soft_membership(engine$z, sc, k)
  ans <- .pca_soft_result(a, engine, "mclust", u, space, opts,
    silhouette, max_dist_bytes, seed)
  ans$bic <- engine$bic; ans$loglik <- engine$loglik
  ans$model_name <- engine$modelName
  ans$posterior <- u
  ans$engine_status <- "finite_fit_returned_not_independently_certified"
  ans
}

# Independent Euclidean objective from returned centers and degrees.
.pca_fuzzy_objective <- function(sc, centers, u, m) {
  d2 <- vapply(seq_len(nrow(centers)), function(j)
    rowSums(sweep(sc, 2L, centers[j, ], "-")^2), numeric(nrow(sc)))
  sum(u^m * d2)
}

#' Fuzzy c-means clustering of active PCA rows
#' @param x A pca_fit or real numeric matrix/data frame.
#' @param k Number of fuzzy groups, at least two and less than row count.
#' @param dims Selected PC indices.
#' @param space Scores or stored preprocessed classical PCA variables.
#' @param m Fuzzifier greater than one.
#' @param nstart Number of random initializations.
#' @param iter.max Maximum iterations per initialization.
#' @param reltol Positive engine stopping tolerance.
#' @param seed Optional local RNG seed.
#' @param silhouette Compute hard-partition silhouette when defined.
#' @param max_dist_bytes Approximate distance workspace budget.
#' @return A pca_cluster with fuzzy membership, centers, objective, per-start
#'   diagnostics, partition coefficient, modified coefficient and Xie-Beni index.
#' @details Uses e1071 batch c-means with equal row weights and Euclidean
#'   distances. Only finite starts below the iteration cap are eligible;
#'   the lowest recomputed objective is retained. This is not a global optimum
#'   or independent convergence certificate. Fuzzy degrees are not probabilities.
#'   Xie-Beni is undefined for coincident centers. No extra scaling.
#' @examples
#' if (requireNamespace("e1071", quietly = TRUE)) {
#'   pca_cluster_fuzzy(iris[, 1:4], 3, seed = 7)
#'   f <- pca_fit(iris[, 1:4], ncomp = 2)
#'   pca_cluster_fuzzy(f, 2, m = 1.5, seed = 8)
#'   pca_cluster_fuzzy(iris[, 1:4], 3, m = 2.5, seed = 9)
#' }
#' @export
pca_cluster_fuzzy <- function(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), m = 2, nstart = 10L,
    iter.max = 300L, reltol = 1e-8, seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2) {
  space <- match.arg(space); a <- .pca_hierarchy_input(x, dims, space); sc <- a$sc
  k <- .pca_cluster_int(k, "k", 2, nrow(sc) - 1L)
  nstart <- .pca_cluster_int(nstart, "nstart")
  iter.max <- .pca_cluster_int(iter.max, "iter.max", 2)
  if (k > nrow(unique(sc))) .pca_stop("k exceeds distinct rows.")
  if (!is.numeric(m) || is.complex(m) || length(m) != 1L || !is.finite(m) || m <= 1)
    .pca_stop("m must be finite and greater than one.")
  if (!is.numeric(reltol) || is.complex(reltol) || length(reltol) != 1L ||
      !is.finite(reltol) || reltol <= 0 || reltol >= 1) .pca_stop("reltol must lie in (0,1).")
  .pca_require("e1071", "fuzzy c-means clustering")
  res <- .pca_cluster_rng(seed, function() {
    best <- NULL; best_obj <- Inf; best_id <- NA_integer_
    runs <- data.frame(start = seq_len(nstart), iterations = NA_integer_,
      objective = NA_real_, status = rep("not_run", nstart), message = rep("", nstart))
    for (i in seq_len(nstart)) {
      trial <- tryCatch({
        e <- e1071::cmeans(sc, centers = k, m = m, iter.max = iter.max,
          dist = "euclidean", method = "cmeans", control = list(reltol = reltol))
        u <- .pca_soft_membership(e$membership, sc, k)
        if (!is.matrix(e$centers) || !identical(dim(e$centers), c(k, ncol(sc))) ||
            any(!is.finite(e$centers))) .pca_stop("Invalid fuzzy centers.")
        obj <- .pca_fuzzy_objective(sc, e$centers, u, m)
        if (!is.finite(obj) || length(e$iter) != 1L || !is.finite(e$iter))
          .pca_stop("Invalid fuzzy objective or iteration count.")
        list(engine = e, u = u, obj = obj)
      }, error = function(e) e)
      if (inherits(trial, "error")) {
        runs$status[i] <- "error"; runs$message[i] <- conditionMessage(trial); next
      }
      runs$iterations[i] <- trial$engine$iter; runs$objective[i] <- trial$obj
      if (trial$engine$iter >= iter.max - 1L) { runs$status[i] <- "iteration_cap_or_near_cap"; next }
      runs$status[i] <- "eligible"
      if (trial$obj < best_obj) { best <- trial; best_obj <- trial$obj; best_id <- i }
    }
    if (is.null(best)) .pca_stop("No eligible fuzzy start; inspect data or increase iter.max. ",
      paste(unique(runs$message[nzchar(runs$message)]), collapse = "; "))
    list(best = best, runs = runs, selected = best_id)
  })
  if (any(res$runs$status != "eligible")) .pca_warn("Some fuzzy starts were ineligible; inspect start_diagnostics.")
  best <- res$best; u <- best$u; centers <- best$engine$centers
  ans <- .pca_soft_result(a, best$engine, "fuzzy", u, space,
    list(m = m, nstart = nstart, iter.max = iter.max, reltol = reltol),
    silhouette, max_dist_bytes, seed)
  ans$centers <- centers; ans$objective <- best$obj
  ans$start_diagnostics <- res$runs; ans$selected_start <- res$selected
  pc <- mean(rowSums(u^2)); sep <- min(as.numeric(stats::dist(centers))^2)
  ans$fuzzy_indices <- c(partition_coefficient = pc,
    modified_partition_coefficient = (k * pc - 1)/(k - 1),
    partition_entropy = ans$mean_entropy,
    xie_beni = if (is.finite(sep) && sep > 0) best$obj/(nrow(sc)*sep) else NA_real_)
  ans$engine_status <- "eligible_start_not_independently_certified"
  ans
}
