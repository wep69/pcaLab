# pcaLab 0.9.0 candidate: CRAN and scientific release checklist

This is a pending-work register, not a certification. Static editorial
checks are documented separately in the 09E9 audit. The package is not
authorized for release or submission. Follow LOCAL_VALIDATION.md.

| Gate | Acceptance evidence | State |
|----|----|----|
| 1 Scope | Accurate capability/limitation matrix; distinct exploratory and inferential estimands | Partial |
| 2 Ecosystem | Current comparator packages and literature; gaps and novelty verified | Partial |
| 3 Architecture | Source inspection, dependency isolation, fit schema, reproducibility | Partial |
| 4 API | 117 exports, 14 S3 registrations, 118 Rd; native documentation and signatures | Static only |
| 5 Implementation | Native installation; core and optional engines; Shiny/3D | Not run |
| 6 Mathematics/statistics | Differential tests, degeneracy and geometry, experimental designs, inference calibration | Partial, independent references only |
| 7 Tests | Native testthat, examples, stress tests, warnings/skips, regression tests | Not run |
| 8 Tutorials | 40 vignettes, 200 solutions, 265 SVG; native build and recipe checks | Static only |
| 9 Literature | 39 consolidated references, metadata and citation alignment fully verified | Partial |
| 10 Dependencies | Clean/minimal/full libraries, actual availability, compatible versions, optional guards | Static only |
| 11 Manual | All public help, 382 calls; Rd2pdf, example execution and contrast verification | Static only |
| 12 Runtime | Full R CMD build/check, platform checks, package size, performance | Not run |
| 13 Artifacts | Snapshot and documentation hashes, native build, licenses, frozen reproducibility | Partial |
| 14 Final audit | Evidence-backed approval, no critical unresolved issues, release tag | Not run |

## Submission-specific checks

- [ ] Confirm maintainer email, ORCID, author roles, title, description,
  GPL-3 and any third-party notices; confirm repository and bug-report
  URLs before adding them to DESCRIPTION. No author metadata was
  inferred or changed by 09E9.
- [ ] Review description against current functionality and remove claims
  not demonstrated. Validate package name availability and any prior
  CRAN history.
- [ ] Review every `Imports` and `Suggests`; confirm R \>=4.2.0
  compatibility and actual backend versions; check Bioconductor
  installation and all optional guards. The lexical scan cannot discover
  all dynamic dependencies.
- [ ] Review all remaining references (31 not externally verified during
  R12), plus citation-to-entry mapping, mathematical derivations and
  exercises. Review seven historical figures without located specific
  generators.
- [ ] Verify statistical claims: rank/geometry, identifiability,
  weighted covariance, missingness, transformations, means/repetitions,
  adjusted means and ASCA/RM-ASCA+ scope, correct exchangeability,
  bootstrap eligibility and intervals, OC strict cutoff sensitivity,
  cluster noise and consensus denominators.
- [ ] Calibrate type-I error/power/coverage in an expanded simulation;
  record MCSE, conditional emission, failures, performance and memory.
  Do not claim full calibration from historical pilots.
- [ ] Review native `roxygen2` output and all Rd links; exercise
  examples including guarded and manual workflows. Confirm 40 vignettes
  render and examples are evaluated where intended. Verify WebGL and
  interactive controls separately.
- [ ] Inspect built archive for unnecessary files, duplicated research
  evidence, size and binary artifacts; CRAN generally expects small
  packages and justification for large submissions. `docs` is excluded
  by .Rbuildignore; the substantial `inst/validation` research archive
  still needs a size decision. Preserve companion evidence outside any
  lean distribution; test after any exclusions.
- [ ] Audit writes (tempdir or user-authorized path), network behavior,
  CPU/parallel workers, test runtime, stdout, RNG and session changes.
  Verify no hidden credentials or personal research data in distributed
  materials.
- [ ] Achieve clean full `R CMD check --as-cran` and review all NOTEs;
  repeat on supported Windows/Linux/macOS, R-release/devel and minimum R
  where feasible. Use win-builder / R-hub as appropriate, with explicit
  authorization for uploads.
- [ ] Confirm all package files, native tarball checksum, NEWS, release
  metadata, license, CRAN comments, citation and maintainer approval.
  Submit only the exact approved R-built release (planned 1.0.0, not
  unvalidated 0.9.0 snapshot).

Official policy and checklist (checked 2026-12-04):
<https://cran.r-project.org/web/packages/policies.html> and
<https://cran.r-project.org/web/packages/submission_checklist.html>.
Recheck at actual submission.
