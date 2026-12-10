from pathlib import Path
import csv, re, json, hashlib, tarfile, zipfile, shutil, html, collections, yaml, fitz, xml.etree.ElementTree as ET
from bs4 import BeautifulSoup
from urllib.parse import urlsplit,unquote
P=Path('/mnt/data/e9_work/pcaLab'); O=Path('/mnt/data/e9_delivery'); D=P/'docs'; V=P/'inst/validation'; source=Path('/mnt/data/pcaLab_0.8.0.9027_source_09E8.tar.gz')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def readcsv(p):return list(csv.DictReader(p.open(encoding='utf-8-sig')))
def csvout(p,rows,fields=None):
    if not fields:fields=list(rows[0])
    with p.open('w',newline='',encoding='utf-8') as f:w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(rows)
def put(p,s):p.write_text(s,encoding='utf-8')
def page(title,body):return '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>'+title+' | pcaLab</title><link rel="stylesheet" href="../assets/site.css"></head><body><header><nav><a class="brand" href="../index.html">pcaLab</a><a href="../reference/index.html">Reference</a><a href="../articles/index.html">Tutorials</a><a href="../resources/index.html">Resources</a></nav></header><main><p class="eyebrow">VALIDATION CANDIDATE / 0.9.0</p><h1>'+title+'</h1>'+body+'</main><footer>Static editorial audit. Native R and pkgdown checks are pending.</footer></body></html>'
# Latest validation landing page and old obsolete root guidance replaced, not historical editions.
val=D/'validation';val.mkdir(exist_ok=True)
for n in ['LOCAL_VALIDATION.md','CRAN_SUBMISSION_CHECKLIST.md','preflight_09E9.R','validate_candidate_09E9.R','validate_examples_09E9.R','benchmark_09A_090.R','build_pkgdown_090.R']:
 shutil.copy2(O/n,val/n)
put(val/'index.html',page('Local validation and release gates','<p class="note">Candidate only: R execution, calibration and full R CMD check remain pending. Use the extracted source tree for commands.</p><ul>'+''.join(f'<li><a href="{n}">{n}</a></li>' for n in ['LOCAL_VALIDATION.md','CRAN_SUBMISSION_CHECKLIST.md','preflight_09E9.R','validate_candidate_09E9.R','validate_examples_09E9.R','benchmark_09A_090.R','build_pkgdown_090.R'])+'</ul><p><a href="../resources/index.html">Documentation library</a></p>'))
for n in ['LOCAL_VALIDATION','CRAN_SUBMISSION_CHECKLIST']:
 shutil.copy2(O/(n+'.md'),D/(n+'.md'))
 put(D/(n+'.html'),'<!doctype html><html lang="en"><meta charset="utf-8"><title>'+n+'</title><link rel="stylesheet" href="assets/site.css"><main><h1>'+n+'</h1><p><a href="validation/index.html">Current 0.9.0 validation protocol</a> | <a href="'+n+'.md">Markdown</a></p><pre style="white-space:pre-wrap;overflow-wrap:anywhere">'+html.escape((O/(n+'.md')).read_text())+'</pre></main></html>')
for f in [D/'index.html',D/'resources/index.html',D/'reference/index.html',D/'articles/index.html',D/'reading/index.html',D/'news/index.html']:
 s=f.read_text();s=s.replace('DOCUMENTATION / 0.8.0.9024','DOCUMENTATION / 0.9.0').replace('Source snapshot 0.8.0.9024.','Source candidate 0.9.0. Historical editions retain their original version identifiers.')
 if f==D/'index.html':s=s.replace('<h2>Local installation</h2>','<h2>Local validation</h2><p><a href="validation/index.html">Windows 11 protocol and release checklist</a>. Candidate only: no native R certification.</p><h2>Local installation</h2>')
 if f==D/'resources/index.html':s=s.replace('<div class="grid">','<div class="grid"><div class="tile"><h3><a href="../validation/index.html">0.9.0 local validation</a></h3><p>Release gates, instructions and native validation drivers.</p></div>',1)
 if f==D/'news/index.html':
  soup=BeautifulSoup(s,'html.parser'); pre=soup.find('pre');
  if pre:pre.string=(P/'NEWS.md').read_text();s=str(soup)
 put(f,s)
put(D/'news/index.md',(P/'NEWS.md').read_text()); put(D/'index.md',(P/'README.md').read_text())
# audit protected source contents against archive
with tarfile.open(source) as t:
 old={m.name.removeprefix('pcaLab/'):hashlib.sha256(t.extractfile(m).read()).hexdigest() for m in t.getmembers() if m.isfile()}
now={str(f.relative_to(P)):sha(f) for f in P.rglob('*') if f.is_file()}
protected=[k for k in old if k.startswith(('R/','man/','tests/','vignettes/','inst/shiny/','inst/references/')) or k=='NAMESPACE']
changed=[k for k in protected if old[k]!=now.get(k)]
assert set(changed)=={'R/compatibility.R','tests/testthat/test-compatibility.R'},changed
ns=(P/'NAMESPACE').read_text();exports=re.findall(r'^export\(([^)]+)\)',ns,re.M);s3=[x.replace(',','.') for x in re.findall(r'^S3method\(([^)]+)\)',ns,re.M)]
rd=list((P/'man').glob('*.Rd'));aliases=set(a for f in rd for a in re.findall(r'\\alias\{([^}]+)\}',f.read_text()));rmd=sorted((P/'vignettes').glob('v[0-9][0-9]-*.Rmd'))
config=yaml.safe_load((P/'_pkgdown.yml').read_text());cf=[x for g in config['reference'] for x in g['contents']];ca=[x for g in config['articles'] for x in g['contents']];assert set(exports)<=set(aliases) and set(s3)<=aliases and set(exports)==set(cf)-{'pcaLab-package'} and set(ca)=={f.stem for f in rmd}
contr=readcsv(V/'09E2/contrast_inventory.csv');calls=readcsv(V/'09E2/call_inventory.csv');assert set(x['function'] for x in contr)==set(exports) and all(int(x['after_calls'])>=3 and all(x['case_'+str(i)].strip() for i in range(1,4)) for x in contr);assert len(calls)==sum(int(x['after_calls']) for x in contr)
assert all('\\examples{' in (P/'man'/f'{x}.Rd').read_text() and '\\value{' in (P/'man'/f'{x}.Rd').read_text() for x in exports)
inf=readcsv(V/'infographics09D/inventory.csv'); atlas=readcsv(V/'09E4/figure_inventory_09E4.csv'); exercise=readcsv(V/'09E7/exercise_inventory_09E7.csv'); assert len(exercise)==200 and len({x['id'] for x in exercise})==200 and set(collections.Counter(x['chapter'] for x in exercise).values())=={5}
figs=[(P/'vignettes/figures09D'/x['svg'],x['sha256']) for x in inf]+[(P/'vignettes'/x['file'],x['sha256']) for x in atlas]
for f,h in figs:assert sha(f)==h;ET.parse(f)
assert len(figs)==265 and len(set(h for f,h in figs))==265
pdfs=[]
for f in sorted(D.rglob('*.pdf')):
 if f.parent.name in ['manual','atlas','exercises','tutorial','infographics','cheatsheets'] or f.parent==D/'cheatsheets/pdf':
  with fitz.open(f) as doc: n=len(doc)
  pdfs.append({'file':str(f.relative_to(P)),'pages':n,'sha256':sha(f),'unchanged_since_09E8':old.get(str(f.relative_to(P)))==sha(f)})
assert len(pdfs)==18 and all(x['unchanged_since_09E8'] for x in pdfs)
csvout(O/'pdf_inventory.csv',pdfs)
# Lexical dependency scan; not availability or dynamic calls.
desc=(P/'DESCRIPTION').read_text(); fields={}
for m in re.finditer(r'(?m)^(Imports|Suggests):\s*\n((?:[ \t]+[^\n]+\n)+)',desc):fields[m[1]]=[re.sub(r'\s*\(.*?\)','',x).strip() for x in m[2].strip().split(',')]
refs=collections.defaultdict(set)
for f in (P/'R').glob('*.R'):
 for pkg in re.findall(r'\b([A-Za-z][A-Za-z0-9.]*)\s*:::{0,1}\s*[A-Za-z][A-Za-z0-9_.]*',f.read_text()):refs[pkg].add(f.name)
rows=[]
for pkg in sorted(set(fields['Imports']+fields['Suggests']+list(refs))):
 role='Imports' if pkg in fields['Imports'] else 'Suggests' if pkg in fields['Suggests'] else 'base/review'
 rows.append({'package':pkg,'declared_role':role,'qualified_R_sources':';'.join(sorted(refs[pkg])),'source_count':len(refs[pkg]),'runtime_availability':'not_checked','repository_hint':'Bioconductor' if pkg=='pcaMethods' else 'R standard / verify' if role in ['Imports','base/review'] else 'CRAN / verify'})
csvout(O/'dependency_audit.csv',rows)
# bibliography count and current identifiers (no new external bibliographic verification)
bib=(P/'inst/references/REFERENCES_R12.bib').read_text(); bibkeys=re.findall(r'(?m)^\s*@\w+\s*\{([^,]+),',bib); assert len(bibkeys)==39
# Link audit all active HTML, exclude historical evidence.
parsed={};ids={};broken=[];refs_count=0;ext=0
for f in D.rglob('*.html'):
 if 'evidence' in f.relative_to(D).parts:continue
 f=f.resolve();s=BeautifulSoup(f.read_text(encoding='utf-8'),'lxml');parsed[f]=s;ids[f]={t['id'] for t in s.find_all(id=True)}|{a['name'] for a in s.find_all('a',attrs={'name':True})}
for f,s in parsed.items():
 for tag,attr in [('a','href'),('img','src'),('script','src'),('link','href')]:
  for a in s.find_all(tag,attrs={attr:True}):
   h=a[attr];u=urlsplit(h)
   if u.scheme or u.netloc or h.startswith('//'):ext+=1;continue
   if not h:continue
   refs_count+=1;q=(f.parent/unquote(u.path)).resolve() if u.path else f
   if q.is_dir():q=q/'index.html'
   if not q.exists() or not q.is_relative_to(D):broken.append({'page':str(f.relative_to(D)),'target':h,'issue':'missing_or_outside'})
   elif u.fragment and q in ids and unquote(u.fragment) not in ids[q]:broken.append({'page':str(f.relative_to(D)),'target':h,'issue':'missing_fragment'})
csvout(O/'portal_link_audit.csv',broken,['page','target','issue'])
print('broken',len(broken),broken[:25],flush=True)
# audit counts + package size risks
summary={'version':'0.9.0','status':'validation_candidate','base_version':'0.8.0.9027','base_sha256':sha(source),'exports':len(exports),'s3_methods':len(s3),'Rd_files':len(rd),'R_files':len(list((P/'R').glob('*.R'))),'testthat_files':len(list((P/'tests/testthat').glob('*.R'))),'vignettes':len(rmd),'contrast_cases':len(contr)*3,'example_calls':len(calls),'scientific_svg':len(atlas),'teaching_svg':len(inf),'svg_hash_matches':len(figs),'exercises':len(exercise),'bibliographic_entries':len(bibkeys),'cheatsheets':len(list((D/'cheatsheets/pdf').glob('*.pdf'))),'documentary_pdfs':len(pdfs),'pdf_pages_total_including_individual_cheatsheets':sum(x['pages'] for x in pdfs),'protected_count':len(protected),'protected_unchanged':len(protected)-len(changed),'protected_changed':changed,'portal_html_active':len(parsed),'portal_local_links_checked':refs_count,'portal_broken_links':len(broken),'external_data_urls_not_checked':ext,'declared_imports':len(fields['Imports']),'declared_suggests':len(fields['Suggests']),'qualified_namespaces_not_in_description':[x['package'] for x in rows if x['declared_role']=='base/review'],'inst_validation_bytes':sum(f.stat().st_size for f in V.rglob('*') if f.is_file()),'R_available':bool(shutil.which('R')),'R_executed':False,'pkgdown_native_executed':False,'CRAN_submitted':False,'PDFs_edited':False,'bibliographic_external_review':'R12 partial; no additional external article verification'}
put(O/'audit.json',json.dumps(summary,indent=2,ensure_ascii=False));print(json.dumps(summary,indent=2),flush=True)
