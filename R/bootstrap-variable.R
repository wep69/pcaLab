# Conditional percentile summaries. Never replace failed/flagged draws by zero.
.pca_boot_metric_settings <- function(aligned, components, conf, min_valid, min_fraction) {
  if (!inherits(aligned,"pca_aligned_bootstrap") || !identical(aligned$schema_version,1L) ||
      !inherits(aligned$raw,"pca_design_bootstrap")) .pca_stop("Expected aligned design bootstrap.")
  if (!is.numeric(conf) || is.complex(conf) || length(conf)!=1L || !is.finite(conf) || conf<=0 || conf>=1)
    .pca_stop("conf must lie strictly between zero and one.")
  min_valid <- .pca_boot_integer(min_valid,"min_valid")
  if (min_valid<2L) .pca_stop("min_valid must be at least two.")
  .pca_alignment_scalar(min_fraction,"min_fraction")
  b <- aligned$raw; n <- .pca_boot_integer(b$n_attempted,"n_attempted"); f <- b$plan$fit
  m <- pca_variable_metrics(f,components)
  if (any(!is.finite(m$axis$correlation_loading)) || any(!is.finite(m$variable$communality)))
    .pca_stop("Reference requires defined correlation loadings for all variables.")
  l <- aligned$ledger
  if (length(aligned$draws)!=n || length(b$draws)!=n || nrow(l)!=n ||
      !identical(l$attempt,seq_len(n)) || anyNA(l$alignment_status) ||
      !all(l$alignment_status %in% c("aligned","failed","refit_failed")) ||
      !identical(l$status,b$ledger$status) || anyNA(l$status) || !all(l$status %in% c("valid","failed")) ||
      sum(l$status=="valid")!=b$n_valid || any((l$status=="failed")!=(l$alignment_status=="refit_failed")) ||
      !identical(vapply(aligned$draws,is.null,logical(1)),l$alignment_status!="aligned") ||
      sum(l$alignment_status=="aligned")!=aligned$n_aligned) .pca_stop("Inconsistent alignment ledger.")
  ids <- which(l$alignment_status=="aligned"); k <- f$ncomp; p <- nrow(f$loadings)
  for (i in ids) {
    a <- aligned$draws[[i]]; r <- b$draws[[i]]
    if (!identical(a$axis$component,colnames(f$loadings)) || length(a$axis$eligible)!=k || anyNA(a$axis$eligible) ||
        !is.logical(a$axis$eligible) || !identical(dimnames(a$loadings),dimnames(f$loadings)) ||
        !identical(dimnames(a$correlation_loadings),dimnames(f$loadings)) ||
        length(a$eigenvalues)!=k || length(a$processed_sd)!=p || length(a$subspaces)!=k ||
        !identical(dimnames(r$loadings),dimnames(f$loadings)) || length(r$eigenvalues)!=k ||
        !identical(a$processed_sd,r$processed_sd) ||
        any(!is.finite(c(a$loadings,a$correlation_loadings,a$eigenvalues,a$processed_sd,r$loadings,r$eigenvalues))) ||
        any(a$eigenvalues<=0) || any(r$eigenvalues<=0) || any(a$processed_sd<=0))
      .pca_stop("Invalid aligned draw geometry or identity at attempt ",i,".")
    perm <- a$axis$draw_component; sg <- a$axis$sign
    if (!is.numeric(perm) || anyNA(perm) || !identical(sort(as.integer(perm)),seq_len(k)) ||
        any(perm!=as.integer(perm)) || length(sg)!=k || anyNA(sg) || !all(sg %in% c(-1,1)) ||
        !isTRUE(all.equal(unname(a$loadings),unname(sweep(r$loadings[,perm,drop=FALSE],2L,sg,"*")),tolerance=1e-8)) ||
        !isTRUE(all.equal(as.numeric(a$eigenvalues),as.numeric(r$eigenvalues[perm]),tolerance=1e-8)))
      .pca_stop("Aligned axes do not match raw draw at attempt ",i,".")
  }
  list(f=f,m=m,n=n,ids=ids,aligned=aligned,components=as.integer(components),conf=conf,
       min_valid=min_valid,min_fraction=min_fraction,p=p,k=k)
}

.pca_boot_metric_count <- function(s,n) {
  ok <- n>=s$min_valid && n/s$n>=s$min_fraction
  data.frame(n_attempted=s$n,n_refit_valid=s$aligned$raw$n_valid,n_aligned=length(s$ids),
    n_eligible=n,eligible_fraction_attempted=n/s$n,
    eligible_fraction_aligned=if(length(s$ids)) n/length(s$ids) else NA_real_,
    sufficient=ok,stringsAsFactors=FALSE)
}

.pca_boot_metric_summary <- function(x,s) {
  if (any(!is.finite(x))) .pca_stop("Nonfinite eligible bootstrap metric.")
  n <- length(x); count <- .pca_boot_metric_count(s,n)
  q <- if(count$sufficient) as.numeric(stats::quantile(x,c((1-s$conf)/2,(1+s$conf)/2),type=7,names=FALSE)) else c(NA_real_,NA_real_)
  cbind(data.frame(bootstrap_mean=if(n) mean(x) else NA_real_,
    bootstrap_median=if(n) stats::median(x) else NA_real_,
    bootstrap_sd=if(n>1L) stats::sd(x) else NA_real_,lower=q[1L],upper=q[2L]),count)
}

.pca_boot_axis_ids <- function(s,j,ids=s$ids) {
  ids[vapply(s$aligned$draws[ids],function(a) a$axis$eligible[j],logical(1))]
}

.pca_boot_metric_table <- function(mat,reference,keys,s) {
  # mat: variables x eligible attempts; reference in the same variable order.
  if (nrow(mat)!=length(reference) || nrow(keys)!=length(reference)) .pca_stop("Metric dimensions do not agree.")
  do.call(rbind,lapply(seq_along(reference),function(i) cbind(keys[i,,drop=FALSE],
    data.frame(estimate=reference[i]),.pca_boot_metric_summary(mat[i,],s))))
}

.pca_boot_metric_matrix <- function(draws,ids,p,fun) {
  if (!length(ids)) return(matrix(numeric(),nrow=p,ncol=0L))
  matrix(unlist(lapply(draws[ids],fun),use.names=FALSE),nrow=p,ncol=length(ids))
}

#' Bootstrap uncertainty of classical PCA variable metrics
#' @param aligned Output of pca_boot_align.
#' @param components Strictly increasing positive retained component indices.
#' @param conf Nominal percentile interval level, strictly between 0 and 1.
#' @param min_valid Minimum eligible draws required to report intervals (at least 2).
#' @param min_fraction Minimum eligible fraction of all attempted draws.
#' @return Axis and leading spectral subspace tables with reference estimates,
#'   conditional bootstrap summaries, percentile limits and denominator diagnostics.
#' @details Axis intervals use only individually eligible matched eigenaxes.
#' Joint metrics use the original spectral prefix 1:j for each requested j,
#' conditioned on its boundary separation, not the matched-axis prefix or rotated
#' eigenvalues. Percentile limits are pointwise and conditional on eligibility.
#' They are approximations, not calibrated confidence limits: a calibration study
#' with 1000 replications per scenario measured conditional coverage from 0.932
#' to 0.985 against a nominal 0.95. Report the emission rate and the joint
#' coverage together with the conditional coverage. Insufficient draws suppress
#' limits but retain descriptive summaries. No failed draw is replaced by a zero.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
#' a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=1))
#' pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)$axis
#' f <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
#' a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=2))
#' pca_boot_variable_metrics(a,c(1,3),min_valid=2,min_fraction=0)$subspace
#' d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
#' f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
#' a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),10,seed=3))
#' pca_boot_variable_metrics(a,conf=.90,min_valid=2,min_fraction=0)$axis
#' @export
pca_boot_variable_metrics <- function(aligned, components=seq_len(aligned$raw$plan$fit$ncomp),
                                      conf=0.95, min_valid=100L, min_fraction=0.8) {
  s <- .pca_boot_metric_settings(aligned,components,conf,min_valid,min_fraction)
  if (as.double(s$p)*s$n>10000000) .pca_stop("Bootstrap metric workspace exceeds 10000000 entries per metric.")
  f <- s$f; ids <- s$ids; p <- s$p; ax <- s$m$axis; d <- aligned$draws; raw <- aligned$raw$draws
  axis <- do.call(rbind,lapply(s$components,function(j) {
    ref <- ax[ax$component_index==j,,drop=FALSE]; use <- .pca_boot_axis_ids(s,j)
    funcs <- list(eigenvector=function(a) a$loadings[,j],
      covariance_loading=function(a) a$loadings[,j]*sqrt(a$eigenvalues[j]),
      correlation_loading=function(a) a$correlation_loadings[,j],
      contribution_pct=function(a) 100*a$loadings[,j]^2,
      cos2=function(a) a$correlation_loadings[,j]^2)
    do.call(rbind,lapply(names(funcs),function(nm) {
      keys <- data.frame(variable=ref$variable,component=ref$component,component_index=j,metric=nm,stringsAsFactors=FALSE)
      .pca_boot_metric_table(.pca_boot_metric_matrix(d,use,p,funcs[[nm]]),ref[[nm]],keys,s)
    }))
  }))
  subspace <- do.call(rbind,lapply(s$components,function(j) {
    ref <- pca_variable_metrics(f,seq_len(j))$variable
    use <- ids[vapply(d[ids],function(a) isTRUE(a$subspaces[[j]]$boundary_separated),logical(1))]
    captured <- function(a) rowSums(sweep(a$loadings[,seq_len(j),drop=FALSE]^2,2L,a$eigenvalues[seq_len(j)],"*"))
    funcs <- list(captured_variance=captured,
      communality=function(a) captured(a)/a$processed_sd^2,
      subspace_contribution_pct=function(a) 100*captured(a)/sum(a$eigenvalues[seq_len(j)]),
      mean_axis_contribution_pct=function(a) 100*rowMeans(a$loadings[,seq_len(j),drop=FALSE]^2))
    do.call(rbind,lapply(names(funcs),function(nm) {
      keys <- data.frame(variable=ref$variable,k=j,metric=nm,stringsAsFactors=FALSE)
      .pca_boot_metric_table(.pca_boot_metric_matrix(raw,use,p,funcs[[nm]]),ref[[nm]],keys,s)
    }))
  }))
  rownames(axis) <- rownames(subspace) <- NULL
  structure(list(axis=axis,subspace=subspace,ledger=aligned$ledger,
    settings=list(components=s$components,conf=conf,min_valid=min_valid,min_fraction=min_fraction,
      method="conditional_percentile_type7",axis_scope="matched_eligible",subspace_scope="leading_spectral_boundary_separated",
      inference="pointwise_approximate_coverage_measured",
      coverage_calibration=list(nominal=0.95,conditional_coverage=c(0.932,0.985),
        separated_axis_coverage=0.932,separated_axis_ci=c(0.916,0.948),
        study="1000 replications per scenario; see NEWS.md and the pcaLab calibration report"))),class="pca_boot_variable_metrics")
}

.pca_boot_oc_frequency <- function(x,s) {
  n <- length(x); count <- .pca_boot_metric_count(s,n); freq <- if(n) mean(x) else NA_real_
  cbind(data.frame(n_selected=sum(x),selection_frequency=freq,
    monte_carlo_se=if(n>1L) sqrt(freq*(1-freq)/n) else NA_real_),count)
}

#' Bootstrap sensitivity of the Ovalles-Collins selection rule
#' @param aligned Output of pca_boot_align for classical correlation PCA.
#' @param components Strictly increasing positive retained component indices.
#' @param step Grid increment (default 0.01).
#' @param cutoffs Optional strictly increasing custom grid; endpoints added.
#' @param conf Nominal percentile interval level for thresholds and margins.
#' @param min_valid Minimum eligible draws required to report intervals.
#' @param min_fraction Minimum eligible fraction of attempted draws.
#' @param tolerance Geometry tolerance for unit sample variances.
#' @return Axis-level selection frequencies, threshold and margin intervals,
#'   and any/all-axis frequencies on common eligible attempts, with counts.
#' @details Each draw uses its own matched eigenvalue and eigenvector, with strict
#' comparison. Non-correlation draws are excluded and counted separately.
#' Joint any/all decisions require all requested axes eligible in the same draw.
#' Frequencies are conditional descriptive bootstrap estimates, not p-values;
#' Monte Carlo SE measures simulation precision only. Percentile limits are
#' approximations, not calibrated confidence limits: a calibration study with
#' 1000 replications per scenario measured conditional coverage from 0.932 to
#' 0.985 against a nominal 0.95. Insufficient draws suppress percentile limits;
#' frequency estimates remain labeled with sufficient=FALSE.
#' @examples
#' f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
#' a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=1))
#' pca_boot_oc(a,min_valid=2,min_fraction=0)$axis
#' pca_boot_oc(a,components=1,cutoffs=c(.55,.65),min_valid=2,min_fraction=0)$variable
#' d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
#' f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
#' a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),10,seed=3))
#' pca_boot_oc(a,step=.05,min_valid=2,min_fraction=0)$axis
#' @export
pca_boot_oc <- function(aligned, components=seq_len(aligned$raw$plan$fit$ncomp),
                        step=0.01, cutoffs=NULL, conf=0.95, min_valid=100L,
                        min_fraction=0.8, tolerance=1e-8) {
  s <- .pca_boot_metric_settings(aligned,components,conf,min_valid,min_fraction)
  ref <- pca_ovalles_collins(s$f,components,cutoff=0.50,tolerance=tolerance)$axis
  grid <- .pca_oc_grid(step,cutoffs); p <- s$p; d <- aligned$draws
  if (as.double(p)*length(components)*length(grid)>2000000 || as.double(p)*s$n*length(components)>10000000)
    .pca_stop("Bootstrap OC grid or workspace too large; reduce components, cutoffs or attempts.")
  ids <- s$ids[vapply(d[s$ids],function(a) all(abs(a$processed_sd-1)<=tolerance),logical(1))]
  common <- ids[vapply(d[ids],function(a) all(a$axis$eligible[s$components]),logical(1))]
  prep <- function(j,use) list(v=.pca_boot_metric_matrix(d,use,p,function(a) a$loadings[,j]),
    e=vapply(d[use],function(a) a$eigenvalues[j],numeric(1)))
  eligible <- lapply(s$components,function(j) .pca_boot_axis_ids(s,j,ids))
  by_axis <- Map(prep,s$components,eligible); joint <- lapply(s$components,prep,use=common)
  rows <- lapply(grid,function(c0) {
    axes <- do.call(rbind,lapply(seq_along(s$components),function(h) {
      j <- s$components[h]; rr <- ref[ref$component_index==j,,drop=FALSE]; x <- by_axis[[h]]
      th <- c0/sqrt(x$e); crit <- if(length(x$e)) sweep(abs(x$v),2L,sqrt(x$e),"*") else x$v
      # Use original strict eigenvector comparison, not rounded correlation values.
      sel <- if(length(th)) sweep(abs(x$v),2L,th,">") else matrix(FALSE,p,0L); rule <- .pca_oc_axis_rule(rr$eigenvector,rr$eigenvalue,c0,tolerance)
      ts <- .pca_boot_metric_summary(th,s)
      do.call(rbind,lapply(seq_len(p),function(i) {
        ms <- .pca_boot_metric_summary(crit[i,]-c0,s); fr <- .pca_boot_oc_frequency(sel[i,],s)
        cbind(data.frame(variable=rr$variable[i],component=rr$component[i],component_index=j,cutoff=c0,
          observed_selected=rule$selected[i],observed_margin=rule$correlation_margin[i],
          observed_threshold=rule$threshold[i],threshold_mean=ts$bootstrap_mean,
          threshold_lower=ts$lower,threshold_upper=ts$upper,margin_mean=ms$bootstrap_mean,
          margin_lower=ms$lower,margin_upper=ms$upper,stringsAsFactors=FALSE),fr)
      }))
    }))
    anysel <- matrix(FALSE,p,length(common)); allsel <- matrix(TRUE,p,length(common))
    for (x in joint) {
      z <- if(length(x$e)) sweep(abs(x$v),2L,c0/sqrt(x$e),">") else matrix(FALSE,p,0L)
      anysel <- anysel | z; allsel <- allsel & z
    }
    obs <- matrix(.pca_oc_axis_rule(ref$eigenvector,ref$eigenvalue,c0,tolerance)$selected,nrow=p)
    variable <- do.call(rbind,lapply(seq_len(p),function(i) {
      do.call(rbind,lapply(c("any","all"),function(nm) cbind(data.frame(variable=ref$variable[i],cutoff=c0,
        rule=nm,observed_selected=if(nm=="any") any(obs[i,]) else all(obs[i,]),stringsAsFactors=FALSE),
        .pca_boot_oc_frequency(if(nm=="any") anysel[i,] else allsel[i,],s))))
    }))
    list(axis=axes,variable=variable)
  })
  axis <- do.call(rbind,lapply(rows,`[[`,"axis")); variable <- do.call(rbind,lapply(rows,`[[`,"variable"))
  rownames(axis) <- rownames(variable) <- NULL
  ledger <- aligned$ledger; ledger$oc_geometry_eligible <- seq_len(s$n)%in%ids
  structure(list(axis=axis,variable=variable,grid=grid,ledger=ledger,
    n_correlation_aligned=length(ids),n_noncorrelation_aligned=length(s$ids)-length(ids),n_joint_eligible=length(common),
    settings=list(components=s$components,conf=conf,min_valid=min_valid,min_fraction=min_fraction,
      original_cutoff=0.50,comparison="strict_abs_eigenvector_gt_cutoff_over_sqrt_eigenvalue",
      frequency_scope="conditional_eligible_draws",interval_method="conditional_percentile_type7",
      inference="descriptive_not_significance_or_calibrated_coverage")),class="pca_boot_oc")
}
