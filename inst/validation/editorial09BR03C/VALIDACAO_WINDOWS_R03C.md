# Validação local no Windows 11

1. Instalar R e, quando necessário, a versão correspondente do Rtools. Abrir PowerShell em uma pasta de trabalho sem espaços problemáticos, com acesso de escrita. Confirmar `Rscript --version` e `R --version`.
2. Extrair `pcaLab_0.8.0.9008_source_09B-R03C.tar.gz` com `tar -xzf pcaLab_0.8.0.9008_source_09B-R03C.tar.gz`. O arquivo é snapshot, não produto de R CMD build.
3. Instalar dependências declaradas no DESCRIPTION, por exemplo, no R: `install.packages("remotes")`; `remotes::install_deps("pcaLab", dependencies=TRUE)`. Dependências Bioconductor e opcionais podem requerer instalação específica. Verificar avisos e falhas, sem omiti-los.
4. `R CMD INSTALL pcaLab` (no PowerShell, se necessário usar `R.exe CMD INSTALL pcaLab` para evitar alias). Confirmar `packageVersion("pcaLab")`.
5. Executar `Rscript validar_R03C.R` no diretório da documentação extraída. Esse script analisa sintaticamente os cinco scripts integrais e executa apenas os complementos de base R, confrontando as métricas determinísticas do CSV. O experimento de permutação em R usa outro RNG, portanto não exige quantis idênticos ao Python.
6. Executar separadamente os testes anteriores e o `validar_R03.R` da R03. Os scripts integrais estão em `scripts/` e no pacote instalado em `system.file("validation", "editorial09BR03C", package="pcaLab")`. Executar por arquivo, em sessões isoladas, registrar avisos e falhas. O setup das vinhetas mantém os chunks com eval=FALSE; executar os scripts explicitamente, não confundir a prévia de leitura com resultados do knitr.
7. Para validação documental, abrir `html/index.html` após extrair a coleção ZIP e verificar equações, figuras e navegação. Para renderização oficial, instalar rmarkdown/knitr/Pandoc e executar `rmarkdown::render()` sobre as fontes do pacote, em uma sessão limpa. Para testes do pacote, executar `R CMD build pcaLab` seguido de `R CMD check --as-cran pcaLab_0.8.0.9008.tar.gz` e conservar os logs.
8. Arquivar resultados, versão de R, `sessionInfo()`, sistema, dependências e falhas. A aceitação editorial das cinco vinhetas não equivale a validação computacional do pacote.

Opcional: com Python, NumPy, pandas e SciPy instalados, executar `python reference.py pcaLab/inst/validation/editorial09BR01 .` para reproduzir as 33 referências adicionais.
