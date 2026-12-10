# Label-invariant case-bootstrap clustering. Noise is zero; NA is unavailable.
.pca_consensus_budget <- function(n, B, budget) {
  if (!is.numeric(budget) || is.complex(budget) || length(budget)!=1L || !is.finite(budget) || budget<=0 ||
      80*as.double(n)^2 + 24*as.double(n)*B > budget)
    .pca_stop("Estimated consensus workspace exceeds max_consensus_bytes.")
}

.pca_collapse_partition <- function(ids, labels, target) {
  if (length(ids)!=length(labels) || anyNA(ids) || any(!ids %in% target) || anyNA(labels) ||
      any(!is.finite(labels)) || any(labels<0 | labels!=floor(labels))) .pca_stop("Invalid bootstrap row mapping or labels.")
  out <- rep(NA_integer_,length(target)); present <- conflict <- rep(FALSE,length(target))
  j <- match(ids,target)
  for (ix in split(seq_along(j),j)) {
    i <- j[ix[1L]]; present[i] <- TRUE; z <- unique(labels[ix])
    if (length(z)==1L) out[i] <- as.integer(z) else conflict[i] <- TRUE
  }
  list(labels=out,present=present,conflict=conflict)
}

.pca_partition_vi <- function(a,b) {
  if (length(a)<2L) return(NA_real_)
  p <- table(a,b)/length(a); r <- rowSums(p); c <- colSums(p)
  h <- function(z) -sum(z[z>0]*log(z[z>0]))
  max(0,2*h(p)-h(r)-h(c))
}

#' Pairwise consensus from bootstrap hard partitions
#' @param partitions Numeric matrix of nonnegative integer labels (rows are original IDs, columns attempts). Zero is noise; NA is unavailable.
#' @param reference Optional vector of original nonnegative integer labels in row order.
#' @param present Optional logical matrix recording sampling presence, including conflicts.
#' @param min_pair_count Minimum jointly grouped attempts for a reported consensus entry.
#' @param max_consensus_bytes Approximate workspace budget, not a process memory guarantee.
#' @return Consensus, pair denominators, coverage, agreement, group Jaccard and optional average-linkage tree.
#' @details Coassociation is conditional on both observations being grouped in the same attempt. Never jointly grouped pairs remain NA. Jaccard includes noise as nonmembership on available rows; ARI and VI (natural logarithms) condition on jointly grouped rows. No label matching is needed for coassociation. The tree is returned only with complete supported off-diagonal dissimilarities. These are descriptive diagnostics, not confidence probabilities.
#' @examples
#' p <- cbind(c(1,1,2),c(2,2,1),c(1,NA,2)); rownames(p) <- letters[1:3]
#' pca_cluster_consensus(p,c(1,1,2))$consensus_matrix
#' pca_cluster_consensus(cbind(c(1,0,2),c(1,1,NA)))$grouped_counts
#' pca_cluster_consensus(cbind(c(1,NA),c(NA,1)))$tree
#'
#' # Explicit presence differs from available assignments; retain pair support.
#' p <- cbind(c(1, 1, NA), c(2, 2, 0))
#' present <- matrix(TRUE, nrow = 3, ncol = 2)
#' a <- pca_cluster_consensus(p, present = present, min_pair_count = 2)
#' stopifnot(a$grouped_counts[1, 2] == 2,
#'           a$consensus_matrix[1, 2] == 1,
#'           is.na(a$consensus_matrix[1, 3]))
#' @export
pca_cluster_consensus <- function(partitions, reference=NULL, present=NULL,
    min_pair_count=1L, max_consensus_bytes=512*1024^2) {
  p <- partitions
  if (!is.matrix(p) || !is.numeric(p) || is.complex(p) || nrow(p)<2L || ncol(p)<1L ||
      any(is.nan(p)) || any(!is.na(p) & (!is.finite(p) | p<0 | p!=floor(p) | p>.Machine$integer.max)))
    .pca_stop("partitions must be a numeric label matrix with NA or nonnegative integers.")
  n <- nrow(p); B <- ncol(p); ids <- rownames(p) %||% paste0("Obs",seq_len(n))
  if (anyNA(ids) || any(!nzchar(ids)) || anyDuplicated(ids)) .pca_stop("Unique row identities required.")
  rownames(p) <- ids
  min_pair_count <- .pca_boot_integer(min_pair_count,"min_pair_count")
  .pca_consensus_budget(n,B,max_consensus_bytes)
  if (is.null(present)) present <- !is.na(p)
  if (!is.logical(present) || !identical(dim(present),dim(p)) || anyNA(present) || any(!is.na(p)&!present) ||
      (!is.null(rownames(present)) && !identical(rownames(present),ids))) .pca_stop("Invalid presence matrix.")
  if (!is.null(reference) && (!is.numeric(reference) || is.complex(reference) || length(reference)!=n ||
      anyNA(reference) || any(!is.finite(reference) | reference<0 | reference!=floor(reference)) ||
      (!is.null(names(reference)) && !identical(names(reference),ids)))) .pca_stop("Invalid reference labels or row identities.")
  mat <- function() matrix(0,n,n,dimnames=list(ids,ids))
  together <- grouped <- sampled <- available <- mat()
  agreement <- data.frame(attempt=seq_len(B),n_available=integer(B),n_grouped=integer(B),
    n_common=integer(B),coverage=rep(NA_real_,B),ari=rep(NA_real_,B),vi=rep(NA_real_,B))
  groups <- if(is.null(reference)) numeric() else sort(unique(reference[reference>0]))
  jac <- matrix(NA_real_,length(groups),B,dimnames=list(as.character(groups),NULL))
  for (b in seq_len(B)) {
    z <- p[,b]; s <- which(present[,b]); a <- which(!is.na(z)); g <- which(!is.na(z)&z>0)
    if(length(s)) sampled[s,s] <- sampled[s,s]+1
    if(length(a)) available[a,a] <- available[a,a]+1
    if(length(g)) { grouped[g,g] <- grouped[g,g]+1; together[g,g] <- together[g,g]+outer(z[g],z[g],"==") }
    agreement$n_available[b] <- length(a); agreement$n_grouped[b] <- length(g)
    if(length(a)) agreement$coverage[b] <- length(g)/length(a)
    if (!is.null(reference)) {
      j <- g[reference[g]>0]; agreement$n_common[b] <- length(j)
      if(length(j)>=2L) {
        t <- table(reference[j],z[j]); nn <- choose(length(j),2); ab <- sum(choose(t,2)); aa <- sum(choose(rowSums(t),2)); bb <- sum(choose(colSums(t),2))
        e <- aa*bb/nn; den <- (aa+bb)/2-e
        agreement$ari[b] <- if(den==0) 1 else (ab-e)/den
        agreement$vi[b] <- .pca_partition_vi(reference[j],z[j])
      }
      for (h in seq_along(groups)) {
        r <- a[reference[a]==groups[h]]
        if(length(r)) {
          cand <- split(g,z[g]); jac[h,b] <- if(!length(cand)) 0 else max(vapply(cand,function(v) length(intersect(r,v))/length(union(r,v)),numeric(1)))
        }
      }
    }
  }
  cons <- together/grouped; cons[grouped<min_pair_count] <- NA_real_
  stability <- rep(NA_real_,n); names(stability) <- ids
  if(!is.null(reference)) for(i in seq_len(n)) {
    peers <- which(reference==reference[i] & seq_len(n)!=i & reference[i]>0 & grouped[i,]>=min_pair_count)
    if(length(peers)) stability[i] <- sum(together[i,peers])/sum(grouped[i,peers])
  }
  tree <- if(all(is.finite(cons[lower.tri(cons)]))) stats::hclust(stats::as.dist(1-cons),method="average") else NULL
  js <- data.frame(cluster=groups,n_eligible=rowSums(!is.na(jac)),mean_jaccard=if(length(groups)) rowMeans(jac,na.rm=TRUE) else numeric())
  js$mean_jaccard[is.nan(js$mean_jaccard)] <- NA_real_
  noise <- rowSums(p==0,na.rm=TRUE)/rowSums(!is.na(p)); noise[is.nan(noise)] <- NA_real_
  list(consensus_matrix=cons,coassigned_counts=together,grouped_counts=grouped,present_counts=sampled,
    available_counts=available,agreement=agreement,jaccard=jac,jaccard_summary=js,
    membership_stability=stability,tree=tree,partitions=p,present=present,
    observation_id=ids,min_pair_count=min_pair_count,noise_fraction=noise,
    inference="descriptive_conditional")
}

.pca_boot_cluster_map <- function(boot,i,ids) {
  d <- boot$draws[[i]]; f <- boot$plan$fit
  if(boot$plan$level %in% c("unstructured","individual")) {
    m <- boot$maps[[i]]; j <- match(rownames(d$scores),m$observation_id)
    if(anyNA(j)) .pca_stop("Missing source row mapping.")
    return(m$source_observation_id[j])
  }
  s <- .pca_level_source(f); cols <- unique(c(s$design$treatment,s$design$time))
  a <- f$preprocessing$data_contract$metadata; b <- d$active_metadata
  if(!all(cols %in% names(a)) || !all(cols %in% names(b)) || !identical(as.character(b$observation_id),rownames(d$scores))) .pca_stop("Missing profile keys.")
  vapply(seq_len(nrow(b)),function(j) {
    hit <- rep(TRUE,nrow(a)); for(nm in cols) hit <- hit & as.character(a[[nm]])==as.character(b[[nm]][j])
    if(sum(hit)!=1L) .pca_stop("Ambiguous profile identity.")
    as.character(a$observation_id[hit])
  },character(1))
}

.pca_cluster_boot_options <- function(opts) {
  if(length(opts) && (is.null(names(opts)) || any(!nzchar(names(opts))) || anyDuplicated(names(opts)) ||
      any(names(opts) %in% c("x","method","k","dims","space","seed","medoids","initialization"))))
    .pca_stop("Use named engine options; row-indexed initialization and engine seed are not allowed.")
  opts
}
.pca_cluster_boot_fit <- function(sc,method,k,opts) {
  do.call(pca_cluster,c(list(x=sc,method=method,k=k),opts))
}
.pca_cluster_boot_run <- function(reference_sc, method,k,nboot,seed,opts,draw_context,min_pair_count,budget,mode,control=NULL) {
  control <- .pca_boot_control_check(control)
  if (RNGkind()[2L]=="Box-Muller") .pca_stop("Box-Muller RNG has hidden cached state; use another normal.kind.")
  ids <- rownames(reference_sc); n <- length(ids)
  min_pair_count <- .pca_boot_integer(min_pair_count,"min_pair_count")
  .pca_consensus_budget(n,nboot,budget)
  .pca_boot_rng(seed,function() {
    kind <- RNGkind()
    seeds <- sample.int(.Machine$integer.max,nboot,replace=FALSE)
    ref <- .pca_cluster_boot_fit(reference_sc,method,k,opts)
    p <- matrix(NA_integer_,n,nboot,dimnames=list(ids,NULL)); present <- conflict <- matrix(FALSE,n,nboot,dimnames=list(ids,NULL))
    ledger <- data.frame(attempt=seq_len(nboot),seed=seeds,status=rep("failed",nboot),reason=rep("",nboot),n_conflict=integer(nboot),n_clusters=rep(NA_integer_,nboot),silhouette=rep(NA_real_,nboot))
    context <- list(draw=draw_context,mode=mode,reference_sc=reference_sc,ids=ids,
      method=method,k=k,opts=opts,seeds=seeds,kind=kind)
    execution <- .pca_exec_batches(nboot,control,".pca_exec_cluster_attempt",context,function(i,ans) {
      if(!is.null(ans$reason)) {ledger$reason[i] <<- ans$reason; return(invisible(NULL))}
      p[,i] <<- ans$mapped$labels; present[,i] <<- ans$mapped$present; conflict[,i] <<- ans$mapped$conflict
      ledger$status[i] <<- "valid"; ledger$n_conflict[i] <<- sum(ans$mapped$conflict)
      ledger$n_clusters[i] <<- ans$k; ledger$silhouette[i] <<- ans$silhouette
    })
    out <- pca_cluster_consensus(p,ref$cluster,present,min_pair_count,budget)
    # No silent imputation of absent pairs, or diagonal for ungrouped observations.
    cc <- NA_real_; if(.pca_cluster_budget(n,if(is.null(opts$max_dist_bytes)) 512*1024^2 else opts$max_dist_bytes)) {
      a <- as.numeric(stats::dist(reference_sc)); b <- as.numeric(stats::as.dist(1-out$consensus_matrix)); j <- is.finite(a)&is.finite(b)
      if(sum(j)>1L && stats::sd(a[j])>0 && stats::sd(b[j])>0) cc <- stats::cor(a[j],b[j])
    }
    avg <- function(x) if(all(is.na(x))) NA_real_ else mean(x,na.rm=TRUE)
    out$noise_fraction[rowSums(!is.na(p))==0] <- NA_real_
    structure(c(out,list(method=method,k=ref$k,n=n,nboot=nboot,reference=ref$cluster,
      reference_fit=ref,ledger=ledger,conflict=conflict,n_valid=sum(ledger$status=="valid"),
      valid_fraction=mean(ledger$status=="valid"),mean_stability=avg(out$membership_stability),
      cophenetic_correlation=cc,consensus_distance_correlation=cc,mean_silhouette=avg(ledger$silhouette),mode=mode,engine_options=opts,seed=seed,execution=execution)),class="pca_cluster_stability")
  })
}

#' Cluster stability after design-aware PCA refitting
#' @param boot A pca_design_bootstrap from pca_boot_design.
#' @param method Clustering method accepted by pca_cluster.
#' @param k Fixed number of groups; omit for density or height cuts.
#' @param dims Selected spectral-order score indices.
#' @param space Scores or preprocessed variables (requires keep_fits=TRUE).
#' @param seed Optional local RNG seed for clustering starts.
#' @param min_pair_count Minimum jointly grouped attempts for consensus.
#' @param max_consensus_bytes Approximate workspace budget.
#' @param ... Named clustering options, fixed across attempts.
#' @param control Optional named execution settings from pca_boot_control.
#' @return A pca_cluster_stability with conditional consensus and per-attempt ledger.
#' @details Uses raw spectral-order scores, not matched axes, and recalculated PCA geometry. Non-Euclidean metrics or axis-dependent covariance models may be sensitive to rotations. For repeated copies with conflicting labels, membership is unknown. Failed PCA or clustering draws are not retried. Presence counts refer to successful clustering attempts. Jaccard and ARI/VI are descriptive; no out-of-bag prediction or prediction strength is computed.
#' @examples
#' f <- pca_fit(iris[,1:4],ncomp=2)
#' b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),nboot=5,seed=1)
#' pca_boot_cluster(b,"kmeans",k=3,seed=2)$jaccard_summary
#' pca_boot_cluster(b,"hclust",k=3,linkage="average")$agreement
#' if(requireNamespace("dbscan",quietly=TRUE))
#'   pca_boot_cluster(b,"dbscan",eps=.5,minPts=4)$ledger
#' @export
pca_boot_cluster <- function(boot,method="kmeans",k=NULL,dims=NULL,
    space=c("scores","preprocessed"),seed=NULL,min_pair_count=1L,
    max_consensus_bytes=512*1024^2,...,control=NULL) {
  if(!inherits(boot,"pca_design_bootstrap") || !identical(boot$schema_version,1L) ||
      length(boot$draws)!=boot$n_attempted || length(boot$maps)!=boot$n_attempted || nrow(boot$ledger)!=boot$n_attempted)
    .pca_stop("Expected a valid design bootstrap object.")
  .pca_boot_check_plan(boot$plan); space <- match.arg(space); opts <- .pca_cluster_boot_options(list(...))
  if(space=="preprocessed" && !isTRUE(boot$keep_fits)) .pca_stop("Preprocessed space requires keep_fits=TRUE.")
  ref <- .pca_hierarchy_input(boot$plan$fit,dims,space)$sc
  draw_context <- list(boot=boot,dims=dims,space=space)
  out <- .pca_cluster_boot_run(ref,method,k,boot$n_attempted,seed,opts,draw_context,min_pair_count,max_consensus_bytes,"refit_pca",control)
  out$ledger$pca_status <- boot$ledger$status; out$level <- boot$plan$level; out$space <- space; out$dims <- dims
  out
}

.pca_exec_cluster_attempt <- function(i,context) {
  ans <- tryCatch(withCallingHandlers(.pca_exec_task_rng(context$seeds[i],context$kind,function() {
    sc <- context$reference_sc; d <- context$draw
    if (context$mode=="fixed_geometry_iid") {
      j <- sample.int(nrow(sc),nrow(sc),replace=TRUE); x <- sc[j,,drop=FALSE]
      rownames(x) <- paste0("Draw",seq_along(j)); ids <- rownames(sc)[j]
    } else {
      boot <- d$boot
      if(boot$ledger$status[i]!="valid" || is.null(boot$draws[[i]])) .pca_stop("PCA draw failed: ",boot$ledger$reason[i])
      a <- boot$draws[[i]]
      x <- if(d$space=="scores") .pca_cluster_matrix(a$scores,d$dims) else .pca_hierarchy_input(a$fit,NULL,d$space)$sc
      if(!identical(colnames(x),colnames(sc))) .pca_stop("Draw and reference coordinates differ.")
      ids <- .pca_boot_cluster_map(boot,i,context$ids)
    }
    cl <- .pca_cluster_boot_fit(x,context$method,context$k,context$opts)
    list(mapped=.pca_collapse_partition(ids,cl$cluster,context$ids),k=cl$k,
      silhouette=if(all(is.na(cl$silhouette_per_obs))) NA_real_ else mean(cl$silhouette_per_obs,na.rm=TRUE))
  }),warning=function(w) .pca_stop("Clustering warning: ",conditionMessage(w))),error=function(e)e)
  if(inherits(ans,"error")) list(reason=conditionMessage(ans)) else ans
}
