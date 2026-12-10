from pathlib import Path
import re,csv,shutil,subprocess,html,json,hashlib,tarfile,sys
from bs4 import BeautifulSoup
P=Path(sys.argv[1]); O=Path(sys.argv[2]); V=P/'vignettes'; B=P/'inst/validation/editorial09BR04'; B.mkdir(parents=True,exist_ok=True)
checks={}; rows=[]
def check(k,b):
 checks[k]=bool(b)
 if not b: print('CHECK FAILED',k,flush=True)
def count(s):
 s=re.sub(r'```.*?```','',s,flags=re.S);s=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',s,flags=re.S);s=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',s);s='\n'.join(l for l in s.splitlines() if not l.startswith('|'));return len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",s))
for d in ['Rmd','md','html','scripts','qa','previous_sources']:(O/d).mkdir(exist_ok=True)
shutil.copytree(O/'figuresR04',V/'figuresR04',dirs_exist_ok=True)
root=P/'inst/validation/editorial09BR01'
bib=(root/'REFERENCES_R01.bib').read_text()+'''\n@article{Aitchison1983,
  author = {Aitchison, John}, title = {Principal component analysis of compositional data}, journal = {Biometrika}, year = {1983}, volume = {70}, number = {1}, pages = {57--65}, doi = {10.1093/biomet/70.1.57}
}\n@article{Chan1983,
  author = {Chan, Tony F. and Golub, Gene H. and LeVeque, Randall J.}, title = {Algorithms for Computing the Sample Variance: Analysis and Recommendations}, journal = {The American Statistician}, year = {1983}, volume = {37}, number = {3}, pages = {242--247}, url = {https://www.jstor.org/stable/2683386}
}\n'''
(V/'referencesR04.bib').write_text(bib);(O/'referencesR04.bib').write_text(bib)
ledger=list(csv.DictReader((root/'reference_ledger.csv').open()))
ledger.extend([dict(key='Aitchison1983',doi='10.1093/biomet/70.1.57',source='https://doi.org/10.1093/biomet/70.1.57',evidence='publisher record',checked='2026-12-03',scope='bibliographic identification',status='identified'),dict(key='Chan1983',doi='',source='https://www.jstor.org/stable/2683386',evidence='bibliographic record',checked='2026-12-03',scope='bibliographic identification; DOI not asserted',status='identified')])
with (O/'reference_ledger_R04.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=list(ledger[0]));w.writeheader();w.writerows(ledger)
registry=re.search(r'```\{r registry\}\n(.*?)\n```',next(V.glob('v01-*.Rmd')).read_text(),re.S).group(1)
figs=list(csv.DictReader((O/'figuresR04/figure_inventory.csv').open()))
for n in range(6,12):
 id=f'{n:02d}';src=next(V.glob(f'v{id}-*.Rmd'));old=src.read_text();(O/'previous_sources'/src.name).write_text(old)
 title=re.search(r'^title:\s*"(.*?)"',old,re.M).group(1)
 start=re.search(r'^# Part |^## 1\. Why',old,re.M); before=count(old[start.start():] if start else old)
 a=(O/'addenda'/f'{id}.md').read_text().strip()
 if n==7:a=a.replace('pca_design(obj,"treatment",design="factorial",fixed=c("N_level","water"))','pca_design(obj,c("N_level","water"),design="factorial")')
 for fig in figs:
  if int(fig['chapter'])==n:
   a=a.replace('{{FIG'+fig['figure']+'}}',f"![{fig['title']}. {fig['caption']} Independent Python reference; not executed in pcaLab.](figuresR04/{fig['file']})")
 check(id+' all five new figure placeholders resolved','{{FIG' not in a and len(re.findall(r'!\[.*?\]\(figuresR04/',a))==5)
 # Original text retained except claims and runnable-catalogue ambiguity, identified in report.
 s=old.replace('0.8.0.9004','0.8.0.9009').replace('0.8.0.9002','0.8.0.9009')
 s=s.replace('\noutput: rmarkdown::html_vignette','\nbibliography: referencesR04.bib\nlink-citations: true\noutput: rmarkdown::html_vignette',1)
 if n==9:
  s=s.replace('# Part XVI. Three complete workflows\n\n','')
  s=s.replace('cmp_auto <- pca_compare(','X <- get_case("G07")$x\ncmp_auto <- pca_compare(',1)
  j=s.index('# Part XVIII.'); k=s.index('# Part XIX.',j); s=s[:j]+'# Part XVIII. Common mistakes and the functions that help prevent them\n\nThe following entries are function-selection catalogues, not standalone executable recipes. Consult the relevant help page for required arguments.\n\n'+re.sub(r'```\{r[^\n]*\}','```text',s[j:k].split('\n',1)[1])+s[k:]
 if n==11:
  s=s.replace('The three species form visually distinct clusters in the first two PCA dimensions -- a good starting point for method comparison.','The three species provide known botanical labels for comparison; overlap in the score plane is possible.')
  s=s.replace('The first two components capture over 95% of the total standardized variance.','Inspect the cumulative standardized variance returned by the fit; do not infer group recovery from this percentage.')
  s=s.replace('Parallel analysis and cross-validation both suggest 2 components -- consistent with the clear two-dimensional scatter in the score plot.','Compare the returned recommendations; the criteria answer different questions and need not agree.')
  s=s.replace('The Rand index measures how much two clusterings agree beyond chance.','The adjusted Rand index measures agreement corrected for chance under its reference model.')
  s=re.sub(r'(pca_cluster\w*\()iris\[,\s*1:4\]',r'\1fit',s)
  s=s.replace('Every function accepts either a `pca_fit` object or a raw numeric matrix.','Clustering functions that accept a raw numeric matrix operate on the supplied coordinates; pass a PCA fit when component scores are intended.')
  s=s.replace('## 1. Why this tutorial exists','# Part I. Practical clustering foundations\n\n## 1. Why this tutorial exists',1)
 # Ensure registry initialization appears before legacy examples that may use it.
 pos=re.search(r'^# Part ',s,re.M).start();s=s[:pos]+'## R04 data registry\n\nRun the following once before the new recipes. All R chunks remain unevaluated in this reading edition. Historical recipes retained below may require additional setup or optional dependencies.\n\n```{r r04-registry, eval=FALSE}\n'+registry+'\n```\n\n'+s[pos:]
 s=s.rstrip()+'\n\n'+a+'\n\n# References\n'
 # Sequential part names only; headings do not assert that old sections are a separate book.
 roman=['I','II','III','IV','V','VI','VII','VIII','IX','X','XI','XII']; i=[0]
 def ren(m):
  v=roman[i[0]];i[0]+=1;return '# Part '+v+'. '
 s=re.sub(r'^# Part [IVX]+\. ',ren,s,flags=re.M)
 # Make anonymous legacy chunks distinct for extraction but preserve contents.
 seq=[0]
 def nam(m):seq[0]+=1;return '```{r legacy-'+str(seq[0])+m.group(1)+'}'
 s=re.sub(r'^```\{r(,.*?|)\}$',nam,s,flags=re.M)
 src.write_text(s);(O/'Rmd'/src.name).write_text(s)
 md=re.sub(r'^```\{r[^\n]*\}','```r',s,flags=re.M);mfile=O/'md'/(src.stem+'.md');mfile.write_text(md)
 newchunks=re.findall(r'```\{r[^\n]*\}\n(.*?)\n```',a,re.S)
 script=O/'scripts'/f'v{id}-new.R';script.write_text('# New R04 recipes only. Requires installed pcaLab.\n'+registry+'\n\n'+'\n\n'.join(newchunks)+'\n');shutil.copy2(script,B/script.name)
 allchunks=re.findall(r'```\{r([^\n]*)\}\n(.*?)\n```',s,re.S)
 check(id+' unique chunk names',len({x.strip().split(',')[0] for x,y in allchunks})==len(allchunks))
 links=re.findall(r'!\[[^\n]*\]\(([^\n)]+)\)',s)
 check(id+' figure sources exist',all((V/f).is_file() for f in links))
 for f in links:
  for d in ['Rmd','md']:
   dst=O/d/f;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(V/f,dst)
 for d in ['Rmd','md']:shutil.copy2(V/'referencesR04.bib',O/d/'referencesR04.bib')
 out=O/'html'/(src.stem+'.html');cp=subprocess.run(['pandoc',str(mfile),'-o',str(out),'--from=markdown+tex_math_dollars+tex_math_single_backslash','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3','--citeproc',f'--resource-path={V}','--metadata=lang:en','--metadata=pagetitle:'+title],cwd=V,capture_output=True,text=True)
 (O/'qa'/f'{id}-pandoc.log').write_text(cp.stderr);check(id+' HTML conversion',cp.returncode==0 and out.is_file());print(id,'pandoc warnings:',cp.stderr[:350],flush=True)
 if not out.exists():continue
 soup=BeautifulSoup(out.read_text(),'html.parser')
 cited=set(re.findall(r'@([A-Za-z][A-Za-z0-9]+)',re.sub(r'```.*?```','',s,flags=re.S)));actual=set(x.get('id','')[4:] for x in soup.select('#refs > div[id^="ref-"]'))
 check(id+' citations resolved',cited==actual)
 check(id+' embedded figures',len(soup.find_all('svg'))+len(soup.find_all('img'))>=len(links) and all(im.get('src','').startswith('data:') for im in soup.find_all('img')))
 check(id+' five exercises',len(re.findall(r'\*\*Exercise \d',a))==5 and len(re.findall(r'\*\*Solution',a))==5)
 check(id+' three cases',len(re.findall(r'^## Case [ABC]\.',a,re.M))==3)
 body=s[re.search(r'^# Part ',s,re.M).start():s.rindex('# References')]; words=count(body)
 rows.append(dict(id=id,file=src.name,title=title,previous_words=before,narrative_words=words,ratio_to_main=round(words/12422,6),words_to_minimum=max(0,6211-words),word_gate='PASS' if 6211<=words<=7453 else 'PENDING',new_figures=5,new_cases=3,new_exercises=5,new_R_blocks=len(newchunks),mathml=len(soup.find_all('math')),html_bytes=out.stat().st_size))
 print('WORDS',id,before,words,'mathml',len(soup.find_all('math')),flush=True)
with (O/'inventory_R04.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
links=''.join(f'<li><a href="{Path(r["file"]).stem}.html">{html.escape(r["title"])}</a><br><small>{r["narrative_words"]:,} narrative words; length gate: {r["word_gate"]}</small></li>' for r in rows)
(O/'html/index.html').write_text(f'<!doctype html><html lang="en"><meta charset="utf-8"><title>pcaLab R04 reading editions</title><style>body{{font:17px system-ui;max-width:900px;margin:3rem auto;padding:1rem;line-height:1.6}}li{{margin:1rem 0}}a{{color:#0072B2}}</style><h1>pcaLab R04: six expanded tutorials</h1><p>Independent numerical figures; R examples not executed. Extract the complete archive before opening the index.</p><ol>{links}</ol></html>')
p=P/'DESCRIPTION';p.write_text(p.read_text().replace('Version: 0.8.0.9008','Version: 0.8.0.9009'))
p=P/'R/compatibility.R';p.write_text(p.read_text().replace('.pca_fit_version <- function() "0.8.0.9008"','.pca_fit_version <- function() "0.8.0.9009"').replace('"0.8.0.9007", .pca_fit_version()', '"0.8.0.9007", "0.8.0.9008", .pca_fit_version()'))
p=P/'NEWS.md';p.write_text('# pcaLab 0.8.0.9009 (09B-R04)\n\n* Expand tutorials 06–11 with 18 cases, 30 solved exercises and 30 independent scientific figures. Editorial length and R execution gates are reported separately. No estimator changes.\n\n'+p.read_text())
for name in ['build_reference_figures.py','assemble_R04.py','inventory_R04.csv','reference_ledger_R04.csv','referencesR04.bib']:shutil.copy2(O/name,B/name)
for name in ['numeric_reference.csv','numeric_checks.json','figure_inventory.csv']:shutil.copy2(O/'figuresR04'/name,B/name)
with tarfile.open(O.parent/'pcaLab_0.8.0.9008_source_09B-R03C.tar.gz') as tf:prev={m.name.removeprefix('pcaLab/'):hashlib.sha256(tf.extractfile(m).read()).hexdigest() for m in tf.getmembers() if m.isfile()}
new={p.relative_to(P).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in P.rglob('*') if p.is_file()}
changed=sorted(k for k in prev if prev[k]!=new.get(k));expected={'DESCRIPTION','NEWS.md','R/compatibility.R'}|{'vignettes/'+r['file'] for r in rows}
check('only expected inherited files changed',set(changed)==expected)
check('40 vignettes preserved',len(list(V.glob('v[0-9][0-9]-*.Rmd')))==40)
check('117 exports preserved',len(re.findall(r'^export\(', (P/'NAMESPACE').read_text(),re.M))==117)
check('14 S3 methods preserved',len(re.findall(r'^S3method\(', (P/'NAMESPACE').read_text(),re.M))==14)
check('40 infographics identical',sum(k.startswith('vignettes/figures09D/') and k.endswith('.svg') and prev[k]==new.get(k) for k in prev)==40)
check('30 new SVG',len(list((V/'figuresR04').glob('*.svg')))==30)
check('six chapters converted',len(rows)==6)
check('37 numerical metrics',len(list(csv.DictReader((O/'figuresR04/numeric_reference.csv').open())))==37)
with (O/'alteracoes_R04.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['path','status','old_sha256','new_sha256']);w.writerows((k,'modified',prev[k],new.get(k,'')) for k in changed);w.writerows((k,'added','',new[k]) for k in sorted(set(new)-set(prev)))
(O/'audit.json').write_text(json.dumps({'checks':checks,'passed':sum(checks.values()),'total':len(checks),'R_executed':False,'numeric_checks':json.loads((O/'figuresR04/numeric_checks.json').read_text()),'word_gate_passed':sum(r['word_gate']=='PASS' for r in rows),'total_words':sum(r['narrative_words'] for r in rows),'words_missing_min':sum(r['words_to_minimum'] for r in rows)},indent=2))
print('TOTAL',sum(r['narrative_words'] for r in rows),'MISSING',sum(r['words_to_minimum'] for r in rows),'checks',sum(checks.values()),len(checks),'failed',[k for k,v in checks.items() if not v],flush=True)
