# pcaLab | 09E.6 — Tutorial integrador

Versão candidata: **0.8.0.9025**. Base: 0.8.0.9024 (09E.5).

## Entrega

A vinheta v00 foi republicada em inglês, preservando integralmente a fonte Rmd, os 13 blocos temáticos, as 23 figuras de referência e o infográfico conceitual, os 30 blocos de código, os cinco fluxos de análise e os cinco exercícios com soluções. A contagem histórica R02 é 12.422 palavras narrativas. A nova edição acrescenta identificação editorial e um apêndice navegável, sem reescrever o conteúdo científico. A errata coletiva referente a Fisher et al. foi incorporada à bibliografia da edição derivada usando a entrada auditada na R12.

PDF A4: 54 páginas, 56 marcadores, equações LaTeX tipográficas, conversão das figuras SVG em PDF e preservação dos componentes vetoriais quando presentes na fonte. Seis objetos de imagem foram identificados no PDF; não se declara que todas as figuras sejam integralmente vetoriais. HTML: 24 SVG com bytes originais incorporados, 196 expressões MathML (18 destacadas), 22 entradas bibliográficas, 30 blocos R e links internos válidos. A edição independente não embute as outras 39 vinhetas; os números e nomes dos arquivos identificam os tutoriais, e a página docs/tutorial/index.html os vincula ao portal.

## Verificação

Foram aprovados 20 recálculos independentes (álgebra dos exercícios, G07, G02, G03, G09). A comparação do espectro e dos autovetores utiliza decomposição espectral; os perfis ajustados G03 usam uma parametrização de indicadores completa e pseudoinversa; a silhueta G09 utiliza implementação independente. Não constituem validação da implementação R. As 54 páginas foram renderizadas e inspecionadas em miniaturas; a revisão textual integral não foi refeita. O HTML carregou no Chromium em modo offline e as 24 imagens foram decodificadas. A inspeção estrutural não encontrou vínculos internos quebrados.

## Preservação e decisões

NAMESPACE, R/, man/, tests/ e vignettes/ foram comparados byte a byte com a versão anterior. A edição derivada e o portal foram atualizados; a vinheta Rmd original permanece com a identificação histórica R02 e sua bibliografia original. O identificador interno de versão dos objetos permanece o do esquema anterior, sem alterações de código executável. A revisão bibliográfica externa integral continua pendente. O R, o pkgdown nativo e os skills científicos personalizados não foram executados nesta subfase. As etapas 09E.7, 09E.8 e 09E.9 continuam pendentes.
