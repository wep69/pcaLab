# Validação local no Windows 11 | 09E.2

Preserve a versão anterior e extraia o snapshot 0.8.0.9021. Em uma biblioteca isolada, instale as dependências declaradas no DESCRIPTION e o pacote-fonte. Não confunda o snapshot com o tarball produzido pelo R CMD build. Execute, em uma sessão R:

```r
source_dir <- normalizePath("pcaLab", mustWork = TRUE)
lib <- file.path(getwd(), "library-09E2")
dir.create(lib, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))
Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
install.packages(source_dir, repos = NULL, type = "source", lib = lib)
stopifnot(as.character(packageVersion("pcaLab")) == "0.8.0.9021")
stopifnot(length(getNamespaceExports("pcaLab")) == 117L)
rd <- list.files(file.path(source_dir,"man"), pattern="[.]Rd$", full.names=TRUE)
invisible(lapply(rd, tools::parse_Rd))
runner <- file.path(source_dir,"inst","validation","09E2","validar_exemplos_09E2.R")
rc <- system2(file.path(R.home("bin"),"Rscript.exe"),
              c("--vanilla", shQuote(runner), shQuote(source_dir),
                shQuote(file.path(getwd(),"logs-09E2")), "180"))
print(rc)
```

Revise `example_results.csv`, todos os logs e `sessionInfo.txt`. O runner isola cada tópico, analisa a sintaxe integral (incluindo exemplos manuais), executa a parte automática e registra dependências ausentes, avisos e timeout. A conclusão automática não certifica execução das guardas internas. Casos manuais requerem abertura e encerramento das aplicações separadamente. Use `help()` para executar os exemplos interativos, nunca os arquivos `.txt` do catálogo diretamente. Verifique `capabilities()` para dispositivos e WebGL no navegador. Teste os arquivos novos e colisões em diretórios temporários. Para uma validação científica, use o número de reamostragens adequado ao objetivo e aos diagnósticos; o B pequeno nos exemplos é apenas teste de fluxo.

Antes do fechamento, execute os testes testthat, `R CMD build pcaLab` e `R CMD check --as-cran` sobre o arquivo efetivamente gerado. Registre todas as falhas; não trate guardas puladas como testes aprovados. Compare o manual nativo com a edição independente em `docs/manual`. Em roxygen2, regenere apenas em cópia e compare o diff, pois algumas documentações foram mantidas manualmente em fases anteriores. Não foram executados comandos R neste ambiente.
