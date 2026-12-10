# Clustering based on PCA scores -----------------------------------------------

# Internal: extract scores from fit or raw data
.pca_cluster_scores <- function(x, dims = NULL) {
  .pca_cluster_matrix(if (inherits(x, "pca_fit")) x$scores else x, dims, unique_ids = FALSE)
}

# Silhouette uses the actual dissimilarity and preserves input order.
.pca_cluster_silhouette <- function(partition, sc, d = NULL) {
  result <- rep(NA_real_, nrow(sc))
  if (!requireNamespace("cluster", quietly = TRUE)) return(result)
  valid <- !is.na(partition)
  if (length(partition) != nrow(sc)) .pca_stop("Partition length differs from rows.")
  g <- as.integer(factor(partition[valid]))
  if (length(unique(g)) < 2L || length(unique(g)) >= length(g)) return(result)
  if (is.null(d)) d <- stats::dist(sc[valid, , drop = FALSE])
  else if (!all(valid)) d <- stats::as.dist(as.matrix(d)[valid, valid, drop = FALSE])
  result[valid] <- cluster::silhouette(g, d)[, "sil_width"]
  result
}

.pca_cluster_wss <- function(partition, sc) {
  if (length(partition) != nrow(sc) || anyNA(partition)) return(NA_real_)
  sum(vapply(split(seq_len(nrow(sc)), partition), function(i) {
    z <- sc[i, , drop = FALSE]
    sum(sweep(z, 2L, colMeans(z), "-")^2)
  }, numeric(1)))
}

.pca_cluster_ch <- function(partition, sc) {
  if (length(partition) != nrow(sc) || anyNA(partition)) return(NA_real_)
  k <- length(unique(partition)); n <- nrow(sc)
  if (k < 2L || k >= n) return(NA_real_)
  w <- .pca_cluster_wss(partition, sc)
  total <- sum(sweep(sc, 2L, colMeans(sc), "-")^2)
  if (!is.finite(w) || w <= 0 || !is.finite(total)) return(NA_real_)
  ((n-k)/(k-1)) * max(0, total-w)/w
}

#' Evaluate clustering across multiple values of k
#' @param x For the print method, an object returned by `pca_cluster_evaluate()`. For the fitting function: A pca_fit or numeric matrix.
#' @param method Fixed-k clustering method (density methods use pca_cluster_grid).
#' @param k_range Candidate integers; one is supported for Gaussian mixtures only.
#' @param nstart Random starts for k-means and fuzzy c-means.
#' @param B Gap reference simulations; zero disables gap.
#' @param dims Selected PC indices.
#' @param ... Named engine options; space, seed, max_dist_bytes are common options.
#' @return A pca_cluster_evaluate object with metrics, fitted candidates and recommendations.
#' @details Gaussian BIC and ICL are maximized; fuzzy Xie-Beni is minimized.
#'   Gap applies only to Euclidean k-means, PAM and hierarchical clustering,
#'   with no fixed medoid initialization. It evaluates all k from one to max(k_range).
#'   best_k uses the in-range gap recommendation, otherwise silhouette (CH if unavailable) for hard methods;
#'   for mixtures it uses BIC and for fuzzy it uses Xie-Beni. No rounding before selection.
#' @examples
#' pca_cluster_evaluate(iris[,1:4], k_range=2:4, B=0, seed=7)
#' pca_cluster_evaluate(iris[,1:4], method="hclust", k_range=c(2,4), B=0,
#'   linkage="complete",distance="manhattan")
#' if (requireNamespace("mclust",quietly=TRUE))
#'   pca_cluster_evaluate(iris[,1:4], method="mclust", k_range=1:3,B=0)
#' @export
pca_cluster_evaluate <- function(x, method = c("kmeans", "pam", "hclust", "mclust"),
                                  k_range = 2:10, nstart = 25, B = 999,
                                  dims = NULL, ...) {
  if (missing(method)) method <- "kmeans"
  method <- match.arg(method, c("kmeans","pam","hclust","mclust","clara","fuzzy"))
  B <- .pca_cluster_int(B,"B",0); nstart <- .pca_cluster_int(nstart,"nstart")
  opts <- list(...)
  if (length(opts) && (is.null(names(opts)) || anyNA(names(opts)) || any(!nzchar(names(opts))) || anyDuplicated(names(opts)) || any(names(opts) %in% c("k","height","x","method","dims","nstart"))))
    .pca_stop("Use named engine options; k and height are not allowed for k evaluation.")
  space <- match.arg(if (is.null(opts$space)) "scores" else opts$space,c("scores","preprocessed"))
  seed <- opts$seed; budget <- if (is.null(opts$max_dist_bytes)) 512*1024^2 else opts$max_dist_bytes
  opts[c("space","seed","max_dist_bytes")] <- NULL
  a <- .pca_hierarchy_input(x,dims,space); sc <- a$sc
  if (!is.numeric(k_range) || is.complex(k_range) || any(!is.finite(k_range)) || any(k_range != floor(k_range))) .pca_stop("k_range must contain finite integers.")
  lower <- if (method == "mclust") 1L else 2L
  ks <- sort(unique(k_range[k_range >= lower & k_range < nrow(sc)]))
  if (!length(ks)) .pca_stop("No valid k in k_range.")
  .pca_cluster_rng(seed,function() {
    candidates <- setNames(lapply(ks,function(k)c(list(method=method,k=k,nstart=nstart),opts)),as.character(ks))
    grid <- pca_cluster_grid(x,candidates,dims,space,max_dist_bytes=budget)
    tab <- grid$evaluation; tab$detected_k <- tab$k; tab$k <- ks
    choose_k <- function(v, minimize=FALSE) {
      ok <- which(is.finite(v)); if (!length(ok)) return(NA_integer_)
      ks[ok[if (minimize) which.min(v[ok]) else which.max(v[ok])]]
    }
    rec <- c(silhouette=choose_k(tab$silhouette),ch=choose_k(tab$ch),dunn=choose_k(tab$dunn),
      davies_bouldin=choose_k(tab$davies_bouldin,TRUE),bic=choose_k(tab$bic),icl=choose_k(tab$icl),
      xie_beni=choose_k(tab$xie_beni,TRUE),modified_partition_coefficient=choose_k(tab$modified_partition_coefficient))
    distance <- if (method=="hclust") opts$distance else opts$metric
    if (is.null(distance)) distance <- "euclidean"
    gap_status <- if (B==0) "disabled" else if (!method %in% c("hclust","kmeans","pam")) "not_supported_for_method" else
      if (distance!="euclidean") "not_supported_for_distance" else if (!is.null(opts$medoids)) "fixed_initialization_not_supported" else
      if (!requireNamespace("cluster",quietly=TRUE)) "optional_package_missing" else if (!.pca_cluster_budget(nrow(sc),budget)) "distance_budget_exceeded" else "computed"
    gap_k <- NA_integer_; gap_table <- NULL
    if (gap_status=="computed" && !length(grid$fits)) gap_status <- "no_successful_candidates"
    if (gap_status=="computed") {
      gap_fun <- function(z,k) {
        if(k==1L) return(list(cluster=rep(1L,nrow(z))))
        if(method=="hclust") {
          link <- if(is.null(opts$linkage)) "ward.D2" else opts$linkage
          return(list(cluster=stats::cutree(stats::hclust(stats::dist(z),method=link),k=k)))
        }
        oo <- opts; oo$silhouette <- NULL
        cl <- do.call(pca_cluster,c(list(x=z,method=method,k=k,nstart=nstart,silhouette=FALSE,max_dist_bytes=budget),oo))
        list(cluster=cl$cluster)
      }
      g <- tryCatch(cluster::clusGap(sc,FUNcluster=gap_fun,K.max=max(ks),B=B,d.power=2,verbose=FALSE),error=function(e)e)
      if(inherits(g,"error")) gap_status <- paste("failed:",conditionMessage(g)) else {
        gap_table <- g$Tab; tab$gap <- g$Tab[ks,"gap"]; tab$gap_se <- g$Tab[ks,"SE.sim"]
        if(all(is.finite(g$Tab[,c("gap","SE.sim")]))) gap_k <- cluster::maxSE(g$Tab[,"gap"],g$Tab[,"SE.sim"],method="Tibs2001SEmax") else gap_status <- "nonfinite_gap"
      }
    }
    best <- if(method=="mclust") rec[["bic"]] else if(method=="fuzzy") rec[["xie_beni"]] else if (!is.na(gap_k) && gap_k %in% ks && tab$status[match(gap_k,ks)]=="ok") gap_k else if (!is.na(rec[["silhouette"]])) rec[["silhouette"]] else rec[["ch"]]
    first <- if(length(grid$fits)) grid$fits[[1L]] else NULL
    structure(list(evaluation=tab,method=method,best_k=best,k_range=ks,
      recommendations=rec,best_silhouette=rec[["silhouette"]],gap_k=gap_k,gap_status=gap_status,gap_table=gap_table,
      partitions=lapply(grid$fits,function(z)z$cluster),fits=grid$fits,errors=grid$errors,warnings=grid$warnings,
      tree=first$tree,linkage=first$linkage,distance_method=distance,space=grid$space,level=grid$level,
      observation_id=grid$observation_id,seed=seed),class="pca_cluster_evaluate")
  })
}

#' @rdname pca_cluster_evaluate
#' @export
print.pca_cluster_evaluate <- function(x, ...) {
  cat("Cluster evaluation:", x$method, "
")
  print(x$evaluation, row.names = FALSE, ...)
  cat("Suggested k:", x$best_k, "
")
  invisible(x)
}

#' Cluster observations based on PCA scores
#'
#' @description Performs clustering on PCA scores (or any numeric matrix)
#'   using a specified method and optional pre-determined k.
#'
#' @param x A \code{pca_fit} object or numeric matrix.
#' @param method Clustering method: \code{\"kmeans\"}, \code{\"pam\"},
#'   \code{\"hclust\"}, \code{\"mclust\"}, or \code{\"dbscan\"}.
#' @param k Number of clusters. If \code{NULL}, 3 is used.
#' @param dims Integer vector of score/component indices to use.
#' @param nstart Number of random starts for k-means.
#' @param ... Additional arguments passed to the method. For hclust see
#'   pca_cluster_hierarchical; for partition and density methods see
#'   pca_cluster_partition and pca_cluster_density. Density methods require k=NULL.
#' @return A \code{pca_cluster} object.
#' @examples
#' cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
#' cl
#' table(cl$cluster, iris$Species)
#' @export
# Phase A: Main clustering function ----

#' Cluster observations based on PCA scores
#'
#' @description Performs clustering on PCA scores (or any numeric matrix)
#'   using a specified method and optional pre-determined k.
#'
#' @param x For the print method, an object returned by `pca_cluster()`. For the fitting function: A \code{pca_fit} object or numeric matrix.
#' @param method Clustering method: \code{"kmeans"}, \code{"pam"},
#'   \code{"hclust"}, \code{"mclust"}, \code{"dbscan"}, \code{"clara"}, \code{"hdbscan"}, or \code{"fuzzy"}.
#' @param k Number of clusters. If \code{NULL}, a default of 3 is used.
#' @param dims Integer vector of score/component indices to use.
#' @param nstart Number of random starts for k-means.
#' @param ... Additional arguments passed to the method. For hclust see
#'   pca_cluster_hierarchical; for partition and density methods see
#'   pca_cluster_partition and pca_cluster_density. Density methods require k=NULL.
#'
#' @return A \code{pca_cluster} object containing the partition, scores used,
#'   and reference to the PCA fit.
#' @export
pca_cluster <- function(x, method = c("kmeans", "pam", "hclust", "mclust", "dbscan", "clara", "hdbscan", "fuzzy"),
                         k = NULL, dims = NULL, nstart = 25, ...) {
  method <- match.arg(method)
  if (method == "hclust") return(pca_cluster_hierarchical(x, k = k, dims = dims, ...))
  if (method %in% c("dbscan", "hdbscan")) {
    if (!is.null(k)) .pca_stop("Density clustering detects k; omit k and specify density parameters.")
    return(pca_cluster_density(x, method = method, dims = dims, ...))
  }
  if (is.null(k) || length(k) == 0L || (length(k) == 1L && is.na(k))) k <- 3L
  if (method %in% c("kmeans", "pam", "clara"))
    return(pca_cluster_partition(x, k = k, method = method, dims = dims, nstart = nstart, ...))
  if (method == "fuzzy") return(pca_cluster_fuzzy(x, k = k, dims = dims, nstart = nstart, ...))
  pca_cluster_probabilistic(x, k = k, dims = dims, ...)
}

#' @rdname pca_cluster
#' @export
print.pca_cluster <- function(x, ...) {
  cat("PCA-based clustering:", x$method, "with k =", x$k, "\n")
  cat("Observations:", x$n, "\n")
  if (!is.null(x$model_k)) cat("Fitted components:", x$model_k, "| Membership:", x$membership_kind, "\n")
  if (!is.null(x$n_noise)) cat("Noise:", x$n_noise, "| Coverage:", round(x$coverage, 4), "\n")
  sw <- x$silhouette_per_obs
  cat("Silhouette (mean):", if (all(is.na(sw))) NA_real_ else round(mean(sw, na.rm = TRUE), 4), "\n")
  if (!is.null(x$silhouette_status)) cat("Silhouette status:", x$silhouette_status, "\n")
  cat("Cluster sizes:", paste(table(x$cluster[x$cluster > 0L]), collapse = ", "), "\n")
  invisible(x)
}

#' Compare clustering methods in a common input space
#' @param x For the print method, an object returned by `pca_cluster_compare()`. For the fitting function: A pca_fit or numeric matrix.
#' @param methods Distinct supported method names.
#' @param k Fixed k for non-density candidates; density methods detect k.
#' @param dims Selected PC indices.
#' @param nstart Random starts for k-means and fuzzy c-means.
#' @param indices Metric columns to report, including dunn, davies_bouldin, bic,
#'   icl and fuzzy indices (BIC is accepted as an alias).
#' @param ... Common space, seed, max_dist_bytes, named engine options or
#'   method_options (a named list of per-method argument lists).
#' @return A pca_cluster_compare with metrics, fitted candidates, failure messages
#'   and pairwise agreement on jointly grouped observations.
#' @examples
#' pca_cluster_compare(iris[,1:4], methods=c("kmeans","hclust"), k=3, seed=7)
#' pca_cluster_compare(iris[,1:4], methods="hclust", k=2, indices=c("dunn","davies_bouldin"))
#' if (requireNamespace("dbscan",quietly=TRUE))
#'   pca_cluster_compare(iris[,1:4], methods=c("kmeans","dbscan"),
#'     method_options=list(dbscan=list(eps=.4,minPts=4)))
#' @export
pca_cluster_compare <- function(x,
                                 methods = c("kmeans", "pam", "hclust"),
                                 k = NULL, dims = NULL, nstart = 25,
                                 indices = c("silhouette", "ch", "wss"),
                                 ...) {
  if (!is.character(methods) || !length(methods) || anyNA(methods) || anyDuplicated(methods) ||
      any(!methods %in% c("kmeans","pam","clara","hclust","mclust","fuzzy","dbscan","hdbscan"))) .pca_stop("methods must contain distinct supported names.")
  if (is.null(k) || length(k)==0L || (length(k)==1L && is.na(k))) k <- 3L
  opts <- list(...)
  if (length(opts) && (is.null(names(opts)) || anyNA(names(opts)) || any(!nzchar(names(opts))) || anyDuplicated(names(opts)))) .pca_stop("Use uniquely named options.")
  if (!is.null(opts$height)) .pca_stop("Comparison requires fixed k for hierarchical candidates; use pca_cluster_grid for height cuts.")
  space <- match.arg(if(is.null(opts$space)) "scores" else opts$space,c("scores","preprocessed"))
  seed <- opts$seed; budget <- if(is.null(opts$max_dist_bytes)) 512*1024^2 else opts$max_dist_bytes
  per <- opts$method_options; opts[c("space","seed","max_dist_bytes","method_options")] <- NULL
  if (!is.null(per) && (!is.list(per) || is.null(names(per)) || anyDuplicated(names(per)) || any(!names(per)%in%methods))) .pca_stop("method_options must be a named list for selected methods.")
  hnames <- c("linkage","distance","minkowski_p")
  candidates <- setNames(lapply(methods,function(m) {
    mo <- if(m!="hclust" && "hclust" %in% methods) opts[!names(opts)%in%hnames] else opts
    extra <- per[[m]]
    if(length(extra) && (!is.list(extra) || is.null(names(extra)) || anyDuplicated(names(extra)) || any(names(extra)%in%c("method","k","nstart")))) .pca_stop("Invalid method_options entry.")
    for(nm in names(extra)) mo[nm] <- extra[nm]
    if(any(names(mo)%in%c("method","k","nstart"))) .pca_stop("Use the explicit method, k and nstart arguments.")
    c(list(method=m,nstart=nstart),if(!m%in%c("dbscan","hdbscan"))list(k=k),mo)
  }),methods)
  grid <- pca_cluster_grid(x,candidates,dims,space,seed,budget)
  indices[indices=="BIC"] <- "bic"
  valid_indices <- c("silhouette","ch","wss","dunn","davies_bouldin","bic","icl","partition_coefficient","modified_partition_coefficient","partition_entropy","xie_beni","mean_normalized_entropy","mean_ambiguity")
  if(!is.character(indices) || anyNA(indices) || any(!indices%in%valid_indices)) .pca_stop("Unknown validation index.")
  ag <- grid$agreement; ri <- ari <- list()
  if(nrow(ag)) for(i in seq_len(nrow(ag))) {key <- paste(ag$candidate_a[i],ag$candidate_b[i],sep=" vs "); ri[[key]] <- ag$rand[i]; ari[[key]] <- ag$ari[i]}
  structure(list(comparison=grid$evaluation[,unique(c("method","status","error","k","model_k","n_grouped","n_noise","coverage","distance_method",indices)),drop=FALSE],
    k=k,rand_index=ri,adjusted_rand_index=ari,agreement=ag,scores=grid$scores,
    partitions=lapply(grid$fits,function(z)z$cluster),fits=grid$fits,errors=grid$errors,warnings=grid$warnings,
    observation_id=grid$observation_id),class="pca_cluster_compare")
}

#' @rdname pca_cluster_compare
#' @export
print.pca_cluster_compare <- function(x, ...) {
  cat("Cluster comparison; requested k for fixed-k methods =", x$k, "

")
  print(x$comparison, row.names = FALSE)
  if (length(x$rand_index)) {
    cat("
Rand index between methods:
")
    for (nm in names(x$rand_index)) cat("  ", nm, ":", x$rand_index[[nm]], "
")
  }
  if (length(x$adjusted_rand_index)) {
    cat("Adjusted Rand index between methods (jointly grouped rows):\n")
    for (nm in names(x$adjusted_rand_index)) cat("  ", nm, ":", x$adjusted_rand_index[[nm]], "\n")
  }
  if (!is.null(x$agreement) && nrow(x$agreement)) print(x$agreement, row.names=FALSE)
  invisible(x)
}

#' Conditional clustering stability on fixed input geometry
#' @param x For the print method, an object returned by `pca_cluster_stability()`. For the fitting function: A nonexperimental PCA fit or numeric matrix.
#' @param method Clustering method.
#' @param k Fixed number of groups; omit for density or height cuts.
#' @param dims Selected dimensions.
#' @param nboot Number of iid row bootstrap attempts.
#' @param seed Optional local RNG seed.
#' @param ... Named engine options, plus space, min_pair_count and max_consensus_bytes.
#' @param control Optional named execution settings from pca_boot_control.
#' @return A pca_cluster_stability object. Experimental fits require pca_boot_cluster.
#' @examples
#' pca_cluster_stability(iris[,1:4],k=3,nboot=5,seed=1)
#' pca_cluster_stability(iris[,1:4],method="hclust",k=2,nboot=5,seed=2)
#' if(requireNamespace("dbscan",quietly=TRUE))
#'   pca_cluster_stability(iris[,1:4],method="dbscan",eps=.5,nboot=5,seed=3)
#' @export
pca_cluster_stability <- function(x, method = "kmeans", k = NULL,
                                   dims = NULL, nboot = 999, seed = NULL, ..., control = NULL) {
  .pca_require_nonexperimental_resampling(x, "pca_cluster_stability()")
  nboot <- .pca_boot_integer(nboot,"nboot"); opts <- list(...)
  space <- match.arg(opts$space %||% "scores",c("scores","preprocessed"))
  minimum <- opts$min_pair_count %||% 1L; budget <- opts$max_consensus_bytes %||% (512*1024^2)
  opts[c("space","min_pair_count","max_consensus_bytes")] <- NULL
  opts <- .pca_cluster_boot_options(opts)
  sc <- .pca_hierarchy_input(x,dims,space)$sc
  .pca_cluster_boot_run(sc,method,k,nboot,seed,opts,NULL,minimum,budget,"fixed_geometry_iid",control)
}

#' @rdname pca_cluster_stability
#' @export
print.pca_cluster_stability <- function(x, ...) {
  cat("Cluster stability:", x$method, "k =", x$k, "
")
  cat("Bootstrap replicates:", x$nboot, "
")
  cat("Mean membership stability:", round(x$mean_stability, 4), "
")
  cat("Original/consensus distance correlation:", round(x$cophenetic_correlation, 4), "
")
  cat("Mean silhouette:", round(x$mean_silhouette, 4), "
")
  invisible(x)
}

#' Compute cluster boundaries for PCA score plots
#'
#' @description Computes visual cluster boundaries using Mahalanobis ellipses,
#'   convex hulls, or SVM decision surfaces.
#'
#' @param x A \code{pca_fit} object or numeric matrix.
#' @param clustering Integer cluster membership vector.
#' @param method Boundary method: \code{\"ellipse\"}, \code{\"convex\"},
#'   or \code{\"svm\"}.
#' @param level Confidence level for Mahalanobis ellipses (default 0.95).
#' @param dims Integer vector of score/component indices (default 1:2).
#' @param npoints Number of points per ellipse curve.
#' @return A \code{pca_cluster_boundary} object.
#' @examples
#' set.seed(7)
#' cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
#' bd <- pca_cluster_boundary(iris[, 1:4], cl$cluster, method = "ellipse")
#' nrow(bd$boundaries)
#'
#' # Convex hulls rather than covariance ellipses.
#' set.seed(7)
#' cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
#' pca_cluster_boundary(iris[, 1:4], cl$cluster, method = "convex")
#' # Change the descriptive ellipse coverage and number of vertices.
#' pca_cluster_boundary(iris[, 1:4], cl$cluster, method = "ellipse",
#'                      level = 0.80, npoints = 60)
#' @export
# Phase D: Cluster boundaries ----

#' Compute cluster boundaries for PCA score plots
#'
#' @description Computes visual cluster boundaries using Mahalanobis ellipses,
#'   convex hulls, or SVM decision surfaces.
#'
#' @param x A \code{pca_fit} object or numeric matrix.
#' @param clustering Integer cluster membership vector.
#' @param method Boundary method: \code{"ellipse"}, \code{"convex"}, or
#'   \code{"svm"}.
#' @param level Confidence level for Mahalanobis ellipses (default 0.95).
#' @param dims Integer vector of score/component indices (default 1:2).
#' @param npoints Number of points per ellipse curve.
#'
#' @return A \code{pca_cluster_boundary} object with boundary data.
#' @export
pca_cluster_boundary <- function(x, clustering,
                                  method = c("ellipse", "convex", "svm"),
                                  level = 0.95, dims = 1:2, npoints = 200) {
  method <- match.arg(method)
  sc <- .pca_cluster_scores(x, dims)
  if (length(clustering) != nrow(sc)) .pca_stop("clustering length must match number of observations.")
  if (ncol(sc) < 2) .pca_stop("At least 2 score dimensions required for boundaries (dims=", paste(dims, collapse = ","), ").")
  if (any(as.character(clustering) == "0", na.rm = TRUE)) .pca_stop("Noise label 0 is not a cluster; subset non-noise rows before drawing boundaries.")
  clustering <- as.factor(clustering)
  lev <- levels(clustering)
  coords <- data.frame(x = sc[, 1], y = sc[, 2], cluster = as.character(clustering))

  boundaries <- list()
  for (lv in lev) {
    idx <- clustering == lv
    if (sum(idx) < 3) next
    pts <- sc[idx, 1:2, drop = FALSE]
    if (method == "ellipse") {
      cen <- colMeans(pts)
      S <- cov(pts) * (nrow(pts) - 1) / nrow(pts)
      eig <- eigen(S, symmetric = TRUE)
      A <- eig$vectors %*% diag(sqrt(pmax(eig$values, 0)), 2)
      rad <- sqrt(stats::qchisq(level, df = 2))
      th <- seq(0, 2 * pi, length.out = npoints + 1)[-1]
      circ <- cbind(cos(th), sin(th))
      boundary <- sweep(rad * circ %*% t(A), 2, cen, "+")
    } else if (method == "convex") {
      hull_idx <- chull(pts)
      boundary <- pts[hull_idx, , drop = FALSE]
      boundary <- rbind(boundary, boundary[1, , drop = FALSE])
    } else if (method == "svm") {
      if (!requireNamespace("e1071", quietly = TRUE))
        .pca_stop("SVM boundaries require package 'e1071'.")
      # Build binary SVM for each level vs rest
      for (lv2 in lev) {
        if (lv2 == lv) next
        class_1 <- sc[clustering == lv, 1:2, drop = FALSE]
        class_2 <- sc[clustering == lv2, 1:2, drop = FALSE]
        if (nrow(class_1) < 2 || nrow(class_2) < 2) next
        df <- data.frame(x = c(class_1[, 1], class_2[, 1]),
                         y = c(class_1[, 2], class_2[, 2]),
                         class = factor(c(rep(lv, nrow(class_1)), rep(lv2, nrow(class_2)))))
        fit_svm <- try(e1071::svm(class ~ ., data = df, kernel = "radial", cost = 1), silent = TRUE)
        if (inherits(fit_svm, "try-error")) next
        grid_seq <- expand.grid(x = seq(min(sc[, 1]), max(sc[, 1]), length.out = 80),
                                 y = seq(min(sc[, 2]), max(sc[, 2]), length.out = 80))
        pred <- predict(fit_svm, grid_seq)
        boundary_pts <- grid_seq[abs(as.numeric(pred) - as.numeric(lv)) < 0.5, ]
        if (nrow(boundary_pts) > 0) {
          # Order boundary points by angle
          ang <- atan2(boundary_pts$y - mean(boundary_pts$y),
                       boundary_pts$x - mean(boundary_pts$x))
          boundary_pts <- boundary_pts[order(ang), ]
          boundaries[[paste(lv, "vs", lv2)]] <- data.frame(
            x = boundary_pts$x, y = boundary_pts$y, type = "svm",
            label = paste(lv, "vs", lv2), stringsAsFactors = FALSE)
        }
      }
      next  # skip the main ellipse/hull assignment below
    }
    boundaries[[lv]] <- data.frame(x = boundary[, 1], y = boundary[, 2],
                                    type = method, label = lv, stringsAsFactors = FALSE)
  }

  structure(list(boundaries = do.call(rbind, boundaries), coordinates = coords,
                 method = method, level = level, dims = dims), class = "pca_cluster_boundary")
}

#' Generate observation labels for PCA score plots
#'
#' @description Creates labels for observations based on cluster assignments.
#'
#' @param x A \code{pca_fit} object or numeric matrix.
#' @param clustering Integer cluster membership vector.
#' @param type Label type: \code{\"observation\"}, \code{\"mean\"},
#'   \code{\"group\"}, or \code{\"external\"}.
#' @param labels Custom labels (only for \code{type = "external"}).
#' @param dims Integer vector of score/component indices.
#' @return A character vector of labels.
#' @examples
#' set.seed(7)
#' cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
#' pca_cluster_labels(iris[, 1:4], cl$cluster, type = "group")
#' pca_cluster_labels(iris[, 1:4], cl$cluster, type = "mean")
#'
#' # External labels aligned to observations.
#' pca_cluster_labels(iris[, 1:4], cl$cluster, type = "external",
#'                    labels = as.character(iris$Species))
#' @export
# Phase E: Labels ----

#' Generate observation labels for PCA score plots
#'
#' @description Creates labels for observations based on cluster assignments,
#'   either from observation names, cluster means, group titles, or a custom
#'   external list.
#'
#' @param x A \code{pca_fit} object or numeric matrix.
#' @param clustering Integer cluster membership vector.
#' @param type Label type: \code{"observation"}, \code{"mean"}, \code{"group"},
#'   or \code{"external"}.
#' @param labels Character vector of custom labels (only used when
#'   \code{type = "external"}).
#' @param dims Integer vector of score/component indices used.
#'
#' @return A character vector of labels with one entry per observation.
#' @export
pca_cluster_labels <- function(x, clustering, type = c("observation", "mean", "group", "external"),
                                labels = NULL, dims = NULL) {
  type <- match.arg(type)
  sc <- .pca_cluster_scores(x, dims)
  n <- nrow(sc)
  if (length(clustering) != n) .pca_stop("clustering length (", length(clustering),
                                          ") must match the number of observations (", n, ").")
  clustering <- as.factor(clustering)

  if (type == "observation") {
    nm <- if (inherits(x, "pca_fit")) rownames(x$scores) else
          if (!is.null(rownames(sc))) rownames(sc) else paste0("Obs", seq_len(n))
    out <- nm

  } else if (type == "mean") {
    means_by_cluster <- tapply(seq_len(n), clustering, function(i) {
      m <- colMeans(sc[i, , drop = FALSE])
      paste0("Cluster ", clustering[i[1]], ": (",
             paste(round(m, 2), collapse = ", "), ")")
    }, simplify = FALSE)
    out <- unlist(means_by_cluster[as.character(clustering)])

  } else if (type == "group") {
    out <- paste0("Cluster ", as.character(clustering))

  } else if (type == "external") {
    if (is.null(labels) || length(labels) != n) .pca_stop("external labels must be a character vector of length ", n, ".")
    out <- labels
  }
  out
}

#' Generate a descriptive clustering report
#' @param x For the print method, an object returned by `pca_cluster_report()`. For the fitting function: A pca_fit or numeric matrix.
#' @param clustering Optional fitted pca_cluster or legacy complete label vector.
#' @param method Clustering method.
#' @param k_range Candidate k values for fixed-k search.
#' @param dims Selected PC indices.
#' @param k_eval_only Legacy logical flag adding an evaluation note.
#' @param ... Engine options and common B, space, seed, max_dist_bytes.
#' @return A pca_cluster_report with evaluation and descriptive validation.
#' @details Without a supplied fit, fixed-k methods report the selected candidate.
#'   Supplied fitted objects and density methods do not run a k search.
#'   A legacy label vector is accepted only for complete, default-geometry partitions.
#'   No bootstrap stability is claimed.
#' @examples
#' pca_cluster_report(iris[,1:4], k_range=2:3, B=0, seed=7)
#' pca_cluster_report(iris[,1:4], method="hclust", k_range=2:4, B=0, distance="manhattan",linkage="complete")
#' if (requireNamespace("dbscan",quietly=TRUE))
#'   pca_cluster_report(iris[,1:4],method="dbscan",eps=.4,minPts=4)
#' @export
pca_cluster_report <- function(x, clustering = NULL, method = "kmeans",
                                k_range = 2:8, dims = NULL, k_eval_only = FALSE, ...) {
  opts <- list(...); B <- if(is.null(opts$B)) 999L else opts$B; opts$B <- NULL
  seed <- opts$seed; space <- match.arg(if(is.null(opts$space)) "scores" else opts$space,c("scores","preprocessed"))
  budget <- if(is.null(opts$max_dist_bytes)) 512*1024^2 else opts$max_dist_bytes
  opts[c("seed","space","max_dist_bytes")] <- NULL
  if(!is.null(opts$k) || !is.null(opts$height)) .pca_stop("Supply a fitted clustering for an explicit cut.")
  if(!is.logical(k_eval_only) || length(k_eval_only)!=1L || is.na(k_eval_only)) .pca_stop("k_eval_only must be logical.")
  density <- method %in% c("dbscan","hdbscan")
  a <- .pca_hierarchy_input(x,dims,space)
  ev <- NULL
  if(!density && !inherits(clustering,"pca_cluster")) ev <- do.call(pca_cluster_evaluate,c(list(x=x,method=method,k_range=k_range,dims=dims,B=B,space=space,seed=seed,max_dist_bytes=budget),opts))
  if(is.null(clustering)) {
    if(density) cl <- do.call(pca_cluster,c(list(x=x,method=method,dims=dims,space=space,max_dist_bytes=budget),opts)) else {
      if(is.na(ev$best_k)) .pca_stop("No eligible candidate selected; inspect pca_cluster_evaluate.")
      cl <- ev$fits[[as.character(ev$best_k)]]
    }
  } else if(inherits(clustering,"pca_cluster")) {
    cl <- clustering
    if(!identical(cl$scores,a$sc) || !identical(cl$method,method)) .pca_stop("Fitted clustering differs from report geometry or method.")
  } else {
    if(density || length(opts)) .pca_stop("Supply fitted clustering object when using density or custom engine options.")
    if(length(clustering)!=nrow(a$sc) || anyNA(clustering)) .pca_stop("Invalid supplied labels.")
    if(any(as.character(clustering)=="0") || (is.numeric(clustering) && any(clustering<=0))) .pca_stop("Noise requires a fitted density clustering object.")
    cl <- structure(list(scores=a$sc,cluster=as.integer(factor(clustering)),method=method,distance_method="euclidean",observation_id=rownames(a$sc)),class="pca_cluster")
  }
  v <- pca_cluster_validate(cl,budget); tab <- v$metrics; g <- cl$cluster
  sc <- cl$scores; fit <- a$fit; k <- tab$k; p <- ncol(sc); n <- nrow(sc)
  f <- factor(g[g>0]); sizes <- as.integer(table(f)); sw <- v$silhouette_per_obs
  by <- if(length(f)) tapply(sw[g>0],f,function(z)if(all(is.na(z)))NA_real_ else mean(z)) else numeric()
  pve <- if(!is.null(fit) && !is.null(fit$variance_explained) && space=="scores") round(sum(fit$variance_explained[if(is.null(dims))seq_len(p) else dims])*100,2) else NA_real_
  lines <- c("PCA Clustering Report",paste0("Method: ",method," | k = ",k," | n = ",n),
    paste0("Grouped rows: ",tab$n_grouped," | noise: ",tab$n_noise," | coverage: ",round(tab$coverage,4)),
    paste0("Silhouette (conditional for density): ",round(tab$silhouette,4)),paste0("Cluster sizes: ",paste(sizes,collapse=", ")),
    paste0("PVE (used dimensions): ",pve,"%"))
  if(is.null(ev)) lines <- c(lines,"No candidate-k search; report describes the supplied or density fit.")
  if(k_eval_only) lines <- c(lines,"Note: k evaluation only.")
  structure(list(evaluation=if(is.null(ev))tab else ev$evaluation,best_k=if(is.null(ev))NA_integer_ else ev$best_k,
    k_range=k_range,clustering=factor(g),silhouette=sw,silhouette_by_cluster=by,cluster_sizes=sizes,
    n=n,p=p,pve=pve,method=method,distance_method=tab$distance_method,linkage=cl$linkage,summary=lines,
    validation=tab,fit=cl,noise_count=tab$n_noise,coverage=tab$coverage),class="pca_cluster_report")
}

#' @rdname pca_cluster_report
#' @export
print.pca_cluster_report <- function(x, ...) {
  cat(paste(x$summary, collapse = "
"), "
")
  cat("
Evaluation table:
")
  print(x$evaluation, row.names = FALSE)
  invisible(x)
}
