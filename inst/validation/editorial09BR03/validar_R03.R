# Install the cumulative source first. Run this script from an isolated R session.
args <- commandArgs(trailingOnly=TRUE)
library(pcaLab)
root <- system.file('validation','editorial09BR01',package='pcaLab')
ref <- system.file('validation','editorial09BR03',package='pcaLab')
stopifnot(nzchar(root),nzchar(ref))
r <- read.csv(file.path(root,'dataset_registry.csv'),stringsAsFactors=FALSE)
num <- read.csv(file.path(ref,'numeric_reference.csv'),stringsAsFactors=FALSE)
value <- function(key) {x <- num$value[num$metric==key]; stopifnot(length(x)==1); x}
get_case <- function(id) {a <- r[r$dataset==id,,drop=FALSE]; d <- read.csv(file.path(root,'datasets',a$file)); list(data=d,x=as.matrix(d[,strsplit(a$response_columns,';',fixed=TRUE)[[1]],drop=FALSE]))}
near <- function(x,y,tol=1e-8) stopifnot(length(x)==length(y),all(is.finite(x)),max(abs(x-y))<tol)
A <- matrix(c(-2,-1,-1,-2,1,0,2,3),4,2,byrow=TRUE,dimnames=list(NULL,c('trait1','trait2')))
f <- pca_fit(A,ncomp=2);near(f$eigenvalues,sapply(paste0('hand_eigen_',1:2),value)); near(sum((A-pca_reconstruct(f,ncomp=1))^2),value('hand_rank1_sse'))
for (id in c('G01','G07')) {X <- get_case(id)$x; f <- pca_fit(X,scale=TRUE); near(f$eigenvalues,sapply(paste0(id,'_eigen_',seq_len(ncol(X))),value)); near(f$eigenvalues,prcomp(X,scale.=TRUE)$sdev^2)}
g <- get_case('G02'); fw <- pca_fit(g$x,method='weighted',scale=TRUE,weights=g$data$weight,ncomp=4); near(fw$eigenvalues,sapply(paste0('G02_weighted_eigen_',1:4),value))
cl <- read.csv(file.path(system.file('validation','benchmark09A','reference',package='pcaLab'),'separated_cov_profiles.csv'))
x <- get_case('G10')$x; c0 <- as.matrix(cl[,colnames(x),drop=FALSE]);a <- pca_fit(c0,ncomp=2);b <- pca_fit(x,ncomp=2)
z <- sweep(x,2,colMeans(c0),'-');scores <- z%*%a$loadings;near(sqrt(sum(scores[1,]^2/a$eigenvalues)),value('changed_row_score_distance'));near(sqrt(sum((z-scores%*%t(a$loadings))[1,]^2)),value('changed_row_orthogonal_distance'));near(max(acos(pmin(1,svd(crossprod(a$loadings,b$loadings))$d)))*180/pi,value('clean_contaminated_plane_angle_deg'))
x <- scale(get_case('G12')$x);s <- svd(x,nu=0,nv=0)$d;near(sum(s>max(s)*1e-10),value('G12_centered_rank'));S <- crossprod(x)/(nrow(x)-1);near(min(eigen(.8*S+.2*mean(diag(S))*diag(ncol(S)),symmetric=TRUE,only.values=TRUE)$values),value('G12_isotropic_shrink_min_eigen'))
recipes <- list.files(ref,pattern='^v0[1-5]-.*[.]R$',full.names=TRUE);stopifnot(length(recipes)==5L);for(file in recipes) invisible(parse(file=file))
message('Deterministic references and five recipe parses passed.')
if('--full' %in% args) {
  # Run each recipe independently; this may require optional backends and time.
  for(file in recipes) {message('Running ',basename(file)); source(file,local=new.env(parent=globalenv()))}
}
