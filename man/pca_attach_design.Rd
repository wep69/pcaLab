\name{pca_attach_design}
\alias{pca_attach_design}
\title{Attach an experimental design to a classical fit without refitting}
\usage{
pca_attach_design(fit, design, data = NULL)
}
\arguments{
\item{fit}{A classical pca_fit object.}
\item{design}{A validated pca_design object.}
\item{data}{Optional pca_data contract, required if the original fit was not constructed from one. The raw matrix must exactly match the stored fit.}
}
\description{Attach an experimental design to a classical fit without refitting.}
\value{A copy with keyed contracts attached; no inference is performed.}
\examples{
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_fit(d, ncomp = 2)
pca_attach_design(f, pca_design(d, "trt"))
pca_attach_design(pca_fit(d$data, ncomp = 2), pca_design(d, "trt"), d)
m <- m[150:1, ]; pca_attach_design(f, pca_design(m, "trt"))
}
