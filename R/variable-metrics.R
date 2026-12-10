# Exact variable geometry for ordinary centered, unweighted PCA.
# Legacy metric fields use proportions; the public table names percentages explicitly.
.pca_classical_axis_metrics <- function(X, V, eigenvalues) {
  s <- apply(X, 2L, stats::sd)
  eig <- as.numeric(eigenvalues)
  relative_singular_tol <- max(dim(X)) * .Machine$double.eps
  positive <- rep(FALSE, length(eig))
  if (length(eig) && max(eig) > 0)
    positive <- sqrt(pmax(eig, 0)) / sqrt(max(eig)) > relative_singular_tol
  covariance_loading <- sweep(V, 2L, sqrt(pmax(eig, 0)), "*")
  corr <- sweep(covariance_loading, 1L, ifelse(s > 0, s, NA_real_), "/")
  corr[, !positive] <- NA_real_
  # Roundoff only; public geometry checks guard against inconsistent stored fits.
  near <- is.finite(corr) & abs(corr) > 1 & abs(corr) <= 1 + 1e-10
  corr[near] <- sign(corr[near])
  cos2 <- corr^2
  contribution <- V^2
  contribution[, !positive] <- NA_real_
  # Null directions contribute zero captured variance, not an interpretable axis.
  increments <- cos2
  increments[, !positive] <- 0
  increments[s == 0, ] <- NA_real_
  cumulative <- increments
  if (ncol(cumulative) > 1L) for (j in 2:ncol(cumulative))
    cumulative[, j] <- cumulative[, j-1L] + increments[, j]
  list(correlation_loadings = corr, cos2 = cos2, contributions = contribution,
       communalities = cumulative, covariance_loading = covariance_loading,
       positive = positive, variable_sd = s, relative_singular_tol = relative_singular_tol)
}

#' Exact variable metrics for centered classical PCA
#' @param fit Centered, unweighted classical pca_fit, including experimental fits.
#' @param components Strictly increasing retained component indices.
#' @param tolerance Relative numerical tolerance for geometry checks.
#' @return List with axis and variable tables, component diagnostics and geometry metadata.
#' @details Recomputes from stored processed data, eigenvectors, scores and eigenvalues.
#' Axis contributions are percentages of squared unit eigenvectors, not squared
#' correlations. Subspace contributions weight squared eigenvectors by eigenvalues.
#' Cumulative cos2 follows the selected axes only. Null axes are not interpretable;
#' select positive axes explicitly if the retained fit is rank deficient.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
#' pca_variable_metrics(f, c(1,2))$axis
#' f <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
#' pca_variable_metrics(f, c(1,3))$variable
#' f <- pca_fit(cbind(a=1:5,b=c(2,1,4,2,5),c=rep(3,5)), ncomp=2)
#' pca_variable_metrics(f, 1)$variable
#' @export
pca_variable_metrics <- function(fit, components = seq_len(fit$ncomp), tolerance = 1e-8) {
  if (!inherits(fit, "pca_fit") || !identical(fit$method, "classical") ||
      !isTRUE(fit$preprocessing$center) || !isTRUE(fit$orthogonal))
    .pca_stop("Exact variable metrics require centered, unweighted classical PCA.")
  if (!is.numeric(tolerance) || is.complex(tolerance) || length(tolerance) != 1L ||
      !is.finite(tolerance) || tolerance <= 0 || tolerance > 1e-4)
    .pca_stop("tolerance must be positive and no larger than 1e-4.")
  X <- fit$processed_data; V <- fit$loadings; T <- fit$scores; eig <- fit$eigenvalues
  matrix_ok <- function(z) is.matrix(z) && is.numeric(z) && !is.complex(z) && all(is.finite(z))
  if (!matrix_ok(X) || !matrix_ok(V) || !matrix_ok(T) || nrow(X) < 2L || ncol(X) < 1L ||
      nrow(X) != nrow(T) || ncol(X) != nrow(V) || ncol(V) != ncol(T) ||
      !is.numeric(eig) || is.complex(eig) || length(eig) != ncol(V) ||
      !length(eig) || any(!is.finite(eig) | eig < 0) || !identical(as.integer(fit$ncomp), ncol(V)))
    .pca_stop("Invalid stored PCA dimensions or numerical values.")
  ids_ok <- function(z, n) is.character(z) && length(z) == n && !anyNA(z) && all(nzchar(z)) && !anyDuplicated(z)
  if (!ids_ok(colnames(X), ncol(X)) || !identical(colnames(X), rownames(V)) ||
      !ids_ok(rownames(X), nrow(X)) || !identical(rownames(X), rownames(T)) ||
      !ids_ok(colnames(V), ncol(V)) || !identical(colnames(V), colnames(T)) ||
      !identical(names(eig), colnames(V))) .pca_stop("Stored variable, observation or component identities do not match.")
  if (!is.numeric(components) || is.complex(components) || !length(components) ||
      any(!is.finite(components) | components != floor(components) | components < 1 | components > ncol(V)) ||
      is.unsorted(components, strictly=TRUE)) .pca_stop("components must be strictly increasing retained integer indices.")
  idx <- as.integer(components)
  rel_equal <- function(a,b) {
    if (any(!is.finite(a)) || any(!is.finite(b))) return(FALSE)
    max(abs(a-b)) <= tolerance * max(abs(a), abs(b), .Machine$double.xmin)
  }
  s <- apply(X,2L,stats::sd)
  if (any(!is.finite(s)) || any(abs(colMeans(X)) > tolerance * pmax(s, .Machine$double.xmin)) ||
      !rel_equal(crossprod(V),diag(ncol(V))) ||
      !rel_equal(T,X %*% V) || !rel_equal(crossprod(T)/(nrow(X)-1),diag(as.numeric(eig),nrow=length(eig))) ||
      !rel_equal(crossprod(X,T)/(nrow(X)-1),sweep(V,2L,eig,"*")))
    .pca_stop("Stored fit fails centered classical PCA geometry checks.")
  M <- .pca_classical_axis_metrics(X,V,eig)
  if (any(!M$positive[idx])) .pca_stop("Selected components include numerically null directions; select positive axes.")
  r <- M$correlation_loadings[,idx,drop=FALSE]
  cos2 <- M$cos2[,idx,drop=FALSE]
  cumulative <- cos2
  if (length(idx)>1L) for (j in 2:length(idx)) cumulative[,j] <- cumulative[,j-1L]+cos2[,j]
  if (any(abs(r)>1+tolerance,na.rm=TRUE) || any(cumulative>1+tolerance,na.rm=TRUE))
    .pca_stop("Correlation or communality exceeds its theoretical bound.")
  v <- V[,idx,drop=FALSE]; e <- eig[idx]
  captured <- rowSums(sweep(v^2,2L,e,"*"))
  total <- sum(s^2)
  if (!is.finite(total) || total <= 0 || !is.finite(sum(e)) || sum(e) <= 0)
    .pca_stop("Nonpositive or nonfinite total inertia.")
  axis <- data.frame(variable=rep(rownames(V),times=length(idx)),
    component=rep(colnames(v),each=nrow(V)), component_index=rep(idx,each=nrow(V)),
    eigenvalue=rep(as.numeric(e),each=nrow(V)), eigenvector=as.vector(v),
    covariance_loading=as.vector(M$covariance_loading[,idx,drop=FALSE]),
    correlation_loading=as.vector(r), cos2=as.vector(cos2),
    contribution_pct=100*as.vector(v^2), cumulative_cos2=as.vector(cumulative),
    stringsAsFactors=FALSE)
  variable <- data.frame(variable=rownames(V), processed_variance=s^2,
    captured_variance=captured, communality=rowSums(cos2),
    subspace_contribution_pct=100*captured/sum(e),
    mean_axis_contribution_pct=100*rowMeans(v^2), stringsAsFactors=FALSE, row.names=NULL)
  list(axis=axis, variable=variable,
       components=data.frame(component=colnames(V), eigenvalue=as.numeric(eig),
         positive=M$positive, selected=seq_along(eig)%in%idx, row.names=NULL),
       geometry=list(scale_method=fit$preprocessing$scale_method,
         correlation_pca=all(abs(s-1)<=tolerance), total_inertia=total,
         selected_inertia=sum(e), selected_fraction_total=sum(e)/total,
         relative_singular_tolerance=M$relative_singular_tol,
         tolerance=tolerance, experimental_level=fit$extra$experiment$level %||% "not_declared",
         inference="descriptive_only"))
}
