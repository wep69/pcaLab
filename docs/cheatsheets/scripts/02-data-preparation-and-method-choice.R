# pcaLab 0.8.0.9022 | 09E.3
# Data preparation and method choice
# Illustrative code; not executed in R in this environment.

# 01  Audit the input
library(pcaLab)
X <- iris[, 1:4]
pca_doctor(X)
p <- pca_preprocess(X, scale = "uv")
p$audit

# 02  Make preprocessing explicit
x <- X; x[1, 1] <- NA_real_
pca_preprocess(x, transform = "log1p",
  scale = TRUE, na_action = "omit")$audit

# 03  Select a method
subset(pca_capabilities(), available)
f <- pca_fit(X, method = "classical",
  scale = TRUE, ncomp = 2)
w <- pca_fit(X, method = "weighted",
  weights = seq_len(nrow(X)), ncomp = 2)
