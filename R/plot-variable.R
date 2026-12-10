utils::globalVariables(c("panel", "variable", "value", "cumulative_pct", "lower", "upper", "sufficient"))
# Plot data for classical variable geometry; bootstrap intervals are conditional.
.pca_vplot_indices <- function(x, available) {
  if (!is.numeric(available) || !length(available) || any(!is.finite(available)|available<1|available!=floor(available))) .pca_stop("No valid available component indices.")
  if (is.null(x)) return(sort(unique(available)))
  if (!is.numeric(x) || is.complex(x) || !length(x) || any(!is.finite(x)) ||
      any(x != floor(x)) || is.unsorted(x, strictly=TRUE) || !all(x %in% available))
    .pca_stop("components must be strictly increasing available integer indices.")
  as.integer(x)
}

#' Prepare scientific variable plot data
#' @param object Classical PCA fit, pca_boot_variable_metrics output, or named fits for consensus.
#' @param type Plot view.
#' @param metric Metric name; NULL uses the contribution appropriate to scope.
#' @param scope Axis or leading spectral subspace (1:k).
#' @param components Available indices or NULL for all.
#' @param criterion Ranking criterion passed to pca_variable_rank.
#' @param threshold Absolute correlation threshold for redundancy.
#' @param max_cells Maximum number of displayed data rows or matrix cells.
#' @return List with keyed plot data, labels and interpretive notes.
#' @details No refitting. Bootstrap limits are pointwise conditional percentile limits;
#' suppressed intervals remain missing. Pareto uses observed percent contributions only.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
#' pca_variable_plot_data(f, "pareto", components=1)
#' pca_variable_plot_data(f, "heatmap", metric="cos2")
#' pca_variable_plot_data(f, "redundancy", threshold=.8)
#'
#' # Conditional interval and eligibility views, using a small demonstration B.
#' f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
#' a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
#'                                   nboot = 12, seed = 42))
#' b <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)
#' pca_variable_plot_data(b, "dot", metric = "contribution_pct")
#' pca_variable_plot_data(b, "eligibility")
#' @export
pca_variable_plot_data <- function(object, type=c("dot","heatmap","pareto","rank","redundancy","consensus","eligibility"),
  metric=NULL, scope=c("axis","subspace"), components=NULL, criterion="contribution",
  threshold=.90, max_cells=250000L) {
  type <- match.arg(type); scope <- match.arg(scope)
  if (!is.numeric(max_cells) || is.complex(max_cells) || length(max_cells)!=1L ||
      !is.finite(max_cells) || max_cells<1 || max_cells!=floor(max_cells)) .pca_stop("max_cells must be a positive integer.")
  out <- list(type=type,scope=scope,notes="Descriptive classical PCA metrics; no refitting.")
  boot <- inherits(object,"pca_boot_variable_metrics")
  if (type %in% c("rank","redundancy","consensus")) {
    if (boot) .pca_stop("Descriptive rank, redundancy and consensus require original fits, not bootstrap summaries.")
    if (type=="consensus") {
      if (!is.list(object) || inherits(object,"pca_fit") || !length(object) || !all(vapply(object,inherits,logical(1),what="pca_fit"))) .pca_stop("Consensus requires a named list of fits.")
      if (as.double(ncol(object[[1L]]$processed_data))*length(object)>max_cells) .pca_stop("Consensus exceeds max_cells.")
      x <- pca_variable_consensus(object,components)
      a <- x$detail
      out$data <- data.frame(variable=a$variable,panel=a$fit,value=a$within_fit_rank,selected=a$selected)
      out$metric <- "Within-fit consensus rank (1 = best)"
      out$notes <- "Equal-weight descriptive rank consensus across fits; no axis matching or bootstrap probability."
      out$ranking <- x$ranking
    } else {
      if (!inherits(object,"pca_fit")) .pca_stop("This view requires a classical PCA fit.")
      idx <- .pca_vplot_indices(components,seq_len(object$ncomp))
      if (type=="rank") {
        r <- pca_variable_rank(object,idx,criterion)$ranking
        out$data <- data.frame(variable=r$variable,panel="Ranking",value=r$rank)
        out$metric <- paste(criterion,"rank (1 = best)")
        out$notes <- "Average ranks for ties; undefined ranks remain missing."
      } else {
        if (as.double(ncol(object$processed_data))^2>max_cells) .pca_stop("Redundancy exceeds max_cells.")
        r <- pca_variable_redundancy(object,idx,threshold,criterion,max_variables=ncol(object$processed_data))
        ids <- if(is.null(r$tree)) rownames(r$correlation) else r$tree$labels[r$tree$order]
        C <- r$correlation[ids,ids,drop=FALSE]
        out$data <- data.frame(variable=rep(ids,times=length(ids)),panel=rep(ids,each=length(ids)),value=as.vector(C))
        out$metric <- "Signed Pearson correlation"
        out$membership <- r$membership
        out$notes <- paste("Ordered by complete linkage on 1 - absolute correlation; threshold",threshold,". Constants excluded; no automatic deletion.")
      }
    }
    if (nrow(out$data)>max_cells) .pca_stop("Plot exceeds max_cells.")
    return(out)
  }
  allowed <- if(scope=="axis") c("eigenvector","covariance_loading","correlation_loading","cos2","contribution_pct") else
    c("captured_variance","communality","subspace_contribution_pct","mean_axis_contribution_pct")
  if(is.null(metric)) metric <- if(scope=="axis") "contribution_pct" else "subspace_contribution_pct"
  if(!is.character(metric)||length(metric)!=1L||is.na(metric)||!metric %in% allowed) .pca_stop("Metric is incompatible with scope.")
  if(type=="eligibility" && !boot) .pca_stop("Eligibility requires bootstrap metric summaries.")
  if(type=="pareto" && !metric %in% c("contribution_pct","subspace_contribution_pct","mean_axis_contribution_pct")) .pca_stop("Pareto requires percent contributions.")
  if(boot) {
    a <- object[[scope]]; key <- if(scope=="axis") "component_index" else "k"
    required <- c("variable",key,"metric","estimate","lower","upper","sufficient","n_eligible","n_attempted","eligible_fraction_attempted")
    if(!is.data.frame(a)||!all(required %in% names(a))) .pca_stop("Invalid bootstrap metric table.")
    a <- a[a$metric==metric,,drop=FALSE]; idx <- .pca_vplot_indices(components,a[[key]])
    a <- a[a[[key]] %in% idx,,drop=FALSE]
    if(!nrow(a)||anyDuplicated(a[c("variable",key)])||anyNA(a$sufficient)||
       any(!is.finite(a$n_eligible)|!is.finite(a$n_attempted)|a$n_attempted<=0|a$n_eligible<0|a$n_eligible>a$n_attempted) ||
       any(!is.finite(a$eligible_fraction_attempted)) || any(abs(a$eligible_fraction_attempted-a$n_eligible/a$n_attempted)>1e-10)) .pca_stop("Invalid bootstrap keys or counts.")
    if(!is.logical(a$sufficient) || anyNA(a$variable) || any(!nzchar(a$variable)) ||
       any(!is.finite(a$estimate)) || any(a$sufficient & (!is.finite(a$lower)|!is.finite(a$upper)|a$lower>a$upper),na.rm=TRUE)) .pca_stop("Invalid bootstrap estimates or interval bounds.")
    a$lower[!a$sufficient] <- NA_real_; a$upper[!a$sufficient] <- NA_real_
    d <- data.frame(variable=a$variable,index=a[[key]],value=a$estimate,lower=a$lower,upper=a$upper,
      sufficient=a$sufficient,n_eligible=a$n_eligible,n_attempted=a$n_attempted,eligible_fraction=a$eligible_fraction_attempted)
    out$notes <- paste("Observed estimates; conditional pointwise percentile intervals (nominal",100*object$settings$conf,"%). Missing intervals indicate insufficient eligible draws; coverage not calibrated.")
    if(type=="heatmap") out$notes <- "Observed estimates only; grey cells indicate undefined metrics. Use dot or eligibility views for bootstrap diagnostics."
    if(type=="eligibility") {d$value <- d$eligible_fraction;out$notes <- "Eligible draws divided by all attempted draws; not an inferential probability."}
  } else {
    if(!inherits(object,"pca_fit")) .pca_stop("Expected classical PCA fit or bootstrap metric summaries.")
    idx <- .pca_vplot_indices(components,seq_len(object$ncomp))
    if(as.double(length(idx))*ncol(object$processed_data)>max_cells) .pca_stop("Plot exceeds max_cells.")
    if(scope=="axis") {
      a <- pca_variable_metrics(object,idx)$axis
      d <- data.frame(variable=a$variable,index=a$component_index,value=a[[metric]])
    } else d <- do.call(rbind,lapply(idx,function(k) {
      a <- pca_variable_metrics(object,seq_len(k))$variable
      data.frame(variable=a$variable,index=k,value=a[[metric]])
    }))
    d$lower <- d$upper <- NA_real_; d$sufficient <- NA
  }
  if(nrow(d)>max_cells) .pca_stop("Plot exceeds max_cells.")
  d$panel <- if(scope=="axis") paste0("PC",d$index) else ifelse(d$index==1,"PC1",paste0("PC1-PC",d$index))
  if(type=="pareto") {
    if(any(!is.finite(d$value)|d$value<0)) .pca_stop("Pareto requires finite nonnegative contributions.")
    d <- do.call(rbind,lapply(split(d,d$index),function(z) {
      if(abs(sum(z$value)-100)>1e-6) .pca_stop("Contribution totals must equal 100 percent.")
      z <- z[order(-z$value,seq_len(nrow(z))),,drop=FALSE]; z$position <- seq_len(nrow(z)); z$cumulative_pct <- cumsum(z$value); z
    }))
    out$notes <- "Observed contributions sorted within each panel; cumulative percentages are not bootstrap intervals."
  }
  d$panel <- factor(d$panel,levels=unique(if(scope=="axis")paste0("PC",idx) else ifelse(idx==1,"PC1",paste0("PC1-PC",idx))))
  rownames(d) <- NULL
  out$data <- d;out$metric <- if(type=="eligibility") "Eligible fraction of attempted draws" else metric;out$bootstrap <- boot
  out
}

#' Plot scientific variable contributions and uncertainty
#' @param object Input accepted by pca_variable_plot_data.
#' @param type Plot view.
#' @param ... Arguments to pca_variable_plot_data.
#' @param style Editorial style.
#' @return A ggplot object. Plot data are also available through pca_variable_plot_data.
#' @details Missing estimates and intervals are not zeros. Pareto displays observed contributions only.
#' @examples
#' if (requireNamespace("ggplot2", quietly=TRUE)) {
#'   f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
#'   pca_plot_variable(f,"dot")
#'   pca_plot_variable(f,"pareto",components=1)
#'   pca_plot_variable(f,"heatmap",metric="correlation_loading")
#' }
#'
#' # Original contributions plus conditional bootstrap intervals.
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
#'   a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
#'                                     nboot = 12, seed = 42))
#'   b <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)
#'   pca_plot_variable(b, "dot", metric = "contribution_pct")
#' }
#' @export
pca_plot_variable <- function(object,type=c("dot","heatmap","pareto","rank","redundancy","consensus","eligibility"),...,style=pca_plot_style()) {
  .pca_require("ggplot2","variable contribution graphics");style <- .pca_check_plot_style(style)
  type <- match.arg(type); d <- pca_variable_plot_data(object,type,...); a <- d$data
  ink <- if(style$palette=="grayscale") "#222222" else "#0072B2"
  accent <- if(style$palette=="grayscale") "#666666" else "#D55E00"
  a$variable <- factor(a$variable,levels=rev(unique(as.character(a$variable))))
  if(type %in% c("heatmap","redundancy","consensus","eligibility")) {
    if(type=="redundancy") a$panel <- factor(a$panel,levels=unique(a$panel))
    p <- ggplot2::ggplot(a,ggplot2::aes(x=panel,y=variable,fill=value))+ggplot2::geom_tile()
    if(style$palette=="grayscale") p <- p+ggplot2::scale_fill_gradient(low="#F5F5F5",high="#202020",na.value="#999999",limits=if(type=="redundancy")c(-1,1) else if(type=="eligibility"||d$metric %in% c("cos2","communality"))c(0,1) else NULL)
    else if(type=="redundancy" || d$metric %in% c("eigenvector","correlation_loading","covariance_loading"))
      p <- p+ggplot2::scale_fill_gradient2(low="#0072B2",mid="#FFFFFF",high="#D55E00",midpoint=0,na.value="#999999",limits=if(type=="redundancy")c(-1,1) else NULL)
    else p <- p+ggplot2::scale_fill_gradient(low="#F7FBFF",high="#005A8D",na.value="#999999",limits=if(type=="eligibility"||d$metric %in% c("cos2","communality"))c(0,1) else NULL)
    p <- p+ggplot2::labs(x=if(type=="redundancy")"Variable" else "Analysis",y="Variable",fill=d$metric)
  } else if(type=="pareto") {
    p <- ggplot2::ggplot(a,ggplot2::aes(x=position,y=value))+ggplot2::geom_col(fill=ink,width=.75)+
      ggplot2::geom_line(ggplot2::aes(y=cumulative_pct,group=1),colour=accent)+
      ggplot2::geom_point(ggplot2::aes(y=cumulative_pct),colour=accent,size=1.6)+
      ggplot2::facet_wrap(~panel,scales="free_x")+ggplot2::labs(x="Within-panel rank (see plot data for variable names)",y="Percent; line = cumulative percent")
    # Each panel has its own ranking; label every bar with its variable.
    p <- p+ggplot2::geom_text(ggplot2::aes(label=variable),angle=90,hjust=-.05,size=2.5)+ggplot2::scale_y_continuous(expand=ggplot2::expansion(mult=c(0,.18)))
  } else {
    p <- ggplot2::ggplot(a,ggplot2::aes(x=value,y=variable))
    if(isTRUE(d$bootstrap)) {
      z <- a[is.finite(a$lower)&is.finite(a$upper),,drop=FALSE]
      p <- p+ggplot2::geom_segment(data=z,ggplot2::aes(x=lower,xend=upper,yend=variable),colour=ink,linewidth=.6)+
        ggplot2::geom_point(ggplot2::aes(shape=sufficient),size=2.5,na.rm=TRUE)+ggplot2::scale_shape_manual(values=c("TRUE"=16,"FALSE"=1),name="Sufficient draws")
    } else p <- p+ggplot2::geom_point(size=2.5,na.rm=TRUE,colour=ink)
    p <- p+ggplot2::facet_wrap(~panel)+ggplot2::labs(x=d$metric,y="Variable")
  }
  p+ggplot2::labs(title=paste("PCA variables:",type),caption=d$notes)+.pca_editorial_theme(style)
}

#' Compare variable graphics in separate panels
#' @param objects Uniquely named list of fits or bootstrap summaries.
#' @param ... Common arguments to pca_plot_variable.
#' @param style Editorial style.
#' @param draw Draw panels on the current device.
#' @param ncol Number of panel columns.
#' @return Named list of ggplots, invisibly if draw is TRUE.
#' @details No matching of axes across fits. Different levels may represent different scientific targets.
#' @examples
#' if(requireNamespace("ggplot2",quietly=TRUE)) {
#'   a <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
#'   b <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
#'   pca_plot_variable_compare(list(scaled=a,raw=b))
#'   pca_plot_variable_compare(list(scaled=a,raw=b),type="heatmap",metric="cos2")
#'   pca_plot_variable_compare(list(scaled=a,raw=b),scope="subspace",components=2)
#' }
#' @export
pca_plot_variable_compare <- function(objects,...,style=pca_plot_style(),draw=FALSE,ncol=2L) {
  if(!is.list(objects)||length(objects)<2L||is.null(names(objects))||anyNA(names(objects))||any(!nzchar(names(objects)))||anyDuplicated(names(objects))) .pca_stop("objects must be a uniquely named list of at least two results.")
  if(!is.logical(draw)||length(draw)!=1L||is.na(draw)) .pca_stop("draw must be scalar logical.")
  ncol <- .pca_cluster_int(ncol,"ncol",1,length(objects))
  p <- lapply(seq_along(objects),function(i) pca_plot_variable(objects[[i]],...,style=style)+ggplot2::labs(title=names(objects)[i],subtitle="Independent geometry; axes not matched"))
  names(p) <- names(objects)
  if(!draw) return(p)
  grid::grid.newpage();grid::pushViewport(grid::viewport(layout=grid::grid.layout(ceiling(length(p)/ncol),ncol)))
  on.exit(grid::popViewport(),add=TRUE)
  for(i in seq_along(p)) print(p[[i]],vp=grid::viewport(layout.pos.row=(i-1L)%/%ncol+1L,layout.pos.col=(i-1L)%%ncol+1L))
  invisible(p)
}
