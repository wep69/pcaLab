# R10 adaptation of the historical 09A pilot. Run after installing pcaLab 0.8.0.9018. Not executed in R.
# Rscript benchmark_09A.R reference results [M=0] [B=199] [workers=1,2,4,7] [timing_reps=3]
a <- commandArgs(TRUE)
ref <- if(length(a)>=1) a[1] else system.file('validation','benchmark09A','reference',package='pcaLab')
out <- if(length(a)>=2) a[2] else 'results_09A'
M <- if(length(a)>=3) as.integer(a[3]) else 0L
B <- if(length(a)>=4) as.integer(a[4]) else 199L
workers <- if(length(a)>=5) as.integer(strsplit(a[5],',',fixed=TRUE)[[1]]) else c(1L,2L,4L,7L)
reps <- if(length(a)>=6) as.integer(a[6]) else 3L
stopifnot(dir.exists(ref),M>=0,M<=120,B>=5,reps>=1,all(workers>=1),1L %in% workers,!anyDuplicated(workers))
if(M>0L && B<100L) stop("Coverage pilot needs B >= 100.")
workers <- c(1L,setdiff(workers,1L)); dir.create(out,recursive=TRUE,showWarnings=FALSE)
library(pcaLab); stopifnot(as.character(packageVersion('pcaLab'))=='0.8.0.9018')
writeLines(c(capture.output(sessionInfo()),capture.output(Sys.info()),capture.output(extSoftVersion()),capture.output(Sys.getenv(c('OMP_NUM_THREADS','OPENBLAS_NUM_THREADS','MKL_NUM_THREADS')))),file.path(out,'session.txt'))
read <- function(n) read.csv(file.path(ref,n),check.names=FALSE)
write <- function(x,n) write.csv(x,file.path(out,n),row.names=FALSE,na='NA')
vars <- paste0('V',1:4); oracle <- read('oracle_geometry.csv'); proj <- read('oracle_projectors.csv')
ledger <- list(); details <- list(); timing <- list(); coverage <- list(); clresults <- list()
record <- function(stage,case,engine,status,reason='',warnings='') {
  ledger[[length(ledger)+1L]] <<- data.frame(stage=stage,case=case,engine=engine,status=status,reason=reason,warnings=warnings)
  write(do.call(rbind,ledger),'ledger.csv')
}
run <- function(stage,case,engine,fun,pkg=NULL) {
  if(!is.null(pkg)&&!requireNamespace(pkg,quietly=TRUE)) {record(stage,case,engine,'skipped',paste('Missing optional package',pkg));return(NULL)}
  w <- character(); z <- tryCatch(withCallingHandlers(fun(),warning=function(e){w<<-c(w,conditionMessage(e));invokeRestart('muffleWarning')}),error=function(e)e)
  if(inherits(z,'error')) {record(stage,case,engine,'failed',conditionMessage(z),paste(w,collapse=' | '));return(NULL)}
  record(stage,case,engine,'completed','',paste(w,collapse=' | '));z
}
rel <- function(x,y) max(abs(x-y))/max(1,max(abs(y)))
projector <- function(v) tcrossprod(v)
for(i in seq_len(nrow(oracle))) {
  o <- oracle[i,]; nm <- o$case; data <- read(paste0(nm,'_profiles.csv')); X <- as.matrix(data[,vars]); rownames(X)<-data$profile_id
  P <- matrix(NA_real_,4,4); pp <- proj[proj$case==nm,]; P[cbind(pp$row,pp$col)]<-pp$projector
  target <- as.numeric(unlist(o[c('e1','e2')],use.names=FALSE)); sc <- as.logical(o$scale)
  f <- run('geometry',nm,'pcaLab',function(){
    if(o$level=='plain') return(pca_fit(X,scale=sc,ncomp=2))
    d0 <- read(paste0(o$source,'_design.csv')); d <- pca_data(d0[,vars],observation_id=d0$observation_id,metadata=d0[,c('observation_id','trt','block','weight')]); g <- pca_design(d,'trt',block='block',design='RCBD')
    args <- list(data=d,design=g,level=o$level,scale=sc,ncomp=2)
    if(o$level=='weighted_means') args$weights <- 'weight'
    if(o$level=='adjusted_means') args$formula <- ~trt+block
    do.call(pca_experiment,args)
  },if(o$level=='adjusted_means') 'emmeans' else NULL)
  Z <- scale(X,center=TRUE,scale=sc)
  compare <- function(engine,e,V,S,Z0=Z) {
    e <- as.numeric(e)[1:2]; V <- as.matrix(V)[,1:2,drop=FALSE]; S <- as.matrix(S)[,1:2,drop=FALSE]
    er <- rel(e,target); pe <- norm(projector(V)-P,'F'); se <- rel(S,Z0%*%V)
    rr <- sum((Z0-Z0%*%projector(V))^2)/sum(Z0^2)
    ok <- er<=1e-7 && pe<=1e-6 && se<=1e-7 && abs(rr-o$reconstruction_rel_sse)<=1e-7
    details[[length(details)+1L]] <<- data.frame(case=nm,engine=engine,eigen_rel_error=er,projector_error=pe,score_identity_error=se,reconstruction_error=abs(rr-o$reconstruction_rel_sse),pass=ok)
    write(do.call(rbind,details),'geometry_results.csv'); if(!ok) stop('Numerical acceptance criterion failed'); invisible(TRUE)
  }
  if(!is.null(f)) run('acceptance',nm,'pcaLab',function(){
    # Experimental profile order does not affect eigenvalues/projectors; score identity uses stored data.
    ids <- if(o$level=='plain') rownames(f$data) else {m0<-pca_experiment_scores(f);if(o$level=='individual') m0$observation_id else as.character(m0$trt)}
    ix <- match(data$profile_id,ids);stopifnot(!anyNA(ix),!anyDuplicated(ix),length(ids)==nrow(X),rel(as.matrix(f$data)[ix,,drop=FALSE],X)<=1e-7)
    compare('pcaLab',f$eigenvalues,f$loadings,f$scores,f$processed_data)
    m <- pca_variable_metrics(f); stopifnot(max(abs(tapply(m$axis$contribution_pct,m$axis$component,sum)-100))<1e-7)
    if(sc) {oc<-pca_ovalles_collins(f,cutoff=.7)$axis;stopifnot(all(oc$selected==(abs(oc$eigenvector)>.7/sqrt(oc$eigenvalue))))}
    TRUE
  })
  run('acceptance',nm,'prcomp',function(){z<-prcomp(X,center=TRUE,scale.=sc,rank.=2);compare('prcomp',z$sdev^2,z$rotation,z$x);TRUE})
  # Use identical sample-standardized or centered data; population-weighted PCA roots require n/(n-1).
  run('acceptance',nm,'FactoMineR',function(){z<-FactoMineR::PCA(as.data.frame(Z),scale.unit=FALSE,ncp=2,graph=FALSE); e<-z$eig[1:2,1]; V<-sweep(z$var$coord[,1:2,drop=FALSE],2,sqrt(e),'/');compare('FactoMineR',e*nrow(Z)/(nrow(Z)-1),V,z$ind$coord);TRUE},'FactoMineR')
  run('acceptance',nm,'ade4',function(){z<-ade4::dudi.pca(as.data.frame(Z),center=FALSE,scale=FALSE,scannf=FALSE,nf=2);compare('ade4',z$eig*nrow(Z)/(nrow(Z)-1),z$c1,z$li);TRUE},'ade4')
  run('acceptance',nm,'pcaMethods',function(){z<-pcaMethods::pca(Z,method='svd',center=FALSE,scale='none',nPcs=2); V<-z@loadings; S<-z@scores;compare('pcaMethods',apply(S,2,var),V,S);TRUE},'pcaMethods')
}
# Clustering truth is synthetic. ARI conditional on grouped rows, report coverage.
ari <- function(a,b){if(length(a)<2)return(NA_real_);t<-table(a,b);n<-choose(length(a),2);u<-sum(choose(rowSums(t),2));v<-sum(choose(colSums(t),2));x<-sum(choose(t,2));den<-(u+v)/2-u*v/n;if(abs(den)<1e-14)return(as.numeric(all(outer(a,a,'==')==outer(b,b,'=='))));(x-u*v/n)/den}
for(nm in c('well_separated','overlap')){
  x<-read(paste0('cluster_',nm,'.csv'));f<-pca_fit(x[,vars],scale=TRUE,ncomp=2)
  methods<-list(ward=function()pca_cluster_hierarchical(f,k=3),kmeans=function()pca_cluster_partition(f,k=3,seed=123),pam=function()pca_cluster_partition(f,k=3,method='pam'),clara=function()pca_cluster_partition(f,k=3,method='clara',seed=123),gmm=function()pca_cluster_probabilistic(f,k=3,seed=123),fuzzy=function()pca_cluster_fuzzy(f,k=3,seed=123),dbscan=function()pca_cluster_density(f,eps=.5,minPts=5),hdbscan=function()pca_cluster_density(f,method='hdbscan',minPts=5))
  deps<-c(ward=NA,kmeans=NA,pam='cluster',clara='cluster',gmm='mclust',fuzzy='e1071',dbscan='dbscan',hdbscan='dbscan')
  for(m in names(methods))run('clustering',nm,m,function(){z<-methods[[m]]();g<-z$cluster; keep<-g>0; v<-pca_cluster_validate(z)$metrics; clresults[[length(clresults)+1L]]<<-data.frame(case=nm,method=m,n=length(g),grouped=sum(keep),coverage=mean(keep),ari_grouped=ari(x$truth[keep],g[keep]),silhouette=v$silhouette,k=v$k);write(do.call(rbind,clresults),'clustering_results.csv');TRUE},if(is.na(deps[m]))NULL else deps[m])
}
# Optional pilot on same generated samples, with independent R RNG draws. All failures counted in ledger.
if(M>0){ samples<-read('pilot_samples.csv'); truth<-c(separated=.825,near_tie=.795); for(nm in names(truth)) for(i in seq_len(M)){
  x<-samples[samples$scenario==nm & samples$replicate==i,vars]; id<-paste(nm,i,sep='_')
  z<-run('coverage',id,'pcaLab',function(){f<-pca_fit(x,scale=TRUE,ncomp=2); b<-pca_boot_design(pca_boot_plan(f,'iid',TRUE),B,seed=202600+i); al<-pca_boot_align(b,control=pca_boot_control(keep_projections=FALSE)); v<-pca_boot_variable_metrics(al,min_valid=100,min_fraction=.8); oc<-pca_boot_oc(al,cutoffs=c(.5,.7),min_valid=100,min_fraction=.8); a1<-v$axis[v$axis$variable=='V1' & v$axis$component_index==1 & v$axis$metric=='contribution_pct',]; a2<-v$subspace[v$subspace$variable=='V1' & v$subspace$k==2 & v$subspace$metric=='communality',]; fr<-oc$axis[oc$axis$variable=='V1' & oc$axis$component_index==1 & abs(oc$axis$cutoff-.7)<1e-10,]$selection_frequency; data.frame(scenario=nm,replicate=i,metric=c('PC1_contribution_V1','PC1_PC2_communality_V1'),attempted=B,eligible=c(a1$n_eligible,a2$n_eligible),reported=c(a1$sufficient,a2$sufficient),lower=c(a1$lower,a2$lower),upper=c(a1$upper,a2$upper),truth=c(25,truth[nm]),selection_frequency_070=c(fr,NA_real_),status='completed')})
  if(is.null(z))z<-data.frame(scenario=nm,replicate=i,metric=c('PC1_contribution_V1','PC1_PC2_communality_V1'),attempted=B,eligible=NA,reported=FALSE,lower=NA,upper=NA,truth=c(25,truth[nm]),selection_frequency_070=NA,status='failed')
  z$covered<-ifelse(z$reported,z$lower<=z$truth & z$upper>=z$truth,NA);coverage[[length(coverage)+1L]]<-z;write(do.call(rbind,coverage),'coverage_replicates.csv')
}; x<-do.call(rbind,coverage); sm<-do.call(rbind,lapply(split(x,list(x$scenario,x$metric),drop=TRUE),function(g){r<-sum(g$reported);c<-sum(g$covered,na.rm=TRUE);p<-if(r)c/r else NA_real_;data.frame(scenario=g$scenario[1],metric=g$metric[1],replicates=nrow(g),reported=r,covered=c,report_rate=r/nrow(g),conditional_coverage=p,coverage_mcse=if(r)sqrt(p*(1-p)/r)else NA_real_,reported_and_covered=c/nrow(g),failures=sum(g$status=='failed'))}));write(sm,'coverage_summary.csv') }
# Timing: fixed input, compare end-to-end fit and baseline; report size of returned object, not peak RAM.
set.seed(2026)
for(n in c(250L,1000L,5000L))for(p in c(10L,40L)){
  X<-matrix(rnorm(n*p),n,p); colnames(X)<-paste0('v',seq_len(p))
  for(r in seq_len(reps))for(m in if(r%%2L)c('pcaLab','prcomp')else c('prcomp','pcaLab'))run('timing',paste(n,p,r,sep=':'),m,function(){invisible(gc()); t<-system.time(z<-if(m=='pcaLab')pca_fit(X,scale=TRUE,ncomp=3)else prcomp(X,scale.=TRUE,rank.=3))[['elapsed']];timing[[length(timing)+1L]]<<-data.frame(n=n,p=p,repetition=r,method=m,elapsed_seconds=t,object_bytes=as.numeric(object.size(z)));write(do.call(rbind,timing),'timing_results.csv');TRUE})
}
# Parallel benchmark of same seeds, maps, geometry and consensus. No speedup if clock rounds to zero.
parallel_results<-list(); X<-as.matrix(read('balanced_design.csv')[,vars]); md<-read('balanced_design.csv')[,c('observation_id','trt','block')]; d<-pca_data(X,observation_id=md$observation_id,metadata=md);g<-pca_design(d,'trt',block='block',design='RCBD')
for(level in c('individual','means'))for(r in seq_len(reps)){
  f<-pca_experiment(d,g,level=level,ncomp=2);plan<-pca_boot_plan(f,'block',TRUE);base<-NULL;bt<-NULL
  for(w in workers)run('parallel',paste(level,r,w,sep=':'),'PSOCK',function(){ctl<-pca_boot_control(workers=w,batch_size=32,keep_projections=FALSE);tm<-system.time({b<-pca_boot_design(plan,B,seed=456+r,control=ctl);al<-pca_boot_align(b,control=ctl);cl<-pca_boot_cluster(b,'hclust',k=3,seed=789+r,control=ctl)})[['elapsed']];z<-list(b$ledger,b$maps,b$draws,al$axis_summary,al$subspace_summary,cl$consensus_matrix);if(w==1){base<<-z;bt<<-tm};eq<-if(is.null(base))FALSE else isTRUE(all.equal(base,z,tolerance=1e-8));parallel_results[[length(parallel_results)+1L]]<<-data.frame(level=level,replicate=r,workers=w,attempts=B,elapsed_seconds=tm,speedup=if(!is.null(bt)&&tm>0)bt/tm else NA_real_,object_bytes=as.numeric(object.size(b)+object.size(al)+object.size(cl)),equivalent=eq);write(do.call(rbind,parallel_results),'parallel_results.csv');if(!eq)stop('Parallel numerical equivalence failed');TRUE})
}
L<-do.call(rbind,ledger); print(table(L$stage,L$status)); if(any(L$status=='failed'))stop('Benchmark has recorded failures; inspect ledger.csv.')
