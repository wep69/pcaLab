# pcaLab 0.8.0.9022 | 09E.3
# Dimension selection and diagnostics
# Illustrative code; not executed in R in this environment.

# 01  Compare retention rules
library(pcaLab)
X <- iris[, 1:4]
f <- pca_fit(X, scale = TRUE)
s <- pca_ncomp(f, methods = c("scree",
  "cumulative", "broken_stick"))
s$recommendations
s$consensus

# 02  Independent reference checks
pca_parallel(X, nperm = 49, null = "normal",
  seed = 1)$k
pca_cv(X, kmax = 3, repeats = 5,
  seed = 1)$table

# 03  Inspect residual geometry
g <- pca_fit(X, scale = TRUE, ncomp = 2)
head(pca_diagnose(g))
r <- pca_reconstruct(g, 2, FALSE)
sqrt(mean((g$processed_data - r)^2))

# 04  Permutation inference
t <- pca_test(f, nperm = 49, seed = 1)
t$global
t$axes
