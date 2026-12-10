# pcaLab 0.8.0.9018 | v37 | Editorial styles, export and graphical audit
# Extracted in source order, NOT a validated run-all script.
# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.
# knitr setup chunks are retained as comments; all other code is verbatim.

# ---- block 1, source line 10, {r setup, include=FALSE} ----
# knitr::opts_chunk$set(eval = FALSE, collapse = TRUE, comment = "#>", fig.width = 7, fig.height = 5)

# ---- block 2, source line 16, {r, eval=FALSE} ----
library(pcaLab)

# ---- block 3, source line 45, {r editorial-presets, eval=FALSE} ----
style <- pca_plot_style("single_column", legend_position = "bottom")
fit <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 3)
p <- pca_plot(fit, "scores", group = iris$Species, style = style)
pca_export_plot(p, "scores.png", width = style$width_in,
                height = style$height_in, dpi = style$dpi)
# Same style and group universe for the existing interactive view:
pca_plot(fit, "scores3d", dims = 1:3, group = iris$Species, style = style)

# ---- block 4, source line 63, {r export-07g, eval=FALSE} ----
style <- pca_plot_style("double_column")
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
p <- pca_plot(f, "scores", style=style)
dir.create("figures", showWarnings=FALSE)
manifest <- pca_export_batch(list("scores.pdf"=p, "scores.png"=p),
                             "figures", style=style)
manifest$ledger
manifest$manifest
pca_graphic_audit("figures/scores.png", style)

# ---- block 5, source line 81, {r, eval=FALSE} ----
library(pcaLab)
round(c(width=180,height=120)/25.4*600)

# ---- block 6, source line 105, r ----
pca_plot_style(preset = c("double_column", "single_column", "presentation"),
  base_size = NULL, base_family = "", palette = c("accessible", "grayscale"),
  legend_position = c("right", "bottom", "none"), width_mm = NULL,
  height_mm = NULL, dpi = NULL)

# ---- block 7, source line 132, {r, eval=FALSE} ----
library(pcaLab)
pca_plot_style("single_column")
pca_plot_style("double_column", palette = "grayscale", dpi = 300)
pca_plot_style("presentation", legend_position = "bottom")

# ---- block 8, source line 144, r ----
pca_plot_palette(levels, palette = c("accessible", "grayscale"))

# ---- block 9, source line 158, {r, eval=FALSE} ----
library(pcaLab)
pca_plot_palette(c("Control", "Treatment"))
pca_plot_palette(letters[1:4], "grayscale")
pca_plot_palette(c("A", "B", "C"))[c("C", "A")]

# ---- block 10, source line 170, r ----
pca_style_plot(plot, style = pca_plot_style(), categories = NULL,
  aesthetics = c("colour", "fill"))

# ---- block 11, source line 189, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width)) + ggplot2::geom_point()
  pca_style_plot(p, pca_plot_style("single_column"))
  g <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width, colour = Species)) + ggplot2::geom_point()
  pca_style_plot(g, pca_plot_style(palette = "grayscale"), levels(iris$Species), "colour")
}
if (requireNamespace("plotly", quietly = TRUE)) {
  p <- plotly::plot_ly(iris, x = ~Sepal.Length, y = ~Sepal.Width, type = "scatter", mode = "markers")
  pca_style_plot(p, pca_plot_style("presentation"))
}

# ---- block 12, source line 208, r ----
pca_theme_publication(base_size = 11, base_family = "")

# ---- block 13, source line 219, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width)) +
    ggplot2::geom_point() +
    pca_theme_publication(12)
}

# ---- block 14, source line 233, r ----
pca_export_plot(plot, filename, width = 7, height = 5, dpi = 600)

# ---- block 15, source line 253, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
  f <- tempfile(fileext = ".png")
  pca_export_plot(pca_plot(fit, type = "scree"), f,
                  width = 5, height = 4, dpi = 150)
  file.exists(f)
}

# ---- block 16, source line 269, r ----
pca_export_figure(plot, filename, style = pca_plot_style(),
  ncol = 2L, max_pixels = 5e7)

# ---- block 17, source line 290, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
pca_export_figure(p, tempfile(fileext=".pdf"))
pca_export_figure(list(p,p), tempfile(fileext=".pdf"), ncol=2)
if (capabilities("png")) pca_export_figure(p, tempfile(fileext=".png"), pca_plot_style(dpi=100))
}

# ---- block 18, source line 305, r ----
pca_export_batch(plots, directory, style = pca_plot_style(),
  ncol = 2L, max_pixels = 5e7)

# ---- block 19, source line 324, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
d <- tempfile(); dir.create(d)
pca_export_batch(list("scree.pdf"=p), d)
pca_export_batch(list("panel.pdf"=list(p,p)), d)
pca_export_batch(list("second.pdf"=p,"third.pdf"=p), d)
}

# ---- block 20, source line 340, r ----
pca_graphic_audit(filename, style = NULL)

# ---- block 21, source line 354, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly=TRUE)) {
p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
f <- tempfile(fileext=".pdf"); pca_export_figure(p,f)
pca_graphic_audit(f)
if (capabilities("png")) {
s <- pca_plot_style(dpi=100); g <- tempfile(fileext=".png")
pca_export_figure(p,g,s); pca_graphic_audit(g,s)
}
h <- tempfile(fileext=".html"); writeLines("<html><body>Example</body></html>",h)
pca_graphic_audit(h)
}

# ---- block 22, source line 374, r ----
pca_plot(
  fit,
  type = c("scree", "cumulative", "scores", "loadings", "correlation_circle",
    "contributions", "cos2", "biplot", "diagnostics", "bootstrap_loadings", "eigen_ci",
    "inference_axes", "dimension_selection", "trajectory", "eigenfunctions",
    "reconstruction", "scores3d"),
  dims = c(1, 2),
  component = 1L,
  group = NULL,
  labels = FALSE,
  group_region = NULL,
  bootstrap = NULL,
  selection = NULL,
  inference = NULL,
  base_size = 11,
  style = NULL
)

# ---- block 23, source line 433, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
  pca_plot(fit, type = "scree")
  pca_plot(fit, type = "scores", group = iris$Species)
  pca_plot(fit, type = "loadings", component = 1)
  pca_plot(fit, type = "correlation_circle")
}

# ---- block 24, source line 449, r ----
pca_tour(
  fit,
  type = c("grand", "guided", "local", "radial", "history"),
  dims = c(1, 2),
  group = NULL,
  angle = pi/8,
  variable = 1L,
  max_frames = 60L,
  save_history = FALSE,
  gif_file = NULL,
  ...
)

# ---- block 25, source line 495, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("tourr", quietly = TRUE)) {
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 4)
  # headless-safe form: save projection histories instead of animating
  h <- pca_tour(fit, type = "grand", max_frames = 20, save_history = TRUE)
  length(h)
  h <- pca_tour(fit, type = "local", max_frames = 20, save_history = TRUE)
  length(h)
  
# Interactive/optional manual example; run deliberately.
pca_tour(fit, type = "guided")  # opens an interactive animation

}

# ---- block 26, source line 516, r ----
pca_tour_compare(fit, dims = c(1, 2), max_bases = 50L, angle = pi/8)

# ---- block 27, source line 533, {r, eval=FALSE} ----
library(pcaLab)
if (requireNamespace("tourr", quietly = TRUE)) {
  fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 4)
  tc <- pca_tour_compare(fit, max_bases = 10)
  length(tc$local)
  length(tc$grand)
}

# ---- block 28, source line 589, {r r10-37-case-a, eval=FALSE} ----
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

# ---- block 29, source line 623, {r r10-37-case-b, eval=FALSE} ----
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

# ---- block 30, source line 657, {r r10-37-case-c, eval=FALSE} ----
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

# ---- block 31, source line 676, {r r10-37-pixel-guard, eval=FALSE} ----
if (requireNamespace("ggplot2",quietly=TRUE)) {
  style <- pca_plot_style("double_column",dpi=1200)
  stopifnot(prod(as.numeric(style$pixels))>1e7)
  p <- pca_plot(f,"scores",style=style)
  destination <- tempfile(fileext=".png")
  attempted <- try(pca_export_figure(p,destination,style,max_pixels=1e7),silent=TRUE)
  stopifnot(inherits(attempted,"try-error"),!file.exists(destination))
}

# ---- block 32, source line 733, {r r10-37-category-map, eval=FALSE} ----
library(pcaLab)
lev <- paste0("T",1:5)
map <- pca_plot_palette(lev,palette="accessible")
print(map)
stopifnot(all(lev %in% names(map)),!anyDuplicated(names(map)))
subset_levels <- c("T1","T4","T5")
print(map[subset_levels])

# ---- block 33, source line 751, {r r10-37-budget, eval=FALSE} ----
styles <- list(single=pca_plot_style("single_column"),
               double=pca_plot_style("double_column"),
               slides=pca_plot_style("presentation"))
budget <- do.call(rbind,lapply(names(styles),function(nm) {
  z <- styles[[nm]]; pixels <- prod(as.numeric(z$pixels))
  data.frame(preset=nm,width=z$pixels[1],height=z$pixels[2],
             pixels=pixels,RGBA_MiB=4*pixels/2^20)
}))
print(budget)
