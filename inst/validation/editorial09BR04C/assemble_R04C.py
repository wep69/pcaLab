"""Apply R04C addenda to exact R04 source. Run on a fresh extracted snapshot."""
from pathlib import Path
import csv,re,shutil,subprocess,html,json,hashlib,tarfile,sys
from bs4 import BeautifulSoup
P=Path(sys.argv[1]); O=Path(sys.argv[2]); OLD=Path(sys.argv[3]); V=P/'vignettes'; B=P/'inst/validation/editorial09BR04C'; B.mkdir(parents=True,exist_ok=True)
checks={}; rows=[]
def check(k,condition):
 checks[k]=bool(condition)
 if not condition: raise AssertionError(k)
def count(s):
 s=re.sub(r'```.*?```','',s,flags=re.S);s=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',s,flags=re.S);s=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',s);s='\n'.join(l for l in s.splitlines() if not l.startswith('|'));return len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",s))
for d in ['Rmd','md','html','scripts','qa','previous_sources']:(O/d).mkdir(exist_ok=True)
shutil.copy2(OLD/'inventory_R04.csv',O/'inventory_before.csv')
for name in ['referencesR04.bib','reference_ledger_R04.csv']:shutil.copy2(OLD/name,O/name)
for row in csv.DictReader((OLD/'inventory_R04.csv').open()):
 id=row['id']; src=V/row['file']; s=src.read_text();shutil.copy2(src,O/'previous_sources'/src.name)
 start=re.search(r'^# Part ',s,re.M).start(); end=s.rindex('# References'); body=s[start:end]; check(id+' prior count',count(body)==int(row['narrative_words']))
 add=(O/'addenda'/f'{id}.md').read_text().strip()
 new=s[:end].rstrip()+'\n\n'+add+'\n\n'+s[end:]; new=new.replace('instructional source for pcaLab 0.8.0.9009','instructional source for pcaLab 0.8.0.9010')
 new=new.replace('## Current API contracts (0.8.0.9009)','## Current API contracts (0.8.0.9010)')
 words=count(new[re.search(r'^# Part ',new,re.M).start():new.rindex('# References')]); check(id+' length gate',6211<=words<=7453)
 check(id+' preserved prior text',s[:end].rstrip().replace('instructional source for pcaLab 0.8.0.9009','instructional source for pcaLab 0.8.0.9010').replace('## Current API contracts (0.8.0.9009)','## Current API contracts (0.8.0.9010)') in new)
 oldchunks=re.findall(r'```\{r([^\n]*)\}\n(.*?)\n```',s,re.S); chunks=re.findall(r'```\{r([^\n]*)\}\n(.*?)\n```',new,re.S)
 check(id+' inherited chunks unchanged',chunks[:len(oldchunks)]==oldchunks);check(id+' chunk names unique',len({a.strip().split(',')[0] for a,b in chunks})==len(chunks))
 links=re.findall(r'!\[[^\n]*\]\(([^\n)]+)\)',new);check(id+' figures unchanged',links==re.findall(r'!\[[^\n]*\]\(([^\n)]+)\)',s));check(id+' figure sources exist',all((V/f).is_file() for f in links));check(id+' five reference figures',sum(f.startswith('figuresR04/') for f in links)==5)
 check(id+' exercises preserved',len(re.findall(r'\*\*Exercise \d',new))==len(re.findall(r'\*\*Exercise \d',s))==5)
 check(id+' three cases preserved',len(re.findall(r'^## Case [ABC]\.',new,re.M))==len(re.findall(r'^## Case [ABC]\.',s,re.M))==3)
 src.write_text(new); (O/'Rmd'/src.name).write_text(new)
 md=re.sub(r'^```\{r[^\n]*\}','```r',new,flags=re.M); (O/'md'/(src.stem+'.md')).write_text(md)
 for f in links:
  for d in ['Rmd','md']:
   dst=O/d/f; dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(V/f,dst)
 for d in ['Rmd','md']:shutil.copy2(V/'referencesR04.bib',O/d/'referencesR04.bib')
 registry=next(b for a,b in oldchunks if 'get_case <- function(id)' in b)
 newchunks=chunks[len(oldchunks):]; script=O/'scripts'/f'v{id}-new.R';script.write_text('# R04C new recipes only. Requires installed pcaLab.\n'+registry+'\n\n'+'\n\n'.join('# '+a.strip()+'\n'+b for a,b in newchunks)+'\n');shutil.copy2(script,B/script.name)
 output=O/'html'/(src.stem+'.html'); cp=subprocess.run(['pandoc',str(O/'md'/(src.stem+'.md')),'-o',str(output),'--from=markdown+tex_math_dollars+tex_math_single_backslash','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3','--citeproc',f'--resource-path={V}','--metadata=lang:en','--metadata=pagetitle:'+row['title']],cwd=V,capture_output=True,text=True)
 (O/'qa'/f'{id}-pandoc.log').write_text(cp.stderr);check(id+' pandoc conversion',cp.returncode==0 and not cp.stderr.strip()); soup=BeautifulSoup(output.read_text(),'html.parser'); check(id+' embedded figures',len(soup.find_all('svg'))+len(soup.find_all('img'))>=len(links) and all(im.get('src','').startswith('data:') for im in soup.find_all('img')))
 cited=set(re.findall(r'@([A-Za-z][A-Za-z0-9]+)',re.sub(r'```.*?```','',new,flags=re.S))); actual=set(x.get('id','')[4:] for x in soup.select('#refs > div[id^="ref-"]'));check(id+' citations resolved',cited==actual)
 check(id+' MathML preserved',len(soup.find_all('math'))>=int(row['mathml']))
 ids={n['id'] for n in soup.select('[id]')}; targets={n['href'][1:] for n in soup.select('a[href^="#"]') if n['href']!='#'};check(id+' internal links resolved',targets<=ids)
 rows.append(dict(row,previous_words=int(row['narrative_words']),added_words=words-int(row['narrative_words']),narrative_words=words,ratio_to_main=round(words/12422,6),words_to_minimum=max(0,6211-words),word_gate='PASS',added_R_blocks=len(newchunks),mathml=len(soup.find_all('math')),html_bytes=output.stat().st_size))
 print(id,words,len(newchunks),len(soup.find_all('math')),flush=True)
with (O/'inventory_R04C.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
links='\n'.join(f'<li><a href="{Path(r["file"]).stem}.html">{html.escape(r["title"])}</a><br><small>{r["narrative_words"]:,} narrative words; R execution pending</small></li>' for r in rows)
(O/'html/index.html').write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>pcaLab R04 complementary</title><style>body{{font:17px system-ui;max-width:900px;margin:3rem auto;padding:1rem;line-height:1.6}}li{{margin:1rem 0}}a{{color:#0072B2}}</style></head><body><h1>pcaLab R04: complementary reading editions</h1><p>Six specialized tutorials within the editorial length range. Embedded SVG and MathML. R chunks have not been executed.</p><ol>{links}</ol></body></html>')
# Version and migration bookkeeping only.
p=P/'DESCRIPTION';p.write_text(p.read_text().replace('Version: 0.8.0.9009','Version: 0.8.0.9010'))
p=P/'R/compatibility.R';p.write_text(p.read_text().replace('.pca_fit_version <- function() "0.8.0.9009"','.pca_fit_version <- function() "0.8.0.9010"').replace('"0.8.0.9008", .pca_fit_version()', '"0.8.0.9008", "0.8.0.9009", .pca_fit_version()'))
p=P/'NEWS.md';p.write_text('# pcaLab 0.8.0.9010 (09B-R04 complementary)\n\n* Complete the editorial length target for tutorials 06–11, with further scientific derivations, teaching activities, independent numerical references and limitations. No estimator changes; R execution remains pending.\n\n'+p.read_text())
for name in ['reference_R04C.py','assemble_R04C.py','inventory_R04C.csv','numeric_reference_R04C.csv','numeric_checks.json','reference_ledger_R04.csv']:shutil.copy2(O/name,B/name)
with tarfile.open(OLD.parent/'pcaLab_0.8.0.9009_source_09B-R04.tar.gz') as tf: prev={m.name.removeprefix('pcaLab/'):hashlib.sha256(tf.extractfile(m).read()).hexdigest() for m in tf.getmembers() if m.isfile()}
now={p.relative_to(P).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in P.rglob('*') if p.is_file()};changed=sorted(k for k in prev if prev[k]!=now.get(k));expected={'DESCRIPTION','NEWS.md','R/compatibility.R'}|{'vignettes/'+r['file'] for r in rows};check('only expected prior files changed',set(changed)==expected)
check('40 vignettes',len(list(V.glob('v[0-9][0-9]-*.Rmd')))==40);check('117 public functions',len(re.findall(r'^export\(', (P/'NAMESPACE').read_text(),re.M))==117);check('14 S3 methods',len(re.findall(r'^S3method\(', (P/'NAMESPACE').read_text(),re.M))==14);check('40 infographics unchanged',sum(k.startswith('vignettes/figures09D/') and k.endswith('.svg') and prev[k]==now.get(k) for k in prev)==40);check('30 R04 figures unchanged',sum(k.startswith('vignettes/figuresR04/') and k.endswith('.svg') and prev[k]==now.get(k) for k in prev)==30)
check('26 numerical metrics',len(list(csv.DictReader((O/'numeric_reference_R04C.csv').open())))==26)
with (O/'alteracoes_R04C.csv').open('w',newline='') as f:w=csv.writer(f);w.writerow(['path','status','old_sha256','new_sha256']);w.writerows((k,'modified',prev[k],now[k]) for k in changed);w.writerows((k,'added','',now[k]) for k in sorted(set(now)-set(prev)))
(O/'audit.json').write_text(json.dumps({'checks':checks,'passed':sum(checks.values()),'R_executed':False,'numeric_checks':json.loads((O/'numeric_checks.json').read_text()),'words':sum(r['narrative_words'] for r in rows),'added_words':sum(r['added_words'] for r in rows),'word_gates_passed':sum(r['word_gate']=='PASS' for r in rows)},indent=2))
print('total',sum(r['narrative_words'] for r in rows),'added',sum(r['added_words'] for r in rows),'checks',len(checks))
