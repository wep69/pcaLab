# pcaLab 0.8.0.9018 | v09 | Choosing the Right PCA: Method Comparison, Failure Modes, State of the Art, and Validation
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 17, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 23, {r legacy-1, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 66, {r r04-registry, eval=FALSE} ----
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

# ---- block 4, source line 86, {r legacy-2, eval=FALSE} ----
X <- get_case("G07")$x
cmp_auto <- pca_compare(
  X,
  methods = c("classical", "rpca"),
  ncomp = 2,
  center = TRUE,
  scale = TRUE
)

cmp_auto$metrics
cmp_auto$subspace_angles

# ---- block 5, source line 102, {r legacy-3, eval=FALSE} ----
fit_classic2 <- pca_fit(
  X,
  method = "classical",
  center = TRUE,
  scale = TRUE,
  ncomp = 2
)

fit_ppca2 <- pca_fit(
  X,
  method = "ppca",
  center = TRUE,
  scale = TRUE,
  ncomp = 2
)

cmp_fitted <- pca_compare(
  list(
    classical = fit_classic2,
    ppca = fit_ppca2
  ),
  ncomp = 2
)

cmp_fitted$metrics

# ---- block 6, source line 600, {r legacy-4, eval=FALSE} ----
ex <- pca_example_agronomy()
d <- pca_doctor(ex$data)
d$warnings
d$suggestions

# ---- block 7, source line 648, {r legacy-5, eval=FALSE} ----
root <- system.file("validation", "benchmark09A", package="pcaLab")
read.csv(file.path(root, "reference", "pilot_summary.csv"))
# In a terminal, run benchmark_09A.R with reference path and output directory.

# ---- block 8, source line 682, {r r04-adjusted-decision, eval=FALSE} ----
g <- get_case("G03"); d <- g$data
model_data <- transform(d,trt=factor(trt),block=factor(block))
X <- model.matrix(~trt+block,model_data)
stopifnot(qr(X)$rank==ncol(X))
new <- expand.grid(trt=levels(model_data$trt),block=levels(model_data$block))
new$trt <- factor(new$trt,levels=levels(model_data$trt))
new$block <- factor(new$block,levels=levels(model_data$block))
Q <- model.matrix(~trt+block,new)
P <- Q %*% qr.coef(qr(X),g$x)
adj <- rowsum(P,new$trt)/as.vector(table(new$trt))
obs <- rowsum(g$x,model_data$trt)/as.vector(table(model_data$trt))
max(abs(adj-obs))
obj <- pca_data(g$x,observation_id=d$observation_id,metadata=model_data)
design <- pca_design(obj,"trt",block="block",design="RCBD")
f <- pca_experiment(obj,design,level="adjusted_means",formula=~trt+block,ncomp=2)
print(f)

# ---- block 9, source line 711, {r r04-contamination-decision, eval=FALSE} ----
g <- get_case("G10"); x <- g$x
f_all <- pca_fit(x,scale=FALSE,ncomp=2)
f_omit <- pca_fit(x[-1,,drop=FALSE],scale=FALSE,ncomp=2)
s <- svd(crossprod(f_all$loadings,f_omit$loadings),nu=0,nv=0)$d
acos(pmin(1,pmax(0,min(s))))*180/pi
print(pca_diagnose(f_all))
if (requireNamespace("rrcov",quietly=TRUE)) {
  alt <- try(pca_fit(x,method="robust",scale=FALSE,ncomp=2),silent=TRUE)
  print(alt)
}

# ---- block 10, source line 742, {r r04-holdout, eval=FALSE} ----
g <- get_case("G07"); x <- g$x
train <- x[1:48,,drop=FALSE]; test <- x[49:72,,drop=FALSE]
mu <- colMeans(train); sdv <- apply(train,2,sd)
z <- scale(train,center=mu,scale=sdv)
a <- scale(test,center=mu,scale=sdv)
v <- svd(z)$v
err <- sapply(1:ncol(v),function(k) {
  b <- v[,seq_len(k),drop=FALSE]
  mean((a-a%*%b%*%t(b))^2)
})
stopifnot(all(diff(err)<=1e-10)); err

# ---- block 11, source line 800, {r r04c-split-unit, eval=FALSE} ----
g <- get_case("G06")
set.seed(123)
rows <- sample(seq_len(nrow(g$data)),12)
row_overlap <- intersect(g$data$plot[rows],g$data$plot[-rows])
plots <- sample(unique(g$data$plot),3)
idx <- which(g$data$plot %in% plots)
stopifnot(length(intersect(g$data$plot[idx],g$data$plot[-idx]))==0)
print(list(row_overlap=row_overlap,plot_holdout_rows=length(idx),
           training_treatments=table(g$data$trt[-idx]),
           evaluation_treatments=table(g$data$trt[idx])))
