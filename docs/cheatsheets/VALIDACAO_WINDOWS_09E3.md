# Validação local da subfase 09E.3 (Windows 11)

1. Instale R e as dependências do pacote, incluindo os motores opcionais desejados (ggplot2, cluster, dbscan, emmeans, lme4, plotly, shiny, rmarkdown e Pandoc, conforme os exemplos). Registre versões com `sessionInfo()`.
2. Extraia o TAR.GZ cumulativo em uma pasta de trabalho. No terminal, execute `R CMD build pcaLab` e instale o tarball construído em uma biblioteca de teste. Confirme `packageVersion("pcaLab") == "0.8.0.9022"`.
3. Extraia o ZIP documental. Na raiz da coleção, execute `Rscript validar_cheatsheets.R scripts`. O script usa ambiente novo por guia, registra erros e avisos e não abre servidores Shiny. Dependências opcionais não instaladas implicam trechos ignorados; não constituem aprovação desses recursos.
4. Inspecione os resultados, as figuras e os arquivos temporários. O código usa números pequenos de simulações para demonstração; não use seus resultados como calibração inferencial. Confirme especialmente estimabilidade de médias ajustadas, elegibilidade bootstrap, algoritmos opcionais, gráficos Plotly e exportação.
5. Abra `pcaLab_cheatsheets_12.pdf` e `index.html` (mantenha a pasta `pdf/`). Confira impressão A4 horizontal, navegação e leitura das expressões. Registre qualquer divergência.
6. Execute os testes anteriores, exemplos do manual e `R CMD check --as-cran` na fase 10. Preserve o log de instalação e os resultados; o snapshot fornecido não é um artefato produzido por `R CMD build`.
