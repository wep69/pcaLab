# Grid policy: include the complete supported interval and never round custom cutoffs.
.pca_oc_grid <- function(step, cutoffs) {
  valid <- function(x) is.numeric(x) && !is.complex(x) && length(x) && all(is.finite(x))
  if (is.null(cutoffs)) {
    if (!valid(step) || length(step)!=1L || step<=0 || step>0.2 || 0.2/step>1000)
      .pca_stop("step must be between 0.0002 and 0.20 inclusive.")
    cutoffs <- signif(0.50 + step * seq.int(0, floor(0.2/step)), 15)
    cutoffs <- cutoffs[cutoffs>=0.50 & cutoffs<=0.70]
  } else {
    if (!valid(cutoffs) || any(cutoffs<0.50 | cutoffs>0.70) ||
        is.unsorted(cutoffs, strictly=TRUE) || length(cutoffs)>1001L)
      .pca_stop("cutoffs must be strictly increasing finite values in [0.50, 0.70], at most 1001.")
  }
  g <- sort(unique(c(0.50, cutoffs, 0.70)))
  if (length(g)>1001L) .pca_stop("Grid including endpoints exceeds 1001 cutoffs.")
  g
}

.pca_oc_persistence <- function(selected, critical, grid) {
  lo <- selected[,1L]; hi <- selected[,ncol(selected)]
  if (any(hi & !lo)) .pca_stop("Nonmonotone endpoint selection.")
  data.frame(selected_at_050=lo, selected_at_070=hi,
    persistence_class=ifelse(hi,"persistent",ifelse(lo,"sensitive","never")),
    grid_selected_n=rowSums(selected), grid_fraction=rowMeans(selected),
    interval_fraction=pmin(1,pmax(0,(critical-0.50)/0.20)),
    critical_cutoff=critical,
    critical_in_interval=critical>=0.50 & critical<=0.70,
    last_selected_grid=vapply(seq_len(nrow(selected)),function(i) {
      z <- which(selected[i,]); if (length(z)) grid[max(z)] else NA_real_
    },numeric(1)),
    first_unselected_grid=vapply(seq_len(nrow(selected)),function(i) {
      z <- which(!selected[i,]); if (length(z)) grid[min(z)] else NA_real_
    },numeric(1)), stringsAsFactors=FALSE)
}

#' Sensitivity of the Ovalles-Collins variable selection criterion
#' @param fit Centered classical correlation PCA.
#' @param components Strictly increasing positive retained indices.
#' @param step Grid increment when cutoffs is NULL.
#' @param cutoffs Optional strictly increasing custom grid; endpoints are added.
#' @param tolerance Numerical geometry and boundary diagnostic tolerance.
#' @return List with grid, trajectory, axis and variable persistence, component
#'   and overall summaries, a logical selection matrix, and criterion metadata.
#' @details The original strict rule is reapplied without refitting. Grid fractions
#'   are not probabilities. Continuous fractions measure interval length only.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
#' pca_oc_sensitivity(f, 1:3)$axis
#' pca_oc_sensitivity(f, c(1,3), step=0.03)$component
#' pca_oc_sensitivity(f, 1:2, cutoffs=c(.51,.59,.68))$variable
#' @export
pca_oc_sensitivity <- function(fit, components=seq_len(fit$ncomp),
                               step=0.01, cutoffs=NULL, tolerance=1e-8) {
  grid <- .pca_oc_grid(step, cutoffs)
  oc <- pca_ovalles_collins(fit, components, cutoff=0.50, tolerance=tolerance)
  a <- oc$axis
  n <- nrow(a); ng <- length(grid)
  if (as.double(n)*ng > 2000000) .pca_stop("Sensitivity grid exceeds 2000000 axis-cutoff pairs; reduce components or cutoffs.")
  critical <- sqrt(a$eigenvalue)*abs(a$eigenvector)
  rules <- lapply(grid,function(c0) .pca_oc_axis_rule(a$eigenvector,a$eigenvalue,c0,tolerance))
  selected <- matrix(unlist(lapply(rules,`[[`,"selected"),use.names=FALSE),nrow=n,ncol=ng)
  if (any(selected[,-1L,drop=FALSE] & !selected[,-ng,drop=FALSE]))
    .pca_stop("Nonmonotone grid selection.")
  rownames(selected) <- as.character(seq_len(n))
  colnames(selected) <- sprintf("%.17g",grid)
  axis <- cbind(data.frame(axis_id=seq_len(n)),
    a[,c("variable","component","component_index","eigenvalue","eigenvector","correlation_loading","contribution_pct")],
    .pca_oc_persistence(selected,critical,grid))
  trajectory <- data.frame(axis_id=rep(seq_len(n),ng),variable=rep(a$variable,ng),
    component=rep(a$component,ng),component_index=rep(a$component_index,ng),
    cutoff_index=rep(seq_len(ng),each=n),cutoff=rep(grid,each=n),
    eigenvector_threshold=unlist(lapply(rules,`[[`,"threshold"),use.names=FALSE),
    correlation_margin=unlist(lapply(rules,`[[`,"correlation_margin"),use.names=FALSE),
    selected=as.vector(selected),
    near_boundary=unlist(lapply(rules,`[[`,"near_boundary"),use.names=FALSE),stringsAsFactors=FALSE)
  ids <- oc$variable$variable
  vi <- split(seq_len(n),factor(a$variable,levels=ids))
  any_selected <- t(vapply(vi,function(i) colSums(selected[i,,drop=FALSE])>0,logical(ng)))
  all_selected <- t(vapply(vi,function(i) colSums(selected[i,,drop=FALSE])==length(i),logical(ng)))
  variable <- cbind(data.frame(variable=ids,stringsAsFactors=FALSE),
    .pca_oc_persistence(any_selected,vapply(vi,function(i) max(critical[i]),numeric(1)),grid),
    data.frame(all_axes_grid_fraction=rowMeans(all_selected),
      all_axes_interval_fraction=vapply(vi,function(i) min(axis$interval_fraction[i]),numeric(1)),
      all_axes_selected_at_050=all_selected[,1L],all_axes_selected_at_070=all_selected[,ng]))
  rownames(variable) <- NULL
  component <- do.call(rbind,lapply(as.integer(components),function(h) {
    i <- which(a$component_index==h); s <- selected[i,,drop=FALSE]
    data.frame(component=a$component[i[1L]],component_index=h,cutoff_index=seq_len(ng),cutoff=grid,
      n_selected=colSums(s),selected_contribution_pct=colSums(s*a$contribution_pct[i]),
      n_lost_from_050=sum(s[,1L])-colSums(s),stringsAsFactors=FALSE)
  }))
  rownames(component) <- NULL
  overall <- data.frame(cutoff_index=seq_len(ng),cutoff=grid,n_selected_pairs=colSums(selected),
    n_variables_any=colSums(any_selected),n_variables_all=colSums(all_selected))
  overall$n_pairs_lost_from_050 <- overall$n_selected_pairs[1L]-overall$n_selected_pairs
  overall$n_variables_lost_from_050 <- overall$n_variables_any[1L]-overall$n_variables_any
  list(grid=grid,axis=axis,trajectory=trajectory,variable=variable,component=component,
    overall=overall,selection_matrix=selected,
    criterion=c(oc$criterion[setdiff(names(oc$criterion),c("cutoff","original_cutoff"))],
      list(interval=c(0.50,0.70),grid_source=if(is.null(cutoffs)) "step" else "custom",
      grid_step=if(is.null(cutoffs)) step else NULL,
      persistence_scope="variable_any_selected_axis; axis_pair_separate",
      interval_fraction_definition="Lebesgue length fraction; theoretical critical cutoff",
      grid_fraction_definition="unweighted fraction of evaluated cutoffs; not probability")))
}
