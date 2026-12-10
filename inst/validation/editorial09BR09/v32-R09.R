# New R09 recipes only. Run chapter in order. R execution pending.
# r09-data-helpers, eval=FALSE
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

# r09-32-balanced, eval=FALSE
d <- r09_read("G02")
x <- r09_matrix(d, paste0("V",1:4))
obj <- pca_data(x, observation_id=d$observation_id,
                metadata=d[,c("observation_id","trt","block")])
des <- pca_design(obj,"trt",block="block",design="RCBD")
print(table(d$trt,d$block)); print(pca_design_audit(des))
i <- pca_experiment(obj,des,level="individual",ncomp=2)
m <- pca_experiment(obj,des,level="means",ncomp=2)
a <- pca_experiment_plot_data(i,view="combined",links=TRUE)
b <- pca_experiment_plot_data(m,view="combined",links=TRUE)
print(table(a$points$role)); print(table(b$points$role))
print(a$axis_labels); print(b$axis_labels)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_experiment(i,view="combined",links=TRUE,labels="profiles"))
 print(pca_plot_experiment(m,view="combined",links=TRUE,labels="profiles"))
 pca_plot_experiment_compare(list(individual=i,means=m),view="combined",links=TRUE,draw=TRUE)
}
print(pca_compare_levels(list(individual=i,means=m)))

# r09-32-regions, eval=FALSE
for(reg in c("hull","ellipse")) {
  q <- pca_experiment_plot_data(i,region=reg,mass=.95)
  print(q$region_audit)
  if(requireNamespace("ggplot2",quietly=TRUE))
    print(pca_plot_experiment(i,region=reg,mass=.95))
}

# r09-32-adjusted, eval=FALSE
d3 <- r09_read("G03")
o3 <- pca_data(r09_matrix(d3,paste0("V",1:4)),observation_id=d3$observation_id,
               metadata=d3[,c("observation_id","trt","block")])
g3 <- pca_design(o3,"trt",block="block",design="RCBD")
print(table(d3$trt,d3$block))
if(requireNamespace("emmeans",quietly=TRUE)) {
  adj <- pca_experiment(o3,g3,level="adjusted_means",formula=~trt+block,ncomp=2)
  pdat <- pca_experiment_plot_data(adj,view="combined",links=TRUE)
  print(pdat$notes); print(pdat$points)
  if(requireNamespace("ggplot2",quietly=TRUE))
    print(pca_plot_experiment(adj,view="combined",links=TRUE,labels="profiles"))
}

# r09-32-time, eval=FALSE
d6 <- r09_read("G06")
vs <- c("yield_t_ha","height_cm","leaf_N_g_kg","leaf_P_g_kg")
o6 <- pca_data(r09_matrix(d6,vs),observation_id=d6$observation_id,
               metadata=d6[,c("observation_id","trt","plot","day")])
g6 <- pca_design(o6,"trt",design="repeated",unit="plot",time="day")
f6 <- pca_experiment(o6,g6,ncomp=2)
q6 <- pca_experiment_plot_data(f6,view="observations",trajectory=TRUE)
print(q6$trajectories); print(q6$notes)
stopifnot(nrow(q6$trajectories)==48L)
if(requireNamespace("ggplot2",quietly=TRUE))
 print(pca_plot_experiment(f6,view="observations",trajectory=TRUE))

# r09-32-nonlinear, eval=FALSE
d1 <- r09_read("G01")
o1 <- pca_data(r09_matrix(d1,vs),observation_id=d1$observation_id,
               metadata=d1[,c("observation_id","trt")])
g1 <- pca_design(o1,"trt")
f1 <- pca_experiment(o1,g1,transform="log1p",ncomp=2)
p <- pca_experiment_plot_data(f1,view="combined",profile="projected_mean")
c <- pca_experiment_plot_data(f1,view="combined",profile="score_centroid")
print(p$points); print(c$points)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_experiment(f1,view="combined",profile="projected_mean"))
 print(pca_plot_experiment(f1,view="combined",profile="score_centroid"))
}

# r09-32-key-audit, eval=FALSE
# Repeat Case A first if opening this block in a new R session.
q <- pca_experiment_plot_data(m,view="combined",links=TRUE)
pts <- q$points
obs <- pts[pts$role=="Supplementary observations",,drop=FALSE]
pro <- pts[pts$role=="Active mean profiles",,drop=FALSE]
stopifnot(nrow(obs)==nrow(d), nrow(pro)==length(unique(d$trt)),
          setequal(obs$id,d$observation_id), !anyDuplicated(pts$id))
L <- q$links
from <- match(L$id,pts$id); to <- match(L$target_id,pts$id)
stopifnot(!anyNA(from),!anyNA(to),
          all(pts$cell[from]==pts$id[to]),
          all(pts$category[from]==pts$category[to]),
          isTRUE(all.equal(L$x,pts$x[from])),
          isTRUE(all.equal(L$xend,pts$x[to])))

# r09-32-direct, eval=FALSE
X <- r09_matrix(d,paste0("V",1:4))
ref <- prcomp(X,center=TRUE,scale.=TRUE,rank.=2)
# Compare explained variance under the same full denominator.
print(ref$sdev^2/sum(ref$sdev^2))
print(i$variance_explained)
# Reconstruct the projected arithmetic means from the reference geometry.
M <- rowsum(X,d$trt)/as.numeric(table(d$trt)[rownames(rowsum(X,d$trt))])
Mref <- predict(ref,M)
T <- predict(ref,X)
cent <- rowsum(T,d$trt)/as.numeric(table(d$trt)[rownames(rowsum(T,d$trt))])
stopifnot(isTRUE(all.equal(unname(Mref),unname(cent),tolerance=1e-10)))

# r09-32-export, eval=FALSE
if(requireNamespace("ggplot2",quietly=TRUE)) {
 style <- pca_plot_style("double_column",legend_position="bottom",dpi=600)
 fig <- pca_plot_experiment(m,view="combined",links=TRUE,labels="profiles",style=style)
 target <- tempfile("R09_experimental_scores_",fileext=".pdf")
 print(pca_export_figure(fig,target,style=style))
 print(pca_graphic_audit(target,style=style))
 write.csv(q$points,file.path(tempdir(),"R09_points.csv"),row.names=FALSE)
 write.csv(q$links,file.path(tempdir(),"R09_links.csv"),row.names=FALSE)
}

# r09-32-weights, eval=FALSE
# Case A data and design.
w <- setNames(d$weight,d$observation_id)
wm <- pca_experiment(obj,des,level="weighted_means",weights=w,ncomp=2)
wm2 <- pca_experiment(obj,des,level="weighted_means",weights=10*w,ncomp=2)
print(pca_compare_levels(list(simple=m,weighted=wm)))
print(pca_compare_levels(list(weighted=wm,scaled_weights=wm2)))
if(requireNamespace("ggplot2",quietly=TRUE)) {
  pca_plot_experiment_compare(list(simple=m,weighted=wm),
                              view="combined",links=TRUE,draw=TRUE)
}
