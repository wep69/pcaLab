from pathlib import Path
import csv,json,hashlib,re,sys,subprocess,shutil,tarfile,zipfile,collections
from bs4 import BeautifulSoup
P=Path(sys.argv[1]).resolve(); O=Path(sys.argv[2]).resolve(); A=P/'inst/validation/editorial09BR12'; A.mkdir(exist_ok=True); V=P/'vignettes'; D=P/'docs/articles'; old='0.8.0.9018'; new='0.8.0.9019'; base=Path('/mnt/data/pcaLab_0.8.0.9018_source_R11_final.tar.gz')
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
baseline={str(p.relative_to(P)):sha(p) for p in P.rglob('*') if p.is_file()}
def rd(p):return list(csv.DictReader(p.open(encoding='utf-8')))
def save(name,rows,fields=None):
 rows=list(rows);fields=fields or list(rows[0]);
 with (O/name).open('w',newline='',encoding='utf-8') as f:w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(rows)
# Verify published records, preserve earlier consolidated references as historical R11 files.
refs=[('OvallesCollins1988','10.2136/sssaj1988.03615995005200050042x','https://pascal-francis.inist.fr/vibad/index.php?action=getRecordDetail&idt=7147439','title, DOI, volume, issue, pages confirmed'),('Fisher2016Correction','10.1080/01621459.2016.1270064','https://ideas.repec.org/a/taf/jnlasa/v112y2017i517p466-469.html','2017, 112(517), 466–469; collective correction; remove attribution of the entire notice to Fisher et al.'),('Camacho2025','10.1016/j.chemolab.2025.105498','https://research.wur.nl/en/publications/all-sparse-pca-models-are-wrong-but-some-are-useful-part-iii-mode/','authors/title/DOI confirmed; volume 266, article 105498'),('SaccentiCamacho2015','10.1016/j.chemolab.2015.10.006','https://research.wur.nl/en/publications/determining-the-number-of-components-in-principal-components-anal','volume 149 part A, pages 99–116 confirmed; retain existing volume and pages'),('Saccenti2024','10.1111/test.12363','https://research.wur.nl/en/publications/a-gentle-introduction-to-principal-component-analysis-using-tea-p/','46(1), 38–52; add issue'),('Camacho2026','10.1002/cem.70151','https://researchprofiles.ku.dk/da/publications/from-design-of-experiments-to-analysis-of-variance-of-multivariat/','40(6), e70151 and authors confirmed'),('Hennig2007','10.1016/j.csda.2006.11.025','https://ideas.repec.org/a/eee/csdana/v52y2007i1p258-271.html','52(1), 258–271 confirmed'),('Meila2007','10.1016/j.jmva.2006.11.013','https://ideas.repec.org/a/eee/jmvana/v98y2007i5p873-895.html','98(5), 873–895; expand given name Marina')]
verified={x[0]:x for x in refs}
def patchbib(s):
 def entry(m):
  key=m[1]; e=m[0]
  if key=='Fisher2016Correction':return '@article{Fisher2016Correction,\n  title={Correction}, journal={Journal of the American Statistical Association}, year={2017}, volume={112}, number={517}, pages={466--469}, doi={10.1080/01621459.2016.1270064}, note={Collective journal correction notice; includes the correction concerning Fisher et al. (2016)}\n}'
  if key=='Camacho2025' and not re.search(r'\bvolume\s*=',e):return e.replace('year={2025},','year={2025}, volume={266}, pages={105498},')
  if key=='Meila2007':return e.replace('Meilă, M.','Meilă, Marina').replace('year={2007},','year={2007}, volume={98}, number={5}, pages={873--895},') if not re.search(r'\bvolume\s*=',e) else e
  if key=='Saccenti2024' and not re.search(r'\bnumber\s*=',e):return re.sub(r'(volume\s*=\s*\{46\},)',r'\1\n  number = {1},',e)
  return e
 return re.sub(r'(?ms)^@\w+\{([^,]+),.*?^\}',entry,s)
changes=[]
for f in [*V.glob('*.bib'),P/'inst/references/REFERENCES.bib',*D.glob('*.bib')]:
 s=f.read_text(); t=patchbib(s)
 if s!=t:f.write_text(t);changes.append(str(f.relative_to(P)))
consolidated=patchbib((P/'inst/references/REFERENCES_R11.bib').read_text()); (O/'REFERENCES_R12.bib').write_text(consolidated)
cp=subprocess.run(['pandoc','-f','biblatex','-t','csljson',str(O/'REFERENCES_R12.bib')],capture_output=True,text=True,check=True); (O/'REFERENCES_R12.json').write_text(cp.stdout)
for ext in ['bib','json']:shutil.copy2(O/f'REFERENCES_R12.{ext}',P/'inst/references'/f'REFERENCES_R12.{ext}')
records=json.loads(cp.stdout);save('bibliographic_audit.csv',[dict(key=x['id'],doi=x.get('DOI',''),title=x.get('title',''),status='externally checked selected metadata' if x['id'] in verified else 'inherited metadata; full external recheck pending',source=verified[x['id']][2] if x['id'] in verified else '',scope=verified[x['id']][3] if x['id'] in verified else 'local parse only in R12') for x in records])
# Clarify sign convention in source, reading editions and exercise collection.
oldtext='giving a difference of approximately -0.29389.'; newtext='giving a difference (mean of transformed values minus transformation of the mean) of approximately -0.29389.'
f=next(V.glob('v17-*.Rmd')); s=f.read_text(); assert s.count(oldtext)==1;f.write_text(s.replace(oldtext,newtext));changes.append(str(f.relative_to(P)))
for f in [next(D.glob('v17-*.md')),D/'exercises.md']:
 s=f.read_text(); assert oldtext in s;f.write_text(s.replace(oldtext,newtext));changes.append(str(f.relative_to(P)))
# Regenerate affected reading pages only; inherited R11 page history otherwise untouched.
style=P/'inst/validation/editorial09BR11/qa/style.css'; renders=[]
for f in sorted(D.glob('v*.md'))+[D/'exercises.md']:
 s=f.read_text(); bibmatch=re.search(r'^bibliography:\s*(\S+)',s,re.M); bib=bibmatch[1] if bibmatch else ''
 if not (f.name.startswith('v17-') or f.name=='exercises.md' or (bib and str((D/bib).relative_to(P)) in changes)):continue
 # Indicate that only selected corrections have been made.
 s=s.replace('Original chapter text, figures, and historical version statements are preserved.','Chapter text and figures are preserved except for documented R12 editorial corrections.');f.write_text(s)
 cmd=['pandoc',str(f),'-o',str(f.with_suffix('.html')),'--from=markdown+tex_math_dollars+tex_math_single_backslash','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3',f'--resource-path={D}',f'--css={style}','--metadata','lang=en']
 if bib:cmd+=['--citeproc']
 if f.name=='exercises.md':cmd+=['--metadata','pagetitle=Solved exercises']
 cp=subprocess.run(cmd,capture_output=True,text=True,cwd=D,check=True);out=f.with_suffix('.html'); ht=out.read_text(); ht=re.sub(r'(<nav id="TOC"[^>]*>.*?</nav>)',r'<details><summary>Table of contents</summary>\1</details>',ht,flags=re.S);out.write_text(ht); soup=BeautifulSoup(ht,'html.parser');renders.append(dict(file=out.name,warnings=cp.stderr.strip(),images=len(soup.find_all('img')),nonembedded=sum(not im.get('src','').startswith('data:') for im in soup.find_all('img'))))
save('render_checks.csv',renders)
# Updated inventory of exercises, preserving R11 extract separately.
ex=rd(P/'inst/validation/editorial09BR11/exercise_inventory.csv'); assert len(ex)==200 and all(collections.Counter(r['chapter'] for r in ex)[f'v{i:02}']==5 for i in range(40))
for r in ex:
 r['solution']=r['solution'].replace(oldtext,newtext);r['structural_review']='question and solution present' if r['question'].strip() and r['solution'].strip() else 'incomplete';r['runtime']='not_run'
num=rd(O/'numeric_audit.csv');tested={(x['chapter'],str(x['exercise'])) for x in num}
for r in ex:r['independent_numeric_check']='selected calculation checked' if (r['chapter'],r['number']) in tested else 'not independently recalculated in R12'
save('exercise_audit.csv',ex)
# Version update and local acceptance instructions.
for f in [P/'DESCRIPTION',P/'R/compatibility.R']:
 s=f.read_text();s=s.replace('Version: '+old,'Version: '+new).replace('function() "'+old+'"','function() "'+new+'"').replace('"0.8.0.9017", .pca_fit_version()','"0.8.0.9017", "'+old+'", .pca_fit_version()');f.write_text(s)
f=P/'NEWS.md';f.write_text(f'# pcaLab {new} (09B-R12)\n\n* Screen public-call signatures across all 40 vignettes, independently recalculate selected mathematical examples, audit figure and exercise inventories, correct selected bibliographic metadata and clarify a log-transform difference. Native R and complete scientific review remain pending.\n\n'+f.read_text())
benchmark=P/'inst/validation/editorial09BR11/benchmark_09A_R11.R'; (O/'benchmark_09A_R12.R').write_text(benchmark.read_text().replace(old,new))
(O/'validar_R12.R').write_text('''# Execute locally; not executed in authoring environment.
stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9019")
root <- system.file("validation", "editorial09BR12", package="pcaLab")
stopifnot(nzchar(root))
api <- read.csv(file.path(root,"api_signatures.csv"), check.names=FALSE)
stopifnot(setequal(api[["function"]], getNamespaceExports("pcaLab")))
for (i in seq_len(nrow(api))) {
  f <- getExportedValue("pcaLab", api[["function"]][i])
  expected <- strsplit(api$formals[i], ";", fixed=TRUE)[[1]]
  stopifnot(identical(names(formals(f)), expected))
}
# Parse the inherited source-order R scripts; parsing is not execution.
scripts <- system.file("validation", "editorial09BR11", "scripts", package="pcaLab")
paths <- list.files(scripts, pattern="^v[0-9][0-9]-.*[.]R$", full.names=TRUE)
stopifnot(length(paths)==40L)
for (f in paths) parse(file=f)
print(sessionInfo())
message("R12 API and script-parse checks passed; scientific runtime and vignette examples are separate.")
''')
(O/'VALIDACAO_WINDOWS_R12.md').write_text('''# Validação local no Windows 11 | R12

A versão 0.8.0.9019 é um snapshot, não um pacote construído pelo R CMD build. Preserve o R11 como baseline. Extraia o TAR.GZ em um diretório curto (por exemplo C:/pcaLab_dev). Instale R e Rtools compatíveis e todas as dependências necessárias para o escopo testado. Em terminal R, execute `install.packages("remotes")` e `remotes::install_local("C:/pcaLab_dev/pcaLab", dependencies=TRUE, upgrade="never")`. Reinicie o R antes de testar.

1. Execute `source(system.file("validation", "editorial09BR12", "validar_R12.R", package="pcaLab"))` e guarde a saída.
2. Execute `testthat::test_local("C:/pcaLab_dev/pcaLab")`; registre falhas, skips, warnings e sessionInfo. Não interprete skips como aprovação.
3. Execute cada exemplo da API e cada bloco de aplicação dos 40 capítulos com seu contexto e dependências; os exemplos têm `eval=FALSE` por padrão. Não force a execução conjunta de blocos interativos, negativos ou deliberadamente inválidos.
4. Reexecute os protocolos de calibração e benchmarks da fase 09A. Use `benchmark_09A_R12.R` após ler suas opções e limites. Avalie cobertura condicional e conjunta, erro tipo I, poder, recuperação dos grupos, tempo e memória.
5. Gere as vinhetas com knitr/rmarkdown, confira a visualização integral e os widgets WebGL. Execute `R CMD build pcaLab` e `R CMD check --as-cran` no tarball resultante, usando o terminal com R no PATH. Registre a versão e SHA-256 do artefato efetivamente verificado.

Os critérios completos de distribuição serão consolidados na 09E e executados na fase 10. Não publique a versão até resolver os bloqueios críticos.
''')
# Preserve the actual scope: unresolved runtime, comprehensive math review, bibliographic metadata and exercise execution.
issues=[('B01','corrigido','Média dos logaritmos menos logaritmo da média: explicitar sentido da diferença','v17 exercício 3'),('B02','corrigido','Errata coletiva de 2017: metadados e autoria da publicação coletiva','Fisher2016Correction'),('B03','corrigido','Metadados de volume e artigo','Camacho2025'),('B04','corrigido','Volume, número, páginas e nome','Meila2007'),('B05','corrigido','Número da edição','Saccenti2024'),('P01','pendente','Verificação externa integral dos 31 registros restantes e todas as citações autor-data','09E/10C'),('P02','pendente','Revisão matemática integral das expressões inventariadas; verificações numéricas R12 são amostrais','10A/10C'),('P03','pendente','Executar chamadas, exemplos, testes, motores opcionais e 40 vinhetas em R','10A'),('P04','pendente','Calibrar inferência e benchmarks; verificar desempenho','10A'),('P05','pendente','Inspeção visual integral das páginas, figuras e WebGL','09E/10A'),('P06','pendente','Revisar site pkgdown, manual, exclusões e tamanho do pacote','09E')]
save('pendencias_R12.csv',[dict(id=i,status=s,detail=d,location=l) for i,s,d,l in issues])
# Rescan after correction (code blocks unchanged).
subprocess.run([sys.executable,str(O/'audit_sources.py'),str(P),str(O)],check=True)
chap=rd(O/'chapter_audit.csv'); calls=rd(O/'call_audit.csv'); flags=rd(O/'call_flags.csv'); figures=rd(O/'figure_audit.csv'); num=rd(O/'numeric_audit.csv'); math=rd(O/'math_inventory.csv')
now={str(p.relative_to(P)):sha(p) for p in P.rglob('*') if p.is_file()}; assert all(now.get(k)==v for k,v in baseline.items() if k=='NAMESPACE' or k.startswith(('tests/','man/')) or (k.startswith('R/') and k!='R/compatibility.R'));assert len([k for k in baseline if k not in now])==0
save('alteracoes_R12.csv',[dict(path=k,before=baseline.get(k,''),after=now[k]) for k in sorted(now) if baseline.get(k)!=now[k]])
summary=dict(version=new,base_version=old,base_sha256=sha(base),chapters=len(chap),R_blocks=sum(int(x['R_blocks']) for x in chap),calls=len(calls),formal_signatures=len(rd(O/'api_signatures.csv')),lexical_flags=len(flags),math_lexical_spans=len(math),figure_links=len(figures),valid_svg_links=sum(x['valid_svg']=='True' for x in figures),exercise_pairs=len(ex),numeric_checks=len(num),numeric_pass=sum(x['pass_']=='True' for x in num),bibliographic_records=len(records),external_selected_metadata=len(verified),rendered_pages=len(renders),render_warnings=sum(bool(x['warnings']) for x in renders),corrected_items=5,open_items=6,runtime='not_run',preserved_estimators_tests_manual=True)
(O/'audit.json').write_text(json.dumps(summary,indent=2))
(O/'RELATORIO_R12.md').write_text(f'''# pcaLab | 09B-R12 | Auditoria editorial e científica dirigida

Base: {old}. Nova versão candidata: {new}. SHA-256 da base: `{summary['base_sha256']}`.

## Resultados verificados nesta execução

- {len(chap)} vinhetas examinadas por inventário estrutural; {summary['R_blocks']} blocos R e {len(calls)} chamadas léxicas à API pública, com {len(flags)} incompatibilidades óbvias detectadas no exame de argumentos. Não é um parser R nem uma validação de tipos, argumentos encaminhados por `...`, valores padrão ou fluxo entre blocos.
- {len(math)} segmentos delimitados por dólar inventariados por expressão regular (inclui possíveis falsos positivos); não equivale a revisão matemática integral. {summary['numeric_pass']}/{len(num)} recálculos independentes selecionados em Python abrangendo os 40 capítulos, a partir de exercícios e identidades explicitadas. Tolerâncias documentadas. São verificações de referência, não testes do motor R.
- {len(ex)} pares de exercícios e soluções com estrutura inventariada; correção editorial do exercício v17. {len(figures)} vínculos SVG examinados por XML e SHA-256. Não houve inspeção visual integral das figuras nesta fase.
- {len(records)} registros bibliográficos consolidados, {len(verified)} conferidos externamente quanto a metadados selecionados. Quatro entradas corrigidas; fontes registradas em `bibliographic_audit.csv`. A errata coletiva é de 2017, 112(517), 466–469; não deve ser atribuída integralmente aos autores de um único artigo. Os registros R11 permanecem como históricos.
- {len(renders)} páginas afetadas foram reconvertidas sem executar R. Código dos estimadores, NAMESPACE, manual e testes preservados por SHA-256. Alterações de versão e compatibilidade são explicitadas.

## Pendências e escopo

Não há R no ambiente; a execução, calibração inferencial, validação visual integral e revisão bibliográfica e matemática exaustiva continuam pendentes. Os skills científicos personalizados não foram usados diretamente. A R12 encerra o trabalho estático dirigido das vinhetas, não certifica integralmente sua correção científica. A fase 09E deve incorporar a bibliografia R12 e atualizar o site e a documentação; os bloqueios restantes estão em `pendencias_R12.csv`. A fase 10 executará os testes e a auditoria de release.
''')
for f in O.iterdir():
 if f.is_file():shutil.copy2(f,A/f.name)
# Archive output; do not include previous intermediate source archives in documentation.
tar=O.parent/f'pcaLab_{new}_source_R12_final.tar.gz';zipf=O.parent/'pcaLab_09B_R12_documentacao.zip'
with tarfile.open(tar,'w:gz') as t:t.add(P,arcname='pcaLab')
with tarfile.open(tar) as t: assert t.getmember('pcaLab/DESCRIPTION'); assert t.extractfile('pcaLab/DESCRIPTION').read().decode().find(new)>=0; files=sum(m.isfile() for m in t)
with zipfile.ZipFile(zipf,'w',zipfile.ZIP_DEFLATED) as z:
 for f in sorted(O.iterdir()):
  if f.is_file():z.write(f,f.name)
with zipfile.ZipFile(zipf) as z:assert z.testzip() is None
print(json.dumps(summary));print('tar',tar,tar.stat().st_size,'files',files,'zip',zipf.stat().st_size)
