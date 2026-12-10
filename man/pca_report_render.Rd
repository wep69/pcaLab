\name{pca_report_render}
\alias{pca_report_render}
\title{Render a snapshot-based scientific report}
\usage{pca_report_render(report, file, figures = TRUE, interactive = FALSE,
  max_rows = 20L, digits = 5L, style = pca_plot_style(),
  pdf_engine = c("xelatex", "pdflatex"))}
\arguments{
\item{report}{A pca_scientific_report.}
\item{file}{New destination ending in html, docx, pdf or md.}
\item{figures}{Generate figures from existing estimates. Markdown is text-only.}
\item{interactive}{Embed a self-contained Plotly score widget in HTML only.}
\item{max_rows}{Maximum displayed rows per table, from 1 to 1000.}
\item{digits}{Display precision, 2 to 12 significant digits.}
\item{style}{Figure editorial settings.}
\item{pdf_engine}{Installed LaTeX engine: xelatex or pdflatex.}
}
\value{Invisible list containing path, format, byte size, MD5, figure ledger and embedding status.}
\description{Render a report without refitting. Uses staging, rejects existing destinations, records figure failures and checks output structure.}
\details{HTML and DOCX require rmarkdown and Pandoc; PDF also requires LaTeX. Interactive HTML requires Plotly, htmlwidgets, base64enc and three informative components. Use trusted local results. Word tables are editable; embedded images are not editable statistical objects. Browser and visual validation remain necessary. Concurrent writers are unsupported.}
\examples{
f <- pca_fit(iris[,1:4], ncomp=2)
a <- pca_report_data(f)
pca_report_render(a, tempfile(fileext=".md"), figures=FALSE)
if (requireNamespace("rmarkdown", quietly=TRUE) && rmarkdown::pandoc_available()) {
  pca_report_render(a, tempfile(fileext=".html"), figures=FALSE)
  pca_report_render(a, tempfile(fileext=".docx"), figures=FALSE)
}
}
