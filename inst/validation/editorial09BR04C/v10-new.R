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

# r04c-classroom-metrics, eval=FALSE
g <- get_case("G07")
z <- scale(g$x)
E <- eigen(cov(z),symmetric=TRUE)
V <- E$vectors[,1:2,drop=FALSE]
T <- z%*%V
C <- 100*V^2
R <- cor(z,T)
H <- rowSums(R^2)
stopifnot(max(abs(colSums(C)-100))<1e-10)
stopifnot(max(abs(R-sweep(V,2,sqrt(E$values[1:2]),"*")))<1e-10)
print(data.frame(variable=colnames(z),C1=C[,1],C2=C[,2],
                 r1=R[,1],r2=R[,2],communality=H))
