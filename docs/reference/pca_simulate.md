# Simulate PCA data with known latent structure and optional contamination

Simulate PCA data with known latent structure and optional contamination

## Usage

``` r
pca_simulate(
  n = 200L,
  p = 10L,
  rank = 3L,
  eigenvalues = NULL,
  noise = 0.3,
  casewise = 0,
  cellwise = 0,
  nonlinear = FALSE,
  seed = 1L
)
```

## Arguments

- n:

  Number of observations.

- p:

  Number of variables.

- rank:

  Latent rank.

- eigenvalues:

  Latent signal variances.

- noise:

  Standard deviation of isotropic noise.

- casewise:

  Fraction of rows contaminated.

- cellwise:

  Fraction of individual cells contaminated.

- nonlinear:

  If TRUE, append a curved relationship to the first variables.

- seed:

  Random seed.

## Value

List with observed data and known truth.

## Examples

``` r
s <- pca_simulate(n = 150, p = 8, rank = 3,
                   eigenvalues = c(6, 4, 2), noise = 0.2, seed = 1)
dim(s$data)
s$eigenvalues
# recover the planted subspace with classical PCA
fit <- pca_fit(s$data, scale = FALSE)
fit$eigenvalues[1:3]

# Inject casewise contamination for sensitivity analysis.
a <- pca_simulate(n = 80, p = 6, rank = 2, casewise = 0.05, seed = 7)
summary(a$data)
# Increase residual noise while keeping a low-dimensional signal.
b <- pca_simulate(n = 80, p = 6, rank = 2, noise = 1, seed = 7)
dim(b$data)
```
