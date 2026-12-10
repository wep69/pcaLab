# pcaLab | 09B-R05 final, edição reconstruída

Versão 0.8.0.9012. A edição interrompida da R05 não estava disponível como pacote-fonte ou coleção Rmd. Somente inventários e folhas de contato foram recuperáveis. A reconstrução partiu do último pacote íntegro, 0.8.0.9010 (R04C), conservando os seis capítulos iniciais e ampliando-os. Não é uma recuperação byte a byte da R05 interrompida. A nova numeração distingue este snapshot.

## Resultados

- Seis vinhetas ampliadas, em inglês: 12 a 17.
- 39.090 palavras de narrativa (31.997 acrescentadas relativamente à R04C); seis de seis dentro da faixa 6.211–7.453 palavras, com referência na integradora de 12.422 palavras. O critério de contagem exclui blocos de código, fórmulas delimitadas, imagens e linhas de tabelas. Referências bibliográficas estão fora do intervalo contado.
- 18 novos estudos de caso, 30 exercícios novos com soluções e 30 novos SVG de referência, além dos seis infográficos preexistentes.
- 48 métricas independentes em Python, 13 verificações numéricas independentes e 108 verificações estruturais agrupadas, todas aprovadas. A verificação estrutural inclui um controle agregado das verificações numéricas, portanto os quantitativos não devem ser somados como testes independentes.
- 20 blocos R novos de aplicação, além dos seis blocos de carregamento dos datasets; nenhum executado em R.
- Seis HTML autocontidos convertidos pelo Pandoc com SVG incorporado e MathML. As verificações de HTML foram estruturais; não substituem a inspeção visual integral em navegador.
- 117 funções públicas, 14 métodos S3, 34 vinhetas não modificadas, 40 infográficos originais, manuais e testes preservados por comparação com a base R04C. Nenhum estimador foi modificado; os únicos ajustes no código R de produção dizem respeito à identificação de versão e compatibilidade.

## Escopo científico

Contratos e identificadores; delineamento e permutabilidade; estimandos associados às repetições, médias e médias ponderadas; estimabilidade e blocos incompletos; ASCA e decomposição entre/dentro; projeção suplementar, centróides e subespaços. Dados sintéticos R01; referências numéricas independentes sem atribuição a execução do pcaLab. Bibliografia existente preservada; não houve revisão bibliográfica externa integral nesta etapa.

## Reprodução

Os arquivos Rmd e Markdown finais não contêm marcadores de montagem pendentes. A pasta `chapters` contém os insumos de composição, com marcadores resolvidos pelo script `assemble_R05.py`; estes não são as versões de leitura. Para reconstrução, extraia uma cópia nova da R04C, execute `build_reference.py` com a pasta do pacote e a pasta documental, depois execute `assemble_R05.py` com esses dois caminhos e o TAR.GZ da R04C. Dependências Python: NumPy, pandas, SciPy, Matplotlib, BeautifulSoup, tabulate; Pandoc para conversão. `validar_R05.R` destina-se à validação local, não foi executado aqui. A indisponibilidade do R impede certificar a execução dos exemplos, a compilação e o check oficial do pacote. Os skills científicos personalizados não foram utilizados diretamente.

## Estado

R05 atende aos requisitos editoriais quantitativos e estruturais definidos, com validação computacional em R pendente. 5/12 subfases editoriais concluídas; 18/40 vinhetas atingem o padrão de extensão. Próxima subfase: R06, vinhetas 18–22 (inferência, contribuição, seleção e Ovalles–Collins).
