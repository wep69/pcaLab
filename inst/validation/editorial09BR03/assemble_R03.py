from pathlib import Path
import re,sys,tarfile,shutil,json,hashlib,csv,subprocess,html
from bs4 import BeautifulSoup
import pandas as pd
P=Path(sys.argv[1]); O=Path(sys.argv[2]); V=P/'vignettes'; B=P/'inst/validation/editorial09BR03'; B.mkdir(parents=True,exist_ok=True)
for d in ['Rmd','md','html','scripts','previous_sources','qa']:(O/d).mkdir(exist_ok=True)
F=O/'figuresR03'; shutil.copytree(F,V/'figuresR03',dirs_exist_ok=True)
# Keep only cited records in new shared bibliography. Old bibliographic collection stays untouched.
allbib=(P/'inst/validation/editorial09BR01/REFERENCES_R01.bib').read_text()
records={m.group(1):m.group(0).strip() for m in re.finditer(r'(?ms)^@\w+\{([^,]+),.*?(?=^@\w+\{|\Z)',allbib)}
texts={i:(O/'chapters'/f'v{i:02d}.md').read_text() for i in range(1,6)}
keys=sorted(set(k for s in texts.values() for k in re.findall(r'@([A-Za-z][A-Za-z0-9]+)',s)))
assert all(k in records for k in keys),keys
bib='\n\n'.join(records[k] for k in keys)+'\n'; (V/'referencesR03.bib').write_text(bib);(O/'referencesR03.bib').write_text(bib)
inv=pd.read_csv(F/'figure_inventory.csv'); counts=[]; recipe_count=0
setup='''```{r setup, include=FALSE}
knitr::opts_chunk$set(eval=FALSE, collapse=TRUE, comment="#>")
```

## Data initialization

The following initialization reads the installed R01 registry and selects only the active columns in their recorded order. Run it once in a clean R session before the chapter's recipes. All examples are intentionally unevaluated in the reading edition.

```{r registry}
library(pcaLab)
root <- system.file("validation", "editorial09BR01", package="pcaLab")
stopifnot(nzchar(root))
registry <- read.csv(file.path(root,"dataset_registry.csv"), stringsAsFactors=FALSE)
get_case <- function(id) {
  r <- registry[registry$dataset==id,,drop=FALSE]
  stopifnot(nrow(r)==1L)
  d <- read.csv(file.path(root,"datasets",r$file),stringsAsFactors=FALSE)
  vars <- strsplit(r$response_columns,";",fixed=TRUE)[[1L]]
  list(data=d, x=as.matrix(d[,vars,drop=FALSE]), registry=r)
}
```
'''
status='**Reading edition for pcaLab 0.8.0.9007.** The chapter contains mathematical derivations, synthetic registry datasets, independent numerical reference figures and R recipes. All R examples are intentionally unevaluated. No R package output, performance measurement, or runtime validation is claimed. The original infographic is a conceptual summary; the five additional figures are independent calculations and explicitly labeled.\n\n'
for i in range(1,6):
 id=f'v{i:02d}'; src=next(V.glob(id+'-*.Rmd')); previous=src.read_text(); shutil.copy2(src,O/'previous_sources'/src.name)
 yaml=previous.split('---',2)[1].strip(); yaml=yaml.replace('output: rmarkdown::html_vignette','output: rmarkdown::html_vignette\nbibliography: referencesR03.bib\nlink-citations: true')
 title=re.search(r'^title: "(.*)"',yaml,re.M).group(1)
 text=texts[i]; seq=[0]
 def fig(m):
  n=int(m.group(1)); row=inv[(inv.chapter==id)&(inv.file.str.startswith(f'{i:02d}-{n:02d}-'))].iloc[0];seq[0]+=1
  return f'![Figure {seq[0]}. {row.caption} Source: {row.source}. Independent Python reference.](figuresR03/{row.file})'
 text=re.sub(r'\{\{FIG(\d+)\}\}',fig,text);assert seq[0]==5
 # Count narrative according to R02 convention, excluding code, formulas, images, table rows and bibliographic section.
 clean=re.sub(r'```.*?```','',text,flags=re.S);clean=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',clean,flags=re.S);clean=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',clean);clean='\n'.join(l for l in clean.splitlines() if not l.startswith('|'));words=len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",clean))
 doc='---\n'+yaml+'\n---\n\n'+status+f'![Original infographic for {id}, preserved from 09D.](figures09D/pcaLab_{i:02d}.svg)\n\n'+setup+'\n'+text+'\n\n# References\n'
 src.write_text(doc); (O/'Rmd'/src.name).write_text(doc)
 md=re.sub(r'^```\{r[^\n]*\}', '```r',doc,flags=re.M); (O/'md'/(src.stem+'.md')).write_text(md)
 # Portable R scripts include registry; omit only knitr setup chunk.
 chunks=re.findall(r'```\{r([^\n]*)\}\n(.*?)\n```',doc,flags=re.S); recipe=[(a,b) for a,b in chunks if not a.strip().startswith('setup')]
 script='\n\n'.join('# '+a.strip()+'\n'+b for a,b in recipe)+'\n';(O/'scripts'/(src.stem+'.R')).write_text(script);shutil.copy2(O/'scripts'/(src.stem+'.R'),B/(src.stem+'.R'))
 recipe_count+=len(recipe)
 out=O/'html'/(src.stem+'.html');cmd=['pandoc',str(O/'md'/(src.stem+'.md')),'-o',str(out),'--from=markdown+tex_math_dollars','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3','--citeproc',f'--resource-path={V}','--metadata=lang:en','--metadata=pagetitle:'+title]
 cp=subprocess.run(cmd,cwd=V,capture_output=True,text=True);(O/'qa'/(id+'-pandoc.log')).write_text(cp.stderr);assert cp.returncode==0,cp.stderr
 soup=BeautifulSoup(out.read_text(),'html.parser');imgs=soup.find_all('img');mathml=len(soup.find_all('math'));assert len(soup.find_all('svg'))==6 and all(im.get('src','').startswith('data:') for im in imgs),(id,len(soup.find_all('svg')));assert mathml>0
 cited=sorted(set(re.findall(r'@([A-Za-z][A-Za-z0-9]+)',text)))
 actual=set(x.get('id','')[4:] for x in soup.select('#refs > div[id^="ref-"]'));assert actual==set(cited),(id,actual,cited)
 counts.append(dict(id=id,file=src.name,title=title,narrative_words=words,ratio_to_main=round(words/12422,6),min_words=6211,max_words=7453,word_gate='PASS' if 6211<=words<=7453 else 'PENDING',cases=3,exercises=len(re.findall(r'\*\*Exercise \d',text)),new_figures=5,r_blocks=len(recipe),mathml=mathml,citations=len(cited),html_bytes=out.stat().st_size))
 print(id,words,len(recipe),mathml,len(cited),flush=True)
# Reference ledger of only cited keys, update verification of Zou, leave others at prior status.
ledger=pd.read_csv(P/'inst/validation/editorial09BR01/reference_ledger.csv'); ledger=ledger[ledger.key.isin(keys)].copy(); ledger.loc[ledger.key=='Zou2006',['source','evidence','status']]=['https://www.tandfonline.com/doi/abs/10.1198/106186006X113430','publisher plus University of Minnesota repository; DOI and pagination confirmed','identified'];ledger.to_csv(O/'reference_ledger_R03.csv',index=False)
pd.DataFrame(counts).to_csv(O/'inventory_R03.csv',index=False)
# Maintain all 40 source files and current 117 exports.
assert len(list(V.glob('v[0-9][0-9]-*.Rmd')))==40
p=P/'DESCRIPTION';p.write_text(p.read_text().replace('Version: 0.8.0.9006','Version: 0.8.0.9007'))
p=P/'R/compatibility.R';s=p.read_text().replace('.pca_fit_version <- function() "0.8.0.9006"','.pca_fit_version <- function() "0.8.0.9007"').replace('"0.8.0.9005", .pca_fit_version()', '"0.8.0.9005", "0.8.0.9006", .pca_fit_version()');p.write_text(s)
p=P/'NEWS.md';p.write_text('# pcaLab 0.8.0.9007 (09B-R03; specialized tutorials 01–05)\n\n* Rewrite five tutorials with derivations, contrasting cases, solved exercises and 25 independent reference figures. Document fixed-geometry cross-validation, completion-first PPCA, sample covariance normalization and model-specific diagnostics. Length gate and R validation remain pending.\n\n'+p.read_text())
for name in ['build_reference_figures.py','assemble_R03.py','inventory_R03.csv','reference_ledger_R03.csv','referencesR03.bib']:shutil.copy2(O/name,B/name)
# Include the independent numerical records alongside the new reference recipes.
for n in ['numeric_reference.csv','numeric_checks.json','figure_inventory.csv','masked_cv_G07.csv','randomized_loss_G12.csv']:shutil.copy2(F/n,B/n)
# Browsable five-document index.
links='\n'.join(f'<li><a href="{Path(c["file"]).stem}.html">{html.escape(c["title"])}</a> <small>({c["narrative_words"]:,} narrative words; R execution pending)</small></li>' for c in counts)
(O/'html/index.html').write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>pcaLab R03 reading editions</title><style>body{{font-family:system-ui;max-width:900px;margin:3rem auto;padding:1rem;line-height:1.6}}li{{margin:1.2rem 0}}small{{display:block;color:#52606d}}a{{color:#0072B2}}</style></head><body><h1>pcaLab R03</h1><p>Five specialized tutorials. Embedded SVG and MathML. R chunks have not been executed.</p><ol>{links}</ol></body></html>')
print('TOTAL',sum(c['narrative_words'] for c in counts),recipe_count)
