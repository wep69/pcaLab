\name{pca_ovalles_collins}
\alias{pca_ovalles_collins}
\title{Select variables using the Ovalles-Collins criterion}
\usage{
pca_ovalles_collins(fit, components = seq_len(fit$ncomp),
                   cutoff = 0.50, tolerance = 1e-8)
}
\arguments{
\item{fit}{Centered unweighted classical PCA of processed variables with unit sample variance, including experimental mean profiles.}
\item{components}{Strictly increasing retained positive component indices.}
\item{cutoff}{Finite scalar from 0.50 to 0.70 inclusive. The original is 0.50.}
\item{tolerance}{Numerical geometry and boundary diagnostic tolerance, positive and at most 1e-4.}
}
\description{Apply the strict eigenvector selection criterion of Ovalles and Collins (1988) to the selected axes of a correlation PCA.}
\details{The threshold on the absolute unit eigenvector is \eqn{c/\sqrt{\lambda_h}}. The equivalent correlation loading threshold is \eqn{|r_{jh}|>c} for exactly standardized data, and the threshold in percentage axis contribution is \eqn{100c^2/\lambda_h}. The actual decision uses the original strict eigenvector comparison on unrounded values. Equality is not selected. The correlation margin is \eqn{\sqrt{\lambda_h}|v_{jh}|-c}; a near-boundary flag is diagnostic and does not change the comparison. Slight floating-point differences between equivalent expressions may arise at the boundary. Cutoffs above 0.50 are an extension, not an original recommendation. Component selection, rotations and subsequent collinearity screening are separate procedures. Individual axes with tied or close eigenvalues may be unstable. No test, p-value, confidence interval or bootstrap estimate is returned. Covariance PCA without unit sample variances, nonclassical PCA, constant variables and numerically null selected axes are rejected. Weighted means as input profiles do not imply weighted PCA. Results refer to the fitted experimental level and processed variables.}
\value{A list with \code{axis} (all selected-axis variable pairs, including nonselected variables, eigenvector and contribution thresholds, margins, strict selection flag and boundary diagnostic), \code{component} (counts and summed percentage contributions of selected variables), \code{variable} (counts, any/all selection, strongest axis by absolute standardized loading, first selected-axis order on ties, and maximum margin), and \code{criterion} (cutoff, source, geometry and scope).}
\references{Ovalles, F. A. and Collins, M. E. (1988). Variability of Northwest Florida Soils by Principal Component Analysis. Soil Science Society of America Journal, 52(5), 1430-1435. \doi{10.2136/sssaj1988.03615995005200050042x}. Equation 2, p. 1432, and Equation 4 and Table 3, p. 1433.}
\seealso{\code{\link{pca_variable_metrics}}}
\examples{
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_ovalles_collins(f, 1:2)$axis
pca_ovalles_collins(f, 1:3, cutoff=0.70)$variable
d <- pca_data(iris[,1:4], metadata=data.frame(
  observation_id=rownames(iris), trt=iris$Species))
e <- pca_experiment(d, pca_design(d,"trt"), level="means", ncomp=2)
pca_ovalles_collins(e, 1, cutoff=0.60)$component
}
