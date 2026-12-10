# Reproducing and interpreting the atlas

The full source snapshot is the authoritative package. This ZIP contains the unchanged 225 SVG files, original independent Python generators for R02–R10, selected numerical evidence and the chapter R recipes and Rmd sources. The legacy seven 09B SVG files have no figure-specific generator located; they are retained as archived references. The 40 conceptual infographics are not part of this atlas.

Extract to a new directory. The `atlas/index.html` includes all images inline. Evidence links point to `evidence/`. Do not run historical generators against the only copy of the package: some write into the source tree. Use a disposable copy of the package or of the evidence tree (including a `vignettes` directory). Install the dependencies required by each generator (NumPy, pandas, SciPy, scikit-learn, Matplotlib, Plotly, as applicable). The exact output hash can differ with library versions and rendering metadata.

For R02, R03, R05–R10 use the generator path recorded in the inventory, followed by the package root and a scratch output directory. R04 instead expects `inst/validation/editorial09BR01` as its first argument. R05 writes SVGs under `vignettes/figuresR05` within the supplied root, so use a copy. Other dependencies are read from the recorded datasets and benchmark directories. These commands are documented from the source; the generators were not rerun in 09E.4.

Example (from the extracted ZIP, PowerShell or shell with Python):

```text
python evidence/inst/validation/editorial09BR09/build_reference.py evidence scratch_R09
python evidence/inst/validation/editorial09BR04/build_reference_figures.py evidence/inst/validation/editorial09BR01 scratch_R04
```

R recipes: install the candidate package in a separate library, then review the relevant Rmd prose and run individual chunks. The extracted R files are historical chapter recipes, not a validated run-all program; optional dependencies and interactive examples may need manual handling. Related public API names in the atlas are thematic navigation aids. Native R output is not assumed numerically identical to the independent Python reference. Inspect labels, units, geometry, eligibility, denominators and uncertainty before using any plot in a paper.

The archived interactive HTML is in `evidence/inst/validation/editorial09BR10/interactive/frozen_scores_3d.html`. It requires browser WebGL for interactive 3D.
