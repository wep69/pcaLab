# R04C new recipes only. Requires installed pcaLab.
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

# r04c-pair-distortion, eval=FALSE
g <- get_case("G07")
z <- scale(g$x)
T <- svd(z)$u %*% diag(svd(z)$d)
full <- as.vector(dist(T))^2
shown <- as.vector(dist(T[,1:2,drop=FALSE]))^2
valid <- full > 1e-12
print(quantile(shown[valid]/full[valid],c(0,.25,.5,.75,1)))
stopifnot(abs(sum(shown)/sum(full)-sum(T[,1:2]^2)/sum(T^2))<1e-10)
D <- as.matrix(dist(T)); D2 <- as.matrix(dist(T[,1:2,drop=FALSE]))
F <- D2^2/D^2; diag(F) <- NA_real_; F[D<1e-6] <- NA_real_
pair <- which(F==min(F,na.rm=TRUE),arr.ind=TRUE)[1,]
print(g$data$observation_id[pair])
