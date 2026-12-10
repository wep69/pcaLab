# Validação local no Windows 11 | 09E.7

1. Extraia `pcaLab_0.8.0.9026_source_09E7.tar.gz` em pasta nova. Preserve a versão 09E.6. Instale R, as dependências declaradas e Rtools compatível, se necessário. Use biblioteca isolada.
2. Abra `pcaLab/docs/exercises/index.html`. Confira o acesso ao PDF, HTML, inventários e 40 capítulos de origem. O HTML individual pode ser lido sem internet. Teste os painéis de solução e o sumário.
3. No PDF, verifique os 200 exercícios e respectivas soluções, equações, marcadores e legibilidade. O CSV `exercise_inventory_09E7.csv` indica a fonte e a linha de cada enunciado e solução. Abra as vinhetas correspondentes para recuperar dados, figuras e hipóteses dos exemplos.
4. No PowerShell, a partir da pasta que contém `pcaLab`, execute:

```powershell
R CMD build pcaLab --no-build-vignettes
R CMD INSTALL pcaLab_0.8.0.9026.tar.gz
Rscript pcaLab/inst/validation/09E7/validar_exercicios_09E7.R pcaLab
```

O script verifica versão, inventário, arquivos-fonte e sintaxe das receitas de R11; não executa automaticamente as receitas interativas nem garante correção das soluções. Em cada exercício computacional, recupere a seção referenciada da vinheta, execute os blocos necessários em ambiente descartável, registre resultados, dependências e avisos, e compare com a solução. Não execute indiscriminadamente scripts de geração de relatórios ou lançamento de apps. Rode os testes integrais na fase 10A, incluindo `R CMD check`, testes de exemplos, construção das vinhetas e validação de motores opcionais.

## Reprodução independente da edição

O ZIP de documentação contém `build_exercises.py`, `breakcode.lua`, `check_numeric.py` e `check_html.py`. Com Python, beautifulsoup4, NumPy, scikit-learn, Pandoc, XeLaTeX e fontes DejaVu disponíveis, execute `python build_exercises.py <pcaLab> <nova-pasta-saida> <nova-pasta-trabalho>`. Execute `python check_numeric.py numeric_audit.csv` para repetir os 60 recálculos. O script opcional de teste HTML usa Playwright e Chromium; ajuste o caminho do navegador ao ambiente Windows. Esses procedimentos não substituem a validação em R.
