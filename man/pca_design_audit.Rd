\name{pca_design_audit}
\alias{pca_design_audit}
\title{Extract observed experimental design diagnostics}
\usage{pca_design_audit(object)}
\arguments{\item{object}{A \code{pca_design} object.}}
\description{Returns observed cell counts, unit counts, occasion counts, layout diagnostics and dependence flags. Exchangeability remains unassessed.}
\value{A list of audit summaries. \code{row_iid_blocked_by_structure} flags declared dependence or design constraints; even if false, it does not certify row independence.}
\examples{
m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, 3))
pca_design_audit(pca_design(m, "trt"))$treatment_cells
m$block <- rep(1:3, each = 2)
pca_design_audit(pca_design(m[-1, ], "trt", "block", "RCBD"))$block_cells
m$plot <- rep(1:3, each = 2); m$trt <- rep(1:3, each = 2)
pca_design_audit(pca_design(m, "trt", unit = "plot"))$potential_pseudoreplication
}
