# pcaLab | 09B-R06

Versão 0.8.0.9013. Fonte cumulativa baseada no TAR.GZ final R05, versão 0.8.0.9012, recuperado integralmente. A R06 ampliou as vinhetas 18–22, em inglês, preservando as 35 demais, os 40 infográficos e a API.

## Resultados

- 31,834 palavras narrativas; 26,192 acrescentadas, conforme o critério aplicado na R05 (texto entre Scientific question e References, sem blocos de código, equações delimitadas, imagens e linhas de tabela).
- 25 novas figuras científicas SVG independentes, 15 estudos de caso, 25 exercícios resolvidos.
- 15 métricas escalares no CSV, tabelas adicionais e resultados da reconstrução mascarada em CSV separado.
- 102 verificações estruturais e 17 verificações numéricas independentes aprovadas; não representam execução do R.

| Vinheta | Palavras | Proporção da integradora |
|---|---:|---:|
| 18 | 6,424 | 51.71% |
| 19 | 6,383 | 51.38% |
| 20 | 6,265 | 50.43% |
| 21 | 6,317 | 50.85% |
| 22 | 6,445 | 51.88% |

## Decisões científicas

1. Dimensionalidade: diferença entre reconstrução completa e predição de célula omitida; pré-processamento integral versus treinamento, referências de raízes e domínio do rank.
2. Inferência: alvo de permutação de colunas, famílias de ajuste, identidade de objetos, dependência de delineamento e diferença do Psi em espectros compactos com zeros estruturais omitidos.
3. Métricas das variáveis: denominadores, invariantes, contribuição percentual, comunalidade, métricas da geometria clássica e rotação.
4. Ovalles–Collins: Equação 2 do artigo fornecido, corte original 0.50 e extensão descritiva até 0.70, seleção estrita, limites, persistência, pares versus união; o G07 não reduz o número de variáveis distintas ao elevar o cutoff.
5. Ranking: contribuição ponderada e comunalidade proporcionais na ACP de correlação, saturação e empates de persistência, complete linkage, consenso de níveis e avaliação externa do painel.

## Limitações e validação

Não houve mudança em estimadores. A única alteração R foi o identificador de versão e o reconhecimento explícito de objetos da R05 no registro de compatibilidade. Os capítulos anteriores permanecem byte a byte idênticos. Os exemplos foram conferidos contra as assinaturas e o código-fonte, mas sua execução, parse pelo R, renderização oficial com knitr, R CMD build/check e validação multiplataforma ficam pendentes. As figuras e tabelas são independentes; não há identidade de RNG entre R e Python nem calibração de testes inferenciais. As referências centrais foram identificadas externamente e a equação original foi conferida no PDF fornecido; a revisão bibliográfica integral da coleção continua pendente. A inspeção dos HTML foi estrutural, e os SVG foram renderizados em folhas de contato. A contagem de palavras mede extensão, não substitui revisão científica integral. Não se alega execução de skills personalizados indisponíveis ou de agentes independentes.

Próxima subfase: R07 (vinhetas 23–26, planos de bootstrap, alinhamento e subespaços, incerteza das contribuições e frequências Ovalles–Collins).
