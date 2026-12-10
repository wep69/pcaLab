# Validação local no Windows 11 | 09E.8

1. Extraia o TAR.GZ de desenvolvimento `pcaLab_0.8.0.9027_source_09E8.tar.gz` em pasta nova. Preserve o snapshot 09E.7.
2. Abra `pcaLab/docs/infographics/index.html`. Confira a navegação das 40 figuras, os respectivos capítulos e funções, o PDF e as notas metodológicas.
3. Abra o HTML autocontido individual e teste a busca por `pca_boot_oc` (um resultado), o filtro `Bootstrap and uncertainty` (quatro resultados) e a restauração dos 40 itens. Salve um SVG original e compare o SHA-256 com `inventory_09E8.csv`.
4. No PDF, confirme 40 páginas e 40 marcadores, a sequência v00 a v39, a legibilidade em zoom e a preservação de símbolos matemáticos. Os diagramas são esquemáticos e não evidências de execução do R.
5. No PowerShell, a partir da pasta que contém `pcaLab`, compare os hashes originais:

```powershell
Import-Csv pcaLab/inst/validation/infographics09D/inventory.csv | ForEach-Object {
    $actual = (Get-FileHash -Algorithm SHA256 (Join-Path 'pcaLab/vignettes/figures09D' $_.svg)).Hash.ToLowerInvariant()
    if ($actual -ne $_.sha256.ToLowerInvariant()) { throw "Hash incorreto: $($_.svg)" }
}
```

6. Para reproduzir a edição em uma pasta nova, instale Python, Cairo/CairoSVG, PyMuPDF, Pillow e fontes DejaVu Sans. No Windows, a instalação do Cairo pode exigir bibliotecas externas; siga as instruções do fornecedor. Execute:

```powershell
python pcaLab/inst/validation/09E8/build_infographics.py pcaLab saida_09E8 --qa qa_09E8
```

O script usa as fontes preservadas e verifica hashes, vínculos, fórmulas numéricas selecionadas e estrutura vetorial. O teste opcional do HTML exige BeautifulSoup, Playwright e Chromium; ajuste o caminho do executável em `check_html.py` para a instalação local. O arquivo reproduzido pode ter diferenças de metadados de PDF, fontes ou conversor, sem implicar diferença de conteúdo.

7. A fase de validação R não é substituída por estas verificações. Após instalar R, Rtools compatível e dependências, execute em ambiente isolado:

```powershell
Rscript pcaLab/inst/validation/09E8/validar_infograficos_09E8.R pcaLab
R CMD build pcaLab --no-build-vignettes
R CMD INSTALL pcaLab_0.8.0.9027.tar.gz
```

A construção preliminar sem vinhetas não equivale ao check completo. Na fase 10A, construa as vinhetas nativas, execute testes, exemplos e `R CMD check`, incluindo dependências opcionais e reconstrução pkgdown. O script R desta subfase só verifica o inventário e os vínculos da fonte; não valida a inferência.
