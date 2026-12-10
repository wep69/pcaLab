# pcaLab | 09E.7: Caderno de exercícios resolvidos

Versão candidata: **0.8.0.9026**. Base: 0.8.0.9025 (09E.6).

## Escopo e método

A coleção reúne os cinco exercícios numerados de cada uma das 40 vinhetas Rmd atuais, em inglês. Os enunciados e as soluções foram extraídos diretamente das fontes e comparados com os 200 registros da auditoria R12. Todos os textos coincidem. Não foram reescritos nem acrescentados resultados inexistentes. As fontes Rmd continuam preservadas. Os exercícios não numerados, estudos de caso adicionais e trechos de código de contexto permanecem nas vinhetas.

Os identificadores V00-01 a V39-05 são estáveis. O inventário registra capítulo, tema, dificuldade sugerida, fonte e linhas exatas, funções explicitamente mencionadas, tópicos principais da API e situação da validação anterior. Sete rotas temáticas e três níveis editoriais orientam o estudo: 16 fundamentais, 125 intermediários e 59 avançados. A atribuição de dificuldade é uma decisão pedagógica desta edição, não uma medida validada. Uma busca por referências explícitas a casos, conjuntos Gxx e exemplos anteriores sinalizou 28 exercícios possivelmente dependentes de contexto; outros também podem requerer consulta ao capítulo. Para evitar duplicações, as tabelas e figuras dos capítulos não foram incorporadas ao caderno: a página do portal oferece os 40 vínculos e a coleção de fontes contém o contexto integral.

## Entregas e controles

PDF A4 de 56 páginas, 43 marcadores, 200 identificadores e 200 seções de solução localizados na extração textual. Todas as páginas foram renderizadas e inspecionadas em miniaturas, com amostras em resolução ampliada. O log final de composição não apresenta avisos de caracteres ausentes nem caixas horizontais excedendo as margens. A primeira composição foi substituída por uma versão contínua para reduzir páginas parcialmente vazias. O HTML autocontido tem 186 expressões MathML e 200 painéis de solução, inicialmente abertos e recolhíveis individualmente. Carregamento offline e abertura/recolhimento do primeiro painel foram testados no Chromium. Os links internos foram verificados estruturalmente.

A auditoria complementar aprovou 60 recálculos numéricos selecionados em Python, incluindo geometria, critérios de seleção, delineamentos, bootstrap, clustering, exportação e planejamento Monte Carlo. As comparações respeitam o arredondamento das soluções de origem. São verificações independentes de quantidades selecionadas, não execução dos exercícios em R ou revisão matemática exaustiva. O código executável, NAMESPACE, arquivos Rd, testes e vinhetas foram preservados byte a byte. A edição integra o portal offline, sem afirmar reconstrução nativa pelo pkgdown.

## Pendências

Executar as receitas pertinentes em R no Windows 11 com as dependências opcionais necessárias; revisar integralmente a matemática e a pedagogia das soluções; verificar os exercícios dependentes de casos no contexto das respectivas fontes; conferir a navegação do portal local. A classificação de dificuldade não foi submetida a avaliação por estudantes. O R, o pkgdown nativo e os skills científicos personalizados não foram executados diretamente. O snapshot é uma versão de trabalho, não um pacote produzido pelo R CMD build nem uma versão certificada para CRAN.
