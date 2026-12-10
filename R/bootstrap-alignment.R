# Global maximum-weight one-to-one assignment, Hungarian primal-dual algorithm.
# Column 1 is the dummy column. Fixed tie order gives reproducible matches.
.pca_assignment_max <- function(w) {
  w <- as.matrix(w); n <- nrow(w)
  if (!n || ncol(w)!=n || any(!is.finite(w))) .pca_stop("Finite square matching matrix required.")
  cost <- max(w)-w
  u <- v <- numeric(n+1L); p <- way <- integer(n+1L)
  for (i in seq_len(n)) {
    p[1L] <- i; j0 <- 1L; minv <- rep(Inf,n+1L); used <- rep(FALSE,n+1L)
    repeat {
      used[j0] <- TRUE; i0 <- p[j0]; delta <- Inf; j1 <- 0L
      for (j in seq.int(2L,n+1L)) if (!used[j]) {
        cur <- cost[i0,j-1L]-u[i0+1L]-v[j]
        if (cur < minv[j]) { minv[j] <- cur; way[j] <- j0 }
        if (minv[j] < delta) { delta <- minv[j]; j1 <- j }
      }
      for (j in seq_len(n+1L)) if (used[j]) {
        u[p[j]+1L] <- u[p[j]+1L]+delta; v[j] <- v[j]-delta
      } else minv[j] <- minv[j]-delta
      j0 <- j1
      if (p[j0]==0L) break
    }
    repeat {
      j1 <- way[j0]; p[j0] <- p[j1]; j0 <- j1
      if (j0==1L) break
    }
  }
  ans <- integer(n); ans[p[-1L]] <- seq_len(n); ans
}

.pca_alignment_scalar <- function(x, name) {
  if (!is.numeric(x) || is.complex(x) || length(x)!=1L || !is.finite(x) || x<0 || x>1)
    .pca_stop(name," must be a finite scalar in [0,1].")
}

.pca_alignment_gaps <- function(e, p, k) {
  # Omitted spectral directions beyond min(n,p) are exact structural zeros.
  e <- c(e,rep(0,max(0,p-length(e))))
  if (length(e)<k || any(!is.finite(e)) || any(e<0) || any(diff(e)>1e-10*max(e)))
    .pca_stop("Invalid descending full eigenvalue spectrum.")
  gaps <- if(length(e)>1L) (e[-length(e)]-e[-1L])/pmax(e[-length(e)],.Machine$double.xmin) else numeric()
  boundary <- c(gaps,Inf)
  list(local=pmin(c(Inf,gaps),boundary)[seq_len(k)],boundary=boundary[seq_len(k)])
}

#' Align one classical PCA bootstrap draw without rotating individual eigenaxes
#' @param fit Reference centered classical PCA fit.
#' @param draw One valid compact draw from pca_boot_design.
#' @param gap_tol Relative eigengap at or below which axes are flagged.
#' @param min_similarity Minimum absolute matched eigenvector inner product.
#' @return Matched axes, eligibility flags and separate nested spectral subspaces.
#' @details Global assignment maximizes the sum of absolute inner products.
#' Signs and permutations act on loadings, scores and correlations together.
#' Eigenvalues and PVE are permuted only. Small adjacent gaps (including the
#' first omitted eigenvalue) flag axes; flagged values remain diagnostic only.
#' Nested subspaces use original spectral order, not matched order. Procrustes
#' rotations are separate and return a full score covariance, not eigenvalues.
#' Thresholds are descriptive diagnostics, not calibrated statistical tests.
#' @examples
#' f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
#' b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=1)
#' pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]])$axis
#' f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
#' b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=2)
#' pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]],gap_tol=.1)$subspaces
#' f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=1)
#' b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=3)
#' pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]],min_similarity=.9)$axis
#' @export
pca_align_draw <- function(fit, draw, gap_tol = 0.05, min_similarity = 0.7) {
  .pca_alignment_scalar(gap_tol,"gap_tol"); .pca_alignment_scalar(min_similarity,"min_similarity")
  pca_variable_metrics(fit)
  if (!is.list(draw)) .pca_stop("Expected a compact PCA draw.")
  A <- fit$loadings; B <- draw$loadings; S <- draw$scores; k <- ncol(A); p <- nrow(A)
  ev <- as.numeric(draw$eigenvalues); full <- as.numeric(draw$full_eigenvalues)
  sd <- draw$processed_sd; pve <- draw$variance_explained
  if (!is.matrix(B) || !is.matrix(S) || !identical(dim(A),dim(B)) ||
      !identical(rownames(A),rownames(B)) || !identical(colnames(A),colnames(B)) ||
      ncol(S)!=k || nrow(S)<2L || !identical(colnames(S),colnames(B)) ||
      length(ev)!=k || length(full)<k || length(full)!=min(nrow(S),p) || length(sd)!=p || length(pve)!=k ||
      length(draw$total_inertia)!=1L || !is.finite(draw$total_inertia) || draw$total_inertia<=0 ||
      any(!is.finite(c(B,S,ev,full,sd,pve))) || any(ev<=0) || any(sd<=0) ||
      !identical(names(sd),rownames(B))) .pca_stop("Invalid or mismatched compact PCA draw.")
  eq <- function(a,b) length(a)==length(b) && max(abs(a-b))<=1e-7*max(abs(a),abs(b),.Machine$double.xmin)
  if (!eq(crossprod(B),diag(k)) || !eq(crossprod(S)/(nrow(S)-1),diag(ev,nrow=k)) ||
      any(abs(colMeans(S))>1e-7*sqrt(ev)) || !eq(full[seq_len(k)],ev) ||
      !eq(draw$total_inertia,sum(full)) || !eq(sum(sd^2),sum(full)) || !eq(pve,ev/sum(full))) .pca_stop("Draw fails classical spectral geometry checks.")
  C <- sweep(sweep(B,2L,sqrt(ev),"*"),1L,sd,"/")
  if (!is.matrix(draw$correlation_loadings) || !identical(dim(C),dim(draw$correlation_loadings)) ||
      any(!is.finite(draw$correlation_loadings)) || !eq(C,draw$correlation_loadings) || any(abs(C)>1+1e-7))
    .pca_stop("Draw correlation loadings are inconsistent.")
  ref_full <- fit$extra$singular_values^2/(nrow(fit$processed_data)-1)
  if (length(ref_full)!=min(dim(fit$processed_data)) || !eq(ref_full[seq_len(k)],fit$eigenvalues))
    .pca_stop("Reference full spectrum is missing or inconsistent.")
  if (any(sqrt(ev)/sqrt(max(full))<=max(nrow(S),p)*.Machine$double.eps))
    .pca_stop("Draw contains a numerically null retained axis.")
  ga <- .pca_alignment_gaps(ref_full,p,k); gb <- .pca_alignment_gaps(full,p,k)
  al <- .pca_align_components(A,B); perm <- al$permutation; sgn <- al$signs
  L <- al$loadings; T <- sweep(S[,perm,drop=FALSE],2L,sgn,"*")
  R <- sweep(C[,perm,drop=FALSE],2L,sgn,"*")
  colnames(L) <- colnames(T) <- colnames(R) <- colnames(A)
  sim <- abs(colSums(A*L)); sim <- pmin(1,sim)
  axis <- data.frame(component=colnames(A),draw_component=perm,sign=sgn,similarity=sim,
    reference_gap=ga$local,draw_gap=gb$local[perm],
    eligible=ga$local>gap_tol & gb$local[perm]>gap_tol & sim>=min_similarity & sim>0,
    stringsAsFactors=FALSE)
  subs <- lapply(seq_len(k),function(j) {
    I <- seq_len(j); a <- A[,I,drop=FALSE]; b <- B[,I,drop=FALSE]
    z <- svd(crossprod(b,a)); Q <- z$u %*% t(z$v)
    d <- pmin(1,pmax(0,z$d)); angles <- acos(d)*180/pi
    rt <- S[,I,drop=FALSE] %*% Q; rl <- b %*% Q
    colnames(rt) <- colnames(rl) <- colnames(a)
    list(k=j,angles=angles,max_angle=max(angles),mean_squared_cosine=mean(d^2),
      projector_distance=sqrt(max(0,2*j-2*sum(d^2))),rotation=Q,
      loadings=rl,scores=rt,score_covariance=crossprod(Q,diag(ev[I],nrow=j)%*%Q),
      reference_boundary_gap=ga$boundary[j],draw_boundary_gap=gb$boundary[j],
      boundary_separated=ga$boundary[j]>gap_tol && gb$boundary[j]>gap_tol)
  })
  list(axis=axis,loadings=L,scores=T,correlation_loadings=R,
    eigenvalues=setNames(ev[perm],colnames(A)),variance_explained=setNames(pve[perm],colnames(A)),
    processed_sd=sd,total_inertia=draw$total_inertia,subspaces=subs,
    settings=list(gap_tol=gap_tol,min_similarity=min_similarity,geometry="processed_variable_coordinates",inference="not_calibrated"))
}

#' Align design-bootstrap draws and summarize axis and subspace stability
#' @param boot Raw pca_design_bootstrap from pca_boot_design.
#' @param gap_tol Relative adjacent eigengap diagnostic.
#' @param min_similarity Minimum matched-axis similarity.
#' @param control Optional execution settings from pca_boot_control.
#' @return Aligned draws, alignment ledger and diagnostic summaries; raw draws preserved.
#' @details Retains attempted indices and distinguishes failed refits, failed
#' alignment and flagged axes. Fractions report their denominators explicitly.
#' No intervals, p-values or rotated-axis eigenvalues are produced.
#' @examples
#' f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
#' pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=1))$axis_summary
#' f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
#' pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=2))$subspace_summary
#' d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
#' f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
#' pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),5,seed=3))$ledger
#' @export
pca_boot_align <- function(boot, gap_tol = 0.05, min_similarity = 0.7, control = NULL) {
  control <- .pca_boot_control_check(control)
  .pca_alignment_scalar(gap_tol,"gap_tol"); .pca_alignment_scalar(min_similarity,"min_similarity")
  if (!inherits(boot,"pca_design_bootstrap") || !identical(boot$schema_version,1L) ||
      !identical(boot$alignment,"not_aligned")) .pca_stop("Expected raw design bootstrap.")
  .pca_boot_check_plan(boot$plan)
  n <- .pca_boot_integer(boot$n_attempted,"n_attempted"); f <- boot$plan$fit; k <- f$ncomp
  if (length(boot$draws)!=n || nrow(boot$ledger)!=n || !identical(boot$ledger$attempt,seq_len(n)) ||
      anyNA(boot$ledger$status) || !all(boot$ledger$status %in% c("valid","failed")) ||
      sum(boot$ledger$status=="valid")!=boot$n_valid ||
      !identical(vapply(boot$draws,is.null,logical(1)),boot$ledger$status=="failed")) .pca_stop("Inconsistent raw bootstrap ledger.")
  draws <- vector("list",n); ledger <- boot$ledger
  ledger$alignment_status <- ifelse(ledger$status=="valid","failed","refit_failed")
  ledger$alignment_reason <- rep("",n)
  context <- list(fit=f,raw=boot$draws,status=ledger$status,gap_tol=gap_tol,
    min_similarity=min_similarity,keep_projections=control$keep_projections)
  execution <- .pca_exec_batches(n,control,".pca_exec_align_attempt",context,function(i,z) {
    if (ledger$status[i]!="valid") return(invisible(NULL))
    if (is.null(z$draw)) ledger$alignment_reason[i] <<- z$reason else {
      draws[i] <<- list(z$draw); ledger$alignment_status[i] <<- "aligned"
    }
  })
  valid <- which(ledger$alignment_status=="aligned"); na <- length(valid)
  med <- function(x) if(length(x)) stats::median(x) else NA_real_
  frac <- function(x,d) if(d>0) x/d else NA_real_
  ax <- do.call(rbind,lapply(seq_len(k),function(j) {
    eligible <- vapply(draws[valid],function(a) a$axis$eligible[j],logical(1)); m <- sum(eligible)
    data.frame(component=colnames(f$loadings)[j],n_attempted=n,n_refit_valid=boot$n_valid,n_aligned=na,n_eligible=m,
      eligible_fraction_aligned=frac(m,na),eligible_fraction_attempted=m/n,
      median_similarity=med(vapply(draws[valid],function(a) a$axis$similarity[j],numeric(1))))
  }))
  sub <- do.call(rbind,lapply(seq_len(k),function(j) {
    sep <- vapply(draws[valid],function(a) a$subspaces[[j]]$boundary_separated,logical(1))
    data.frame(k=j,n_aligned=na,n_boundary_separated=sum(sep),boundary_fraction_aligned=frac(sum(sep),na),
      median_max_angle=med(vapply(draws[valid],function(a) a$subspaces[[j]]$max_angle,numeric(1))),
      median_mean_squared_cosine=med(vapply(draws[valid],function(a) a$subspaces[[j]]$mean_squared_cosine,numeric(1))))
  }))
  structure(list(schema_version=1L,raw=boot,draws=draws,ledger=ledger,n_aligned=na,
    axis_summary=ax,subspace_summary=sub,gap_tol=gap_tol,min_similarity=min_similarity,execution=execution,
    inference="not_calibrated"),class="pca_aligned_bootstrap")
}

.pca_exec_align_attempt <- function(i,context) {
  if (context$status[i]!="valid") return(list(draw=NULL,reason="Refit failed."))
  a <- tryCatch(pca_align_draw(context$fit,context$raw[[i]],context$gap_tol,context$min_similarity),error=function(e)e)
  if (inherits(a,"error")) return(list(draw=NULL,reason=conditionMessage(a)))
  if (!context$keep_projections) a$subspaces <- lapply(a$subspaces,function(z) {
    z$scores <- NULL; z$loadings <- NULL; z
  })
  list(draw=a,reason="")
}
