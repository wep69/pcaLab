# Validação local da subfase 09B-R07 no Windows 11

## Escopo

O pacote-fonte 0.8.0.9014 amplia as vinhetas 23 a 26. O TAR.GZ é um snapshot cumulativo, não o resultado de `R CMD build`. Nenhum exemplo R foi executado no ambiente de elaboração. Use uma instalação recente e suportada de R, com Rtools correspondente quando necessário para compilar dependências. Conserve uma cópia do pacote anteriormente validado e uma biblioteca de teste separada. O procedimento abaixo é uma validação proposta para execução local.

## 1. Preparação

Extraia o arquivo `pcaLab_0.8.0.9014_source_R07_final.tar.gz` em uma pasta sem caracteres problemáticos. O diretório extraído deve conter `pcaLab/DESCRIPTION`. Em PowerShell, a partir da pasta que contém `pcaLab`:

```powershell
Rscript --version
R CMD INSTALL pcaLab
Rscript -e "stopifnot(as.character(packageVersion('pcaLab'))=='0.8.0.9014')"
```

Se os executáveis R não estiverem no PATH, use o caminho completo da instalação. Instale as dependências declaradas no DESCRIPTION, registrando versões e disponibilidade. Não ignore erros de compilação, carregamento ou conflitos de biblioteca. Para teste isolado, configure `R_LIBS_USER` antes da instalação e da execução.

## 2. Executar as novas receitas

O executor está na coleção documental e no diretório de validação dentro do pacote-fonte.

```powershell
Rscript pcaLab/inst/validation/editorial09BR07/validar_R07.R pcaLab resultados_R07
```

Ele verifica a versão, tenta extrair e analisar sintaticamente as quatro vinhetas se `knitr` estiver disponível, analisa os quatro scripts e executa cada um em um processo separado, com logs e status. Os arquivos `new_recipes.csv`, `vignette_parse.csv` (quando disponível), `optional_dependencies.csv`, os logs e `sessionInfo.txt` devem ser guardados. A ausência de erro não certifica validade estatística. Revise especialmente os exemplos que intencionalmente rejeitam um plano inadequado. Os blocos históricos são preservados; o executor avalia as novas receitas, e a execução das receitas antigas continua parte das fases de validação anteriores.

## 3. Critérios científicos de aceitação

| Vinheta | Verificar |
|---|---|
| 23 | IDs explícitos e mapas de cópia corretos; em G02, 30 registros e seis cópias de blocos; em G06, 12 cópias de parcelas e cinco visitas por cópia; rejeição da reamostragem IID na estrutura repetida e de estratos degenerados no split-plot; número fixo de tentativas, sem substituição de falhas. |
| 24 | Correspondência bijetiva, sinais e autovalores permutados juntos; reconstrução preservada; covariância completa após Procrustes; ausência de elegibilidade individual no espectro quase empatado e diagnóstico de prefixo separado. |
| 25 | Soma das contribuições percentuais por eixo igual a 100; distinção de comunalidade e contribuição; limites omitidos com `min_valid` não atendido; NA não tratado como zero; denominadores registrados. |
| 26 | Comparação estrita no valor não arredondado, limiar recalculado a cada ajuste; curvas não crescentes no mesmo conjunto elegível; regras any/all no conjunto comum; frequências ausentes quando não há elegibilidade. |

As receitas usam séries curtas de 19 ou 49 tentativas para smoke tests, e alguns exemplos reduzem explicitamente os limites de reporte para ilustrar estruturas. Esses parâmetros não constituem recomendação de inferência final. Execute posteriormente séries de tamanho adequado ao objetivo científico, mantendo as regras de elegibilidade e os denominadores predefinidos. Refaça a análise ajustada conforme o delineamento quando houver dependências opcionais.

## 4. Comparação independente

Para reproduzir as figuras e métricas, use Python com NumPy, pandas, SciPy e Matplotlib em ambiente separado, a partir da coleção documental extraída. O script lê os datasets G02, G03, G06 e G07 no pacote-fonte e cria matrizes sintéticas de espectro conhecido.

```powershell
python build_reference.py pcaLab referencia_R07
```

Os arquivos `numeric_reference.csv`, `oc_frequency.csv`, `numeric_checks.json` e `figure_inventory.csv` são produzidos sem utilizar R. O arquivo `oc_frequency.csv` contém resultados completos da grade de frequências. Compare identidades e comportamento dos diagnósticos; sementes iguais entre linguagens não geram necessariamente índices bootstrap iguais. Para comparação tentativa a tentativa, forneça mapas idênticos e valide uma rotina de teste específica. Os resultados Python não estabelecem equivalência da implementação R, nem cobertura nominal de intervalos.

## 5. Renderização oficial e testes cumulativos

```powershell
Rscript -e "testthat::test_local('pcaLab')"
Rscript -e "rmarkdown::render('pcaLab/vignettes/v23-design-bootstrap.Rmd')"
Rscript -e "rmarkdown::render('pcaLab/vignettes/v24-alignment-and-subspaces.Rmd')"
Rscript -e "rmarkdown::render('pcaLab/vignettes/v25-bootstrap-variable-uncertainty.Rmd')"
Rscript -e "rmarkdown::render('pcaLab/vignettes/v26-bootstrap-oc.Rmd')"
R CMD build pcaLab
R CMD check --as-cran pcaLab_0.8.0.9014.tar.gz
```

Os chunks instrucionais permanecem com avaliação desativada. A conversão oficial verifica a construção dos documentos, não executa todas as análises. O executor do passo 2 é complementar. Verifique as figuras, equações e referências no navegador, especialmente títulos de tabelas, numeração dos chunks, escopo de objetos e links. Guarde a pasta `.Rcheck` e os registros. Se houver falhas, não declare a versão aprovada; documente a causa, o ajuste e a repetição do teste. A validação multiplataforma e a calibração de cobertura em diferentes modelos e delineamentos permanecem etapas posteriores.
