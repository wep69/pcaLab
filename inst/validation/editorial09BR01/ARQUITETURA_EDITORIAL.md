# pcaLab: arquitetura editorial 09B-R01

Versão de desenvolvimento 0.8.0.9005. Base: snapshot 09D (0.8.0.9004).

## Escopo e critérios de contagem

Esta etapa define e prepara a revisão, não reescreve os 40 capítulos. Preservar nomes, IDs, links pkgdown, 40 SVG e sete figuras científicas anteriores. O texto será integralmente em inglês. A integradora terá meta de 12.000 palavras, com tolerância editorial de 5%; cada capítulo específico terá 50%–60% da extensão narrativa efetiva da integradora. As metas absolutas de 6.000–7.200 palavras pressupõem uma integradora de exatamente 12.000 palavras; prevalece a proporção recalculada. Contar palavras após retirar YAML, blocos de código, bibliografia, legendas e tabelas de referência, aplicando a mesma regra a todos os capítulos. A contagem legada no inventário não é necessariamente diretamente comparável. Evitar preenchimento artificial.

## Sequência da integradora

| Parte | Conteúdo | Palavras indicativas |
|---|---|---:|
| I | Scientific motivation | 600 |
| II | Geometry and projection | 900 |
| III | Covariance, eigenproblems, SVD and reconstruction | 1200 |
| IV | Preprocessing and model choice | 800 |
| V | Retention, inference and diagnostics | 1000 |
| VI | Experimental PCA and distinct estimands | 1600 |
| VII | Variable metrics | 900 |
| VIII | Ovalles–Collins | 1000 |
| IX | Design-aware bootstrap and subspaces | 1200 |
| X | Clustering | 900 |
| XI | Scientific graphics | 600 |
| XII | Applications, reports and benchmarks | 700 |
| XIII | Five integrated workflows | 600 |

The integrated chapter connects G02/G03 experimental levels and model-adjusted profiles; G07 variable screening; G09 cluster evaluation; G11 eigenspace instability; and scientific reporting. Each specialized chapter contains an explicit estimand, an accessible numerical example, at least three contrasting case studies, assumptions, diagnostics, five exercises with solutions, reproducible R code, a relevant SVG and a reference list. `CHAPTER_BLUEPRINTS.md` specifies the chapter-level scientific question, cases, proposed figures, datasets and acceptance check. `CHAPTER_TEMPLATE.Rmd` is a scaffold only, not an additional vignette.

## Scientific safeguards

1. Classical centered PCA: separate unit eigenvectors, score covariance, correlation loadings and contributions. For correlation PCA, use the strict original OC inequality |v_jh| > c/sqrt(lambda_h), c=0.50, with c=0.50–0.70 identified as the package's sensitivity extension. No significance or causal interpretation. The supplied 1988 paper establishes the threshold in Eq. 2; the implementation uses absolute coefficients to preserve sign invariance. The paper also discusses collinearity and additional analyses, not just screening.
2. Means, weighted means, adjusted means and individuals define different active profiles and estimands; projected repetitions do not alter the reference fit. Check rank, weights, estimability and missing treatment-by-block cells. Do not call adjustment causal without design evidence.
3. ASCA: distinguish balanced orthogonal factorization from unbalanced, model-dependent contrasts. Explain design and permutation assumptions before providing examples; unsupported schemes must not be represented as implemented.
4. Bootstrap: define sampling unit, target and exchangeability; report attempted/valid/eligible draws, conditional intervals, emission and coverage separately. Near ties require subspace summaries; Procrustes rotation does not preserve individual eigendirections. Cite correction to Fisher et al. before relying on it.
5. Clustering: partition labels are arbitrary; fuzzy membership and mixture posterior probabilities are not the same; noise is not a regular cluster; pairwise consensus uses jointly eligible support. A stable cluster is not necessarily a biological class.
6. Nonlinear, sparse, generalized and probabilistic models have distinct objectives; do not transfer ordinary PCA contribution identities without checking contracts.
7. Figures: use matching scales, labels, accessible palettes, explicit data provenance, alt text, and meaningful diagnostics. For 3D use informative positive axes, distinguish display-scaled vectors from correlation loadings. Separate independent numeric references, conceptual diagrams and R-generated figures.

## Shared teaching data

`dataset_registry.csv` and `variable_dictionary.csv` describe 12 synthetic datasets. Five are reuses of 09A fixtures; seven are newly generated deterministic synthetic data. Never describe these as field trial observations. V1–V4 and high-dimensional generic variables have no agronomic measurement units. G07 yield is supplementary. G06 repeated yield is only a synthetic proxy; do not interpret it as harvested yield at every date. The provided block and whole-plot labels describe the simulated data structure, not a certified randomization procedure. G03 is a subset of G02 with intentionally missing plots. Variant datasets may be derived from canonical data, but transformations and row removals must be explicit and versioned. The new Python generator is a reproducibility artifact, not an R package estimator.

## Bibliography and claims

`REFERENCES_R01.bib` is the working source registry; not every candidate will be cited in every chapter. `reference_ledger.csv` records source links, evidence type, and incomplete metadata. The final chapter bibliography must include only used citations, with every in-text key resolved. The metadata audit is not a full systematic review; further references specific to optional methods, mixed models and design-aware resampling must be verified in the relevant writing phases. Do not claim novelty from an absence of evidence. Preserve both historical methods and contemporary caveats. 

## Execution modes and editorial workflow

- Reading edition: Rmd with chunks explicitly unevaluated; HTML previews may be converted via Pandoc with equations and local SVG embedded; no fictitious output.
- Validation edition: local R executes documented recipes from clean sessions with registered data, optional dependencies, seeds and failure ledgers. Separate manual interactive tasks and heavy benchmarks. Full knitr/pkgdown and package checks are deferred to phase 10; local results can be integrated sooner if available.
- Each R02–R10 subphase must deliver changed Rmd, extracted scripts, actual word counts, a citation/figure inventory, static check, and a cumulative snapshot. Update the chapter's execution status and exact version when rewritten. R11 reconciles the shared examples, references, cross-links, exercises and figures; R12 audits scientific accuracy and editorial gates. No metadata-only claim of completed writing.
- Prioritize chapter-specific derivations, cases and diagnostics over boilerplate. Use five exercises per chapter with separate answers; plans and scaffolds do not count as completed exercises.
- Figures target 20–30 for the integrator and 5–8 per specialized chapter, independent of the existing infographic. Actual outputs only count when produced and inspected.

## Phase gates

See `acceptance_gates.csv` for 15 criteria, including human scientific review and R runtime checks. The current audit checks architecture and artifacts, not the future gates. No R runtime was available. The current stage does not certify the previous 357 manual calls or 40 existing vignettes. The next stage is R02, the full rewrite of the integrative chapter.
