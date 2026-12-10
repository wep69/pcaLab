# Validação local no Windows 11 | R12

A versão 0.8.0.9019 é um snapshot, não um pacote construído pelo R CMD build. Preserve o R11 como baseline. Extraia o TAR.GZ em um diretório curto (por exemplo C:/pcaLab_dev). Instale R e Rtools compatíveis e todas as dependências necessárias para o escopo testado. Em terminal R, execute `install.packages("remotes")` e `remotes::install_local("C:/pcaLab_dev/pcaLab", dependencies=TRUE, upgrade="never")`. Reinicie o R antes de testar.

1. Execute `source(system.file("validation", "editorial09BR12", "validar_R12.R", package="pcaLab"))` e guarde a saída.
2. Execute `testthat::test_local("C:/pcaLab_dev/pcaLab")`; registre falhas, skips, warnings e sessionInfo. Não interprete skips como aprovação.
3. Execute cada exemplo da API e cada bloco de aplicação dos 40 capítulos com seu contexto e dependências; os exemplos têm `eval=FALSE` por padrão. Não force a execução conjunta de blocos interativos, negativos ou deliberadamente inválidos.
4. Reexecute os protocolos de calibração e benchmarks da fase 09A. Use `benchmark_09A_R12.R` após ler suas opções e limites. Avalie cobertura condicional e conjunta, erro tipo I, poder, recuperação dos grupos, tempo e memória.
5. Gere as vinhetas com knitr/rmarkdown, confira a visualização integral e os widgets WebGL. Execute `R CMD build pcaLab` e `R CMD check --as-cran` no tarball resultante, usando o terminal com R no PATH. Registre a versão e SHA-256 do artefato efetivamente verificado.

Os critérios completos de distribuição serão consolidados na 09E e executados na fase 10. Não publique a versão até resolver os bloqueios críticos.
