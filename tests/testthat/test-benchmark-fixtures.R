.bench_ref <- function(name) {
  path <- system.file('validation','benchmark09A','reference',name,package='pcaLab')
  stopifnot(nzchar(path)); read.csv(path,check.names=FALSE)
}
test_that('sample spectra and rank-two projectors agree with independent fixtures', {
  o <- .bench_ref('oracle_geometry.csv'); p <- .bench_ref('oracle_projectors.csv')
  for(nm in c('separated_uv','exact_tie_uv','mixed_units_cov','collinear_uv')) {
    x <- .bench_ref(paste0(nm,'_profiles.csv')); z<-o[o$case==nm,]; f<-pca_fit(x[,paste0('V',1:4)],scale=as.logical(z$scale),ncomp=2)
    target<-as.numeric(unlist(z[c('e1','e2')],use.names=FALSE)); expect_lt(max(abs(f$eigenvalues-target))/max(1,max(target)),1e-7)
    q<-p[p$case==nm,]; P<-matrix(NA_real_,4,4);P[cbind(q$row,q$col)]<-q$projector
    expect_lt(norm(tcrossprod(f$loadings)-P,'F'),1e-6)
  }
})
test_that('original-scale weighted profiles match independent incomplete-block fixture', {
  x<-.bench_ref('unbalanced_design.csv'); vars<-paste0('V',1:4);d<-pca_data(x[,vars],observation_id=x$observation_id,metadata=x[,c('observation_id','trt','block','weight')]);g<-pca_design(d,'trt',block='block',design='RCBD');f<-pca_experiment(d,g,level='weighted_means',weights='weight',ncomp=2)
  z<-.bench_ref('unbalanced_weighted_means_profiles.csv'); i<-match(z$profile_id,pca_experiment_scores(f)$trt)
  expect_false(anyNA(i));expect_equal(unname(as.matrix(f$data)[i,]),unname(as.matrix(z[,vars])),tolerance=1e-8)
})
test_that('adjusted profiles agree with independent least squares grid', {
  skip_if_not_installed('emmeans'); x<-.bench_ref('unbalanced_design.csv');vars<-paste0('V',1:4);d<-pca_data(x[,vars],observation_id=x$observation_id,metadata=x[,c('observation_id','trt','block')]);g<-pca_design(d,'trt',block='block',design='RCBD');f<-pca_experiment(d,g,level='adjusted_means',formula=~trt+block,ncomp=2)
  z<-.bench_ref('unbalanced_adjusted_means_profiles.csv');i<-match(z$profile_id,pca_experiment_scores(f)$trt);expect_false(anyNA(i));expect_equal(unname(as.matrix(f$data)[i,]),unname(as.matrix(z[,vars])),tolerance=1e-8)
})
test_that('whole retained tied subspace stays interpretable without fixed axis signs', {
  x<-.bench_ref('exact_tie_uv_profiles.csv'); f<-pca_fit(x[,paste0('V',1:4)],scale=TRUE,ncomp=2)
  expect_equal(unname(f$eigenvalues),c(1.6,1.6),tolerance=1e-8)
  expect_equal(sum(f$variance_explained),.8,tolerance=1e-8)
})
