# pcaLab 09E.5 | Windows 11

Use the exact source snapshot 0.8.0.9024. Extract the TAR.GZ into a new directory, e.g. `C:\pcaLab-dev\09E5\pcaLab`. Do not run the build on your only working copy. The offline site is already present under `docs/`, which is excluded from R CMD build to avoid shipping generated documentation and duplicated evidence in the installed package. The separate site ZIP is directly usable offline after extraction.

## 1. Offline preview

Extract the site ZIP, open `docs/index.html`, search for `pca_adjusted_means`, visit its help and print method aliases, return to the home page, open the 40 tutorials, exercises, manual, cheatsheets and atlas. Follow a figure evidence link to a Python generator or data file. Check the 3D widget with WebGL enabled. Do not interpret frozen reference figures as results of a newly executed R analysis.

## 2. Native site

Use a fresh R library. Install Rtools appropriate for your R version when compiled dependencies require it. Ensure Pandoc (for example via RStudio) is available to Rscript.

```r
install.packages(c("pkgdown", "rmarkdown", "knitr", "roxygen2", "testthat"))
# Install applicable Imports and Suggests of pcaLab, including optional engines required by examples.
rmarkdown::pandoc_available()
packageVersion("pkgdown")
```

In PowerShell, from a directory outside the source root:

```powershell
Rscript "C:\pcaLab-dev\09E5\pcaLab\inst\validation\09E5\build_pkgdown_09E5.R" "C:\pcaLab-dev\09E5\pcaLab" "C:\pcaLab-dev\site-native-09E5"
```

The output directory must not exist. The script builds a disposable copy, checks the 117 reference and 40 article page paths, and copies resources, evidence and the frozen reading editions. No publication, overwriting or GitHub operation occurs. If Rscript is not in PATH, use its full path with PowerShell's `&` operator. Capture the console log and package versions. On failure, inspect the reported scratch path and correct the cause before rebuilding to a new output directory. `--examples` can be appended to request execution of eligible reference examples; this is separate from scientific acceptance. Some vignette chunks deliberately have eval=FALSE; these are reading editions, not runtime evidence.

Inspect native navigation and search, missing assets, article bibliography, reference aliases, warnings and layout. Compare the five clustering print topics with their Rd sources; execute example checks from 09E.2. Do not run roxygen2 over the only source tree; test regeneration in a disposable copy and compare NAMESPACE/Rd to the curated files. Run R CMD build and R CMD check --as-cran during 10A, not as a substitute for these scientific and documentation checks.

Official configuration references consulted: https://pkgdown.r-lib.org/reference/build_site.html ; https://pkgdown.r-lib.org/reference/build_reference.html ; https://pkgdown.r-lib.org/articles/customise.html .
