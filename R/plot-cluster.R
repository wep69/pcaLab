# Graphics of stored cluster results. No fitting or label alignment.
utils::globalVariables(c("cluster_label", "row_id", "column_id", "position", "component_label", "candidate", "metric_label", "attempt", "series", "gap_se", "n_eligible"))
.pca_cluster_plot_rows <- function(cl) {
  if (!inherits(cl,"pca_cluster")) .pca_stop("Expected a pca_cluster object.")
  sc <- .pca_cluster_matrix(cl$scores); ids <- rownames(sc); g <- cl$cluster
  if (!identical(as.character(cl$observation_id),ids) || !is.numeric(g) || is.complex(g) || length(g)!=nrow(sc) || any(!is.finite(g) | g<0 | g!=floor(g))) .pca_stop("Invalid cluster row identities or labels.")
  lev <- c(if(any(g>0)) paste("Cluster",sort(unique(g[g>0]))),if(any(g==0)) "Noise")
  list(sc=sc,ids=ids,g=g,labels=factor(ifelse(g==0,"Noise",paste("Cluster",g)),levels=lev),levels=lev)
}
.pca_cluster_plot_tree <- function(tree, ids) {
  if (!inherits(tree,"hclust") || !identical(sort(tree$labels),sort(ids)) || anyDuplicated(tree$labels) || !identical(sort(tree$order),seq_along(ids))) .pca_stop("Missing or incompatible hierarchical tree.")
  n <- length(ids); xp <- numeric(n); xp[tree$order] <- seq_len(n)
  mx <- my <- numeric(n-1L); seg <- vector("list",n-1L)
  for(i in seq_len(n-1L)) {
    child <- tree$merge[i,]; xx <- yy <- numeric(2L)
    for(j in 1:2) if(child[j]<0) {xx[j]<-xp[-child[j]];yy[j]<-0} else {xx[j]<-mx[child[j]];yy[j]<-my[child[j]]}
    h <- tree$height[i]; mx[i]<-mean(xx);my[i]<-h
    seg[[i]] <- data.frame(x=c(xx[1],xx[2],xx[1]),y=c(yy[1],yy[2],h),xend=c(xx[1],xx[2],xx[2]),yend=rep(h,3L))
  }
  list(segments=do.call(rbind,seg),leaves=data.frame(position=seq_len(n),row_id=tree$labels[tree$order]))
}
.pca_cluster_plot_matrix <- function(m,ids,order_ids,max_cells) {
  if (!is.matrix(m) || !is.numeric(m) || is.complex(m) || !identical(rownames(m),ids) || !identical(colnames(m),ids) || any(is.infinite(m))) .pca_stop("Invalid keyed square matrix.")
  if (as.double(length(ids))^2>max_cells) .pca_stop("Heatmap exceeds max_cells; increase the explicit budget.")
  m <- m[order_ids,order_ids,drop=FALSE]
  data.frame(row_id=factor(rep(order_ids,times=length(ids)),levels=rev(order_ids)),column_id=factor(rep(order_ids,each=length(ids)),levels=order_ids),value=as.vector(m))
}
.pca_cluster_plot_palette <- function(categories,style) {
  g <- setdiff(categories,"Noise")
  c(if(length(g)) pca_plot_palette(g,style$palette) else NULL,if("Noise" %in% categories) c(Noise="#777777"))
}

#' Prepare keyed clustering graphics without refitting
#' @param object Stored cluster, consensus, stability or candidate evaluation result.
#' @param type One of fourteen graphical views (see manual).
#' @param dims Two positions in the actual clustered matrix.
#' @param region None, hull or descriptive covariance ellipse for grouped rows.
#' @param mass Nominal Gaussian ellipse content, not a confidence level.
#' @param order Ordering for square heatmaps: input, cluster or tree.
#' @param metric Numeric candidate metric or agreement metric (ari, vi, coverage).
#' @param max_cells Maximum number of heatmap cells.
#' @param max_dist_bytes Approximate distance workspace budget.
#' @return A list of keyed plot data, notes and view-specific diagnostics.
#' @details No refitting or supplementary classification. Unsupported pairs remain NA.
#' @examples
#' z <- iris[seq(1,150,by=5),1:4]
#' cl <- pca_cluster_hierarchical(z,k=3)
#' pca_cluster_plot_data(cl,region="hull")
#' pca_cluster_plot_data(cl,type="dendrogram")
#' pca_cluster_plot_data(pca_cluster_consensus(cbind(c(1,1,2),c(1,2,2))),"consensus")
#' @export
pca_cluster_plot_data <- function(object, type=c("scores","dendrogram","distance","silhouette","membership","ambiguity","outlier","consensus","support","jaccard","agreement","stability","noise","evaluation"),
    dims=c(1L,2L), region=c("none","hull","ellipse"), mass=.95,
    order=c("input","cluster","tree"), metric="silhouette", max_cells=250000L,
    max_dist_bytes=512*1024^2) {
  type<-match.arg(type);region<-match.arg(region);order<-match.arg(order)
  if(missing(metric) && type=="agreement") metric<-"ari"
  max_cells<-.pca_cluster_int(max_cells,"max_cells")
  if(!is.numeric(mass)||is.complex(mass)||length(mass)!=1L||!is.finite(mass)||mass<=0||mass>=1) .pca_stop("mass must lie strictly between zero and one.")
  if(!is.character(metric)||length(metric)!=1L||is.na(metric)) .pca_stop("metric must be one name.")
  if(region!="none" && type!="scores") .pca_stop("Regions are available only for scores.")
  out<-list(type=type,notes=character(),inference="descriptive_only")
  if(type=="evaluation") {
    tab<-object$evaluation %||% object$comparison
    if(!is.data.frame(tab)||!metric %in% names(tab)||!is.numeric(tab[[metric]])||!nrow(tab)) .pca_stop("Evaluation metric is unavailable.")
    candidate<-if("candidate" %in% names(tab)) as.character(tab$candidate) else as.character(tab$method)
    if(anyNA(candidate)||anyDuplicated(candidate)) .pca_stop("Unique candidate names required.")
    fixed<-inherits(object,"pca_cluster_evaluate")
    out$data<-data.frame(candidate=factor(candidate,levels=candidate),position=if(fixed) tab$k else seq_len(nrow(tab)),value=tab[[metric]],status=tab$status,coverage=tab$coverage)
    if(metric=="gap" && "gap_se" %in% names(tab)) out$data$gap_se<-tab$gap_se
    out$fixed_k<-fixed;out$metric<-metric
    out$notes<-"Missing metrics are not zero; compare only compatible geometries, models and coverage."
    if(metric %in% c("silhouette","dunn")) out$notes<-paste(out$notes,"Density metrics condition on grouped rows; inspect coverage separately.")
    return(out)
  }
  consensus_types<-c("consensus","support","jaccard","agreement","stability","noise")
  is_cons<-!inherits(object,"pca_cluster") && is.matrix(object[["consensus_matrix"]])
  cl<-if(is_cons) object$reference_fit else object
  if(type %in% consensus_types && !is_cons) .pca_stop("This view requires a consensus or cluster stability result.")
  if(is_cons && !type %in% c(consensus_types,"dendrogram")) .pca_stop("Use the reference_fit explicitly for fitted clustering views.")
  if(is_cons) {
    ids<-object$observation_id;g<-object[["reference"]]
    if(is.null(g) && !is.null(cl)) g<-cl$cluster
    if(!is.character(ids)||length(ids)<2L||anyNA(ids)||anyDuplicated(ids)||any(!nzchar(ids))) .pca_stop("Invalid consensus identities.")
    tree<-object$tree
  } else {r<-.pca_cluster_plot_rows(cl);ids<-r$ids;g<-r$g;tree<-cl$tree;out$method<-cl$method;out$level<-cl$level}
  if(type=="dendrogram") {
    t<-.pca_cluster_plot_tree(tree,ids);out$data<-t$segments;out$leaves<-t$leaves
    if(!is_cons && !is.null(cl$cut$height)) out$cut_height<-cl$cut$height
    out$notes<-if(is_cons) "Average linkage of supported conditional coassociation dissimilarities." else paste(cl$linkage,"linkage;",cl$distance_method,"distance.")
    return(out)
  }
  if(type %in% c("distance","consensus","support")) {
    oi<-ids
    if(order=="cluster") {if(is.null(g)||length(g)!=length(ids)||anyNA(g)) .pca_stop("Cluster ordering requires reference labels.");oi<-ids[base::order(g==0,g,seq_along(g))]}
    if(order=="tree") oi<-.pca_cluster_plot_tree(tree,ids)$leaves$row_id
    if(as.double(length(ids))^2>max_cells) .pca_stop("Heatmap exceeds max_cells.")
    if(type=="distance") {
      if(!.pca_cluster_budget(length(ids),max_dist_bytes)) .pca_stop("Distance workspace exceeds budget.")
      m<-as.matrix(cl[["distance"]] %||% stats::dist(r$sc,method=cl$distance_method %||% "euclidean",p=cl$minkowski_p %||% 2))
      out$notes<-paste("Distance in fitted clustering geometry:",cl$distance_method %||% "euclidean")
    } else if(type=="consensus") {m<-object$consensus_matrix;out$notes<-"Conditional coassociation; grey tiles indicate unsupported pairs, not zero."}
    else {m<-object$grouped_counts;out$notes<-"Number of jointly grouped attempts (coassociation denominator before minimum support filtering)."}
    out$data<-.pca_cluster_plot_matrix(m,ids,oi,max_cells);return(out)
  }
  if(type=="scores") {
    if(length(dims)!=2L) .pca_stop("Exactly two displayed clustering columns are required.")
    z<-.pca_cluster_matrix(r$sc,dims)
    out$data<-data.frame(row_id=ids,x=z[,1],y=z[,2],cluster_label=r$labels)
    out$categories<-r$levels;out$axis_labels<-colnames(z)
    if(identical(cl$space,"scores") && !is.null(cl$fit) && length(cl$dims)==ncol(r$sc)) out$axis_labels<-vapply(cl$dims[dims],function(j) .pca_pc_label(cl$fit,j),character(1))
    grouped<-out$data[g>0,,drop=FALSE];grouped$category<-as.character(grouped$cluster_label)
    out$centers<-if(nrow(grouped)) do.call(rbind,lapply(split(grouped,grouped$category),function(a) data.frame(cluster_label=a$category[1],x=mean(a$x),y=mean(a$y)))) else NULL
    if(region!="none") {rr<-.pca_exp_plot_regions(grouped,region,mass);out$regions<-rr$paths;out$region_audit<-rr$audit}
    out$notes<-paste("Displayed columns of fitted clustering geometry; no supplementary classification. Stars mark arithmetic centers. Noise:",sum(g==0),"of",length(g),".",if(region=="ellipse") "Descriptive covariance ellipses, not confidence regions." else if(region=="hull") "Convex hulls of grouped rows." else "")
  } else if(type=="silhouette") {
    v<-cl$silhouette_per_obs
    if(!is.numeric(v)||length(v)!=length(ids)) .pca_stop("Stored silhouettes are unavailable.")
    keep<-which(g>0 & is.finite(v));i<-keep[base::order(g[keep],-v[keep],ids[keep])]
    out$data<-data.frame(row_id=ids[i],position=seq_along(i),value=v[i],cluster_label=r$labels[i]);out$categories<-r$levels
    out$notes<-paste("Stored silhouettes,",length(i),"of",length(ids),"rows displayed; noise and undefined widths omitted. Coverage:",round(mean(g>0),3))
  } else if(type %in% c("membership","ambiguity","outlier")) {
    if(type=="membership") {
      u<-cl$membership_matrix
      if(!is.matrix(u)||as.double(length(u))>max_cells) .pca_stop("Soft membership unavailable or exceeds max_cells.")
      u<-.pca_soft_membership(u,r$sc,ncol(u));out$data<-data.frame(row_id=factor(rep(ids,ncol(u)),levels=rev(ids)),column_id=factor(rep(colnames(u),each=length(ids)),levels=colnames(u)),value=as.vector(u))
      out$notes<-if(identical(cl$membership_kind,"conditional_posterior")) "Conditional posterior membership; not bootstrap uncertainty." else "Fuzzy membership degrees; not probabilities."
    } else {
      nm<-if(type=="ambiguity") "ambiguity" else "outlier_score"
      if(!identical(as.character(cl$membership$observation_id),ids)||!is.numeric(cl$membership[[nm]])||length(cl$membership[[nm]])!=length(ids)) .pca_stop("Requested membership diagnostic is unavailable.")
      out$data<-data.frame(row_id=ids,position=seq_along(ids),value=cl$membership[[nm]],cluster_label=r$labels);out$categories<-r$levels
      out$notes<-if(type=="ambiguity") "One minus maximum membership; conditional model/fuzzy diagnostic." else "Engine outlier score; not a p-value."
    }
  } else if(type=="jaccard") {
    j<-object$jaccard_summary
    if(!is.data.frame(j)||!nrow(j)) .pca_stop("Jaccard summary requires reference groups.")
    out$data<-data.frame(cluster_label=factor(paste("Cluster",j$cluster)),value=j$mean_jaccard,n_eligible=j$n_eligible)
    out$notes<-"Mean best-match Jaccard, conditional on available reference rows; denominators are labelled."
  } else if(type=="agreement") {
    a<-object$agreement
    if(!is.data.frame(a)||!metric %in% c("ari","vi","coverage")) .pca_stop("Agreement metric must be ari, vi or coverage.")
    out$data<-data.frame(attempt=a$attempt,value=a[[metric]],n_common=a$n_common);out$metric<-metric
    out$notes<-"ARI and VI condition on jointly grouped rows; coverage is conditional on available rows."
  } else {
    v<-if(type=="noise") object$noise_fraction else object$membership_stability
    if(!is.numeric(v)||length(v)!=length(ids)||(!is.null(names(v))&&!identical(names(v),ids))) .pca_stop("Invalid row stability diagnostic.")
    out$data<-data.frame(row_id=ids,position=seq_along(ids),value=as.numeric(v))
    out$notes<-if(type=="noise") "Noise fraction among available attempts." else "Pair-weighted coassociation with supported reference peers."
  }
  out
}

#' Scientific figures for clustering and bootstrap consensus
#' @param object Stored result compatible with the view.
#' @param type View as in pca_cluster_plot_data.
#' @param ... Arguments to pca_cluster_plot_data.
#' @param style Local editorial style.
#' @param labels Show row labels in scores, trees or heatmaps.
#' @param centers Show arithmetic centers of grouped rows in score views.
#' @return A ggplot object.
#' @details No refitting; regions are descriptive and grey consensus tiles are unsupported.
#' @examples
#' if (requireNamespace("ggplot2",quietly=TRUE)) {
#'   cl <- pca_cluster_hierarchical(iris[seq(1,150,by=5),1:4],k=3)
#'   pca_plot_cluster(cl,region="ellipse")
#'   pca_plot_cluster(cl,"dendrogram")
#'   pca_plot_cluster(pca_cluster_consensus(cbind(c(1,1,2),c(1,2,2))),"support")
#' }
#' @export
pca_plot_cluster <- function(object,type="scores",...,style=pca_plot_style(),labels=FALSE,centers=TRUE) {
  .pca_require("ggplot2","cluster graphics");style<-.pca_check_plot_style(style)
  for(v in list(labels,centers)) if(!is.logical(v)||length(v)!=1L||is.na(v)) .pca_stop("labels and centers must be scalar logical.")
  d<-pca_cluster_plot_data(object,type,...);a<-d$data;type<-d$type
  if(type=="scores") {
    p<-ggplot2::ggplot(a,ggplot2::aes(x=x,y=y,colour=cluster_label,shape=cluster_label))
    if(!is.null(d$regions)) p<-p+ggplot2::geom_path(data=d$regions,ggplot2::aes(x=x,y=y,colour=category,group=category),inherit.aes=FALSE,linetype=2,linewidth=.5)
    p<-p+ggplot2::geom_point(alpha=.8,size=2)
    if(centers && !is.null(d$centers)) p<-p+ggplot2::geom_point(data=d$centers,ggplot2::aes(x=x,y=y,colour=cluster_label),inherit.aes=FALSE,shape=8,size=4,stroke=1.2)
    if(labels) p<-p+ggplot2::geom_text(ggplot2::aes(label=row_id),vjust=-.7,check_overlap=TRUE,show.legend=FALSE)
    gs<-setdiff(d$categories,"Noise");sh<-c(if(length(gs)) .pca_plot_shapes(gs) else NULL,if("Noise" %in% d$categories)c(Noise=4L))
    p<-p+ggplot2::scale_colour_manual(values=.pca_cluster_plot_palette(d$categories,style),limits=d$categories)+ggplot2::scale_shape_manual(values=sh,limits=d$categories)+ggplot2::coord_equal()+ggplot2::labs(x=d$axis_labels[1],y=d$axis_labels[2],colour="Partition",shape="Partition")
  } else if(type=="dendrogram") {
    p<-ggplot2::ggplot(a)+ggplot2::geom_segment(ggplot2::aes(x=x,y=y,xend=xend,yend=yend),linewidth=.4)+ggplot2::scale_x_continuous(breaks=if(labels)d$leaves$position else NULL,labels=if(labels)d$leaves$row_id else NULL)+ggplot2::labs(x="Leaves in tree order",y="Merge height")
    if(!is.null(d$cut_height)) p<-p+ggplot2::geom_hline(yintercept=d$cut_height,linetype=2)
  } else if(type %in% c("distance","consensus","support","membership")) {
    p<-ggplot2::ggplot(a,ggplot2::aes(x=column_id,y=row_id,fill=value))+ggplot2::geom_tile()+ggplot2::scale_fill_gradient(low="#FFFFFF",high="#005A8D",na.value="#888888",limits=if(type %in% c("consensus","membership"))c(0,1) else NULL)+ggplot2::coord_equal()+ggplot2::labs(x=if(type=="membership")"Component" else "Observation",y="Observation",fill=type)
  } else if(type=="silhouette") {
    p<-ggplot2::ggplot(a,ggplot2::aes(x=position,y=value,fill=cluster_label))+ggplot2::geom_col(width=1)+ggplot2::scale_fill_manual(values=.pca_cluster_plot_palette(d$categories,style))+ggplot2::coord_flip()+ggplot2::labs(x="Grouped observations, ordered",y="Silhouette width",fill="Partition")
  } else if(type=="jaccard") {
    p<-ggplot2::ggplot(a,ggplot2::aes(x=cluster_label,y=value))+ggplot2::geom_point(size=3,na.rm=TRUE)+ggplot2::geom_text(ggplot2::aes(label=n_eligible),vjust=-1,na.rm=TRUE)+ggplot2::scale_y_continuous(limits=c(0,1),expand=ggplot2::expansion(mult=c(.05,.1)))+ggplot2::labs(x="Reference group",y="Mean Jaccard (label: eligible attempts)")
  } else if(type=="evaluation") {
    p<-ggplot2::ggplot(a,ggplot2::aes(x=position,y=value))+ggplot2::geom_point(size=2,na.rm=TRUE)+ggplot2::scale_x_continuous(breaks=a$position,labels=if(d$fixed_k)a$position else as.character(a$candidate))+ggplot2::labs(x=if(d$fixed_k)"Requested k" else "Candidate",y=d$metric)
    if(!is.null(a$gap_se)) p<-p+ggplot2::geom_errorbar(ggplot2::aes(ymin=value-gap_se,ymax=value+gap_se),width=.15,na.rm=TRUE)
  } else {
    if(type=="agreement") a$position<-a$attempt
    p<-ggplot2::ggplot(a,ggplot2::aes(x=position,y=value))+ggplot2::geom_point(size=1.8,na.rm=TRUE)+ggplot2::labs(x=if(type=="agreement")"Bootstrap attempt" else "Observation in input order",y=if(type=="agreement")d$metric else type)
    if(type %in% c("ambiguity","outlier")) p<-p+ggplot2::aes(colour=cluster_label)+ggplot2::scale_colour_manual(values=.pca_cluster_plot_palette(d$categories,style))
  }
  p<-p+ggplot2::labs(title=paste("Clustering:",type),subtitle=if(!is.null(d$method)) paste(d$method,d$level,sep=" | ") else NULL,caption=paste(d$notes,collapse=" "))+.pca_editorial_theme(style)
  if(type %in% c("distance","consensus","support","membership") && !labels) p<-p+ggplot2::theme(axis.text.y=ggplot2::element_blank(),axis.ticks.y=ggplot2::element_blank())
  if(type %in% c("distance","consensus","support") && !labels) p<-p+ggplot2::theme(axis.text.x=ggplot2::element_blank(),axis.ticks.x=ggplot2::element_blank())
  if(type %in% c("dendrogram","distance","consensus","support","membership") && labels) p<-p+ggplot2::theme(axis.text.x=ggplot2::element_text(angle=90,hjust=1))
  p
}

#' Compare stored clustering results in separate panels
#' @param objects Named list of at least two compatible results.
#' @param ... Common arguments to pca_plot_cluster.
#' @param style Local editorial style.
#' @param draw Draw a grid of panels on the current device.
#' @param ncol Number of columns in the layout.
#' @return Named list of ggplot objects; invisible if draw is TRUE.
#' @details Colours do not imply correspondence across independent partitions.
#' @examples
#' if (requireNamespace("ggplot2",quietly=TRUE)) {
#'   z <- iris[seq(1,150,by=5),1:4]
#'   a <- pca_cluster_hierarchical(z,k=2)
#'   b <- pca_cluster_hierarchical(z,k=3,linkage="average")
#'   pca_plot_cluster_compare(list(two=a,three=b))
#'   pca_plot_cluster_compare(list(two=a,three=b),type="dendrogram")
#'   pca_plot_cluster_compare(list(two=a,three=b),type="distance",order="tree")
#' }
#' @export
pca_plot_cluster_compare <- function(objects,...,style=pca_plot_style(),draw=FALSE,ncol=2L) {
  if(!is.list(objects)||length(objects)<2L||is.null(names(objects))||anyNA(names(objects))||any(!nzchar(names(objects)))||anyDuplicated(names(objects))) .pca_stop("objects must be a named list of at least two fitted cluster objects.")
  if(!is.logical(draw)||length(draw)!=1L||is.na(draw)) .pca_stop("draw must be scalar logical.")
  ncol<-.pca_cluster_int(ncol,"ncol",1,length(objects))
  panels<-lapply(seq_along(objects),function(i) pca_plot_cluster(objects[[i]],...,style=style)+ggplot2::labs(title=names(objects)[i],subtitle="Independent partition; colours are not matched across panels"))
  names(panels)<-names(objects)
  if(!draw) return(panels)
  grid::grid.newpage();grid::pushViewport(grid::viewport(layout=grid::grid.layout(ceiling(length(panels)/ncol),ncol)))
  on.exit(grid::popViewport(),add=TRUE)
  for(i in seq_along(panels)) print(panels[[i]],vp=grid::viewport(layout.pos.row=(i-1L)%/%ncol+1L,layout.pos.col=(i-1L)%%ncol+1L))
  invisible(panels)
}
