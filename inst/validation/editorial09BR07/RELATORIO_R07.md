# pcaLab | 09B-R07

Versão 0.8.0.9014, baseada no TAR.GZ final da R06 (0.8.0.9013). Quatro vinhetas em inglês foram ampliadas para a meta de 50% a 60% da extensão da integradora (12.422 palavras). Preservadas as outras 36 vinhetas, os 40 infográficos, os manuais, os testes, os 117 exports e os 14 métodos S3. Nenhum estimador foi alterado; somente a versão e a lista de compatibilidade foram atualizadas em R.

## Resultados

- 25.696 palavras narrativas; 21.358 acrescentadas segundo o mesmo critério das fases anteriores (entre Scientific question e References, excluídos blocos de código, equações delimitadas, imagens e linhas de tabelas).
- 20 novas figuras SVG, 12 estudos de caso, 20 exercícios com soluções e 14 blocos novos de aplicações R, além de quatro inicializações.
- 71 métricas numéricas escalares, 1092 linhas da grade de frequências. O experimento Python inclui 999 amostras de blocos, 999 amostras por cada um dos dois esquemas do exemplo longitudinal e 499 reamostragens em cada uma das três matrizes de PCA. As mesmas 1.497 geometrias são reutilizadas para alinhamento, métricas e OC, não contadas como experimentos independentes adicionais.
- 82 verificações estruturais e nove grupos de verificações numéricas independentes aprovados; as identidades espectrais foram testadas em cada desenho da série. As quatro prévias HTML com MathML e SVG incorporado foram convertidas sem avisos; as 20 figuras foram renderizadas e inspecionadas em quatro folhas de contato.

| Vinheta | Palavras | Proporção |
|---|---:|---:|
| 23 | 6,500 | 52.33% |
| 24 | 6,434 | 51.80% |
| 25 | 6,363 | 51.22% |
| 26 | 6,399 | 51.51% |

## Destaques científicos

- Planos bootstrap: unidades, estratos, identificação de cópias, perdas de suporte, diferenças entre resampling de blocos, de unidades e de linhas. Em G03, a amostragem de 999 conjuntos de seis blocos manteve suporte e rank aditivo nos sorteios efetuados; não se trata de execução do ajuste R nem prova de validade geral. O contraste longitudinal de média compara simultaneamente a estratificação e a unidade, e não isola o efeito da dependência.
- Alinhamento: atribuição global, sinais, covariância após Procrustes, distinção entre gaps locais e de fronteira. Em 499 tentativas do cenário quase empatado, nenhuma das duas primeiras direções satisfez a regra local, mas o plano foi elegível em todas.
- Contribuições: cinco métricas de eixo e quatro métricas conjuntas, diferença entre quantis condicionais e cobertura populacional, dependência entre contribuições e denominadores. Nenhuma nova calibração de cobertura foi efetuada.
- OC: corte original 0,50, extensão até 0,70, limiar a cada ajuste, comparação estrita, any/all sobre suporte comum. Para P em G07, PC1 passa em 447/499 no corte 0,50 e em 133/499 no corte 0,70; any passa em 498/498 e 472/498, respectivamente. Valores são referências independentes, não resultados de pcaLab.

## Limitações e decisões

Foram elaborados novos exemplos R e verificados os contratos e as assinaturas no código-fonte; R e Rscript não estavam disponíveis. Não houve parse pelo R, execução de exemplos, knitr, R CMD build/check ou validação multiplataforma. A inspeção HTML foi estrutural, sem revisão visual integral em navegador; os SVG foram visualizados separadamente. As verificações de referências identificaram Field e Welsh, Schönemann, Fisher e a correção publicada, reutilizando a bibliografia R01 para os demais registros. Não se realizou nova revisão bibliográfica integral nem se alega a execução de skills científicos personalizados indisponíveis. Os resultados independentes usam dados sintéticos e sementes próprias de NumPy; as figuras de desenho são exemplos de procedimento e não resultados de ensaios agrícolas reais. A aprovação dos requisitos de extensão não substitui a revisão científica e computacional final.

## Próxima subfase

09B-R08: vinhetas 27 a 31, clustering hierárquico, particional e por densidade, misturas e fuzzy, validação e consenso bootstrap. Meta de 31.055 a 37.265 palavras, 25 figuras, 15 estudos de caso e 25 exercícios resolvidos.
