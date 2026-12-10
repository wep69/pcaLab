# pcaLab 0.8.0.9022 | 09E.3
# PCA foundations
# Illustrative code; not executed in R in this environment.

# 01  Geometry
library(pcaLab)
X <- iris[, 1:4]
f <- pca_fit(X, scale = TRUE, ncomp = 3)
summary(f)

# 02  Select the geometry
g <- pca_fit(X, scale = FALSE, ncomp = 3)
summary(g)

# 03  Interpret and reconstruct
pca_variable_metrics(f, 1:2)$axis
r <- pca_reconstruct(f, ncomp = 2)
head(r)
