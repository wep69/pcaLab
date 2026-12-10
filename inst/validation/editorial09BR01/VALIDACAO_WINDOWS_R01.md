# Validação local Windows 11: 09B-R01

1. Extraia o TAR.GZ em uma pasta de trabalho. Confirme a versão 0.8.0.9005 em DESCRIPTION. Instale R e, quando necessário, Rtools compatível com a sua versão do R. Abra PowerShell com Rscript no PATH.
2. Execute `R CMD INSTALL pcaLab` na pasta que contém o código-fonte extraído. Caso não seja possível instalar, registre a saída integral; não marque o teste como aprovado.
3. Execute `Rscript validar_datasets_R01.R` a partir do ZIP documental extraído. O script usa os arquivos instalados em `system.file("validation", "editorial09BR01", package="pcaLab")` e verifica 12 contratos de dados. Isso não atesta pressupostos de inferência.
4. Consulte `dataset_registry.csv`, `variable_dictionary.csv`, `vignette_blueprints.csv` e `reference_ledger.csv`. Verifique que dados G02/G03/V1–V4 têm unidades genéricas e que o rendimento em G07 não integra a ACP ativa.
5. Para reproduzir a geração independente, use Python 3 com numpy e pandas. `python build_editorial_R01.py CAMINHO_PCALAB_09D PASTA_NOVA` reconstrói os CSV, planos-base e auditoria inicial. `finalize_R01.py` documenta a atualização da bibliografia e versão, mas altera o diretório-fonte; execute somente sobre cópia descartável da versão 09D, após revisar a localização dos arquivos. Os CSV finais distribuídos são os artefatos canônicos. A execução da geração é separada dos testes em R.
6. A renderização oficial e o R CMD check de todas as vinhetas não são critérios encerrados nesta subfase. Não interpretar o conteúdo das prévias HTML 09D como resultados R executados.
