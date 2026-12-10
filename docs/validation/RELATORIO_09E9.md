# pcaLab | 09E.9: Consolidação da candidata 0.9.0

Base: snapshot 0.8.0.9027 (09E.8). Escopo: auditoria estática acumulada, preparação de validação nativa e congelamento de fonte. R e pkgdown não foram executados. Nenhuma publicação, submissão ou validação inferencial integral foi realizada.

## Resultados verificados nesta etapa

- 117 funções públicas, 14 métodos S3, 118 tópicos Rd (incluindo visão do pacote), 49 arquivos R e 48 arquivos de testes testthat.
- 40 vinhetas e classificação de 351 casos de utilização, com 382 chamadas demonstrativas inventariadas na 09E.2. Não se afirma que todas foram executadas ou que todos os contrastes sejam métodos estatísticos distintos.
- 225 figuras científicas e 40 infográficos: 265 hashes coincidentes com os inventários de origem; SVG bem-formados e sem duplicatas de hash. 200 exercícios (cinco por capítulo). 39 referências consolidadas; 31 ainda requerem revisão externa após a R12.
- 12 cheatsheets, 18 PDFs documentais (seis consolidados e 12 individuais; 532 páginas, contando duplicação das folhas individuais). PDFs preservados byte a byte em relação à 09E.8, sem nova revisão visual integral.
- Portal offline: 203 HTML ativos fora do acervo histórico; 12.471 vínculos locais verificados, nenhum inválido detectado. URLs externas e URIs de dados não testadas por esta verificação; não constitui teste de navegação nativa.
- Seis Imports e 30 Suggests; nenhuma referência qualificada a namespace externo não declarado encontrada nos 49 arquivos R (exceto base). Busca lexical, não prova de disponibilidade, uso condicional correto ou ausência de dependências dinâmicas.

## Correções e decisões

A função interna `.pca_fit_version()` estava fixada em 0.8.0.9019; o teste existente exige que o identificador de criação coincida com DESCRIPTION. Alteração para 0.9.0, com lista explícita de versões aceitas 0.8.0.9019 a 0.8.0.9027 e teste de regressão. Mantido schema 1 dos objetos pca_fit. A alteração afeta metadados de criação/relatórios, não fórmulas nem estimativas. Não reescreve objetos já salvos. A execução do teste permanece pendente. Dos 545 arquivos protegidos (R, Rd, testes, vinhetas, Shiny, referências e NAMESPACE), 543 são idênticos; os dois arquivos modificados são R/compatibility.R e tests/testthat/test-compatibility.R.

Atualizados DESCRIPTION, NEWS, README, configuração e página inicial do portal, LOCAL_VALIDATION.md, CRAN_SUBMISSION_CHECKLIST.md; novos drivers de preflight, validação nativa, exemplos, benchmark histórico e site. Drivers adaptados da 09E.2/R12/09E.6 mantêm versões originais arquivadas. A coleção documental mantém os identificadores históricos de cada edição. A lista de scripts históricos não constitui evidência de execução.

O pacote contém o acervo integral: docs é excluído do build nativo por .Rbuildignore, mas inst/validation ainda contém cerca de 12,65 MiB não comprimidos antes da 09E9. É necessário medir o tarball nativo e justificar ou reduzir a distribuição de evidências antes de submissão, mantendo o acervo separado e testando a política de exclusão. Não se afirma que a candidata esteja pronta para CRAN.

## Pendências críticas

Validação local de todos os motores, testes, exemplos, vinhetas, Shiny e WebGL; benchmark diferencial e calibração inferencial ampliada; revisão integral de literatura, equações e exercícios, sete figuras históricas sem gerador identificado; auditoria de tamanho e dependências; R CMD build/check, pkgdown nativo; validação multiplataforma e aprovação dos 14 gates. Os skills científicos personalizados não foram executados diretamente. A divisão do trabalho foi funcional, não execução de agentes independentes.

Fontes oficiais consultadas em 04/12/2026 para protocolo de submissão e reconstrução: https://cran.r-project.org/web/packages/policies.html ; https://cran.r-project.org/web/packages/submission_checklist.html ; https://pkgdown.r-lib.org/reference/build_site.html .

Próxima fase: 10A, validação local em Windows 11. Não iniciar 10D antes de aprovação das fases 10A, 10B e 10C.
