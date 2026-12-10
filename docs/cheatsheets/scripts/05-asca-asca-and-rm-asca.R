# pcaLab 0.8.0.9022 | 09E.3
# ASCA, ASCA+ and RM-ASCA+
# Illustrative code; not executed in R in this environment.

# 01  Define the effects
library(pcaLab)
m <- expand.grid(A=factor(1:2),
  B=factor(1:2), rep=1:3)
Y <- cbind(y=2*as.numeric(m$A)+m$rep,
  z=as.numeric(m$B)+m$rep^2)
f <- pca_asca(Y, ~ A*B, m, ncomp=2)
f$effect_table

# 02  Unbalanced data
k <- seq_len(nrow(m))[-1]
a <- pca_asca(Y[k,], ~ A*B, m[k,],
  engine="asca_plus")
a$hypothesis_table

# 03  Effect and augmented scores
pca_asca_scores(f, "A", exploratory=TRUE)

# 04  Inference and repeated measures
# Demonstration only: exchangeability must be justified.
m <- expand.grid(trt=factor(1:3),
  block=factor(1:4))
set.seed(8)
Y <- cbind(y=as.numeric(m$trt)+rnorm(12),
  z=rnorm(12))
f <- pca_asca(Y, ~trt+block, m, nperm=19,
  seed=3, permutation_blocks="block",
  exchangeable=TRUE)
f$hypothesis_table
