# Explicit, local editorial settings. No global theme or palette is modified.
.pca_plot_positive <- function(x, name) {
  if (!is.numeric(x) || is.complex(x) || length(x) != 1L || !is.finite(x) || x <= 0)
    .pca_stop(name, " must be a finite positive number.")
  as.numeric(x)
}

#' Editorial presets for scientific PCA figures
#' @param preset Target layout: double column, single column or presentation.
#' @param base_size Optional font size in points.
#' @param base_family Font family; empty uses the device default.
#' @param palette Categorical palette, accessible or grayscale.
#' @param legend_position Legend location.
#' @param width_mm,height_mm Optional intended output dimensions in millimetres.
#' @param dpi Optional raster resolution.
#' @return A local `pca_plot_style` specification, with inch and pixel dimensions.
#' @examples
#' pca_plot_style("single_column")
#' pca_plot_style("double_column", palette = "grayscale", dpi = 300)
#' pca_plot_style("presentation", legend_position = "bottom")
#' @export
pca_plot_style <- function(preset = c("double_column", "single_column", "presentation"),
                           base_size = NULL, base_family = "",
                           palette = c("accessible", "grayscale"),
                           legend_position = c("right", "bottom", "none"),
                           width_mm = NULL, height_mm = NULL, dpi = NULL) {
  preset <- match.arg(preset); palette <- match.arg(palette)
  legend_position <- match.arg(legend_position)
  defaults <- switch(preset, double_column = c(11, 180, 120, 600),
                     single_column = c(9, 85, 65, 600),
                     presentation = c(16, 254, 142.875, 150))
  z <- list(base_size = base_size, width_mm = width_mm, height_mm = height_mm, dpi = dpi)
  for (i in seq_along(z)) z[[i]] <- .pca_plot_positive(z[[i]] %||% defaults[i], names(z)[i])
  if (!is.character(base_family) || length(base_family) != 1L || is.na(base_family))
    .pca_stop("base_family must be one character string.")
  inches <- c(width = z$width_mm, height = z$height_mm)/25.4
  pixels <- round(inches*z$dpi)
  if (any(!is.finite(pixels) | pixels < 1 | pixels > .Machine$integer.max))
    .pca_stop("Requested raster dimensions are outside the supported integer range.")
  structure(c(list(schema_version = 1L, preset = preset, base_family = base_family,
                   palette = palette, legend_position = legend_position,
                   background = "#FFFFFF", foreground = "#202124"), z,
              list(width_in = unname(inches[1]), height_in = unname(inches[2]), pixels = pixels)),
            class = "pca_plot_style")
}

.pca_check_plot_style <- function(style) {
  if (!inherits(style, "pca_plot_style") || !identical(style$schema_version, 1L))
    .pca_stop("style must be created by pca_plot_style().")
  expected <- pca_plot_style(style$preset, style$base_size, style$base_family,
                            style$palette, style$legend_position, style$width_mm,
                            style$height_mm, style$dpi)
  if (!identical(style, expected)) .pca_stop("Invalid or modified plot style; reconstruct it with pca_plot_style().")
  style
}

#' Named categorical palette for consistent scientific graphics
#' @param levels Unique nonempty category labels in the intended order.
#' @param palette Okabe-Ito-based palette with three darkened colours, or grayscale.
#' @return Named hexadecimal colours. More than eight categories trigger a warning.
#' @details Supply the full category universe to keep colours consistent across subsets.
#' Colour alone is not sufficient; use shapes, labels or facets as well.
#' @examples
#' pca_plot_palette(c("Control", "Treatment"))
#' pca_plot_palette(letters[1:4], "grayscale")
#' pca_plot_palette(c("A", "B", "C"))[c("C", "A")]
#' @export
pca_plot_palette <- function(levels, palette = c("accessible", "grayscale")) {
  palette <- match.arg(palette)
  if (!is.character(levels) || !length(levels) || anyNA(levels) ||
      any(!nzchar(trimws(levels))) || anyDuplicated(levels))
    .pca_stop("levels must contain unique nonempty character labels.")
  n <- length(levels)
  if (n > 8L) warning("More than eight categories: use labels or facets; colour discrimination is not guaranteed.", call. = FALSE)
  if (palette == "grayscale") {
    cols <- grDevices::gray(seq(0.10, 0.55, length.out = n))
  } else {
    base <- c("#0072B2", "#D55E00", "#009E73", "#CC79A7", "#BD8500", "#3285B2", "#8D7900", "#000000")
    cols <- if (n <= length(base)) base[seq_len(n)] else grDevices::hcl.colors(n, "Dark 3")
  }
  stats::setNames(cols, levels)
}

.pca_plot_shapes <- function(levels, interactive = FALSE) {
  if (length(levels) > 8L) warning("Symbols repeat beyond eight categories; consider facets or labels.", call. = FALSE)
  shapes <- if (interactive) c("circle", "diamond", "square", "cross", "x", "circle-open", "diamond-open", "square-open") else c(16L, 18L, 15L, 17L, 3L, 1L, 5L, 0L)
  stats::setNames(rep(shapes, length.out = length(levels)), levels)
}

.pca_editorial_theme <- function(style) {
  pca_theme_publication(style$base_size, style$base_family) +
    ggplot2::theme(text = ggplot2::element_text(colour = style$foreground),
      axis.text = ggplot2::element_text(colour = style$foreground),
      plot.background = ggplot2::element_rect(fill = style$background, colour = NA),
      panel.background = ggplot2::element_rect(fill = style$background, colour = NA),
      legend.background = ggplot2::element_rect(fill = style$background, colour = NA),
      legend.position = style$legend_position,
      plot.caption = ggplot2::element_text(hjust = 0),
      plot.subtitle = ggplot2::element_text(hjust = 0))
}

#' Apply a local editorial style to a ggplot or Plotly figure
#' @param plot A ggplot or Plotly object.
#' @param style A specification from `pca_plot_style()`.
#' @param categories Optional full category universe for explicit discrete scales (ggplot only).
#' @param aesthetics Discrete aesthetics to replace, when categories are supplied.
#' @return Styled plot of the same backend. No data, axis limits or transformations are changed by the theme itself.
#' @details Explicit category scales replace the corresponding existing discrete scales;
#' do not request them for continuous aesthetics. Plotly styling sets layout only.
#' @examples
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   p <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width)) + ggplot2::geom_point()
#'   pca_style_plot(p, pca_plot_style("single_column"))
#'   g <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width,
#'                                         colour = Species)) +
#'     ggplot2::geom_point()
#'   pca_style_plot(g, pca_plot_style(palette = "grayscale"), levels(iris$Species), "colour")
#' }
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   p <- plotly::plot_ly(iris, x = ~Sepal.Length, y = ~Sepal.Width,
#'                        type = "scatter", mode = "markers")
#'   pca_style_plot(p, pca_plot_style("presentation"))
#' }
#' @export
pca_style_plot <- function(plot, style = pca_plot_style(), categories = NULL,
                           aesthetics = c("colour", "fill")) {
  style <- .pca_check_plot_style(style)
  if (inherits(plot, "ggplot")) {
    .pca_require("ggplot2", "editorial graphics")
    plot <- plot + .pca_editorial_theme(style)
    if (!is.null(categories)) {
      if (!is.character(aesthetics) || !length(aesthetics) || anyNA(aesthetics) ||
          anyDuplicated(aesthetics) || !all(aesthetics %in% c("colour", "fill", "shape")))
        .pca_stop("aesthetics must be a nonempty subset of colour, fill and shape.")
      pal <- pca_plot_palette(categories, style$palette)
      # Train the existing scales before replacement, including implicit scales.
      trained <- ggplot2::ggplot_build(plot)$plot$scales
      for (a in aesthetics) {
        existing <- trained$get_scales(a)
        if (!is.null(existing)) {
          if (!isTRUE(existing$is_discrete()))
            .pca_stop("Cannot replace a continuous scale with a categorical scale: ", a)
          observed <- existing$range$range
          if (!all(as.character(observed[!is.na(observed)]) %in% categories))
            .pca_stop("categories must include every observed label for ", a)
        }
        plot <- plot + switch(a,
          colour = ggplot2::scale_colour_manual(values = pal, limits = categories, na.value = "#888888"),
          fill = ggplot2::scale_fill_manual(values = pal, limits = categories, na.value = "#888888"),
          shape = ggplot2::scale_shape_manual(values = .pca_plot_shapes(categories), limits = categories, na.value = 4L))
      }
    }
    return(plot)
  }
  if (inherits(plot, "plotly")) {
    .pca_require("plotly", "interactive editorial graphics")
    if (!is.null(categories)) .pca_stop("Map Plotly categories at trace construction; this function styles layout only.")
    family <- if (nzchar(style$base_family)) style$base_family else "sans-serif"
    font <- list(family = family, size = style$base_size*4/3, color = style$foreground)
    args <- list(p = plot, font = font, paper_bgcolor = style$background,
                 plot_bgcolor = style$background, showlegend = style$legend_position != "none")
    if (style$legend_position == "bottom") args$legend <- list(orientation = "h", x = 0, y = -0.15)
    if (style$legend_position == "right") args$legend <- list(orientation = "v", x = 1.02, y = 1)
    return(do.call(plotly::layout, args))
  }
  .pca_stop("plot must be a ggplot or Plotly object.")
}
