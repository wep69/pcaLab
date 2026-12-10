## Submission to CRAN — pcaLab 0.9.3

**Date:** 2026-12-10
**Version:** 0.9.3
**Package:** pcaLab (new submission)

---

## Summary

First submission of `pcaLab`, an R framework for teaching, fitting, validating,
interpreting, comparing, and reporting principal component analysis and its
advanced variants (robust, sparse, kernel, generalized, compositional,
functional, dynamic, multilevel, multiblock, randomized, streaming).

## Test environments

* Local: Windows 11 Enterprise (build 26300), R 4.6.1 (2026-06-24 ucrt),
  x86_64-w64-mingw32, Rtools45, MiKTeX, Pandoc.
* `R CMD check --as-cran`: **0 ERROR, 0 WARNING, 2 NOTEs** (see below).
* Additional local validation: 1645 unit tests (0 failures, 3 explicit
  opt-in skips), 117/117 documented example topics, native vignette build,
  native pkgdown site (244 pages), benchmark suite, and an expanded Monte
  Carlo calibration study (1000 replications per scenario) for inference and
  bootstrap coverage.
* win-builder (R-devel and R-release) — results to be added.

## R CMD check results

```
Status: 2 NOTEs
```

### NOTE 1 — CRAN incoming feasibility

New submission. The check also reports three possibly misspelled words in
DESCRIPTION; all three are established technical terms:

* `NIPALS` — Nonlinear Iterative Partial Least Squares, the classical
  missing-data PCA algorithm (Wold, 1966).
* `cellwise` — cellwise (element-wise) contamination, as opposed to rowwise
  outliers; terminology of cellwise-robust PCA.
* `multiblock` — multiblock PCA, the consensus of several data blocks
  (Westerhuis, Kourti and MacGregor, 1998).

They are used deliberately and are standard in the chemometrics and
multivariate-analysis literature the package documents.

### NOTE 2 — Found assignments to the global environment

The flagged code is in `R/bootstrap-execution.R`:

```r
assign(".pcaLab_boot_context", context, envir = .GlobalEnv)
assign(".pcaLab_boot_task", get(task_name, envir = asNamespace("pcaLab"), inherits = FALSE), envir = .GlobalEnv)
```

This is deliberate and confined to PSOCK worker processes, not the user's
session. Cluster workers are separate R processes; the package runs with
`environment(fn) <- baseenv()`, so the worker body cannot see the calling
frame, and the context/task must be placed in the worker's global environment
to be executed. The objects are internal and named with the `.pcaLab_` prefix.
They never touch the interactive session, and the dispatch is tested
(`tests/testthat/test-bootstrap-execution.R`).

## Notes for the reviewer

* **Vignette code is illustrative by design.** All vignette chunks are
  declared `eval = FALSE`; the chapters state this explicitly in a "Code
  conventions" paragraph, and fragments that depend on objects defined in the
  surrounding text are individually labelled. The vignettes are teaching
  material, not a test suite; the executable behaviour is covered by 1645
  unit tests and 117 documented example topics that do run in `R CMD check`.
* **Bootstrap intervals are approximations.** This is stated in the
  documentation of `pca_boot_variable_metrics()` and `pca_boot_oc()`, with the
  measured calibration (conditional coverage 0.932–0.985 against a nominal
  0.95, 1000 replications per scenario) and is also returned in
  `settings$coverage_calibration`.
* **Optional engines.** `Suggests` includes several backends
  (`rospca`, `cellWise`, `sparsepca`, `logisticPCA`, `glmpca`, `mclust`,
  `e1071`, `dbscan`, `emmeans`, `lme4`, `shiny`, `plotly`, `tourr`, ...).
  The package degrades gracefully when they are absent and reports the
  available engines through `pca_capabilities()`. Examples and tests guard
  optional backends with `requireNamespace()`.
* **Bibliographic URL.** One entry previously carried a proceedings URL that
  now redirects (HTTP 301); the address was removed rather than replaced with
  an unverified one.
* **Package size.** The source tarball is about 6.2 MB and the installed size
  about 18.5 MB, of which 14.4 MB is the built vignette library (`doc`). The
  distribution excludes the historical research archive used in local
  validation.

## Downstream dependencies

None. This is a new submission; the package has no CRAN reverse dependencies.
