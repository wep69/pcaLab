# R05 reconstructed recipes. Run after installing pcaLab. Optional models may be skipped or report errors explicitly.
# r05-data-registry, eval=FALSE
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r05-v15-balanced, eval=FALSE
library(pcaLab)
if (requireNamespace("emmeans", quietly=TRUE)) {
 z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
 d <- pca_data(z[cols],observation_id=z$observation_id,
               metadata=z[c("observation_id","trt","block","weight")])
 g <- pca_design(d,"trt",block="block",design="RCBD")
 a <- pca_aggregate(d,g)
 m <- pca_adjusted_means(d,g,formula=~trt+block,marginal_weights="equal")
 ix <- match(a$groups$trt,m$groups$trt)
 stopifnot(!anyNA(ix), max(abs(a$data$data-m$data$data[ix,]))<1e-8)
 f <- pca_experiment(d,g,level="adjusted_means",formula=~trt+block,ncomp=2)
 print(pca_experiment_scores(f))
}

# r05-v15-incomplete, eval=FALSE
library(pcaLab)
if (requireNamespace("emmeans", quietly=TRUE)) {
 z <- get_case("G03"); cols <- c("V1","V2","V3","V4")
 d <- pca_data(z[cols],observation_id=z$observation_id,
               metadata=z[c("observation_id","trt","block","weight")])
 g <- pca_design(d,"trt",block="block",design="RCBD")
 H <- model.matrix(~factor(trt)+factor(block),data=z)
 stopifnot(qr(H)$rank==ncol(H), nrow(H)-ncol(H)==15L)
 m <- pca_adjusted_means(d,g,~trt+block,marginal_weights="equal")
 print(m$means); print(m$diagnostics)
 f <- pca_experiment(d,g,level="adjusted_means",formula=~trt+block,ncomp=2)
 print(pca_experiment_scores(f))
}

# r05-v15-disconnected, eval=FALSE
library(pcaLab)
z <- get_case("G02")
z <- z[(z$trt %in% c("T1","T2") & z$block %in% c("B1","B2","B3")) |
       (z$trt %in% c("T3","T4","T5") & z$block %in% c("B4","B5","B6")),]
cols <- c("V1","V2","V3","V4")
H <- model.matrix(~factor(trt)+factor(block),data=z)
stopifnot(qr(H)$rank<ncol(H))
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
if (requireNamespace("emmeans",quietly=TRUE)) {
 stopifnot(inherits(try(pca_adjusted_means(d,g,~trt+block),silent=TRUE),"try-error"))
}

# r05-v15-reference-grid, eval=FALSE
library(pcaLab)
z <- get_case("G03"); cols <- c("V1","V2","V3","V4")
z$trt <- factor(z$trt); z$block <- factor(z$block)
H <- model.matrix(~trt+block,z)
G <- expand.grid(trt=levels(z$trt),block=levels(z$block))
G$trt <- factor(G$trt,levels=levels(z$trt)); G$block <- factor(G$block,levels=levels(z$block))
Hg <- model.matrix(~trt+block,G)
stopifnot(identical(colnames(H),colnames(Hg)))
coef <- qr.coef(qr(H),as.matrix(z[cols]))
L <- rowsum(Hg,G$trt)/as.vector(table(G$trt))
reference <- L %*% coef
if (requireNamespace("emmeans",quietly=TRUE)) {
 d <- pca_data(z[cols],observation_id=z$observation_id,
               metadata=z[c("observation_id","trt","block","weight")])
 g <- pca_design(d,"trt",block="block",design="RCBD")
 a <- pca_adjusted_means(d,g,~trt+block,marginal_weights="equal")
 k <- match(as.character(a$groups$trt),rownames(reference))
 stopifnot(!anyNA(k),max(abs(a$data$data-reference[k,]))<1e-8)
}
