# R05 reconstructed recipes. Run after installing pcaLab. Optional models may be skipped or report errors explicitly.
# r05-data-registry, eval=FALSE
get_case <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r05-v16-factorial, eval=FALSE
library(pcaLab)
z <- get_case("G04")
cols <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
m <- z[c("observation_id","N_level","water","rep")]
m$N_level <- factor(m$N_level); m$water <- factor(m$water)
d <- pca_data(z[cols],observation_id=z$observation_id,metadata=m)
g <- pca_design(d,treatment=c("N_level","water"),design="factorial")
f <- pca_asca(d,~N_level*water,g,scale=TRUE,nperm=0)
print(f$engine)
a <- pca_asca_scores(f,"N_level",exploratory=TRUE)
print(head(a$effect)); print(head(a$augmented))

# r05-v16-split, eval=FALSE
library(pcaLab)
z <- get_case("G05")
cols <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
m <- z[c("observation_id","block","water","cultivar","whole_plot","plot")]
for (nm in c("block","water","cultivar")) m[[nm]] <- factor(m[[nm]])
d <- pca_data(z[cols],observation_id=z$observation_id,metadata=m)
g <- pca_design(d,c("water","cultivar"),block="block",design="split_plot",
                unit="plot",whole_plot="whole_plot",whole_plot_factors="water")
if (requireNamespace("lme4",quietly=TRUE)) {
  ans <- try(pca_asca(d,~block+water*cultivar,g,scale=TRUE,
                     random="whole_plot",engine="rm_asca_plus",nperm=0),silent=TRUE)
  print(if (inherits(ans,"try-error")) ans else ans$engine)
}

# r05-v16-within, eval=FALSE
library(pcaLab)
z <- get_case("G06")
cols <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
d <- pca_data(z[cols],observation_id=z$observation_id,
              metadata=z[c("observation_id","trt","plot","day")])
g <- pca_design(d,"trt",design="repeated",unit="plot",time="day")
a <- pca_within_between(d,g,scale=TRUE,ncomp=2)
print(a$ss); print(a$percent)
stopifnot(abs(a$closure)<1e-8,
          max(abs(crossprod(a$between,a$within)))<1e-8)

# r05-v16-order, eval=FALSE
d <- data.frame(A=factor(rep(c(0,0,1),each=3)),
                B=factor(rep(c(0,1,1),each=3)),
                y=c(1,2,3,4,5,6,8,9,10))
a <- lm(y~A+B,d); b <- lm(y~B+A,d)
print(anova(a)); print(anova(b))
stopifnot(max(abs(residuals(a)-residuals(b)))<1e-10)
