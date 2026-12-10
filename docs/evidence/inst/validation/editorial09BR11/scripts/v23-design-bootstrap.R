# pcaLab 0.8.0.9018 | v23 | Design-aware bootstrap plans and sampling maps
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 50, {r design-bootstrap-06a} ----
f06 <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
plan06 <- pca_boot_plan(f06, "iid", confirm = TRUE)
b06 <- pca_boot_design(plan06, nboot = 5, seed = 11)
b06$ledger

# ---- block 4, source line 74, {r, eval=FALSE} ----
f <- pca_fit(iris[, 1:4], scale=TRUE, ncomp=2)
p <- pca_boot_plan(f, "iid", confirm=TRUE)
ctl <- pca_boot_control(workers=2, batch_size=20,
                        keep_projections=FALSE,
                        max_result_bytes=256*1024^2)
b <- pca_boot_design(p, nboot=200, seed=123, control=ctl)
a <- pca_boot_align(b, control=ctl)
cl <- pca_boot_cluster(b, method="kmeans", k=3, seed=456, control=ctl)
b$execution
a$execution
cl$execution
pca_boot_oc(a, min_valid=100)$axis

# ---- block 5, source line 95, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
plan <- pca_boot_plan(f,"iid",TRUE)
a <- pca_boot_sample(plan,seed=9); b <- pca_boot_sample(plan,seed=9)
stopifnot(identical(a$map,b$map))
head(a$map)

# ---- block 6, source line 123, r ----
pca_boot_plan(fit, scheme, confirm = FALSE)

# ---- block 7, source line 146, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
pca_boot_plan(f, "iid", confirm=TRUE)$audit
d <- pca_data(iris[,1:4], metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_plan(f,"stratified",confirm=TRUE)$audit
m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
pca_boot_plan(f,"block",confirm=TRUE)$audit

# ---- block 8, source line 164, r ----
pca_boot_sample(plan, seed = NULL)

# ---- block 9, source line 179, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4],ncomp=2)
pca_boot_sample(pca_boot_plan(f,"iid",TRUE),seed=1)$map
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),ncomp=2)
pca_boot_sample(pca_boot_plan(f,"stratified",TRUE),seed=2)$data$metadata
m <- expand.grid(day=1:3,plot=1:6); m$trt <- rep(rep(LETTERS[1:2],each=3),each=3)
m$observation_id <- paste0("p",1:18)
d <- pca_data(cbind(y=1:18,z=sin(1:18)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt",unit="plot",time="day",design="repeated"),ncomp=1)
pca_boot_sample(pca_boot_plan(f,"unit",TRUE),seed=3)$design$audit$n_units

# ---- block 10, source line 198, r ----
pca_boot_design(plan, nboot = 999L, seed = NULL, keep_fits = FALSE,
  control = NULL)

# ---- block 11, source line 224, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_boot_design(pca_boot_plan(f,"iid",TRUE),nboot=5,seed=1)$ledger
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_design(pca_boot_plan(f,"stratified",TRUE),nboot=5,seed=2)$n_valid
m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
pca_boot_design(pca_boot_plan(f,"block",TRUE),nboot=5,seed=3)$ledger

# ---- block 12, source line 242, r ----
pca_boot_control(workers = 1L, batch_size = 32L,
  max_result_bytes = Inf, keep_projections = TRUE)

# ---- block 13, source line 261, {r, eval=FALSE} ----
library(pcaLab)
pca_boot_control()
pca_boot_control(workers=2, batch_size=20)
pca_boot_control(keep_projections=FALSE, max_result_bytes=128*1024^2)

# ---- block 14, source line 272, {r r07-data-registry, eval=FALSE} ----
read_r07 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# ---- block 15, source line 332, {r r07-blocks, eval=FALSE} ----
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

# ---- block 16, source line 367, {r r07-units, eval=FALSE} ----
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

# ---- block 17, source line 394, {r r07-splitplot, eval=FALSE} ----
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

# ---- block 18, source line 429, {r r07-repeatability, eval=FALSE} ----
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
p <- pca_boot_plan(f,"iid",confirm=TRUE)
a <- pca_boot_design(p,19,seed=2310,control=pca_boot_control(workers=1))
b <- pca_boot_design(p,19,seed=2310,control=pca_boot_control(workers=1,batch_size=5))
stopifnot(identical(a$ledger,b$ledger),identical(a$maps,b$maps))
# Optional separately on a validated installed package:
# c <- pca_boot_design(p,19,seed=2310,control=pca_boot_control(workers=2))
# Compare maps and ledger before comparing eigenvalues with all.equal().
