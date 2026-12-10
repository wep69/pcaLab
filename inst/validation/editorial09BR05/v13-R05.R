# R05 reconstructed recipes. Run after installing pcaLab. Optional models may be skipped or report errors explicitly.
# r05-data-registry, eval=FALSE
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r05-v13-block, eval=FALSE
library(pcaLab)
b <- get_case("G02"); i <- get_case("G03")
cols <- c("V1", "V2", "V3", "V4")
make_block <- function(z) {
  d <- pca_data(z[cols], observation_id=z$observation_id,
                metadata=z[c("observation_id", "trt", "block", "weight")])
  g <- pca_design(d, treatment="trt", block="block", design="RCBD")
  list(data=d, design=g)
}
full <- make_block(b); inc <- make_block(i)
pca_design_audit(full$design); pca_design_audit(inc$design)
print(with(b, table(block,trt))); print(with(i, table(block,trt)))
f <- pca_experiment(full$data, full$design, ncomp=2)
plan <- pca_boot_plan(f, scheme="block", confirm=TRUE)
print(plan$audit)

# r05-v13-split, eval=FALSE
library(pcaLab)
z <- get_case("G05")
cols <- c("yield_t_ha", "height_cm", "leaf_N_g_kg", "leaf_P_g_kg")
m <- z[c("observation_id", "block", "water", "cultivar", "whole_plot", "plot")]
d <- pca_data(z[cols], observation_id=z$observation_id, metadata=m)
g <- pca_design(d, treatment=c("water","cultivar"), block="block",
                design="split_plot", unit="plot", whole_plot="whole_plot",
                whole_plot_factors="water")
print(pca_design_audit(g))
stopifnot(length(unique(m$whole_plot))==8L, length(unique(m$plot))==24L)
f <- pca_experiment(d,g,ncomp=2)
try(pca_boot_plan(f,scheme="unit",confirm=TRUE))

# r05-v13-repeated, eval=FALSE
library(pcaLab)
z <- get_case("G06")
cols <- c("yield_t_ha", "height_cm", "leaf_N_g_kg", "leaf_P_g_kg")
m <- z[c("observation_id", "trt", "plot", "day")]
d <- pca_data(z[cols], observation_id=z$observation_id, metadata=m)
g <- pca_design(d,treatment="trt",design="repeated",unit="plot",time="day")
print(pca_design_audit(g))
f <- pca_experiment(d,g,ncomp=2)
try(pca_boot_plan(f,scheme="iid",confirm=TRUE))
p <- pca_boot_plan(f,scheme="unit",confirm=TRUE)
print(p$audit)
