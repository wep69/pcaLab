# R05 reconstructed recipes. Run after installing pcaLab. Optional models may be skipped or report errors explicitly.
# r05-data-registry, eval=FALSE
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r05-v12-keyed, eval=FALSE
library(pcaLab)
g <- get_case("G01")
xcols <- c("yield_t_ha", "height_cm", "leaf_N_g_kg", "leaf_P_g_kg")
m <- g[c("observation_id", "trt", "rep")]
m <- m[rev(seq_len(nrow(m))), ]
d <- pca_data(g[xcols], observation_id=g$observation_id, metadata=m)
stopifnot(identical(as.character(d$metadata$trt), as.character(g$trt)))
pca_validate_data(d)

# r05-v12-missing, eval=FALSE
library(pcaLab)
g <- get_case("G01")
xcols <- c("yield_t_ha", "height_cm", "leaf_N_g_kg", "leaf_P_g_kg")
X <- g[xcols]
X[c(2,5,12), 1] <- NA_real_
X[c(4,8), 3] <- NA_real_
m <- g[c("observation_id", "trt", "rep")]
d <- pca_data(X, observation_id=g$observation_id, metadata=m, missing="keep")
print(d$audit)
stopifnot(sum(d$audit$missing)==5L, nrow(d$data)==24L)
try(pca_data(X, observation_id=g$observation_id, metadata=m, missing="fail"))
bad <- m; bad$observation_id[2] <- bad$observation_id[1]
try(pca_data(g[xcols], observation_id=g$observation_id, metadata=bad))

# r05-v12-supplementary, eval=FALSE
library(pcaLab)
g <- get_case("G07")
xcols <- c("N_g_kg", "P_g_kg", "K_g_kg", "Ca_g_kg", "Mg_g_kg")
vm <- data.frame(variable_id=xcols, unit=rep("g/kg", length(xcols)))
d <- pca_data(g[xcols], observation_id=g$observation_id,
              metadata=g[c("observation_id", "yield_t_ha")],
              variable_metadata=vm)
f <- pca_fit(d, center=TRUE, scale=TRUE, ncomp=2)
z <- pca_supplementary(f, variables=cbind(yield=g$yield_t_ha))
print(z$variable_correlations)
