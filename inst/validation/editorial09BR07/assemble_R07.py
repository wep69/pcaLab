"""Build R07 source and portable reading editions from the R06 archive.
Usage: python assemble_R07.py <extracted pcaLab> <R07 output> <R06 archive>.
Run build_reference.py first. Does not execute R. Use a fresh extraction of R06.
"""
from pathlib import Path
import sys,re,csv,json,shutil,subprocess,hashlib,tarfile,html,xml.etree.ElementTree as ET
from bs4 import BeautifulSoup
P=Path(sys.argv[1]).resolve();O=Path(sys.argv[2]).resolve();BASE=Path(sys.argv[3]).resolve();V=P/'vignettes';B=P/'inst/validation/editorial09BR07';B.mkdir(parents=True,exist_ok=True)
for d in ['Rmd','md','html','scripts','qa','previous_sources']:(O/d).mkdir(exist_ok=True)
checks={};rows=[]
def check(k,v):
 checks[k]=bool(v)
 if not v:raise AssertionError(k)
def count(s):
 s=re.sub(r'```.*?```','',s,flags=re.S);s=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',s,flags=re.S);s=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',s);s='\n'.join(l for l in s.splitlines() if not l.startswith('|'));return len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",s))
figs=list(csv.DictReader((O/'figure_inventory.csv').open()));shutil.copytree(O/'figuresR07',V/'figuresR07',dirs_exist_ok=True)
helper='''```{r r07-data-registry, eval=FALSE}
read_r07 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}
```'''
fisher='\n\nFisher, A., Caffo, B., Schwartz, B., & Zipunnikov, V. (2016). Fast, exact bootstrap principal component analysis for p > 1 million. *Journal of the American Statistical Association*, 111(514), 846–860. [DOI](https://doi.org/10.1080/01621459.2015.1062383). See also the [published correction](https://doi.org/10.1080/01621459.2016.1270064).\n'
extra_refs={23:'\n\nField, C. A., & Welsh, A. H. (2007). Bootstrapping clustered data. *Journal of the Royal Statistical Society: Series B*, 69(3), 369–390. [DOI](https://doi.org/10.1111/j.1467-9868.2007.00593.x).\n',24:'\n\nSchönemann, P. H. (1966). A generalized solution of the orthogonal Procrustes problem. *Psychometrika*, 31, 1–10. [DOI](https://doi.org/10.1007/BF02289451).\n'+fisher,25:fisher,26:''}
for i in range(23,27):
 id=str(i);src=next(V.glob(f'v{id}-*.Rmd'));old=src.read_text();shutil.copy2(src,O/'previous_sources'/src.name);previous_words=count(old[old.index('## Scientific question'):old.rindex('## References')])
 add=(O/'chapters'/f'{id}.md').read_text().strip();split=old.rindex('## Reading path')
 new=old[:split].rstrip()+'\n\n# Expanded scientific tutorial (R07)\n\n> **Reproducibility.** New figures and numerical tables are independent Python reference calculations on synthetic teaching data or explicitly constructed examples. R recipes are supplied for local validation and have not been executed.\n\n'+helper+'\n\n'+add+'\n\n'+old[split:]
 new=new.replace('instructional source for pcaLab 0.8.0.9004','instructional source for pcaLab 0.8.0.9014')+extra_refs[i]
 words=count(new[new.index('## Scientific question'):new.rindex('## References')]);check(id+' length gate',6211<=words<=7453)
 check(id+' three cases',len(re.findall(r'^## Case [ABC]\.',add,re.M))==3);check(id+' five exercises',len(re.findall(r'\*\*Exercise \d+\.',add))==5);check(id+' five solutions',len(re.findall(r'\*\*Solution\.\*\*',add))==5)
 oc=re.findall(r'^```\{r([^\n]*)\}\n(.*?)^```\s*$',old,re.M|re.S);nc=re.findall(r'^```\{r([^\n]*)\}\n(.*?)^```\s*$',new,re.M|re.S)
 check(id+' inherited code preserved',nc[:len(oc)]==oc);labels=[a.strip().split(',')[0] for a,b in nc if a.strip() and not a.lstrip().startswith(',') and a.strip()!='eval=FALSE'];check(id+' unique chunk names',len(labels)==len(set(labels)));check(id+' new chunks not evaluated',all('eval=FALSE' in a for a,b in nc[len(oc):]))
 links=re.findall(r'!\[[^\n]*\]\(([^\n)]+)\)',new);check(id+' original infographic',f'figures09D/pcaLab_{id}.svg' in links);check(id+' five new SVG',sum(f.startswith('figuresR07/') for f in links)==5);check(id+' all figure paths',all((V/f).is_file() for f in links));check(id+' valid SVG XML',all(ET.parse(V/f).getroot().tag.endswith('svg') for f in links if f.endswith('.svg')))
 src.write_text(new);(O/'Rmd'/src.name).write_text(new);md=re.sub(r'^```\{r[^\n]*\}','```r',new,flags=re.M);(O/'md'/(src.stem+'.md')).write_text(md)
 for f in links:
  for d in ['Rmd','md']:
   dst=O/d/f;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(V/f,dst)
 script=O/'scripts'/f'v{id}-R07.R';script.write_text('# New R07 recipes only. Install pcaLab 0.8.0.9014 before running.\nlibrary(pcaLab)\n\n'+'\n\n'.join('# '+a.strip()+'\n'+b.rstrip() for a,b in nc[len(oc):])+'\n');shutil.copy2(script,B/script.name)
 output=O/'html'/(src.stem+'.html');title=re.search(r'^title: "(.*)"',new,re.M)[1]
 cp=subprocess.run(['pandoc',str(O/'md'/(src.stem+'.md')),'-o',str(output),'--from=markdown+tex_math_dollars+tex_math_single_backslash','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3',f'--resource-path={V}','--metadata=lang:en','--metadata=pagetitle:'+title],cwd=V,capture_output=True,text=True)
 (O/'qa'/f'{id}-pandoc.log').write_text(cp.stderr);check(id+' pandoc conversion',cp.returncode==0 and not cp.stderr.strip())
 soup=BeautifulSoup(output.read_text(),'html.parser');check(id+' embedded figures',len(soup.find_all('img'))+len(soup.find_all('svg'))>=len(links) and all(im.get('src','').startswith('data:') for im in soup.find_all('img')));ids={n['id'] for n in soup.select('[id]')};targets={n['href'][1:] for n in soup.select('a[href^="#"]') if n['href']!='#'};check(id+' internal navigation',targets<=ids);check(id+' MathML',len(soup.find_all('math'))>0);check(id+' retained bibliography',old[old.rindex('## References'):].strip() in new)
 rows.append(dict(id=id,file=src.name,title=title,baseline_R06_words=previous_words,narrative_words=words,added_words=words-previous_words,ratio_to_main=round(words/12422,6),word_gate='PASS',new_figures=5,new_cases=3,new_exercises=5,new_R_blocks=len(nc)-len(oc)-1,mathml=len(soup.find_all('math')),html_bytes=output.stat().st_size));print(id,words,flush=True)
with (O/'inventory_R07.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
links='\n'.join(f'<li><a href="{Path(r["file"]).stem}.html">{html.escape(r["title"])}</a><br><small>{r["narrative_words"]:,} narrative words; R execution pending</small></li>' for r in rows)
(O/'html/index.html').write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>pcaLab R07</title><style>body{{font:17px system-ui;max-width:900px;margin:3rem auto;padding:1rem;line-height:1.6}}li{{margin:1rem 0}}a{{color:#0072B2}}</style></head><body><h1>pcaLab R07: resampling, alignment and variable uncertainty</h1><p>Expanded tutorials 23–26. Embedded SVG and MathML; R chunks have not been executed.</p><ol>{links}</ol></body></html>')
d=P/'DESCRIPTION';d.write_text(d.read_text().replace('Version: 0.8.0.9013','Version: 0.8.0.9014'))
c=P/'R/compatibility.R';c.write_text(c.read_text().replace('function() "0.8.0.9013"','function() "0.8.0.9014"').replace('"0.8.0.9012", .pca_fit_version()','"0.8.0.9012", "0.8.0.9013", .pca_fit_version()'))
n=P/'NEWS.md';n.write_text('# pcaLab 0.8.0.9014 (09B-R07)\n\n* Expand tutorials 23–26 with design-aware resampling, assignment and Procrustes geometry, conditional percentile summaries, and strict Ovalles–Collins bootstrap frequencies. Add 20 independent SVG references and 20 solved exercises. Preserve estimators; R validation remains pending.\n\n'+n.read_text())
basebib=(P/'inst/validation/editorial09BR01/REFERENCES_R01.bib').read_text();keys=['JolliffeCadima2016','OvallesCollins1988','Schonemann1966','Fisher2016','Fisher2016Correction'];entries=[]
for key in keys:
 m=re.search(r'@\w+\{'+key+r',.*?(?=\n\s*@\w+\{|\Z)',basebib,re.S);check('bib key '+key,m is not None);entries.append(m.group().strip())
entries.append('''@article{FieldWelsh2007,
  author={Field, C. A. and Welsh, A. H.}, title={Bootstrapping Clustered Data}, journal={Journal of the Royal Statistical Society: Series B}, year={2007}, volume={69}, number={3}, pages={369--390}, doi={10.1111/j.1467-9868.2007.00593.x}
}''')
(O/'referencesR07.bib').write_text('\n\n'.join(entries)+'\n');shutil.copy2(O/'referencesR07.bib',B/'referencesR07.bib')
# Verify changes to existing source files against the exact previous archive.
with tarfile.open(BASE,'r:gz') as t:base={m.name.removeprefix('pcaLab/'):hashlib.sha256(t.extractfile(m).read()).hexdigest() for m in t.getmembers() if m.isfile()}
now={f.relative_to(P).as_posix():hashlib.sha256(f.read_bytes()).hexdigest() for f in P.rglob('*') if f.is_file()};allowed={'DESCRIPTION','NEWS.md','R/compatibility.R'}|{'vignettes/'+r['file'] for r in rows}
changed={k for k in base if now.get(k)!=base[k]};check('only intended baseline files changed',changed==allowed);check('no source deletion',set(base)<=set(now));check('NAMESPACE preserved',base['NAMESPACE']==now['NAMESPACE']);check('117 exports',len(re.findall(r'^export\(', (P/'NAMESPACE').read_text(),re.M))==117);check('14 S3 methods',len(re.findall(r'^S3method\(', (P/'NAMESPACE').read_text(),re.M))==14);check('40 vignettes',len(list(V.glob('v[0-9][0-9]-*.Rmd')))==40);check('36 other vignettes unchanged',all(base[k]==now[k] for k in base if re.match(r'vignettes/v\d\d-.*\.Rmd$',k) and k not in allowed));check('40 infographic files unchanged',len([k for k in base if re.match(r'vignettes/figures09D/pcaLab_\d\d\.svg$',k) and now[k]==base[k]])==40);check('man and tests unchanged',all(now[k]==base[k] for k in base if k.startswith(('man/','tests/'))));check('estimators unchanged',all(now[k]==base[k] for k in base if k.startswith('R/') and k!='R/compatibility.R'));check('R06 fit version retained in compatibility', '"0.8.0.9013", .pca_fit_version()' in c.read_text());check('all four length gates',all(6211<=r['narrative_words']<=7453 for r in rows));check('20 figures',len(figs)==20)
(O/'audit.json').write_text(json.dumps({'phase':'09B-R07','version':'0.8.0.9014','structural':checks,'independent_numeric':json.loads((O/'numeric_checks.json').read_text()),'R_executed':False},indent=2))
print('structural',len(checks),'numeric',len(json.loads((O/'numeric_checks.json').read_text())),'words',sum(r['narrative_words'] for r in rows))
