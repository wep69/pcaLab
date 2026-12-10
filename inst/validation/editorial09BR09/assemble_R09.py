"""Assemble R09 on fresh R08 source. Run build_reference.py first. No R execution."""
from pathlib import Path
import sys,re,csv,json,shutil,subprocess,hashlib,tarfile,html,xml.etree.ElementTree as ET
from bs4 import BeautifulSoup
P=Path(sys.argv[1]).resolve();O=Path(sys.argv[2]).resolve();BASE=Path(sys.argv[3]).resolve();V=P/'vignettes'; B=P/'inst/validation/editorial09BR09'; B.mkdir(parents=True,exist_ok=True)
for d in ['Rmd','md','html','scripts','qa','previous_sources']:(O/d).mkdir(exist_ok=True)
checks={}; rows=[]
def check(k,v):
 checks[k]=bool(v)
 if not v:raise AssertionError(k)
def count(s):
 s=re.sub(r'```.*?```','',s,flags=re.S);s=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',s,flags=re.S);s=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',s);s='\n'.join(l for l in s.splitlines() if not l.startswith('|'));return len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",s))
figs=list(csv.DictReader((O/'figure_inventory.csv').open()));shutil.copytree(O/'figuresR09',V/'figuresR09',dirs_exist_ok=True)
helper='''## Local setup for the new R09 laboratory

The following helper loads the registered synthetic datasets from the installed package and builds a numeric response matrix with original observation identities. Run the helper once before the new laboratory recipes. The metadata and response columns are explicitly chosen in each case; truth labels and supplementary outcomes are not active responses. Run recipes in chapter order in a clean R session. For a fresh session, repeat the relevant preceding case setup. No R code is evaluated during rendering.

```{r r09-data-helpers, eval=FALSE}
library(pcaLab)
r09_read <- function(id) {
  path <- system.file("validation","editorial09BR01","datasets",paste0(id,".csv"),package="pcaLab")
  if(!nzchar(path)) stop("Install the updated pcaLab source with registered datasets.")
  utils::read.csv(path,stringsAsFactors=FALSE,check.names=FALSE,colClasses=c(observation_id="character"))
}
r09_matrix <- function(d,cols) {
  stopifnot(all(cols %in% names(d)),!anyDuplicated(d$observation_id))
  x <- as.matrix(d[,cols,drop=FALSE]); rownames(x) <- d$observation_id
  stopifnot(is.numeric(x),all(is.finite(x))); x
}
```

**Numerical and graphical provenance.** The independent SVGs have matching CSV data tables and a reproducible Python generator under `inst/validation/editorial09BR09`. Figures 33.4 and 33.5 reuse the stored R08 independent consensus and support matrices. The independently calculated bootstrap uses full-spectrum optimal assignment and its own gap definition; its values are not asserted to match the R alignment engine. References added in this phase are drawn from the package bibliography, not a new systematic review. All numerical claims describe synthetic instructional data.
'''
refs={33:[('Rousseeuw1987','Rousseeuw, P. J. (1987). Silhouettes: A graphical aid to the interpretation and validation of cluster analysis. *Journal of Computational and Applied Mathematics*, 20, 53–65.','10.1016/0377-0427(87)90125-7'),('HubertArabie1985','Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of Classification*, 2, 193–218.','10.1007/BF01908075'),('Hennig2007','Hennig, C. (2007). Cluster-wise assessment of cluster stability. *Computational Statistics & Data Analysis*, 52, 258–271.','10.1016/j.csda.2006.11.025')],34:[('Fisher2016','Fisher, A., Caffo, B., Schwartz, B., & Zipunnikov, V. (2016). Fast, exact bootstrap principal component analysis for p > 1 million. *Journal of the American Statistical Association*, 111, 846–860.','10.1080/01621459.2015.1062383')]}
for i in range(32,36):
 id=str(i);src=next(V.glob('v'+id+'*.Rmd'));old=src.read_text();(O/'previous_sources'/src.name).write_text(old)
 previous_words=count(old[old.index('## Scientific question'):old.rindex('## References')]); add=(O/'chapters'/f'{id}.md').read_text()
 # Every generated figure has a precise caption identifying numerical provenance.
 for f in [r for r in figs if r['chapter']==id]:
  n=f['figure'];caption=f"*Figure R09-{id}.{n}. {f['title']}. {f['description']} Independent Python reference, not evaluated R output. Source: companion table `{f['data']}` in the R09 validation folder.*"
  add=add.replace(f'[[FIG{n}]]',f"![Figure R09-{id}.{n}. {f['title']}.](figuresR09/{f['file']})\n\n{caption}")
 check(id+' no placeholders','[[FIG' not in add)
 # Setup is before case blocks. Keep all inherited code intact.
 pos=old.rindex('## Reading path');new=old[:pos].rstrip()+'\n\n'+helper+'\n'+add.rstrip()+'\n\n'+old[pos:]
 new=new.replace('instructional source for pcaLab 0.8.0.9004','instructional source for pcaLab 0.8.0.9016')
 for _,ref,doi in refs.get(i,[]):new+='\n\n'+ref+f' [DOI](https://doi.org/{doi}).'
 new+='\n';words=count(new[new.index('## Scientific question'):new.rindex('## References')]);gate=6211<=words<=7453;checks[id+' length gate']=gate
 check(id+' three cases',len(re.findall(r'^## Case [ABC]\.',add,re.M))==3);check(id+' five exercises',len(re.findall(r'\*\*Exercise \d+\.',add))==5);check(id+' five solutions',len(re.findall(r'\*\*Solution\.\*\*',add))==5)
 oc=re.findall(r'^```\{r([^\n]*)\}\n(.*?)^```\s*$',old,re.M|re.S);nc=re.findall(r'^```\{r([^\n]*)\}\n(.*?)^```\s*$',new,re.M|re.S)
 check(id+' inherited code preserved',nc[:len(oc)]==oc);labels=[a.strip().split(',')[0] for a,b in nc if a.strip() and not a.lstrip().startswith(',') and a.strip()!='eval=FALSE'];check(id+' unique chunk labels',len(labels)==len(set(labels)));check(id+' new code not evaluated',all('eval=FALSE' in a.replace(' ','') for a,b in nc[len(oc):]))
 links=re.findall(r'!\[[^\n]*\]\(([^\n)]+)\)',new);check(id+' original infographic',f'figures09D/pcaLab_{id}.svg' in links);check(id+' five new SVG',sum(f.startswith('figuresR09/') for f in links)==5);check(id+' all figure paths',all((V/f).exists() for f in links))
 for f in links:
  if f.endswith('.svg'): ET.parse(V/f)
  for d in ['Rmd','md']:
   dst=O/d/f;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(V/f,dst)
 src.write_text(new);(O/'Rmd'/src.name).write_text(new);md=re.sub(r'^```\{r[^\n]*\}','```r',new,flags=re.M);(O/'md'/(src.stem+'.md')).write_text(md)
 script=O/'scripts'/f'v{id}-R09.R';script.write_text('# New R09 recipes only. Run chapter in order. R execution pending.\n'+'\n\n'.join('# '+a.strip()+'\n'+b.rstrip() for a,b in nc[len(oc):])+'\n');shutil.copy2(script,B/script.name)
 output=O/'html'/(src.stem+'.html');title=re.search(r'^title: "(.*)"',new,re.M)[1]
 cp=subprocess.run(['pandoc',str(O/'md'/(src.stem+'.md')),'-o',str(output),'--from=markdown+tex_math_dollars+tex_math_single_backslash','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3',f'--resource-path={V}','--metadata',f'title={title}'],capture_output=True,text=True)
 (O/'qa'/f'{id}-pandoc.log').write_text(cp.stderr);check(id+' pandoc conversion',cp.returncode==0);check(id+' pandoc no warnings',not cp.stderr.strip())
 soup=BeautifulSoup(output.read_text(),'html.parser');check(id+' embedded figures',len(soup.find_all('img'))+len(soup.find_all('svg'))>=len(links) and all(im.get('src','').startswith('data:') for im in soup.find_all('img')));ids={n['id'] for n in soup.find_all(id=True)};check(id+' internal links',all(a['href'][1:] in ids for a in soup.find_all('a',href=True) if a['href'].startswith('#') and len(a['href'])>1));check(id+' mathml',bool(soup.find('math')))
 rows.append(dict(id=id,file=src.name,title=title,baseline_R08_words=previous_words,narrative_words=words,added_words=words-previous_words,ratio_to_main=round(words/12422,6),word_gate='PASS' if gate else 'PENDING',new_figures=5,new_cases=3,new_exercises=5,new_R_blocks=len(nc)-len(oc)-1))
with (O/'inventory_R09.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
links='\n'.join(f'<li><a href="{Path(r["file"]).stem}.html">{html.escape(r["title"])}</a><br><small>{r["narrative_words"]:,} narrative words; R execution pending</small></li>' for r in rows)
(O/'html/index.html').write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>pcaLab R09</title><style>body{{font:17px system-ui;max-width:900px;margin:3rem auto;padding:0 1rem;line-height:1.6}}li{{margin:1.2rem 0}}small{{color:#555}}</style></head><body><h1>pcaLab 0.8.0.9016: R09</h1><p>Scientific visualization reading editions. Independent Python figures; native R execution remains pending.</p><ol start="32">{links}</ol></body></html>')
# Update version tracking only; estimators remain byte-identical.
d=P/'DESCRIPTION';d.write_text(d.read_text().replace('Version: 0.8.0.9015','Version: 0.8.0.9016'))
c=P/'R/compatibility.R';c.write_text(c.read_text().replace('function() "0.8.0.9015"','function() "0.8.0.9016"').replace('"0.8.0.9014", .pca_fit_version()','"0.8.0.9014", "0.8.0.9015", .pca_fit_version()'))
n=P/'NEWS.md';n.write_text('# pcaLab 0.8.0.9016 (09B-R09)\n\n* Expand vignettes 32–35: experimental score graphics, clustering and consensus graphics, variable contributions, and deterministic/bootstrap Ovalles–Collins visualization. Add 20 independent synthetic SVG figures and numerical tables. R runtime validation remains pending. No statistical estimators changed.\n\n'+n.read_text())
# Keep references already present in the package bibliography; record provenance.
basebib=(P/'inst/validation/editorial09BR01/REFERENCES_R01.bib').read_text();entries=[]
for key in ['JolliffeCadima2016','OvallesCollins1988','Rousseeuw1987','HubertArabie1985','Hennig2007']:
 m=re.search(r'@\w+\{'+key+r',.*?(?=\n\s*@\w+\{|\Z)',basebib,re.S)
 if m:entries.append(m.group().strip())
 else:print('Check inherited bib key',key)
# Fisher key name can differ in the inherited bibliography, locate by DOI.
for m in re.finditer(r'@\w+\{[^,]+,.*?(?=\n\s*@\w+\{|\Z)',basebib,re.S):
 if '10.1080/01621459.2015.1062383' in m.group():entries.append(m.group().strip());break
(O/'referencesR09.bib').write_text('\n\n'.join(entries)+'\n')
with (O/'reference_ledger_R09.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['reference','doi','chapters','verification_scope']);w.writerow(['Jolliffe and Cadima 2016','10.1098/rsta.2015.0202','32–35','Inherited R01 and existing vignettes']);w.writerow(['Ovalles and Collins 1988','10.2136/sssaj1988.03615995005200050042x','35','Inherited R01 and previous article audit']);
 for i,rr in refs.items():
  for key,ref,doi in rr:w.writerow([key,doi,i,'Inherited R01 bibliography; no new external verification'])
# Archive reproducible reference code, data and chapter sources (figures are in vignettes).
for f in ['build_reference.py','assemble_R09.py','figure_inventory.csv','inventory_R09.csv','numeric_reference.csv','numeric_checks.json','referencesR09.bib','reference_ledger_R09.csv']:
 shutil.copy2(O/f,B/f)
for d in ['data','chapters']:shutil.copytree(O/d,B/d,dirs_exist_ok=True)
with tarfile.open(BASE,'r:gz') as t:base={m.name.removeprefix('pcaLab/'):hashlib.sha256(t.extractfile(m).read()).hexdigest() for m in t.getmembers() if m.isfile()}
now={f.relative_to(P).as_posix():hashlib.sha256(f.read_bytes()).hexdigest() for f in P.rglob('*') if f.is_file()};allowed={'DESCRIPTION','NEWS.md','R/compatibility.R'}|{'vignettes/'+r['file'] for r in rows}
changed={k for k in base if now.get(k)!=base[k]};check('only intended baseline files changed',changed==allowed);check('no source deletion',set(base)<=set(now));check('NAMESPACE preserved',base['NAMESPACE']==now['NAMESPACE']);check('117 exports',len(re.findall(r'^export\(', (P/'NAMESPACE').read_text(),re.M))==117);check('14 S3 methods',len(re.findall(r'^S3method\(', (P/'NAMESPACE').read_text(),re.M))==14);check('40 Rmd vignettes',len(list(V.glob('*.Rmd')))==40);check('40 original SVG',len(list((V/'figures09D').glob('*.svg')))==40);check('all 20 new SVG',len(list((V/'figuresR09').glob('*.svg')))==20)
with (O/'alteracoes_R09.csv').open('w',newline='') as f:w=csv.writer(f);w.writerow(['file','sha256_R08','sha256_R09']);w.writerows([[k,base[k],now[k]] for k in sorted(changed)])
audit={'phase':'09B-R09','version':'0.8.0.9016','baseline_sha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'structural':checks,'independent_numeric':json.loads((O/'numeric_checks.json').read_text()),'R_executed':False,'word_target':'6211 to 7453 narrative words per specialized vignette; inherited integrator reference 12422','word_counts':rows}
(O/'audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False));shutil.copy2(O/'audit.json',B/'audit.json');shutil.copy2(O/'alteracoes_R09.csv',B/'alteracoes_R09.csv')
print('structural',sum(checks.values()),'/',len(checks),'numeric',len(audit['independent_numeric']),'words',sum(r['narrative_words'] for r in rows));print(rows)
