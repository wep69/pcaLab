# pcaLab 0.8.0.9008 | 09B-R03 complementar

## Escopo
Complementação das cinco vinhetas especializadas da R03, mantendo os capítulos e exemplos anteriores, com meta de 50% a 60% da integradora (12.422 palavras). A revisão adiciona conteúdo específico, não altera os estimadores, não gera novamente as figuras e mantém os 25 exercícios existentes.

## Resultado editorial
| ID | Antes | Acréscimo | Depois | Proporção |
|---|---:|---:|---:|---:|
| 01 | 3.405 | 2.850 | 6.255 | 50,35% |
| 02 | 3.451 | 2.836 | 6.287 | 50,61% |
| 03 | 3.851 | 2.390 | 6.241 | 50,24% |
| 04 | 3.739 | 2.499 | 6.238 | 50,22% |
| 05 | 4.084 | 2.130 | 6.214 | 50,02% |
| Total | 18.530 | 12.705 | 31.235 | |

Contagem pela mesma expressão lexical da R03, excluindo código, equações delimitadas, imagens, tabelas e bibliografia. Todas as cinco atendem à faixa 6.211–7.453. São 40 blocos R de aplicação, incluindo as inicializações, 400 elementos MathML nas cinco prévias e 33 métricas adicionais calculadas em Python. Nenhuma figura ou exercício adicional foi contabilizado: permanecem os 25 SVG científicos independentes, cinco infográficos e 25 exercícios resolvidos da R03.

## Conteúdo novo
- 01: prova da otimalidade global do subespaço, problema dual, decomposição por observação, leverage, reconstrução afim e perturbação na fronteira do subespaço.
- 02: definição explícita da métrica, parcela omitida da correlação, fatoração do biplot, desfecho suplementar e ponderação.
- 03: comparação de nulos de permutação irrestrita e por bloco, multiplicidade, validação aninhada e distinção entre eixo e plano.
- 04: identidade de downdate do espalhamento centrado, análise de exclusão temporária de todas as 80 linhas, influência coletiva, projeção não ortogonal e decisão diagnóstica.
- 05: identificabilidade de completamentos, matriz de correlações por pares indefinida, posterior PPCA teórico para subconjuntos observados, regularização escalar e erro algorítmico.

## Evidência e limitações
O script reference.py foi executado sobre os CSV da R01; seus cinco checks agrupados por assert passaram. O script assemble_R03C.py verificou 67 condições, preservando todos os arquivos herdados exceto as cinco vinhetas e três arquivos de versionamento. O HTML foi convertido por Pandoc 3.1.11.1 com SVG incorporado, MathML e resolução das chaves bibliográficas existentes; cinco verificações adicionais de destinos internos foram realizadas. Os oito novos blocos R são receitas de referência em base R; não foram executados. Os quantis de permutação são Monte Carlo e não correspondem a um teste de efeitos de tratamentos nem a uma validação do motor de inferência do pacote. Não se exige identidade entre RNGs distintos. Não houve nova revisão externa exaustiva da bibliografia. Os skills científicos personalizados solicitados não foram encontrados no catálogo disponível. Não houve inspeção visual integral das prévias HTML em navegador; as verificações foram estruturais. R e Rscript permanecem indisponíveis; R CMD build/check, knitr, testes e execução da API permanecem pendentes.

## Próxima etapa
09B-R04: aprofundar as vinhetas 06–11, cada uma entre 6.211 e 7.453 palavras, mantendo os infográficos e os critérios de aceitação.
