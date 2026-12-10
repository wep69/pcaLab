# pcaLab 0.8.0.9022 | 09E.3
# Ovalles–Collins selection criterion
# Illustrative code; not executed in R in this environment.

# 01  Original rule and extension
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
o <- pca_ovalles_collins(f, 1:2, cutoff=.50)
o$axis
pca_ovalles_collins(f, 1:2, cutoff=.70)$axis

# 02  Sensitivity
s <- pca_oc_sensitivity(f, 1:2, step=.01)
s$axis
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_oc(f,"trajectory")

# 03  Recalculate within each draw
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),
  nboot=199, seed=7)
a <- pca_boot_align(b)
z <- pca_boot_oc(a, cutoffs=c(.50,.60,.70))
z$axis
if (requireNamespace("ggplot2", quietly=TRUE)) {
  pca_plot_oc(z,"frequency")
  pca_plot_oc(z,"eligibility")
}
