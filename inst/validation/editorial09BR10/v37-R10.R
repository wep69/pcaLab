# New R10 recipes only. Run chapter in order. R execution pending.
# r10-37-case-a, eval=FALSE
library(pcaLab)
a <- pca_teach_lab_data(standardize=TRUE)
f <- a$individual
style <- pca_plot_style("single_column",legend_position="bottom")
style$pixels; style$width_mm; style$height_mm
if (requireNamespace("ggplot2",quietly=TRUE)) {
  p <- pca_plot(f,"scores",style=style)
  print(p)
  out <- tempfile("pcalab_R10_single_"); dir.create(out)
  files <- list("scores.pdf"=p,"scores.png"=p)
  result <- pca_export_batch(files,out,style=style)
  print(result$ledger); print(result$manifest)
}

# r10-37-case-b, eval=FALSE
library(pcaLab)
f <- pca_teach_lab_data(standardize=TRUE)$individual
style <- pca_plot_style("double_column",legend_position="bottom")
if (requireNamespace("ggplot2",quietly=TRUE)) {
  d <- pca_3d_data(f,dims=1:3)
  panels <- pca_plot_3d_static(d,style=style)
  out <- tempfile("pcalab_R10_panels_"); dir.create(out)
  export1 <- pca_export_batch(list("orthogonal.pdf"=panels,
                                   "axis13.png"=panels$axis1_axis3),
                             out,style,ncol=2L)
  print(export1$ledger)
  # Intentional collision followed by a new valid destination.
  export2 <- pca_export_batch(list("orthogonal.pdf"=panels,
                                   "axis23.pdf"=panels$axis2_axis3),
                             out,style,ncol=2L)
  print(export2$ledger)
}

# r10-37-case-c, eval=FALSE
library(pcaLab)
f <- pca_teach_lab_data()$individual
if (requireNamespace("plotly",quietly=TRUE) &&
    requireNamespace("htmlwidgets",quietly=TRUE) &&
    requireNamespace("rmarkdown",quietly=TRUE) &&
    rmarkdown::pandoc_available()) {
  w <- pca_plot_3d(f,aspect="data")
  path <- tempfile(fileext=".html")
  a <- pca_export_figure(w,path)
  print(a)
  # Manually open path with network disabled and check all trace controls.
}

# r10-37-pixel-guard, eval=FALSE
if (requireNamespace("ggplot2",quietly=TRUE)) {
  style <- pca_plot_style("double_column",dpi=1200)
  stopifnot(prod(as.numeric(style$pixels))>1e7)
  p <- pca_plot(f,"scores",style=style)
  destination <- tempfile(fileext=".png")
  attempted <- try(pca_export_figure(p,destination,style,max_pixels=1e7),silent=TRUE)
  stopifnot(inherits(attempted,"try-error"),!file.exists(destination))
}

# r10-37-category-map, eval=FALSE
library(pcaLab)
lev <- paste0("T",1:5)
map <- pca_plot_palette(lev,palette="accessible")
print(map)
stopifnot(all(lev %in% names(map)),!anyDuplicated(names(map)))
subset_levels <- c("T1","T4","T5")
print(map[subset_levels])

# r10-37-budget, eval=FALSE
styles <- list(single=pca_plot_style("single_column"),
               double=pca_plot_style("double_column"),
               slides=pca_plot_style("presentation"))
budget <- do.call(rbind,lapply(names(styles),function(nm) {
  z <- styles[[nm]]; pixels <- prod(as.numeric(z$pixels))
  data.frame(preset=nm,width=z$pixels[1],height=z$pixels[2],
             pixels=pixels,RGBA_MiB=4*pixels/2^20)
}))
print(budget)
