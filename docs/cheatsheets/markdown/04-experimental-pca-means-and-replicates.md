# 04. Experimental PCA: means and replicates

Keep the analysis unit, design and projection geometry explicit.

## 01  Define the experiment

A plot, a treatment mean and an adjusted mean are different units of analysis. Specify observation IDs, treatment, blocks and repeated units. Never infer independence from the number of rows.

```r
library(pcaLab)
e <- pca_example_agronomy(seed = 12)
md <- transform(e$metadata,
  observation_id = rownames(e$data))
d <- pca_data(e$data, metadata = md)
g <- pca_design(d, "treatment", block = "block",
  design = "RCBD")
pca_design_audit(g)
```

## 02  Choose the active rows

Individual PCA represents total observed variation. Mean PCA describes variation among profiles. Weighted means alter aggregation weights, not necessarily PCA weights. Report the actual active row count.

```r
i <- pca_experiment(d, g, level = "individual",
  ncomp = 2)
m <- pca_experiment(d, g, level = "means",
  ncomp = 2)
```

## 03  Adjust and project

Use an explicit estimable model for adjusted means. Model block effects and declare repeated units. The current mixed-model adjustment is limited to random intercepts. Marginal SEs are not PCA uncertainty.

```r
if (requireNamespace("emmeans", quietly=TRUE)) {
  a <- pca_experiment(d, g, level="adjusted_means",
    formula=~ treatment + block, ncomp=2)
}
head(pca_project_replicates(m)$observations)
```

## 04  Compare, not conflate

Fit geometry stays fixed during supplementary projection. A projected raw mean can differ from the mean of projected rows after nonlinear transformations. Compare subspaces using common original observations, not raw explained variance percentages.

```r
pca_compare_levels(list(individual=i, means=m))
if (requireNamespace("ggplot2", quietly=TRUE))
  pca_plot_experiment(m, view="combined",
    links=TRUE, labels="profiles")
```

**Read next:** v12–v15, v17, v32. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
