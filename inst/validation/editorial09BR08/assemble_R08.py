"""Assemble R08 from a fresh R07 extraction. Run build_reference.py first; no R execution."""
from pathlib import Path
import sys,re,csv,json,shutil,subprocess,hashlib,tarfile,html,xml.etree.ElementTree as ET
from bs4 import BeautifulSoup
P=Path(sys.argv[1]).resolve();O=Path(sys.argv[2]).resolve();BASE=Path(sys.argv[3]).resolve();V=P/'vignettes';B=P/'inst/validation/editorial09BR08';B.mkdir(parents=True,exist_ok=True)
for d in ['Rmd','md','html','scripts','qa','previous_sources']:(O/d).mkdir(exist_ok=True)
checks={};rows=[]
def check(k,v):
 checks[k]=bool(v)
 if not v:raise AssertionError(k)
def count(s):
 s=re.sub(r'```.*?```','',s,flags=re.S);s=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',s,flags=re.S);s=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',s);s='\n'.join(l for l in s.splitlines() if not l.startswith('|'));return len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",s))
figs=list(csv.DictReader((O/'figure_inventory.csv').open())); nums=list(csv.DictReader((O/'numeric_reference.csv').open()));shutil.copytree(O/'figuresR08',V/'figuresR08',dirs_exist_ok=True)
helper='''```{r r08-data-helpers, eval=FALSE}
read_r08 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets", paste0(id,".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Install the updated pcaLab source with registered datasets.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE, colClasses=c(observation_id="character"))
}
response_r08 <- function(d) {
  x <- as.matrix(d[,grep("^V[0-9]+$",names(d)),drop=FALSE])
  rownames(x) <- d$observation_id
  x
}
```'''
mapfig={27:[[1,3,5],[2],[4]],28:[[1,2],[3,4],[5]],29:[[1],[2,3,5],[4]],30:[[1,2],[3],[4,5]],31:[[1,2],[3,4],[5]]}
mapdata={27:['G09','G10','G02'],28:['G09','G10','G12'],29:['G09','G11','G10'],30:['G09','G10','G11'],31:['G09','G02','G10']}
cols={27:['method','n','silhouette','cophenetic','wss','ch','ari_truth'],28:['method','k','grouped','coverage','silhouette','wss','ari_truth','median_distance'],29:['method','hard_k','normalized_entropy','mean_ambiguity','pc','mpc','bic_max','xie_beni','objective'],30:['method','k','coverage','silhouette','ch','dunn','ari_truth'],31:['method','attempts','failed','conflicts','pair_support_min','fraction_pairs_supported','mean_ari','mean_jaccard','mean_coverage']}
ref={
 'Ward1963':('Ward, J. H. (1963). Hierarchical grouping to optimize an objective function. *Journal of the American Statistical Association*, 58, 236–244.','10.1080/01621459.1963.10500845','Ward, J. H.','Hierarchical grouping to optimize an objective function','Journal of the American Statistical Association',1963),
 'MurtaghLegendre2014':('Murtagh, F., & Legendre, P. (2014). Ward’s hierarchical agglomerative clustering method: which algorithms implement Ward’s criterion? *Journal of Classification*, 31, 274–295.','10.1007/s00357-014-9161-z','Murtagh, F. and Legendre, P.','Ward’s hierarchical agglomerative clustering method: which algorithms implement Ward’s criterion?','Journal of Classification',2014),
 'Campello2013':('Campello, R. J. G. B., Moulavi, D., & Sander, J. (2013). Density-based clustering based on hierarchical density estimates. *Advances in Knowledge Discovery and Data Mining*, 160–172.','10.1007/978-3-642-37456-2_14','Campello, R. J. G. B. and Moulavi, D. and Sander, J.','Density-based clustering based on hierarchical density estimates','Advances in Knowledge Discovery and Data Mining',2013),
 'Bezdek1984':('Bezdek, J. C., Ehrlich, R., & Full, W. (1984). FCM: The fuzzy c-means clustering algorithm. *Computers & Geosciences*, 10, 191–203.','10.1016/0098-3004(84)90020-7','Bezdek, J. C. and Ehrlich, R. and Full, W.','FCM: The fuzzy c-means clustering algorithm','Computers & Geosciences',1984),
 'Scrucca2016':('Scrucca, L., Fop, M., Murphy, T. B., & Raftery, A. E. (2016). mclust 5: clustering, classification and density estimation using Gaussian finite mixture models. *The R Journal*, 8, 289–317.','10.32614/RJ-2016-021','Scrucca, L. and Fop, M. and Murphy, T. B. and Raftery, A. E.','mclust 5: clustering, classification and density estimation using Gaussian finite mixture models','The R Journal',2016),
 'Tibshirani2001':('Tibshirani, R., Walther, G., & Hastie, T. (2001). Estimating the number of clusters in a data set via the gap statistic. *Journal of the Royal Statistical Society: Series B*, 63, 411–423.','10.1111/1467-9868.00293','Tibshirani, R. and Walther, G. and Hastie, T.','Estimating the number of clusters in a data set via the gap statistic','Journal of the Royal Statistical Society: Series B',2001),
 'Meila2007':('Meilă, M. (2007). Comparing clusterings: an information based distance. *Journal of Multivariate Analysis*, 98, 873–895.','10.1016/j.jmva.2006.11.013','Meilă, M.','Comparing clusterings: an information based distance','Journal of Multivariate Analysis',2007),
 'Rousseeuw1987':('Rousseeuw, P. J. (1987). Silhouettes: a graphical aid to the interpretation and validation of cluster analysis. *Journal of Computational and Applied Mathematics*, 20, 53–65.','10.1016/0377-0427(87)90125-7','Rousseeuw, P. J.','Silhouettes: a graphical aid to the interpretation and validation of cluster analysis','Journal of Computational and Applied Mathematics',1987),
 'HubertArabie1985':('Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of Classification*, 2, 193–218.','10.1007/BF01908075','Hubert, L. and Arabie, P.','Comparing partitions','Journal of Classification',1985),
 'Hennig2007':('Hennig, C. (2007). Cluster-wise assessment of cluster stability. *Computational Statistics & Data Analysis*, 52, 258–271.','10.1016/j.csda.2006.11.025','Hennig, C.','Cluster-wise assessment of cluster stability','Computational Statistics & Data Analysis',2007),
 'Ester1996':('Ester, M., Kriegel, H.-P., Sander, J., & Xu, X. (1996). A density-based algorithm for discovering clusters in large spatial databases with noise. *KDD-96*, 226–231.','','Ester, M. and Kriegel, H.-P. and Sander, J. and Xu, X.','A density-based algorithm for discovering clusters in large spatial databases with noise','KDD-96',1996)}
refmap={27:['Ward1963','MurtaghLegendre2014','Rousseeuw1987'],28:['Ester1996','Campello2013','Rousseeuw1987'],29:['Bezdek1984','Scrucca2016'],30:['Rousseeuw1987','HubertArabie1985','Tibshirani2001','Meila2007'],31:['Hennig2007','HubertArabie1985','Meila2007']}
# Keep bibliographic attribution adjacent to the worked sections.
methodnotes={27:'Methodological reading: Ward (1963), Murtagh and Legendre (2014) and Rousseeuw (1987).',28:'Methodological reading: Ester et al. (1996), Campello et al. (2013) and Rousseeuw (1987).',29:'Methodological reading: Bezdek et al. (1984) and Scrucca et al. (2016).',30:'Methodological reading: Rousseeuw (1987), Hubert and Arabie (1985), Tibshirani et al. (2001) and Meilă (2007).',31:'Methodological reading: Hennig (2007), Hubert and Arabie (1985) and Meilă (2007).'}
for i in range(27,32):
 id=str(i);src=next(V.glob(f'v{id}-*.Rmd'));old=src.read_text();shutil.copy2(src,O/'previous_sources'/src.name);previous_words=count(old[old.index('## Scientific question'):old.rindex('## References')])
 add=(O/'chapters'/f'{id}.md').read_text().strip()
 for j,target in reversed(list(enumerate(['## Case B.','## Case C.','## Solved exercises']))):
  block=[]; subset=[r for r in nums if r['chapter']==id and r['case']==mapdata[i][j]]; fields=[c for c in cols[i] if any(r[c] for r in subset)]
  def fmt(x):
   if not x:return 'NA'
   try:return f'{float(x):.4g}'
   except ValueError:return x.replace('|','/')
  block+=['### Independent numerical reference', '', '| '+' | '.join(fields)+' |','| '+' | '.join(['---']*len(fields))+' |']
  block+=['| '+' | '.join(fmt(r[c]) for c in fields)+' |' for r in subset];block+=['','NA denotes an unavailable or undefined measure; it is not zero. Values are rounded for display; the accompanying CSV preserves numerical precision.','']
  for k in mapfig[i][j]:
   f=next(r for r in figs if r['chapter']==id and r['number']==str(k));block.extend([f'![Figure R08-{i}.{k}. {f["title"]}.](figuresR08/{f["file"]})','',f'*Figure R08-{i}.{k}. {f["description"]} Independent Python reference on synthetic teaching data.*',''])
  pos=add.index(target);add=add[:pos]+'\n'.join(block)+'\n'+add[pos:]
 split=old.rindex('## Reading path');new=old[:split].rstrip()+'\n\n# Expanded scientific tutorial (R08)\n\n> **Reproducibility.** The new numerical illustrations are independent Python references from synthetic teaching data, not executed pcaLab results. Run R recipes locally.\n\n'+methodnotes[i]+'\n\n'+helper+'\n\n'+add+'\n\n'+old[split:]
 new=new.replace('instructional source for pcaLab 0.8.0.9004','instructional source for pcaLab 0.8.0.9015')+'\n'+'\n\n'.join(ref[k][0]+(f' [DOI](https://doi.org/{ref[k][1]}).' if ref[k][1] else '') for k in refmap[i])+'\n'
 words=count(new[new.index('## Scientific question'):new.rindex('## References')]);check(id+' length gate',6211<=words<=7453)
 check(id+' three cases',len(re.findall(r'^## Case [ABC]\.',add,re.M))==3);check(id+' five exercises',len(re.findall(r'\*\*Exercise \d+\.',add))==5);check(id+' five solutions',len(re.findall(r'\*\*Solution\.\*\*',add))==5)
 oc=re.findall(r'^```\{r([^\n]*)\}\n(.*?)^```\s*$',old,re.M|re.S);nc=re.findall(r'^```\{r([^\n]*)\}\n(.*?)^```\s*$',new,re.M|re.S)
 check(id+' inherited code preserved',nc[:len(oc)]==oc);labels=[a.strip().split(',')[0] for a,b in nc if a.strip() and not a.lstrip().startswith(',') and a.strip()!='eval=FALSE'];check(id+' unique chunk names',len(labels)==len(set(labels)));check(id+' new chunks not evaluated',all('eval=FALSE' in a for a,b in nc[len(oc):]))
 links=re.findall(r'!\[[^\n]*\]\(([^\n)]+)\)',new);check(id+' original infographic',f'figures09D/pcaLab_{id}.svg' in links);check(id+' five new SVG',sum(f.startswith('figuresR08/') for f in links)==5);check(id+' all figure paths',all((V/f).is_file() for f in links));check(id+' valid SVG XML',all(ET.parse(V/f).getroot().tag.endswith('svg') for f in links if f.endswith('.svg')))
 src.write_text(new);(O/'Rmd'/src.name).write_text(new);md=re.sub(r'^```\{r[^\n]*\}','```r',new,flags=re.M);(O/'md'/(src.stem+'.md')).write_text(md)
 for f in links:
  for d in ['Rmd','md']:
   dst=O/d/f;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(V/f,dst)
 script=O/'scripts'/f'v{id}-R08.R';script.write_text('# New R08 recipes only. Install pcaLab 0.8.0.9015 before running.\nlibrary(pcaLab)\n\n'+'\n\n'.join('# '+a.strip()+'\n'+b.rstrip() for a,b in nc[len(oc):])+'\n');shutil.copy2(script,B/script.name)
 output=O/'html'/(src.stem+'.html');title=re.search(r'^title: "(.*)"',new,re.M)[1]
 cp=subprocess.run(['pandoc',str(O/'md'/(src.stem+'.md')),'-o',str(output),'--from=markdown+tex_math_dollars+tex_math_single_backslash','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3',f'--resource-path={V}','--metadata=lang:en','--metadata=pagetitle:'+title],cwd=V,capture_output=True,text=True)
 (O/'qa'/f'{id}-pandoc.log').write_text(cp.stderr);check(id+' pandoc conversion',cp.returncode==0 and not cp.stderr.strip())
 soup=BeautifulSoup(output.read_text(),'html.parser');check(id+' embedded figures',len(soup.find_all('img'))+len(soup.find_all('svg'))>=len(links) and all(im.get('src','').startswith('data:') for im in soup.find_all('img')));ids={n['id'] for n in soup.select('[id]')};targets={n['href'][1:] for n in soup.select('a[href^="#"]') if n['href']!='#'};check(id+' internal navigation',targets<=ids);check(id+' MathML',len(soup.find_all('math'))>0);check(id+' retained bibliography',old[old.rindex('## References'):].strip() in new)
 rows.append(dict(id=id,file=src.name,title=title,baseline_R07_words=previous_words,narrative_words=words,added_words=words-previous_words,ratio_to_main=round(words/12422,6),word_gate='PASS',new_figures=5,new_cases=3,new_exercises=5,new_R_blocks=len(nc)-len(oc)-1,mathml=len(soup.find_all('math')),html_bytes=output.stat().st_size));print(id,words,flush=True)
with (O/'inventory_R08.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
links='\n'.join(f'<li><a href="{Path(r["file"]).stem}.html">{html.escape(r["title"])}</a><br><small>{r["narrative_words"]:,} narrative words; R execution pending</small></li>' for r in rows)
(O/'html/index.html').write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>pcaLab R08</title><style>body{{font:17px system-ui;max-width:900px;margin:3rem auto;padding:1rem;line-height:1.6}}li{{margin:1rem 0}}a{{color:#0072B2}}</style></head><body><h1>pcaLab R08: clustering, validation and stability</h1><p>Expanded tutorials 27–31. Embedded SVG and MathML; R chunks have not been executed.</p><ol>{links}</ol></body></html>')
d=P/'DESCRIPTION';d.write_text(d.read_text().replace('Version: 0.8.0.9014','Version: 0.8.0.9015'))
c=P/'R/compatibility.R';c.write_text(c.read_text().replace('function() "0.8.0.9014"','function() "0.8.0.9015"').replace('"0.8.0.9013", .pca_fit_version()','"0.8.0.9013", "0.8.0.9014", .pca_fit_version()'))
n=P/'NEWS.md';n.write_text('# pcaLab 0.8.0.9015 (09B-R08)\n\n* Expand tutorials 27–31 with clustering geometry, partitioning and density, probabilistic and fuzzy assignment, candidate validation and design-aware consensus. Add 25 independent SVG references, 15 cases and 25 solved exercises. Preserve estimators; R validation remains pending.\n\n'+n.read_text())
basebib=(P/'inst/validation/editorial09BR01/REFERENCES_R01.bib').read_text();entries=[]
for key in ['JolliffeCadima2016','HubertArabie1985','Rousseeuw1987','Hennig2007','Ester1996']:
 m=re.search(r'@\w+\{'+key+r',.*?(?=\n\s*@\w+\{|\Z)',basebib,re.S);check('bib key '+key,m is not None);entries.append(m.group().strip())
for key in ref:
 if key in ['HubertArabie1985','Rousseeuw1987','Hennig2007','Ester1996']:continue
 _,doi,author,title,journal,year=ref[key];typ='inproceedings' if key=='Campello2013' else 'article';field='booktitle' if typ=='inproceedings' else 'journal';entries.append(f'@{typ}{{{key},\n author={{{author}}}, title={{{title}}}, {field}={{{journal}}}, year={{{year}}}, doi={{{doi}}}\n}}')
(O/'referencesR08.bib').write_text('\n\n'.join(entries)+'\n')
with (O/'reference_ledger_R08.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['key','doi','chapters','verification_scope']);w.writerow(['JolliffeCadima2016','10.1098/rsta.2015.0202','27–31','Inherited R01 bibliography']);w.writerows([[k,v[1],';'.join(str(i) for i in refmap if k in refmap[i]),'Inherited R01 bibliography' if k in ['HubertArabie1985','Rousseeuw1987','Hennig2007','Ester1996'] else 'Bibliographic metadata checked; not a full-text review'] for k,v in ref.items()])
with tarfile.open(BASE,'r:gz') as t:base={m.name.removeprefix('pcaLab/'):hashlib.sha256(t.extractfile(m).read()).hexdigest() for m in t.getmembers() if m.isfile()}
now={f.relative_to(P).as_posix():hashlib.sha256(f.read_bytes()).hexdigest() for f in P.rglob('*') if f.is_file()};allowed={'DESCRIPTION','NEWS.md','R/compatibility.R'}|{'vignettes/'+r['file'] for r in rows}
changed={k for k in base if now.get(k)!=base[k]};check('only intended baseline files changed',changed==allowed);check('no source deletion',set(base)<=set(now));check('NAMESPACE preserved',base['NAMESPACE']==now['NAMESPACE']);check('117 exports',len(re.findall(r'^export\(', (P/'NAMESPACE').read_text(),re.M))==117);check('14 S3 methods',len(re.findall(r'^S3method\(', (P/'NAMESPACE').read_text(),re.M))==14);check('40 vignettes',len(list(V.glob('v[0-9][0-9]-*.Rmd')))==40);check('35 other vignettes unchanged',all(base[k]==now[k] for k in base if re.match(r'vignettes/v\d\d-.*\.Rmd$',k) and k not in allowed));check('40 infographic files unchanged',len([k for k in base if re.match(r'vignettes/figures09D/pcaLab_\d\d\.svg$',k) and now[k]==base[k]])==40);check('man and tests unchanged',all(now[k]==base[k] for k in base if k.startswith(('man/','tests/'))));check('estimators unchanged',all(now[k]==base[k] for k in base if k.startswith('R/') and k!='R/compatibility.R'));check('R07 fit version retained in compatibility','"0.8.0.9014", .pca_fit_version()' in c.read_text());check('all five length gates',all(6211<=r['narrative_words']<=7453 for r in rows));check('25 figures',len(figs)==25);check('83 numeric records',len(nums)==83)
with (O/'alteracoes_R08.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['file','sha256_R07','sha256_R08']);w.writerows([[k,base[k],now[k]] for k in sorted(changed)])
(O/'audit.json').write_text(json.dumps({'phase':'09B-R08','version':'0.8.0.9015','baseline_sha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'structural':checks,'independent_numeric':json.loads((O/'numeric_checks.json').read_text()),'R_executed':False},indent=2))
print('structural',len(checks),'numeric',len(json.loads((O/'numeric_checks.json').read_text())),'words',sum(r['narrative_words'] for r in rows),flush=True)
