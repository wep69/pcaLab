# pcaLab 0.8.0.9015 | Validação local 09B-R08 (Windows 11)

## Escopo e preparação

O TAR.GZ entregue é um snapshot cumulativo do código-fonte, não o produto de R CMD build. As 25 figuras novas e as referências numéricas foram calculadas independentemente em Python. Não há resultados da execução do R neste ambiente. Os HTML são edições de leitura autocontidas, não saídas do motor knitr com os exemplos avaliados.

Instale R e Rtools compatíveis, Pandoc (por exemplo, via RStudio) e, preferencialmente, use uma biblioteca R exclusiva para esta versão. Extraia o TAR.GZ e defina o caminho para o diretório `pcaLab` que contém DESCRIPTION. No R local:

```r
root <- "C:/pcaLab_R08/pcaLab" # adaptar ao caminho real
install.packages(c("remotes", "testthat", "knitr", "rmarkdown", "cluster",
                   "dbscan", "mclust", "e1071", "emmeans", "lme4", "pkgdown"))
remotes::install_deps(root, dependencies = TRUE)
remotes::install_local(root, dependencies = FALSE, upgrade = "never")
stopifnot(as.character(packageVersion("pcaLab")) == "0.8.0.9015")
```

Verifique as dependências efetivamente declaradas no DESCRIPTION e as mensagens de instalação; não substitua silenciosamente um motor opcional por outro.

## Receitas novas

No PowerShell, com Rscript disponível no PATH (ou informe o caminho completo para Rscript.exe):

```powershell
$root = 'C:/pcaLab_R08/pcaLab'
$out = 'C:/pcaLab_R08/validation_R08'
Rscript "$root/inst/validation/editorial09BR08/validar_R08.R" "$root" "$out"
```

O script registra disponibilidade de dependências, parsing e código de saída de cada receita em processo separado, logs e sessionInfo. Com knitr instalado, extrai e verifica a sintaxe dos chunks das cinco vinhetas completas. Abra `new_recipes.csv`, `optional_dependencies.csv`, `vignette_parse.csv` e os logs; uma dependência ausente pode implicar bloco opcional não executado, mesmo com código de saída zero. Não considere isso aprovação científica. Rode novamente após instalar as dependências faltantes. Asserções exatas em exemplos pequenos devem passar; discrepâncias estocásticas entre Python e R não são automaticamente erros.

## Validação científica

- Compare Ward.D2 e as geometrias de entrada; confira partições após permutação de rótulos, não compare seus números de identificação.
- Verifique silhueta, WSS, CH, Dunn, ARI e VI nos casos comuns. Para ruído, compare sempre o subconjunto elegível e a cobertura.
- Confira probabilidades e pertinências por linha, convergência, objetivos e convenções de BIC. Motores Gaussianos e fuzzy podem encontrar ótimos distintos.
- Compare contagens de presença, disponibilidade, agrupamento e coassociação. Verifique a desigualdade entre essas matrizes, as células sem suporte, o limite mínimo de pares e o registro das falhas. Não converta ausências em zeros.
- Compare bootstrap fixo e com reajuste da ACP como estimandos distintos. Os resultados de Python são referências didáticas reproduzíveis, não exigências de igualdade exata entre algoritmos aleatórios ou motores distintos.
- Para reproduzir as referências independentes, instale as versões Python registradas em `reference_environment.json` e execute `python build_reference.py <diretório pcaLab> <diretório de saída>`. Confira CSVs e `numeric_checks.json`.

## Verificação consolidada

```r
# No R, após instalação
library(pcaLab)
testthat::test_dir(file.path(root,"tests","testthat"), stop_on_failure=TRUE)
# Renderize as cinco vinhetas em uma cópia de trabalho, sem confundir
# o padrão eval=FALSE com execução dos exemplos.
```

Execute os testes de todas as fases anteriores conforme os respectivos roteiros. Na fase 10A, faça build e check do pacote consolidado, não deste snapshot como release final. Para uma verificação intermediária, em um diretório de saída separado:

```powershell
R CMD build "C:/pcaLab_R08/pcaLab"
R CMD check --as-cran pcaLab_0.8.0.9015.tar.gz
```

Arquive os logs de check, testes, instalação, renderização, versões de dependências, informações do sistema e as sementes. Inspecione as figuras e os HTML em navegador. Erros devem ser corrigidos e reexecutados, não mascarados. R08 não encerra a auditoria bibliográfica, a calibração dos procedimentos de inferência nem a validação multiplataforma.
