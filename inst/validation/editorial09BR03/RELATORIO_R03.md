# pcaLab 09B-R03 | Relatório técnico

Versão de trabalho 0.8.0.9007. Foram reescritas as cinco vinhetas v01 a v05, em inglês, mantendo os respectivos nomes e SVG originais. Os 35 capítulos restantes (incluindo a integradora R02), 117 exports, 14 registros S3, estimadores, manuais e testes foram preservados. Os cinco textos anteriores são arquivados em `previous_sources/` no ZIP.

## Entrega e pendências

A contagem da narrativa central é de 18,530 palavras (sem código, fórmulas delimitadas, imagens, tabelas e referências, excluindo o bloco comum de inicialização). Há 15 estudos de caso organizados, 25 exercícios com soluções, 25 novas figuras SVG de referência independente, cinco infográficos anteriores incorporados, 341 elementos MathML nas cinco prévias HTML e 32 blocos R incluindo cinco inicializações de dados, além dos cinco setups knitr. As cinco conversões Pandoc foram executadas sem avisos. Os cinco textos ainda não atingem a faixa de 6.211 a 7.453 palavras fixada na R02; faltam pelo menos 12,525 palavras de conteúdo substantivo segundo esta contagem. O gate de extensão permanece pendente (0/5). A R03 não é editorialmente encerrada; recomenda-se R03 complementar antes de R04. Não se acrescentou texto repetitivo para simular cumprimento da meta.

## Conteúdo e resultados independentes

- v01: projeções, quociente de Rayleigh, SVD, reconstrução e subespaços; autovalores do exemplo manual 7,399346 e 0,600654, perda rank-1 1,801961.
- v02: covariância/correlação, padronização, biplots, projeções congeladas e pesos. G07: 87,36% de variância acumulada nas duas primeiras componentes. G02: peso normalizado, escala prévia não ponderada, centralização ponderada, distinção n e n-1.
- v03: retenção, referência de permutação, CV mascarada com pré-processamento de treino, ângulos bootstrap e cobertura condicional. G11: mediana do ângulo PC1 40,37° versus 6,20° no cenário separado; maior ângulo do plano, medianas 8,76° e 9,13°. O piloto não calibra o pacote em R.
- v04: diagnóstico em referência congelada, influência, contaminação por linha/célula, esparsidade e PCP. G10: linha 1 modificada, distância angular entre planos 39,45°. O gráfico de threshold de PC1 é uma ilustração, não um ajuste de sparse PCA.
- v05: NIPALS, imputação iterativa, PPCA, métodos bayesianos, shrinkage e SVD aleatorizada. G12: n=32, p=80, posto centrado 31. As 45 células mascaradas em G07 têm RMSE escalonado de 0,704248 no baseline Python de rank 2. Não é uma avaliação do motor R.

## Decisões metodológicas

A documentação explicita que pca_cv utiliza geometria previamente processada, que pca_test reconstrói a ACP padronizada, que o motor ppca completa dados antes do ajuste e usa a convenção n-1, e que valores de variância de motores distintos não devem ser comparados indiscriminadamente. O código dos estimadores não foi modificado. Foram utilizados os dados sintéticos R01 e referências 09A. Os metadados de Zou et al. (2006) foram conferidos na editora e no registro institucional; a correção de Fisher et al. está ligada pelo DOI da editora. A bibliografia reutiliza o acervo R01, não representa revisão bibliográfica exaustiva.

## Auditoria

20 verificações estruturais e 12 verificações independentes passaram, incluindo checagens de geometria, contagem e integridade; o gate de extensão é PENDING, não aprovado. A folha de contato dos 25 SVG foi renderizada e inspecionada; não se trata de auditoria visual completa do HTML em navegador. R/Rscript não estão instalados; os scripts tiveram checagem lexical de delimitadores, não parsing ou execução em R. O ambiente não executou diretamente skills científicos personalizados. R CMD build, check, knitr e validação dos motores opcionais seguem pendentes. O TAR.GZ é snapshot cumulativo.
