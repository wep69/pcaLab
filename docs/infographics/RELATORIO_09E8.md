# pcaLab | Relatório técnico 09E.8

Versão-base: 0.8.0.9026 (09E.7). Versão editorial: 0.8.0.9027.

## Escopo e procedimento

Foram consolidados os 40 infográficos conceituais congelados da 09D, localizados em `vignettes/figures09D`. A sequência de v00 a v39 segue o inventário histórico em `inst/validation/infographics09D/inventory.csv`. Os títulos, desenhos, textos, fórmulas, cores e identificadores de versão histórica (0.8.0.9004) foram preservados byte a byte. Não foram criadas novas figuras nem substituídas as 225 figuras científicas do atlas 09E.4.

A edição PDF foi produzida por CairoSVG e concatenada por PyMuPDF, mantendo a proporção 8:5 (1200 × 750 pt), uma figura por página e 40 marcadores. Todas as páginas foram renderizadas para inspeção em miniaturas; amostra ampliada da figura 22 conferida. Não há objetos de imagem raster nas páginas PDF. A edição HTML incorpora os SVG originais, permite pesquisa por título, capítulo e função, filtragem por oito famílias temáticas e acesso ao SVG original para cada figura. Os links para as 40 vinhetas e as 91 funções distintas constam do índice do portal. O CSV registra SHA-256, regra-chave, título, limite de interpretação e nota editorial por figura.

## Revisão metodológica

As 40 regras-chave e textos foram lidos. A revisão de escopo está em `CONCEPTUAL_REVIEW.md` (em inglês) e nas notas do catálogo. Merecem atenção a convenção de entrada do Ward.D2, a condição de autovalor positivo para Ovalles-Collins, o sentido do denominador de permutações e reamostragens elegíveis, o tratamento de silhuetas indefinidas, a geometria comum de projeções e a diferença entre cobertura condicional, emissão e cobertura conjunta. Não se trata de revisão por pares nem de calibração estatística. O piloto citado na figura 40 corresponde ao cenário near_tie, PC1_contribution_V1, em `inst/validation/benchmark09A/reference/pilot_summary.csv` (113 cobertos entre 114 intervalos emitidos de 120 simulações independentes anteriores). Foram recalculadas oito relações numéricas simples; as ilustrações esquemáticas não são resultados nativos do pcaLab.

## Verificações e pendências

- 40/40 hashes iguais ao inventário 09D, sem duplicatas; 40/40 vínculos nas fontes Rmd; 91 funções distintas presentes na API pública.
- 40 páginas PDF, 40 marcadores, 40 renderizações; nenhum objeto de imagem raster detectado. Inspeção visual de todas as miniaturas e amostra ampliada, não certificação tipográfica exaustiva.
- 40 imagens HTML decodificadas em Chromium offline; pesquisa, filtro e restauração testados. Dados incorporados e links de obtenção do SVG conferidos por SHA-256. A transferência efetiva dos arquivos pelo navegador não foi testada.
- O código estatístico, manual Rd, testes, vinhetas e NAMESPACE permanecem protegidos por comparação de hashes no empacotamento.
- R, pkgdown nativo e skills científicos personalizados não executados. A fase 10 permanece necessária para validação dos estimadores, exemplos e motores opcionais. A revisão bibliográfica integral e inspeção gráfica completa em diferentes dispositivos também permanecem pendentes.

O snapshot TAR.GZ é uma cópia de desenvolvimento, não o artefato produzido por R CMD build. O portal é uma edição independente de leitura offline. A auditoria final cumulativa será conduzida na 09E.9.
