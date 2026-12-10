# Export a PCA table

Export a PCA table

## Usage

``` r
pca_export_table(table, filename, digits = 4L)
```

## Arguments

- table:

  A data frame, or an object returned by
  `pca_table(..., format="data.frame")`.

- filename:

  Destination. Supported extensions are csv, tsv, md, tex, xlsx, html,
  and docx.

- digits:

  Numeric display precision for text formats.

## Value

The output path invisibly.

## Examples

``` r
fit <- pca_fit(iris[, 1:4], center = TRUE, scale = TRUE, ncomp = 3)
f <- tempfile(fileext = ".csv")
pca_export_table(pca_table(fit, type = "eigenvalues"), f)
utils::read.csv(f)

# Tab-separated scores for downstream analysis.
f <- tempfile(fileext = ".tsv")
pca_export_table(pca_table(fit, "scores"), f)
head(utils::read.delim(f)); unlink(f)
# Markdown summary with controlled display precision.
f <- tempfile(fileext = ".md")
pca_export_table(pca_table(fit, "eigenvalues"), f, digits = 3)
head(readLines(f)); unlink(f)
```
