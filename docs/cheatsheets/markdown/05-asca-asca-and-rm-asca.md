# 05. ASCA, ASCA+ and RM-ASCA+

Decompose multivariate responses according to an explicit experimental model.

## 01  Define the effects

ASCA combines ANOVA effect matrices with PCA. Use the classical engine for orthogonal fixed effects; ASCA+ for compatible nonorthogonal models. Type I sums depend on term order; type III compares adjusted hypotheses. Nonorthogonal effect percentages need not sum to 100%.

```r
library(pcaLab)
m <- expand.grid(A=factor(1:2),
  B=factor(1:2), rep=1:3)
Y <- cbind(y=2*as.numeric(m$A)+m$rep,
  z=as.numeric(m$B)+m$rep^2)
f <- pca_asca(Y, ~ A*B, m, ncomp=2)
f$effect_table
```

## 02  Unbalanced data

Inspect rank and estimability before interpreting an adjusted effect. Do not normalize nonadditive hypothesis sums to force a total of 100%.

```r
k <- seq_len(nrow(m))[-1]
a <- pca_asca(Y[k,], ~ A*B, m[k,],
  engine="asca_plus")
a$hypothesis_table
```

## 03  Effect and augmented scores

Project the effect plus the explicitly chosen reference matrix into the same effect axes. This describes dispersion and is not a confidence region. Unvalidated or nonsignificant effects require an exploratory flag.

```r
pca_asca_scores(f, "A", exploratory=TRUE)
```

## 04  Inference and repeated measures

Residual permutations are approximate and require exchangeability; block restriction is not sufficient for every effect. Current RM-ASCA+ is descriptive with random intercepts. Do not report mixed-model permutation significance. Examine residuals, rank and sensitivity to the model. Calibrate error rates before scientific inference.

```r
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
```

**Read next:** v07, v16, v19. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
