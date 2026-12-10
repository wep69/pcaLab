\name{pca_adjusted_means}
\alias{pca_adjusted_means}
\title{Estimate adjusted treatment profiles for PCA}
\usage{
pca_adjusted_means(data, design, formula, random = character(),
  marginal_weights = c("equal", "proportional"), at = list())
}
\arguments{
\item{data}{Complete pca_data contract.}
\item{design}{Compatible pca_design contract.}
\item{formula}{Explicit one-sided fixed formula containing declared fixed factors and treatment/time columns. Plain metadata terms and interactions only.}
\item{random}{Declared grouping columns for random intercepts.}
\item{marginal_weights}{Equal or proportional factor weights in the reference grid.}
\item{at}{Named list of scalar numeric covariate reference values within observed ranges; other numeric covariates default to their overall means.}
}
\description{Fits separate Gaussian response models with lm or lmer (REML) and estimates marginal profiles using emmeans. Only observed treatment/time cells are returned.}
\details{Requires optional emmeans, and lme4 for random intercept models. Treatment and time are categorical; declared block must be modeled. Repeated occasions require a unit intercept; split plots require a whole-plot intercept. Multiple rows per unit/occasion, deficient fixed rank, singular or nonconverged models, model warnings and nonestimable means are rejected. Random intercepts are not a general temporal covariance model. The same explicit model structure is used for all responses. No missing rows are discarded. Adjusted means precede PCA transformations. Model-based marginal SEs are not PCA uncertainty or simultaneous inference. The reference grid can involve unobserved nuisance-factor combinations; inspect design and model assumptions.}
\value{A pca_adjustment list with adjusted data contract, observed cell membership, source contracts, settings, marginal estimates, standard errors, diagnostics and backend versions. No fitted model environments are stored.}
\examples{
if (requireNamespace("emmeans", quietly = TRUE)) {
  m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
  d <- pca_data(iris[,1:4], metadata=m)
  pca_adjusted_means(d, pca_design(d,"trt"), ~trt)$data$data
  m$cov <- rep(1:50,3)
  d <- pca_data(d$data, metadata=m)
  pca_adjusted_means(d,pca_design(d,"trt"),~trt+cov,at=list(cov=25))$means
  m <- expand.grid(trt=LETTERS[1:3], block=1:4); m <- m[-1,]
  m$observation_id <- paste0("p",seq_len(nrow(m)))
  d <- pca_data(cbind(y=seq_len(nrow(m))^2,z=sin(seq_len(nrow(m)))),
                observation_id=m$observation_id,metadata=m)
  pca_adjusted_means(d,pca_design(d,"trt","block","RCBD"),~trt+block)$data$data
}
}
