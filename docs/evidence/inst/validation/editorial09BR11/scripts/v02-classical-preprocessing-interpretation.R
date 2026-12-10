# pcaLab 0.8.0.9018 | v02 | Classical PCA in Practice: Preprocessing, Scores, Loadings, Biplots, Prediction, and Supplementary Information
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 16, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval=FALSE, collapse=TRUE, comment="#>")

# ---- block 2, source line 24, {r registry} ----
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

# ---- block 3, source line 104, {r scale-audit} ----
g <- get_case("G01"); X <- g$x
pca_doctor(X, scale=TRUE)
pca_preprocess(X, center=TRUE, scale=TRUE, transform="none", na_action="fail")$audit
Xkg <- X; Xkg[,1] <- 1000*Xkg[,1]
f.raw <- pca_fit(X, scale=FALSE, ncomp=4)
f.kg <- pca_fit(Xkg, scale=FALSE, ncomp=4)
f.std <- pca_fit(X, scale=TRUE, ncomp=4)
f.std.kg <- pca_fit(Xkg, scale=TRUE, ncomp=4)
stopifnot(max(abs(f.std$eigenvalues-f.std.kg$eigenvalues))<1e-8)
pca_teach_scaling(X)$data
pca_teach_scores(f.std)$data

# ---- block 4, source line 134, {r nutrient-geometry} ----
g7 <- get_case("G07"); X7 <- g7$x
f7 <- pca_fit(X7, center=TRUE, scale=TRUE, ncomp=5)
pca_table(f7, type="eigenvalues")
pca_teach_loadings(f7)$data
pca_teach_biplot(f7, dims=c(1,2))$data
pca_variable_metrics(f7, components=c(1,2))
pca_ovalles_collins(f7, components=1:2, cutoff=.50)
pca_supplementary(f7, variables=cbind(yield=g7$data$yield_t_ha))

# ---- block 5, source line 149, {r frozen-holdout} ----
train <- 1:54; test <- 55:72
ft <- pca_fit(X7[train,,drop=FALSE], scale=TRUE, ncomp=2)
new <- X7[test,,drop=FALSE]
Tnew <- predict(ft, newdata=new)
Znew <- sweep(sweep(as.matrix(new),2,colMeans(X7[train,]),"-"),
              2,apply(X7[train,],2,sd),"/")
stopifnot(max(abs(Tnew-Znew%*%ft$loadings))<1e-8)
Rnew <- Znew-Tnew%*%t(ft$loadings)
sqrt(colMeans(Rnew^2))

# ---- block 6, source line 177, {r weighted-reference} ----
g2 <- get_case("G02"); X2 <- g2$x
w <- g2$data$weight; w <- w/sum(w)
Z2 <- scale(X2); Z2 <- sweep(Z2,2,colSums(Z2*w),"-")
Sw <- crossprod(Z2*sqrt(w))
fw <- pca_fit(X2, method="weighted", scale=TRUE,
              weights=w, ncomp=4)
stopifnot(max(abs(fw$eigenvalues-eigen(Sw,symmetric=TRUE)$values))<1e-8)
fw$extra$variance_partition_valid

# ---- block 7, source line 206, {r group-overlay} ----
g <- get_case("G01")
f <- pca_fit(g$x,scale=TRUE,ncomp=3)
# Descriptive overlay, not a test of treatments.
summary_groups <- pca_group(f,g$data$trt,dims=c(1,2),region="data_chisq")
summary_groups$centroids
pca_group(f,g$data$trt,dims=c(1,3),region="none")$centroids

# ---- block 8, source line 273, {r correlation-accounting-r03c} ----
z7 <- scale(get_case('G07')$x)
s7 <- svd(z7)
L7 <- sweep(s7$v,2,s7$d/sqrt(nrow(z7)-1),'*')
Rfull7 <- cor(z7)
Rplane7 <- tcrossprod(L7[,1:2,drop=FALSE])
res7 <- Rfull7-Rplane7
h7 <- diag(Rplane7)
bound7 <- sqrt(outer(pmax(0,1-h7),pmax(0,1-h7)))
stopifnot(max(abs(res7)-bound7)<1e-8)
c(full=Rfull7[1,2],plane=Rplane7[1,2],omitted=res7[1,2],
  max_pair=max(abs(res7[upper.tri(res7)])))

# ---- block 9, source line 303, {r biplot-factorization-r03c} ----
for (a in c(0,.5,1)) {
  Dk <- s7$d[1:2]
  A <- sweep(s7$u[,1:2,drop=FALSE],2,Dk^a,'*')
  B <- sweep(s7$v[,1:2,drop=FALSE],2,Dk^(1-a),'*')
  target <- sweep(s7$u[,1:2,drop=FALSE],2,Dk,'*') %*%
    t(s7$v[,1:2,drop=FALSE])
  stopifnot(max(abs(A%*%t(B)-target))<1e-8)
}
