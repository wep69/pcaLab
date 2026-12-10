"""Assemble R10 on fresh R09. Run build_reference.py first; no R execution."""
from pathlib import Path
import sys,re,csv,json,shutil,subprocess,hashlib,tarfile,html,xml.etree.ElementTree as ET
from bs4 import BeautifulSoup
P=Path(sys.argv[1]).resolve();O=Path(sys.argv[2]).resolve();BASE=Path(sys.argv[3]).resolve();V=P/'vignettes'; B=P/'inst/validation/editorial09BR10'; B.mkdir(parents=True,exist_ok=True)
for d in ['Rmd','md','html','scripts','qa','previous_sources']:(O/d).mkdir(exist_ok=True)
checks={}; rows=[]
def check(k,v):
 checks[k]=bool(v)
 if not v:raise AssertionError(k)
def count(s):
 s=re.sub(r'```.*?```','',s,flags=re.S);s=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',s,flags=re.S);s=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',s);s='\n'.join(l for l in s.splitlines() if not l.startswith('|'));return len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",s))
figs=list(csv.DictReader((O/'figure_inventory.csv').open()));shutil.copytree(O/'figuresR10',V/'figuresR10',dirs_exist_ok=True)
refs={36:[('Gabriel1971','Gabriel, K. R. (1971). The biplot graphic display of matrices with application to principal component analysis. *Biometrika*, 58(3), 453–467.','10.1093/biomet/58.3.453')],39:[('HubertArabie1985','Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of Classification*, 2, 193–218.','10.1007/BF01908075')]}
for i in range(36,40):
 id=str(i);src=next(V.glob('v'+id+'-*.Rmd'));old=src.read_text();(O/'previous_sources'/src.name).write_text(old)
 previous_words=count(old[old.index('## Scientific question'):old.rindex('## References')]); add=(O/'chapters'/f'{id}.md').read_text()
 if i==39: add=add.replace('The ARI is invariant to permutation of class labels','The adjusted Rand index (Hubert and Arabie, 1985) is invariant to permutation of class labels')
 for f in [r for r in figs if r['chapter']==id]:
  n=f['figure'];caption=f"*Figure R10-{id}.{n}. {f['title']}. Independent Python reference or reanalysis of stored 09A independent evidence, not evaluated R output. Source: `{f['source']}` in the R10 validation data folder.*"
  add=add.replace(f'[[FIG{n}]]',f"![Figure R10-{id}.{n}. {f['title']}.](figuresR10/{f['file']})\n\n{caption}")
 check(id+' no placeholders','[[FIG' not in add)
 pos=old.rindex('## Reading path');new=old[:pos].rstrip()+'\n\n'+add.rstrip()+'\n\n'+old[pos:]
 new=new.replace('instructional source for pcaLab 0.8.0.9004','instructional source for pcaLab 0.8.0.9017')
 for _,ref,doi in refs.get(i,[]):new+='\n\n'+ref+f' [DOI](https://doi.org/{doi}).'
 new+='\n';words=count(new[new.index('## Scientific question'):new.rindex('## References')]);gate=6211<=words<=7453;checks[id+' length gate']=gate
 check(id+' three cases',len(re.findall(r'^## Case [ABC]\.',add,re.M))==3);check(id+' five exercises',len(re.findall(r'\*\*Exercise \d+\.',add))==5);check(id+' five solutions',len(re.findall(r'\*\*Solution\.\*\*',add))==5)
 oc=re.findall(r'^```\{r([^\n]*)\}\n(.*?)^```\s*$',old,re.M|re.S);nc=re.findall(r'^```\{r([^\n]*)\}\n(.*?)^```\s*$',new,re.M|re.S)
 check(id+' inherited code preserved',nc[:len(oc)]==oc);labels=[a.strip().split(',')[0] for a,b in nc if a.strip() and not a.lstrip().startswith(',') and a.strip()!='eval=FALSE'];check(id+' unique chunk labels',len(labels)==len(set(labels)));check(id+' new code not evaluated',all('eval=FALSE' in a.replace(' ','') for a,b in nc[len(oc):]))
 links=re.findall(r'!\[[^\n]*\]\(([^\n)]+)\)',new);check(id+' original infographic',f'figures09D/pcaLab_{id}.svg' in links);check(id+' five new SVG',sum(f.startswith('figuresR10/') for f in links)==5);check(id+' all figure paths',all((V/f).exists() for f in links))
 for f in links:
  if f.endswith('.svg'): ET.parse(V/f)
  for d in ['Rmd','md']:
   dst=O/d/f;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(V/f,dst)
 src.write_text(new);(O/'Rmd'/src.name).write_text(new);md=re.sub(r'^```\{r[^\n]*\}','```r',new,flags=re.M);(O/'md'/(src.stem+'.md')).write_text(md)
 script=O/'scripts'/f'v{id}-R10.R';script.write_text('# New R10 recipes only. Run chapter in order. R execution pending.\n'+'\n\n'.join('# '+a.strip()+'\n'+b.rstrip() for a,b in nc[len(oc):])+'\n');shutil.copy2(script,B/script.name)
 output=O/'html'/(src.stem+'.html');title=re.search(r'^title: "(.*)"',new,re.M)[1]
 cp=subprocess.run(['pandoc',str(O/'md'/(src.stem+'.md')),'-o',str(output),'--from=markdown+tex_math_dollars+tex_math_single_backslash','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3',f'--resource-path={V}','--metadata',f'title={title}'],capture_output=True,text=True)
 (O/'qa'/f'{id}-pandoc.log').write_text(cp.stderr);check(id+' pandoc conversion',cp.returncode==0);check(id+' pandoc no warnings',not cp.stderr.strip())
 soup=BeautifulSoup(output.read_text(),'html.parser');check(id+' embedded figures',len(soup.find_all('img'))+len(soup.find_all('svg'))>=len(links) and all(im.get('src','').startswith('data:') for im in soup.find_all('img')));ids={n['id'] for n in soup.find_all(id=True)};check(id+' internal links',all(a['href'][1:] in ids for a in soup.find_all('a',href=True) if a['href'].startswith('#') and len(a['href'])>1));check(id+' mathml',bool(soup.find('math')))
 rows.append(dict(id=id,file=src.name,title=title,baseline_R09_words=previous_words,narrative_words=words,added_words=words-previous_words,ratio_to_main=round(words/12422,6),word_gate='PASS' if gate else 'PENDING',new_figures=5,new_cases=3,new_exercises=5,new_R_blocks=len(nc)-len(oc)))
with (O/'inventory_R10.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
links='\n'.join(f'<li><a href="{Path(r["file"]).stem}.html">{html.escape(r["title"])}</a><br><small>{r["narrative_words"]:,} narrative words; R execution pending</small></li>' for r in rows)
(O/'html/index.html').write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>pcaLab R10</title><style>body{{font:17px system-ui;max-width:900px;margin:3rem auto;padding:0 1rem;line-height:1.6}}li{{margin:1.2rem 0}}small{{color:#555}}</style></head><body><h1>pcaLab 0.8.0.9017: R10</h1><p>Reading editions. Independent Python figures and stored 09A evidence; native R execution remains pending.</p><ol start="36">{links}</ol><p><a href="../interactive/frozen_scores_3d.html">Independent interactive 3D demonstration</a></p></body></html>')
d=P/'DESCRIPTION';d.write_text(d.read_text().replace('Version: 0.8.0.9016','Version: 0.8.0.9017'))
c=P/'R/compatibility.R';c.write_text(c.read_text().replace('function() "0.8.0.9016"','function() "0.8.0.9017"').replace('"0.8.0.9015", .pca_fit_version()','"0.8.0.9015", "0.8.0.9016", .pca_fit_version()'))
n=P/'NEWS.md';n.write_text('# pcaLab 0.8.0.9017 (09B-R10)\n\n* Expand vignettes 36–39: frozen 3D geometry, publication export, Explorer and agronomy teaching, snapshot reports and benchmark interpretation. Add 20 independent SVGs, an independent interactive HTML example, reference data and local validation recipes. Preserve the historical 09A driver and supply a version-adapted pilot driver. No estimator changes; native R validation remains pending.\n\n'+n.read_text())
basebib=(P/'inst/validation/editorial09BR01/REFERENCES_R01.bib').read_text();entries=[]
for key in ['JolliffeCadima2016','Gabriel1971','HubertArabie1985']:
 m=re.search(r'@\w+\{'+key+r',.*?(?=\n\s*@\w+\{|\Z)',basebib,re.S); check('inherited reference '+key,m is not None);entries.append(m.group().strip())
(O/'referencesR10.bib').write_text('\n\n'.join(entries)+'\n')
with (O/'reference_ledger_R10.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['reference','doi','chapters','verification_scope']);w.writerow(['Jolliffe and Cadima 2016','10.1098/rsta.2015.0202','36–39','Inherited R01 and existing vignettes'])
 for i,rr in refs.items():
  for key,ref,doi in rr:w.writerow([key,doi,i,'Inherited R01 bibliography; no new external verification'])
# Historical benchmark remains byte-identical; adapted copy changes guard/header only.
original=(P/'inst/validation/benchmark09A/benchmark_09A.R').read_text(); adapted=original.replace('# Run after installing pcaLab 0.8.0.9001 in an isolated library.','# R10 adaptation of the historical 09A pilot. Run after installing pcaLab 0.8.0.9017. Not executed in R.').replace("=='0.8.0.9001'","=='0.8.0.9017'")
check('adapted guard',"=='0.8.0.9017'" in adapted and original!=adapted);(O/'scripts/benchmark_09A_R10.R').write_text(adapted);shutil.copy2(O/'scripts/benchmark_09A_R10.R',B/'benchmark_09A_R10.R')
for f in ['build_reference.py','assemble_R10.py','figure_inventory.csv','inventory_R10.csv','numeric_reference.csv','numeric_checks.json','referencesR10.bib','reference_ledger_R10.csv']:
 shutil.copy2(O/f,B/f)
for d in ['data','chapters','interactive']:shutil.copytree(O/d,B/d,dirs_exist_ok=True)
widget=BeautifulSoup((O/'interactive/frozen_scores_3d.html').read_text(),'html.parser');check('interactive plotly script embedded',all(not a.get('src') for a in widget.find_all('script')) and bool(widget.find('div',class_='plotly-graph-div')))
with tarfile.open(BASE,'r:gz') as t:base={m.name.removeprefix('pcaLab/'):hashlib.sha256(t.extractfile(m).read()).hexdigest() for m in t.getmembers() if m.isfile()}
now={f.relative_to(P).as_posix():hashlib.sha256(f.read_bytes()).hexdigest() for f in P.rglob('*') if f.is_file()};allowed={'DESCRIPTION','NEWS.md','R/compatibility.R'}|{'vignettes/'+r['file'] for r in rows}
changed={k for k in base if now.get(k)!=base[k]};check('only intended baseline files changed',changed==allowed);check('no source deletion',set(base)<=set(now));check('NAMESPACE preserved',base['NAMESPACE']==now['NAMESPACE']);check('117 exports',len(re.findall(r'^export\(', (P/'NAMESPACE').read_text(),re.M))==117);check('14 S3 methods',len(re.findall(r'^S3method\(', (P/'NAMESPACE').read_text(),re.M))==14);check('40 Rmd vignettes',len(list(V.glob('*.Rmd')))==40);check('40 original SVG',len(list((V/'figures09D').glob('*.svg')))==40);check('all 20 new SVG',len(list((V/'figuresR10').glob('*.svg')))==20);check('historical benchmark preserved',base['inst/validation/benchmark09A/benchmark_09A.R']==now['inst/validation/benchmark09A/benchmark_09A.R']);check('all estimators preserved',all(now[k]==base[k] for k in base if k.startswith('R/') and k!='R/compatibility.R'));check('tests preserved',all(now[k]==base[k] for k in base if k.startswith('tests/')))
with (O/'alteracoes_R10.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['path','status','sha256_before','sha256_after']);w.writerows((k,'modified' if k in base else 'added',base.get(k,''),now[k]) for k in sorted(now) if base.get(k)!=now[k])
audit={'version':'0.8.0.9017','scope':'static documentation, independent numerical checks; R not executed','checks':checks,'passed':sum(checks.values()),'total':len(checks),'numeric_checks':json.loads((O/'numeric_checks.json').read_text()),'baseline_files':len(base),'files_before_final_records':len(now),'changed_baseline_files':sorted(changed),'inventory':rows}
(O/'audit.json').write_text(json.dumps(audit,indent=2));shutil.copy2(O/'audit.json',B/'audit.json');shutil.copy2(O/'alteracoes_R10.csv',B/'alteracoes_R10.csv');print(json.dumps({k:v for k,v in audit.items() if k not in ['checks','numeric_checks']},indent=2))
