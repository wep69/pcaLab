# Synthetic teaching workflows; no empirical claims or automatic exclusions.
.pca_teach_tied_axes <- function(gap=.02, perturb=.05) {
  A<-diag(c(1+gap,1,.2)); B<-A; B[1,2]<-B[2,1]<-perturb
  U<-eigen(A,symmetric=TRUE)$vectors; W<-eigen(B,symmetric=TRUE)$vectors
  list(reference=A,perturbed=B,axis_angle_deg=acos(min(1,abs(sum(U[,1]*W[,1]))))*180/pi,
    projector_distance=sqrt(sum((tcrossprod(U[,1:2])-tcrossprod(W[,1:2]))^2)))
}
#' Compute the advanced PCA teaching laboratory
#' @param scenario Constructed balanced block data, a unit conversion of yield,
#'   or an injected extreme yield observation (retained in every analysis).
#' @param standardize Logical; use correlation rather than covariance PCA.
#' @param angle Projection angle in degrees in the first two processed variables.
#' @param rank Number of components for low-rank reconstruction (1 to 4).
#' @param cutoff Ovalles-Collins correlation magnitude cutoff (0.50 to 0.70).
#' @param k Number of Ward clusters (2 to 4), using the first two score axes.
#' @param level Experimental level for the optional bootstrap.
#' @param nboot Zero to skip bootstrap or 10 to 200 attempts for teaching.
#' @param seed Integer bootstrap seed.
#' @return List of constructed data, experimental fits, geometric calculations,
#'   reconstruction, clustering, OC, optional bootstrap results and settings.
#' @details The example is deterministic, not field data. Whole-block bootstrap
#'   illustrates an assumed exchangeable-block population, not calibrated
#'   inference for this constructed example. Small attempt counts are for
#'   teaching only. OC requires standardized PCA. No observations are removed.
#' @examples
#' a <- pca_teach_lab_data(angle=90, rank=1)
#' a$projection$variance
#' b <- pca_teach_lab_data("mixed_units", standardize=FALSE, rank=2)
#' b$scaling
#' c <- pca_teach_lab_data("outlier", cutoff=.65, k=4)
#' c$reconstruction$rows
#' @export
pca_teach_lab_data <- function(scenario=c("balanced","mixed_units","outlier"),
    standardize=TRUE, angle=45, rank=2L, cutoff=.50, k=3L,
    level=c("individual","means"), nboot=0L, seed=123L) {
  scenario<-match.arg(scenario);level<-match.arg(level)
  if(!is.logical(standardize)||length(standardize)!=1L||is.na(standardize))
    .pca_stop("standardize must be scalar logical.")
  scalar<-function(x,lo,hi,name) {
    if(!is.numeric(x)||is.complex(x)||length(x)!=1L||!is.finite(x)||x<lo||x>hi)
      .pca_stop(name," must lie in [",lo,", ",hi,"].")
  }
  scalar(angle,0,180,"angle"); scalar(cutoff,.5,.7,"cutoff")
  rank<-.pca_boot_integer(rank,"rank"); k<-.pca_boot_integer(k,"k",2L)
  nboot<-.pca_boot_integer(nboot,"nboot",0L);seed<-.pca_boot_integer(seed,"seed",0L)
  if(rank>4L||k>4L||nboot>200L||(nboot>0L&&nboot<10L))
    .pca_stop("Use rank 1-4, k 2-4, and nboot=0 or 10-200.")
  # One observation per treatment/block cell, fixed constructed values.
  t<-rep(1:5,5); b<-rep(1:5,each=5)
  ids<-sprintf("B%02d-T%02d",b,t)
  m<-data.frame(observation_id=ids,treatment=factor(paste0("T",t)),
    block=factor(paste0("B",b)),injected=FALSE,stringsAsFactors=FALSE)
  x<-cbind(Yield_t_ha=2+.30*t+.08*b+.12*sin(t*b),
    Height_cm=30+3*sin(t)+.7*b+cos(t*b),
    Nitrogen_pct=2+.1*t+.1*cos(t*b),
    Phosphorus_pct=.4+.02*t*t+.03*sin(t*b))
  if(scenario=="mixed_units") {x[,1]<-1000*x[,1]; colnames(x)[1]<-"Yield_kg_ha"}
  if(scenario=="outlier") {x[1,1]<-x[1,1]+30; m$injected[1]<-TRUE}
  d<-pca_data(x,observation_id=ids,metadata=m,missing="fail")
  g<-pca_design(d,"treatment",block="block",design="RCBD")
  fi<-pca_experiment(d,g,level="individual",scale=standardize,ncomp=4L)
  fm<-pca_experiment(d,g,level="means",scale=standardize,ncomp=4L)
  f<-if(level=="individual") fi else fm
  z<-f$processed_data; S<-stats::cov(z); V<-f$loadings; T<-f$scores
  theta<-angle*pi/180; v<-c(cos(theta),sin(theta)); z2<-z[,1:2,drop=FALSE]
  projected<-drop(z2%*%v); S2<-stats::cov(z2)
  angles<-0:180; direction<-cbind(cos(angles*pi/180),sin(angles*pi/180))
  curve<-data.frame(angle=angles,variance=rowSums((direction%*%S2)*direction))
  sv<-svd(z); eig<-sv$d^2/(nrow(z)-1L)
  rec<-pca_reconstruct(f,rank,original_scale=FALSE)
  errors<-vapply(1:4,function(j) sqrt(mean((z-pca_reconstruct(f,j,original_scale=FALSE))^2)),numeric(1))
  rows<-data.frame(observation_id=rownames(z),squared_residual=rowSums((z-rec)^2),stringsAsFactors=FALSE)
  # Compare spectra as fractions: total inertia is not comparable across units.
  ec<-eigen(stats::cov(x),symmetric=TRUE,only.values=TRUE)$values
  er<-eigen(stats::cor(x),symmetric=TRUE,only.values=TRUE)$values
  scaling<-data.frame(component=1:4,covariance_pve=ec/sum(ec),correlation_pve=er/sum(er))
  cl<-pca_cluster_hierarchical(f,k=k,dims=1:2)
  oc<-if(standardize) pca_ovalles_collins(f,cutoff=cutoff) else NULL
  boot<-aligned<-metrics<-boot_oc<-NULL
  if(nboot>0L) {
    # Synthetic block experiment only: demonstrate the chosen assumption.
    ctl<-pca_boot_control(workers=1L,keep_projections=FALSE)
    boot<-pca_boot_design(pca_boot_plan(f,"block",confirm=TRUE),nboot=nboot,seed=seed,control=ctl)
    aligned<-pca_boot_align(boot,control=ctl)
    metrics<-pca_boot_variable_metrics(aligned,min_valid=10L,min_fraction=.8)
    if(standardize) boot_oc<-pca_boot_oc(aligned,cutoffs=sort(unique(c(.5,cutoff,.7))),min_valid=10L,min_fraction=.8)
  }
  structure(list(settings=list(scenario=scenario,standardize=standardize,angle=angle,
    rank=rank,cutoff=cutoff,k=k,level=level,nboot=nboot,seed=seed),
    data=d,design=g,individual=fi,means=fm,fit=f,
    projection=list(points=z2,direction=v,scores=projected,foot=projected%o%v,
      variance=stats::var(projected),rayleigh=drop(crossprod(v,S2%*%v)),
      maximum=eigen(S2,symmetric=TRUE,only.values=TRUE)$values[1],curve=curve),
    algebra=list(covariance=S,eigenvectors=V,eigenvalues=f$eigenvalues,
      singular_values=sv$d,svd_eigenvalues=eig,
      eigen_residual=max(abs(S%*%V-sweep(V,2L,f$eigenvalues,"*"))),
      score_residual=max(abs(T-z%*%V)),orthogonality_residual=max(abs(crossprod(V)-diag(ncol(V))))),
    reconstruction=list(processed=z,reconstructed=rec,errors=data.frame(rank=1:4,rmse=errors),rows=rows),
    scaling=scaling,cluster=cl,oc=oc,bootstrap=boot,aligned=aligned,
    bootstrap_metrics=metrics,bootstrap_oc=boot_oc,
    interpretation="Constructed data; descriptive teaching only, not field evidence."),class="pca_teach_lab")
}

#' Launch the advanced interactive PCA teaching laboratory
#' @param launch.browser Open the application in a browser.
#' @param ... Arguments passed to shiny::runApp.
#' @param run Return an app object without starting a server when FALSE.
#' @return Shiny application when run is FALSE; otherwise runApp result.
#' @details Local teaching application. Plotly is optional for 3D views.
#'   The original pca_teach_app and scientific Explorer remain unchanged.
#' @examples
#' # Construct the app without opening a browser or starting a server.
#' if (requireNamespace("shiny", quietly = TRUE) &&
#'     requireNamespace("ggplot2", quietly = TRUE)) {
#'   app <- pca_teach_lab_app(run = FALSE)
#'   stopifnot(inherits(app, "shiny.appobj"))
#' }
#' \dontrun{
#' # Launch the interactive app; stop it before running the next example.
#' pca_teach_lab_app()
#' # Run the server locally without opening the browser.
#' pca_teach_lab_app(launch.browser = FALSE, host = "127.0.0.1")
#' }
#' @export
pca_teach_lab_app <- function(launch.browser=TRUE,...,run=TRUE) {
  if(!is.logical(run)||length(run)!=1L||is.na(run)) .pca_stop("run must be scalar logical.")
  .pca_require("shiny","advanced teaching laboratory")
  .pca_require("ggplot2","teaching graphics")
  path<-system.file("shiny","pca_teach_lab","app.R",package="pcaLab")
  if(!nzchar(path)) .pca_stop("Advanced teaching laboratory is missing.")
  e<-new.env(parent=asNamespace("pcaLab"));sys.source(path,envir=e)
  obj<-shiny::shinyApp(e$ui,e$server)
  if(!run) return(obj)
  shiny::runApp(obj,launch.browser=launch.browser,...)
}
