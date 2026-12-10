# Editorial exports, deliberately separate from the legacy pca_export_plot().
.pca_graphic_format <- function(file) {
  if (!is.character(file) || length(file)!=1L || is.na(file) || !nzchar(file) || grepl("%",basename(file),fixed=TRUE))
    .pca_stop("Supply a single filename without page-number placeholders.")
  ext <- tolower(tools::file_ext(file))
  if (!ext %in% c("pdf","svg","png","tif","tiff","html")) .pca_stop("Supported formats: PDF, SVG, PNG, TIFF and HTML.")
  if (ext=="tif") "tiff" else ext
}

.pca_graphic_panel <- function(plot,ncol) {
  if (inherits(plot,"ggplot") || grid::is.grob(plot)) return(plot)
  if (!is.list(plot) || !length(plot) || !all(vapply(plot,inherits,logical(1),"ggplot")))
    .pca_stop("Static export requires a ggplot, grob or nonempty list of ggplots.")
  if (!is.numeric(ncol) || length(ncol)!=1L || !is.finite(ncol) || ncol<1 || ncol!=floor(ncol))
    .pca_stop("ncol must be a positive integer.")
  ncol <- min(ncol,length(plot))
  gs <- lapply(seq_along(plot),function(i) grid::editGrob(ggplot2::ggplotGrob(plot[[i]]),
    vp=grid::viewport(layout.pos.row=(i-1L)%/%ncol+1L,layout.pos.col=(i-1L)%%ncol+1L)))
  grid::gTree(children=do.call(grid::gList,gs),vp=grid::viewport(layout=grid::grid.layout(ceiling(length(plot)/ncol),ncol)))
}

# Read the dimensions of a classic TIFF first IFD or a PNG IHDR. No image decode.
.pca_raster_size <- function(file,format) {
  con <- file(file,"rb"); on.exit(close(con),add=TRUE)
  missing <- c(width=NA_real_,height=NA_real_)
  if (format=="png") {
    seek(con,16,origin="start")
    wh <- readBin(con,"integer",2L,size=4L,endian="big")
    if(length(wh)==2L && all(wh>0)) return(stats::setNames(as.numeric(wh),names(missing)))
    return(missing)
  }
  hdr <- readBin(con,"raw",8L); if(length(hdr)!=8L) return(missing)
  endian <- if(identical(hdr[1:2],charToRaw("II"))) "little" else "big"
  # decode unsigned 32-bit values without signed integer overflow
  u <- function(x) sum(as.numeric(if(endian=="little") x else rev(x))*256^(seq_along(x)-1L))
  off <- u(hdr[5:8]); size <- file.info(file)$size
  if(off<8 || off+2>size) return(missing)
  seek(con,off,origin="start"); n <- readBin(con,"integer",1L,size=2L,signed=FALSE,endian=endian)
  if(length(n)!=1L || off+2+12*n>size) return(missing)
  for(i in seq_len(n)) {
    r <- readBin(con,"raw",12L); if(length(r)!=12L) return(missing)
    tag <- u(r[1:2]); type <- u(r[3:4]); count <- u(r[5:8])
    if(tag %in% c(256,257) && type %in% c(3,4) && count==1) missing[if(tag==256) 1L else 2L] <- u(if(type==3) r[9:10] else r[9:12])
  }
  missing[!is.na(missing) & missing<=0] <- NA_real_; missing
}

#' Inspect a scientific figure file without rendering it
#' @param filename Path to a PDF, SVG, PNG, TIFF or HTML figure.
#' @param style Optional intended editorial specification.
#' @return One-row data frame with signature, file size, MD5, raster dimensions and dimension comparison. Manual inspection is always required.
#' @details This is a header-level check, not full decoding, font embedding, DPI, accessibility, vector purity or offline-browser certification. Classic TIFF only; unsupported TIFF variants fail the signature check. Pixel comparisons allow one pixel for device rounding.
#' @examples
#' if (requireNamespace("ggplot2", quietly=TRUE)) {
#' p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
#' f <- tempfile(fileext=".pdf"); pca_export_figure(p,f)
#' pca_graphic_audit(f)
#' if (capabilities("png")) {
#' s <- pca_plot_style(dpi=100); g <- tempfile(fileext=".png")
#' pca_export_figure(p,g,s); pca_graphic_audit(g,s)
#' }
#' h <- tempfile(fileext=".html"); writeLines("<html><body>Example</body></html>",h)
#' pca_graphic_audit(h)
#' }
#'
#' # Header-level negative control, independent of a graphics backend.
#' f <- tempfile(fileext = ".pdf")
#' writeLines("not a PDF", f)
#' stopifnot(!pca_graphic_audit(f)$signature_ok)
#' unlink(f)
#' @export
pca_graphic_audit <- function(filename,style=NULL) {
  format <- .pca_graphic_format(filename)
  if (!is.null(style)) style <- .pca_check_plot_style(style)
  if (!file.exists(filename) || dir.exists(filename)) .pca_stop("Figure file not found.")
  size <- file.info(filename)$size
  con <- file(filename,"rb"); on.exit(close(con),add=TRUE)
  b <- readBin(con,"raw",n=min(8192,size)); a <- as.integer(b)
  prefix <- function(x) length(a)>=length(x) && identical(a[seq_along(x)],as.integer(x))
  ascii <- paste(rawToChar(b[a>0L & a<128L],multiple=TRUE),collapse="")
  ok <- switch(format,png=prefix(c(137,80,78,71,13,10,26,10)) && length(a)>=24L && identical(a[13:16],as.integer(charToRaw("IHDR"))),
    tiff=prefix(c(73,73,42,0)) || prefix(c(77,77,0,42)),pdf=prefix(charToRaw("%PDF-")),
    svg=grepl("<svg([[:space:]>])",ascii),html=grepl("<!doctype html|<html([[:space:]>])",ascii,ignore.case=TRUE))
  wh <- if(ok && format %in% c("png","tiff")) .pca_raster_size(filename,format) else c(width=NA_real_,height=NA_real_)
  expected <- if(!is.null(style) && format %in% c("png","tiff")) style$pixels else c(width=NA_real_,height=NA_real_)
  match <- if(all(is.finite(c(wh,expected)))) all(abs(wh-expected)<=1) else NA
  data.frame(file=normalizePath(filename,winslash="/",mustWork=TRUE),format=format,bytes=size,md5=unname(tools::md5sum(filename)),
    signature_ok=ok,width_px=unname(wh[1]),height_px=unname(wh[2]),expected_width_px=unname(expected[1]),expected_height_px=unname(expected[2]),
    dimensions_ok=match,manual_review_required=TRUE,stringsAsFactors=FALSE)
}

#' Export a scientific figure using an editorial specification
#' @param plot A ggplot, grid grob, list of ggplots (one page), or Plotly widget for HTML only.
#' @param filename Destination filename with supported extension; parent directory must exist.
#' @param style Intended physical dimensions, raster DPI and background from pca_plot_style(). Does not restyle an existing plot.
#' @param ncol Number of columns for a panel list.
#' @param max_pixels Maximum requested raster pixel count, not a RAM limit.
#' @return A one-row export manifest, invisibly. Existing files are rejected in ordinary serial use; concurrent writers are not supported.
#' @details Uses base graphics devices through ggplot2; SVG requires Cairo. HTML uses htmlwidgets and Pandoc in self-contained mode; external URLs in user widgets may still require network access. Vector containers can contain raster layers. DPI is requested, not measured. Plotly WebGL is not exported as vector artwork; use static projections. Stages a temporary file in the destination directory and checks its header before publishing.
#' @examples
#' if (requireNamespace("ggplot2", quietly=TRUE)) {
#'   p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
#'   pca_export_figure(p, tempfile(fileext=".pdf"))
#'   pca_export_figure(list(p,p), tempfile(fileext=".pdf"), ncol=2)
#'   if (capabilities("png")) pca_export_figure(p, tempfile(fileext=".png"), pca_plot_style(dpi=100))
#' }
#' @export
pca_export_figure <- function(plot,filename,style=pca_plot_style(),ncol=2L,max_pixels=5e7) {
  format <- .pca_graphic_format(filename); style <- .pca_check_plot_style(style)
  max_pixels <- .pca_plot_positive(max_pixels,"max_pixels")
  if (!dir.exists(dirname(filename))) .pca_stop("Destination directory must exist.")
  filename <- file.path(normalizePath(dirname(filename),winslash="/",mustWork=TRUE),basename(filename))
  link <- Sys.readlink(filename)
  if(file.exists(filename) || (!is.na(link) && nzchar(link))) .pca_stop("Destination already exists; choose a new filename.")
  stage <- tempfile(".pcalab-",tmpdir=dirname(filename),fileext=paste0(".",format))
  on.exit(unlink(c(stage,sub("\\.html$","_files",stage)),recursive=TRUE),add=TRUE)
  if(format=="html") {
    if(!inherits(plot,"plotly")) .pca_stop("HTML export requires a Plotly widget.")
    .pca_require("htmlwidgets","self-contained HTML export"); .pca_require("rmarkdown","Pandoc discovery")
    if(!rmarkdown::pandoc_available()) .pca_stop("Pandoc is required for self-contained HTML export.")
    htmlwidgets::saveWidget(plot,stage,selfcontained=TRUE)
    device <- "htmlwidgets/Pandoc"
  } else {
    .pca_require("ggplot2","scientific figure export")
    if(format %in% c("png","tiff") && prod(as.numeric(style$pixels))>max_pixels) .pca_stop("Requested raster pixel count exceeds max_pixels.")
    if(format=="svg" && !capabilities("cairo")) .pca_stop("SVG export requires Cairo support in this R installation.")
    if(format %in% c("png","tiff") && !capabilities(format)) .pca_stop("Requested raster device is unavailable.")
    p <- .pca_graphic_panel(plot,ncol)
    # ggsave's built-in raster devices use inches and res; TIFF compression is explicit.
    dev <- switch(format,pdf="pdf",svg=grDevices::svg,png="png",tiff="tiff")
    args <- list(filename=stage,plot=p,device=dev,width=style$width_in,height=style$height_in,units="in",dpi=style$dpi,bg=style$background,limitsize=TRUE)
    if(format=="tiff") args$compression <- "lzw"
    do.call(ggplot2::ggsave,args); device <- paste0("ggsave/",format)
  }
  audit <- pca_graphic_audit(stage,style)
  if(!isTRUE(audit$signature_ok) || (format %in% c("png","tiff") && !isTRUE(audit$dimensions_ok))) .pca_stop("Staged output failed header or raster dimension check.")
  if(file.exists(filename) || !file.rename(stage,filename)) .pca_stop("Could not publish staged file; check destination.")
  audit$file <- normalizePath(filename,winslash="/",mustWork=TRUE)
  audit$device <- device; audit$preset <- style$preset
  audit$width_mm <- if(format=="html") NA_real_ else style$width_mm
  audit$height_mm <- if(format=="html") NA_real_ else style$height_mm
  audit$requested_dpi <- if(format %in% c("png","tiff")) style$dpi else NA_real_
  audit$requested_base_size_pt <- style$base_size; audit$requested_palette <- style$palette
  audit$requested_base_family <- style$base_family; audit$requested_legend_position <- style$legend_position
  audit$package_version <- .pca_fit_version(); audit$r_version <- R.version.string
  invisible(audit)
}

#' Export a named collection of scientific figures
#' @param plots Uniquely named list; each name is a destination filename including extension, without directory components.
#' @param directory Existing destination directory.
#' @param style Shared editorial specification.
#' @param ncol Number of columns for panel lists.
#' @param max_pixels Maximum raster pixel count per output.
#' @return List with a per-attempt ledger, successful export manifests and captured warnings. A failed item does not prevent subsequent items. Existing files are rejected; concurrent writers are not supported.
#' @examples
#' if (requireNamespace("ggplot2", quietly=TRUE)) {
#' p <- pca_plot(pca_fit(iris[,1:4], ncomp=2), "scree")
#' d <- tempfile(); dir.create(d)
#' pca_export_batch(list("scree.pdf"=p), d)
#' pca_export_batch(list("panel.pdf"=list(p,p)), d)
#' pca_export_batch(list("second.pdf"=p,"third.pdf"=p), d)
#' }
#'
#' # Collision is logged; a subsequent valid item is still attempted.
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   p <- pca_plot(pca_fit(iris[, 1:4], ncomp = 2), "scree")
#'   d <- tempfile(); dir.create(d)
#'   pca_export_batch(list("existing.pdf" = p), d)
#'   pca_export_batch(list("existing.pdf" = p, "new.pdf" = p), d)
#'   unlink(d, recursive = TRUE)
#' }
#' @export
pca_export_batch <- function(plots,directory,style=pca_plot_style(),ncol=2L,max_pixels=5e7) {
  nm <- names(plots)
  if(!is.list(plots) || !length(plots) || is.null(nm) || anyNA(nm) || any(!nzchar(nm)) || anyDuplicated(tolower(nm)) || any(!grepl("^[A-Za-z0-9][A-Za-z0-9_.-]*$",nm)))
    .pca_stop("Use unique portable filenames as list names, without directories.")
  invisible(lapply(nm,.pca_graphic_format)); style <- .pca_check_plot_style(style)
  if(!is.character(directory) || length(directory)!=1L || is.na(directory) || !dir.exists(directory)) .pca_stop("directory must exist.")
  ledger <- data.frame(attempt=seq_along(nm),filename=nm,status="failed",reason="",warnings="",stringsAsFactors=FALSE)
  manifests <- vector("list",length(nm)); names(manifests)<-nm
  for(i in seq_along(nm)) {
    w <- character()
    x <- tryCatch(withCallingHandlers(pca_export_figure(plots[[i]],file.path(directory,nm[i]),style,ncol,max_pixels),
      warning=function(e) {w<<-c(w,conditionMessage(e));invokeRestart("muffleWarning")}),error=function(e)e)
    ledger$warnings[i] <- paste(w,collapse=" | ")
    if(inherits(x,"error")) ledger$reason[i]<-conditionMessage(x) else {ledger$status[i]<-"ok";manifests[[i]]<-x}
  }
  list(ledger=ledger,manifest=if(any(ledger$status=="ok")) do.call(rbind,manifests[ledger$status=="ok"]) else data.frame())
}
