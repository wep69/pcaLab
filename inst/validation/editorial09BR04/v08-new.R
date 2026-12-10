# New R04 recipes only. Requires installed pcaLab.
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

g <- get_case("G02")
f <- pca_fit(g$x,center=TRUE,scale=TRUE,ncomp=3)
style <- pca_plot_style("double_column",legend_position="bottom")
if (requireNamespace("ggplot2",quietly=TRUE)) {
  p1 <- pca_plot(f,type="scores",dims=c(1,2),group=g$data$trt,style=style)
  p2 <- pca_plot(f,type="scores",dims=c(1,3),group=g$data$trt,style=style)
  print(p1); print(p2)
  d3 <- pca_3d_data(f,type="scores",group=g$data$trt,dims=c(1,2,3))
  panels <- pca_plot_3d_static(d3,style=style)
  names(panels)
}
if (requireNamespace("tourr",quietly=TRUE)) {
  set.seed(4108)
  h <- pca_tour(f,type="local",dims=c(1,2),group=g$data$trt,
                max_frames=10,save_history=TRUE)
  str(h,max.level=1)
}

g <- get_case("G07"); z <- scale(g$x)
s <- svd(z); T <- sweep(s$u,2,s$d,"*")
r <- sweep(s$v,2,s$d/sqrt(nrow(z)-1),"*")
stopifnot(max(abs(unname(cor(z,T))-r))<1e-8)
d_all <- as.vector(dist(z)); d_2 <- as.vector(dist(T[,1:2]))
stopifnot(all(d_2<=d_all+1e-10))
mean(d_2/d_all)
f <- pca_fit(g$x,scale=TRUE,ncomp=3)
if (requireNamespace("ggplot2",quietly=TRUE)) pca_plot(f,type="scores")

g <- get_case("G07"); f <- pca_fit(g$x,scale=TRUE,ncomp=3)
dir <- tempfile("pcalab-figures-"); dir.create(dir)
if (requireNamespace("ggplot2",quietly=TRUE)) {
  st <- pca_plot_style("double_column",dpi=600)
  p <- pca_plot(f,"scores",style=st)
  target <- file.path(dir,"scores.png")
  manifest <- pca_export_figure(p,target,style=st)
  print(manifest)
  print(pca_graphic_audit(target,style=st))
}
rpt <- pca_report_data(f,title="Synthetic nutrient PCA",profile="scientific")
pca_report_render(rpt,file.path(dir,"analysis.md"),figures=FALSE)
