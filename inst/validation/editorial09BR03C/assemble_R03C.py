from pathlib import Path
import csv, re, sys, shutil, hashlib, json, subprocess, html, tarfile
from bs4 import BeautifulSoup
P=Path(sys.argv[1]); O=Path(sys.argv[2]); OLD=Path(sys.argv[3]); V=P/'vignettes'
B=P/'inst/validation/editorial09BR03C'; B.mkdir(parents=True,exist_ok=True)
prev=list(csv.DictReader((OLD/'inventory_R03.csv').open()))
checks={}; counts=[]
def check(k,cond):
 checks[k]=bool(cond)
 if not cond: raise AssertionError(k)
def count(s):
 s=re.sub(r'```.*?```','',s,flags=re.S);s=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',s,flags=re.S);s=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',s);s='\n'.join(l for l in s.splitlines() if not l.startswith('|'));return len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",s))
for d in ['Rmd','md','html','scripts','qa','previous_sources']:(O/d).mkdir(exist_ok=True)
for d in ['Rmd','md']:
 for name in ['figures09D','figuresR03']:
  shutil.copytree(OLD/d/name,O/d/name,dirs_exist_ok=True)
 shutil.copy2(V/'referencesR03.bib',O/d/'referencesR03.bib')
shutil.copy2(V/'referencesR03.bib',O/'referencesR03.bib')
shutil.copy2(OLD/'reference_ledger_R03.csv',O/'reference_ledger_R03.csv')
shutil.copy2(OLD/'inventory_R03.csv',O/'inventory_before.csv')
for row in prev:
 id=row['id'];src=V/row['file'];s=src.read_text();shutil.copy2(src,O/'previous_sources'/src.name)
 a=(O/'addenda'/f'{id}.md').read_text().strip()
 body=s[s.index('# Part I.'):s.rindex('# References')]
 check(id+' baseline count',count(body)==int(row['narrative_words']))
 new=s[:s.rindex('# References')].rstrip()+'\n\n'+a+'\n\n# References\n'
 new=new.replace('Reading edition for pcaLab 0.8.0.9007.','Reading edition for pcaLab 0.8.0.9008.')
 words=count(new[new.index('# Part I.'):new.rindex('# References')]); check(id+' editorial length',6211<=words<=7453)
 check(id+' prior body preserved',body.rstrip() in new)
 oldchunks=re.findall(r'```\{r([^\n]*)\}\n(.*?)\n```',s,flags=re.S)
 chunks=re.findall(r'```\{r([^\n]*)\}\n(.*?)\n```',new,flags=re.S)
 check(id+' prior chunks unchanged',chunks[:len(oldchunks)]==oldchunks)
 check(id+' unique chunk names',len({a.strip().split(',')[0] for a,b in chunks})==len(chunks))
 check(id+' six image references',len(re.findall(r'!\[[^\n]*\]\(([^\n]+)\)',new))==6)
 check(id+' links to source figures',all((V/f).is_file() for f in re.findall(r'!\[[^\n]*\]\(([^\n]+)\)',new)))
 src.write_text(new);(O/'Rmd'/src.name).write_text(new)
 md=re.sub(r'^```\{r[^\n]*\}','```r',new,flags=re.M); (O/'md'/(src.stem+'.md')).write_text(md)
 recipe=[(a,b) for a,b in chunks if not a.strip().startswith('setup')]
 script='\n\n'.join('# '+a.strip()+'\n'+b for a,b in recipe)+'\n'
 (O/'scripts'/(src.stem+'.R')).write_text(script);shutil.copy2(O/'scripts'/(src.stem+'.R'),B/(src.stem+'.R'))
 # Save new recipes independently so the validation can run only new material.
 (B/(id+'-new.R')).write_text('\n\n'.join(b for a,b in chunks[len(oldchunks):])+'\n')
 output=O/'html'/(src.stem+'.html');cp=subprocess.run(['pandoc',str(O/'md'/(src.stem+'.md')),'-o',str(output),'--from=markdown+tex_math_dollars','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3','--citeproc',f'--resource-path={V}','--metadata=lang:en','--metadata=pagetitle:'+row['title']],cwd=V,capture_output=True,text=True)
 (O/'qa'/(id+'-pandoc.log')).write_text(cp.stderr);check(id+' pandoc conversion',cp.returncode==0 and not cp.stderr.strip()); soup=BeautifulSoup(output.read_text(),'html.parser');check(id+' embedded SVG',len(soup.find_all('svg'))==6 and all(im.get('src','').startswith('data:') for im in soup.find_all('img')))
 cited=set(re.findall(r'@([A-Za-z][A-Za-z0-9]+)',new));actual=set(x.get('id','')[4:] for x in soup.select('#refs > div[id^="ref-"]'));check(id+' citations resolved',cited==actual)
 check(id+' prior exercise count',len(re.findall(r'\*\*Exercise \d',new))==5)
 check(id+' MathML preserved',len(soup.find_all('math'))>=int(row['mathml']))
 counts.append(dict(row,previous_words=int(row['narrative_words']),added_words=words-int(row['narrative_words']),narrative_words=words,ratio_to_main=round(words/12422,6),word_gate='PASS',r_blocks=len(recipe),mathml=len(soup.find_all('math')),html_bytes=output.stat().st_size))
 print(id,words,len(recipe),len(soup.find_all('math')),flush=True)
with (O/'inventory_R03C.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=list(counts[0]));w.writeheader();w.writerows(counts)
links='\n'.join(f'<li><a href="{Path(c["file"]).stem}.html">{html.escape(c["title"])}</a> <small>({c["narrative_words"]:,} narrative words; R execution pending)</small></li>' for c in counts)
(O/'html/index.html').write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>pcaLab R03 complementary reading editions</title><style>body{{font-family:system-ui;max-width:900px;margin:3rem auto;padding:1rem;line-height:1.6}}li{{margin:1.2rem 0}}small{{display:block;color:#52606d}}a{{color:#0072B2}}</style></head><body><h1>pcaLab R03 complementary</h1><p>Five specialized tutorials within the editorial length range. Embedded SVG and MathML. R chunks have not been executed.</p><ol>{links}</ol></body></html>')
# Version and migration bookkeeping only. No estimator changes.
p=P/'DESCRIPTION';p.write_text(p.read_text().replace('Version: 0.8.0.9007','Version: 0.8.0.9008'))
p=P/'R/compatibility.R';s=p.read_text().replace('.pca_fit_version <- function() "0.8.0.9007"','.pca_fit_version <- function() "0.8.0.9008"').replace('"0.8.0.9006", .pca_fit_version()', '"0.8.0.9006", "0.8.0.9007", .pca_fit_version()');p.write_text(s)
p=P/'NEWS.md';p.write_text('# pcaLab 0.8.0.9008 (09B-R03 complementary)\n\n* Extend specialized tutorials 01–05 to satisfy the editorial length target of 50–60% of the integrated tutorial. Add independent numerical references and exact derivations, without modifying estimators. R execution remains pending.\n\n'+p.read_text())
for name in ['reference.py','assemble_R03C.py','inventory_R03C.csv','numeric_reference_R03C.csv','reference_ledger_R03.csv']:shutil.copy2(O/name,B/name)
# Check all inherited files against the exact extracted prior archive.
with tarfile.open(OLD.parent/'pcaLab_0.8.0.9007_source_09B-R03.tar.gz') as tf:
 old={m.name.removeprefix('pcaLab/'):hashlib.sha256(tf.extractfile(m).read()).hexdigest() for m in tf.getmembers() if m.isfile()}
new={p.relative_to(P).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in P.rglob('*') if p.is_file()}
changed=sorted(k for k in old if old[k]!=new.get(k)); expected={'DESCRIPTION','NEWS.md','R/compatibility.R'}|{'vignettes/'+r['file'] for r in prev}
check('only expected inherited files changed',set(changed)==expected)
check('40 vignettes preserved',len(list(V.glob('v[0-9][0-9]-*.Rmd')))==40)
check('117 exports preserved',len(re.findall(r'^export\(', (P/'NAMESPACE').read_text(),re.M))==117)
check('14 S3 methods preserved',len(re.findall(r'^S3method\(', (P/'NAMESPACE').read_text(),re.M))==14)
check('40 infographic files identical',sum(k.startswith('vignettes/figures09D/') and k.endswith('.svg') and old[k]==new[k] for k in old)==40)
check('25 reference figures unchanged',sum(k.startswith('vignettes/figuresR03/') and k.endswith('.svg') and old[k]==new[k] for k in old)==25)
check('numeric references present',len(list(csv.DictReader((O/'numeric_reference_R03C.csv').open())))==33)
with (O/'alteracoes_R03C.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['path','status','old_sha256','new_sha256']);w.writerows((k,'modified',old[k],new[k]) for k in changed);w.writerows((k,'added','',new[k]) for k in sorted(set(new)-set(old)))
(O/'audit.json').write_text(json.dumps({'checks':checks,'passed':sum(checks.values()),'R_executed':False,'python_numeric_assertions':5,'total_words':sum(int(c['narrative_words']) for c in counts),'added_words':sum(int(c['added_words']) for c in counts)},indent=2))
print('total',sum(c['narrative_words'] for c in counts),'added',sum(c['added_words'] for c in counts),'checks',len(checks))
