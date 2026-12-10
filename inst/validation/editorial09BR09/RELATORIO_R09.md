# pcaLab | Relatório 09B-R09

Versão: 0.8.0.9016. Base: 0.8.0.9015 (R08). Escopo: aprofundamento editorial das vinhetas 32–35 em inglês. Não foram alterados os estimadores estatísticos; apenas a identificação da versão em R/compatibility.R foi atualizada, preservando a aceitação de objetos da R08.

| Vinheta | Palavras narrativas | Proporção da integradora | Novos blocos R (sem helper) |
|---|---:|---:|---:|
| 32 | 6626 | 53.34% | 9 |
| 33 | 6559 | 52.80% | 11 |
| 34 | 6629 | 53.36% | 11 |
| 35 | 6506 | 52.37% | 12 |

Total: 26320 palavras; 22037 acrescentadas; 20 novos SVGs, 12 estudos de caso, 20 exercícios resolvidos, 43 blocos R além das quatro inicializações. Contagem narrativa conforme R08, excluindo código cercado, matemática, imagens e tabelas; referência integradora de 12.422 palavras. Todas as quatro vinhetas cumprem a meta de 50–60%.

## Evidências independentes

32 registros de resumo numérico e tabelas correspondentes às 20 figuras. G02: 74,50% e 92,37% da variância nas duas primeiras componentes de observações e médias, respectivamente, com denominadores distintos. G03: ajuste aditivo de blocos, médias marginais e projeções suplementares. G06: 48 segmentos observados. G10: duas configurações DBSCAN com dois grupos, mas cobertura de 35% e 86,25%. G07: 240 tentativas iid de bootstrap, correspondência ótima no espectro completo com critério próprio de gap; ambas as duas primeiras componentes tiveram 240 tentativas elegíveis na referência. Não se trata de execução de R nem calibração inferencial. Matrizes de consenso e suporte G09 reaproveitam o cálculo independente da R08, reordenadas pelos rótulos sintéticos conhecidos para fins didáticos.

## Auditoria

78/78 verificações estruturais e 14/14 verificações numéricas independentes aprovadas. A comparação SHA-256 dos arquivos existentes confirmou sete arquivos alterados intencionalmente, sem exclusões. NAMESPACE, estimadores, manuais, testes, 36 vinhetas não abrangidas e 40 infográficos originais preservados. 117 funções públicas, 14 métodos S3, 40 vinhetas Rmd. HTML convertido com Pandoc, SVGs incorporados, matemática MathML e vínculos internos verificados. Inspeção visual de miniaturas das figuras; inspeção integral das páginas HTML pendente. Referências bibliográficas adicionais recuperadas do próprio pacote, sem nova verificação externa integral nesta etapa. Os scripts R foram conferidos estaticamente, não executados. Não se certifica equivalência numérica do motor R, calibração de cobertura ou validade de benchmarks com base nas referências Python. Os skills científicos personalizados não foram acionados diretamente nesta etapa; foram utilizados procedimentos locais de inspeção, redação, cálculo, montagem e auditoria.

## Continuidade

R09 encerrada no escopo editorial e estrutural. Progresso acumulado: 9/12 subfases de revisão e 36/40 vinhetas no padrão aprofundado, conforme o inventário acumulado. Próxima etapa: 09B-R10, vinhetas 36–39 (3D, exportação, Explorer/ensino e relatórios científicos). Validação em R e construção final permanecem pendentes.
