# ASCA and multilevel decomposition. Effect geometry and hypothesis SS are
# deliberately different objects for nonorthogonal designs.
.pca_structured_count <- function(x, name, zero = FALSE) {
  if (!is.numeric(x) || is.complex(x) || length(x) != 1L || !is.finite(x) ||
      x != floor(x) || x < as.integer(!zero) || x > .Machine$integer.max)
    .pca_stop(name, " must be a valid integer.")
  as.integer(x)
}
.pca_effect_fit <- function(E, ncomp, reference, label) {
  d <- svd(E, nu = 0, nv = 0)$d
  tol <- max(dim(E)) * .Machine$double.eps * max(1, sqrt(sum(reference^2)))
  r <- sum(d > tol)
  if (!r) return(NULL)
  f <- pca_fit(E, center = FALSE, scale = FALSE, ncomp = min(ncomp, r))
  f$extra$structured_effect <- label
  f$extra$structured_rank <- r
  f
}
.pca_structured_input <- function(data, design) {
  if (inherits(data, "pca_data")) { pca_validate_data(data); Y <- data$data } else Y <- .pca_as_numeric_matrix(data, FALSE)
  if (anyNA(Y) || any(!is.finite(Y))) .pca_stop("Complete finite responses required.")
  .pca_check_ids(rownames(Y), nrow(Y), "Observation identifiers")
  .pca_check_ids(colnames(Y), ncol(Y), "Variable identifiers")
  contract <- NULL
  if (inherits(design, "pca_design")) {
    contract <- design
    if (inherits(data, "pca_data")) pca_validate_design(design, data) else pca_validate_design(design)
    if (!setequal(rownames(Y), design$metadata$observation_id)) .pca_stop("Design and response IDs differ.")
    m <- design$metadata[match(rownames(Y), design$metadata$observation_id), , drop = FALSE]
  } else {
    if (!is.data.frame(design) || nrow(design) != nrow(Y)) .pca_stop("design must have one row per observation.")
    m <- design
    if ("observation_id" %in% names(m)) {
      ids <- .pca_check_ids(m$observation_id, nrow(Y), "Design identifiers")
      if (!setequal(ids, rownames(Y))) .pca_stop("Design and response IDs differ.")
      m <- m[match(rownames(Y), ids), , drop = FALSE]
    }
  }
  if (anyDuplicated(names(m)) || anyNA(names(m)) || any(!nzchar(names(m)))) .pca_stop("Invalid design column names.")
  rownames(m) <- rownames(Y)
  list(Y = Y, metadata = m, contract = contract)
}
.pca_asca_model <- function(formula, m) {
  if (!inherits(formula, "formula") || length(formula) != 2L) .pca_stop("Use a one-sided fixed-effects formula.")
  tt <- stats::terms(formula, data = m, keep.order = TRUE)
  vars <- all.vars(tt)
  terms <- attr(tt, "term.labels")
  if (!length(terms) || attr(tt, "intercept") != 1L || !length(vars) ||
      !all(vars %in% names(m)) || "observation_id" %in% vars ||
      !all(rownames(attr(tt,"factors")) %in% vars) || length(attr(tt,"offset")) > 0L) .pca_stop("Use an intercept and named main effects/interactions only; precompute covariates explicitly.")
  # Enforce hierarchy for interactions; Type II/III are defined on this model.
  incidence <- attr(tt, "factors") > 0L
  for (j in seq_along(terms)) {
    v <- unname(which(incidence[,j])); if (length(v) > 1L) for (i in v) {
      sub <- setdiff(v,i)
      if (!any(vapply(seq_along(terms), function(k) identical(unname(which(incidence[,k])),sub), logical(1))))
        .pca_stop("Interactions require all lower-order terms.")
    }
  }
  for (v in vars) {
    z <- m[[v]]
    .pca_design_values(z,v)
    if (is.factor(z) || is.character(z) || is.logical(z)) m[[v]] <- factor(z, ordered=FALSE)
  }
  fac <- vars[vapply(m[vars],is.factor,logical(1))]
  if (any(vapply(m[fac],nlevels,integer(1)) < 2L)) .pca_stop("Each categorical predictor requires at least two observed levels.")
  contrasts <- stats::setNames(lapply(m[fac],function(z) stats::contr.sum(nlevels(z))),fac)
  mf <- stats::model.frame(tt, m, na.action = stats::na.fail)
  mm <- stats::model.matrix(tt,mf,contrasts.arg=contrasts)
  if (nrow(mm) != nrow(m) || any(!is.finite(mm))) .pca_stop("Invalid model matrix.")
  q <- qr(mm)
  if (q$rank != ncol(mm)) .pca_stop("Rank deficient design: some model effects are not estimable.")
  if (nrow(mm) <= ncol(mm)) .pca_stop("Positive residual degrees of freedom required.")
  list(mm=mm, metadata=m, terms=terms, incidence=incidence, contrasts=contrasts, tt=tt)
}
.pca_asca_orthogonal <- function(mm) {
  a <- attr(mm,"assign"); groups <- unique(a)
  for (i in seq_along(groups)) if (i > 1L) for (j in seq_len(i-1L)) {
    A <- mm[,a==groups[i],drop=FALSE]; B <- mm[,a==groups[j],drop=FALSE]
    if (max(abs(crossprod(A,B))) > 1e-9 * sqrt(sum(A^2)*sum(B^2))) return(FALSE)
  }
  TRUE
}
.pca_asca_projection <- function(mm,Y) {
  if (!ncol(mm)) return(matrix(0,nrow(Y),ncol(Y),dimnames=dimnames(Y)))
  z <- qr.fitted(qr(mm),Y); dimnames(z) <- dimnames(Y); z
}
.pca_asca_hypotheses <- function(mm, incidence, type, Y, nperm, strata) {
  a <- attr(mm,"assign"); terms <- colnames(incidence); n <- nrow(Y)
  full <- .pca_asca_projection(mm,Y); rss <- sum((Y-full)^2); rdf <- n-ncol(mm)
  tab <- data.frame(term=terms, df=NA_integer_, SS=NA_real_, MS=NA_real_, F=NA_real_, p=NA_real_, permutation_status=rep("not_requested",length(terms)))
  null <- if (nperm) matrix(NA_real_,nperm,length(terms),dimnames=list(NULL,terms)) else NULL
  for (i in seq_along(terms)) {
    incl <- seq_along(terms)
    if (type == "I") incl <- seq_len(i)
    if (type == "II") {
      v <- which(incidence[,i]); supersets <- vapply(incl,function(j) j!=i && all(incidence[v,j]) && sum(incidence[,j])>length(v),logical(1))
      incl <- incl[!supersets]
    }
    X1 <- mm[,a %in% c(0L,incl),drop=FALSE]
    X0 <- mm[,a %in% c(0L,setdiff(incl,i)),drop=FALSE]
    P1 <- .pca_asca_projection(X1,Y); P0 <- .pca_asca_projection(X0,Y)
    ss <- sum((P1-P0)^2); df <- ncol(X1)-ncol(X0)
    tab$df[i] <- df; tab$SS[i] <- ss; tab$MS[i] <- ss/df
    if (rss > 1e-24*sum(Y^2)) tab$F[i] <- (ss/df)/(rss/rdf)
    if (nperm) {
      if (!is.finite(tab$F[i])) .pca_stop("Permutation F is undefined for zero residual variance.")
      # A between-stratum term cannot be tested by within-stratum permutations.
      tested <- mm[,a==i,drop=FALSE]
      contrast <- tested-.pca_asca_projection(X0,tested)
      varies_within <- function(M) any(vapply(strata,function(g) max(abs(sweep(M[g,,drop=FALSE],2,colMeans(M[g,,drop=FALSE]),"-"))) > 1e-9*max(1,max(abs(M))),logical(1)))
      varies <- varies_within(tested) && varies_within(contrast)
      if (!varies) { tab$permutation_status[i] <- "not_testable_within_strata"; next }
      R0 <- Y-P0
      for (b in seq_len(nperm)) {
        perm <- seq_len(n)
        for (g in strata) perm[g] <- g[sample.int(length(g))]
        Yb <- P0 + R0[perm,,drop=FALSE]
        p1 <- .pca_asca_projection(X1,Yb); p0 <- .pca_asca_projection(X0,Yb)
        rb <- sum((Yb-.pca_asca_projection(mm,Yb))^2)
        if (!is.finite(rb) || rb <= 1e-24*sum(Yb^2)) .pca_stop("Undefined permutation statistic; no partial p-value returned.")
        null[b,i] <- (sum((p1-p0)^2)/df)/(rb/rdf)
      }
      tab$p[i] <- (1+sum(null[,i]>=tab$F[i]))/(nperm+1)
      tab$permutation_status[i] <- "approximate"
    }
  }
  if (nperm && all(is.na(tab$p))) .pca_stop("No testable terms under the specified permutation strata.")
  tab$p_holm <- stats::p.adjust(tab$p,method="holm")
  list(table=tab,null=null)
}

#' ANOVA-simultaneous component analysis and extensions
#' @param data Numeric response matrix or pca_data contract.
#' @param formula One-sided hierarchical fixed-effect formula with intercept.
#' @param design Design data frame (legacy row order) or keyed pca_design.
#' @param ncomp Maximum number of components per effect.
#' @param scale Global response scaling before decomposition.
#' @param nperm Number of approximate reduced-model residual permutations.
#' @param seed Optional permutation seed (restored on exit).
#' @param engine Auto (orthogonality-based), classical ASCA, ASCA+ OLS, or RM-ASCA+ random-intercept candidate.
#' @param ss_type Hypothesis sums of squares I, II or III for fixed models.
#' @param random Character vector of globally unique random-intercept grouping columns.
#' @param permutation_blocks Optional metadata column restricting residual permutations within groups.
#' @param exchangeable Explicit confirmation of exchangeability for keyed designs.
#' @return A pca_asca list with simultaneous effect matrices, PCA fits, residuals, hypothesis table and diagnostics.
#' @details Effect norms need not add to total SS in nonorthogonal designs.
#' Hypothesis SS are separate from effect norms. Type III uses sum contrasts.
#' Type I follows formula order. Type II omits higher-order terms containing the tested term.
#' Permutation testing is approximate, only for fixed Type III models, with no repeated units or random factors.
#' Legacy unkeyed permutation calls assume independent rows and warn. Mixed models are descriptive only.
#' @references Camacho J, Ezenarro J, Schorn-Garcia D, Westerhuis JA (2026). Journal of Chemometrics 40, e70151. doi:10.1002/cem.70151.
#' @examples
#' # Balanced factorial: joint effect decomposition
#' m <- expand.grid(A = factor(1:2), B = factor(1:2), rep = 1:3)
#' Y <- cbind(y = 2*as.numeric(m$A) + m$rep,
#'            z = as.numeric(m$B) + m$rep^2)
#' f <- pca_asca(Y, ~ A * B, m, ncomp = 2)
#' f$effect_table
#' # Unbalanced factorial: adjusted hypothesis sums of squares
#' k <- seq_len(nrow(m))[-1]
#' f <- pca_asca(Y[k, ], ~ A * B, m[k, ], engine = "asca_plus")
#' f$hypothesis_table
#' # Fixed block, restricted approximate permutations
#' m <- expand.grid(trt = factor(1:3), block = factor(1:4))
#' set.seed(8)
#' Y <- cbind(y = as.numeric(m$trt) + rnorm(nrow(m)),
#'            z = rnorm(nrow(m)))
#' f <- pca_asca(Y, ~ trt + block, m, nperm = 19, seed = 3,
#'               permutation_blocks = "block", exchangeable = TRUE)
#' f$hypothesis_table
#' @export
pca_asca <- function(data, formula, design, ncomp = 2L, scale = FALSE, nperm = 0L, seed = NULL,
                     engine = c("auto", "asca", "asca_plus", "rm_asca_plus"),
                     ss_type = c("III", "I", "II"), random = character(),
                     permutation_blocks = NULL, exchangeable = FALSE) {
  ncomp <- .pca_structured_count(ncomp,"ncomp"); nperm <- .pca_structured_count(nperm,"nperm",TRUE)
  engine <- match.arg(engine); ss_type <- match.arg(ss_type)
  if (!is.logical(exchangeable) || length(exchangeable)!=1L || is.na(exchangeable)) .pca_stop("exchangeable must be logical.")
  input <- .pca_structured_input(data,design); Y <- input$Y; g <- input$contract
  model <- .pca_asca_model(formula,input$metadata); m <- model$metadata; mm <- model$mm
  if (any(model$terms %in% c("residual","random"))) .pca_stop("Terms named residual or random are reserved for augmentation references.")
  if (!is.character(random) || anyNA(random) || anyDuplicated(random) || !all(random %in% names(m)) ||
      any(random %in% c(all.vars(model$tt),"observation_id"))) .pca_stop("Invalid random grouping columns; do not duplicate fixed predictors.")
  for (v in random) { .pca_design_values(m[[v]],v); m[[v]] <- factor(m[[v]]) }
  orthogonal <- .pca_asca_orthogonal(mm)
  if (engine == "auto") engine <- if(length(random)) "rm_asca_plus" else if(orthogonal) "asca" else "asca_plus"
  if (engine == "asca" && !orthogonal) .pca_stop("Nonorthogonal design: use ASCA+.")
  mixed <- engine == "rm_asca_plus"
  if (mixed != (length(random)>0L)) .pca_stop("RM-ASCA+ requires explicit random intercept groups; fixed engines do not accept them.")
  if (!is.null(g)) {
    dependent <- anyDuplicated(g$unit_id)>0L || length(g$whole_plot)>0L || length(g$random)>0L
    needed <- unique(c(g$random,g$whole_plot,if(anyDuplicated(g$unit_id)>0L) g$unit))
    if (mixed && !all(needed %in% random)) .pca_stop("Random groups must include declared dependence groups.")
    if (length(g$nested) && nperm) .pca_stop("Nested design inference requires a validated error stratum.")
    if (nperm && length(g$block) && !g$block %in% all.vars(model$tt)) .pca_stop("Include the blocking factor in the fixed model.")
    if (dependent && !mixed && nperm) .pca_stop("Dependent design: fixed row permutations are not supported.")
  }
  if (mixed && nperm) .pca_stop("Mixed-model permutation inference is not implemented.")
  if (mixed && ss_type != "III") .pca_stop("Hypothesis SS types are not implemented for mixed models; leave default III.")
  if (nperm && ss_type != "III") .pca_stop("Permutations currently require Type III hypotheses.")
  if (!is.null(permutation_blocks) && (!is.character(permutation_blocks) || length(permutation_blocks)!=1L ||
      is.na(permutation_blocks) || !permutation_blocks %in% names(m))) .pca_stop("Invalid permutation_blocks column.")
  if (!is.null(permutation_blocks)) .pca_design_values(m[[permutation_blocks]],permutation_blocks)
  if (nperm && !is.null(g) && !exchangeable) .pca_stop("Explicit exchangeability review required for design-aware permutation.")
  if (nperm && !is.null(g) && length(g$block) && !identical(permutation_blocks,g$block)) .pca_stop("Declare the design block as permutation_blocks.")
  if (nperm && is.null(g) && !exchangeable) .pca_warn("Legacy permutation call assumes exchangeable rows; approximate p-values require design review.")
  strata <- if(is.null(permutation_blocks)) list(seq_len(nrow(Y))) else split(seq_len(nrow(Y)),m[[permutation_blocks]],drop=TRUE)
  if (nperm && !any(lengths(strata)>1L)) .pca_stop("No nontrivial permutations within strata.")
  if (!is.null(seed) && nperm) {
    seed <- .pca_structured_count(seed,"seed",TRUE)
    had <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
    if (had) old <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
    on.exit(if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
    set.seed(seed)
  }
  prep <- pca_preprocess(Y, center=TRUE, scale=scale, na_action="fail"); Z <- prep$data
  total <- sum(Z^2); if (!is.finite(total) || total <= 0) .pca_stop("No positive finite total inertia.")
  beta <- qr.coef(qr(mm),Z); conditional <- mm %*% beta; diagnostics <- list()
  if (mixed) {
    .pca_require("lme4","RM-ASCA+ random intercepts")
    if (".pca_response" %in% names(m) || any(!grepl("^[A-Za-z.][A-Za-z0-9._]*$",random))) .pca_stop("Reserved response name or unsupported grouping name.")
    ff <- stats::as.formula(paste(".pca_response ~",paste(deparse(formula[[2L]]),collapse=" "),"+",paste(paste0("(1 | ",random,")"),collapse=" + ")))
    for (j in seq_len(ncol(Z))) {
      m$.pca_response <- Z[,j]
      mod <- withCallingHandlers(lme4::lmer(ff,data=m,REML=TRUE,contrasts=model$contrasts,na.action=stats::na.fail),
                                 warning=function(w) .pca_stop("Mixed model warning: ",conditionMessage(w)))
      if (lme4::isSingular(mod) || length(mod@optinfo$conv$lme4$messages) ||
          (!is.null(mod@optinfo$conv$opt) && any(mod@optinfo$conv$opt != 0))) .pca_stop("Singular or nonconvergent mixed model for ",colnames(Z)[j])
      b <- lme4::fixef(mod); xm <- lme4::getME(mod,"X")
      if (!setequal(names(b),colnames(mm)) || !isTRUE(all.equal(unname(xm[,colnames(mm),drop=FALSE]),unname(mm),check.attributes=FALSE))) .pca_stop("Mixed-model fixed coding differs from ASCA coding.")
      beta[,j] <- b[colnames(mm)]; conditional[,j] <- stats::fitted(mod)
      diagnostics[[colnames(Z)[j]]] <- list(sigma=stats::sigma(mod),variance=as.data.frame(lme4::VarCorr(mod)),singular=FALSE)
    }
    m$.pca_response <- NULL
  }
  dimnames(conditional) <- dimnames(Z)
  fixed <- mm %*% beta; dimnames(fixed) <- dimnames(Z)
  a <- attr(mm,"assign"); intercept <- mm[,a==0L,drop=FALSE] %*% beta[a==0L,,drop=FALSE]; dimnames(intercept) <- dimnames(Z)
  effects <- stats::setNames(lapply(seq_along(model$terms),function(i) {E<-mm[,a==i,drop=FALSE]%*%beta[a==i,,drop=FALSE]; dimnames(E)<-dimnames(Z); E}),model$terms)
  random_effect <- conditional-fixed; residual <- Z-conditional
  fits <- lapply(names(effects),function(nm) .pca_effect_fit(effects[[nm]],ncomp,Z,paste0("ASCA:",nm))); names(fits)<-names(effects)
  ss <- vapply(effects,function(x) sum(x^2),numeric(1)); rss <- sum(residual^2)
  hyp <- if(mixed) list(table=NULL,null=NULL) else .pca_asca_hypotheses(mm,model$incidence,ss_type,Z,nperm,strata)
  if (!mixed && !is.null(g) && (dependent || length(g$nested))) hyp$table$F[] <- NA_real_
  pv <- if(mixed) stats::setNames(rep(NA_real_,length(ss)),names(ss)) else stats::setNames(hyp$table$p,hyp$table$term)
  pieces <- c(list(intercept=intercept),unname(effects),list(random_effect,residual))
  closure <- max(abs(Z-Reduce(`+`,pieces)))
  if (!is.finite(closure) || closure > 1e-8*max(1,max(abs(Z)))) .pca_stop("ASCA reconstruction failed.")
  effect_table <- data.frame(term=names(ss),effect_SS=unname(ss),percent_total=100*unname(ss)/total,
    rank=vapply(fits,function(f) if(is.null(f)) 0L else as.integer(f$extra$structured_rank),integer(1)), row.names=NULL)
  structure(list(effect_matrices=effects,pca=fits,effect_ss=ss,residuals=residual,residual_ss=rss,total_ss=total,
    formula=formula,design=design,preprocessing=prep,nperm=nperm,effect_p=pv,permutation_null=hyp$null,
    permutation_note=if(nperm) "Approximate Type III F; reduced-model residual permutation; exchangeability required." else NULL,
    schema_version=2L,version=.pca_fit_version(),engine=engine,orthogonal_design=orthogonal,ss_type=if(mixed) NA_character_ else ss_type,
    hypothesis_table=hyp$table,effect_table=effect_table,intercept=intercept,random_effect=random_effect,
    random_ss=sum(random_effect^2),intercept_ss=sum(intercept^2),coefficients=beta,model_matrix=mm,metadata=m,
    reconstruction_error=closure,nonadditivity=sum(ss)+rss+sum(random_effect^2)+sum(intercept^2)-total,
    residual_df=if(mixed) NA_integer_ else nrow(mm)-ncol(mm),random=random,mixed_diagnostics=diagnostics,
    residual_Q=rowSums(residual^2),permutation_blocks=permutation_blocks,exchangeability_confirmed=exchangeable,
    inference=if(nperm) "approximate_raw_and_holm" else "not_assessed"),class="pca_asca")
}

#' Decompose within- and between-unit variation on one common scale
#' @param data A numeric matrix or pca_data.
#' @param design A keyed pca_design with explicit unit identifiers.
#' @param scale Global scaling before decomposition.
#' @param ncomp Maximum retained components per matrix.
#' @return Matrices, PCA fits, additive sums of squares and unit metadata.
#' @details Between-unit profiles are repeated for each row: row-count weighted, not equal-unit PCA. No inferential claim.
#' @examples
#' m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, each=3),
#'                 plot = rep(1:2, each=3), day = rep(1:3, 2))
#' d <- pca_data(cbind(y=1:6,z=c(4,2,7,5,8,9)),
#'               observation_id=m$observation_id, metadata=m)
#' g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
#' pca_within_between(d,g)$ss
#' # Unequal numbers of occasions
#' m <- m[-1, ]; d <- pca_data(cbind(y=2:6,z=c(2,7,5,8,9)),
#'               observation_id=m$observation_id, metadata=m)
#' g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
#' pca_within_between(d,g,scale=FALSE)$percent
#' # No between-unit variation
#' m <- data.frame(observation_id=letters[1:4], trt=rep("A",4),
#'                 plot=rep(1:2,each=2),day=rep(1:2,2))
#' d <- pca_data(cbind(y=c(1,3,1,3),z=c(2,4,2,4)),
#'               observation_id=m$observation_id,metadata=m)
#' g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
#' pca_within_between(d,g)$pca$between
#' @export
pca_within_between <- function(data, design, scale=TRUE, ncomp=2L) {
  ncomp <- .pca_structured_count(ncomp,"ncomp")
  if (!inherits(design,"pca_design") || !length(design$unit)) .pca_stop("An explicit experimental unit is required.")
  x <- .pca_structured_input(data,design)
  ids <- rownames(x$Y); u <- design$unit_id[match(ids,design$metadata$observation_id)]
  if (length(unique(u)) < 2L || !anyDuplicated(u)) .pca_stop("Need at least two units and at least one repeated unit.")
  prep <- pca_preprocess(x$Y,center=TRUE,scale=scale,na_action="fail"); Z <- prep$data
  ix <- match(u,unique(u)); means <- rowsum(Z,ix,reorder=FALSE)/as.vector(tabulate(ix))
  B <- means[ix,,drop=FALSE]; dimnames(B)<-dimnames(Z); W<-Z-B
  ss <- c(total=sum(Z^2),within=sum(W^2),between=sum(B^2))
  if (ss["total"]<=0 || !is.finite(ss["total"])) .pca_stop("No positive finite inertia.")
  structure(list(within=W,between=B,unit_means=means,unit_id=stats::setNames(u,ids),metadata=x$metadata,
    pca=list(within=.pca_effect_fit(W,ncomp,Z,"within"),between=.pca_effect_fit(B,ncomp,Z,"between")),
    ss=ss,percent=100*ss[c("within","between")]/ss["total"],closure=unname(ss["total"]-sum(ss[-1L])),
    preprocessing=prep,design=design,weighting="equal_rows",inference="not_assessed"),class="pca_within_between")
}

#' Extract ASCA effect and augmented scores
#' @param fit A new-schema pca_asca result.
#' @param term Name of an effect with positive numerical rank.
#' @param reference Residual, combined random effects, or a named other effect.
#' @param exploratory Explicitly permit untested or nonsignificant effects and nonstandard references.
#' @return Keyed score tables and information on the augmentation reference.
#' @details Augmentation projects effect plus reference onto unchanged effect loadings; not a confidence region or significance test.
#' @examples
#' m <- expand.grid(A=factor(1:2), B=factor(1:2), rep=1:3)
#' Y <- cbind(y=2*as.numeric(m$A)+m$rep,z=as.numeric(m$B)+m$rep^2)
#' f <- pca_asca(Y,~ A+B,m)
#' pca_asca_scores(f,"A",exploratory=TRUE)
#' pca_asca_scores(f,"A",reference="B",exploratory=TRUE)
#' k <- seq_len(nrow(m))[-1]
#' f <- pca_asca(Y[k,],~ A+B,m[k,],engine="asca_plus")
#' pca_asca_scores(f,"B",exploratory=TRUE)
#' @export
pca_asca_scores <- function(fit,term,reference="residual",exploratory=FALSE) {
  if (!inherits(fit,"pca_asca") || !identical(fit$schema_version,2L)) .pca_stop("Refit ASCA using the current schema.")
  if (!is.character(term)||length(term)!=1L||is.na(term)||!term %in% names(fit$pca)||is.null(fit$pca[[term]])) .pca_stop("Unknown or zero-rank term.")
  if (!is.character(reference)||length(reference)!=1L||is.na(reference)||identical(reference,term)) .pca_stop("Invalid augmentation reference.")
  if (!is.logical(exploratory)||length(exploratory)!=1L||is.na(exploratory)) .pca_stop("exploratory must be logical.")
  p <- fit$effect_p[[term]]
  adjusted <- if(is.null(fit$hypothesis_table)) NA_real_ else fit$hypothesis_table$p_holm[match(term,fit$hypothesis_table$term)]
  if (!exploratory && (!is.finite(adjusted)||adjusted>=.05||reference!="residual"||fit$engine=="rm_asca_plus")) .pca_stop("Use exploratory=TRUE for untested/nonsignificant terms or nonstandard references.")
  R <- if(reference=="residual") fit$residuals else if(reference=="random" && length(fit$random)) fit$random_effect else fit$effect_matrices[[reference]]
  if (is.null(R)) .pca_stop("Unknown reference.")
  E <- fit$effect_matrices[[term]]; V <- fit$pca[[term]]$loadings
  list(effect=E%*%V,augmented=(E+R)%*%V,metadata=fit$metadata,term=term,reference=reference,
       reference_note=if(reference=="residual"&&fit$engine!="rm_asca_plus") "Fixed-model residual reference" else "Exploratory reference; not a validated F denominator",
       p=p,p_holm=adjusted,exploratory=exploratory,confidence_region=FALSE)
}
