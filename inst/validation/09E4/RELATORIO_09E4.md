# pcaLab | 09E.4 — Atlas de figuras científicas

**Base:** 0.8.0.9022. **Snapshot:** 0.8.0.9023.

## Resultado
Inventário dos 265 SVG nas fontes das vinhetas: 225 figuras científicas, com 225 hashes distintos, e 40 infográficos conceituais preservados para a 09E.8. Foram organizadas 11 famílias temáticas, priorizando o capítulo de origem e o conteúdo da figura para a coleção integradora e os recursos históricos. Há 223 figuras com vínculo direto às vinhetas e duas figuras históricas sem vínculo direto. A edição PDF A4 horizontal tem 227 páginas, uma por figura mais capa e índice, com 238 marcadores e 11 links no índice. O HTML contém 225 figuras incorporadas, busca textual, legendas, proveniência, vínculos temáticos para 45 funções públicas e links aos arquivos de evidência.

## Rastreabilidade
As 218 figuras R02–R10 têm indicação do gerador independente original. Para as sete figuras 09B históricas, o gerador específico não foi localizado. O ZIP contém cópias das figuras científicas, scripts originais, receitas por capítulo, fontes Rmd de consulta, dados e referências numéricas selecionadas, e a demonstração 3D arquivada. Os Rmd nesse ZIP servem para consulta; o snapshot completo contém também os 40 infográficos e demais dependências. As indicações de API são remissões temáticas, não equivalência comprovada entre os gráficos independentes e os motores R.

## Auditoria
Os 225 SVG foram parseados e convertidos em objetos PDF vetoriais via CairoSVG, sem falhas. As 227 páginas foram renderizadas via PyMuPDF em painéis de miniaturas; inspeção visual amostral. O HTML foi verificado estaticamente: 225 imagens incorporadas com hashes idênticos aos SVG, IDs únicos e nenhum link local quebrado no ZIP. A busca interativa não foi executada em navegador nesta fase. Não foram recalculados dados ou reexecutados os geradores históricos. A classificação é editorial e não pretende comprovar as 100 modalidades planejadas originalmente. R, validação científica integral, WebGL e testes de publicação permanecem pendentes. Skills científicos personalizados não executados diretamente.

## Continuidade
09E.5: atualizar o pkgdown e integrar links para o atlas, manual e cheatsheets; a reconstrução nativa do site depende de R.
