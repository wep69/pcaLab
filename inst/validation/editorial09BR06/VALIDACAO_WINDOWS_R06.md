# pcaLab 0.8.0.9013 | Validação local da R06 no Windows 11

**Estado:** snapshot cumulativo de fonte. Os cinco documentos HTML foram convertidos pelo Pandoc sem execução dos chunks R. As figuras e tabelas novas são referências independentes produzidas em Python. Não houve execução de R, R CMD build, R CMD check ou knitr neste ambiente.

## 1. Instalação em biblioteca de validação

Extraia o TAR.GZ e o ZIP documental em diretórios separados. Use o R compatível com DESCRIPTION, e Rtools correspondente se houver dependências a compilar. Evite alterar sua biblioteca de produção. No PowerShell, estando no diretório que contém a pasta `pcaLab` extraída:

```powershell
Rscript --version
Rscript -e 'install.packages(c("remotes", "knitr", "rmarkdown", "pkgdown"))'
Rscript -e 'remotes::install_deps("pcaLab", dependencies=TRUE, upgrade="never")'
R CMD INSTALL pcaLab
Rscript -e 'stopifnot(as.character(packageVersion("pcaLab")) == "0.8.0.9013")'
```

Se necessário, execute os comandos R diretamente no console. Dependências opcionais indisponíveis devem ser registradas como tal. Não declare aprovado um exemplo que não tenha sido executado.

## 2. Execução isolada das novas receitas

Copie `validar_R06.R` para o diretório que contém a pasta `pcaLab`, ou forneça seu caminho completo:

```powershell
Rscript validar_R06.R pcaLab resultados_R06
```

O executor analisa sintaticamente e executa as cinco novas receitas em processos R separados. Quando knitr está disponível, extrai e analisa o código dos cinco Rmd completos; não executa automaticamente os exemplos históricos. Confira os logs, `new_recipes.csv`, `vignette_parse.csv`, `optional_dependencies.csv` e `sessionInfo.txt`. Um status zero não certifica a adequação científica de um exemplo, nem garante que todos os ramos condicionais foram percorridos.

## 3. Conferência científica

- V18: comparar raízes, proporções acumuladas, definição do denominador, critérios de dimensionalidade, máscaras válidas e o caso de Mg omitido. O procedimento independente tem convenção de parada diferente do R; compare a finalidade e as identidades, não exija igualdade exata de erros e quantis estocásticos.
- V19: conferir Psi/Phi, correção Monte Carlo, BH dentro de cada família e recusa de inferência genérica nos delineamentos experimentais; em alta dimensão, distinguir o espectro compacto do completo. Verificar identidades e geometria antes de associar resultados de teste e bootstrap.
- V20: conferir contribuições com soma 100%, comunalidades, correlação com escores, variância capturada e invariância do projetor. Autovetores podem diferir em sinal; em empates espectrais, compare subespaços.
- V21: conferir seleção estrita, monotonicidade, contagem de pares e variáveis distintas, limites e frações de intervalo. No G07 os números de pares esperados são 8 e 5 nos cutoffs 0,50 e 0,70, e as cinco variáveis continuam na união. Não confundir o resultado com inferência ou bootstrap.
- V22: conferir ranks, empates, propriedade do complete linkage, consenso de níveis e invariância da matriz de ranks à alteração isolada do cutoff. Frações de seleção de níveis não são probabilidades bootstrap.

Os arquivos `numeric_reference.csv`, `masked_cv.csv` e `tables.json` documentam a referência Python; `build_reference.py` reproduz as figuras e cálculos com NumPy, pandas, SciPy e Matplotlib. As sementes não tornam os RNGs de R e Python idênticos. Compare quantidades determinísticas com tolerâncias numéricas, não force igualdade de resultados Monte Carlo.

## 4. Validação cumulativa

```powershell
R CMD build pcaLab
R CMD check --as-cran pcaLab_0.8.0.9013.tar.gz
```

Renderize os cinco Rmd com knitr/rmarkdown e revise as figuras, o HTML e as referências. O `eval=FALSE` é deliberado nesta edição de leitura. A execução das receitas em separado não deve ser omitida. Posteriormente valide os demais exemplos, as 40 vinhetas, os testes e o site pkgdown nas fases finais. Guarde erros, avisos e versões das dependências antes de aprovar a versão.
