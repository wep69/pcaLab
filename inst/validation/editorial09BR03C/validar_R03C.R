# Install the 0.8.0.9008 source snapshot first; run in a clean R session.
library(pcaLab)
stopifnot(packageVersion('pcaLab') >= '0.8.0.9008')
root <- system.file('validation','editorial09BR01',package='pcaLab')
ref <- system.file('validation','editorial09BR03C',package='pcaLab')
stopifnot(nzchar(root),nzchar(ref))
registry <- read.csv(file.path(root,'dataset_registry.csv'),stringsAsFactors=FALSE)
num <- read.csv(file.path(ref,'numeric_reference_R03C.csv'),stringsAsFactors=FALSE)
get_case <- function(id) {
  r <- registry[registry$dataset==id,,drop=FALSE]
  stopifnot(nrow(r)==1L)
  d <- read.csv(file.path(root,'datasets',r$file),stringsAsFactors=FALSE)
  list(data=d,x=as.matrix(d[,strsplit(r$response_columns,';',fixed=TRUE)[[1L]],drop=FALSE]))
}
near <- function(ch,key,x,tol=1e-7) {
  y <- num$value[num$chapter==ch & num$metric==key]
  stopifnot(length(y)==1L,length(x)==1L,is.finite(x),abs(x-y)<=tol*max(1,abs(y)))
}
# Parse all five full chapter scripts. Execute the complementary recipes only.
for (f in list.files(ref,pattern='^v0[1-5]-.*[.]R$',full.names=TRUE)) parse(file=f)
for (id in sprintf('v%02d',1:5)) {
  cat('\nComplementary recipe:',id,'\n')
  source(file.path(ref,paste0(id,'-new.R')),local=TRUE)
  if (id=='v01') {
    near(id,'max_leverage',max(lev)); near(id,'sum_leverage',sum(lev))
    near(id,'row1_total',rowSums(Z01^2)[1]); near(id,'row1_retained',rowSums(T01^2)[1])
    near(id,'row1_residual',row_loss[1]); near(id,'dual_eigen_max_error',max(abs(e1-e2[seq_along(e1)])))
  }
  if (id=='v02') {
    near(id,'N_P_full_correlation',Rfull7[1,2]); near(id,'N_P_plane_correlation',Rplane7[1,2])
    near(id,'N_P_omitted_correlation',res7[1,2]); near(id,'N_communality',h7[1]); near(id,'P_communality',h7[2])
    near(id,'largest_pair_error',max(abs(res7[upper.tri(res7)])))
  }
  if (id=='v03') {
    near(id,'observed_pc1',observed)
    stopifnot(length(null_free)==399,length(null_block)==399,all(is.finite(c(null_free,null_block))))
    # Different RNGs: Monte Carlo quantiles and probabilities are not asserted equal.
  }
  if (id=='v04') {
    near(id,'max_delete_angle',max(a10)); near(id,'max_delete_row',which.max(a10))
    near(id,'median_delete_angle',median(a10)); near(id,'min_delete_angle',min(a10))
  }
  if (id=='v05') {
    ev0 <- eigen(S12,symmetric=TRUE)$values
    near(id,'sample_max',max(ev0)); near(id,'sample_trace',sum(ev0)); near(id,'centered_rank',qr(Z12,tol=1e-8)$rank)
    for (a in c(.05,.2,.5)) {
      ev <- eigen((1-a)*S12+a*tau12*diag(p12),symmetric=TRUE)$values
      near(id,paste0('shrink_',a,'_min'),min(ev)); near(id,paste0('shrink_',a,'_condition'),max(ev)/min(ev)); near(id,paste0('shrink_',a,'_trace'),sum(ev))
    }
  }
}
cat('\nComplementary deterministic reference checks completed. The full package tests and original recipes are separate validation gates.\n')
