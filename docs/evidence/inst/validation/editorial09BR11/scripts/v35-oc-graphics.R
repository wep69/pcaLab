# pcaLab 0.8.0.9018 | v35 | Ovalles-Collins graphics and selection trajectories
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r oc-graphics-07e, eval=FALSE} ----
f <- pca_fit(iris[, 1:4], scale=TRUE, ncomp=2)
style <- pca_plot_style("double_column")
pca_plot_oc(f, "threshold", metric="contribution_pct", cutoff=.60, style=style)
pca_plot_oc(f, "persistence", scope="variable")
pca_plot_oc(f, "count")
plan <- pca_boot_plan(f, "iid", confirm=TRUE)
b <- pca_boot_design(plan, nboot=1000, seed=123)
o <- pca_boot_oc(pca_boot_align(b), step=.01)
pca_plot_oc(o, "frequency")
pca_plot_oc(o, "trajectory", scope="variable", rule="any")
pca_plot_oc(o, "eligibility", cutoff=.60)
pca_plot_oc_compare(list(Observed=f, Bootstrap=o), type="margin", cutoff=.60)

# ---- block 4, source line 66, {r, eval=FALSE} ----
library(pcaLab)
lambda <- c(2.4,.9,.5)
100*.5^2/lambda

# ---- block 5, source line 106, r ----
pca_oc_plot_data(object, type = c("threshold", "margin", "selection",
  "persistence", "trajectory", "frequency", "eligibility", "count"),
  components = NULL, cutoff = 0.50,
  metric = c("abs_eigenvector", "contribution_pct", "abs_correlation"),
  scope = c("axis", "variable"), rule = c("any", "all"),
  step = 0.01, max_cells = 250000L)

# ---- block 6, source line 139, {r, eval=FALSE} ----
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_oc_plot_data(f,"threshold",metric="contribution_pct")
pca_oc_plot_data(f,"persistence",scope="variable")
pca_oc_plot_data(f,"trajectory",step=.05)

# ---- block 7, source line 152, r ----
pca_plot_oc(object, type = c("threshold", "margin", "selection",
  "persistence", "trajectory", "frequency", "eligibility", "count"),
  ..., style = pca_plot_style())

# ---- block 8, source line 172, {r, eval=FALSE} ----
library(pcaLab)
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  pca_plot_oc(f,"threshold",cutoff=.6)
  pca_plot_oc(f,"trajectory")
  pca_plot_oc(f,"persistence")
}

# ---- block 9, source line 187, r ----
pca_plot_oc_compare(objects, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)

# ---- block 10, source line 208, {r, eval=FALSE} ----
library(pcaLab)
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  g <- pca_fit(iris[1:100,1:4],scale=TRUE,ncomp=2)
  pca_plot_oc_compare(list(full=f,subset=g))
  pca_plot_oc_compare(list(full=f,subset=g),type="margin")
  pca_plot_oc_compare(list(full=f,subset=g),type="persistence")
}

# ---- block 11, source line 223, {r r09-data-helpers, eval=FALSE} ----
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

# ---- block 12, source line 255, {r r09-35-fit, eval=FALSE} ----
d <- r09_read("G07")
vs <- c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")
f <- pca_fit(r09_matrix(d,vs),scale=TRUE,ncomp=3)
for(cut in c(.50,.60,.70)) {
 a <- pca_ovalles_collins(f,components=1:2,cutoff=cut)$axis
 stopifnot(all(a$selected==(abs(a$eigenvector)>a$eigenvector_threshold)))
 stopifnot(all(a$selected==(a$correlation_margin>0) | a$near_boundary))
 print(a[,c("variable","component","eigenvalue","eigenvector_threshold","correlation_margin","selected")])
 if(requireNamespace("ggplot2",quietly=TRUE)) {
   print(pca_plot_oc(f,"threshold",components=1:2,cutoff=cut,metric="abs_eigenvector"))
   print(pca_plot_oc(f,"threshold",components=1:2,cutoff=cut,metric="contribution_pct"))
   print(pca_plot_oc(f,"threshold",components=1:2,cutoff=cut,metric="abs_correlation"))
 }
}

# ---- block 13, source line 284, {r r09-35-margin, eval=FALSE} ----
q <- pca_oc_plot_data(f,"margin",components=1:2,cutoff=.60)
print(q$data); print(q$notes)
if(requireNamespace("ggplot2",quietly=TRUE))
 print(pca_plot_oc(f,"margin",components=1:2,cutoff=.60))

# ---- block 14, source line 301, {r r09-35-sensitivity, eval=FALSE} ----
s <- pca_oc_sensitivity(f,components=1:2,step=.01)
print(s$axis); print(s$variable); print(s$overall)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_oc(f,"trajectory",components=1:2,step=.01))
 print(pca_plot_oc(f,"count",components=1:2,step=.01))
 print(pca_plot_oc(f,"persistence",components=1:2,scope="variable",rule="any"))
 print(pca_plot_oc(f,"persistence",components=1:2,scope="variable",rule="all"))
}

# ---- block 15, source line 332, {r r09-35-bootstrap, eval=FALSE} ----
plan <- pca_boot_plan(f,scheme="iid",confirm=TRUE)
b <- pca_boot_design(plan,nboot=240,seed=35009)
al <- pca_boot_align(b,gap_tol=.05,min_similarity=.70)
oc <- pca_boot_oc(al,components=1:2,step=.01,conf=.95,
                  min_valid=100,min_fraction=.80)
print(al$axis_summary); print(oc$axis); print(oc$variable)
positive <- oc$axis$n_eligible>0
stopifnot(all(oc$axis$n_selected<=oc$axis$n_eligible),
 all(oc$axis$n_eligible<=oc$axis$n_attempted),
 all(abs(oc$axis$selection_frequency[positive]-
  oc$axis$n_selected[positive]/oc$axis$n_eligible[positive])<1e-10))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_oc(oc,"threshold",components=1:2,cutoff=.60,metric="abs_eigenvector"))
 print(pca_plot_oc(oc,"trajectory",components=1:2))
 print(pca_plot_oc(oc,"frequency",components=1:2,cutoff=.60))
 print(pca_plot_oc(oc,"eligibility",components=1:2,cutoff=.60))
 print(pca_plot_oc(oc,"margin",components=1:2,cutoff=.60))
}

# ---- block 16, source line 367, {r r09-35-block, eval=FALSE} ----
d2 <- r09_read("G02")
o <- pca_data(r09_matrix(d2,paste0("V",1:4)),observation_id=d2$observation_id,
              metadata=d2[,c("observation_id","trt","block")])
g <- pca_design(o,"trt",block="block",design="RCBD")
m <- pca_experiment(o,g,level="means",ncomp=2)
# Demonstration assumes the blocks are exchangeable sampled units.
bm <- pca_boot_design(pca_boot_plan(m,scheme="block",confirm=TRUE),nboot=240,seed=35010)
am <- pca_boot_align(bm)
om <- pca_boot_oc(am,components=1:2,min_valid=100,min_fraction=.8)
print(om$axis[,c("variable","component_index","cutoff","n_eligible","n_attempted","sufficient")])
if(requireNamespace("ggplot2",quietly=TRUE)) {
 print(pca_plot_oc(om,"frequency",cutoff=.60))
 print(pca_plot_oc(om,"eligibility",cutoff=.60))
}

# ---- block 17, source line 424, {r r09-35-unit-audit, eval=FALSE} ----
# G07 fit from Case A.
for(cut in c(.50,.57,.60,.70)) {
  a <- pca_ovalles_collins(f,1:2,cutoff=cut)$axis
  v <- abs(a$eigenvector)
  d1 <- v>a$eigenvector_threshold
  d2 <- a$contribution_pct>a$contribution_threshold_pct
  d3 <- abs(a$correlation_loading)>cut
  stopifnot(identical(d1,a$selected))
  stopifnot(all((d1==d2 & d1==d3) | a$near_boundary))
  for(metric in c("abs_eigenvector","contribution_pct","abs_correlation")) {
    layer <- pca_oc_plot_data(f,"threshold",components=1:2,cutoff=cut,metric=metric)
    print(layer$thresholds)
  }
}

# ---- block 18, source line 449, {r r09-35-article, eval=FALSE} ----
printed_eigenvalue <- 1.0856
printed_threshold <- .4605
recalculated <- .5/sqrt(printed_eigenvalue)
print(data.frame(printed_eigenvalue,printed_threshold,recalculated,
                 difference=recalculated-printed_threshold))

# ---- block 19, source line 463, {r r09-35-grid-audit, eval=FALSE} ----
a <- oc$axis
key <- interaction(a$variable,a$component_index,drop=TRUE)
for(z in split(a,key)) {
 z <- z[order(z$cutoff),,drop=FALSE]
 stopifnot(length(unique(z$n_attempted))==1L,
           length(unique(z$n_eligible))==1L,
           all(diff(z$n_selected)<=0))
}
print(head(a[,c("variable","component_index","cutoff","n_selected","n_eligible","n_attempted")]))

# ---- block 20, source line 483, {r r09-35-failure-paths, eval=FALSE} ----
# Expected errors are captured for local inspection.
try(pca_oc_plot_data(f,"threshold",cutoff=.45))
try(pca_oc_plot_data(f,"frequency"))
try(pca_oc_plot_data(oc,"threshold",cutoff=.605))
try(pca_oc_plot_data(oc,"persistence"))
# Recompute from the already aligned draws, not a new bootstrap.
custom <- pca_boot_oc(al,components=1:2,cutoffs=c(.55,.605,.65),
                      min_valid=100,min_fraction=.80)
print(pca_oc_plot_data(custom,"frequency",cutoff=.605)$data)

# ---- block 21, source line 501, {r r09-35-levels, eval=FALSE} ----
# Reuse the G02 original contracts from the block bootstrap exercise.
i <- pca_experiment(o,g,level="individual",ncomp=2)
mm <- pca_experiment(o,g,level="means",ncomp=2)
for(obj in list(i,mm)) {
  print(pca_ovalles_collins(obj,components=1:2,cutoff=.60)$component)
}
if(requireNamespace("ggplot2",quietly=TRUE)) {
 pca_plot_oc_compare(list(individual=i,means=mm),type="threshold",cutoff=.60,draw=TRUE)
 pca_plot_oc_compare(list(individual=i,means=mm),type="trajectory",draw=TRUE)
}

# ---- block 22, source line 520, {r r09-35-export, eval=FALSE} ----
if(requireNamespace("ggplot2",quietly=TRUE)) {
 style <- pca_plot_style("double_column",legend_position="bottom")
 panels <- list(original=pca_plot_oc(f,"threshold",components=1:2,cutoff=.60,style=style),
   sensitivity=pca_plot_oc(f,"trajectory",components=1:2,style=style),
   margins=pca_plot_oc(oc,"margin",cutoff=.60,style=style),
   frequency=pca_plot_oc(oc,"frequency",cutoff=.60,style=style),
   eligibility=pca_plot_oc(oc,"eligibility",cutoff=.60,style=style))
 print(pca_export_figure(panels,tempfile("R09_oc_panels_",fileext=".pdf"),style=style,ncol=2))
 write.csv(oc$axis,file.path(tempdir(),"R09_OC_axis.csv"),row.names=FALSE)
 write.csv(oc$variable,file.path(tempdir(),"R09_OC_joint.csv"),row.names=FALSE)
}

# ---- block 23, source line 546, {r r09-35-two-draws, eval=FALSE} ----
x <- data.frame(draw=1:2,eigenvalue=c(4,1.44),abs_v=c(.33,.48))
x$threshold <- .60/sqrt(x$eigenvalue)
x$margin <- sqrt(x$eigenvalue)*x$abs_v-.60
x$selected <- x$abs_v>x$threshold
x$wrong_fixed_threshold <- x$abs_v>.40
print(x)
stopifnot(identical(x$selected,c(TRUE,FALSE)),
          identical(x$wrong_fixed_threshold,c(FALSE,TRUE)))
