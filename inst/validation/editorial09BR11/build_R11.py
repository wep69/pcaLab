from pathlib import Path
import re,csv,json,hashlib,shutil,subprocess,html,concurrent.futures,xml.etree.ElementTree as ET,sys
from bs4 import BeautifulSoup
P=Path(sys.argv[1]).resolve(); O=Path(sys.argv[2]).resolve(); V=P/'vignettes'; D=P/'docs/articles'; B=P/'inst/validation/editorial09BR11'; B.mkdir(parents=True,exist_ok=True)
for d in ['html','md','Rmd','scripts','qa','references','data']:(O/d).mkdir(exist_ok=True)
files=sorted(V.glob('v[0-9][0-9]-*.Rmd')); assert len(files)==40
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
baseline={str(p.relative_to(P)):sha(p) for p in P.rglob('*') if p.is_file()}
def writecsv(path,rows,fields=None):
 rows=list(rows); fields=fields or list(rows[0]);
 with path.open('w',newline='',encoding='utf-8') as f:
  w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(rows)
def rd(p):return list(csv.DictReader(p.open(encoding='utf-8-sig')))
def split(s):
 m=re.match(r'^---\s*\n(.*?)\n---\s*\n',s,re.S); return (m[1],s[m.end():]) if m else ('',s)
def count(s):
 s=re.sub(r'^```[^\n]*\n.*?^```\s*$', '',s,flags=re.M|re.S);s=re.sub(r'\$\$.*?\$\$|\$[^\n$]*\$','',s,flags=re.S);s=re.sub(r'!\[[^\n]*\]\([^\n]*\)','',s);s='\n'.join(l for l in s.splitlines() if not l.startswith('|'));return len(re.findall(r"\b[\w]+(?:[-’'][\w]+)*\b",s))
blue={r['id']:r for r in rd(P/'inst/validation/editorial09BR01/vignette_blueprints.csv')}; ownership={r['function']:r for r in rd(P/'inst/validation/editorial09BR01/api_ownership.csv')}; manual={r['function']:r for r in rd(P/'inst/validation/examples09C/cobertura_exemplos_09C.csv')}
inv={}
for f in sorted((P/'inst/validation').glob('editorial09BR*/inventory*.csv')):
 for r in rd(f):
  i='v'+r['id'].lstrip('v').zfill(2); inv[i]=(r,f.relative_to(P).as_posix())
# Bibliography integration: preserve original records and choose first metadata by DOI, report all variants.
bibfiles=sorted(P.rglob('*.bib'),key=lambda f:(f!=P/'inst/references/REFERENCES.bib',str(f)))
entries=[]; aliases=[]; canonical={}; key_used={}; conflicts=[]
for f in bibfiles:
 rel=str(f.relative_to(P)); dst=O/'references/originals'/rel;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(f,dst)
 raw=f.read_text(); matches=list(re.finditer(r'(?m)^\s*@\w+\s*\{\s*([^,\n]+),',raw))
 for j,m in enumerate(matches):
  key=m[1].strip(); entry=raw[m.start():matches[j+1].start() if j+1<len(matches) else len(raw)].strip(); dm=re.search(r'(?i)\bdoi\s*=\s*[{"]([^}"]+)',entry); doi=dm[1].strip().lower().removeprefix('https://doi.org/') if dm else ''
  norm=re.sub(r'\s+',' ',entry).strip(); identity='doi:'+doi if doi else 'key:'+key.lower()
  if identity not in canonical:
   newkey=key
   if newkey in key_used and key_used[newkey]!=identity: newkey=key+'_R11_'+hashlib.sha256(identity.encode()).hexdigest()[:8]
   key_used[newkey]=identity;canonical[identity]=(newkey,entry.replace(m[1]+',',newkey+',',1),rel,norm)
  ck,ce,source,cn=canonical[identity]; variant=norm!=cn
  aliases.append(dict(source=rel,original_key=key,canonical_key=ck,doi=doi,metadata_variant=variant))
  if variant:conflicts.append(dict(identity=identity,canonical_key=ck,selected_source=source,variant_source=rel,variant_key=key,review='compare metadata in R12; originals retained'))
  entries.append(dict(source=rel,key=key,doi=doi))
(O/'references/REFERENCES_R11.bib').write_text('\n\n'.join(c[1] for c in canonical.values())+'\n')
writecsv(O/'references/bibliography_aliases.csv',aliases);writecsv(O/'references/metadata_variants.csv',conflicts, ['identity','canonical_key','selected_source','variant_source','variant_key','review'])
# Parsing verifies format, not correctness of metadata.
cp=subprocess.run(['pandoc','-f','biblatex','-t','csljson',str(O/'references/REFERENCES_R11.bib')],capture_output=True,text=True);(O/'qa/bibliography.log').write_text(cp.stderr)
assert cp.returncode==0,cp.stderr
csl=json.loads(cp.stdout);(O/'references/REFERENCES_R11.json').write_text(json.dumps(csl,indent=2,ensure_ascii=False))
# Gather inherited bibliographic verification ledgers, with original provenance retained.
for f in sorted((P/'inst/validation').glob('editorial09BR*/reference_ledger*.csv')):
 dst=O/'references/ledgers'/f.parent.name/f.name;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(f,dst)
# Dataset registry and dictionaries
for f in ['dataset_registry.csv','variable_dictionary.csv']:
 shutil.copy2(P/'inst/validation/editorial09BR01'/f,O/'data'/f)
shutil.copytree(P/'inst/validation/editorial09BR01/datasets',O/'data/datasets',dirs_exist_ok=True)
registry=rd(O/'data/dataset_registry.csv'); dataset_status=[]
for r in registry:
 p=O/'data/datasets'/r['file'];dataset_status.append(dict(dataset=r['dataset'],file=r['file'],exists=p.is_file(),hash_matches=p.is_file() and sha(p)==r['sha256']))
writecsv(O/'data/dataset_integrity.csv',dataset_status)
# Source and figures remain unchanged in package; generate reading editions.
chapters=[]; figure_rows=[]; chunks=[]; citation_rows=[]; exercises=[]; code_by={}; prose_by={}; md_by={}; headings_by={}; unresolved=[]
fig_re=re.compile(r'!\[([^\n]*?)\]\(([^\n)]+)\)')
block_re=re.compile(r'^```(\{r[^\n]*\}|r)\s*\n(.*?)^```[ \t]*$',re.M|re.S)
for src in files:
 i=src.name[:3]; raw=src.read_text(); hdr,body=split(raw); title=re.search(r'^title:\s*["\']?(.*?)["\']?\s*$',hdr,re.M)[1]; prose_by[i]=body; codes=list(block_re.finditer(body)); code_by[i]='\n'.join(m[2] for m in codes)
 script=['# pcaLab 0.8.0.9018 | '+i+' | '+title,'# Extracted in source order, NOT a validated run-all script.','# Review preceding prose, optional engines, setup and interactive calls before executing individual blocks.','# knitr setup chunks are retained as comments; all other code is verbatim.','']
 for j,m in enumerate(codes,1):
  label=m[1]; ln=raw[:len(raw)-len(body)+m.start()].count('\n')+1; interactive=bool(re.search(r'\b(?:pca_\w*app|shiny::runApp|rmarkdown::render|browseURL)\s*\(',m[2])); setup='knitr::opts_chunk$set' in m[2]; chunks.append(dict(chapter=i,block=j,source=src.name,line=ln,header=label,interactive_or_render=interactive,setup=setup,runtime='not_run'))
  script += [f'# ---- block {j}, source line {ln}, {label}'+(' [REVIEW INTERACTIVE/RENDER]' if interactive else '')+' ----', '\n'.join('# '+x for x in m[2].splitlines()) if setup else m[2].rstrip(),'']
 (O/'scripts'/f'{src.stem}.R').write_text('\n'.join(script))
 # figure link inventory and copy assets to both editable formats
 refs=fig_re.findall(body)
 for j,(alt,path) in enumerate(refs,1):
  p=V/path; assert p.is_file(),(i,path); assert p.suffix.lower()=='.svg'; ET.parse(p); figure_rows.append(dict(chapter=i,order=j,path=path,alt=alt,sha256=sha(p),family=Path(path).parent.name))
  for fmt in ['Rmd','md']:
   dst=O/fmt/path;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dst)
 shutil.copy2(src,O/'Rmd'/src.name)
 bib_match=re.search(r'^bibliography:\s*(\S+)',hdr,re.M);bib=bib_match[1] if bib_match else ''
 if bib:
  for fmt in ['Rmd','md']:shutil.copy2(V/bib,O/fmt/bib)
  keys=set(re.findall(r'(?m)^\s*@\w+\s*\{\s*([^,\n]+),',(V/bib).read_text()))
  clean=block_re.sub('',body)
  for key in sorted(set(re.findall(r'(?<![\w@])@([A-Za-z][A-Za-z0-9_:\-]+)',clean))):citation_rows.append(dict(chapter=i,kind='citation_key',value=key,bibliography=bib,matched=key in keys))
 for doi in sorted(set(re.findall(r'https?://doi\.org/(10\.\d{4,9}/[^\s<>\]]+)',body,re.I))):
  doi=doi.rstrip('.,;').lower()
  while doi.endswith(')') and doi.count(')')>doi.count('('):doi=doi[:-1]
  citation_rows.append(dict(chapter=i,kind='doi_link',value=doi,bibliography='consolidated',matched='doi:'+doi in canonical))
 # Exact extract of numbered exercises/solutions; main uses numbered lists.
 clean=block_re.sub('',body)
 if i=='v00':
  m=re.search(r'^## Practice problems\s*\n(.*?)^## Solutions and checks\s*\n(.*?)(?=^# )',clean,re.M|re.S); assert m
  qs=re.split(r'(?m)^\d+\.\s+',m[1])[1:]; ans=re.split(r'(?m)^\d+\.\s+',m[2])[1:];assert len(qs)==len(ans)==5
  for j,(q,a) in enumerate(zip(qs,ans),1):exercises.append(dict(chapter=i,number=j,question=q.strip(),solution=a.strip()))
 else:
  ex=list(re.finditer(r'^\*\*Exercise\s+(\d+)[^\n]*?\*\*\s*(.*?)\n\s*\*\*Solution[^\n]*?\*\*\s*(.*?)(?=^\*\*Exercise\s+\d+|^#{1,6}\s|\Z)',clean,re.M|re.S))
  for m in ex:exercises.append(dict(chapter=i,number=int(m[1]),question=m[2].strip(),solution=m[3].strip()))
  if len(ex)!=5:unresolved.append(dict(chapter=i,issue='exercise extraction',detail=f'{len(ex)} of 5 matched; consult original chapter'))
 pos=int(i[1:]); prev=files[pos-1].stem+'.html' if pos else ''; nxt=files[pos+1].stem+'.html' if pos<39 else ''
 prereq=blue[i]['prerequisites']; prereqids=['v'+x for x in re.findall(r'\b\d{2}\b',prereq) if int(x)<40 and int(x)!=pos]
 nav='[Collection index](index.html) · '+(' [Previous chapter]('+prev+') · ' if prev else '')+('[Next chapter]('+nxt+') · ' if nxt else '')+'[Integrated tutorial]('+files[0].stem+'.html)'
 prereq_links=' · '.join(f'[{x}]({files[int(x[1:])].stem}.html)' for x in prereqids)
 prefix=f'{nav}\n\n> **Integrated reading edition 0.8.0.9018 (R11).** Original chapter text, figures, and historical version statements are preserved. R code is displayed, not executed. Numerical evidence retains its original provenance. The current source package is a candidate, not a validated release.\n\n'+(f'**Prerequisites:** {prereq_links}\n\n' if prereq_links else '')
 md=re.sub(r'^```\{r[^\n]*\}','```r',body,flags=re.M); # original non-R fenced blocks preserved
 # bibliographies: use chapter original bib for citeproc to avoid silent metadata replacement
 front='---\ntitle: '+json.dumps(title,ensure_ascii=False)+'\n'+(f'bibliography: {bib}\nlink-citations: true\n' if bib else '')+'---\n\n'
 md=front+prefix+md.strip()+'\n\n'+nav+'\n';(O/'md'/f'{src.stem}.md').write_text(md);md_by[i]=O/'md'/f'{src.stem}.md'
 old, provenance=inv.get(i,({},'R02 report; integrator'))
 chapters.append(dict(id=i,file=src.name,title=title,source_sha256=sha(src),historical_editorial_words=old.get('narrative_words',12422 if i=='v00' else ''),historical_inventory=provenance,full_body_words_recount=count(body),figure_links=len(refs),R_blocks=len(codes),solved_numbered_exercises=sum(r['chapter']==i for r in exercises),prerequisites=';'.join(prereqids),bibliography=bib,execution='not_run'))
writecsv(O/'inventory_R11.csv',chapters);writecsv(O/'figure_inventory_R11.csv',figure_rows);writecsv(O/'scripts/chunk_inventory.csv',chunks);writecsv(O/'references/citation_inventory.csv',citation_rows);writecsv(O/'exercise_inventory.csv',exercises)
# Public API lexical coverage, not proof of executable examples.
exports=re.findall(r'^export\(([^)]+)\)',(P/'NAMESPACE').read_text(),re.M);s3=re.findall(r'^S3method\(', (P/'NAMESPACE').read_text(),re.M); assert len(exports)==117 and len(s3)==14
coverage=[]
for f in exports:
 pat=re.compile(r'(?<![\w.])'+re.escape(f)+r'\s*\('); primary=ownership.get(f,{}).get('primary_vignette',''); calls=[i for i in code_by if pat.search(code_by[i])]; mentions=[i for i in prose_by if re.search(r'(?<![\w.])'+re.escape(f)+r'(?![\w.])',prose_by[i])]; rdfile=manual.get(f,{}).get('manual',f+'.Rd')
 coverage.append(dict(function=f,primary_vignette=primary,code_call_chapters=';'.join(calls),lexical_call_count=sum(len(pat.findall(s)) for s in code_by.values()),mention_chapters=';'.join(mentions),manual=rdfile,manual_present=(P/'man'/rdfile).is_file(),examples_09C=manual.get(f,{}).get('after_calls',''),runtime='not_run'))
writecsv(O/'api_coverage_R11.csv',coverage)
# Separate exercise companion with links back to chapter context. Avoid losing source wording; numbered items are exact extracts.
exercise_md='# Solved exercises | pcaLab R11\n\nThis companion reproduces numbered exercises and solutions extracted from the original reading sources. Use linked chapters for case data and surrounding assumptions. Examples in R are not executed.\n'
for c in chapters:
 i=c['id']; exercise_md+=f'\n## {i}: {c["title"]}\n\n[Chapter context]({Path(c["file"]).stem}.html)\n'
 for e in [e for e in exercises if e['chapter']==i]:exercise_md+=f'\n### Exercise {e["number"]}\n\n{e["question"]}\n\n**Solution.** {e["solution"]}\n'
(O/'md/exercises.md').write_text(exercise_md)
# Main navigation pages: theme groups, API index, figure index. Self-contained figures in individual chapters.
sections=[('Foundations and methods',0,11),('Data and experimental designs',12,17),('Dimensionality and variable interpretation',18,22),('Bootstrap and uncertainty',23,26),('Clustering',27,31),('Scientific graphics and applications',32,39)]
index='# pcaLab | Integrated reading collection\n\nVersion 0.8.0.9018 · 40 chapters · English\n\nThis offline collection integrates the original Rmd sources. All R outputs and statistical engine validation remain pending unless independently identified in the text. Use the original sources for knitr builds.\n\n[API index](api.html) · [Solved exercises](exercises.html) · [Figure catalogue](figures.html) · [Independent 3D demonstration](frozen_scores_3d.html)\n'
for label,a,b in sections:
 index+='\n## '+label+'\n\n'
 for c in chapters[a:b+1]:index+=f'- [{c["id"]}: {c["title"]}]({Path(c["file"]).stem}.html)\n'
(O/'md/index.md').write_text(index)
api='# Public API index\n\n[Collection index](index.html)\n\nThe call inventory is a lexical search of source code fences, not runtime coverage. Primary chapter assignments are inherited from R01. Manual example counts are inherited from 09C.\n\n| Function | Primary chapter | Chapters containing calls | Manual |\n|---|---|---|---|\n'
for c in coverage:
 def links(ids):return ', '.join(f'[{i}]({files[int(i[1:])].stem}.html)' for i in ids.split(';') if re.fullmatch(r'v\d{2}',i)) or 'None detected'
 api+=f'| `{c["function"]}` | {links(c["primary_vignette"])} | {links(c["code_call_chapters"])} | `{c["manual"]}` |\n'
(O/'md/api.md').write_text(api)
figcat='# Figure catalogue\n\n[Collection index](index.html)\n\nAll figure references are listed in source order. Scientific illustrations preserve their original captions and evidence scope. Repeated use of a figure is intentional.\n'
for c in chapters:
 figcat+=f'\n## {c["id"]}: {c["title"]}\n\n[View chapter]({Path(c["file"]).stem}.html)\n\n'
 for r in [r for r in figure_rows if r['chapter']==c['id']]:figcat+=f'- `{r["path"]}`: {r["alt"]}\n'
(O/'md/figures.md').write_text(figcat)
# Render with pandoc. For citations, chapter-specific bibliography preserved. Logs available even on warnings.
style=O/'qa/style.css';style.write_text('body{max-width:960px;margin:2rem auto;padding:0 1.2rem;font:17px/1.65 system-ui,sans-serif;color:#182532}h1,h2,h3{line-height:1.25;color:#153c55}h1{font-size:2rem}h2{margin-top:2rem}a{color:#155d87}table{border-collapse:collapse;display:block;overflow-x:auto}td,th{padding:.45rem .6rem;border-bottom:1px solid #ddd}pre{overflow:auto;background:#f5f7f9;padding:1rem}img{max-width:100%;height:auto}blockquote{border-left:3px solid #738da1;padding-left:1rem;color:#425465}nav#TOC{background:#f5f7f9;padding:1rem}math{max-width:100%;overflow-x:auto} @media print{body{font-size:11pt}pre{white-space:pre-wrap}}')
render_jobs=[(md_by[c['id']],bool(c['bibliography'])) for c in chapters]+[(O/'md'/f'{x}.md',False) for x in ['index','api','figures','exercises']]
def render(job):
 md,cite=job;out=O/'html'/f'{md.stem}.html';cmd=['pandoc',str(md),'-o',str(out),'--from=markdown+tex_math_dollars+tex_math_single_backslash','--standalone','--embed-resources','--mathml','--toc','--toc-depth=3',f'--resource-path={O/"md"}',f'--css={style}','--metadata','lang=en']
 if cite:cmd+=['--citeproc']
 if not md.name.startswith('v'):cmd+=['--metadata', 'pagetitle='+{'index':'pcaLab integrated reading collection','api':'Public API index','figures':'Figure catalogue','exercises':'Solved exercises'}[md.stem]]
 cp=subprocess.run(cmd,capture_output=True,text=True,cwd=O/'md');(O/'qa'/f'{md.stem}.log').write_text(cp.stderr)
 if cp.returncode==0:
  ht=out.read_text();ht=re.sub(r'(<nav id="TOC"[^>]*>.*?</nav>)',r'<details style="margin:1rem 0;padding:.6rem;border:1px solid #cdd6dd;border-radius:5px"><summary style="cursor:pointer;font-weight:600">Table of contents</summary>\1</details>',ht,flags=re.S);out.write_text(ht)
 return dict(file=out.name,returncode=cp.returncode,warning_lines=len(cp.stderr.splitlines()),bytes=out.stat().st_size if out.exists() else 0)
with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool: results=list(pool.map(render,render_jobs))
writecsv(O/'qa/render_results.csv',results); assert all(r['returncode']==0 for r in results),[r for r in results if r['returncode']]
shutil.copy2(P/'inst/validation/editorial09BR10/interactive/frozen_scores_3d.html',O/'html/frozen_scores_3d.html')
# Check embedded resources, local cross-references and anchors. Preserve original unresolved links in sources and ledger.
parsed={p.name:BeautifulSoup(p.read_text(),'html.parser') for p in (O/'html').glob('*.html') if p.name!='frozen_scores_3d.html'}; ids={k:{a['id'] for a in s.find_all(id=True)} for k,s in parsed.items()}; html_checks=[]
for name,s in parsed.items():
 images=s.find_all('img'); badimages=[a.get('src','') for a in images if not a.get('src','').startswith('data:')]; broken=[]
 for a in s.find_all('a',href=True):
  h=a['href'];
  if re.match(r'^(?:https?:|mailto:|data:|javascript:)',h):continue
  from urllib.parse import unquote,urlsplit
  part=urlsplit(h); target=unquote(part.path) or name; frag=unquote(part.fragment)
  if not (O/'html'/target).is_file() or (frag and target in ids and frag not in ids[target]):broken.append(h)
 for h in sorted(set(broken)):unresolved.append(dict(chapter=name,issue='local HTML link',detail=h))
 html_checks.append(dict(file=name,embedded_images=len(images)-len(badimages),nonembedded_images=len(badimages),mathml=len(s.find_all('math')),broken_links=len(broken)))
writecsv(O/'qa/html_checks.csv',html_checks)
for r in citation_rows:
 if not r['matched']:unresolved.append(dict(chapter=r['chapter'],issue='citation not matched in source bibliography' if r['kind']=='citation_key' else 'DOI absent from consolidated bib',detail=r['value']))
writecsv(O/'qa/pending_R12.csv',unresolved,['chapter','issue','detail'])
# Version metadata only, and offline docs. Original sources and estimators remain unchanged.
d=P/'DESCRIPTION';d.write_text(d.read_text().replace('Version: 0.8.0.9017','Version: 0.8.0.9018'))
c=P/'R/compatibility.R';c.write_text(c.read_text().replace('function() "0.8.0.9017"','function() "0.8.0.9018"').replace('"0.8.0.9016", .pca_fit_version()','"0.8.0.9016", "0.8.0.9017", .pca_fit_version()'))
n=P/'NEWS.md';n.write_text('# pcaLab 0.8.0.9018 (09B-R11)\n\n* Integrate all 40 reading editions, API and figure catalogues, source-order R recipe extracts, solved exercises, bibliography and provenance inventories. Original Rmd and statistical estimators preserved. R runtime validation and full scientific review remain pending.\n\n'+n.read_text())
# Replace stale reading files but retain historical source elsewhere in original R10 tarball. Do not claim pkgdown rebuilt.
for f in (O/'html').glob('*.html'):shutil.copy2(f,D/f.name)
for f in (O/'md').glob('*.md'):shutil.copy2(f,D/f.name)
for f in (O/'md').glob('figures*'):
 if f.is_dir():shutil.copytree(f,D/f.name,dirs_exist_ok=True)
for f in (O/'md').glob('*.bib'):shutil.copy2(f,D/f.name)
# Publish index inventories and all integrated bibliography records as supplemental package validation files.
for f in ['inventory_R11.csv','figure_inventory_R11.csv','api_coverage_R11.csv','exercise_inventory.csv','build_R11.py']:shutil.copy2(O/f,B/f)
for d in ['references','scripts','qa']:shutil.copytree(O/d,B/d,dirs_exist_ok=True)
# Version-specific benchmark driver, preserve previous scripts.
old=P/'inst/validation/editorial09BR10/benchmark_09A_R10.R';new=B/'benchmark_09A_R11.R';new.write_text(old.read_text().replace('0.8.0.9017','0.8.0.9018'));shutil.copy2(new,O/'scripts'/new.name)
now={str(p.relative_to(P)):sha(p) for p in P.rglob('*') if p.is_file()}; changed=[k for k in baseline if now.get(k)!=baseline[k]]; removed=[k for k in baseline if k not in now];
assert not removed; assert all(k.startswith('docs/articles/') or k in ['DESCRIPTION','R/compatibility.R','NEWS.md'] for k in changed)
assert all(now[k]==baseline[k] for k in baseline if k.startswith(('vignettes/','tests/','man/')) or (k.startswith('R/') and k!='R/compatibility.R') or k=='NAMESPACE')
writecsv(O/'qa/changed_files.csv',[dict(path=k,old_sha256=baseline.get(k,''),new_sha256=now[k],status='modified' if k in baseline else 'added') for k in sorted(now) if baseline.get(k)!=now[k]])
summary=dict(version='0.8.0.9018',chapters=len(chapters),html_chapters=sum(r['file'].startswith('v') for r in results),html_pages=len(results)+1,figure_links=len(figure_rows),unique_figures=len({r['path'] for r in figure_rows}),R_blocks=len(chunks),exercise_pairs=len(exercises),exports=len(exports),S3=len(s3),exports_with_code_calls=sum(bool(r['code_call_chapters']) for r in coverage),exports_with_manual=sum(r['manual_present'] for r in coverage),bib_sources=len(bibfiles),bib_records=len(entries),canonical_bib_records=len(canonical),parsed_csl_records=len(csl),metadata_variants=len(conflicts),citation_records=len(citation_rows),unmatched_citations=sum(not r['matched'] for r in citation_rows),render_warning_pages=sum(r['warning_lines']>0 for r in results),broken_local_links=sum(r['broken_links'] for r in html_checks),nonembedded_images=sum(r['nonembedded_images'] for r in html_checks),dataset_hash_matches=sum(r['hash_matches'] for r in dataset_status),dataset_count=len(dataset_status),preserved_vignettes=40,modified_baseline_files=len(changed),removed_baseline_files=len(removed),R_runtime='not_run')
(O/'audit.json').write_text(json.dumps(summary,indent=2));shutil.copy2(O/'audit.json',B/'audit.json');shutil.copy2(O/'qa/changed_files.csv',B/'qa/changed_files.csv');print(json.dumps(summary,indent=2),flush=True)
