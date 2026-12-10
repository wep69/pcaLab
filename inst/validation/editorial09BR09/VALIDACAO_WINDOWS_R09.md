# pcaLab 0.8.0.9016: validação local da subfase 09B-R09 (Windows 11)

## Escopo

O TAR.GZ contém um snapshot cumulativo do código-fonte, não um pacote produzido por `R CMD build`. Os SVGs e suas tabelas são referências independentes calculadas em Python, exceto as matrizes de consenso/suporte que reutilizam o cálculo independente R08. Os HTML são edições de leitura convertidas por Pandoc, não resultados de execução de knitr. As receitas R foram verificadas estruturalmente e por leitura das interfaces, mas não executadas. Não substituir os resultados de referência por resultados R sem conservar ambos e registrar diferenças.

## 1. Preparar o ambiente

Instalar R e Rtools compatíveis, Pandoc (por exemplo, via RStudio), e extrair o TAR.GZ para um diretório de trabalho. No R, adaptar o caminho e conferir a versão instalada:

```r
root <- "C:/pcaLab_R09/pcaLab"
install.packages(c("remotes","testthat","knitr","rmarkdown","ggplot2",
                   "emmeans","lme4","cluster","dbscan","mclust","e1071","pkgdown"))
remotes::install_deps(root, dependencies=TRUE)
remotes::install_local(root, dependencies=FALSE, upgrade="never")
stopifnot(as.character(packageVersion("pcaLab")) == "0.8.0.9016")
```

Usar uma biblioteca R exclusiva se houver versões anteriores instaladas. Registrar dependências opcionais indisponíveis e não confundir um bloco pulado por `requireNamespace()` com teste aprovado.

## 2. Executar as receitas novas em processos separados

PowerShell (ajustar o caminho de `Rscript.exe` se não estiver no PATH):

```powershell
$root = 'C:/pcaLab_R09/pcaLab'
$dir = Join-Path $root 'inst/validation/editorial09BR09'
$logs = 'C:/pcaLab_R09/logs'
New-Item -ItemType Directory -Force $logs | Out-Null
foreach ($id in 32..35) {
  $script = Join-Path $dir "v$id-R09.R"
  & Rscript --vanilla -e "parse(file='$($script.Replace('\','/'))')" *> (Join-Path $logs "v$id-parse.log")
  if ($LASTEXITCODE -ne 0) { throw "Falha sintática v$id" }
  Push-Location $logs
  try {
    & Rscript --vanilla $script *> (Join-Path $logs "v$id-run.log")
    if ($LASTEXITCODE -ne 0) { throw "Falha de execução v$id" }
  } finally { Pop-Location }
}
```

Os blocos `try()` documentam solicitações deliberadamente inválidas e devem produzir os erros específicos esperados, não falhas genéricas. Verificar os logs e as figuras geradas; as exportações de exemplo em `tempfile()` são temporárias, portanto alterar o destino para uma pasta permanente quando for necessário inspecioná-las depois de encerrar o R. Repetir os blocos individualmente em uma sessão interativa para inspeção gráfica e salvar os resultados, metadados e `sessionInfo()`.

## 3. Critérios científicos

| Vinheta | Aceitação local |
|---|---|
| 32 | Identidades e papéis corretos, 30 observações/5 perfis em G02; 48 segmentos observados em G06; invariância de escala dos pesos; igualdade da projeção afim; distinção após log1p; não confundir elipses descritivas com ICs. |
| 33 | Métricas calculadas na geometria do ajuste, ruído preservado, cobertura informada; matrizes simétricas; coassigned <= grouped <= available <= present; suporte insuficiente permanece NA; mesma ordem das matrizes. |
| 34 | Contribuições de 100% por eixo válido; equivalência das cargas com correlações diretas; comunalidade no intervalo admissível; intervalos e denominadores explícitos; falhas de identificação espectral registradas. |
| 35 | Regra estrita, equivalência nas três escalas salvo arredondamento na fronteira; monotonicidade do número selecionado na grade; n_selected <= n_eligible <= n_attempted; frequência condicional; elegibilidade separada; rejeição de corte fora da grade armazenada. |

As figuras Python são oráculos didáticos, não resultados esperados bit a bit para todos os motores R. A referência bootstrap G07 usa correspondência sobre o espectro completo e diagnóstico próprio de separação relativa. Comparar invariantes determinísticos primeiro; comparar resultados estocásticos com protocolo e tolerâncias definidos, documentando as diferenças de algoritmos, sementes e elegibilidade. Os rótulos de grupos e sinais dos componentes podem variar sem mudar a partição ou a geometria. Não declarar calibração de cobertura ou desempenho a partir dos casos sintéticos desta subfase.

## 4. Testes cumulativos e construção

```r
root <- "C:/pcaLab_R09/pcaLab"
testthat::test_dir(file.path(root,"tests","testthat"), reporter="summary", stop_on_failure=TRUE)
for (i in 32:35) {
 f <- list.files(file.path(root,"vignettes"),pattern=paste0("^v",i,"-.*[.]Rmd$"),full.names=TRUE)
 stopifnot(length(f)==1L)
 rmarkdown::render(f,quiet=FALSE)
}
sessionInfo()
```

A configuração de renderização mantém `eval=FALSE`; portanto a execução das receitas na seção 2 continua necessária. Conferir legibilidade e todas as referências cruzadas nos HTML. Para distribuição final executar, em terminal com R no PATH, `R CMD build pcaLab` a partir do diretório pai, depois `R CMD check --as-cran pcaLab_0.8.0.9016.tar.gz`. Não confundir o snapshot fornecido com o tarball produzido pelo build. Registrar todos os erros, avisos e notas e resolver antes da release 1.0.0. Validação multiplataforma, benchmarks integrais, revisão bibliográfica e auditoria final permanecem nas etapas planejadas.

## 5. Reproduzir as referências independentes em Python (opcional)

Usar Python com NumPy, pandas, SciPy, scikit-learn e matplotlib. A partir de um diretório de trabalho, executar `python build_reference.py <raiz-pcaLab> <pasta-saida>`; o script carrega os dados R01 e as matrizes de referência R08 presentes no snapshot. A saída inclui vinte SVGs, tabelas CSV, os arrays de 240 tentativas bootstrap G07 e verificações booleanas. Para reconstruir as vinhetas com o script de montagem, partir de uma extração limpa do snapshot R08 e utilizar a pasta de documentação R09 com os templates de montagem `chapters/`, não o snapshot já expandido. Não sobrescrever o baseline.
