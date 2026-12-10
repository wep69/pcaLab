# Experimental score graphics: explicit roles, frozen geometry and keyed links.
utils::globalVariables(c("category", "role", "xend", "yend", "id"))
.pca_exp_plot_categories <- function(m, columns) {
  if (!length(columns)) return(rep("All observations", nrow(m)))
  if (!all(columns %in% names(m))) .pca_stop("Grouping columns missing from plotted metadata.")
  if (length(columns) == 1L) return(as.character(m[[columns]]))
  do.call(paste, c(lapply(columns, function(nm) paste0(nm, "=", encodeString(as.character(m[[nm]]), quote='"'))), sep = " | "))
}

.pca_exp_plot_rows <- function(tab, role, dims, columns, source, is_obs) {
  if (is.null(tab)) return(NULL)
  ids <- as.character(tab$observation_id)
  ix <- match(ids, source$design$metadata$observation_id)
  unit <- if (is_obs) as.character(source$design$unit_id[ix]) else rep(NA_character_, length(ids))
  time <- if (length(source$design$time)) tab[[source$design$time]] else rep(NA_real_, length(ids))
  if (is_obs && anyNA(ix)) .pca_stop("Observation identities do not match the design.")
  data.frame(id=ids, role=role, category=.pca_exp_plot_categories(tab, columns),
             unit=unit, time=time, cell=if (is_obs && ".pca_group_id" %in% names(tab))
               as.character(tab$.pca_group_id) else if (!is_obs) ids else rep(NA_character_, length(ids)),
             x=tab[[paste0("PC",dims[1L])]], y=tab[[paste0("PC",dims[2L])]],
             stringsAsFactors=FALSE)
}

.pca_exp_plot_segments <- function(a, b, kind) {
  data.frame(id=a$id, target_id=b$id, x=a$x, y=a$y, xend=b$x, yend=b$y,
             kind=rep(kind,nrow(a)), stringsAsFactors=FALSE)
}

.pca_exp_plot_regions <- function(rows, region, mass, tol = sqrt(.Machine$double.eps)) {
  out <- list(); audit <- list()
  for (g in unique(as.character(rows$category))) {
    z <- as.matrix(rows[rows$category == g,c("x","y"),drop=FALSE]); n <- nrow(z)
    d <- if(n >= 3L) svd(sweep(z,2L,colMeans(z),"-"),nu=0L,nv=0L)$d else c(0,0)
    ok <- n >= 3L && d[1L] > 0 && d[2L] > tol*d[1L]
    audit[[length(audit)+1L]] <- data.frame(category=g,n=n,status=if(ok) "available" else "insufficient_2d_rank")
    if (!ok) next
    if (region == "hull") {
      i <- grDevices::chull(z); xy <- z[c(i,i[1L]),,drop=FALSE]
    } else {
      e <- eigen(stats::cov(z), symmetric=TRUE)
      angle <- seq(0,2*pi,length.out=101L)
      xy <- sweep(cbind(cos(angle),sin(angle)) %*% diag(sqrt(pmax(e$values,0)*stats::qchisq(mass,2))) %*% t(e$vectors),2L,colMeans(z),"+")
    }
    out[[length(out)+1L]] <- data.frame(category=g,x=xy[,1L],y=xy[,2L])
  }
  list(paths=if(length(out)) do.call(rbind,out) else NULL,
       audit=if(length(audit)) do.call(rbind,audit) else NULL)
}

#' Prepare experimental score graphics on one frozen PCA geometry
#' @param fit A classical experimental PCA fit.
#' @param dims Two distinct retained component indices.
#' @param view Active rows, combined observations and profiles, observations only, or profiles only.
#' @param profile Original-scale projected mean (or fitted adjusted profile), or centroid of projected scores.
#' @param group Optional treatment/time column names; NULL uses all treatment factors. Empty vector pools categories.
#' @param weights,unit_policy Aggregation settings for supplementary profiles of individual fits.
#' @param links Draw observation-to-profile segments in combined view.
#' @param trajectory Connect observed rows within unit in time order; duplicate unit/time rows are rejected.
#' @param region None, convex hull, or descriptive covariance ellipse of displayed observations.
#' @param mass Nominal Gaussian content for covariance ellipse, not a confidence level.
#' @return Keyed plot data, segments, region paths and diagnostics, axis labels and geometry metadata.
#' @details No refitting. Raw supplementary observations are not adjusted residuals.
#' Ellipses describe row dispersion, not uncertainty of treatment means. Time gaps are joined by straight segments.
#' @examples
#' d <- pca_data(iris[, 1:4], metadata = data.frame(
#'   observation_id = rownames(iris), trt = iris$Species))
#' g <- pca_design(d, "trt")
#' i <- pca_experiment(d, g, ncomp = 2)
#' m <- pca_experiment(d, g, level = "means", ncomp = 2)
#' pca_experiment_plot_data(i, region = "hull")$region_audit
#' pca_experiment_plot_data(m, view = "combined", links = TRUE)$links
#' pca_experiment_plot_data(i, view = "profiles", profile = "score_centroid")$points
#' @export
pca_experiment_plot_data <- function(fit, dims=c(1L,2L),
    view=c("active","combined","observations","profiles"),
    profile=c("projected_mean","score_centroid"), group=NULL, weights=NULL,
    unit_policy=c("error","equal_units","equal_rows"), links=FALSE,
    trajectory=FALSE, region=c("none","hull","ellipse"), mass=.95) {
  s <- .pca_level_source(fit)
  view <- match.arg(view); profile <- match.arg(profile); unit_policy <- match.arg(unit_policy); region <- match.arg(region)
  if (!is.numeric(dims) || is.complex(dims) || length(dims)!=2L || any(!is.finite(dims)) ||
      any(dims!=floor(dims)) || any(dims<1 | dims>fit$ncomp) || anyDuplicated(dims))
    .pca_stop("dims must contain two distinct retained component indices.")
  dims <- as.integer(dims)
  for (flag in list(links,trajectory)) if (!is.logical(flag) || length(flag)!=1L || is.na(flag)) .pca_stop("links and trajectory must be scalar logical values.")
  if (!is.numeric(mass) || is.complex(mass) || length(mass)!=1L || !is.finite(mass) || mass<=0 || mass>=1) .pca_stop("mass must lie between zero and one.")
  if (is.null(group)) group <- s$design$treatment
  if (!is.character(group) || anyNA(group) || anyDuplicated(group) || !all(group %in% c(s$design$treatment,s$design$time))) .pca_stop("group must contain treatment/time column names.")
  if (links && view!="combined") .pca_stop("links require view='combined'.")
  individual <- s$level=="individual"
  need_profiles <- view %in% c("combined","profiles") || (view=="active" && !individual)
  need_obs <- view %in% c("combined","observations") || (view=="active" && individual)
  if ((!individual || !need_profiles) && (!is.null(weights) || unit_policy!="error")) .pca_stop("weights and unit_policy apply only to supplementary profiles of individual fits.")
  if (!need_profiles && profile!="projected_mean") .pca_stop("profile choice requires displayed profiles.")
  if (view=="active" && profile!="projected_mean") .pca_stop("Active view cannot substitute a supplementary centroid.")
  if (!need_obs && (trajectory || region!="none")) .pca_stop("Trajectories and regions require observations.")
  if (s$level=="adjusted_means" && profile=="score_centroid") .pca_stop("Adjusted fits have no adjusted score centroid; use fitted adjusted profiles.")
  obs <- prof <- NULL
  if (individual && !need_profiles) {
    obs <- pca_experiment_scores(fit)
  } else if (!individual && view=="active") {
    prof <- pca_experiment_scores(fit)
  } else {
    pr <- if(individual) pca_project_centroids(fit,weights=weights,unit_policy=unit_policy,ncomp=max(dims)) else pca_project_replicates(fit,ncomp=max(dims))
    if (need_obs) obs <- pr$observations
    if (need_profiles) prof <- if(profile=="score_centroid") pr$score_centroids else pr$profiles
  }
  obs_role <- if(individual) "Active observations" else "Supplementary observations"
  prof_role <- if(profile=="score_centroid") "Supplementary score centroids" else if(individual) "Supplementary projected means" else if(s$level=="adjusted_means") "Active adjusted profiles" else "Active mean profiles"
  o <- .pca_exp_plot_rows(obs,obs_role,dims,group,s,TRUE)
  p <- .pca_exp_plot_rows(prof,prof_role,dims,group,s,FALSE)
  rows <- rbind(o,p)
  if (!nrow(rows) || any(!is.finite(rows$x)) || any(!is.finite(rows$y))) .pca_stop("Invalid plotted score coordinates.")
  categories <- unique(.pca_exp_plot_categories(s$data$metadata,group))
  rows$category <- factor(rows$category,levels=categories)
  if (anyNA(rows$category)) .pca_stop("Plotted categories differ from source categories.")
  link_data <- trajectory_data <- NULL
  if (links) {
    i <- match(o$cell,p$id)
    if (anyNA(i)) .pca_stop("Missing profile membership for links.")
    link_data <- .pca_exp_plot_segments(o,p[i,,drop=FALSE],"observation_to_profile")
  }
  if (trajectory) {
    if (!length(s$design$time) || !length(s$design$unit)) .pca_stop("Trajectories require declared time and unit.")
    if (anyDuplicated(data.frame(unit=o$unit,time=o$time))) .pca_stop("Duplicate unit/time rows: define unique occasions before drawing trajectories.")
    segments <- lapply(split(seq_len(nrow(o)),o$unit),function(i) {
      if(length(i)<2L) return(NULL)
      i <- i[order(o$time[i])]; .pca_exp_plot_segments(o[utils::head(i,-1L),,drop=FALSE],o[utils::tail(i,-1L),,drop=FALSE],"time_forward")
    })
    trajectory_data <- do.call(rbind,segments)
  }
  rr <- if(region=="none") list(paths=NULL,audit=NULL) else .pca_exp_plot_regions(o,region,mass)
  notes <- c(if(!individual && need_obs) "Raw observations projected into frozen profile axes; not adjusted residuals.",
             if(profile=="score_centroid") "Centroids of projected scores (not projection of original-scale means).",
             if(region=="ellipse") "Descriptive covariance ellipses; not confidence regions.",
             if(region=="hull") "Convex hulls of observed rows.",
             if(trajectory) "Segments connect observed occasions within unit; gaps are not interpolated data.",
             if(!is.null(rr$audit) && any(rr$audit$status!="available")) "Some categories lack 2D rank for regions; see region audit.")
  structure(list(points=rows,links=link_data,trajectories=trajectory_data,regions=rr$paths,region_audit=rr$audit,
                 categories=categories,group=group,dims=dims,axis_labels=vapply(dims,function(i) .pca_pc_label(fit,i),character(1)),
                 level=s$level,view=view,profile=profile,geometry=if(individual) "frozen_individual_axes" else "frozen_mean_profile_axes",
                 region=region,mass=mass,notes=notes,inference="not_assessed"),class="pca_experiment_plot_data")
}

#' Plot experimental scores, means and repetitions
#' @param fit Experimental PCA fit.
#' @param ... Arguments passed to pca_experiment_plot_data.
#' @param style Local editorial style.
#' @param labels Label no points, profiles, or all points.
#' @return A ggplot object. Colour identifies category, shape identifies point role.
#' @examples
#' d <- pca_data(iris[, 1:4], metadata = data.frame(
#'   observation_id = rownames(iris), trt = iris$Species))
#' g <- pca_design(d, "trt")
#' i <- pca_experiment(d, g, ncomp = 2)
#' m <- pca_experiment(d, g, level = "means", ncomp = 2)
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   pca_plot_experiment(i, region = "ellipse")
#'   pca_plot_experiment(m, view = "combined", links = TRUE, labels = "profiles")
#'   pca_plot_experiment(i, view = "profiles", style = pca_plot_style("single_column"))
#' }
#' @export
pca_plot_experiment <- function(fit,...,style=pca_plot_style(),labels=c("none","profiles","all")) {
  .pca_require("ggplot2","experimental score graphics")
  style <- .pca_check_plot_style(style); labels <- match.arg(labels)
  d <- pca_experiment_plot_data(fit,...)
  pts <- d$points; obs <- pts[grepl("observations$",pts$role),,drop=FALSE]; prof <- pts[!grepl("observations$",pts$role),,drop=FALSE]
  p <- ggplot2::ggplot() + ggplot2::geom_hline(yintercept=0,colour="#CCCCCC",linewidth=.3) + ggplot2::geom_vline(xintercept=0,colour="#CCCCCC",linewidth=.3)
  if (!is.null(d$regions)) p <- p + ggplot2::geom_path(data=d$regions,ggplot2::aes(x=x,y=y,colour=category,group=category),linewidth=.5,linetype=2)
  if (!is.null(d$links)) p <- p + ggplot2::geom_segment(data=d$links,ggplot2::aes(x=x,y=y,xend=xend,yend=yend),colour="#888888",alpha=.45,linewidth=.3)
  if (!is.null(d$trajectories)) p <- p + ggplot2::geom_segment(data=d$trajectories,ggplot2::aes(x=x,y=y,xend=xend,yend=yend),colour="#555555",linewidth=.4,arrow=grid::arrow(length=grid::unit(1.5,"mm")))
  if(nrow(obs)) p <- p + ggplot2::geom_point(data=obs,ggplot2::aes(x=x,y=y,colour=category,shape=role),size=1.9,alpha=.7)
  if(nrow(prof)) p <- p + ggplot2::geom_point(data=prof,ggplot2::aes(x=x,y=y,colour=category,shape=role),size=3.4,stroke=1.2)
  lab <- if(labels=="all") pts else if(labels=="profiles") prof else NULL
  if(!is.null(lab) && nrow(lab)) p <- p + ggplot2::geom_text(data=lab,ggplot2::aes(x=x,y=y,label=id,colour=category),size=style$base_size*25.4/72.27,vjust=-.8,check_overlap=TRUE,show.legend=FALSE)
  shapes <- stats::setNames(ifelse(grepl("observations$",unique(pts$role)),16L,5L),unique(pts$role))
  p + ggplot2::scale_colour_manual(values=pca_plot_palette(d$categories,style$palette),limits=d$categories) +
    ggplot2::scale_shape_manual(values=shapes) + ggplot2::coord_equal() +
    ggplot2::labs(title=paste("Experimental PCA:",d$level),x=d$axis_labels[1L],y=d$axis_labels[2L],colour="Category",shape="Point role",caption=paste(d$notes,collapse=" ")) + .pca_editorial_theme(style)
}

#' Compare experimental PCA score plots in separate coordinate systems
#' @param fits Uniquely named list of experimental fits sharing identical source contracts.
#' @param ... Arguments passed to pca_plot_experiment (same for all fits).
#' @param style Local editorial style.
#' @param draw Draw a grid of panels on the current graphics device.
#' @param ncol Number of panel columns when drawing.
#' @return Named list of ggplot panels, invisibly when draw=TRUE.
#' @details Panels retain their own axes, signs and explained-variance denominators.
#' They are not aligned or superimposed. Use pca_compare_levels for numerical comparisons.
#' @examples
#' d <- pca_data(iris[, 1:4], metadata = data.frame(
#'   observation_id = rownames(iris), trt = iris$Species))
#' g <- pca_design(d, "trt")
#' i <- pca_experiment(d, g, ncomp = 2)
#' m <- pca_experiment(d, g, level = "means", ncomp = 2)
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   pca_plot_experiment_compare(list(individual = i, means = m))
#'   pca_plot_experiment_compare(list(individual = i, means = m), view = "combined")
#'   pca_plot_experiment_compare(list(individual = i, means = m), dims = c(2, 1),
#'     style = pca_plot_style(palette = "grayscale"))
#' }
#' @export
pca_plot_experiment_compare <- function(fits,...,style=pca_plot_style(),draw=FALSE,ncol=2L) {
  if(!is.list(fits) || length(fits)<2L || is.null(names(fits)) || anyNA(names(fits)) || any(!nzchar(trimws(names(fits)))) || anyDuplicated(names(fits))) .pca_stop("fits must be a uniquely named list of at least two fits.")
  if(!is.logical(draw) || length(draw)!=1L || is.na(draw)) .pca_stop("draw must be scalar logical.")
  if(!is.numeric(ncol) || is.complex(ncol) || length(ncol)!=1L || !is.finite(ncol) || ncol<1 || ncol!=floor(ncol) || ncol>length(fits)) .pca_stop("ncol must be an integer within the number of panels.")
  s <- lapply(fits,.pca_level_source)
  if(!all(vapply(s,function(z) identical(z$data,s[[1L]]$data) && identical(z$design,s[[1L]]$design),logical(1)))) .pca_stop("Fits must share identical source contracts.")
  panels <- lapply(seq_along(fits),function(i) pca_plot_experiment(fits[[i]],...,style=style)+ggplot2::labs(title=paste(names(fits)[i],"|",s[[i]]$level)))
  names(panels) <- names(fits)
  if(!draw) return(panels)
  grid::grid.newpage(); grid::pushViewport(grid::viewport(layout=grid::grid.layout(ceiling(length(fits)/ncol),ncol)))
  on.exit(grid::popViewport(),add=TRUE)
  for(i in seq_along(panels)) print(panels[[i]],vp=grid::viewport(layout.pos.row=(i-1L)%/%ncol+1L,layout.pos.col=(i-1L)%%ncol+1L))
  invisible(panels)
}
