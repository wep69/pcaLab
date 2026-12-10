\name{pca_cluster_consensus}
\alias{pca_cluster_consensus}
\title{Pairwise consensus from bootstrap hard partitions}
\usage{
pca_cluster_consensus(partitions, reference = NULL, present = NULL,
  min_pair_count = 1L, max_consensus_bytes = 512 * 1024^2)
}
\arguments{
\item{partitions}{Numeric matrix of nonnegative integer labels (rows are original IDs, columns attempts). Zero is noise; NA is unavailable.}
\item{reference}{Optional vector of original nonnegative integer labels in row order.}
\item{present}{Optional logical matrix recording sampling presence, including conflicts.}
\item{min_pair_count}{Minimum jointly grouped attempts for a reported consensus entry.}
\item{max_consensus_bytes}{Approximate workspace budget, not a process memory guarantee.}
}
\value{Consensus, pair denominators, coverage, agreement, group Jaccard and optional average-linkage tree.}
\description{Pairwise consensus from bootstrap hard partitions.}
\details{Coassociation is conditional on both observations being grouped in the same attempt. Never jointly grouped pairs remain NA. Jaccard includes noise as nonmembership on available rows; ARI and VI (natural logarithms) condition on jointly grouped rows. No label matching is needed for coassociation. The tree is returned only with complete supported off-diagonal dissimilarities. These are descriptive diagnostics, not confidence probabilities.}
\examples{
p <- cbind(c(1,1,2),c(2,2,1),c(1,NA,2)); rownames(p) <- letters[1:3]
pca_cluster_consensus(p,c(1,1,2))$consensus_matrix
pca_cluster_consensus(cbind(c(1,0,2),c(1,1,NA)))$grouped_counts
pca_cluster_consensus(cbind(c(1,NA),c(NA,1)))$tree

# Explicit presence differs from available assignments; retain pair support.
p <- cbind(c(1, 1, NA), c(2, 2, 0))
present <- matrix(TRUE, nrow = 3, ncol = 2)
a <- pca_cluster_consensus(p, present = present, min_pair_count = 2)
stopifnot(a$grouped_counts[1, 2] == 2,
          a$consensus_matrix[1, 2] == 1,
          is.na(a$consensus_matrix[1, 3]))
}
