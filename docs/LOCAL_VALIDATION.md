# pcaLab 0.9.0: local validation protocol (10A)

**Status:** 0.9.0 is a candidate for local validation, not a certified
release. The source snapshot has not been built, installed or checked
with R. Historical reading editions contain unevaluated recipes and
independent numerical references, not native R results. Keep the
original archive and its SHA-256 unchanged. Record any fixes in a new
snapshot and rerun the relevant gates.

## 1. Set up Windows 11

Install the current R release
(<https://cran.r-project.org/bin/windows/base/>), matching Rtools
(<https://cran.r-project.org/bin/windows/Rtools/>), and Pandoc (for
example, via RStudio or standalone). For the native PDF reference
manual, install a TeX distribution. Use a short writable directory
outside OneDrive, e.g. `C:\pcalab`; avoid editing files in the original
extraction. Use a clean R library. In PowerShell, set the actual
installed R path (the example below uses the directory returned by your
R installation, not a guessed version):

``` powershell
$Work = 'C:\pcalab'
New-Item -ItemType Directory -Force $Work | Out-Null
Set-Location $Work
# Copy the downloaded source snapshot and SHA256SUMS.txt here.
Get-FileHash .\pcaLab_0.9.0_candidate_source.tar.gz -Algorithm SHA256
# Compare the hash with SHA256SUMS.txt before extracting.
tar -xzf .\pcaLab_0.9.0_candidate_source.tar.gz
$Src = (Resolve-Path .\pcaLab).Path
$Rhome = Read-Host 'Enter full path to R installation (R.home() in R)'
$R = Join-Path $Rhome 'bin\R.exe'
$RS = Join-Path $Rhome 'bin\Rscript.exe'
if (!(Test-Path $R) -or !(Test-Path $RS)) { throw 'Incorrect R path' }
$env:R_LIBS_USER = Join-Path $Work 'library'
New-Item -ItemType Directory -Force $env:R_LIBS_USER | Out-Null
& $RS --version
& $RS --vanilla -e 'print(R.version.string); print(.libPaths()); print(Sys.info()); print(extSoftVersion())'
```

Ensure the clean library is selected in all later processes, including
workers. For each command, record stdout/stderr and `$LASTEXITCODE`; do
not advance past a failure. In the examples below, `Tee-Object` retains
logs; check `$LASTEXITCODE` immediately afterwards. Do not suppress
unexpected warnings. Use a new results directory on each rerun.

## 2. Dependencies and preflight

``` powershell
& $RS --vanilla -e 'install.packages(c("testthat","knitr","rmarkdown","pkgdown","roxygen2","devtools","yaml","ggplot2"),repos="https://cloud.r-project.org")'
& $RS --vanilla -e 'print(rmarkdown::pandoc_available()); print(Sys.which(c("make","pdflatex")))'
& $RS --vanilla "$Src/inst/validation/09E9/preflight_09E9.R" $Src .\preflight
```

Install optional engines listed in DESCRIPTION for the full validation.
For the core-only run, absence of optional packages is expected and must
be logged. Install CRAN Suggests individually as needed, recording
unavailable packages or incompatible versions; install `pcaMethods`
through BiocManager, not CRAN. FactoMineR and ade4 are optional
*external benchmark comparators*, not dependencies of pcaLab. Example in
R:

\
`src`` ``<-`` ``"C:/pcalab/pcaLab"`\
`d`` ``<-`` `[`read.dcf`](https://rdrr.io/r/base/dcf.html)`(`[`file.path`](https://rdrr.io/r/base/file.path.html)`(``src``, ``"DESCRIPTION"``)``)`\
`sp`` ``<-`` `[`trimws`](https://rdrr.io/r/base/trimws.html)`(`[`strsplit`](https://rdrr.io/r/base/strsplit.html)`(``d``[``1``, ``"Suggests"``]``, ``","``, fixed``=``TRUE``)``[[``1``]``]``)`\
`sp`` ``<-`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"\\s*\\(.*$"``, ``""``, ``sp``)`\
`for`` ``(``p`` ``in`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(``sp``, ``"pcaMethods"``)``)`` ``{`\
`  ``if`` ``(``!`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``p``, quietly``=``TRUE``)``)`\
`    `[`try`](https://rdrr.io/r/base/try.html)`(`[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``p``, repos``=``"https://cloud.r-project.org"``)``)`\
`}`\
`if`` ``(``!`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"BiocManager"``, quietly``=``TRUE``)``)`` `[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"BiocManager"``)`\
`BiocManager``::`[`install`](https://bioconductor.github.io/BiocManager/reference/install.html)`(``"pcaMethods"``, ask``=``FALSE``, update``=``FALSE``)`\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"FactoMineR"``, ``"ade4"``)``)`

Repeat preflight into a new directory. Check package versions, sources,
and optional dependency coverage. Install a minimal/core library and a
fully provisioned library separately if testing absence of dependencies.
Verify R \>= 4.2.0 as declared; testing only a current release does not
establish minimum-version compatibility.

## 3. Build and install

Run from `$Work`, not from the source root. First a diagnostic source
build without vignettes, then a full build in a separate directory. A
diagnostic build is not the final artifact.

``` powershell
New-Item -ItemType Directory -Force .\smoke | Out-Null
Push-Location .\smoke
& $R CMD build --no-build-vignettes $Src 2>&1 | Tee-Object build_smoke.log
if ($LASTEXITCODE -ne 0) { throw 'Build failed' }
& $R CMD INSTALL .\pcaLab_0.9.0.tar.gz 2>&1 | Tee-Object install_smoke.log
if ($LASTEXITCODE -ne 0) { throw 'Installation failed' }
Pop-Location
& $RS --vanilla -e 'library(pcaLab); stopifnot(as.character(packageVersion("pcaLab"))=="0.9.0"); print(pca_capabilities()); print(sessionInfo())'
```

## 4. Native unit tests and mathematical checks

``` powershell
& $RS --vanilla "$Src/inst/validation/09E9/validate_candidate_09E9.R" $Src .\native_results 2>&1 | Tee-Object native_results.log
if ($LASTEXITCODE -ne 0) { throw 'Native validation failed' }
```

This driver checks installed API and S3 registration, fit creation
metadata, old object compatibility, parses native sources/Rd and 40
extracted recipes, runs core/optional validation and testthat. Inspect
every skipped backend and warning. Compare SVD, eigenvalues,
reconstruction, weighted PCA, centered/scaled data, experimental means
and repetitions, adjusted means, ASCA decomposition, permutation
restrictions, variable contributions, OC, alignment, bootstrap
eligibility and clustering against independent references. A failed
check is a blocker, not a reason to lower tolerances arbitrarily.

## 5. Examples, vignettes and manual

``` powershell
& $RS --vanilla "$Src/inst/validation/09E9/validate_examples_09E9.R" $Src .\example_results 300
if ($LASTEXITCODE -ne 0) { throw 'Example failures' }
```

Review the per-topic logs, missing optional branches, manual-only
examples and any timeout. The 382 inventoried calls are not all
automatically evaluated. Execute flagged/manual branches on the
installed candidate, in a disposable working directory. Do not run
interactive launch examples unattended. Run the 12 cheatsheet recipes
(`docs/cheatsheets/scripts`) and 40 vignette scripts
(`inst/validation/editorial09BR11/scripts`) after reviewing
prerequisites, interactive calls, output paths and resource demands.
Scripts are sequential recipes; parsing is not execution. Do not blindly
enable every `eval=FALSE` chunk. For long or interactive examples use a
supervised R session and log results by chapter. Confirm the 200
exercises and their context, all 40 vignette sources and 265 original
SVGs.

Rebuild Rd with roxygen2 **in a disposable copy**; compare NAMESPACE and
Rd against the candidate. Investigate differences (including five added
S3 aliases), rather than overwriting the frozen source. Native
`R CMD Rd2pdf` requires TeX; the existing editorial PDF is not
equivalent to a native manual. Test
[`devtools::build_vignettes`](https://devtools.r-lib.org/reference/build_vignettes.html)
in a disposable copy if troubleshooting. The final full `R CMD build`
below must build the vignettes normally.

## 6. Benchmark and inference gates

Use `inst/validation/09E9/benchmark_09A_090.R` with the historical
reference tables; it is a version-adapted copy of the 09A pilot. Output
must be outside the source tree. Inspect each ledger entry, not just the
process exit code. Begin with geometry/parallel comparison only, then
run the coverage pilot:

``` powershell
& $RS --vanilla "$Src/inst/validation/09E9/benchmark_09A_090.R" "$Src/inst/validation/benchmark09A/reference" .\benchmark_smoke 0 19 '1,2' 1
& $RS --vanilla "$Src/inst/validation/09E9/benchmark_09A_090.R" "$Src/inst/validation/benchmark09A/reference" .\benchmark_pilot 120 199 '1,2,4' 3
```

Adjust workers to available RAM/cores. Verify deterministic
ledgers/partitions/geometry where promised, timings on equivalent
workloads and comparisons with prcomp, FactoMineR, ade4, pcaMethods
where available. The historical pilot is limited to M\<=120 and is not a
full calibration driver. For publication, implement and preregister a
distinct simulation study with \>=1000 independent Monte Carlo
replicates per scenario, B\>=999 where appropriate, additional seeds,
n/p regimes, missingness, contamination, block/repeated/heterogeneous
structures; quantify type-I error, power, conditional and unconditional
interval emission/coverage, interval widths, MCSE, selection stability,
failed draws, clustering agreement, external peak RSS and elapsed time.
Do not interpret OC frequencies as p-values. RM-ASCA+ is a limited
descriptive mixed-intercept implementation, not calibrated inference for
arbitrary covariance structures. vASCA and unsupported resampling
schemes are outside this release’s scope. Assess all actual advertised
capabilities before publication.

## 7. Graphics, Shiny and native site

In interactive R, exercise static and 3D scores/loadings, means versus
repetitions, bootstrap contributions, OC sensitivity, consensus
denominators/noise and export PDF/SVG/PNG. Compare published SVGs to
regenerated R figures as conceptual/quantitative references, not
pixel-identical outputs. Check high-DPI physical dimensions and no
clipping. Test both Shiny apps and teaching interface (inspect
[`pca_capabilities()`](https://wep69.github.io/pcaLab/reference/pca_capabilities.md)
and manual for launch functions), data import, invalid inputs, report
download, frozen analysis state, WebGL on local browser; do not expose
confidential data. Log screenshots and session information. Open
`docs/index.html` from the extracted source or use a local HTTP server.

``` powershell
& $RS --vanilla "$Src/inst/validation/09E9/build_pkgdown_090.R" $Src .\native_site
```

Repeat with `--examples` into another output directory after the
examples pass. This is a local reconstruction, not deployment. Check
links in the native site; the offline portal is a separate editorial
edition.

## 8. Full build/check (release gate)

``` powershell
New-Item -ItemType Directory -Force .\full | Out-Null
Push-Location .\full
& $R CMD build $Src 2>&1 | Tee-Object build_full.log
if ($LASTEXITCODE -ne 0) { throw 'Full build failed' }
& $R CMD check --as-cran .\pcaLab_0.9.0.tar.gz 2>&1 | Tee-Object check_full.log
if ($LASTEXITCODE -ne 0) { throw 'Check failed' }
Get-Content .\pcaLab.Rcheck\00check.log
Get-FileHash .\pcaLab_0.9.0.tar.gz -Algorithm SHA256
Pop-Location
```

Zero errors and warnings; inspect and justify every NOTE and skipped
capability. Do not use –no-vignettes, –no-examples or
`_R_CHECK_FORCE_SUGGESTS_=false` as release acceptance. A separate
diagnostic minimal-Suggests check may use the latter only if clearly
labelled. Review the built archive’s size and contents; this source
snapshot contains a large historical evidence tree under
`inst/validation`. Move non-runtime research artifacts to a separate
archive only after identifying dependencies and documenting a revised
build policy; do not remove evidence or examples to hide failures. CRAN
size concerns remain an open gate. The R-built tarball, not this
hand-packed snapshot, is the candidate for submission after all gates
pass.

## 9. Evidence, subsequent phases and approval

Keep preflight, native test output, logs, all per-topic examples,
installed dependency versions, sessionInfo, warnings/skip ledger,
benchmark outputs, images, browser notes, full `00check.log`, build log
and SHA-256 in a separate evidence directory. Mark each of the 14 gates
as pass / fail / partial / not run with evidence path and reviewer. Do
not mark 10A complete if any critical checks are unrun. 10B repeats on
Windows/Linux/macOS and supported R releases (including minimum R where
feasible); 10C reviews scientific and editorial gates; 10D freezes the
actual 1.0.0 build after approval. Never submit to CRAN or publish
without maintainer authorization.

Official references checked 2026-12-04:
<https://cran.r-project.org/web/packages/policies.html> ;
<https://cran.r-project.org/web/packages/submission_checklist.html> ;
<https://pkgdown.r-lib.org/reference/build_site.html> . Recheck policies
at submission time.
