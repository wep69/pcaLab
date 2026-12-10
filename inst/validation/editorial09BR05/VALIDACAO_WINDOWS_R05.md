# pcaLab 0.8.0.9012 | Validação local da R05 no Windows 11

O pacote é um snapshot de fonte, não um resultado de `R CMD build` ou `R CMD check`. A edição foi reconstruída a partir da R04C íntegra. Os códigos R das seis vinhetas não foram executados no ambiente de elaboração. As figuras e referências numéricas novas foram produzidas por Python, independentemente do pacote.

## 1. Preparação

Instale uma versão do R compatível com DESCRIPTION e o Rtools correspondente, se necessário. Abra o PowerShell em uma pasta sem restrições de gravação. Extraia o TAR.GZ e o ZIP documental em pastas distintas. Confirme que `Rscript` e `R` no PATH apontam para a instalação desejada. Não substitua uma biblioteca de produção: use uma biblioteca de validação separada.

```powershell
Rscript --version
Rscript -e 'install.packages(c("remotes", "knitr", "rmarkdown", "pkgdown", "emmeans", "lme4"))'
Rscript -e 'remotes::install_deps("pcaLab", dependencies=TRUE, upgrade="never")'
R CMD INSTALL pcaLab
Rscript -e 'stopifnot(as.character(packageVersion("pcaLab")) == "0.8.0.9012")'
```

Dependências opcionais indisponíveis devem ser registradas, não interpretadas como testes aprovados. Dependendo da política de execução do PowerShell e da configuração de aspas, execute as expressões `-e` diretamente no console do R.

## 2. Novas receitas R05

```powershell
Rscript validar_R05.R pcaLab resultados_R05
```

O executor isola as seis receitas novas e, se knitr estiver instalado, extrai e analisa sintaticamente os seis Rmd completos. Leia `new_recipes.csv`, `optional_dependencies.csv`, `vignette_parse.csv`, logs e `sessionInfo.txt`. Verifique manualmente os exemplos que usam `try()` e as dependências opcionais: um processo encerrado normalmente não prova que todas as ramificações foram executadas.

## 3. Comparação científica

Compare as saídas com `numeric_reference.csv`, respeitando diferenças de convenção, sinal e normalização. Em especial: confira a junção por identificador, o posto dos modelos de blocos, a equivalência entre médias ajustadas e observadas no delineamento balanceado, a não estimabilidade do exemplo desconectado, as decomposições ortogonais e o erro numérico das projeções. Não force concordância com uma referência Python que usa outra parametrização. Examine a geometria dos subespaços e compare invariantes, não sinais de autovetores. Não elimine observações para obter concordância.

## 4. Renderização e verificação do pacote

```powershell
Rscript -e 'devtools::load_all("pcaLab"); rmarkdown::render("pcaLab/vignettes/v12-data-contracts.Rmd")'
R CMD build pcaLab
R CMD check --as-cran pcaLab_0.8.0.9012.tar.gz
```

Instale devtools se necessário. Repita a renderização para v13–v17; a configuração `eval=FALSE` é deliberada para separar leitura de execução. Execute as receitas à parte e inspecione os exemplos históricos que não pertencem às novas receitas. Depois valide as 40 vinhetas, os manuais, os testes e o site pkgdown. Registre avisos, falhas, versões, logs e eventuais correções antes de aprovar a versão. A validação integral em Windows e outras plataformas permanece nas fases 10A e 10B.
