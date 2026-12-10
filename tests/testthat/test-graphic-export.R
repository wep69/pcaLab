figure07g <- function() {
  testthat::skip_if_not_installed("ggplot2")
  ggplot2::ggplot(iris,ggplot2::aes(Sepal.Length,Sepal.Width))+ggplot2::geom_point()
}
test_that("PDF export is staged and audited; previous output is preserved", {
  p<-figure07g(); f<-tempfile(fileext=".pdf")
  a<-pca_export_figure(p,f); expect_true(a$signature_ok);expect_true(a$manual_review_required)
  expect_equal(a$md5,unname(tools::md5sum(f)));expect_true(is.na(a$dimensions_ok))
  expect_error(pca_export_figure(p,f),"already exists");expect_equal(unname(tools::md5sum(f)),a$md5)
})
test_that("PNG physical dimensions match expected raster dimensions", {
  p<-figure07g();skip_if_not(capabilities("png"));s<-pca_plot_style(width_mm=50.8,height_mm=25.4,dpi=100)
  a<-pca_export_figure(p,tempfile(fileext=".png"),s)
  expect_equal(c(a$width_px,a$height_px),c(200,100));expect_true(a$dimensions_ok)
})
test_that("classic TIFF dimensions can be inspected", {
  p<-figure07g();skip_if_not(capabilities("tiff"));s<-pca_plot_style(width_mm=50.8,height_mm=50.8,dpi=100)
  a<-pca_export_figure(p,tempfile(fileext=".tif"),s)
  expect_equal(c(a$width_px,a$height_px),c(200,200));expect_true(a$dimensions_ok)
})
test_that("SVG uses an available vector container", {
  p<-figure07g();skip_if_not(capabilities("cairo"))
  expect_true(pca_export_figure(p,tempfile(fileext=".svg"))$signature_ok)
})
test_that("panel lists are exported as one page", {
  p<-figure07g();f<-tempfile(fileext=".pdf")
  expect_true(pca_export_figure(list(a=p,b=p,c=p),f,ncol=2)$signature_ok)
  expect_error(pca_export_figure(list(p,NULL),tempfile(fileext=".pdf")),"nonempty list")
})
test_that("bad names and excessive raster allocations are rejected", {
  p<-figure07g();f<-tempfile(fileext=".png")
  expect_error(pca_export_figure(p,f,max_pixels=5),"max_pixels");expect_false(file.exists(f))
  expect_error(pca_export_figure(p,tempfile(fileext=".jpg")),"Supported formats")
  expect_error(pca_export_figure(p,file.path(tempdir(),"x%03d.pdf")),"placeholders")
  expect_error(pca_export_batch(list("../x.pdf"=p),tempdir()),"portable filenames")
})
test_that("batch failure does not suppress later exports", {
  p<-figure07g();d<-tempfile();dir.create(d)
  b<-pca_export_batch(list("first.pdf"=p,"bad.pdf"=NULL,"last.pdf"=p),d)
  expect_identical(b$ledger$status,c("ok","failed","ok"));expect_equal(nrow(b$manifest),2)
  expect_false(file.exists(file.path(d,"bad.pdf")))
  expect_error(pca_export_batch(list("A.pdf"=p,"a.pdf"=p),d),"unique portable")
})
test_that("header audit distinguishes format and requested dimensions", {
  f<-tempfile(fileext=".pdf");writeLines("not a PDF",f)
  expect_false(pca_graphic_audit(f)$signature_ok)
  # A deliberately incomplete PNG header: this does not certify a valid PNG image.
  f<-tempfile(fileext=".png");con<-file(f,"wb")
  writeBin(as.raw(c(137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,200,0,0,0,100)),con);close(con)
  a<-pca_graphic_audit(f,pca_plot_style(width_mm=50.8,height_mm=25.4,dpi=100))
  expect_true(a$signature_ok);expect_true(a$dimensions_ok);expect_true(a$manual_review_required)
  expect_false(pca_graphic_audit(f,pca_plot_style())$dimensions_ok)
})
test_that("Plotly HTML requires explicit backend and Pandoc", {
  p<-figure07g();expect_error(pca_export_figure(p,tempfile(fileext=".html")),"Plotly widget")
  skip_if_not_installed("plotly");skip_if_not_installed("htmlwidgets");skip_if_not_installed("rmarkdown")
  skip_if_not(rmarkdown::pandoc_available());f<-tempfile(fileext=".html")
  w<-plotly::plot_ly(x=1:3,y=1:3,z=3:1,type="scatter3d",mode="markers")
  expect_error(pca_export_figure(w,tempfile(fileext=".pdf")),"Static export")
  expect_true(pca_export_figure(w,f)$signature_ok);expect_false(dir.exists(sub("\\.html$","_files",f)))
})
