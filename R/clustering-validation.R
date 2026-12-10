# Common descriptive validation, with explicit noise and geometry policies.
.pca_cluster_metrics <- function(cl, max_dist_bytes = 512 * 1024^2) {
  if (!inherits(cl, "pca_cluster")) .pca_stop("Expected a pca_cluster object.")
  sc <- .pca_cluster_matrix(cl$scores); g <- cl$cluster; n <- nrow(sc)
  if (!is.numeric(g) || length(g) != n || any(!is.finite(g)) || any(g < 0 | g != floor(g)))
    .pca_stop("Invalid cluster labels.")
  if (!is.null(cl$observation_id) && !identical(as.character(cl$observation_id), rownames(sc)))
    .pca_stop("Cluster row identities differ from scores.")
  valid <- g > 0; z <- sc[valid, , drop = FALSE]; g <- g[valid]
  nv <- nrow(z); k <- length(unique(g)); metric <- cl$distance_method
  if (is.null(metric)) metric <- "euclidean"
  density <- cl$method %in% c("dbscan", "hdbscan") || any(!valid)
  budget <- .pca_cluster_budget(nv, max_dist_bytes)
  sil <- dunn <- db <- wss <- ch <- NA_real_
  sw <- rep(NA_real_, n)
  status <- if (k < 2L || k >= nv) "undefined_partition" else if (!budget) "distance_budget_exceeded" else "computed"
  if (status == "computed") {
    mp <- if (is.null(cl$minkowski_p)) 2 else cl$minkowski_p
    d <- stats::dist(z, method = metric, p = mp)
    if (any(!is.finite(d))) .pca_stop("Nonfinite validation distances.")
    s <- .pca_cluster_silhouette(g, z, d); sw[valid] <- s
    if (any(is.finite(s))) sil <- mean(s)
    dm <- as.matrix(d)
    groups <- split(seq_len(nv), g)
    diameter <- max(vapply(groups, function(i) max(dm[i, i, drop = FALSE]), numeric(1)))
    pairs <- utils::combn(seq_along(groups), 2L)
    separation <- min(vapply(seq_len(ncol(pairs)), function(j)
      min(dm[groups[[pairs[1L,j]]], groups[[pairs[2L,j]]], drop = FALSE]), numeric(1)))
    if (diameter > 0) dunn <- separation / diameter
  }
  if (!density && metric == "euclidean") {
    wss <- .pca_cluster_wss(g, z); ch <- .pca_cluster_ch(g, z)
    if (k >= 2L && k < nv && .pca_cluster_budget(k, max_dist_bytes)) {
      groups <- split(seq_len(nv), g)
      centers <- do.call(rbind, lapply(groups, function(i) colMeans(z[i,,drop=FALSE])))
      scatter <- vapply(seq_along(groups), function(j)
        mean(sqrt(rowSums(sweep(z[groups[[j]],,drop=FALSE], 2L, centers[j,], "-")^2))), numeric(1))
      cd <- as.matrix(stats::dist(centers)); diag(cd) <- Inf
      if (all(cd > 0) && all(is.finite(scatter))) db <- mean(apply(outer(scatter, scatter, "+")/cd, 1L, max))
    }
  }
  scalar <- function(x) if (length(x) == 1L && is.finite(x)) as.numeric(x) else NA_real_
  fuzzy <- function(nm) scalar(cl$fuzzy_indices[nm])
  bic <- scalar(cl$bic); icl <- NA_real_
  if (is.finite(bic) && !is.null(cl$posterior)) {
    mx <- apply(cl$posterior, 1L, max)
    if (all(mx > 0)) icl <- bic + 2 * sum(log(mx))
  }
  row <- data.frame(method = cl$method, k = k, model_k = scalar(cl$model_k), n = n,
    n_grouped = nv, n_noise = n-nv, coverage = nv/n, distance_method = metric,
    silhouette = sil, wss = wss, ch = ch, dunn = dunn, davies_bouldin = db,
    bic = bic, icl = icl, partition_coefficient = fuzzy("partition_coefficient"),
    modified_partition_coefficient = fuzzy("modified_partition_coefficient"),
    partition_entropy = fuzzy("partition_entropy"), xie_beni = fuzzy("xie_beni"),
    mean_normalized_entropy = scalar(cl$mean_normalized_entropy),
    mean_ambiguity = scalar(cl$mean_ambiguity), distance_status = status,
    silhouette_status = if (status != "computed") status else if (!requireNamespace("cluster", quietly=TRUE)) "optional_package_missing" else "computed",
    stringsAsFactors = FALSE)
  list(metrics = row, silhouette_per_obs = sw, observation_id = rownames(sc),
       grouped = valid, interpretation = "descriptive; density silhouette and Dunn are conditional on grouped rows")
}

#' Validate an existing clustering without refitting
#' @param clustering A pca_cluster object.
#' @param max_dist_bytes Approximate distance workspace limit in bytes.
#' @return List with metrics, per-row silhouettes, identifiers and grouped mask.
#' @details Dunn uses minimum intergroup distance over maximum intragroup diameter.
#'   Davies-Bouldin uses average Euclidean distance to each centroid. WSS, CH and
#'   Davies-Bouldin are not reported for density clustering or non-Euclidean metrics.
#'   Zero labels are noise; silhouette and Dunn use only grouped rows. Undefined
#'   ratios are NA, not zero. BIC and ICL are maximized for Gaussian mixtures;
#'   fuzzy indices describe degrees rather than posterior probabilities.
#' @examples
#' pca_cluster_validate(pca_cluster(iris[,1:4], k=3))$metrics
#' pca_cluster_validate(pca_cluster_hierarchical(iris[,1:4], k=3,
#'   linkage="average", distance="manhattan"))$metrics
#' if (requireNamespace("dbscan", quietly=TRUE))
#'   pca_cluster_validate(pca_cluster_density(iris[,1:4], eps=.4))$metrics
#' @export
pca_cluster_validate <- function(clustering, max_dist_bytes = 512 * 1024^2) {
  .pca_cluster_metrics(clustering, max_dist_bytes)
}

.pca_cluster_agreement <- function(a, b) {
  if (!identical(a$observation_id, b$observation_id)) .pca_stop("Different clustering row identities.")
  ga <- a$cluster; gb <- b$cluster; keep <- ga > 0 & gb > 0
  n <- sum(keep); ri <- ari <- NA_real_
  if (n >= 2L) {
    t <- table(ga[keep], gb[keep]); n2 <- choose(n,2)
    common <- sum(choose(t,2)); a2 <- sum(choose(rowSums(t),2)); b2 <- sum(choose(colSums(t),2))
    ri <- (n2-a2-b2+2*common)/n2; e <- a2*b2/n2; den <- (a2+b2)/2-e
    ari <- if (den == 0) if (ri == 1) 1 else NA_real_ else (common-e)/den
  }
  data.frame(n_common = n, common_coverage = n/length(ga), rand = ri, ari = ari,
    same_grouped_rows = identical(ga > 0, gb > 0),
    same_geometry = identical(a$scores,b$scores) && identical(a$distance_method,b$distance_method) &&
      (a$distance_method != "minkowski" || identical(a$minkowski_p,b$minkowski_p)))
}

#' Evaluate explicit clustering candidates in a common input space
#' @param x A pca_fit or numeric matrix/data frame.
#' @param candidates Uniquely named list of argument lists for pca_cluster;
#'   each specifies method and k (or density parameters). No x, dims, space or seed.
#' @param dims Selected PC indices.
#' @param space Scores or preprocessed variables.
#' @param seed Optional local RNG seed for the complete grid.
#' @param max_dist_bytes Approximate distance workspace limit for each candidate.
#' @return List of evaluation rows, fits, warnings, errors and pairwise agreement.
#' @details Candidates are fitted once. Failed candidates remain in the table.
#'   No universal ranking is imposed across distances, likelihoods or coverages.
#'   Rand and ARI compare jointly grouped rows and report common coverage.
#'   A density solution with high conditional silhouette but low coverage is
#'   not automatically preferred. No bootstrap inference is performed.
#' @examples
#' pca_cluster_grid(iris[,1:4], list(a=list(method="kmeans",k=2),
#'   b=list(method="hclust",k=3)), seed=7)$evaluation
#' pca_cluster_grid(iris[,1:4], list(a=list(method="hclust",k=2),
#'   b=list(method="hclust",k=3,linkage="average")))$agreement
#' if (requireNamespace("dbscan", quietly=TRUE))
#'   pca_cluster_grid(iris[,1:4], list(a=list(method="dbscan",eps=.3),
#'     b=list(method="dbscan",eps=.6)))$evaluation
#' @export
pca_cluster_grid <- function(x, candidates, dims = NULL,
    space = c("scores", "preprocessed"), seed = NULL,
    max_dist_bytes = 512 * 1024^2) {
  space <- match.arg(space)
  a <- .pca_hierarchy_input(x, dims, space)
  .pca_cluster_budget(nrow(a$sc), max_dist_bytes)
  if (!is.list(candidates) || !length(candidates) || is.null(names(candidates)) ||
      anyNA(names(candidates)) || any(!nzchar(names(candidates))) || anyDuplicated(names(candidates)))
    .pca_stop("candidates must be a uniquely named nonempty list.")
  allowed <- c("kmeans","pam","clara","hclust","mclust","fuzzy","dbscan","hdbscan")
  for (o in candidates) {
    if (!is.list(o) || is.null(names(o)) || anyNA(names(o)) || any(!nzchar(names(o))) || anyDuplicated(names(o)) ||
        any(names(o) %in% c("x","dims","space","seed","max_dist_bytes")) ||
        length(o$method) != 1L || !o$method %in% allowed)
      .pca_stop("Each candidate requires a valid method and uniquely named engine options; common arguments belong to the grid.")
    if (o$method %in% c("dbscan","hdbscan") && !is.null(o$k)) .pca_stop("Density candidates detect k; omit it.")
  }
  .pca_cluster_rng(seed, function() {
    fits <- errors <- warnings <- rows <- list()
    for (id in names(candidates)) {
      o <- candidates[[id]]; msg <- character()
      ans <- tryCatch(withCallingHandlers({
        cl <- do.call(pca_cluster,c(list(x=x,dims=dims,space=space,max_dist_bytes=max_dist_bytes),o))
        if (!identical(cl$scores,a$sc)) .pca_stop("Candidate changed common input geometry.")
        list(fit=cl, metrics=pca_cluster_validate(cl,max_dist_bytes)$metrics)
      }, warning=function(w) {msg <<- c(msg,conditionMessage(w)); invokeRestart("muffleWarning")}), error=function(e)e)
      warnings[id] <- list(msg)
      if (inherits(ans,"error")) {
        errors[[id]] <- conditionMessage(ans)
        rows[[id]] <- data.frame(candidate=id,method=o$method,status="failed",error=errors[[id]],stringsAsFactors=FALSE)
      } else {
        fits[[id]] <- ans$fit
        rows[[id]] <- cbind(data.frame(candidate=id,status="ok",error="",stringsAsFactors=FALSE),ans$metrics)
      }
    }
    # Union schema even when every candidate fails.
    cols <- unique(c("candidate","status","error","method","k","model_k","n","n_grouped","n_noise","coverage","distance_method","silhouette","wss","ch","dunn","davies_bouldin","bic","icl","partition_coefficient","modified_partition_coefficient","partition_entropy","xie_beni","mean_normalized_entropy","mean_ambiguity","distance_status","silhouette_status",unlist(lapply(rows,names))))
    tab <- do.call(rbind,lapply(rows,function(r) {for (nm in setdiff(cols,names(r))) r[[nm]] <- NA; r[,cols,drop=FALSE]})); rownames(tab)<-NULL
    agreement <- data.frame()
    if (length(fits)>1L) agreement <- do.call(rbind,lapply(utils::combn(names(fits),2L,simplify=FALSE),function(p)
      cbind(data.frame(candidate_a=p[1],candidate_b=p[2]),.pca_cluster_agreement(fits[[p[1]]],fits[[p[2]]]))))
    list(evaluation=tab,fits=fits,errors=errors,warnings=warnings,agreement=agreement,
      candidates=candidates,observation_id=rownames(a$sc),scores=a$sc,space=space,level=a$level,
      seed=seed,selection="method-specific; no universal winner")
  })
}
