# pcaLab | Integrated collection (09B-R11)

Version: 0.8.0.9018 (development source snapshot; not an R-built release).

1. Extract the whole ZIP into a new directory. Open `html/index.html` in a modern browser. All 40 reading editions embed their figures and use MathML. The index, API catalogue, figure catalogue and solved exercises have local links. Do not move individual pages away from the collection if you need navigation.
2. `Rmd/`: original sources with relative figure and bibliography assets; `md/`: editable reading editions. `scripts/`: source-order R excerpts, not validated run-all scripts. Read the vignette and execute individual blocks in context. Setup chunks are commented out in the extracted scripts. Some examples need optional engines or interactive use.
3. `references/`: integrated BibTeX and CSL JSON, original bibliographies, alias map, inherited verification ledgers. Explicit keys and DOI links were matched locally, not verified against publishers anew.
4. `data/`: registry of 12 synthetic fixtures, dictionary and checksums. `evidence/`: independent numerical and graphical evidence, generation scripts, historical validation ledgers, and benchmark protocols from earlier phases. Nothing in this bundle asserts new R execution.
5. `qa/`: automated link and image audit, browser loading checks, preview screenshots, source changes and remaining tasks. `RELATORIO_R11.md` and `VALIDACAO_WINDOWS_R11.md` explain the scope and next actions.

The 3D demonstration was inherited from R10. WebGL is not certified here. The original R10 text and historical version statements in the sources have not been silently changed. The package site's other pkgdown pages remain historical until 09E.
