# R05 reconstructed recipes. Run after installing pcaLab. Optional models may be skipped or report errors explicitly.
# r05-data-registry, eval=FALSE
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r05-v14-individual, eval=FALSE
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols], observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
f <- pca_experiment(d,g,level="individual",ncomp=2)
print(head(pca_experiment_scores(f)))
Z <- scale(as.matrix(z[cols])); B <- do.call(rbind,lapply(seq_len(nrow(z)),
  function(i) colMeans(Z[z$trt==z$trt[i],,drop=FALSE])))
W <- Z-B
stopifnot(max(abs(crossprod(Z)-crossprod(B)-crossprod(W)))<1e-9)
print(c(within=sum(W^2)/sum(Z^2),between=sum(B^2)/sum(Z^2)))

# r05-v14-means, eval=FALSE
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols], observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
a <- pca_aggregate(d,g)
f <- pca_experiment(d,g,level="means",ncomp=2)
print(a$groups); print(a$data$data); print(pca_experiment_scores(f))
stopifnot(nrow(a$data$data)==5L, qr(scale(a$data$data))$rank<=4L)

# r05-v14-weighted, eval=FALSE
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
a <- pca_aggregate(d,g); w <- pca_aggregate(d,g,weights="weight")
print(w$data$data-a$data$data)
print(head(w$membership))
f <- pca_experiment(d,g,level="weighted_means",weights="weight",ncomp=2)
print(pca_experiment_scores(f))
