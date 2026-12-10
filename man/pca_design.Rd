\name{pca_design}
\alias{pca_design}
\alias{print.pca_design}
\title{Register an experimental design for PCA workflows}
\usage{
pca_design(data, treatment, block = NULL,
  design = c("CRD", "RCBD", "factorial", "split_plot", "repeated", "custom"),
  unit = NULL, time = NULL, fixed = treatment, random = character(),
  within = character(), nested = list(), crossed = list(),
  replicate = NULL, whole_plot = NULL, whole_plot_factors = character())
\method{print}{pca_design}(x, ...)
}
\arguments{
\item{data}{A \code{pca_data} contract or metadata data frame with unique \code{observation_id} keys.}
\item{treatment}{Names of categorical treatment columns; numeric labels are treated as levels, not continuous effects.}
\item{block}{Optional block column.}
\item{design}{Design label: completely randomized (CRD), randomized complete block (RCBD), factorial, split-plot, repeated measures or custom.}
\item{unit}{Optional column with globally unique experimental-unit labels (repeated rows of a unit share its label). If absent, observation identifiers are assumed to identify units, and this assumption is flagged.}
\item{time}{Optional finite numeric, Date or ordered-factor time column.}
\item{fixed,random}{Names of disjoint fixed and random factors. Each treatment factor must be declared in one of these.}
\item{within}{Treatment factors permitted to vary within experimental units.}
\item{nested}{Named list mapping globally identified child levels to one or more parent columns. Qualify reused child labels by their parents before constructing the contract.}
\item{crossed}{List of character vectors of declared crossed factors. Missing observed combinations are flagged.}
\item{replicate}{Optional replicate label, constant within unit. Labels do not establish independence.}
\item{whole_plot}{Optional globally identified whole-plot column. Subplot units must belong to one whole plot.}
\item{whole_plot_factors}{Treatment factors assigned at whole-plot level.}
\item{x}{A design contract.}
\item{...}{Unused.}
}
\description{Records the experimental structure without fitting a model or establishing exchangeability. No observations are deleted.}
\details{Cell counts are based on observed levels only; entirely absent planned levels require a separate design manifest. Unit balance is based on counts of distinct declared units per cell, not numbers of measurements. Multiple rows at a unit/time/within-treatment occasion are flagged as potential subsampling or pseudoreplication. Equal counts do not establish independence, randomization, estimability or orthogonality. The split-plot contract records whole-plot assignments but does not select the error stratum or generate permutations. A time-varying treatment must be declared in \code{within}. The contract does not modify the existing PCA or ASCA engines.}
\value{A versioned S3 \code{pca_design} object with keyed metadata, factor declarations, unit identifiers and an audit. Print returns the object invisibly.}
\references{Camacho J, Ezenarro J, Schorn-Garcia D, Westerhuis JA (2026). From Design of Experiments to Analysis of Variance of Multivariate Data: A Tutorial Review on ANOVA Simultaneous Component Analysis. Journal of Chemometrics 40, e70151. \doi{10.1002/cem.70151}.}
\examples{
m <- data.frame(observation_id = letters[1:6],
  trt = rep(c("A", "B"), 3), block = rep(1:3, each = 2))
pca_design(m, "trt", block = "block", design = "RCBD")

m <- data.frame(observation_id = letters[1:8],
  plot = rep(1:4, each = 2), trt = rep(c("A", "B"), each = 4),
  day = rep(c(0, 30), 4))
pca_design(m, "trt", unit = "plot", time = "day", design = "repeated")

m <- expand.grid(A = c("low", "high"), B = c("dry", "wet"), rep = 1:2)
m$observation_id <- paste0("p", seq_len(nrow(m)))
pca_design(m[-1, ], c("A", "B"), design = "factorial",
  crossed = list(c("A", "B")))
}
