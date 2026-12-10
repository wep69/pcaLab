\name{pca_asca_scores}
\alias{pca_asca_scores}
\title{ASCA effect and augmented scores}
\usage{pca_asca_scores(fit, term, reference = "residual", exploratory = FALSE)}
\arguments{
\item{fit}{Current-schema pca_asca object.}
\item{term}{Nonzero-rank effect name.}
\item{reference}{"residual", "random" (combined conditional random effects), or another named term.}
\item{exploratory}{Explicit opt-in for untested or nonsignificant effects or nonstandard references.}
}
\description{Project an effect and the effect plus a reference matrix onto the same effect loadings.}
\details{The result is a descriptive representation of variability and not a confidence region. Mixed models and nonstandard references always require exploratory=TRUE; no validated mixed-model error denominator is inferred. The default nonexploratory mode requires Holm-adjusted approximate p below 0.05 and the fixed-model residual reference; validity still depends on the unverified permutation assumptions.}
\value{Effect and augmented score matrices with keyed metadata, reference and inference labels.}
\examples{
m <- expand.grid(A=factor(1:2), B=factor(1:2), rep=1:3)
Y <- cbind(y=2*as.numeric(m$A)+m$rep,z=as.numeric(m$B)+m$rep^2)
f <- pca_asca(Y,~ A+B,m)
pca_asca_scores(f,"A",exploratory=TRUE)
pca_asca_scores(f,"A",reference="B",exploratory=TRUE)
k <- seq_len(nrow(m))[-1]
f <- pca_asca(Y[k,],~ A+B,m[k,],engine="asca_plus")
pca_asca_scores(f,"B",exploratory=TRUE)
}
