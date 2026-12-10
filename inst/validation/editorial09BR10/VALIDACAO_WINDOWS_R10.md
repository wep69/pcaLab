# pcaLab 0.8.0.9017: validação local da subfase 09B-R10 no Windows 11

## Escopo

O TAR.GZ é um snapshot cumulativo do código-fonte, não um pacote construído por R CMD build. As 20 figuras SVG e as tabelas de referência foram calculadas independentemente em Python ou derivadas do piloto independente 09A já armazenado. Não são resultados da execução de pcaLab. Os quatro HTML são edições de leitura geradas com Pandoc e MathML, não saídas de execução dos chunks R. Os 34 novos blocos R estão preparados para execução local. A demonstração Plotly independente incorpora o JavaScript e uma alternativa estática; o navegador deste ambiente não disponibilizou WebGL. A visualização 3D nativa precisa de conferência local.

## 1. Preparação

Instale R, Rtools compatível e Pandoc (por exemplo, via RStudio). Extraia o TAR.GZ em `C:/pcaLab_R10/`. Em uma sessão R limpa, de preferência com biblioteca isolada:

```r
root <- "C:/pcaLab_R10/pcaLab"
install.packages(c("remotes","testthat","knitr","rmarkdown","ggplot2",
                   "plotly","htmlwidgets","shiny","base64enc","emmeans",
                   "lme4","cluster","dbscan","mclust","e1071","pkgdown"))
remotes::install_deps(root, dependencies=TRUE)
remotes::install_local(root, dependencies=FALSE, upgrade="never")
stopifnot(as.character(packageVersion("pcaLab")) == "0.8.0.9017")
sessionInfo()
```

Registrar dependências opcionais que não puderem ser instaladas. Um bloco condicional pulado não é um teste aprovado. A instalação de todos os pacotes sugeridos pode exigir ferramentas de sistema e acesso a repositórios adicionais. O PDF dos relatórios exige instalação LaTeX compatível.

## 2. Receitas R das vinhetas

Em PowerShell, ajuste a localização do executável Rscript caso necessário. Os scripts sequenciais contêm apenas os novos blocos da R10; os blocos anteriores permanecem nas vinhetas completas.

```powershell
$root = 'C:/pcaLab_R10/pcaLab'
$dir = Join-Path $root 'inst/validation/editorial09BR10'
$logs = 'C:/pcaLab_R10/logs'
New-Item -ItemType Directory -Force $logs | Out-Null
foreach ($id in 36..39) {
  $script = Join-Path $dir "v$id-R10.R"
  & Rscript --vanilla -e "parse(file='$($script.Replace('\','/'))')" *> (Join-Path $logs "v$id-parse.log")
  if ($LASTEXITCODE -ne 0) { throw "Falha sintática v$id" }
  Push-Location $logs
  try {
    & Rscript --vanilla $script *> (Join-Path $logs "v$id-run.log")
    if ($LASTEXITCODE -ne 0) { throw "Falha de execução v$id" }
  } finally { Pop-Location }
}
```

Repetir interativamente os blocos de exportação, substituindo caminhos temporários por destinos persistentes e novos. Os controles negativos com `try()` ou `tryCatch()` devem ser rejeitados pela razão esperada. Inspecione os logs, as mensagens de dependências opcionais e as figuras resultantes. Não executar diretamente código proveniente de RDS de terceiros não confiáveis.

## 3. Critérios de aceitação

| Vinheta | Verificação necessária |
|---|---|
| 36 | Coordenadas e papéis corretos, eixos informativos, ordem dos eixos e IDs preservados, identidade de reconstrução dos raios, equivalência dos painéis, rejeição de posto insuficiente; testar rotação, hover e exportação Plotly em navegador com WebGL. |
| 37 | Dimensões raster previstas, tolerância de um pixel por lado, verificação de PDF/SVG e dispositivos, colisão de nomes rejeitada, continuidade do lote, limite de pixels; inspecionar fontes, legendas e contraste. |
| 38 | Reproduzir o laboratório determinístico, comparar ACP de correlação após conversão de unidades, validar Rayleigh e reconstrução, preservar todas as observações, confirmar rejeição de entradas inválidas, testar o estado comprometido das aplicações e os downloads. |
| 39 | Relatórios sem reestimação do ajuste, tabelas completas, falhas registradas, formatos compatíveis e equivalência com prcomp em cenário controlado; verificar denominadores de emissão/cobertura e executar benchmark em R. |

As referências Python não são oráculos de igualdade bit a bit para algoritmos estocásticos em R. Compare identidades e estimandos, registre diferenças de sinais, orientação em empates, sementes, backend e elegibilidade.

## 4. Aplicações e demonstração 3D

Abra `inst/validation/editorial09BR10/interactive/frozen_scores_3d.html` no Chrome, Edge ou Firefox com WebGL disponível. Desconecte a rede, confira os 25 pontos, cinco tratamentos, hover, rotação e opções de aspecto. A alternativa estática deve permanecer legível mesmo sem WebGL. Essa demonstração foi produzida independentemente em Python, não pelo Plotly R.

```r
library(pcaLab)
pca_explorer_app(run=FALSE)
pca_teach_lab_app(run=FALSE)
# Executar uma aplicação por vez, encerrando-a antes da seguinte:
# pca_explorer_app(host="127.0.0.1")
# pca_teach_lab_app(host="127.0.0.1")
```

No Explorer, revisar os estados após carregar dados, executar, editar controles sem reexecutar, executar novamente, provocar erro e trocar a fonte. Baixar a tabela, o script de reprodução, o RDS e a sessão. Reexecutar o script em uma sessão limpa e comparar estimativas, IDs e status. Inspecionar a presença de identificadores em saídas compartilháveis. Não hospedar publicamente o aplicativo como se fosse um serviço endurecido para produção.

## 5. Benchmark 09A adaptado

O script original `inst/validation/benchmark09A/benchmark_09A.R` permanece inalterado e exige 0.8.0.9001. A cópia `inst/validation/editorial09BR10/benchmark_09A_R10.R` altera exclusivamente o cabeçalho explicativo e a verificação da versão instalada. O limite original de M=120 e os cenários existentes continuam válidos; o estudo expandido para publicação precisa de novo planejamento e implementação.

```powershell
$root = 'C:/pcaLab_R10/pcaLab'
$driver = Join-Path $root 'inst/validation/editorial09BR10/benchmark_09A_R10.R'
$ref = Join-Path $root 'inst/validation/benchmark09A/reference'
& Rscript --vanilla $driver $ref 'C:/pcaLab_R10/benchmark_smoke' 0 20 '1' 1
# Piloto original, depois de conferir o smoke test:
& Rscript --vanilla $driver $ref 'C:/pcaLab_R10/benchmark_pilot' 120 199 '1,2,4' 3
```

Examinar `ledger.csv`, `geometry_results.csv` e os demais resultados efetivamente produzidos. Registrar falhas, ausência de dependências, erros, warnings, tempos brutos, configuração de BLAS e workers. Não declarar superioridade, velocidade ou calibração de cobertura antes da execução. O estudo expandido exige novos cenários e novos dados de simulação, não apenas aumentar M além do limite do driver histórico.

## 6. Validação cumulativa

```r
library(pcaLab)
root <- "C:/pcaLab_R10/pcaLab"
testthat::test_dir(file.path(root,"tests","testthat"), reporter="summary", stop_on_failure=TRUE)
```

Em PowerShell, em `C:/pcaLab_R10`:

```powershell
R CMD build pcaLab
R CMD check --as-cran pcaLab_0.8.0.9017.tar.gz
```

Rever a sintaxe, execução dos exemplos, dependências opcionais, vinhetas, manuais, avisos e notas. Os chunks das vinhetas são deliberadamente `eval=FALSE`; renderizar o Rmd não valida as receitas. Conservar os logs e o tarball efetivamente produzido, sem confundir esse tarball com o snapshot entregue. As verificações integrais da coleção de 40 vinhetas, do site, dos 14 gates e da portabilidade pertencem às próximas subfases.
