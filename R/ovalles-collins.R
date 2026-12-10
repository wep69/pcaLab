# Ovalles & Collins (1988), Eq. 2. The cutoff extension is a package policy.
.pca_oc_axis_rule <- function(eigenvector, eigenvalue, cutoff, tolerance) {
  sc <- cutoff / sqrt(eigenvalue)
  abs_v <- abs(eigenvector)
  margin <- sqrt(eigenvalue) * abs_v - cutoff
  list(threshold = sc, selected = abs_v > sc,
       eigenvector_margin = abs_v - sc, correlation_margin = margin,
       near_boundary = abs(margin) <= tolerance)
}

#' Select variables using the Ovalles-Collins criterion
#' @param fit Centered classical PCA of standardized, nonconstant variables.
#' @param components Strictly increasing positive retained component indices.
#' @param cutoff Correlation magnitude threshold, from 0.50 to 0.70 inclusive.
#' @param tolerance Geometry validation and boundary diagnostic tolerance.
#' @return List of axis decisions, per-component and per-variable summaries,
#'   and criterion metadata. No refitting or inferential testing is performed.
#' @details The original threshold is 0.5/sqrt(eigenvalue), applied strictly
#'   to the absolute unit eigenvector coefficient. Other cutoffs are an extension.
#'   Boundary flags are diagnostic only and never modify the strict comparison.
#'   The result describes selected axes of correlation PCA in the processed space.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
#' pca_ovalles_collins(f, 1:2)$axis
#' pca_ovalles_collins(f, 1:3, cutoff=0.70)$variable
#' d <- pca_data(iris[,1:4], metadata=data.frame(
#'   observation_id=rownames(iris), trt=iris$Species))
#' e <- pca_experiment(d, pca_design(d,"trt"), level="means", ncomp=2)
#' pca_ovalles_collins(e, 1, cutoff=0.60)$component
#' @export
pca_ovalles_collins <- function(fit, components = seq_len(fit$ncomp),
                               cutoff = 0.50, tolerance = 1e-8) {
  if (!is.numeric(cutoff) || is.complex(cutoff) || length(cutoff) != 1L ||
      !is.finite(cutoff) || cutoff < 0.50 || cutoff > 0.70)
    .pca_stop("cutoff must be a finite scalar between 0.50 and 0.70 inclusive.")
  m <- pca_variable_metrics(fit, components, tolerance)
  if (!isTRUE(m$geometry$correlation_pca))
    .pca_stop("Ovalles-Collins requires correlation PCA: all processed variables must have unit sample variance.")
  a <- m$axis
  if (any(!is.finite(a$correlation_loading)))
    .pca_stop("Ovalles-Collins requires defined correlation loadings.")
  rule <- .pca_oc_axis_rule(a$eigenvector, a$eigenvalue, cutoff, tolerance)
  a$cutoff <- rep(cutoff, nrow(a))
  a$eigenvector_threshold <- rule$threshold
  a$contribution_threshold_pct <- 100 * rule$threshold^2
  a$eigenvector_margin <- rule$eigenvector_margin
  a$correlation_margin <- rule$correlation_margin
  a$selected <- rule$selected
  a$near_boundary <- rule$near_boundary
  idx <- as.integer(components)
  component <- do.call(rbind, lapply(idx, function(h) {
    z <- a[a$component_index == h,,drop=FALSE]
    data.frame(component=z$component[1L], component_index=h,
      eigenvalue=z$eigenvalue[1L], cutoff=cutoff,
      eigenvector_threshold=z$eigenvector_threshold[1L],
      contribution_threshold_pct=z$contribution_threshold_pct[1L],
      n_variables=nrow(z), n_selected=sum(z$selected),
      selected_contribution_pct=sum(z$contribution_pct[z$selected]),
      n_near_boundary=sum(z$near_boundary), stringsAsFactors=FALSE)
  }))
  variable <- do.call(rbind, lapply(m$variable$variable, function(id) {
    z <- a[a$variable == id,,drop=FALSE]
    best <- which.max(z$correlation_margin)
    data.frame(variable=id, n_selected=sum(z$selected),
      selected_any=any(z$selected), selected_all=all(z$selected),
      strongest_component=z$component[best],
      max_abs_correlation_loading=max(abs(z$correlation_loading)),
      max_correlation_margin=max(z$correlation_margin),
      n_near_boundary=sum(z$near_boundary), stringsAsFactors=FALSE)
  }))
  rownames(component) <- rownames(variable) <- NULL
  list(axis=a, component=component, variable=variable,
       criterion=list(name="Ovalles-Collins", reference="Ovalles and Collins (1988), Eq. 2",
         doi="10.2136/sssaj1988.03615995005200050042x", cutoff=cutoff,
         original_cutoff=isTRUE(cutoff == 0.50), comparison="strict_absolute_eigenvector_gt",
         boundary_tolerance=tolerance, geometry=m$geometry,
         inference="descriptive_only", bootstrap="not_performed"))
}
