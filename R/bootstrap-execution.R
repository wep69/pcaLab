# Explicit execution controls. No global backend and no implicit parallelism.
#' Configure batched bootstrap execution
#' @param workers Positive integer number of local R processes; one is sequential.
#' @param batch_size Maximum number of attempts transferred per batch.
#' @param max_result_bytes Approximate cumulative task-result budget in bytes (Inf disables).
#' @param keep_projections Retain rotated scores and loadings for each aligned subspace.
#' @return A pca_boot_control object for design refits, alignment and clustering.
#' @details PSOCK uses an installed copy of the same package version and local
#' library paths. Attempt seeds are assigned before dispatch. No automatic retry
#' or fallback on infrastructure errors. The budget is a sum of object.size
#' estimates, not a peak-memory limit; workers duplicate shared input. The compact
#' alignment option retains axes, rotations, covariance and subspace diagnostics,
#' but drops redundant rotated score/loading matrices. External BLAS threading
#' must be configured separately if environment hints are not honored.
#' @examples
#' pca_boot_control()
#' pca_boot_control(workers=2, batch_size=20)
#' pca_boot_control(keep_projections=FALSE, max_result_bytes=128*1024^2)
#'
#' # Apply a sequential memory-saving specification to a small refit job.
#' f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
#' ctl <- pca_boot_control(workers = 1, batch_size = 2)
#' pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
#'                 nboot = 5, seed = 42, control = ctl)$ledger
#' @export
pca_boot_control <- function(workers=1L, batch_size=32L, max_result_bytes=Inf,
                             keep_projections=TRUE) {
  workers <- .pca_boot_integer(workers,"workers")
  batch_size <- .pca_boot_integer(batch_size,"batch_size")
  if (!is.numeric(max_result_bytes) || is.complex(max_result_bytes) ||
      length(max_result_bytes)!=1L || is.na(max_result_bytes) || max_result_bytes<=0)
    .pca_stop("max_result_bytes must be positive or Inf.")
  if (!is.logical(keep_projections) || length(keep_projections)!=1L || is.na(keep_projections))
    .pca_stop("keep_projections must be TRUE or FALSE.")
  structure(list(workers=workers,batch_size=batch_size,max_result_bytes=max_result_bytes,
    keep_projections=keep_projections),class="pca_boot_control")
}

.pca_boot_control_check <- function(control) {
  if (is.null(control)) return(pca_boot_control())
  if (!inherits(control,"pca_boot_control") || !identical(control,do.call(pca_boot_control,unclass(control))))
    .pca_stop("Invalid bootstrap execution control.")
  control
}

# Preserve caller RNG state around infrastructure setup and task dispatch.
.pca_exec_rng_state <- function() list(kind=RNGkind(),seed=get0(".Random.seed",envir=.GlobalEnv,inherits=FALSE))
.pca_exec_restore_rng <- function(state) {
  if (!identical(RNGkind(),state$kind)) suppressWarnings(do.call(RNGkind,as.list(state$kind)))
  if (is.null(state$seed)) {
    if (exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv)
  } else assign(".Random.seed",state$seed,envir=.GlobalEnv)
  invisible(NULL)
}
.pca_exec_task_rng <- function(seed,kind,fun) {
  state <- .pca_exec_rng_state(); on.exit(.pca_exec_restore_rng(state),add=TRUE)
  if (!identical(RNGkind(),kind)) suppressWarnings(do.call(RNGkind,as.list(kind)))
  set.seed(seed)
  fun()
}

# Isolate socket bootstrap functions from the caller frame before serialization.
.pca_exec_worker_init <- function(lib,paths,version) {
  .libPaths(paths)
  ns <- loadNamespace("pcaLab",lib.loc=lib)
  if (!identical(as.character(getNamespaceVersion(ns)),version)) stop("Worker package version mismatch.")
  options(pcaLab.bootstrap.worker=TRUE)
  TRUE
}
environment(.pca_exec_worker_init) <- baseenv()
.pca_exec_worker_context <- function(context, task_name) {
  assign(".pcaLab_boot_context",context,envir=.GlobalEnv)
  assign(".pcaLab_boot_task",get(task_name,envir=asNamespace("pcaLab"),inherits=FALSE),envir=.GlobalEnv)
  TRUE
}
environment(.pca_exec_worker_context) <- baseenv()
.pca_exec_worker_attempt <- function(i) {
  get(".pcaLab_boot_task",envir=.GlobalEnv,inherits=FALSE)(i,get(".pcaLab_boot_context",envir=.GlobalEnv,inherits=FALSE))
}
environment(.pca_exec_worker_attempt) <- baseenv()

.pca_exec_cluster <- function(workers) {
  if (isTRUE(getOption("pcaLab.bootstrap.worker"))) .pca_stop("Nested bootstrap workers are not supported.")
  path <- getNamespaceInfo(asNamespace("pcaLab"),"path")
  if (!file.exists(file.path(path,"Meta","package.rds")))
    .pca_stop("PSOCK requires an installed pcaLab package, not a source-only load_all session.")
  lib <- dirname(path); version <- as.character(getNamespaceVersion("pcaLab"))
  vars <- c("OMP_NUM_THREADS","OPENBLAS_NUM_THREADS","MKL_NUM_THREADS","VECLIB_MAXIMUM_THREADS","BLIS_NUM_THREADS")
  old <- Sys.getenv(vars,unset=NA_character_)
  on.exit({
    Sys.unsetenv(vars[is.na(old)])
    if (any(!is.na(old))) do.call(Sys.setenv,as.list(stats::setNames(old[!is.na(old)],vars[!is.na(old)])))
  },add=TRUE)
  do.call(Sys.setenv,as.list(stats::setNames(rep("1",length(vars)),vars)))
  cl <- parallel::makePSOCKcluster(workers)
  ok <- FALSE; on.exit(if(!ok) try(parallel::stopCluster(cl),silent=TRUE),add=TRUE)
  initialized <- parallel::clusterCall(cl,.pca_exec_worker_init,lib,.libPaths(),version)
  if (!all(vapply(initialized,isTRUE,logical(1)))) .pca_stop("Worker initialization failed.")
  ok <- TRUE
  cl
}

# Task contexts contain only immutable inputs, never a socket or consumer closure.
# Consumer commits in attempt order; each batch can be discarded immediately.
.pca_exec_batches <- function(n,control,task_name,context,consume) {
  control <- .pca_boot_control_check(control)
  workers <- min(control$workers,control$batch_size,n)
  if (workers>1L && isTRUE(getOption("pcaLab.bootstrap.worker"))) .pca_stop("Nested bootstrap workers are not supported.")
  state <- .pca_exec_rng_state(); on.exit(.pca_exec_restore_rng(state),add=TRUE)
  if (identical(state$kind[2L],"Box-Muller")) .pca_stop("Box-Muller RNG has hidden cached state; use another normal.kind for this workflow.")
  task <- get(task_name,envir=asNamespace("pcaLab"),inherits=FALSE)
  start <- proc.time()[[3L]]; cl <- NULL; bytes <- 0; batches <- 0L
  if (workers>1L) {
    cl <- .pca_exec_cluster(workers)
    on.exit(try(parallel::stopCluster(cl),silent=TRUE),add=TRUE)
    parallel::clusterCall(cl,.pca_exec_worker_context,context,task_name)
  }
  for (first in seq.int(1L,n,by=control$batch_size)) {
    ix <- seq.int(first,min(as.double(n),as.double(first)+control$batch_size-1))
    res <- if (is.null(cl)) lapply(ix,task,context=context) else parallel::parLapply(cl,ix,.pca_exec_worker_attempt)
    for (j in seq_along(ix)) {
      bytes <- bytes+as.numeric(utils::object.size(res[[j]]))
      if (bytes>control$max_result_bytes) .pca_stop("Bootstrap task-result budget exceeded; reduce nboot or stored results.")
      consume(ix[j],res[[j]])
    }
    batches <- batches+1L; rm(res)
  }
  list(backend=if(workers>1L) "PSOCK" else "sequential",workers_requested=control$workers,
    workers_used=workers,batch_size=control$batch_size,n_batches=batches,
    task_result_bytes=bytes,max_result_bytes=control$max_result_bytes,
    elapsed_seconds=unname(proc.time()[[3L]]-start),thread_hint=if(workers>1L) "one_thread_worker_environment_not_verified" else "unchanged",
    keep_projections=control$keep_projections,seed_policy="attempt_index")
}
