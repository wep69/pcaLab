# Validação local Windows 11 | 09B-R04

1. Instale R e, se necessário, Rtools da versão correspondente. Extraia o TAR.GZ numa pasta curta, sem espaços especiais. Em PowerShell, na pasta que contém `pcaLab`, execute `R CMD build pcaLab` e `R CMD INSTALL pcaLab`. Instale as dependências declaradas em DESCRIPTION. Os exemplos podem exigir dependências opcionais; consulte `pca_capabilities()`.
2. Extraia o ZIP documental. Na pasta extraída, execute `Rscript validar_R04.R scripts` para verificar sintaxe dos seis scripts novos. Execute `Rscript validar_R04.R scripts run` para testar cada roteiro em um processo separado. Registre saídas, erros, avisos e `sessionInfo()`. Os exemplos históricos dos Rmd não fazem parte desses seis scripts e devem ser conferidos separadamente.
3. Para reproduzir as figuras independentes, instale numpy, scipy, pandas, matplotlib, scikit-learn e execute `python build_reference_figures.py CAMINHO/pcaLab/inst/validation/editorial09BR01 figuras_local` (ver assinatura e dependências no script; confira os CSV de referência). Não compare sinais arbitrários de autovetores: use distâncias, projetores e espectros.
4. Renderize os Rmd após instalar knitr/rmarkdown; as edições de leitura têm chunks deliberadamente não executados. Rode os exemplos completos, observando os backends opcionais e os limites dos métodos. Execute `R CMD check` no pacote construído; não interprete as auditorias Python como substitutas de R CMD check.
5. Abra html/index.html após extrair o ZIP. Confira equações, legendas, navegação e referências. O requisito editorial 50–60% ainda está pendente nas seis vinhetas.

Nenhuma execução R foi efetuada neste ambiente. Não publique a versão como validada sem completar estes testes.
