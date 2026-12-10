# pcaLab | 09B-R10 | 0.8.0.9017

Base: pcaLab_0.8.0.9016_source_R09_final.tar.gz. Escopo: aprofundamento editorial das vinhetas 36–39, preservando os estimadores e os testes anteriores. Referências adicionais foram recuperadas da bibliografia R01; a verificação bibliográfica externa integral permanece pendente.

## Resultados

| Indicador | Total |
|---|---:|
| Palavras narrativas nas quatro vinhetas | 25.826 |
| Palavras acrescentadas | 20.434 |
| Figuras SVG novas | 20 |
| Casos contrastantes | 12 |
| Exercícios resolvidos | 20 |
| Blocos R novos | 34 |
| Referências numéricas (registros) | 12 |
| Verificações numéricas independentes | 12/12 |
| Verificações estruturais | 80/80 |
| HTML de leitura examinados automaticamente em Chromium | 4/4 |

A contagem usa a convenção editorial das fases anteriores (exclui blocos de código, matemática delimitada, links de imagens e linhas de tabelas). A integradora de referência contém 12.422 palavras segundo a contagem editorial anterior. Todas as quatro vinhetas atendem à faixa de 50–60%. Consultar inventory_R10.csv.

## Decisões e limites

- As figuras são independentes, produzidas por Python/NumPy/Matplotlib ou reanálise de tabelas do piloto 09A. Não foram executados estimadores do pcaLab em R. O exemplo interativo Plotly Python inclui JavaScript, 25 pontos de cinco tratamentos e alternativa estática.
- Teste em Chromium offline por carregamento do conteúdo HTML: quatro edições de leitura sem erros JS, com SVG inline e MathML presentes. A navegação direta file:// foi bloqueada no ambiente. O widget preservou as coordenadas ao alternar o aspecto, mas a criação de contexto WebGL foi indisponível; portanto, a renderização visual tridimensional não foi aprovada. Alternativa estática decodificada. Inspeção de todas as páginas em extensão integral ainda pendente. Figuras novas inspecionadas por prancha de contato.
- O benchmark histórico exigia 0.8.0.9001; a cópia R10 altera apenas o comentário inicial e o guard de versão. Não foi executada. Os limites do piloto permanecem; o estudo expandido, comparações de runtime, inferência e calibração de cobertura continuam pendentes.
- Preservados byte a byte os estimadores, testes, NAMESPACE, as 36 outras vinhetas e os 40 infográficos originais. Alterações nos arquivos preexistentes: DESCRIPTION, NEWS.md, R/compatibility.R (somente versão/compatibilidade) e quatro Rmd. Nenhum arquivo preexistente removido.
- Skills científicos personalizados não localizados no catálogo atual; foram empregados procedimentos diretos com Python, Pandoc, revisão do código-fonte e auditoria de hashes. Não houve execução em R ou certificação CRAN.

## Progresso

R10 encerra o aprofundamento individual das 39 vinhetas especializadas e da integradora. Segundo os inventários acumulados, as 40 vinhetas estão no padrão editorial aprofundado. R11 deve consolidar os arquivos, referências, figuras, exercícios, scripts e edições HTML; R12 deve auditar a coleção integral. A versão 0.8.0.9017 é a base cumulativa para R11, não a release final.
