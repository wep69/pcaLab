# 09. Ovalles–Collins selection criterion

Apply a magnitude rule, evaluate sensitivity, then quantify bootstrap stability.

## 01  Original rule and extension

For classical correlation PCA, select when |vⱼₖ| > c/√λₖ, equivalently |rⱼₖ| > c. The original c = 0.50; pcaLab extends it to 0.70. Equality is not selected. Only positive eligible eigenvalues permit interpretation. This is not a statistical test.

```r
library(pcaLab)
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
o <- pca_ovalles_collins(f, 1:2, cutoff=.50)
o$axis
pca_ovalles_collins(f, 1:2, cutoff=.70)$axis
```

## 02  Sensitivity

With a fixed PCA, the selected set cannot grow as c increases. Grid persistence is not a bootstrap probability. Compare the same components and units.

```r
s <- pca_oc_sensitivity(f, 1:2, step=.01)
s$axis
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_oc(f,"trajectory")
```

## 03  Recalculate within each draw

Re-estimate λ and coefficients for each draw. Selection frequency uses only eligible draws for the specific variable/component; failed or ineligible draws are not nonselections. Check both frequency and support.

```r
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),
  nboot=199, seed=7)
a <- pca_boot_align(b)
z <- pca_boot_oc(a, cutoffs=c(.50,.60,.70))
z$axis
if (requireNamespace("ggplot2", quietly=TRUE)) {
  pca_plot_oc(z,"frequency")
  pca_plot_oc(z,"eligibility")
}
```

## 04  Report decisions

Report cutoff, component, eigenvalue, sign, margin, number of eligible draws and stability warning. Bootstrap frequency is not a posterior probability or a p-value. The original source is Ovalles & Collins (1988), SSSAJ 52:1430–1435; see the package bibliography for details.

**Read next:** v21, v26, v35. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
