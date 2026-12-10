# pcaLab 0.8.0.9018 | v34 | Contribution, communality and ranking figures
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r variable-figures-07d, eval=FALSE} ----
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
style <- pca_plot_style("double_column")
pca_plot_variable(f, "dot", style=style)
pca_plot_variable(f, "pareto", components=1, style=style)
pca_plot_variable(f, "heatmap", metric="cos2", style=style)
pca_plot_variable(f, scope="subspace", components=2:3, style=style)
pca_plot_variable(f, "redundancy", threshold=.9, style=style)

plan <- pca_boot_plan(f, "iid", TRUE)
a <- pca_boot_align(pca_boot_design(plan, 1000, seed=123))
m <- pca_boot_variable_metrics(a)
pca_plot_variable(m, "dot", style=style)
pca_plot_variable(m, "eligibility", style=style)
pca_plot_variable(m, scope="subspace", components=3, style=style)

# ---- block 4, source line 68, {r, eval=FALSE} ----
library(pcaLab)
v <- c(N=36,P=27,K=20,Ca=11,Mg=6)
stopifnot(sum(v)==100)
cumsum(sort(v,decreasing=TRUE))

# ---- block 5, source line 94, r ----
pca_variable_plot_data(object, type = c("dot", "heatmap", "pareto", "rank",
  "redundancy", "consensus", "eligibility"), metric = NULL,
  scope = c("axis", "subspace"), components = NULL,
  criterion = "contribution", threshold = .90, max_cells = 250000L)

# ---- block 6, source line 123, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
pca_variable_plot_data(f, "pareto", components=1)
pca_variable_plot_data(f, "heatmap", metric="cos2")
pca_variable_plot_data(f, "redundancy", threshold=.8)

# ---- block 7, source line 136, r ----
pca_plot_variable(object, type = c("dot", "heatmap", "pareto", "rank",
  "redundancy", "consensus", "eligibility"), ..., style = pca_plot_style())

# ---- block 8, source line 155, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly=TRUE)) {
  f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
  pca_plot_variable(f,"dot")
  pca_plot_variable(f,"pareto",components=1)
  pca_plot_variable(f,"heatmap",metric="correlation_loading")
}

# ---- block 9, source line 170, r ----
pca_plot_variable_compare(objects, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)

# ---- block 10, source line 191, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly=TRUE)) {
  a <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  b <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
  pca_plot_variable_compare(list(scaled=a,raw=b))
  pca_plot_variable_compare(list(scaled=a,raw=b),type="heatmap",metric="cos2")
  pca_plot_variable_compare(list(scaled=a,raw=b),scope="subspace",components=2)
}

# ---- block 11, source line 206, {r r09-data-helpers, eval=FALSE} ----
library(pcaLab)
r09_read <- function(id) {
  path <- system.file("validation","editorial09BR01","datasets",paste0(id,".csv"),package="pcaLab")
  if(!nzchar(path)) stop("Install the updated pcaLab source with registered datasets.")
  utils::read.csv(path,stringsAsFactors=FALSE,check.names=FALSE,colClasses=c(observation_id="character"))
}
r09_matrix <- function(d,cols) {
  stopifnot(all(cols %in% names(d)),!anyDuplicated(d$observation_id))
  x <- as.matrix(d[,cols,drop=FALSE]); rownames(x) <- d$observation_id
  stopifnot(is.numeric(x),all(is.finite(x))); x
}

# ---- block 12, source line 238, {r r09-34-nutrients, eval=FALSE} ----
d <- r09_read("G07")
vs <- c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")
f <- pca_fit(r09_matrix(d,vs),scale=TRUE,ncomp=3)
m <- pca_variable_metrics(f,components=1:2)
print(m$axis); print(m$variable)
print(aggregate(contribution_pct~component_index,m$axis,sum))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_variable(f,"dot",metric="eigenvector",components=1))
 print(pca_plot_variable(f,"dot",metric="correlation_loading",components=1))
 print(pca_plot_variable(f,"pareto",components=1))
 print(pca_plot_variable(f,"heatmap",metric="communality",scope="subspace",components=1:2))
}

# ---- block 13, source line 275, {r r09-34-rank, eval=FALSE} ----
for(crit in c("contribution","communality","mean_contribution","persistence","consensus")) {
 r <- pca_variable_rank(f,components=1:2,criterion=crit)
 print(r$ranking)
}
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_variable(f,"rank",criterion="communality",components=1:2))
 print(pca_plot_variable(f,"dot",scope="subspace",components=2,metric="subspace_contribution_pct"))
}

# ---- block 14, source line 294, {r r09-34-bootstrap, eval=FALSE} ----
# G07 rows are independent only for this synthetic exercise.
plan <- pca_boot_plan(f,scheme="iid",confirm=TRUE)
b <- pca_boot_design(plan,nboot=240,seed=35009)
al <- pca_boot_align(b,gap_tol=.05,min_similarity=.70)
print(al$axis_summary); print(al$subspace_summary)
u <- pca_boot_variable_metrics(al,components=1:2,conf=.95,
                              min_valid=100,min_fraction=.8)
print(u$axis); print(u$subspace)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_variable(u,"dot",components=1:2,metric="contribution_pct"))
 print(pca_plot_variable(u,"eligibility",components=1:2,metric="contribution_pct"))
 print(pca_plot_variable(u,"dot",scope="subspace",components=2,metric="communality"))
}

# ---- block 15, source line 324, {r r09-34-tied, eval=FALSE} ----
set.seed(34009)
Q <- qr.Q(qr(cbind(rep(1,40),matrix(rnorm(120),40,3))))[,2:4]
Z <- Q %*% diag(c(2,2,.5))
colnames(Z) <- paste0("Trait",1:3)
rownames(Z) <- paste0("U",seq_len(nrow(Z)))
# Use covariance PCA to preserve the engineered tied eigenvalues.
ft <- pca_fit(Z,scale=FALSE,ncomp=3)
print(ft$eigenvalues)
# This example is for inspecting spectral diagnostics, not Ovalles-Collins.

# ---- block 16, source line 342, {r r09-34-soil, eval=FALSE} ----
s <- r09_read("G08")
vs2 <- c("clay_pct","organic_C_g_kg","pH","CEC_cmolc_kg","bulk_density_g_cm3")
f8 <- pca_fit(r09_matrix(s,vs2),scale=TRUE,ncomp=3)
for(t in c(.80,.90,.95)) {
 rr <- pca_variable_redundancy(f8,components=1:2,threshold=t)
 print(rr$membership)
}
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_variable(f8,"redundancy",components=1:2,threshold=.90))
 print(pca_plot_variable(f8,"rank",criterion="contribution",components=1:2))
}

# ---- block 17, source line 396, {r r09-34-direct, eval=FALSE} ----
# Run the G07 setup in Case A first.
X <- r09_matrix(d,vs)
Z <- scale(X)
p <- prcomp(X,center=TRUE,scale.=TRUE)
L <- p$rotation
lambda <- p$sdev^2
rho <- cor(Z,p$x)
stopifnot(isTRUE(all.equal(unname(crossprod(L)),diag(ncol(L)),tolerance=1e-10)),
 isTRUE(all.equal(unname(rho),unname(sweep(L,2,sqrt(lambda),"*")),tolerance=1e-10)))
C <- 100*L^2
stopifnot(all(abs(colSums(C)-100)<1e-8))
print(rowSums(rho[,1:2,drop=FALSE]^2))
q <- pca_variable_plot_data(f,"dot",metric="contribution_pct",components=1:2)
print(q$data)

# ---- block 18, source line 421, {r r09-34-units, eval=FALSE} ----
X2 <- X; X2[,"N_g_kg"] <- 1000*X2[,"N_g_kg"]
a <- prcomp(X,center=TRUE,scale.=TRUE)
b <- prcomp(X2,center=TRUE,scale.=TRUE)
stopifnot(isTRUE(all.equal(unname(a$sdev),unname(b$sdev),tolerance=1e-8)))
print(prcomp(X,center=TRUE,scale.=FALSE)$sdev^2)
print(prcomp(X2,center=TRUE,scale.=FALSE)$sdev^2)
fc <- pca_fit(X,scale=FALSE,ncomp=2)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_variable(fc,"dot",metric="covariance_loading",components=1:2))
 print(pca_plot_variable(fc,"dot",metric="correlation_loading",components=1:2))
}

# ---- block 19, source line 441, {r r09-34-rotation, eval=FALSE} ----
V <- diag(3)[,1:2,drop=FALSE]
angle <- pi/4
A <- matrix(c(cos(angle),sin(angle),-sin(angle),cos(angle)),2,2)
W <- V %*% A
print(100*V^2); print(100*W^2)
stopifnot(isTRUE(all.equal(V%*%t(V),W%*%t(W),tolerance=1e-12)),
          isTRUE(all.equal(rowSums(V^2),rowSums(W^2),tolerance=1e-12)))

# ---- block 20, source line 457, {r r09-34-consensus, eval=FALSE} ----
d2 <- r09_read("G02")
o <- pca_data(r09_matrix(d2,paste0("V",1:4)),observation_id=d2$observation_id,
              metadata=d2[,c("observation_id","trt","block")])
g <- pca_design(o,"trt",block="block",design="RCBD")
i <- pca_experiment(o,g,ncomp=2)
m <- pca_experiment(o,g,level="means",ncomp=2)
co <- pca_variable_consensus(list(individual=i,means=m),components=1:2)
print(co$ranking); print(co$detail)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 pca_plot_variable_compare(list(individual=i,means=m),type="dot",components=1:2,draw=TRUE)
 print(pca_plot_variable(list(individual=i,means=m),"consensus",components=1:2))
}

# ---- block 21, source line 478, {r r09-34-export, eval=FALSE} ----
if(requireNamespace("ggplot2",quietly=TRUE)) {
 style <- pca_plot_style("double_column",legend_position="bottom")
 figs <- list(signed=pca_plot_variable(f,"dot",metric="correlation_loading",style=style),
              contribution=pca_plot_variable(f,"dot",metric="contribution_pct",style=style),
              uncertainty=pca_plot_variable(u,"dot",metric="contribution_pct",style=style),
              eligibility=pca_plot_variable(u,"eligibility",metric="contribution_pct",style=style))
 print(pca_export_figure(figs,tempfile("R09_variables_",fileext=".pdf"),style=style))
 write.csv(u$axis,file.path(tempdir(),"R09_bootstrap_metrics.csv"),row.names=FALSE)
}

# ---- block 22, source line 514, {r r09-34-highdim, eval=FALSE} ----
h <- r09_read("G12")
cols <- grep("^V[0-9]+$",names(h),value=TRUE)
fh <- pca_fit(r09_matrix(h,cols),scale=TRUE,ncomp=3)
layer <- pca_variable_plot_data(fh,"dot",components=1:3,metric="contribution_pct")
by_axis <- split(layer$data,layer$data$index)
for(z in by_axis) {
 z <- z[order(-z$value,z$variable),,drop=FALSE]
 print(head(z,10))
 print(c(displayed=sum(head(z$value,10)),omitted=sum(tail(z$value,-10))))
}
if(requireNamespace("ggplot2",quietly=TRUE))
 print(pca_plot_variable(fh,"heatmap",components=1:3,metric="correlation_loading"))
