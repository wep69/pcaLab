# New R04 recipes only. Requires installed pcaLab.
library(pcaLab)
root <- system.file("validation", "editorial09BR01", package="pcaLab")
stopifnot(nzchar(root))
registry <- read.csv(file.path(root,"dataset_registry.csv"), stringsAsFactors=FALSE)
get_case <- function(id) {
  r <- registry[registry$dataset==id,,drop=FALSE]
  stopifnot(nrow(r)==1L)
  d <- read.csv(file.path(root,"datasets",r$file),stringsAsFactors=FALSE)
  vars <- strsplit(r$response_columns,";",fixed=TRUE)[[1L]]
  list(data=d, x=as.matrix(d[,vars,drop=FALSE]), registry=r)
}

g <- get_case("G04")
z <- scale(g$x); d <- g$data
mean_rows <- function(x,id) {
  mm <- rowsum(x,id)/as.vector(table(id))
  mm[match(id,rownames(mm)),,drop=FALSE]
}
a <- mean_rows(z,d$N_level)
b <- mean_rows(z,d$water)
cell <- mean_rows(z,interaction(d$N_level,d$water,drop=TRUE))
ab <- cell-a-b
res <- z-cell
s <- c(N=sum(a^2),Water=sum(b^2),Interaction=sum(ab^2),Residual=sum(res^2))
s; stopifnot(abs(sum(s)-sum(z^2))<1e-9)
meta <- transform(d,N_level=factor(N_level),water=factor(water),
                  treatment=interaction(N_level,water,drop=TRUE))
obj <- pca_data(g$x,observation_id=d$observation_id,metadata=meta)
contract <- pca_design(obj,c("N_level","water"),design="factorial")
as <- pca_asca(obj,~N_level*water,contract,scale=TRUE,ncomp=2,nperm=0)
str(as,max.level=1)

g <- get_case("G07"); x <- g$x
rownames(x) <- g$data$observation_id
blocks <- list(NPK=x[,1:3],CaMg=x[,4:5])
stopifnot(identical(rownames(blocks$NPK),rownames(blocks$CaMg)))
mb <- pca_multiblock(blocks,ncomp=2,block_scale="frobenius",scale=TRUE)
mb$extra$block_contributions
stopifnot(max(abs(colSums(mb$extra$block_contributions)-1))<1e-8)
mb_none <- pca_multiblock(blocks,ncomp=2,block_scale="none",scale=TRUE)
mb_none$extra$block_contributions

g <- get_case("G07"); x <- g$x
state <- pca_incremental_init(ncol(x),center=TRUE,scale=FALSE)
for(i in split(seq_len(nrow(x)),rep(1:6,each=12))) {
  state <- pca_incremental_update(state,x[i,,drop=FALSE])
}
stopifnot(isTRUE(all.equal(unname(state$M2/(state$n-1)),unname(cov(x)),tolerance=1e-10)))
f <- pca_incremental_finalize(state,ncomp=ncol(x))
stopifnot(isTRUE(all.equal(as.numeric(f$eigenvalues),eigen(cov(x),symmetric=TRUE,only.values=TRUE)$values,tolerance=1e-8)))
stopifnot(nrow(f$scores)==0)
