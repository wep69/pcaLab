from pathlib import Path
import csv,json,shutil,hashlib,tarfile,zipfile,sys,re
O=Path('/mnt/data/r11_delivery');P=Path('/mnt/data/r11_work/pcaLab');B=P/'inst/validation/editorial09BR11';V=P/'vignettes'; base=Path('/mnt/data/pcaLab_0.8.0.9017_source_R10_final.tar.gz')
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
a=json.loads((O/'audit.json').read_text()); browser=json.loads((O/'qa/browser_checks.json').read_text()); a['browser_loaded_pages']=browser['passed_pages'];a['browser_total_pages']=browser['total_pages'];a['webgl_retested']=False
figs=list(csv.DictReader((O/'figure_inventory_R11.csv').open())); used={x['path'] for x in figs}; extra=[]
for p in V.rglob('*.svg'):
 rel=p.relative_to(V).as_posix()
 if rel not in used:
  extra.append(dict(path=rel,sha256=sha(p),status='not referenced directly in chapter image syntax; retained'))
  d=O/'figures_not_linked'/rel;d.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,d)
with (O/'qa/figures_not_linked.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=['path','sha256','status']);w.writeheader();w.writerows(extra)
a['additional_unlinked_svg']=len(extra);a['total_svg_sources']=len(used)+len(extra)
# Supply independent evidence from the prior stages with original relative validation paths, except R11 outputs.
E=O/'evidence';E.mkdir(exist_ok=True)
for d in sorted((P/'inst/validation').iterdir()):
 if d.is_dir() and (d.name.startswith('editorial09BR') and d.name!='editorial09BR11' or d.name in ['benchmark09A','infographics09D','examples09C']):
  shutil.copytree(d,E/d.name,dirs_exist_ok=True)
# Keep original reference library untouched, add integrated library separately.
shutil.copy2(O/'references/REFERENCES_R11.bib',P/'inst/references/REFERENCES_R11.bib')
shutil.copy2(O/'references/REFERENCES_R11.json',P/'inst/references/REFERENCES_R11.json')
# Markdown bundle links refer to sibling HTML folder; package docs have both in same folder.
for p in (O/'md').glob('*.md'):
 s=p.read_text();s=re.sub(r'\]\(((?:v\d{2}-[^()\s]+|index|api|figures|exercises|frozen_scores_3d)\.html)(#[^()\s]*)?\)',lambda m:'](../html/'+m[1]+(m[2] or '')+')',s);p.write_text(s)
readme='''# pcaLab | Integrated collection (09B-R11)

Version: 0.8.0.9018 (development source snapshot; not an R-built release).

1. Extract the whole ZIP into a new directory. Open `html/index.html` in a modern browser. All 40 reading editions embed their figures and use MathML. The index, API catalogue, figure catalogue and solved exercises have local links. Do not move individual pages away from the collection if you need navigation.
2. `Rmd/`: original sources with relative figure and bibliography assets; `md/`: editable reading editions. `scripts/`: source-order R excerpts, not validated run-all scripts. Read the vignette and execute individual blocks in context. Setup chunks are commented out in the extracted scripts. Some examples need optional engines or interactive use.
3. `references/`: integrated BibTeX and CSL JSON, original bibliographies, alias map, inherited verification ledgers. Explicit keys and DOI links were matched locally, not verified against publishers anew.
4. `data/`: registry of 12 synthetic fixtures, dictionary and checksums. `evidence/`: independent numerical and graphical evidence, generation scripts, historical validation ledgers, and benchmark protocols from earlier phases. Nothing in this bundle asserts new R execution.
5. `qa/`: automated link and image audit, browser loading checks, preview screenshots, source changes and remaining tasks. `RELATORIO_R11.md` and `VALIDACAO_WINDOWS_R11.md` explain the scope and next actions.

The 3D demonstration was inherited from R10. WebGL is not certified here. The original R10 text and historical version statements in the sources have not been silently changed. The package site's other pkgdown pages remain historical until 09E.
'''
(O/'LEIA_ME.md').write_text(readme)
validation='''# Validação local | pcaLab 0.8.0.9018 | Windows 11

## 1. Leitura e verificação documental

Extraia `pcaLab_09B_R11_documentacao.zip` com a estrutura de pastas preservada. Abra `html/index.html` em Edge ou Chrome, depois uma vinheta de cada bloco, os catálogos de funções e figuras e o caderno de exercícios. Verifique os links anterior/próximo, os sumários expansíveis, a matemática MathML, a legibilidade das figuras e as referências. Para o HTML 3D independente, confirme WebGL e a alternativa estática. Nenhum link externo é necessário para ler as vinhetas.

## 2. Preparação da validação em R (fase 10A)

Instale uma versão compatível do R, Rtools correspondente e as dependências declaradas em DESCRIPTION. Em uma biblioteca de teste isolada, instale o snapshot extraído, por exemplo, com `install.packages("C:/pcaLab/pcaLab", repos=NULL, type="source")`, se a pasta de origem tiver DESCRIPTION e NAMESPACE na raiz. Não confunda o snapshot com um pacote produzido por R CMD build. Registre `sessionInfo()` e versões de dependências.

Execute o script `scripts/validar_R11.R` com `Rscript`, após instalar a versão 0.8.0.9018. Ele confere a API declarada e a presença dos inventários instalados; não testa o comportamento numérico de todos os métodos. O script de benchmark adaptado `scripts/benchmark_09A_R11.R` deve ser executado com o procedimento de configuração e as dependências do protocolo 09A, preservando resultados e falhas. Não execute todos os 769 blocos em sequência sem ler as vinhetas: alguns dependem de estados anteriores, motores opcionais, exemplos deliberadamente inválidos ou aplicações interativas.

Na fase 10A, execute os testes testthat, os exemplos do manual, os casos de cada Rmd e os benchmarks com oráculos independentes. Faça `R CMD build` e `R CMD check --as-cran` do tarball gerado pelo R, após a auditoria R12 e a consolidação 09E. A versão 0.8.0.9018 ainda não foi construída nem validada pelo R. O diretório docs/articles agora tem edições de leitura; os demais arquivos do site ainda exigem reconstrução pkgdown. Avalie as exclusões de build e o tamanho do pacote na fase 09E.

## 3. Evidência a registrar

Versão, checksum do tarball, sistema operacional, dependências, testes aprovados/falhos, logs de renderização, resultados dos benchmarks, revisão de links e gráficos, e ocorrências em WebGL. Não converter testes não executados em aprovação.
'''
(O/'VALIDACAO_WINDOWS_R11.md').write_text(validation)
rscript='''# R11: structural smoke test, to run locally after installation.
# Not executed in the authoring environment.
stopifnot(requireNamespace("pcaLab", quietly=TRUE))
stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9018")
root <- system.file("validation", "editorial09BR11", package="pcaLab")
stopifnot(nzchar(root))
api <- read.csv(file.path(root, "api_coverage_R11.csv"), stringsAsFactors=FALSE)
stopifnot(nrow(api)==117L, all(api$function. %in% getNamespaceExports("pcaLab")))
inv <- read.csv(file.path(root,"inventory_R11.csv"), stringsAsFactors=FALSE)
stopifnot(nrow(inv)==40L, !anyDuplicated(inv$id))
ex <- read.csv(file.path(root,"exercise_inventory.csv"), stringsAsFactors=FALSE)
stopifnot(nrow(ex)==200L, all(table(ex$chapter)==5L))
print(utils::sessionInfo())
message("Structural smoke test complete; statistical runtime validation remains separate.")
'''.replace('api$function.','api[["function."]]') # read.csv make.names('function') = 'function.'
# Use exact names instead of relying on make.names behavior.
rscript=rscript.replace('stringsAsFactors=FALSE)\nstopifnot(nrow(api)', 'stringsAsFactors=FALSE, check.names=FALSE)\nstopifnot(nrow(api)').replace('api[["function."]]','api[["function"]]')
(O/'scripts/validar_R11.R').write_text(rscript);shutil.copy2(O/'scripts/validar_R11.R',B/'scripts/validar_R11.R')
report=f'''# pcaLab | Subfase 09B-R11 | Integração documental

Base: pcaLab 0.8.0.9017, SHA-256 `{sha(base)}`. Nova versão candidata: 0.8.0.9018.

## Entregas

| Indicador | Resultado |
|---|---:|
| Vinhetas originais preservadas | {a['chapters']} |
| Edições HTML das vinhetas | {a['html_chapters']} |
| Páginas HTML (inclui demonstração 3D herdada) | {a['html_pages']} |
| Figuras SVG distintas referenciadas | {a['unique_figures']} |
| Referências a figuras | {a['figure_links']} |
| SVG suplementares não referenciados diretamente | {a['additional_unlinked_svg']} |
| Exercícios numerados e soluções extraídos | {a['exercise_pairs']} |
| Blocos R inventariados | {a['R_blocks']} |
| Funções públicas com chamada detectada nos blocos | {a['exports_with_code_calls']}/{a['exports']} |
| Funções com documentação Rd presente | {a['exports_with_manual']}/{a['exports']} |
| Métodos S3 | {a['S3']} |
| Bibliografias reunidas | {a['bib_sources']} |
| Entradas bibliográficas antes/depois da deduplicação | {a['bib_records']}/{a['canonical_bib_records']} |
| Chaves e DOI explícitos por capítulo (registros) | {a['citation_records']} |
| Registros sem correspondência local | {a['unmatched_citations']} |
| Dados sintéticos com SHA-256 correspondente ao registro | {a['dataset_hash_matches']}/{a['dataset_count']} |
| HTML carregados no Chromium (exceto WebGL) | {a['browser_loaded_pages']}/{a['browser_total_pages']} |
| Páginas com avisos Pandoc | {a['render_warning_pages']} |
| Links locais quebrados na análise estrutural | {a['broken_local_links']} |

## Decisões e limites

- A documentação de leitura foi regenerada dos Rmd, sem executar blocos R. As 40 fontes, estimadores, testes, manual e NAMESPACE foram preservados byte a byte. Em R/compatibility.R, somente a versão de criação e a lista de versões reconhecidas foram atualizadas.
- A bibliografia integrada prioriza o arquivo de referências existente e deduplica por DOI normalizado ou chave quando não há DOI. Todos os originais e aliases foram preservados. A leitura de DOI com parênteses foi corrigida. A correspondência de 120 registros é local e não equivale à verificação externa da exatidão das referências ou à auditoria de citações autor-data não explicitadas por chave/DOI.
- O caderno reúne os cinco exercícios numerados por vinheta, com as soluções correspondentes; os enunciados dependentes de casos remetem ao capítulo. O inventário R é lexical; não comprova que os exemplos podem ser executados isoladamente. Não foram produzidas novas estimativas científicas.
- O Chromium foi utilizado para carregar o conteúdo dos HTML sem rede externa, verificando títulos e imagens. A abertura por HTTP local foi bloqueada pela política do ambiente. A navegação foi verificada estaticamente, e a inspeção visual foi amostral. WebGL e revisão visual integral continuam pendentes.
- O site pkgdown não foi reconstruído; docs/articles contém as novas edições, mas os demais arquivos são históricos. A estrutura, tamanho e exclusões de build deverão ser revisados em 09E.
- Os skills científicos personalizados não foram executados nesta subfase. Procedimentos diretos em Python/Pandoc/Chromium foram empregados. A validação em R e a auditoria metodológica completa seguem pendentes.

## Próxima subfase

09B-R12: auditoria científica, matemática, bibliográfica, pedagógica e documental das 40 vinhetas. Verificar as fórmulas, interpretações, qualidade das referências, consistência dos exemplos com as assinaturas, alegações de validação e rastreabilidade das figuras e benchmarks. Encerrar 09B após registrar ou corrigir os achados, mantendo a validação em R na fase 10A.
'''
(O/'RELATORIO_R11.md').write_text(report)
for f in ['LEIA_ME.md','VALIDACAO_WINDOWS_R11.md','RELATORIO_R11.md','finalize_R11.py']:shutil.copy2(O/f,B/f)
for f in ['browser_check.py','browser_checks.json','figures_not_linked.csv']:shutil.copy2(O/'qa'/f,B/'qa'/f)
# Inventory final package delta from original tar, exact hashes.
with tarfile.open(base,'r:gz') as t:
 old={m.name.removeprefix('pcaLab/'):hashlib.sha256(t.extractfile(m).read()).hexdigest() for m in t.getmembers() if m.isfile()}
new={p.relative_to(P).as_posix():sha(p) for p in P.rglob('*') if p.is_file()}; assert not(set(old)-set(new));
assert all(new[k]==old[k] for k in old if k.startswith(('vignettes/','tests/','man/')) or (k.startswith('R/') and k!='R/compatibility.R') or k=='NAMESPACE')
assert all(new[k]==old[k] or k.startswith('docs/articles/') or k in ['DESCRIPTION','R/compatibility.R','NEWS.md'] for k in old)
a['modified_baseline_files']=sum(new[k]!=old[k] for k in old);a['removed_baseline_files']=0
a['original_tar_sha256']=sha(base);a['package_regular_files']=len(new); # audit file already exists
(O/'audit.json').write_text(json.dumps(a,indent=2));shutil.copy2(O/'audit.json',B/'audit.json')
# Final artifact archives, no temporary work or package tarballs inside docs zip.
T=Path('/mnt/data/pcaLab_0.8.0.9018_source_R11_final.tar.gz'); Z=Path('/mnt/data/pcaLab_09B_R11_documentacao.zip')
with tarfile.open(T,'w:gz') as t:t.add(P,arcname='pcaLab')
with tarfile.open(T,'r:gz') as t:
 members=[m for m in t.getmembers() if m.isfile()];assert len(members)==a['package_regular_files'];assert b'Version: 0.8.0.9018' in t.extractfile('pcaLab/DESCRIPTION').read();assert all(hashlib.sha256(t.extractfile(m).read()).hexdigest()==sha(P/m.name.removeprefix('pcaLab/')) for m in members)
with zipfile.ZipFile(Z,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for p in sorted(O.rglob('*')):
  if p.is_file():z.write(p,p.relative_to(O).as_posix())
with zipfile.ZipFile(Z) as z:assert z.testzip() is None; n=len(z.namelist());assert 'html/index.html' in z.namelist();assert len([x for x in z.namelist() if re.fullmatch(r'html/v\d{2}-.*\.html',x)])==40
print(json.dumps(a,indent=2)); print('TAR',T.stat().st_size,'bytes',len(members),'files','ZIP',Z.stat().st_size,'bytes',n,'files');print('sha256',sha(T),sha(Z))
