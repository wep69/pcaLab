# Case bootstrap from original data, with explicit sampling-unit assumptions.
# Alignment and confidence intervals are deliberately deferred to 06B/06C.
.pca_boot_integer <- function(x, label, min = 1L) {
  if (!is.numeric(x) || is.complex(x) || length(x) != 1L || !is.finite(x) ||
      x != floor(x) || x < min || x > .Machine$integer.max) .pca_stop(label, " must be a valid integer >= ", min, ".")
  as.integer(x)
}

.pca_boot_rng <- function(seed, fun) {
  if (is.null(seed)) return(fun())
  seed <- .pca_boot_integer(seed, "seed", 0L)
  old <- .pca_exec_rng_state()
  on.exit(.pca_exec_restore_rng(old),add=TRUE)
  set.seed(seed)
  fun()
}

.pca_boot_keys <- function(m, cols) {
  if (!length(cols)) return(rep("all", nrow(m)))
  do.call(paste, c(unname(lapply(m[, cols, drop = FALSE], function(x) match(x, unique(x)))), sep = ":"))
}

.pca_boot_cells_equal <- function(a, b, cols) {
  if (!length(cols)) return(TRUE)
  a <- unique(a[, cols, drop = FALSE]); b <- unique(b[, cols, drop = FALSE])
  if (nrow(a) != nrow(b)) return(FALSE)
  all(vapply(seq_len(nrow(a)), function(i) {
    hit <- rep(TRUE, nrow(b))
    for (nm in cols) hit <- hit & as.character(b[[nm]]) == as.character(a[[nm]][i])
    sum(hit) == 1L
  }, logical(1)))
}

#' Define an explicit case-bootstrap plan for classical PCA
#' @param fit Centered classical PCA or pca_experiment fit.
#' @param scheme Explicit sampling scheme: iid, stratified, unit, block, whole_plot.
#' @param confirm TRUE only after reviewing exchangeability of sampling units.
#' @return A pca_boot_plan with source fit, sampling groups, strata and assumptions.
#' @details iid samples rows without design dependence; stratified samples single-row
#' units within treatment cells; unit samples entire units within between-treatment
#' and block strata; block samples entire blocks without stratification; whole_plot
#' samples entire whole plots within block and whole-plot treatment strata.
#' At least two sampling units per stratum are required. Fixed block strata with
#' one unit per treatment cannot use unit sampling. Block sampling targets a
#' population of exchangeable blocks, not conditional inference for fixed blocks.
#' Arbitrary crossed random effects and unsupported nesting are rejected.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
#' pca_boot_plan(f, "iid", confirm=TRUE)$audit
#' d <- pca_data(iris[,1:4], metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
#' f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
#' pca_boot_plan(f,"stratified",confirm=TRUE)$audit
#' m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
#' d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
#' f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
#' pca_boot_plan(f,"block",confirm=TRUE)$audit
#'
#' # Negative control: a sampling design must be explicitly confirmed.
#' f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
#' rejected <- try(pca_boot_plan(f, "iid", confirm = FALSE), silent = TRUE)
#' stopifnot(inherits(rejected, "try-error"))
#' @export
pca_boot_plan <- function(fit, scheme, confirm = FALSE) {
  scheme <- match.arg(scheme, c("iid","stratified","unit","block","whole_plot"))
  if (!identical(confirm, TRUE)) .pca_stop("Set confirm=TRUE only after reviewing sampling-unit exchangeability and the target population.")
  if (!inherits(fit,"pca_fit") || !identical(fit$method,"classical") ||
      !identical(pca_object_audit(fit)$status,"current_schema") || !isTRUE(fit$preprocessing$center) ||
      !is.null(fit$extra$structured_effect)) .pca_stop("A valid centered classical PCA fit is required.")
  pca_variable_metrics(fit)
  if (.pca_is_experiment(fit)) {
    s <- .pca_level_source(fit); d <- s$data; g <- s$design
  } else {
    if (!is.null(fit$extra$design_contract)) .pca_stop("Recreate attached-design fits with pca_experiment before bootstrap.")
    d <- fit$preprocessing$data_contract %||% pca_data(fit$data, missing="fail")
    g <- NULL; s <- list(level="unstructured")
  }
  if (anyNA(d$data) || any(d$audit$constant)) .pca_stop("Complete nonconstant original data required.")
  m <- d$metadata; ids <- m$observation_id
  units <- if (is.null(g)) ids else g$unit_id[match(ids,g$metadata$observation_id)]
  primary <- units; strata_cols <- character(); relabel <- character()
  if (is.null(g)) {
    if (scheme != "iid") .pca_stop("Only iid is available without an experimental design.")
  } else {
    pca_validate_design(g,d)
    if (length(setdiff(g$random,c(g$block,g$unit,g$whole_plot))) ||
        length(setdiff(names(g$nested),c(g$unit,g$whole_plot))) ||
        any(!unlist(g$nested,use.names=FALSE) %in% c(g$block,g$whole_plot,g$treatment)))
      .pca_stop("Unsupported random or nested sampling structure; explicit hierarchical extension is required.")
    model_random <- unique(c(g$random, if (s$level == "adjusted_means") s$profiles$random))
    between <- setdiff(g$treatment,g$within)
    if (scheme %in% c("iid","stratified")) {
      if (isTRUE(g$audit$row_iid_blocked_by_structure) || length(g$time) || length(g$within))
        .pca_stop("Row sampling is incompatible with this design; use unit, block or whole_plot.")
      if (scheme == "iid" && s$level != "individual") .pca_stop("Mean-profile fits require a design-preserving scheme.")
      primary <- ids
      if (scheme == "stratified") strata_cols <- between
    } else if (scheme == "unit") {
      if (length(g$whole_plot)) .pca_stop("Unit sampling alone breaks whole-plot dependence.")
      if (length(model_random) && !all(model_random %in% g$unit)) .pca_stop("Unit sampling cannot represent random block variation.")
      strata_cols <- unique(c(g$block,between))
    } else if (scheme == "block") {
      if (!length(g$block)) .pca_stop("Block scheme requires declared blocks.")
      primary <- as.character(m[[g$block]]); relabel <- g$block
    } else {
      if (!length(g$whole_plot)) .pca_stop("whole_plot scheme requires declared whole plots.")
      if (length(g$block) && g$block %in% model_random) .pca_stop("Random block variation requires block sampling.")
      primary <- as.character(m[[g$whole_plot]])
      strata_cols <- unique(c(g$block,g$whole_plot_factors))
    }
    relabel <- unique(c(relabel,g$whole_plot,g$unit))
    if (length(intersect(relabel,setdiff(g$fixed,g$block)))) .pca_stop("Relabelled sampling identifiers cannot be fixed treatment/covariate effects.")
    if (s$level == "adjusted_means" && length(intersect(relabel,setdiff(all.vars(stats::as.formula(s$profiles$formula)),g$block))))
      .pca_stop("Adjusted model uses relabelled identifiers as fixed effects.")
  }
  key <- .pca_boot_keys(m,strata_cols)
  .pca_design_constant(data.frame(stratum=key),"stratum",primary,"Bootstrap strata")
  clusters <- unique(primary); first <- match(clusters,primary)
  strata <- split(seq_along(clusters), match(key[first],unique(key[first])))
  if (any(lengths(strata)<2L)) .pca_stop("At least two sampling units per stratum are required; no degenerate stratum bootstrap.")
  structure(list(schema_version=1L,fit=fit,scheme=scheme,clusters=clusters,
    rows=split(seq_along(primary),factor(match(primary,clusters),levels=seq_along(clusters))),
    strata=strata,strata_columns=strata_cols,relabel=relabel,level=s$level,
    audit=list(n_sampling_units=length(clusters),n_strata=length(strata),
      units_per_stratum=lengths(strata),n_source_rows=nrow(m),
      assumption="user_confirmed_not_verified",target=if(scheme=="block") "exchangeable_block_population" else "empirical_sampling_units_within_strata",
      inference="not_calibrated",preprocessing="refit_original_scale")),class="pca_boot_plan")
}

.pca_boot_check_plan <- function(plan) {
  if (!inherits(plan,"pca_boot_plan") || !identical(plan$schema_version,1L)) .pca_stop("Expected a pca_boot_plan.")
  rebuilt <- pca_boot_plan(plan$fit,plan$scheme,confirm=TRUE)
  if (!identical(plan,rebuilt)) .pca_stop("Stale or modified bootstrap plan.")
  invisible(TRUE)
}

.pca_boot_draw <- function(plan) {
  f <- plan$fit; pp <- f$preprocessing
  s <- if (.pca_is_experiment(f)) .pca_level_source(f) else list(data=pp$data_contract %||% pca_data(f$data,missing="fail"),design=NULL,level="unstructured")
  d <- s$data; g <- s$design
  chosen <- unlist(lapply(plan$strata,function(j) j[sample.int(length(j),length(j),replace=TRUE)]),use.names=FALSE)
  rows <- plan$rows[chosen]; idx <- unlist(rows,use.names=FALSE)
  copy <- rep(seq_along(rows),lengths(rows)); m <- d$metadata[idx,,drop=FALSE]
  old_ids <- m$observation_id
  m$observation_id <- sprintf("BootRow%09d",seq_along(idx)); rownames(m) <- NULL
  for (nm in plan$relabel) {
    # One new ID for each original lower-level entity within each sampled copy.
    code <- match(m[[nm]],unique(m[[nm]]))
    m[[nm]] <- sprintf("BootID%09d",match(paste(copy,code,sep=":"),unique(paste(copy,code,sep=":"))))
  }
  X <- d$data[idx,,drop=FALSE]; rownames(X) <- m$observation_id
  bd <- pca_data(X,metadata=m,variable_metadata=d$variable_metadata,missing="fail",constant="flag")
  bg <- if (is.null(g)) NULL else do.call(pca_design,c(list(data=bd),g[setdiff(names(formals(pca_design)),"data")]))
  map <- data.frame(observation_id=m$observation_id,source_observation_id=old_ids,
    source_row=idx,source_sampling_unit=rep(plan$clusters[chosen],lengths(rows)),
    sampling_copy=copy,stringsAsFactors=FALSE)
  list(data=bd,design=bg,map=map,chosen=plan$clusters[chosen],source=s)
}

#' Draw one design-preserving bootstrap sample
#' @param plan A plan from pca_boot_plan.
#' @param seed Optional nonnegative integer seed; restores caller RNG state when supplied.
#' @return Original-scale sampled data, reconstructed design, and source mapping.
#' @details Repeated units and lower-level entities receive new identifiers in
#' each independent sampled copy; all rows of a sampled entity are retained.
#' @examples
#' f <- pca_fit(iris[,1:4],ncomp=2)
#' pca_boot_sample(pca_boot_plan(f,"iid",TRUE),seed=1)$map
#' d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
#' f <- pca_experiment(d,pca_design(d,"trt"),ncomp=2)
#' pca_boot_sample(pca_boot_plan(f,"stratified",TRUE),seed=2)$data$metadata
#' m <- expand.grid(day=1:3,plot=1:6); m$trt <- rep(rep(LETTERS[1:2],each=3),each=3)
#' m$observation_id <- paste0("p",1:18)
#' d <- pca_data(cbind(y=1:18,z=sin(1:18)),observation_id=m$observation_id,metadata=m)
#' f <- pca_experiment(d,pca_design(d,"trt",unit="plot",time="day",design="repeated"),ncomp=1)
#' pca_boot_sample(pca_boot_plan(f,"unit",TRUE),seed=3)$design$audit$n_units
#' @export
pca_boot_sample <- function(plan, seed = NULL) {
  .pca_boot_check_plan(plan)
  .pca_boot_rng(seed,function() { b <- .pca_boot_draw(plan); b$source <- NULL; b })
}

.pca_boot_refit_design <- function(plan,b) {
  f <- plan$fit; pp <- f$preprocessing; s <- b$source
  args <- list(data=b$data,center=TRUE,scale=pp$scale_method,ncomp=f$ncomp,transform=pp$transform)
  if (any(b$data$audit$constant)) .pca_stop("Constant original response in bootstrap sample.")
  if (is.null(b$design)) fb <- do.call(pca_fit,args) else {
    args$design <- b$design; args$level <- s$level
    if (s$level != "individual" && !.pca_boot_cells_equal(s$data$metadata,b$data$metadata,unique(c(s$design$treatment,s$design$time))))
      .pca_stop("Bootstrap sample lost original treatment/time cell support.")
    if (s$level %in% c("means","weighted_means")) {
      args$unit_policy <- s$profiles$unit_policy
      if (s$level == "weighted_means") {
        mem <- s$profiles$membership
        args$weights <- stats::setNames(mem$input_weight[match(b$map$source_observation_id,mem$observation_id)],b$map$observation_id)
      }
    } else if (s$level == "adjusted_means") {
      a <- s$profiles; args$formula <- stats::as.formula(a$formula,env=baseenv()); args$random <- a$random
      args$marginal_weights <- a$marginal_weights; args$at <- a$at
    }
    fb <- do.call(pca_experiment,args)
  }
  if (fb$ncomp != f$ncomp || !identical(rownames(fb$loadings),rownames(f$loadings))) .pca_stop("Retained dimension or variable identity changed.")
  met <- pca_variable_metrics(fb)
  if (any(!is.finite(met$axis$correlation_loading))) .pca_stop("Undefined correlation loading in bootstrap sample.")
  fb
}

#' Refit PCA under a design-preserving case bootstrap
#' @param plan A validated pca_boot_plan.
#' @param nboot Number of attempted samples (no replacement of failed attempts).
#' @param seed Optional nonnegative integer seed.
#' @param keep_fits Keep complete successful fits in addition to compact geometry.
#' @param control Optional execution settings from pca_boot_control.
#' @return List of unaligned draws, per-attempt status, sampling maps and settings.
#' @details Refits original-scale aggregation, model means, preprocessing and PCA.
#' Failed or warning-producing draws are retained in the ledger, not retried.
#' Eigenvalues, loadings, correlations and scores are in raw draw-specific order.
#' No confidence intervals or component matching are calculated here. Full fits
#' can be large; use small nboot during exploratory checks. The bootstrap is
#' conditional on the specified empirical sampling scheme, not a randomization test.
#' @examples
#' f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
#' pca_boot_design(pca_boot_plan(f,"iid",TRUE),nboot=5,seed=1)$ledger
#' d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
#' f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
#' pca_boot_design(pca_boot_plan(f,"stratified",TRUE),nboot=5,seed=2)$n_valid
#' m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
#' d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
#' f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
#' pca_boot_design(pca_boot_plan(f,"block",TRUE),nboot=5,seed=3)$ledger
#' @export
pca_boot_design <- function(plan, nboot = 999L, seed = NULL, keep_fits = FALSE,
                            control = NULL) {
  .pca_boot_check_plan(plan); nboot <- .pca_boot_integer(nboot,"nboot")
  control <- .pca_boot_control_check(control)
  if (!is.logical(keep_fits) || length(keep_fits)!=1L || is.na(keep_fits)) .pca_stop("keep_fits must be TRUE or FALSE.")
  if (RNGkind()[2L]=="Box-Muller") .pca_stop("Box-Muller RNG has hidden cached state; use another normal.kind.")
  .pca_boot_rng(seed,function() {
    rng <- RNGkind(); initial_state <- get0(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
    draw_seeds <- sample.int(.Machine$integer.max,nboot,replace=FALSE)
    draws <- vector("list",nboot); maps <- vector("list",nboot)
    ledger <- data.frame(attempt=seq_len(nboot),seed=draw_seeds,status=rep("failed",nboot),reason=rep("",nboot),n_rows=rep(NA_integer_,nboot),stringsAsFactors=FALSE)
    context <- list(plan=plan,keep_fits=keep_fits,seeds=draw_seeds,kind=rng)
    execution <- .pca_exec_batches(nboot,control,".pca_exec_refit_attempt",context,function(i,z) {
      if (!is.null(z$map)) { maps[i] <<- list(z$map); ledger$n_rows[i] <<- z$n_rows }
      if (is.null(z$draw)) ledger$reason[i] <<- z$reason else {
        draws[i] <<- list(z$draw); ledger$status[i] <<- "valid"
      }
    })
    n_valid <- sum(ledger$status=="valid")
    structure(list(schema_version=1L,plan=plan,draws=draws,maps=maps,ledger=ledger,
      n_attempted=nboot,n_valid=n_valid,valid_fraction=n_valid/nboot,seed=seed,
      rng_kind=rng,initial_rng_state=initial_state,R_version=R.version.string,
      package_version=.pca_fit_version(),alignment="not_aligned",inference="not_calibrated",
      keep_fits=keep_fits,execution=execution),class="pca_design_bootstrap")
  })
}

.pca_exec_refit_attempt <- function(i,context) {
  b <- NULL; plan <- context$plan
  result <- tryCatch(withCallingHandlers(.pca_exec_task_rng(context$seeds[i],context$kind,function() {
    b <<- .pca_boot_draw(plan)
    fb <- .pca_boot_refit_design(plan,b)
    list(eigenvalues=fb$eigenvalues,full_eigenvalues=fb$extra$singular_values^2/(nrow(fb$processed_data)-1),
      variance_explained=fb$variance_explained,loadings=fb$loadings,scores=fb$scores,
      correlation_loadings=fb$correlation_loadings,center=fb$preprocessing$center_vector,
      scale=fb$preprocessing$scale_vector,processed_sd=apply(fb$processed_data,2L,stats::sd),
      total_inertia=fb$extra$total_variance,active_metadata=fb$preprocessing$data_contract$metadata,
      fit=if(context$keep_fits) fb else NULL)
  }),warning=function(w) .pca_stop("Bootstrap warning: ",conditionMessage(w))),error=function(e)e)
  failed <- inherits(result,"error")
  list(draw=if(failed) NULL else result,reason=if(failed) conditionMessage(result) else "",
    map=if(is.null(b)) NULL else b$map,n_rows=if(is.null(b)) NA_integer_ else nrow(b$data$data))
}
