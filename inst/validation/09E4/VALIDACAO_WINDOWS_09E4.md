# Validação local no Windows 11 | 09E.4

1. Extraia o ZIP e abra `atlas/index.html` e `atlas/pcaLab_scientific_atlas.pdf`. Confira busca por `G03`, `Ovalles`, `v32` e `pca_plot_3d`; confira os marcadores do PDF e o vínculo com os SVG.
2. Compare os hashes das figuras com `atlas/figure_inventory_09E4.csv`. Em PowerShell, use `Get-FileHash -Algorithm SHA256` para cada SVG dentro de `evidence/vignettes`.
3. Leia `REPRODUCING.md`. Em uma cópia descartável, execute os geradores Python R02–R10 com as dependências apropriadas. Registre versões e divergências, sem exigir hashes idênticos para arquivos recém-renderizados. As sete figuras 09B permanecem referências congeladas.
4. Instale a versão candidata em biblioteca separada. Execute as receitas Rmd por blocos, conforme pré-requisitos, com `packageVersion("pcaLab")`, `sessionInfo()` e registro dos resultados. Avalie os gráficos das funções relacionadas, sem pressupor igualdade numérica automática com as referências independentes.
5. Abra o HTML 3D arquivado em um navegador com WebGL habilitado. Confira eixos, legendas, rotação e representação estática de segurança.
6. Valide exportação para PDF, SVG e PNG, legibilidade das fontes, unidades, escalas, proporções, denominadores e elegibilidade de reamostragens. Registre falhas ou incompatibilidades.
7. Execute a validação cumulativa de 10A, incluindo testes, exemplos, vinhetas, benchmarks e R CMD check. O TAR.GZ desta fase é snapshot de desenvolvimento, não pacote gerado pelo R CMD build.
