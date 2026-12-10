# Validação local no Windows 11 | 09E.1

## 1. Preparação

Extraia `pcaLab_0.8.0.9020_source_09E1.tar.gz` em uma pasta de trabalho, preservando a pasta interna `pcaLab`. Use uma biblioteca R de validação isolada, com versão compatível de R, Rtools e dependências. Abra o terminal na pasta que contém `pcaLab`. Os comandos abaixo serão executados na fase 10A; não foram executados neste ambiente.

## 2. Verificação da documentação-fonte

No R, a partir da pasta que contém `pcaLab`:

```r
source_dir <- normalizePath("pcaLab", mustWork = TRUE)
rd <- list.files(file.path(source_dir, "man"), pattern = "[.]Rd$", full.names = TRUE)
stopifnot(length(rd) > 0L)
parsed <- lapply(rd, tools::parse_Rd)
stopifnot(length(parsed) == length(rd))
```

Na biblioteca isolada, instale o snapshot e confira a API:

```r
install.packages(source_dir, repos = NULL, type = "source")
stopifnot(as.character(packageVersion("pcaLab")) == "0.8.0.9020")
exports <- getNamespaceExports("pcaLab")
stopifnot(length(exports) == 117L)
print(help("pca_ovalles_collins", package = "pcaLab"))
```

Se houver divergência, registre `sessionInfo()`, versão do R, comando, mensagem e arquivo afetado. Não altere o número esperado apenas para forçar a aprovação. Execute `R CMD build pcaLab` e, sobre o TAR.GZ produzido pelo R, `R CMD check --as-cran <arquivo-produzido>`; para o manual nativo, `R CMD Rd2pdf --output=pcaLab_native_manual.pdf pcaLab`. O último requer uma instalação LaTeX funcional. Use roxygen2 somente em cópia de trabalho e compare o diff dos arquivos regenerados, sem sobrescrever silenciosamente a documentação consolidada.

## 3. Edição de leitura

Abra `docs/manual/pcaLab_reference_manual.html`; teste pesquisa e navegação sem acesso à internet. Abra `docs/manual/pcaLab_reference_manual.pdf` e confira visualmente fórmulas, quebras, tabelas, código e links. Compare com `help()` e com o PDF nativo. Os inventários em `inst/validation/09E1` permitem rastrear os tópicos, argumentos e pendências.

## 4. Próximas verificações

Na 09E.2 revisar efetivamente a diversidade dos três exemplos por função, dependências opcionais, condições de execução e chamadas interativas. Na 09E.5 atualizar grupos e referências do pkgdown. Não interpretar a contagem de chamadas como validação científica.
