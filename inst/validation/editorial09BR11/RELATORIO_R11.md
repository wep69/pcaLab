# pcaLab | Subfase 09B-R11 | Integração documental

Base: pcaLab 0.8.0.9017, SHA-256 `526d4803c6934c402bd74ff44a801c6a161e3ed8cfecbfaaa0098ce07903e737`. Nova versão candidata: 0.8.0.9018.

## Entregas

| Indicador | Resultado |
|---|---:|
| Vinhetas originais preservadas | 40 |
| Edições HTML das vinhetas | 40 |
| Páginas HTML (inclui demonstração 3D herdada) | 45 |
| Figuras SVG distintas referenciadas | 263 |
| Referências a figuras | 274 |
| SVG suplementares não referenciados diretamente | 2 |
| Exercícios numerados e soluções extraídos | 200 |
| Blocos R inventariados | 769 |
| Funções públicas com chamada detectada nos blocos | 117/117 |
| Funções com documentação Rd presente | 117/117 |
| Métodos S3 | 14 |
| Bibliografias reunidas | 12 |
| Entradas bibliográficas antes/depois da deduplicação | 187/39 |
| Chaves e DOI explícitos por capítulo (registros) | 120 |
| Registros sem correspondência local | 0 |
| Dados sintéticos com SHA-256 correspondente ao registro | 12/12 |
| HTML carregados no Chromium (exceto WebGL) | 44/44 |
| Páginas com avisos Pandoc | 0 |
| Links locais quebrados na análise estrutural | 0 |

## Decisões e limites

- A documentação de leitura foi regenerada dos Rmd, sem executar blocos R. As 40 fontes, estimadores, testes, manual e NAMESPACE foram preservados byte a byte. Em R/compatibility.R, somente a versão de criação e a lista de versões reconhecidas foram atualizadas.
- A bibliografia integrada prioriza o arquivo de referências existente e deduplica por DOI normalizado ou chave quando não há DOI. Todos os originais e aliases foram preservados. A leitura de DOI com parênteses foi corrigida. A correspondência de 120 registros é local e não equivale à verificação externa da exatidão das referências ou à auditoria de citações autor-data não explicitadas por chave/DOI.
- O caderno reúne os cinco exercícios numerados por vinheta, com as soluções correspondentes; os enunciados dependentes de casos remetem ao capítulo. O inventário R é lexical; não comprova que os exemplos podem ser executados isoladamente. Não foram produzidas novas estimativas científicas.
- O Chromium foi utilizado para carregar o conteúdo dos HTML sem rede externa, verificando títulos e imagens. A abertura por HTTP local foi bloqueada pela política do ambiente. A navegação foi verificada estaticamente, e a inspeção visual foi amostral. WebGL e revisão visual integral continuam pendentes.
- O site pkgdown não foi reconstruído; docs/articles contém as novas edições, mas os demais arquivos são históricos. A estrutura, tamanho e exclusões de build deverão ser revisados em 09E.
- Os skills científicos personalizados não foram executados nesta subfase. Procedimentos diretos em Python/Pandoc/Chromium foram empregados. A validação em R e a auditoria metodológica completa seguem pendentes.

## Próxima subfase

09B-R12: auditoria científica, matemática, bibliográfica, pedagógica e documental das 40 vinhetas. Verificar as fórmulas, interpretações, qualidade das referências, consistência dos exemplos com as assinaturas, alegações de validação e rastreabilidade das figuras e benchmarks. Encerrar 09B após registrar ou corrigir os achados, mantendo a validação em R na fase 10A.
