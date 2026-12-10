# Three-dimensional graphics on frozen coordinates; no refitting or classification.
utils::globalVariables(c("x", "y", "xend", "yend", "category", "role", "id", "symbol"))
.pca_3d_dims <- function(dims, n) {
  if (!is.numeric(dims) || is.complex(dims) || length(dims)!=3L || any(!is.finite(dims)) ||
      any(dims!=floor(dims) | dims<1 | dims>n) || anyDuplicated(dims))
    .pca_stop("dims must contain three distinct available integer indices.")
  as.integer(dims)
}
.pca_3d_rows <- function(m, ids, category, role, detail="") {
  if (!is.matrix(m) || ncol(m)!=3L || any(!is.finite(m)) || length(ids)!=nrow(m) ||
      anyNA(ids) || any(!nzchar(ids)) || anyDuplicated(ids) || length(category)!=nrow(m) ||
      anyNA(category) || any(!nzchar(trimws(category)))) .pca_stop("Invalid 3D coordinates or identities.")
  data.frame(id=as.character(ids),category=as.character(category),role=role,
    x=m[,1L],y=m[,2L],z=m[,3L],detail=detail,stringsAsFactors=FALSE,row.names=NULL)
}
.pca_3d_segments <- function(a,b,kind) {
  data.frame(id=a$id,target_id=b$id,x=a$x,y=a$y,z=a$z,xend=b$x,yend=b$y,zend=b$z,
             kind=kind,stringsAsFactors=FALSE,row.names=NULL)
}
.pca_3d_exp_segments <- function(a,b) {
  if(is.null(a) && is.null(b)) return(NULL)
  if(is.null(a)||is.null(b)||!identical(a[,c("id","target_id","kind")],b[,c("id","target_id","kind")]) ||
     !isTRUE(all.equal(a$x,b$x,tolerance=1e-10))||!isTRUE(all.equal(a$xend,b$xend,tolerance=1e-10))) .pca_stop("3D segment projections do not correspond.")
  a$z<-b$y;a$zend<-b$yend;a
}

#' Prepare six families of frozen three-dimensional PCA graphics
#' @examples
#' f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
#' pca_3d_data(f,group=iris$Species)
#' pca_3d_data(f,"biplot",vector_scale=3)
#' cl <- pca_cluster_hierarchical(f,k=3)
#' pca_3d_data(cl,"clusters")
#'
#' # Three retained axes of six synthetic treatment profiles.
#' ex <- pca_example_agronomy(seed = 12)
#' md <- transform(ex$metadata, observation_id = rownames(ex$data))
#' d <- pca_data(ex$data, metadata = md)
#' g <- pca_design(d, "treatment", block = "block", design = "RCBD")
#' m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
#' pca_3d_data(m, "experimental", view = "combined", links = TRUE)
#' @export
pca_3d_data <- function(object,type=c("scores","experimental","biplot","clusters","trajectory","loadings"),
    dims=c(1L,2L,3L),group=NULL,view="combined",profile="projected_mean",weights=NULL,
    unit_policy="error",links=FALSE,metric=c("correlation_loading","eigenvector","contribution_pct"),
    vector_scale=1,max_points=20000L) {
  type<-match.arg(type);metric<-match.arg(metric)
  max_points<-.pca_cluster_int(max_points,"max_points")
  if(!is.logical(links)||length(links)!=1L||is.na(links)) .pca_stop("links must be scalar logical.")
  vector_scale<-.pca_plot_positive(vector_scale,"vector_scale")
  if(type!="biplot" && vector_scale!=1) .pca_stop("vector_scale applies only to biplot.")
  if(type!="loadings" && metric!="correlation_loading") .pca_stop("metric applies only to loadings.")
  experimental<-type %in% c("experimental","trajectory")
  if(!experimental && (links || !is.null(weights) || unit_policy!="error" || view!="combined" || profile!="projected_mean"))
    .pca_stop("Experimental projection options apply only to experimental or trajectory views.")
  if(type %in% c("clusters","loadings") && !is.null(group)) .pca_stop("group is not used for this view.")
  seg<-NULL; notes<-character(); membership_kind<-NULL
  if(type=="clusters") {
    r<-.pca_cluster_plot_rows(object);dims<-.pca_3d_dims(dims,ncol(r$sc));m<-r$sc[,dims,drop=FALSE]
    if(any(apply(m,2L,function(z) diff(range(z))==0))) .pca_stop("Selected clustering coordinates include a constant dimension.")
    detail<-rep("",length(r$ids))
    if(!is.null(object$membership_matrix)) {
      u<-.pca_soft_membership(object$membership_matrix,r$sc,ncol(object$membership_matrix))
      membership_kind<-object$membership_kind
      label<-if(identical(membership_kind,"conditional_posterior")) "Conditional posterior" else "Fuzzy membership"
      detail<-vapply(seq_len(nrow(u)),function(i) paste(paste0(label," ",colnames(u),": ",formatC(u[i,],digits=3,format="f")),collapse="; "),character(1))
    } else if(!is.null(object$membership$membership_strength)) {
      if(!identical(as.character(object$membership$observation_id),r$ids)) .pca_stop("Membership identities differ.")
      membership_kind<-"density_strength"
      detail<-paste("Density membership strength:",formatC(object$membership$membership_strength,digits=3,format="f"))
    }
    rows<-.pca_3d_rows(m,r$ids,as.character(r$labels),"Clustered rows",detail)
    categories<-r$levels; axes<-colnames(m)
    if(identical(object$space,"scores") && inherits(object$fit,"pca_fit") && length(object$dims)==ncol(r$sc)) {
      if(identical(object$fit$method,"classical") && isTRUE(object$fit$preprocessing$center))
        pca_variable_metrics(object$fit,components=sort(object$dims[dims]))
      axes<-vapply(object$dims[dims],function(i) .pca_pc_label(object$fit,i),character(1))
    }
    notes<-c("Coordinates are columns of the actual clustering input; labels use the full fitted geometry.",
      if(any(r$g==0)) "Noise is not a cluster.",if(!is.null(membership_kind)) "Membership is descriptive, not bootstrap uncertainty.")
    geometry<-object$space %||% "supplied_matrix"
  } else {
    if(!inherits(object,"pca_fit")) .pca_stop("A classical PCA fit is required.")
    dims<-.pca_3d_dims(dims,object$ncomp)
    vm<-pca_variable_metrics(object,components=sort(dims)) # also rejects null axes and invalid geometry
    axes<-vapply(dims,function(i) .pca_pc_label(object,i),character(1));geometry<-"frozen_classical_axes"
    if(experimental) {
      a<-pca_experiment_plot_data(object,dims=dims[1:2],view=view,profile=profile,group=group,
        weights=weights,unit_policy=unit_policy,links=links,trajectory=type=="trajectory")
      b<-pca_experiment_plot_data(object,dims=dims[c(1,3)],view=view,profile=profile,group=group,
        weights=weights,unit_policy=unit_policy,links=links,trajectory=type=="trajectory")
      keys<-c("id","role","category","unit","time","cell")
      if(!identical(a$points[,keys],b$points[,keys]) || !isTRUE(all.equal(a$points$x,b$points$x,tolerance=1e-10))) .pca_stop("3D experimental projections do not correspond.")
      rows<-a$points;rows$z<-b$points$y;rows$category<-as.character(rows$category)
      rows$detail<-paste("Unit:",ifelse(is.na(rows$unit),"not applicable",rows$unit),"; Time:",ifelse(is.na(rows$time),"not applicable",as.character(rows$time)))
      if(type=="trajectory" && is.null(a$trajectories)) .pca_stop("No observed within-unit trajectory segments are available.")
      seg<-rbind(.pca_3d_exp_segments(a$links,b$links),.pca_3d_exp_segments(a$trajectories,b$trajectories))
      categories<-a$categories;notes<-a$notes;geometry<-a$geometry
    } else {
      if(type!="loadings") {
        m<-object$scores[,dims,drop=FALSE];ids<-rownames(m)
        if(is.null(group)) group<-rep("Active rows",nrow(m))
        if(!is.atomic(group)||length(group)!=nrow(m)||anyNA(group)) .pca_stop("group must provide one nonmissing label per active row.")
        if(!is.null(names(group)) && !identical(names(group),ids)) .pca_stop("Named group must match active row identities and order.")
        categories<-unique(as.character(group))
        rows<-.pca_3d_rows(m,ids,as.character(group),"Active rows")
        notes<-"Active score coordinates; percentages use the original fit denominator."
      }
      if(type %in% c("biplot","loadings")) {
        vars<-rownames(object$loadings)
        if(type=="biplot") {
          v<-object$loadings[,dims,drop=FALSE]*vector_scale
          notes<-c(notes,paste0("Eigenvector rays multiplied by ",format(vector_scale)," for display; divide score-ray inner products by this factor to reconstruct the selected processed subspace. Not a correlation circle."))
        } else {
          v<-vapply(dims,function(j) vm$axis[[metric]][vm$axis$component_index==j],numeric(length(vars)))
          if(any(!is.finite(v))) .pca_stop("Undefined variable metric (e.g. correlation of a constant variable); use eigenvector or contribution_pct.")
          axes<-paste0(axes," | ",metric)
          notes<-"Variable coordinates use the selected metric; contribution coordinates are nonnegative percentages, not signed directions."
          categories<-character()
        }
        label<-if(type=="biplot") "Eigenvector rays" else "Variables"
        # Keep the reserved variable category distinct from user-supplied score groups.
        while(label %in% categories) label<-paste0(label," (variables)")
        vr<-.pca_3d_rows(v,vars,rep(label,length(vars)),"Variable",if(type=="biplot") paste("Ray scale:",vector_scale) else metric)
        if(type=="biplot" || metric!="contribution_pct") {
          origin<-vr;origin$x<-origin$y<-origin$z<-0
          seg<-.pca_3d_segments(origin,vr,"variable_ray")
        }
        rows<-if(type=="biplot") rbind(rows,vr) else vr
        categories<-c(categories,label)
      }
    }
  }
  if(nrow(rows)>max_points) .pca_stop("3D points exceed max_points; increase the explicit budget.")
  if(any(!is.finite(as.matrix(rows[,c("x","y","z")]))) || anyDuplicated(rows[,c("role","id")])) .pca_stop("Invalid 3D point coordinates or keys.")
  if(!is.null(seg) && any(!is.finite(as.matrix(seg[,c("x","y","z","xend","yend","zend")])))) .pca_stop("Invalid 3D segment coordinates.")
  structure(list(points=rows,segments=seg,categories=categories,axis_labels=axes,dims=dims,type=type,
                 geometry=geometry,metric=if(type=="loadings") metric else NULL,
                 vector_scale=if(type=="biplot") vector_scale else NULL,membership_kind=membership_kind,
                 notes=notes,inference="descriptive_only"),class="pca_3d_data")
}

.pca_3d_get <- function(object,type,dots) {
  if(inherits(object,"pca_3d_data")) {
    if(length(dots)) .pca_stop("Prepare a new pca_3d_data object to change the geometry.")
    return(object)
  }
  do.call(pca_3d_data,c(list(object=object,type=type),dots))
}
.pca_3d_palette <- function(d,style) {
  if(d$type=="clusters") .pca_cluster_plot_palette(d$categories,style) else pca_plot_palette(d$categories,style$palette)
}
.pca_3d_html <- function(x) {
  x<-gsub("&","&amp;",as.character(x),fixed=TRUE)
  x<-gsub("<","&lt;",x,fixed=TRUE);gsub(">","&gt;",x,fixed=TRUE)
}
.pca_3d_roles <- function(rows) {
  ifelse(rows$role=="Variable","square",ifelse(grepl("profiles|means|centroids",rows$role),"diamond",
    ifelse(grepl("Supplementary",rows$role),"circle-open",ifelse(rows$category=="Noise" & rows$role=="Clustered rows","x","circle"))))
}


.pca_3d_symbols <- function(d) {
  r<-d$points
  if(d$type %in% c("scores","clusters")) {
    lev<-if(d$type=="clusters") setdiff(d$categories,"Noise") else d$categories
    sy<-c("circle","diamond","square","cross","circle-open","diamond-open","square-open")
    if(length(lev)>length(sy)) warning("Symbols repeat beyond seven categories; use hover labels.",call.=FALSE)
    map<-stats::setNames(rep(sy,length.out=length(lev)),lev)
    if(d$type=="clusters" && "Noise" %in% d$categories) map<-c(map,Noise="x")
    return(unname(map[r$category]))
  }
  .pca_3d_roles(r)
}

#' Interactive three-dimensional scientific graphics with Plotly
#' @examples
#' if(requireNamespace("plotly",quietly=TRUE)) {
#'   f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
#'   pca_plot_3d(f,group=iris$Species)
#'   pca_plot_3d(f,"biplot",vector_scale=3)
#'   pca_plot_3d(f,"loadings",metric="contribution_pct",labels=TRUE)
#' }
#'
#' # Supplementary plot-level points on the treatment-mean geometry.
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   ex <- pca_example_agronomy(seed = 12)
#'   md <- transform(ex$metadata, observation_id = rownames(ex$data))
#'   d <- pca_data(ex$data, metadata = md)
#'   g <- pca_design(d, "treatment", block = "block", design = "RCBD")
#'   m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
#'   pca_plot_3d(m, "experimental", view = "combined", links = TRUE)
#' }
#' @export
pca_plot_3d <- function(object,type="scores",...,style=pca_plot_style(),alpha=.8,labels=FALSE,
    aspect=c("data","cube")) {
  .pca_require("plotly","interactive 3D graphics");style<-.pca_check_plot_style(style);aspect<-match.arg(aspect)
  if(!is.numeric(alpha)||is.complex(alpha)||length(alpha)!=1L||!is.finite(alpha)||alpha<=0||alpha>1) .pca_stop("alpha must be in (0,1].")
  if(!is.logical(labels)||length(labels)!=1L||is.na(labels)) .pca_stop("labels must be scalar logical.")
  d<-.pca_3d_get(object,type,list(...));r<-d$points;pal<-.pca_3d_palette(d,style)
  p<-plotly::plot_ly()
  if(!is.null(d$segments)) for(kind in unique(d$segments$kind)) {
    q<-d$segments[d$segments$kind==kind,,drop=FALSE]
    # NA separators prevent spurious joins between independent segments.
    line_coord<-function(a,b) as.vector(rbind(a,b,NA_real_))
    p<-plotly::add_trace(p,x=line_coord(q$x,q$xend),y=line_coord(q$y,q$yend),z=line_coord(q$z,q$zend),
      type="scatter3d",mode="lines",name=kind,inherit=FALSE,connectgaps=FALSE,hoverinfo="skip",
      line=list(color=if(kind=="variable_ray") "#333333" else "#999999",width=if(kind=="variable_ray") 4 else 2))
  }
  symbols<-.pca_3d_symbols(d)
  for(cat in d$categories) for(role0 in unique(r$role[r$category==cat])) {
    i<-which(r$category==cat & r$role==role0);q<-r[i,,drop=FALSE]
    hover<-paste0(.pca_3d_html(q$id),"<br>",.pca_3d_html(q$category),"<br>",.pca_3d_html(q$role),"<br>",.pca_3d_html(q$detail),
      "<br>x: ",formatC(q$x,digits=5,format="g"),"; y: ",formatC(q$y,digits=5,format="g"),"; z: ",formatC(q$z,digits=5,format="g"))
    p<-plotly::add_trace(p,x=q$x,y=q$y,z=q$z,type="scatter3d",mode=if(labels) "markers+text" else "markers",
      text=.pca_3d_html(q$id),hovertext=hover,hoverinfo="text",textposition="top center",
      name=.pca_3d_html(paste(cat,role0,sep=" | ")),inherit=FALSE,
      marker=list(color=unname(pal[cat]),symbol=symbols[i[1L]],size=if(symbols[i[1L]] %in% c("diamond","square")) 6 else 4,opacity=alpha))
  }
  axis<-function(t) list(title=list(text=.pca_3d_html(t)),showbackground=TRUE,backgroundcolor=style$background)
  p<-plotly::layout(p,title=list(text=paste("PCA 3D:",d$type)),scene=list(xaxis=axis(d$axis_labels[1]),yaxis=axis(d$axis_labels[2]),zaxis=axis(d$axis_labels[3]),aspectmode=aspect),
     annotations=list(list(text=.pca_3d_html(paste(d$notes,collapse=" ")),xref="paper",yref="paper",x=0,y=-.20,showarrow=FALSE,xanchor="left",font=list(size=9))),margin=list(b=100))
  pca_style_plot(p,style)
}

#' Three orthogonal 2D views of the same prepared 3D coordinates
#' @examples
#' if(requireNamespace("ggplot2",quietly=TRUE)) {
#'   f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
#'   pca_plot_3d_static(f,group=iris$Species)
#'   pca_plot_3d_static(f,"biplot",vector_scale=3)
#'   pca_plot_3d_static(f,"loadings",metric="correlation_loading")
#' }
#'
#' # Same geometry, static alternatives for print without WebGL.
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   ex <- pca_example_agronomy(seed = 12)
#'   md <- transform(ex$metadata, observation_id = rownames(ex$data))
#'   d <- pca_data(ex$data, metadata = md)
#'   g <- pca_design(d, "treatment", block = "block", design = "RCBD")
#'   m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
#'   pca_plot_3d_static(m, "experimental", view = "combined", links = TRUE)
#' }
#' @export
pca_plot_3d_static <- function(object,type="scores",...,style=pca_plot_style(),labels=FALSE,draw=FALSE) {
  .pca_require("ggplot2","static 3D alternatives");style<-.pca_check_plot_style(style)
  for(flag in list(labels,draw)) if(!is.logical(flag)||length(flag)!=1L||is.na(flag)) .pca_stop("labels and draw must be scalar logical.")
  d<-.pca_3d_get(object,type,list(...));pal<-.pca_3d_palette(d,style);r<-d$points
  r$symbol<-.pca_3d_symbols(d)
  sh<-c(circle=16L,diamond=18L,square=15L,`circle-open`=1L,x=4L,cross=3L,`diamond-open`=5L,`square-open`=0L)
  pairs<-list(c(1L,2L),c(1L,3L),c(2L,3L));coords<-c("x","y","z")
  panels<-lapply(pairs,function(ij) {
    q<-r;q$x<-r[[coords[ij[1]]]];q$y<-r[[coords[ij[2]]]]
    p<-ggplot2::ggplot(q,ggplot2::aes(x=x,y=y))
    if(!is.null(d$segments)) {
      s<-d$segments;s$x<-d$segments[[coords[ij[1]]]];s$y<-d$segments[[coords[ij[2]]]]
      s$xend<-d$segments[[paste0(coords[ij[1]],"end")]];s$yend<-d$segments[[paste0(coords[ij[2]],"end")]]
      p<-p+ggplot2::geom_segment(data=s,ggplot2::aes(x=x,y=y,xend=xend,yend=yend),inherit.aes=FALSE,colour="#777777",linewidth=.4)
    }
    p<-p+ggplot2::geom_point(ggplot2::aes(colour=category,shape=symbol),size=2.3)+
      ggplot2::scale_colour_manual(values=pal,limits=d$categories)+ggplot2::scale_shape_manual(values=sh)+ggplot2::coord_equal()+
      ggplot2::labs(x=d$axis_labels[ij[1]],y=d$axis_labels[ij[2]],colour="Category",shape="Point symbol",caption=paste(d$notes,collapse=" "))+.pca_editorial_theme(style)
    if(labels) p<-p+ggplot2::geom_text(ggplot2::aes(label=id),vjust=-.6,check_overlap=TRUE,size=2.5)
    p
  })
  names(panels)<-vapply(pairs,function(i) paste0("axis",i[1],"_axis",i[2]),character(1))
  if(!draw) return(panels)
  grid::grid.newpage();grid::pushViewport(grid::viewport(layout=grid::grid.layout(1L,3L)))
  on.exit(grid::popViewport(),add=TRUE)
  for(i in seq_along(panels)) print(panels[[i]],vp=grid::viewport(layout.pos.row=1L,layout.pos.col=i))
  invisible(panels)
}
