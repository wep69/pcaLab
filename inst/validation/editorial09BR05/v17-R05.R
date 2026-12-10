# R05 reconstructed recipes. Run after installing pcaLab. Optional models may be skipped or report errors explicitly.
# r05-data-registry, eval=FALSE
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r05-v17-replicates, eval=FALSE
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
f <- pca_experiment(d,g,level="means",ncomp=2)
a <- pca_project_replicates(f)
print(a$profiles); print(head(a$observations)); print(a$score_centroids)

# r05-v17-centroids, eval=FALSE
library(pcaLab)
z <- get_case("G02"); cols <- c("V1","V2","V3","V4")
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","block","weight")])
g <- pca_design(d,"trt",block="block",design="RCBD")
i <- pca_experiment(d,g,level="individual",ncomp=2)
m <- pca_experiment(d,g,level="means",ncomp=2)
a <- pca_project_centroids(i)
print(a$profiles); print(a$score_centroids)
c <- pca_compare_levels(list(individual=i,means=m),ncomp=2)
print(c$pairs); print(c$angles)

# r05-v17-time, eval=FALSE
library(pcaLab)
z <- get_case("G06")
cols <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
base <- z[z$day==min(z$day),]
d <- pca_data(base[cols],observation_id=base$observation_id,
              metadata=base[c("observation_id","trt","plot","day")])
f <- pca_fit(d,center=TRUE,scale=TRUE,ncomp=2)
s <- pca_supplementary(f,observations=z[cols])
print(head(s$observation_scores))
