# pcaLab | 09E.5

Base: 0.8.0.9023. Snapshot cumulativo: 0.8.0.9024. Escopo: modernização documental e preparação de pkgdown, sem execução em R.

- Configuração explícita de 117 funções públicas, mais tópico do pacote, em 11 grupos; 40 vinhetas em sete grupos. Quatro funções anteriormente sem classificação explícita foram incluídas.
- Cinco aliases S3 de clustering acrescentados aos Rd e vinculados aos blocos roxygen por `@rdname`. As 14 assinaturas registradas possuem aliases explícitos. O código executável é preservado.
- Portal HTML independente reconstruído: 117 páginas de funções, tópico geral, aliases e pesquisa local. As 40 edições de leitura, 200 exercícios, manual 09E.2, 12 cheatsheets, atlas de 225 figuras, bibliografia R12 e evidências estão acessíveis pelo portal. O manual consolidado anterior é identificado pela sua versão histórica, e as páginas individuais atuais documentam os novos aliases.
- Os links do atlas antes dependiam de arquivos fora de `docs/`. Os alvos foram reunidos em `docs/evidence/` e os caminhos foram atualizados. Os arquivos SVG originais das vinhetas não foram alterados.
- Metadados de build pkgdown antigos removidos para não simular geração nativa. `docs` e `pkgdown` foram incluídos em `.Rbuildignore`; o material permanece no snapshot e no ZIP do site, mas não é copiado ao pacote instalado pelo build padrão.
- Auditoria estrutural: 196 HTML ativos (excluindo evidências históricas), 11.548 vínculos locais verificados, 19 referências cruzadas corrigidas, zero destinos/fragmentos locais inválidos encontrados. 354 URIs externas ou de dados não foram verificadas nessa contagem. A renderização de dez páginas selecionadas e a pesquisa foram conferidas por carregamento de conteúdo no Chromium. A navegação file:// foi bloqueada por política do ambiente; não equivale a teste de navegação real. O inventário de navegador distingue imagens lazy das verificadas por decodificação.
- O script R prepara build nativo em cópia descartável, anexa os recursos após build e exige diretório de destino novo. Não executado por indisponibilidade de R; nenhum deploy realizado. O site offline não é saída nativa de pkgdown. Sete figuras históricas continuam sem gerador identificado. Skills científicos personalizados não foram executados diretamente.

Próxima etapa: 09E.6, tutorial integrador em PDF e HTML.
