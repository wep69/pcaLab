# New R07 recipes only. Install pcaLab 0.8.0.9014 before running.
library(pcaLab)

# r07-data-registry, eval=FALSE
read_r07 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r07-blocks, eval=FALSE
g <- read_r07("G02")
x <- pca_data(g[c("V1","V2","V3","V4")],
              observation_id=g$observation_id, metadata=g[c("observation_id","trt","block")])
d <- pca_design(x, treatment="trt", block="block", design="RCBD")
f <- pca_experiment(x,d,level="means",scale=TRUE,ncomp=2)
p <- pca_boot_plan(f,"block",confirm=TRUE)
s <- pca_boot_sample(p,seed=2301)
stopifnot(nrow(s$map)==30L, length(unique(s$map$sampling_copy))==6L)
stopifnot(all(table(s$map$sampling_copy)==5L),
          !anyDuplicated(s$map$observation_id))
print(p$audit); print(s$map)
b <- pca_boot_design(p,nboot=49,seed=2302)
stopifnot(nrow(b$ledger)==49L,b$n_valid==sum(b$ledger$status=="valid"))
print(table(b$ledger$status)); print(b$ledger$reason[b$ledger$status!="valid"])

# r07-units, eval=FALSE
g <- read_r07("G06")
x <- pca_data(g[c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")],
              observation_id=g$observation_id, metadata=g[c("observation_id","trt","plot","day")])
d <- pca_design(x,"trt",design="repeated",unit="plot",time="day")
f <- pca_experiment(x,d,level="individual",ncomp=2,scale=TRUE)
wrong <- try(pca_boot_plan(f,"iid",confirm=TRUE),silent=TRUE)
stopifnot(inherits(wrong,"try-error"))
p <- pca_boot_plan(f,"unit",confirm=TRUE)
s <- pca_boot_sample(p,seed=2303)
stopifnot(nrow(s$map)==60L, length(unique(s$map$sampling_copy))==12L,
          all(table(s$map$sampling_copy)==5L))
print(table(s$data$metadata$plot,s$data$metadata$day))
b <- pca_boot_design(p,49,seed=2304)
print(b$ledger)

# r07-splitplot, eval=FALSE
g <- read_r07("G05")
print(names(g))
# Construct distinct IDs from the declared block, water and cultivar layout.
g$wp_copy <- interaction(g$block,g$water,drop=TRUE)
g$subplot_copy <- interaction(g$block,g$water,g$cultivar,drop=TRUE)
x <- pca_data(g[c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")],
              observation_id=g$observation_id, metadata=g[c("observation_id","block","water","cultivar","wp_copy","subplot_copy")])
d <- pca_design(x,c("water","cultivar"),block="block",design="split_plot",
                unit="subplot_copy",whole_plot="wp_copy",whole_plot_factors="water")
f <- pca_experiment(x,d,level="individual",ncomp=2)
wrong <- try(pca_boot_plan(f,"whole_plot",confirm=TRUE),silent=TRUE)
stopifnot(inherits(wrong,"try-error"))
p <- pca_boot_plan(f,"block",confirm=TRUE)
s <- pca_boot_sample(p,seed=2305)
stopifnot(nrow(s$map)==24L,all(table(s$map$sampling_copy)==6L))
print(s$design$audit)

# r07-repeatability, eval=FALSE
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
p <- pca_boot_plan(f,"iid",confirm=TRUE)
a <- pca_boot_design(p,19,seed=2310,control=pca_boot_control(workers=1))
b <- pca_boot_design(p,19,seed=2310,control=pca_boot_control(workers=1,batch_size=5))
stopifnot(identical(a$ledger,b$ledger),identical(a$maps,b$maps))
# Optional separately on a validated installed package:
# c <- pca_boot_design(p,19,seed=2310,control=pca_boot_control(workers=2))
# Compare maps and ledger before comparing eigenvalues with all.equal().
