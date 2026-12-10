# Validação local | pcaLab 0.8.0.9018 | Windows 11

## 1. Leitura e verificação documental

Extraia `pcaLab_09B_R11_documentacao.zip` com a estrutura de pastas preservada. Abra `html/index.html` em Edge ou Chrome, depois uma vinheta de cada bloco, os catálogos de funções e figuras e o caderno de exercícios. Verifique os links anterior/próximo, os sumários expansíveis, a matemática MathML, a legibilidade das figuras e as referências. Para o HTML 3D independente, confirme WebGL e a alternativa estática. Nenhum link externo é necessário para ler as vinhetas.

## 2. Preparação da validação em R (fase 10A)

Instale uma versão compatível do R, Rtools correspondente e as dependências declaradas em DESCRIPTION. Em uma biblioteca de teste isolada, instale o snapshot extraído, por exemplo, com `install.packages("C:/pcaLab/pcaLab", repos=NULL, type="source")`, se a pasta de origem tiver DESCRIPTION e NAMESPACE na raiz. Não confunda o snapshot com um pacote produzido por R CMD build. Registre `sessionInfo()` e versões de dependências.

Execute o script `scripts/validar_R11.R` com `Rscript`, após instalar a versão 0.8.0.9018. Ele confere a API declarada e a presença dos inventários instalados; não testa o comportamento numérico de todos os métodos. O script de benchmark adaptado `scripts/benchmark_09A_R11.R` deve ser executado com o procedimento de configuração e as dependências do protocolo 09A, preservando resultados e falhas. Não execute todos os 769 blocos em sequência sem ler as vinhetas: alguns dependem de estados anteriores, motores opcionais, exemplos deliberadamente inválidos ou aplicações interativas.

Na fase 10A, execute os testes testthat, os exemplos do manual, os casos de cada Rmd e os benchmarks com oráculos independentes. Faça `R CMD build` e `R CMD check --as-cran` do tarball gerado pelo R, após a auditoria R12 e a consolidação 09E. A versão 0.8.0.9018 ainda não foi construída nem validada pelo R. O diretório docs/articles agora tem edições de leitura; os demais arquivos do site ainda exigem reconstrução pkgdown. Avalie as exclusões de build e o tamanho do pacote na fase 09E.

## 3. Evidência a registrar

Versão, checksum do tarball, sistema operacional, dependências, testes aprovados/falhos, logs de renderização, resultados dos benchmarks, revisão de links e gráficos, e ocorrências em WebGL. Não converter testes não executados em aprovação.
