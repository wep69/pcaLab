# pcaLab | Relatório 09E.2

Versão 0.8.0.9021, snapshot cumulativo derivado de 0.8.0.9020.

## Escopo e resultados

Auditoria documental das 117 funções exportadas. Inventário de três usos candidatos por tópico (351 descrições), 382 chamadas lexicais ao total, contra 357 no snapshot anterior. As 25 novas chamadas estão distribuídas em 21 tópicos ampliados; dois tópicos adicionais receberam correções de exemplos (Holm e sementes de estabilidade). Chamadas auxiliares dentro de um fluxo não são casos independentes. Oito chamadas são reservadas à interação manual ou à execução não automática; 35 tópicos têm guardas explícitas de dependências opcionais. Nove tópicos de configuração, geração de dados ou aplicações têm contraste de uso/configuração, não de estimador.

## Alterações prioritárias

- Clustering de perfis médios e observações individuais em dados agronômicos sintéticos, sem equiparar partições de unidades diferentes.
- Dados e visualizações tridimensionais de médias com repetições suplementares; alternativas estáticas para impressão.
- Gráficos e tabelas de contribuições e Ovalles-Collins com bootstrap, distinguindo frequência condicional, elegibilidade e intervalos. O número pequeno de reamostragens é didático, não adequado para inferência final.
- Controles negativos para confirmação do plano de bootstrap, identidades duplicadas e metadados incompatíveis, suporte da matriz de consenso e cabeçalho gráfico inválido.
- Exportação em lote com colisão de destino; seleção de motor disponível; exemplos de referência broken-stick e diagnóstico agronômico.
- Correção da saída do exemplo de Holm para `variable_correlation_q`, em vez de `axes`. Sementes explícitas adicionais nos exemplos de estabilidade condicional.

As alterações foram replicadas nos blocos Rd e roxygen correspondentes. Os arquivos executáveis R são idênticos após retirada das linhas de comentário, e NAMESPACE, testes e vinhetas foram preservados byte a byte. A edição HTML do manual foi atualizada e seu PDF possui 131 páginas. O catálogo HTML apresenta os três usos descritos e os trechos-fonte de cada tópico. As chamadas são candidatos à validação, não resultados executados. A classificação editorial de contrastes não prova que cada exemplo funcione ou tenha aplicação científica independente.

## Pendências

R não disponível neste ambiente. Executar `tools::parse_Rd`, exemplos, testes, motores opcionais, interfaces manuais e R CMD check na fase 10A. Verificar todas as condições de guarda e capacidades gráficas, não somente o código de saída. A auditoria é lexical e documental, não análise sintática R completa. A visualização do PDF foi amostral. Os skills científicos personalizados não estavam disponíveis diretamente. A correção de aliases S3 e grupos pkgdown será tratada na 09E.5/10A; não foram modificados os estimadores. Os 21 aumentos de contagem no inventário do manual em relação à 09C são mudanças esperadas, não falhas.
