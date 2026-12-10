utils::globalVariables(c("variable", "panel", "value", "cutoff", "selected", "sufficient", "lower", "upper", "threshold", "curve", "status"))

#' Prepare graphical data for the Ovalles-Collins criterion
#' @param object Classical correlation PCA fit or pca_boot_oc result.
#' @param type Graphical view.
#' @param components Retained axis indices; joint bootstrap summaries require all original axes.
#' @param cutoff Single threshold for fixed-cutoff views; bootstrap grid must contain it.
#' @param metric Scale for threshold plots.
#' @param scope Axis or joint variable view.
#' @param rule Joint selection rule (any or all axes).
#' @param step Grid increment for deterministic sensitivity.
#' @param max_cells Maximum output rows.
#' @return List of plot-ready data, threshold lines, metric and interpretation notes.
#' @details No refitting. Bootstrap intervals for threshold and margin are conditional;
#'   selection frequency is not a p-value. Missing and insufficient results are distinguished.
#' @examples
#' f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
#' pca_oc_plot_data(f,"threshold",metric="contribution_pct")
#' pca_oc_plot_data(f,"persistence",scope="variable")
#' pca_oc_plot_data(f,"trajectory",step=.05)
#'
#' # Bootstrap support and selection frequency; tiny B is only a smoke example.
#' f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
#' a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
#'                                   nboot = 12, seed = 42))
#' o <- pca_boot_oc(a, cutoffs = c(.50, .60, .70), min_valid = 2, min_fraction = 0)
#' pca_oc_plot_data(o, "frequency")
#' pca_oc_plot_data(o, "eligibility", cutoff = .60)
#' @export
pca_oc_plot_data <- function(object,type=c("threshold","margin","selection","persistence","trajectory","frequency","eligibility","count"),
  components=NULL,cutoff=.50,metric=c("abs_eigenvector","contribution_pct","abs_correlation"),
  scope=c("axis","variable"),rule=c("any","all"),step=.01,max_cells=250000L) {
  type <- match.arg(type); metric <- match.arg(metric); scope <- match.arg(scope); rule <- match.arg(rule)
  if(!is.numeric(cutoff)||is.complex(cutoff)||length(cutoff)!=1L||!is.finite(cutoff)||cutoff<.5||cutoff>.7) .pca_stop("cutoff must be between 0.50 and 0.70.")
  if(!is.numeric(max_cells)||is.complex(max_cells)||length(max_cells)!=1L||!is.finite(max_cells)||max_cells<1||max_cells!=floor(max_cells)) .pca_stop("max_cells must be a positive integer.")
  boot <- inherits(object,"pca_boot_oc")
  if(!boot && !inherits(object,"pca_fit")) .pca_stop("object must be a correlation PCA fit or pca_boot_oc result.")
  if(scope=="variable" && type %in% c("threshold","margin")) .pca_stop("Threshold and margin views require axis scope.")
  if(boot && type %in% c("persistence","count")) .pca_stop("Persistence and count are deterministic views; use a fit.")
  if(!boot && type %in% c("frequency","eligibility")) .pca_stop("Frequency and eligibility require pca_boot_oc results.")
  idx <- .pca_vplot_indices(components,if(boot) object$settings$components else seq_len(object$ncomp))
  if(boot && scope=="variable" && !identical(as.integer(idx),as.integer(object$settings$components))) .pca_stop("Joint bootstrap summaries require all original components; recompute pca_boot_oc for a subset.")
  fixed <- type %in% c("threshold","margin","selection","eligibility")
  notes <- "Original strict Ovalles-Collins rule; descriptive selection, not significance."
  threshold_lines <- NULL
  if(boot) {
    a <- object[[scope]]
    key <- if(scope=="axis") c("variable","component_index","cutoff") else c("variable","rule","cutoff")
    req <- c(key,"observed_selected","selection_frequency","n_selected","n_eligible","n_attempted","sufficient","eligible_fraction_attempted")
    if(scope=="axis") req <- c(req,"observed_margin","observed_threshold","threshold_lower","threshold_upper","margin_lower","margin_upper")
    if(!is.data.frame(a)||!all(req %in% names(a))||anyDuplicated(a[key])||anyNA(a$observed_selected)||anyNA(a$sufficient)||
       any(!is.finite(a$cutoff)|a$cutoff<.5|a$cutoff>.7)||any(!is.finite(a$n_attempted)|!is.finite(a$n_eligible)|!is.finite(a$n_selected)|a$n_attempted<=0|a$n_eligible<0|a$n_eligible>a$n_attempted|a$n_selected<0|a$n_selected>a$n_eligible)) .pca_stop("Invalid bootstrap OC table.")
    positive <- a$n_eligible>0
    if(any(!is.finite(a$eligible_fraction_attempted))||any(abs(a$eligible_fraction_attempted-a$n_eligible/a$n_attempted)>1e-10)||
       any(!is.finite(a$selection_frequency[positive]))||any(abs(a$selection_frequency[positive]-a$n_selected[positive]/a$n_eligible[positive])>1e-10)||any(!is.na(a$selection_frequency[!positive]))) .pca_stop("Invalid bootstrap OC denominators.")
    a <- if(scope=="axis") a[a$component_index %in% idx,,drop=FALSE] else a[a$rule==rule,,drop=FALSE]
    if(fixed) {
      if(!cutoff %in% object$grid) .pca_stop("cutoff not stored in bootstrap grid; recompute pca_boot_oc with that cutoff.")
      a <- a[a$cutoff==cutoff,,drop=FALSE]
    }
    if(!nrow(a)) .pca_stop("No matching bootstrap OC rows.")
    d <- data.frame(variable=a$variable,panel=if(scope=="axis")paste0("PC",a$component_index) else paste("Joint",rule),cutoff=a$cutoff,
      selected=a$observed_selected,sufficient=a$sufficient,n_eligible=a$n_eligible,n_attempted=a$n_attempted,n_selected=a$n_selected,
      frequency=a$selection_frequency,eligible_fraction=a$eligible_fraction_attempted,stringsAsFactors=FALSE)
    notes <- "Bootstrap frequencies conditional on eligible attempts; not p-values. Open symbols indicate insufficient support; gray cells with crosses indicate unavailable results."
  } else {
    if(fixed) {
      a <- pca_ovalles_collins(object,idx,cutoff)$axis
      if(scope=="variable") {
        a <- do.call(rbind,lapply(split(a,a$variable),function(z) data.frame(variable=z$variable[1L],cutoff=cutoff,selected=if(rule=="any")any(z$selected) else all(z$selected))))
      }
      d <- data.frame(variable=a$variable,panel=if(scope=="axis")paste0("PC",a$component_index) else paste("Joint",rule),cutoff=cutoff,selected=a$selected,stringsAsFactors=FALSE)
    } else {
      s <- pca_oc_sensitivity(object,idx,step=step)
      if(type=="persistence") {
        a <- s[[scope]]
        d <- data.frame(variable=a$variable,panel=if(scope=="axis")paste0("PC",a$component_index) else paste("Joint",rule),
          value=if(scope=="variable"&&rule=="all")a$all_axes_interval_fraction else a$interval_fraction)
        if(nrow(d)>max_cells) .pca_stop("Plot exceeds max_cells.")
        if(scope=="axis") d$panel <- factor(d$panel,levels=paste0("PC",idx))
        return(list(data=d,type=type,metric="Continuous interval fraction",notes="Fraction of cutoff interval; not a bootstrap probability.",bootstrap=FALSE,thresholds=NULL))
      }
      a <- s$trajectory
      if(scope=="variable") {
        a <- stats::aggregate(selected~variable+cutoff,data=a,FUN=if(rule=="any")any else all)
      }
      d <- data.frame(variable=a$variable,panel=if(scope=="axis")paste0("PC",a$component_index) else paste("Joint",rule),cutoff=a$cutoff,selected=a$selected,stringsAsFactors=FALSE)
    }
    d$sufficient <- NA
  }
  if(nrow(d)>max_cells) .pca_stop("Plot exceeds max_cells.")
  d$lower <- d$upper <- NA_real_
  label <- "Original selection (0 = no, 1 = yes)"
  if(boot && type=="selection") notes <- "Tiles show original selection, not bootstrap frequency; open symbols indicate insufficient bootstrap support."
  if(type=="threshold") {
    # Existing bootstrap summaries store the original threshold and correlation margin.
    # Recover absolute v algebraically; decisions remain the stored strict decisions.
    th <- if(boot) a$observed_threshold else a$eigenvector_threshold
    if(any(!is.finite(th)|th<=0)) .pca_stop("Invalid original threshold.")
    rho <- if(boot) a$observed_margin+cutoff else abs(a$correlation_loading)
    if(any(!is.finite(rho)|rho< -1e-8|rho>1+1e-8)) .pca_stop("Invalid original correlation magnitude.")
    v <- if(boot) pmax(0,rho)*th/cutoff else abs(a$eigenvector)
    transform <- switch(metric,abs_eigenvector=function(x)x,contribution_pct=function(x)100*x^2,abs_correlation=function(x)rep(cutoff,length(x)))
    d$value <- switch(metric,abs_eigenvector=v,contribution_pct=100*v^2,abs_correlation=rho)
    d$threshold <- transform(th)
    if(boot && metric!="abs_correlation") {
      d$lower <- transform(a$threshold_lower); d$upper <- transform(a$threshold_upper)
      d$lower[!d$sufficient] <- d$upper[!d$sufficient] <- NA_real_
    }
    threshold_lines <- unique(d[c("panel","threshold","lower","upper")])
    if(anyDuplicated(threshold_lines$panel)) .pca_stop("Inconsistent thresholds within an axis.")
    label <- switch(metric,abs_eigenvector="Absolute eigenvector coefficient",contribution_pct="Contribution (%)",abs_correlation="Absolute correlation loading")
    notes <- paste("Points are original values; dashed line is original threshold.",if(boot&&metric!="abs_correlation") "Shaded region: conditional percentile interval for threshold, not variable contribution." else if(metric=="abs_correlation") "Correlation cutoff is fixed by definition." else "No bootstrap interval requested.",if(boot) "Open symbols indicate insufficient support." else "")
  } else if(type=="margin") {
    d$value <- if(boot) a$observed_margin else a$correlation_margin
    if(boot) {d$lower <- a$margin_lower; d$upper <- a$margin_upper; d$lower[!d$sufficient] <- d$upper[!d$sufficient] <- NA_real_}
    label <- "Absolute correlation loading minus cutoff"
    notes <- "Original margin; zero is the strict decision boundary. Bootstrap intervals, if available, are conditional percentile intervals for margins. Open symbols indicate insufficient support."
  } else if(type=="frequency" || (type=="trajectory" && boot)) {
    d$value <- d$frequency; label <- "Selection frequency (conditional)"
  } else if(type=="eligibility") {
    d$value <- d$eligible_fraction; label <- "Eligible fraction of attempted draws"
  } else if(type=="count") {
    d <- stats::aggregate(selected~panel+cutoff,data=d,FUN=sum); d$value <- d$selected; label <- "Number of selected variables"
  } else d$value <- as.integer(d$selected)
  if(type!="count") d$status <- ifelse(is.na(d$value),"Unavailable",ifelse(!is.na(d$sufficient)&!d$sufficient,"Insufficient","Available"))
  if(scope=="axis") d$panel <- factor(d$panel,levels=paste0("PC",idx))
  if(!is.null(threshold_lines)) threshold_lines$panel <- factor(threshold_lines$panel,levels=levels(d$panel))
  rownames(d) <- NULL
  list(data=d,type=type,metric=label,notes=notes,bootstrap=boot,thresholds=threshold_lines)
}

#' Plot Ovalles-Collins selection and bootstrap sensitivity
#' @param object Input accepted by pca_oc_plot_data.
#' @param type Graphical view.
#' @param ... Arguments passed to pca_oc_plot_data.
#' @param style Editorial style.
#' @return A ggplot object.
#' @examples
#' if(requireNamespace("ggplot2",quietly=TRUE)) {
#'   f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
#'   pca_plot_oc(f,"threshold",cutoff=.6)
#'   pca_plot_oc(f,"trajectory")
#'   pca_plot_oc(f,"persistence")
#' }
#'
#' # Conditional selection frequency, not a p-value or posterior probability.
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
#'   a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
#'                                     nboot = 12, seed = 42))
#'   o <- pca_boot_oc(a, cutoffs = c(.50, .60, .70), min_valid = 2, min_fraction = 0)
#'   pca_plot_oc(o, "frequency")
#' }
#' @export
pca_plot_oc <- function(object,type=c("threshold","margin","selection","persistence","trajectory","frequency","eligibility","count"),...,style=pca_plot_style()) {
  .pca_require("ggplot2","Ovalles-Collins graphics"); style <- .pca_check_plot_style(style)
  type <- match.arg(type); z <- pca_oc_plot_data(object,type,...); a <- z$data
  ink <- if(style$palette=="grayscale") "#222222" else "#0072B2"
  accent <- if(style$palette=="grayscale") "#666666" else "#D55E00"
  if(type!="count") a$variable <- factor(a$variable,levels=rev(unique(a$variable)))
  if(type %in% c("threshold","margin")) {
    p <- ggplot2::ggplot(a,ggplot2::aes(x=value,y=variable))
    if(type=="threshold") {
      t <- z$thresholds; b <- t[is.finite(t$lower)&is.finite(t$upper),,drop=FALSE]
      p <- p+ggplot2::geom_rect(data=b,ggplot2::aes(xmin=lower,xmax=upper,ymin=-Inf,ymax=Inf),inherit.aes=FALSE,fill=accent,alpha=.13)+
        ggplot2::geom_vline(data=t,ggplot2::aes(xintercept=threshold),linetype=2,colour=accent)
    } else {
      b <- a[is.finite(a$lower)&is.finite(a$upper),,drop=FALSE]
      p <- p+ggplot2::geom_vline(xintercept=0,linetype=2,colour=accent)+ggplot2::geom_segment(data=b,ggplot2::aes(x=lower,xend=upper,yend=variable),colour=ink)
    }
    p <- p+ggplot2::geom_point(ggplot2::aes(colour=selected,shape=status),size=2.6)+ggplot2::scale_colour_manual(values=c("TRUE"=ink,"FALSE"=accent),name="Original selection")+
      ggplot2::scale_shape_manual(values=c(Available=16,Insufficient=1,Unavailable=4),name="Support")+ggplot2::facet_wrap(~panel,scales="free_x")+ggplot2::labs(x=z$metric,y="Variable")
  } else if(type %in% c("trajectory","count")) {
    if(type=="count") p <- ggplot2::ggplot(a,ggplot2::aes(x=cutoff,y=value))+ggplot2::geom_step(colour=ink)+ggplot2::geom_point(colour=ink,size=1.3)
    else {
      # Facet by variable and axis instead of relying on many categorical colours.
      p <- ggplot2::ggplot(a,ggplot2::aes(x=cutoff,y=value,group=1))+ggplot2::geom_step(colour=ink,na.rm=TRUE)+
        ggplot2::geom_point(ggplot2::aes(shape=status),colour=ink,size=1.4,na.rm=TRUE)+ggplot2::scale_shape_manual(values=c(Available=16,Insufficient=1,Unavailable=4),name="Support")+
        ggplot2::facet_grid(variable~panel)+ggplot2::scale_y_continuous(limits=c(0,1))
    }
    if(type=="count") p <- p+ggplot2::facet_wrap(~panel)
    p <- p+ggplot2::labs(x="Cutoff",y=z$metric)
  } else {
    a$curve <- if(type=="frequency") factor(match(a$cutoff,sort(unique(a$cutoff))),levels=seq_along(sort(unique(a$cutoff))),labels={g <- sort(unique(a$cutoff)); lab <- sprintf("%.10g",g); if(anyDuplicated(lab)) sprintf("%.17g",g) else lab}) else a$panel
    p <- ggplot2::ggplot(a,ggplot2::aes(x=curve,y=variable,fill=value))+ggplot2::geom_tile(colour=style$background,linewidth=.15)+
      ggplot2::scale_fill_gradient(low=if(style$palette=="grayscale")"#FFFFFF" else "#F7FBFF",high=ink,limits=c(0,1),na.value="#999999",name=z$metric)
    if(type=="frequency") p <- p+ggplot2::facet_wrap(~panel)
    if(z$bootstrap) p <- p+ggplot2::geom_point(data=a[!a$sufficient & is.finite(a$value),,drop=FALSE],shape=1,size=1.7,colour=accent)+
      ggplot2::geom_point(data=a[!is.finite(a$value),,drop=FALSE],shape=4,size=1.7,colour="#333333")
    p <- p+ggplot2::labs(x=if(type=="frequency")"Cutoff" else "Component / rule",y="Variable")
  }
  p <- p+ggplot2::labs(title=paste("Ovalles-Collins:",type),caption=z$notes)+.pca_editorial_theme(style)
  if(type=="frequency") p <- p+ggplot2::theme(axis.text.x=ggplot2::element_text(angle=90,hjust=1))
  p
}

#' Compare Ovalles-Collins graphics in independent panels
#' @param objects Uniquely named list of fits or bootstrap summaries.
#' @param ... Common arguments to pca_plot_oc.
#' @param style Editorial style.
#' @param draw Draw the panels on the current graphics device.
#' @param ncol Number of columns.
#' @return Named list of ggplot objects, invisibly if draw is TRUE.
#' @examples
#' if(requireNamespace("ggplot2",quietly=TRUE)) {
#'   f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
#'   g <- pca_fit(iris[1:100,1:4],scale=TRUE,ncomp=2)
#'   pca_plot_oc_compare(list(full=f,subset=g))
#'   pca_plot_oc_compare(list(full=f,subset=g),type="margin")
#'   pca_plot_oc_compare(list(full=f,subset=g),type="persistence")
#' }
#' @export
pca_plot_oc_compare <- function(objects,...,style=pca_plot_style(),draw=FALSE,ncol=2L) {
  if(!is.list(objects)||length(objects)<2L||is.null(names(objects))||anyNA(names(objects))||any(!nzchar(names(objects)))||anyDuplicated(names(objects))) .pca_stop("objects must be a uniquely named list of at least two results.")
  if(!is.logical(draw)||length(draw)!=1L||is.na(draw)) .pca_stop("draw must be scalar logical.")
  ncol <- .pca_cluster_int(ncol,"ncol",1,length(objects))
  p <- lapply(seq_along(objects),function(i) pca_plot_oc(objects[[i]],...,style=style)+ggplot2::labs(title=names(objects)[i],subtitle="Independent geometry; axes not matched"))
  names(p) <- names(objects)
  if(!draw) return(p)
  grid::grid.newpage();grid::pushViewport(grid::viewport(layout=grid::grid.layout(ceiling(length(p)/ncol),ncol)))
  on.exit(grid::popViewport(),add=TRUE)
  for(i in seq_along(p)) print(p[[i]],vp=grid::viewport(layout.pos.row=(i-1L)%/%ncol+1L,layout.pos.col=(i-1L)%%ncol+1L))
  invisible(p)
}
