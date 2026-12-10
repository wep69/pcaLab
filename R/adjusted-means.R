# Model-based marginal profiles; separate from descriptive aggregation and ASCA.
#' Estimate adjusted treatment profiles for PCA
#' @param data A complete pca_data contract.
#' @param design A compatible pca_design contract.
#' @param formula Explicit one-sided fixed-effects formula (metadata variables,
#'   main effects and interactions only).
#' @param random Character vector of declared grouping columns for random intercepts.
#' @param marginal_weights Equal or proportional reference-grid factor weights.
#' @param at Named list of scalar reference values for numeric covariates. Unspecified
#'   numeric covariates are evaluated at their overall observed means.
#' @return A pca_adjustment object containing adjusted data, observed cell membership,
#'   model diagnostics and marginal means with model-based standard errors.
#' @details Uses separate Gaussian linear models per response (lm or lmer REML),
#'   with emmeans on the original scale. Treatment and time are categorical.
#'   Only observed treatment/time cells are returned. Rank-deficient fixed models,
#'   nonestimable means, singular fits, fit warnings and repeated subsamples are
#'   rejected. Random intercepts do not establish a suitable temporal covariance.
#'   Marginal standard errors are not uncertainty intervals for PCA.
#' @examples
#' if (requireNamespace("emmeans", quietly = TRUE)) {
#'   m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
#'   d <- pca_data(iris[,1:4], metadata=m)
#'   pca_adjusted_means(d, pca_design(d,"trt"), ~trt)$data$data
#'   m$cov <- rep(1:50,3)
#'   d <- pca_data(d$data, metadata=m)
#'   pca_adjusted_means(d,pca_design(d,"trt"),~trt+cov,at=list(cov=25))$means
#'   m <- expand.grid(trt=LETTERS[1:3], block=1:4); m <- m[-1,]
#'   m$observation_id <- paste0("p",seq_len(nrow(m)))
#'   d <- pca_data(cbind(y=seq_len(nrow(m))^2,z=sin(seq_len(nrow(m)))),
#'                 observation_id=m$observation_id,metadata=m)
#'   pca_adjusted_means(d,pca_design(d,"trt","block","RCBD"),~trt+block)$data$data
#' }
#' @export
pca_adjusted_means <- function(data, design, formula, random = character(),
                               marginal_weights = c("equal", "proportional"), at = list()) {
  pca_validate_data(data); pca_validate_design(design, data)
  if (anyNA(data$data)) .pca_stop("Adjusted means require complete responses; no rows are dropped.")
  if (!requireNamespace("emmeans", quietly = TRUE)) .pca_stop("Install optional package 'emmeans' for adjusted means.")
  marginal_weights <- match.arg(marginal_weights)
  m <- data$metadata
  cells <- unique(c(design$treatment, design$time))
  if (!all(design$treatment %in% design$fixed)) .pca_stop("Adjusted profiles require fixed treatment factors.")
  if (!inherits(formula,"formula") || length(formula)!=2L || "." %in% all.vars(formula))
    .pca_stop("Supply an explicit one-sided fixed formula without '.'.")
  trm <- stats::terms(formula, data=m)
  factors <- attr(trm,"factors")
  vars <- rownames(factors)[rowSums(factors != 0) > 0]
  # Restrict the initial backend to plain metadata terms; no offsets, calls or transformations.
  if (!all(vars %in% names(m)) || !all(vars == make.names(vars)) ||
      !setequal(vars, all.vars(formula)) || attr(trm,"intercept") != 1L ||
      length(attr(trm,"offset")) || !all(c(cells,design$fixed) %in% vars) ||
      any(c("observation_id", ".pca_response") %in% vars))
    .pca_stop("Fixed formula must contain all declared fixed factors and treatment/time columns, using plain metadata terms and an intercept.")
  if (!is.character(random) || anyNA(random) || anyDuplicated(random) ||
      !all(random %in% unique(c(design$random,design$block,design$unit,design$whole_plot))) ||
      !all(random == make.names(random)) || length(intersect(random,vars)) ||
      !all(design$random %in% random)) .pca_stop("Random intercept columns must be declared, distinct from fixed terms, and include declared random factors.")
  if (length(design$block) && !all(design$block %in% c(vars,random))) .pca_stop("Include the declared block in fixed or random terms.")
  if (design$audit$potential_pseudoreplication) .pca_stop("Multiple rows per unit/occasion require a separate justified subsampling model or aggregation.")
  if (design$audit$repeated_occasions && !all(design$unit %in% random)) .pca_stop("Repeated occasions require the declared unit as a random intercept.")
  if (!all(design$whole_plot %in% random)) .pca_stop("Split plots require the declared whole plot as a random intercept.")
  if (length(random) && !requireNamespace("lme4", quietly=TRUE)) .pca_stop("Install optional package 'lme4' for random intercept models.")
  if (".pca_response" %in% names(m)) .pca_stop("Reserved metadata name .pca_response.")
  categorical <- unique(c(cells,design$block,design$fixed,random))
  for (nm in unique(c(vars,random))) {
    z <- m[[nm]]
    if (anyNA(z) || !is.null(dim(z)) || is.complex(z) || (is.numeric(z) && any(!is.finite(z))))
      .pca_stop("Invalid model metadata: ",nm)
    if (nm %in% categorical || is.character(z) || is.factor(z) || is.logical(z)) {
      m[[nm]] <- factor(as.character(z))
      if (nlevels(m[[nm]]) < 2L) .pca_stop("Model factor needs at least two levels: ",nm)
    } else if (!is.numeric(z)) .pca_stop("Unsupported model covariate: ",nm)
  }
  numeric_vars <- vars[vapply(m[vars],is.numeric,logical(1))]
  if (!is.list(at) || (length(at) && (is.null(names(at)) || anyDuplicated(names(at)) || !all(names(at) %in% numeric_vars))))
    .pca_stop("at must be a named list of numeric covariate reference values.")
  for (nm in numeric_vars) {
    if (is.null(at[[nm]])) at[[nm]] <- mean(m[[nm]])
    v <- at[[nm]]
    if (!is.numeric(v) || is.complex(v) || length(v)!=1L || !is.finite(v) || v<min(m[[nm]]) || v>max(m[[nm]]))
      .pca_stop("Reference value must be finite and within observed range: ",nm)
  }
  fixed <- stats::as.formula(paste(".pca_response",paste(deparse(formula),collapse=" ")),env=environment())
  mm <- stats::model.matrix(formula,m)
  if (qr(mm)$rank < ncol(mm) || nrow(mm)<=ncol(mm)) .pca_stop("Rank-deficient fixed model or no residual degrees of freedom.")
  if (length(random)) {
    for (nm in random) if (nlevels(m[[nm]]) >= nrow(m)) .pca_stop("Random grouping factor has no repeated rows: ",nm)
    fixed <- stats::as.formula(paste(paste(deparse(fixed),collapse=" "),
                    paste0("(1 | ",random,")",collapse=" + "),sep=" + "),env=environment())
  }
  a <- pca_aggregate(data,design,unit_policy="equal_rows")
  groups <- a$groups
  membership <- a$membership[,c("observation_id",".pca_group_id",".pca_unit_id"),drop=FALSE]
  # Exact cell tuple comparison; avoid ambiguous delimiter-joined raw levels.
  cell_index <- function(tab) vapply(seq_len(nrow(groups)),function(i) {
    hit <- rep(TRUE,nrow(tab))
    for (nm in cells) hit <- hit & as.character(tab[[nm]]) == as.character(groups[[nm]][i])
    j <- which(hit)
    if (length(j)!=1L) .pca_stop("Adjusted reference grid does not uniquely match observed cells.")
    j
  },integer(1))
  Y <- matrix(NA_real_,nrow(groups),ncol(data$data),dimnames=list(groups$observation_id,colnames(data$data)))
  tables <- diagnostics <- vector("list",ncol(Y))
  for (j in seq_len(ncol(Y))) {
    m$.pca_response <- data$data[,j]
    response <- colnames(Y)[j]
    model <- withCallingHandlers(
      if (length(random)) lme4::lmer(fixed,data=m,REML=TRUE,na.action=stats::na.fail)
      else stats::lm(fixed,data=m,na.action=stats::na.fail),
      warning=function(w) .pca_stop("Model warning for ",response,": ",conditionMessage(w)))
    if (length(random) && (lme4::isSingular(model) || length(model@optinfo$conv$lme4$messages) ||
         !isTRUE(model@optinfo$conv$opt == 0))) .pca_stop("Singular or nonconverged model for ",response,".")
    notes <- character()
    args <- list(object=model,specs=cells,weights=marginal_weights,at=at,data=m,
                 type="link")
    if (length(random)) args$lmer.df <- "asymptotic"
    tab <- withCallingHandlers(as.data.frame(summary(do.call(emmeans::emmeans,args),infer=c(FALSE,FALSE))),
      warning=function(w) .pca_stop("Marginal mean warning for ",response,": ",conditionMessage(w)),
      message=function(w) {notes <<- c(notes,conditionMessage(w)); invokeRestart("muffleMessage")})
    tab <- tab[cell_index(tab),,drop=FALSE]
    if (!all(c("emmean","SE","df") %in% names(tab)) || nrow(tab)!=nrow(groups) || any(!is.finite(tab$emmean)) || any(!is.finite(tab$SE))) .pca_stop("Nonestimable adjusted mean or standard error for ",response,".")
    Y[,j] <- tab$emmean
    tables[[j]] <- data.frame(observation_id=groups$observation_id,variable_id=response,
                              estimate=tab$emmean,SE=tab$SE,df=tab$df,stringsAsFactors=FALSE)
    diagnostics[[j]] <- list(variable_id=response,engine=if(length(random)) "lmer_REML" else "lm",
                             n=stats::nobs(model),residual_sd=stats::sigma(model),notes=notes,
                             singular=FALSE,fit_warnings=character())
  }
  out <- pca_data(Y,metadata=groups,variable_metadata=data$variable_metadata,missing="fail",constant="flag")
  structure(list(schema_version=1L,data=out,groups=groups,membership=membership,
    source_data=data,source_design=design,formula=paste(deparse(formula),collapse=" "),random=random,
    marginal_weights=marginal_weights,at=at,means=do.call(rbind,tables),diagnostics=diagnostics,
    adjustment="model_marginal_means",inference="not_assessed",
    backend_versions=c(emmeans=as.character(utils::packageVersion("emmeans")),
       if(length(random)) c(lme4=as.character(utils::packageVersion("lme4"))))),class="pca_adjustment")
}

.pca_validate_adjustment <- function(a,contract) {
  if (!inherits(a,"pca_adjustment") || !identical(a$schema_version,1L) || !identical(a$data,contract))
    .pca_stop("Invalid adjusted profile contract.")
  pca_validate_data(a$data); pca_validate_data(a$source_data); pca_validate_design(a$source_design,a$source_data)
  b <- pca_aggregate(a$source_data,a$source_design,unit_policy="equal_rows")
  if (!identical(a$groups,b$groups) || !identical(a$data$metadata,b$groups) ||
      !identical(a$membership,b$membership[,c("observation_id",".pca_group_id",".pca_unit_id"),drop=FALSE]) ||
      !identical(a$data$variable_metadata,a$source_data$variable_metadata) ||
      !identical(a$means$observation_id,rep(rownames(a$data$data),ncol(a$data$data))) ||
      !identical(a$means$variable_id,rep(colnames(a$data$data),each=nrow(a$data$data))) ||
      !identical(as.numeric(a$means$estimate),as.numeric(a$data$data)) ||
      any(!is.finite(a$means$SE) | a$means$SE<0)) .pca_stop("Stale adjusted profile metadata or estimates.")
  invisible(TRUE)
}
