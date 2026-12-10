# Validação local — pcaLab 09E.6

## 1. Preparar

Extraia o snapshot `pcaLab_0.8.0.9025_source_09E6.tar.gz` para uma pasta nova. Não sobrescreva versões anteriores. Instale R, dependências declaradas no DESCRIPTION, Pandoc e Rtools correspondente à versão de R quando necessário. Use uma biblioteca de teste.

## 2. Instalação e verificações

Em PowerShell, substitua os caminhos pelos do seu PC. Execute na pasta acima de `pcaLab`:

```powershell
R CMD build pcaLab --no-build-vignettes
R CMD INSTALL pcaLab_0.8.0.9025.tar.gz
Rscript pcaLab/inst/validation/09E6/validar_tutorial_09E6.R
```

O snapshot entregue não foi produzido pelo R CMD build. A validação padrão confere a versão instalada, analisa a sintaxe da receita e compara o espectro de G07. Depois, revise as dependências opcionais e os destinos de arquivos da receita antes de executar `Rscript pcaLab/inst/validation/09E6/validar_tutorial_09E6.R --full` em diretório descartável. Registre saídas, avisos, falhas e `sessionInfo()`. A opção `--full` não garante execução de todas as ramificações opcionais.

## 3. Documentação

Abra `pcaLab/docs/tutorial/index.html` no navegador; teste o PDF, o HTML offline, o índice, as equações, as 24 figuras e os 39 vínculos. Compare os resultados com os valores sintéticos registrados. O HTML individual não exige internet para leitura. DOI externos exigem conexão.

Para reconstruir o site nativo, instale `pkgdown`, `rmarkdown` e as dependências e rode:

```powershell
Rscript pcaLab/inst/validation/09E6/build_pkgdown_09E6.R pcaLab site-09E6
```

O diretório de saída deve ser novo e externo ao código-fonte. A geração de exemplos Rd pode ser solicitada com `--examples`. A reconstrução nativa não foi executada nesta etapa. Não publique antes de conferir links, registros de avisos, exemplos e R CMD check.

## 4. Reprodução editorial independente (opcional)

Com Python, `cairosvg`, `beautifulsoup4`, Pandoc e XeLaTeX instalados, execute `python build_tutorial.py <pcaLab> <nova-pasta-saida> <nova-pasta-trabalho>`. O script usa fontes DejaVu disponíveis no ambiente de produção. Se necessário, instale fontes localmente pelos canais oficiais ou adapte o perfil tipográfico. Para a auditoria matemática, use `python check_numeric.py <pcaLab> numeric_audit.csv`, com NumPy, pandas, SciPy e scikit-learn.
