# Integrated analysis snapshot; no browser or reactive dependencies in the core.
.pca_explorer_defaults <- function() list(variables=character(), id="", design="none",
  treatment=character(), block="", unit="", time="", whole_plot="", whole_plot_factors=character(),
  within=character(), level="individual", weight="", unit_policy="error", method="classical",
  scale=TRUE, transform="none", ncomp=2L, seed=123L, cluster="none", k=3L,
  cluster_dims=2L, linkage="ward.D2", eps=.5, minPts=5L, bootstrap=FALSE,
  scheme="iid", confirm=FALSE, nboot=200L, workers=1L, batch_size=32L,
  conf=.95, min_valid=100L, min_fraction=.8, cluster_bootstrap=FALSE, cutoff=.5)

.pca_explorer_settings <- function(settings) {
  d <- .pca_explorer_defaults()
  if (!is.list(settings) || (length(settings) && (is.null(names(settings)) || anyNA(names(settings)) ||
      anyDuplicated(names(settings)) || !all(names(settings) %in% names(d))))) .pca_stop("Unknown or duplicate Explorer settings.")
  for (nm in names(settings)) d[nm] <- settings[nm]
  for (nm in c("variables","treatment","whole_plot_factors","within")) {
    z <- d[[nm]]
    if (!is.character(z) || anyNA(z) || any(!nzchar(z)) || anyDuplicated(z)) .pca_stop("Invalid column selection: ",nm)
  }
  for (nm in c("id","block","unit","time","whole_plot","weight"))
    if (!is.character(d[[nm]]) || length(d[[nm]])!=1L || is.na(d[[nm]])) .pca_stop("Invalid field: ",nm)
  choices <- list(design=c("none","CRD","RCBD","factorial","split_plot","repeated"),
    level=c("individual","means","weighted_means","adjusted_means"),
    unit_policy=c("error","equal_units","equal_rows"),method=c("classical","nipals","randomized","incremental","robust"),
    transform=c("none","log1p","sqrt"),cluster=c("none","hclust","kmeans","pam","clara","dbscan","hdbscan","mclust","fuzzy"),
    linkage=c("ward.D2","average","complete","single","mcquitty"),scheme=c("iid","stratified","unit","block","whole_plot"))
  for(nm in names(choices)) if(!is.character(d[[nm]]) || length(d[[nm]])!=1L || is.na(d[[nm]]) || !d[[nm]] %in% choices[[nm]]) .pca_stop("Invalid option: ",nm)
  for(nm in c("scale","bootstrap","confirm","cluster_bootstrap")) if(!is.logical(d[[nm]]) || length(d[[nm]])!=1L || is.na(d[[nm]])) .pca_stop("Invalid switch: ",nm)
  lim <- list(ncomp=c(1,100),seed=c(0,.Machine$integer.max),k=c(2,100),cluster_dims=c(1,100),minPts=c(2,5000),nboot=c(2,2000),workers=c(1,8),batch_size=c(1,256),min_valid=c(2,2000))
  for(nm in names(lim)) {
    z<-d[[nm]]; b<-lim[[nm]]
    if(!is.numeric(z)||is.complex(z)||length(z)!=1L||!is.finite(z)||z!=floor(z)||z<b[1]||z>b[2]) .pca_stop("Invalid integer: ",nm)
    d[[nm]]<-as.integer(z)
  }
  for(nm in c("eps","conf","min_fraction","cutoff")) if(!is.numeric(d[[nm]])||is.complex(d[[nm]])||length(d[[nm]])!=1L||!is.finite(d[[nm]])) .pca_stop("Invalid numeric setting: ",nm)
  if(d$eps<=0 || d$conf<=0 || d$conf>=1 || d$min_fraction<=0 || d$min_fraction>1 || d$cutoff<.5 || d$cutoff>.7) .pca_stop("Invalid epsilon, confidence, fraction or OC cutoff.")
  if(d$cluster_bootstrap && (!d$bootstrap || d$cluster=="none")) .pca_stop("Cluster bootstrap requires bootstrap and a clustering method.")
  if(d$bootstrap && (!d$confirm || d$method!="classical" || d$min_valid>d$nboot)) .pca_stop("Bootstrap requires confirmed exchangeability, classical PCA and min_valid <= nboot.")
  if(d$design=="none" && d$level!="individual") .pca_stop("Profile PCA requires a design.")
  if(d$design!="none" && d$method!="classical") .pca_stop("Experimental PCA currently requires classical method.")
  if(d$level=="weighted_means" && !nzchar(d$weight)) .pca_stop("Select a positive weight column.")
  if(d$level %in% c("individual","adjusted_means") && d$unit_policy!="error") .pca_stop("Unit weighting applies only to descriptive profiles.")
  d
}

.pca_explorer_numeric <- function(x, name) {
  if(is.factor(x)) x<-as.character(x)
  if(is.character(x)) x<-suppressWarnings(as.numeric(x))
  if(!is.numeric(x)||is.complex(x)||!is.null(dim(x))||any(!is.finite(x))) .pca_stop("Column must contain complete finite numeric values: ",name)
  as.numeric(x)
}

.pca_explorer_contract <- function(data,s) {
  if(!is.data.frame(data)||nrow(data)<2L||nrow(data)>5000L||ncol(data)>200L||anyNA(names(data))||any(!nzchar(names(data)))||anyDuplicated(names(data))) .pca_stop("Expected 2-5000 rows and up to 200 uniquely named columns.")
  if(!all(vapply(data,function(x) is.atomic(x)&&is.null(dim(x))&&!is.complex(x),logical(1)))) .pca_stop("Only atomic columns are supported.")
  if(!length(s$variables)||length(s$variables)>100L||!all(s$variables %in% names(data))) .pca_stop("Select 1-100 existing response columns.")
  opt <- function(x) if(nzchar(x)) x else NULL
  roles<-c(opt(s$id),if(s$design!="none") c(s$treatment,opt(s$block),opt(s$unit),opt(s$time),opt(s$whole_plot),s$within,s$whole_plot_factors),if(s$level=="weighted_means") s$weight)
  if(!all(roles %in% names(data))||length(intersect(s$variables,roles))) .pca_stop("Response and metadata roles must exist and be disjoint.")
  if(s$id!="observation_id"&&"observation_id" %in% names(data)) .pca_stop("Select observation_id explicitly as the identifier or rename it.")
  if(nzchar(s$id) && s$id %in% c(s$treatment,s$block,s$unit,s$time,s$whole_plot,s$weight)) .pca_stop("Observation identifier must be distinct from experimental roles and weights.")
  ids<-if(nzchar(s$id)) as.character(data[[s$id]]) else paste0("obs",seq_len(nrow(data)))
  meta<-data[setdiff(names(data),c(s$variables,"observation_id"))]
  meta$observation_id<-ids
  if(s$design!="none" && nzchar(s$time)) meta[[s$time]]<-.pca_explorer_numeric(data[[s$time]],s$time)
  if(s$level=="weighted_means") meta[[s$weight]]<-.pca_explorer_numeric(data[[s$weight]],s$weight)
  X<-as.data.frame(stats::setNames(lapply(s$variables,function(nm) .pca_explorer_numeric(data[[nm]],nm)),s$variables),check.names=FALSE)
  d<-pca_data(X,observation_id=ids,metadata=meta,missing="fail",constant="fail")
  g<-if(s$design=="none") NULL else pca_design(d,treatment=s$treatment,block=opt(s$block),design=s$design,unit=opt(s$unit),time=opt(s$time),whole_plot=opt(s$whole_plot),whole_plot_factors=s$whole_plot_factors,within=s$within)
  list(data=d,design=g)
}

#' Run a reproducible pcaLab Explorer analysis without a browser
#' @param data Data frame; selected responses must be complete finite numeric columns (numeric strings accepted).
#' @param settings Named list of Explorer settings. Required: variables (response names).
#' @return A list with the committed settings, source data, fit, optional results, tables, stage ledger and session information.
#' @details Defaults: centered scaled classical PCA with two components; seed 123;
#' no design, clustering or bootstrap. See the Explorer vignette for settings.
#' Optional stages report errors and warnings separately; a core fitting failure errors.
#' Experimental adjusted means use additive block effects and full treatment-factor
#' interactions, restricted to CRD, RCBD and factorial designs without repeated units.
#' No uploaded code or arbitrary formula is evaluated. Bootstrap is explicitly opt-in.
#' @examples
#' a <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4]))
#' b <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4], cluster="kmeans"))
#' c <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4],
#'   design="CRD", treatment="Species", level="means"))
#' @export
pca_explorer_analyze <- function(data, settings=list()) {
  s<-.pca_explorer_settings(settings); ct<-.pca_explorer_contract(data,s)
  rng_kind<-RNGkind(); logs<-list()
  stage<-function(name,fun,required=FALSE) {
    w<-character(); start<-proc.time()[[3L]]
    val<-tryCatch(withCallingHandlers(fun(),warning=function(e) {w<<-c(w,conditionMessage(e));invokeRestart("muffleWarning")}),error=identity)
    status<-if(inherits(val,"error")) "failed" else if(length(w)) "warning" else "ok"
    logs[[length(logs)+1L]]<<-data.frame(stage=name,status=status,message=if(inherits(val,"error")) conditionMessage(val) else "",warnings=paste(unique(w),collapse=" | "),seconds=proc.time()[[3L]]-start,stringsAsFactors=FALSE)
    if(inherits(val,"error")) {if(required) stop(val); return(NULL)}
    val
  }
  fit<-stage("fit",function() .pca_boot_rng(s$seed,function() {
    if(is.null(ct$design)) {
      if(s$ncomp>min(nrow(ct$data$data)-1L,ncol(ct$data$data))) .pca_stop("Requested rank exceeds centered matrix dimensions.")
      return(pca_fit(ct$data,method=s$method,scale=s$scale,ncomp=s$ncomp,transform=s$transform))
    }
    args<-list(data=ct$data,design=ct$design,level=s$level,scale=s$scale,ncomp=s$ncomp,transform=s$transform,unit_policy=s$unit_policy)
    if(s$level=="weighted_means") args$weights<-s$weight
    if(s$level=="adjusted_means") {
      if(!s$design %in% c("CRD","RCBD","factorial")||nzchar(s$unit)||nzchar(s$time)) .pca_stop("Explorer adjusted means support only independent CRD, RCBD or factorial designs; use the R API for complex models.")
      vars<-c(s$treatment,if(nzchar(s$block)) s$block)
      if(any(vars!=make.names(vars))||any(vars==".")) .pca_stop("Adjusted means require syntactic factor names.")
      args$formula<-stats::reformulate(c(paste(s$treatment,collapse="*"),if(nzchar(s$block)) s$block))
    }
    do.call(pca_experiment,args)
  }),TRUE)
  if(fit$ncomp!=s$ncomp) .pca_stop("Engine did not retain the requested number of components.")
  tables<-list(data_audit=ct$data$audit,scores=data.frame(observation_id=rownames(fit$scores),fit$scores,check.names=FALSE),
    eigenvalues=data.frame(component=colnames(fit$scores),eigenvalue=fit$eigenvalues,variance_explained=fit$variance_explained))
  if(!is.null(ct$design)) {
    tables$experimental_scores<-pca_experiment_scores(fit)
    au<-pca_design_audit(ct$design)
    tables$design_summary<-data.frame(design=s$design,observations=au$n_observations,units=au$n_units,flags=paste(au$flags,collapse=" | "),exchangeability="not_assessed")
  }
  if(!is.null(fit$loadings)) tables$loadings<-data.frame(variable=rownames(fit$loadings),fit$loadings,check.names=FALSE)
  metrics<-oc<-cl<-boot<-aligned<-bm<-bo<-bc<-NULL
  if(s$method=="classical") {
    metrics<-stage("variable_metrics",function() pca_variable_metrics(fit))
    if(!is.null(metrics)) {tables$variable_axis<-metrics$axis;tables$variable_joint<-metrics$variable}
    if(s$scale) {oc<-stage("ovalles_collins",function() pca_ovalles_collins(fit,cutoff=s$cutoff));if(!is.null(oc)) tables$oc_axis<-oc$axis}
  }
  opts<-if(s$cluster=="hclust") list(linkage=s$linkage) else if(s$cluster=="dbscan") list(eps=s$eps,minPts=s$minPts) else if(s$cluster=="hdbscan") list(minPts=s$minPts) else list()
  k<-if(s$cluster %in% c("dbscan","hdbscan")) NULL else s$k
  dims<-seq_len(s$cluster_dims)
  if(s$cluster!="none") {
    cl<-stage("clustering",function() .pca_boot_rng(s$seed,function() do.call(pca_cluster,c(list(x=fit,method=s$cluster,k=k,dims=dims),opts))))
    if(!is.null(cl)) {
      tables$clusters<-cl$membership
      if(!is.null(cl$membership_matrix)) tables$membership<-data.frame(observation_id=cl$observation_id,cl$membership_matrix,check.names=FALSE)
      cv<-stage("cluster_validation",function() pca_cluster_validate(cl))
      if(!is.null(cv)) tables$cluster_validation<-cv$metrics
    }
  }
  if(s$bootstrap) {
    ctl<-pca_boot_control(workers=s$workers,batch_size=s$batch_size,max_result_bytes=256*1024^2,keep_projections=FALSE)
    boot<-stage("bootstrap",function() {
      if(as.double(nrow(ct$data$data))*s$ncomp*s$nboot>1e7) .pca_stop("Explorer bootstrap workspace exceeds its 10 million score-entry guard.")
      pca_boot_design(pca_boot_plan(fit,s$scheme,confirm=s$confirm),nboot=s$nboot,seed=s$seed,control=ctl)
    })
    if(!is.null(boot)) {
      tables$bootstrap_ledger<-boot$ledger
      aligned<-stage("alignment",function() pca_boot_align(boot,control=ctl))
      if(!is.null(aligned)) {
        tables$alignment_ledger<-aligned$ledger
        bm<-stage("bootstrap_metrics",function() pca_boot_variable_metrics(aligned,conf=s$conf,min_valid=s$min_valid,min_fraction=s$min_fraction))
        if(!is.null(bm)) {tables$bootstrap_axis<-bm$axis;tables$bootstrap_joint<-bm$subspace}
        if(s$scale) {bo<-stage("bootstrap_oc",function() pca_boot_oc(aligned,cutoffs=sort(unique(c(signif(seq(.5,.7,.01),15),s$cutoff))),conf=s$conf,min_valid=s$min_valid,min_fraction=s$min_fraction));if(!is.null(bo)) tables$bootstrap_oc<-bo$axis}
      }
      if(s$cluster_bootstrap&&!is.null(cl)) {
        bc<-stage("cluster_bootstrap",function() do.call(pca_boot_cluster,c(list(boot=boot,method=s$cluster,k=k,dims=dims,seed=s$seed,min_pair_count=s$min_valid,max_consensus_bytes=128*1024^2,control=ctl),opts)))
        if(!is.null(bc)) {tables$cluster_boot_ledger<-bc$ledger;tables$jaccard<-bc$jaccard_summary;tables$agreement<-bc$agreement;tables$cluster_boot_reference<-data.frame(observation_id=bc$observation_id,cluster=bc$reference)}
      }
    }
  }
  ledger<-do.call(rbind,logs);tables$stage_ledger<-ledger
  structure(list(settings=s,source=data,fit=fit,design=ct$design,metrics=metrics,oc=oc,cluster=cl,
    bootstrap=boot,aligned=aligned,bootstrap_metrics=bm,bootstrap_oc=bo,cluster_bootstrap=bc,
    tables=tables,ledger=ledger,version=as.character(utils::packageVersion("pcaLab")),rng_kind=rng_kind,session=utils::sessionInfo()),class="pca_explorer_result")
}

#' Launch the integrated pcaLab Explorer
#' @param launch.browser Open a browser when running the app.
#' @param ... Arguments passed to shiny::runApp (for local use).
#' @param run If FALSE, return a Shiny application object without starting a server.
#' @return A Shiny application when run is FALSE; otherwise the result of runApp.
#' @details Local interactive research workflow; not a hardened public hosting service.
#' @examples
#' # Construct the app without opening a browser or starting a server.
#' if (requireNamespace("shiny", quietly = TRUE) &&
#'     requireNamespace("ggplot2", quietly = TRUE)) {
#'   app <- pca_explorer_app(run = FALSE)
#'   stopifnot(inherits(app, "shiny.appobj"))
#' }
#' \dontrun{
#' # Launch the interactive app; stop it before running the next example.
#' pca_explorer_app()
#' # Run the server locally without opening the browser.
#' pca_explorer_app(launch.browser = FALSE, host = "127.0.0.1")
#' }
#' @export
pca_explorer_app <- function(launch.browser=TRUE,...,run=TRUE) {
  .pca_require("shiny","pcaLab Explorer")
  .pca_require("ggplot2","Explorer scientific graphics")
  path<-system.file("shiny","pca_explorer","app.R",package="pcaLab")
  if(!nzchar(path)) .pca_stop("Explorer application is missing from the installation.")
  app<-new.env(parent=asNamespace("pcaLab")); sys.source(path,envir=app)
  obj<-shiny::shinyApp(app$ui,app$server)
  if(!isTRUE(run)) return(obj)
  shiny::runApp(obj,launch.browser=launch.browser,...)
}
