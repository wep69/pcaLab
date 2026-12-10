# Report optional engine capabilities

Report optional engine capabilities

## Usage

``` r
pca_capabilities()
```

## Value

A data frame describing engines and whether their optional backend is
installed.

## Examples

``` r
pca_capabilities()

# Find engines with installed backends.
subset(pca_capabilities(), available)
# Identify the optional backends needed for unavailable engines.
subset(pca_capabilities(), !available, select = c(method, backend))

# Select an available engine before dispatching an analysis.
caps <- pca_capabilities()
if (any(caps$method == "classical" & caps$available)) {
  pca_fit(iris[, 1:4], method = "classical", ncomp = 2)
}
```
