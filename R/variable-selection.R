# Descriptive variable ranking and redundancy; never refits or deletes variables.
.pca_selection_rank <- function(x) {
  if (any(!is.finite(x))) .pca_stop("Ranking requires finite metrics for every variable.")
  rank(-x, ties.method="average")
}

#' Rank variables on selected classical PCA axes
#' @param fit Centered classical PCA fit.
#' @param components Strictly increasing positive retained component indices.
#' @param criterion Ranking criterion. Persistence and consensus require correlation PCA.
#' @param tolerance Geometry and boundary diagnostic tolerance.
#' @details Contribution uses eigenvalue-weighted subspace contribution; mean contribution gives equal weight to axes. Communality is the selected-axis sum of squared correlations. Persistence is the continuous Ovalles-Collins interval fraction for selection on any chosen axis. Consensus ranks the mean of the contribution and persistence ranks with equal weights. For correlation PCA, weighted contribution and communality are proportional; communality is reported separately rather than counted twice. Ties use average ranks; display order is the original variable order. Constant variables have undefined communality. No inferential interpretation is warranted.
#' @return List containing ranking table, criterion, components, geometry and tie policy. Rank 1 is best.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
#' pca_variable_rank(f, 1:2)$ranking
#' pca_variable_rank(f, c(1,3), "persistence")$ranking
#' f2 <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
#' pca_variable_rank(f2, 1:2, "communality")$ranking
#' @export
pca_variable_rank <- function(fit, components=seq_len(fit$ncomp),
                              criterion=c("contribution", "communality", "mean_contribution", "persistence", "consensus"),
                              tolerance=1e-8) {
  criterion <- match.arg(criterion)
  m <- pca_variable_metrics(fit, components, tolerance)
  tab <- m$variable
  tab$rank_contribution <- .pca_selection_rank(tab$subspace_contribution_pct)
  tab$rank_mean_contribution <- .pca_selection_rank(tab$mean_axis_contribution_pct)
  # Constant variables have undefined communalities; do not give them artificial ranks.
  tab$rank_communality <- rank(-tab$communality, na.last="keep", ties.method="average")
  tab$interval_fraction <- NA_real_; tab$rank_persistence <- NA_real_
  tab$rank_consensus <- NA_real_; tab$consensus_score <- NA_real_
  if (isTRUE(m$geometry$correlation_pca)) {
    s <- pca_oc_sensitivity(fit, components, tolerance=tolerance)$variable
    tab$interval_fraction <- s$interval_fraction[match(tab$variable,s$variable)]
    tab$rank_persistence <- .pca_selection_rank(tab$interval_fraction)
    # Avoid double-counting proportional contribution and communality.
    tab$consensus_score <- (tab$rank_contribution + tab$rank_persistence)/2
    tab$rank_consensus <- rank(tab$consensus_score, ties.method="average")
  }
  field <- switch(criterion, contribution="rank_contribution", communality="rank_communality",
    mean_contribution="rank_mean_contribution", persistence="rank_persistence", consensus="rank_consensus")
  if (all(is.na(tab[[field]]))) .pca_stop("Requested criterion is undefined; persistence and consensus require correlation PCA.")
  tab$rank <- tab[[field]]
  tab <- tab[order(tab$rank, seq_len(nrow(tab)), na.last=TRUE),,drop=FALSE]
  rownames(tab) <- NULL
  list(ranking=tab, criterion=criterion, components=as.integer(components),
       geometry=m$geometry, tie_policy="average_rank; original_variable_order_for_display", inference="descriptive_only")
}

#' Screen redundant variables with complete-linkage absolute correlation
#' @param fit Centered classical PCA fit.
#' @param components Positive retained axes for representative ranking.
#' @param threshold Minimum absolute Pearson correlation within each group, in (0,1].
#' @param criterion Representative ranking criterion; see pca_variable_rank.
#' @param tolerance Geometry tolerance.
#' @param max_variables Maximum permitted number of variables before constructing the correlation matrix.
#' @details The dendrogram is cut at one minus threshold. Every pair in a nonsingleton group must meet the threshold up to roundoff; not all highly correlated pairs need be in the same group. Negative and positive correlations are treated equally. The highest ranked variable represents its group; original variable order breaks exact ties. Constants are explicitly excluded from clustering, not deleted from the fit. Singleton minimum correlation is NA. Results describe the processed observations or mean profiles, not causal or biological redundancy. The analyst must consider domain knowledge before removing variables.
#' @return List with membership, group summaries, signed correlation matrix, tree (NULL for one eligible variable), and settings.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
#' pca_variable_redundancy(f, 1:2)$groups
#' pca_variable_redundancy(f, 1:3, threshold=.6, criterion="persistence")$membership
#' x <- cbind(a=1:6,b=6:1,c=c(1,3,2,5,4,6))
#' f2 <- pca_fit(x, scale=TRUE, ncomp=2)
#' pca_variable_redundancy(f2, 1, threshold=.99)$groups
#' @export
pca_variable_redundancy <- function(fit, components=seq_len(fit$ncomp), threshold=0.90,
                                    criterion=c("contribution", "communality", "mean_contribution", "persistence", "consensus"),
                                    tolerance=1e-8, max_variables=1000L) {
  criterion <- match.arg(criterion)
  if (!is.numeric(threshold) || is.complex(threshold) || length(threshold)!=1L ||
      !is.finite(threshold) || threshold<=0 || threshold>1) .pca_stop("threshold must lie in (0, 1].")
  if (!is.numeric(max_variables) || is.complex(max_variables) || length(max_variables)!=1L ||
      !is.finite(max_variables) || max_variables!=floor(max_variables) || max_variables<1)
    .pca_stop("max_variables must be a positive integer.")
  if (!inherits(fit,"pca_fit") || !is.matrix(fit$processed_data)) .pca_stop("Expected a PCA fit with processed data.")
  X <- fit$processed_data; ids <- colnames(X)
  if (ncol(X)>max_variables) .pca_stop("Redundancy matrix exceeds max_variables.")
  r <- pca_variable_rank(fit, components, criterion, tolerance)
  valid <- apply(X,2L,stats::sd)>0
  z <- X[,valid,drop=FALSE]; tree <- NULL
  C <- stats::cor(z); C <- matrix(C,ncol(z),ncol(z),dimnames=list(colnames(z),colnames(z)))
  if (any(!is.finite(C))) .pca_stop("Nonfinite correlation among nonconstant variables.")
  D <- 1-abs(C); D[D<0] <- 0; diag(D) <- 0
  if (ncol(z)>1L) {
    tree <- stats::hclust(stats::as.dist(D),method="complete")
    g <- stats::cutree(tree,h=1-threshold)
  } else g <- stats::setNames(1L,colnames(z))
  tab <- data.frame(variable=ids,group=as.integer(g[match(ids,names(g))]),
    rank=r$ranking$rank[match(ids,r$ranking$variable)], representative=FALSE,
    status=ifelse(valid,"eligible","constant_excluded"), stringsAsFactors=FALSE)
  groups <- lapply(sort(unique(tab$group[!is.na(tab$group)])),function(k) {
    ix <- which(tab$group==k)
    if (all(is.na(tab$rank[ix]))) .pca_stop("No defined representative rank in a redundancy group.")
    rep_ix <- ix[order(tab$rank[ix],ix,na.last=TRUE)[1L]]
    sub <- abs(C[tab$variable[ix],tab$variable[ix],drop=FALSE])
    min_cor <- if(length(ix)>1L) min(sub[lower.tri(sub)]) else NA_real_
    if (length(ix)>1L && min_cor<threshold-1e-12) .pca_stop("Complete-linkage group violates correlation threshold.")
    data.frame(group=k,n_variables=length(ix),representative=tab$variable[rep_ix],min_abs_correlation=min_cor)
  })
  groups <- do.call(rbind,groups)
  tab$representative <- tab$variable %in% groups$representative
  list(membership=tab,groups=groups,correlation=C,tree=tree,threshold=threshold,
       criterion=criterion,components=as.integer(components),geometry=r$geometry,
       linkage="complete", distance="1 - abs(Pearson correlation)",
       tie_policy="original_variable_order", inference="descriptive_only")
}

#' Compare descriptive variable rankings across experimental PCA levels
#' @param fits Uniquely named nonempty list of classical correlation PCA fits. Multiple fits must be experimental and share identical source data and design contracts and ordered variable identities.
#' @param components Common positive retained indices; NULL uses all indices through the minimum retained count. Select positive axes explicitly when needed.
#' @param cutoff Ovalles-Collins cutoff from 0.50 to 0.70.
#' @param tolerance Geometry and boundary tolerance.
#' @details Fits have equal weights. Within each fit, contribution and persistence have equal weights. Communality is reported but not counted twice because it is proportional to weighted contribution in correlation PCA. The criteria are not independent evidence. No component matching is done: comparisons concern variable summaries in the chosen subspaces. Different transforms and experimental levels may yield different scientific targets and are recorded in detail. Selection fractions count fitted analyses, not independent replications or bootstrap probabilities. No refitting, hypothesis test or automatic removal is performed.
#' @return List with ranking, per-fit detail, rank and logical selection matrices, and settings.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
#' pca_variable_consensus(list(raw=f), 1:2)$ranking
#' d <- pca_data(iris[,1:4], metadata=data.frame(
#'   observation_id=rownames(iris), trt=iris$Species))
#' g <- pca_design(d, "trt")
#' i <- pca_experiment(d, g, ncomp=2)
#' m <- pca_experiment(d, g, level="means", ncomp=2)
#' pca_variable_consensus(list(individual=i, means=m), 1:2)$ranking
#' pca_variable_consensus(list(individual=i, means=m), 1, cutoff=.70)$detail
#' @export
pca_variable_consensus <- function(fits, components=NULL, cutoff=0.50, tolerance=1e-8) {
  if (!is.list(fits) || !length(fits) || is.null(names(fits)) || anyNA(names(fits)) ||
      any(!nzchar(trimws(names(fits)))) || anyDuplicated(names(fits)))
    .pca_stop("fits must be a uniquely named nonempty list of PCA fits.")
  if (!all(vapply(fits,inherits,logical(1),what="pca_fit"))) .pca_stop("All fits must be pca_fit objects.")
  if (length(fits)>1L) {
    src <- lapply(fits,.pca_level_source)
    ref <- src[[1L]]
    if (!all(vapply(src,function(s) identical(s$data,ref$data) && identical(s$design,ref$design),logical(1))))
      .pca_stop("Multiple fits must share identical original experimental data and design contracts.")
  }
  if (is.null(components)) components <- seq_len(min(vapply(fits,function(f) as.integer(f$ncomp),integer(1))))
  ids <- colnames(fits[[1L]]$processed_data)
  if (!all(vapply(fits,function(f) identical(colnames(f$processed_data),ids),logical(1))))
    .pca_stop("Fits must share ordered variable identities.")
  details <- lapply(seq_along(fits),function(i) {
    f <- fits[[i]]
    a <- pca_variable_rank(f,components,"consensus",tolerance)$ranking
    a <- a[match(ids,a$variable),,drop=FALSE]
    oc <- pca_ovalles_collins(f,components,cutoff,tolerance)$variable
    data.frame(fit=names(fits)[i],level=f$extra$experiment$level %||% "not_declared",
      transform=f$preprocessing$transform, variable=ids, contribution_rank=a$rank_contribution,
      communality_rank=a$rank_communality,persistence_rank=a$rank_persistence,
      within_fit_rank=a$rank_consensus, selected=oc$selected_any[match(ids,oc$variable)],
      interval_fraction=a$interval_fraction, stringsAsFactors=FALSE)
  })
  detail <- do.call(rbind,details); rownames(detail) <- NULL
  M <- do.call(cbind,lapply(details,`[[`,"within_fit_rank")); colnames(M) <- names(fits); rownames(M) <- ids
  S <- do.call(cbind,lapply(details,`[[`,"selected")); dimnames(S) <- dimnames(M)
  P <- do.call(cbind,lapply(details,`[[`,"interval_fraction"))
  tab <- data.frame(variable=ids,mean_rank=rowMeans(M),rank=rank(rowMeans(M),ties.method="average"),
    best_rank=apply(M,1L,min),worst_rank=apply(M,1L,max),selected_n=rowSums(S),
    selected_fraction=rowMeans(S),mean_interval_fraction=rowMeans(P),stringsAsFactors=FALSE)
  tab <- tab[order(tab$rank,seq_len(nrow(tab))),,drop=FALSE]; rownames(tab) <- NULL
  list(ranking=tab,detail=detail,rank_matrix=M,selection_matrix=S,components=as.integer(components),
       cutoff=cutoff,n_fits=length(fits),criterion_weights="equal_contribution_and_persistence; communality_reported_only",fit_weights="equal",
       inference="descriptive_only", axis_matching="not_performed")
}
