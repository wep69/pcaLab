# pcaLab 0.8.0.9010 | R04 complementar

A complementação editorial das vinhetas 06–11 foi realizada sobre o snapshot 0.8.0.9009. A contagem narrativa reproduz o método da R04, excluindo blocos de código, equações delimitadas, links de figuras e linhas de tabelas, contando o corpo entre a primeira parte e a seção de referências. A integradora de 12.422 palavras permanece inalterada.

| Vinheta | Antes | Acréscimo | Atual | Proporção |
|---|---:|---:|---:|---:|
| 06 | 3702 | 2694 | 6396 | 51,49% |
| 07 | 4142 | 2184 | 6326 | 50,93% |
| 08 | 4187 | 2170 | 6357 | 51,18% |
| 09 | 4572 | 1718 | 6290 | 50,64% |
| 10 | 3601 | 2752 | 6353 | 51,14% |
| 11 | 4619 | 1725 | 6344 | 51,07% |
| Total | 24823 | 13243 | 38066 | |

## Conteúdo acrescentado

06: centralização de kernels fora da amostra, inversão não linear, exposição e identificabilidade em modelos discretos, pseudocontagem e métrica composicional, limites da ACP funcional e dinâmica. 07: estimabilidade, hipóteses não ortogonais, duplicação de blocos de variáveis e integridade do fluxo incremental. 08: projeções, distorção por pares, semântica de elipses e cores, integridade da exportação. 09: validação por unidade experimental, seleção aninhada, perdas comparáveis, critérios numéricos versus científicos. 10: atividades de ensino, métricas das variáveis, avaliação formativa e inferência no delineamento. 11: branqueamento dos escores, identidade de Ward, consenso e incerteza de atribuição.

Foram mantidos os 18 estudos de caso, 30 exercícios resolvidos, 30 figuras científicas da R04 e os 40 infográficos anteriores. Os seis HTML autocontidos foram convertidos com Pandoc sem avisos; há nove novos blocos R, ainda não executados, além dos 22 blocos da R04. A infraestrutura de referências e as outras 34 vinhetas foram preservadas.

## Auditoria e limitações

97 verificações estruturais agrupadas e 14 verificações numéricas independentes em NumPy/pandas passaram. O CSV contém 26 métricas. A comparação de hashes confirma que os únicos arquivos herdados alterados são seis Rmd, DESCRIPTION, NEWS.md e R/compatibility.R (versionamento e aceitação do snapshot anterior). Os estimadores não foram alterados. A primeira montagem precisou corrigir a localização do bloco de inicialização do registro de datasets; a montagem foi repetida sobre uma extração limpa e passou.

O texto registra duas limitações específicas já presentes na implementação: adição condicional da pseudocontagem nas composições, que pode depender do lote, e ausência de checagem da ordem de nomes de variáveis em atualizações incrementais. São pontos de atenção para validação científica, não correções do código nesta etapa. Não houve nova revisão bibliográfica externa exaustiva; as chaves existentes foram confrontadas com as referências renderizadas. A inspeção dos HTML foi estrutural, sem revisão visual integral em navegador. R/Rscript e os skills científicos personalizados não estavam disponíveis. Nenhum teste R, R CMD build ou R CMD check foi executado. Os resultados independentes não são resultados da execução do pcaLab.

## Próxima etapa

R05: aprofundamento das vinhetas 12–17 sobre dados, delineamentos, ACP das médias e repetições, médias ajustadas, decomposição de efeitos e projeções suplementares. Quatro das doze subfases editoriais concluídas; doze das quarenta vinhetas atendem à nova referência de extensão, incluindo a integradora.
