from pathlib import Path
from bs4 import BeautifulSoup
from collections import Counter
from urllib.parse import urlsplit,unquote
import re,yaml,html,shutil,csv,json,hashlib,sys,os
P=Path(sys.argv[1]).resolve(); D=P/'docs'; O=Path(sys.argv[2]).resolve(); O.mkdir(parents=True,exist_ok=True)
V='0.8.0.9024'; E=html.escape
ns=(P/'NAMESPACE').read_text(); exports=re.findall(r'^export\(([^)]+)\)',ns,re.M); methods=['.'.join(x) for x in re.findall(r'^S3method\(([^,]+),([^)]+)\)',ns,re.M)]
assert len(exports)==117 and len(methods)==14
conf=yaml.safe_load((P/'_pkgdown.yml').read_text())
# Explicit families, no selector expansion or missing functions.
groups={
'Package overview':['pcaLab-package'],
'Core PCA and data contracts':['pca_fit','pca_preprocess','pca_reconstruct','pca_data','pca_validate_data','pca_object_audit','pca_upgrade_fit','pca_doctor','pca_capabilities','pca_simulate','pca_example_agronomy'],
'Experimental designs and supplementary profiles':['pca_design','pca_validate_design','pca_design_audit','pca_attach_design','pca_experiment','pca_experiment_scores','pca_aggregate','pca_adjusted_means','pca_project_replicates','pca_project_centroids','pca_compare_levels','pca_supplementary','pca_group'],
'Structured and incremental PCA':['pca_asca','pca_asca_scores','pca_within_between','pca_multiblock','pca_incremental_init','pca_incremental_update','pca_incremental_finalize'],
'Dimensionality, diagnostics and inference':['pca_ncomp','pca_parallel','pca_cv','pca_broken_stick','pca_test','pca_associate','pca_diagnose','pca_compare'],
'Variable metrics and Ovalles-Collins':['pca_variable_metrics','pca_ovalles_collins','pca_oc_sensitivity','pca_variable_rank','pca_variable_redundancy','pca_variable_consensus'],
'Bootstrap, alignment and stability':['pca_boot','pca_boot_plan','pca_boot_control','pca_boot_sample','pca_boot_design','pca_align_draw','pca_boot_align','pca_boot_variable_metrics','pca_boot_oc','pca_stability'],
'Clustering and consensus':['pca_cluster','pca_cluster_hierarchical','pca_cluster_partition','pca_cluster_density','pca_cluster_probabilistic','pca_cluster_fuzzy','pca_cluster_validate','pca_cluster_grid','pca_cluster_evaluate','pca_cluster_compare','pca_cluster_stability','pca_boot_cluster','pca_cluster_consensus','pca_cluster_boundary','pca_cluster_labels','pca_cluster_report'],
'Scientific graphics and interactive geometry':['pca_plot','pca_theme_publication','pca_plot_style','pca_plot_palette','pca_style_plot','pca_experiment_plot_data','pca_plot_experiment','pca_plot_experiment_compare','pca_cluster_plot_data','pca_plot_cluster','pca_plot_cluster_compare','pca_variable_plot_data','pca_plot_variable','pca_plot_variable_compare','pca_oc_plot_data','pca_plot_oc','pca_plot_oc_compare','pca_3d_data','pca_plot_3d','pca_plot_3d_static','pca_tour','pca_tour_compare'],
'Export and reproducible reporting':['pca_export_plot','pca_export_figure','pca_export_batch','pca_graphic_audit','pca_table','pca_export_table','pca_report','pca_report_data','pca_report_render'],
'Explorer and teaching':[x for x in exports if x.startswith(('pca_teach','pca_explorer'))]}
flat=[x for xs in groups.values() for x in xs]; assert Counter(flat)==Counter(exports+['pcaLab-package']), (set(exports)-set(flat),set(flat)-set(exports))
vg=sorted((P/'vignettes').glob('v[0-9][0-9]-*.Rmd')); assert len(vg)==40
stems=[x.stem for x in vg]; article_groups={'Start here':stems[:1],'Foundations and methods':stems[1:12],'Data and experimental designs':stems[12:18],'Dimensionality and variable interpretation':stems[18:23],'Bootstrap and uncertainty':stems[23:27],'Clustering':stems[27:32],'Scientific graphics and applications':stems[32:]}
conf['reference']=[{'title':k,'contents':v} for k,v in groups.items()]; conf['articles']=[{'title':k,'contents':v} for k,v in article_groups.items()]; conf['template']={'bootstrap':5,'light-switch':True,'bslib':{'primary':'#17685D'}}
conf['navbar']={'structure':{'left':['intro','reference','articles','resources','news'],'right':['search','github','lightswitch']},'components':{'intro':{'text':'Start here','href':'articles/'+stems[0]+'.html'},'resources':{'text':'Resources','menu':[{'text':'Documentation library','href':'resources/index.html'},{'text':'Reference manual','href':'manual/pcaLab_reference_manual.html'},{'text':'Contrasting examples','href':'manual/pcaLab_contrasting_examples.html'},{'text':'Cheatsheets','href':'cheatsheets/index.html'},{'text':'Scientific atlas','href':'atlas/index.html'},{'text':'Reading edition and exercises','href':'reading/index.html'}]},'github':{'icon':'fab fa-github','href':'https://github.com/wep69/pcaLab','aria-label':'Source repository'}}}
(P/'_pkgdown.yml').write_text(yaml.safe_dump(conf,sort_keys=False,allow_unicode=True,width=100))
# Repair five undocumented registered methods without changing executable code.
cl=P/'R/clustering.R'; source=cl.read_text(); oldsource=source
for f in ['pca_cluster','pca_cluster_evaluate','pca_cluster_compare','pca_cluster_stability','pca_cluster_report']:
    method='print.'+f; rd=P/'man'/f'{f}.Rd'; t=rd.read_text(); assert '\\alias{'+method+'}' not in t
    t=t.replace('\\alias{'+f+'}','\\alias{'+f+'}\n\\alias{'+method+'}',1)
    # Find the balanced usage block, then append S3 usage.
    i=t.index('\\usage{')+len('\\usage{'); j=i; depth=1
    while depth:
        if t[j]=='{': depth+=1
        elif t[j]=='}': depth-=1
        j+=1
    t=t[:j-1]+ '\n\\method{print}{'+f+'}(x, ...)\n'+t[j-1:]
    # Existing x is a fitting input; clarify its role in print. Existing ... may be absent for some topics.
    t=t.replace('\\item{x}{','\\item{x}{For the print method, an object returned by \\code{'+f+'()}. For the fitting function: ',1)
    if '\\item{...}{' not in t:
        t=t.replace('\\arguments{','\\arguments{\n\\item{...}{Additional arguments to the print method.}\n',1)
    rd.write_text(t)
    target="#' @export\n"+method+' <- function'; assert target in source
    source=source.replace(target,"#' @rdname "+f+"\n#' @export\n"+method+' <- function',1)
    # Add corresponding roxygen x/ellipsis clarification to documented main function.
    # Existing blocks can include multiple @param x declarations; edit nearest block only.
    pos=source.index('\n'+f+' <- function'); start=source.rfind('\n\n',0,pos)+2; block=source[start:pos]
    if "#' @param x " in block: block=block.replace("#' @param x ","#' @param x For the print method, an object returned by `"+f+"()`. For the fitting function: ",1)
    if "#' @param ..." not in block: block+="\n#' @param ... Additional arguments to the print method."
    source=source[:start]+block+source[pos:]
cl.write_text(source)
# preserve original code exactly apart from roxygen.
strip=lambda s:'\n'.join(x for x in s.splitlines() if not x.lstrip().startswith("#'"))
assert strip(oldsource)==strip(source)
# resolve aliases across all current Rd.
aliases={}; titles={}
for p in sorted((P/'man').glob('*.Rd')):
    t=p.read_text(); names=re.findall(r'\\alias\{([^{}]+)\}',t); title=re.search(r'\\title\{([^{}]+)\}',t); titles[p.stem]=title.group(1) if title else p.stem
    for name in names:
        assert name not in aliases,(name,p); aliases[name]=p.stem
assert all(x in aliases for x in exports+methods)
# Version and build exclusions. Site belongs to source snapshot and separate archive, not installed package.
for f in ['DESCRIPTION']:
    p=P/f; p.write_text(re.sub(r'(?m)^Version: .+$','Version: '+V,p.read_text()))
p=P/'NEWS.md'; p.write_text(f'# pcaLab {V} (09E.5)\n\n* Reorganize pkgdown configuration, document five registered clustering print methods, and supply an offline documentation portal with all 117 reference topics, 40 reading editions and companion resources. Native pkgdown generation and R execution remain pending.\n\n'+p.read_text())
p=P/'.Rbuildignore'; t=p.read_text(); p.write_text(t.rstrip()+'\n^docs$\n^pkgdown$\n')
p=P/'README.md'; t=p.read_text().replace('path/to/pcaLab_0.1.0','path/to/pcaLab'); t=t.replace('## Installation from a local source directory', '## Documentation library\n\nThe [documentation library](https://wep69.github.io/pcaLab/resources/index.html) is the intended public-site route after a verified deployment. For this source snapshot, open `docs/index.html` locally. The offline reading editions use frozen reference figures and unevaluated R recipes; native pkgdown rendering and R validation are separate steps.\n\n## Installation from a local source directory',1); p.write_text(t)
# Native theme customization (no extra JS dependencies).
(P/'pkgdown').mkdir(exist_ok=True); (P/'pkgdown/extra.css').write_text('/* pcaLab documentation accessibility: retain Bootstrap defaults. */\npre { overflow-x: auto; }\n:focus-visible { outline: 3px solid currentColor; outline-offset: 3px; }\n')
# Offline portal built from the audited E2 manual and R11/R12 reading editions, not native pkgdown.
manual=BeautifulSoup((D/'manual/pcaLab_reference_manual.html').read_text(),'html.parser'); sections={s['id']:s for s in manual.select('section.topic[id]')}; assert set(exports).issubset(sections)
css='''*{box-sizing:border-box}body{margin:0;font:16px/1.6 system-ui,-apple-system,Segoe UI,sans-serif;color:#26394a;background:#f7f9fc}header{background:#12354a;color:white}nav{max-width:1120px;margin:auto;padding:15px 24px;display:flex;gap:18px;align-items:center;flex-wrap:wrap}nav a{color:white;text-decoration:none}nav a:hover{text-decoration:underline}nav .brand{font-size:21px;font-weight:750;margin-right:15px}main{max-width:1120px;margin:24px auto 45px;padding:26px 34px;background:white;border:1px solid #e1e8ee;border-radius:12px}h1,h2,h3{line-height:1.22;color:#12354a}h1{font-size:2.2rem;margin:0 0 12px}h2{font-size:1.45rem;margin-top:1.7em}h3{font-size:1.06rem}a{color:#0a6277;text-underline-offset:3px}a:focus-visible,input:focus-visible{outline:3px solid #17685d;outline-offset:3px}.note{border-left:4px solid #967331;padding:12px 16px;background:#fff9eb;color:#493b23}.eyebrow,.small,footer{font-size:.88rem;color:#4f6572}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(235px,1fr));gap:14px}.tile{border:1px solid #d8e2e6;border-radius:8px;padding:18px;background:#f9fbfc}.tile h2,.tile h3{margin:0 0 8px}.metric{font-size:1.8rem;font-weight:700;color:#17685d}input{width:100%;padding:10px 12px;border:1px solid #80949f;border-radius:6px;font:inherit}table{border-collapse:collapse;width:100%;margin:12px 0}th,td{text-align:left;vertical-align:top;border-bottom:1px solid #dce5eb;padding:9px}th{background:#f0f5f7}code,pre{font-family:Consolas,monospace;font-size:.94em}pre{background:#f3f6f8;border:1px solid #d8e2e6;padding:14px;border-radius:6px;overflow-x:auto;white-space:pre-wrap;overflow-wrap:anywhere}.toplink{float:right}footer{max-width:1120px;margin:0 auto 32px;padding:0 24px}li{margin:4px 0}.hidden,[hidden]{display:none!important}@media(max-width:640px){main{margin:0;padding:20px;border:0;border-radius:0}nav{gap:10px;font-size:.9rem}h1{font-size:1.7rem}}'''
(D/'assets').mkdir(exist_ok=True); (D/'assets/site.css').write_text(css)
navs=[('Home','index.html'),('Reference','reference/index.html'),('Tutorials','articles/index.html'),('Resources','resources/index.html'),('News','news/index.html')]
status='Offline documentation preview. Source snapshot '+V+'. R examples and native pkgdown rendering have not been executed in this environment.'
def page(title,body,path,search=False):
    path.parent.mkdir(parents=True,exist_ok=True); rel='../'*len(path.relative_to(D).parts[:-1]); nav=''.join(f'<a href="{rel}{u}">{E(n)}</a>' for n,u in navs)
    js='''<script>const s=document.getElementById('query');const r=[...document.querySelectorAll('[data-search]')];function filter(){let q=s.value.toLowerCase().trim();r.forEach(x=>x.hidden=!x.dataset.search.toLowerCase().includes(q));document.getElementById('matches').textContent=r.filter(x=>!x.hidden).length+' matches';}s.addEventListener('input',filter);filter();</script>''' if search else ''
    path.write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{E(title)} | pcaLab</title><link rel="stylesheet" href="{rel}assets/site.css"></head><body><header><nav aria-label="Main navigation"><a class="brand" href="{rel}index.html">pcaLab</a>{nav}</nav></header><main id="top"><p class="eyebrow">DOCUMENTATION / {V}</p><h1>{E(title)}</h1>{body}</main><footer>{E(status)}</footer>{js}</body></html>')
# Copy public evidence with data and generator dependencies, adjust atlas links to remain within site.
# The E4 archive contains the exact evidence tree, not just script references.
e4=Path(sys.argv[3]).resolve() if len(sys.argv)>3 else Path('/mnt/data/e4_delivery'); evidence=e4/'evidence'; assert evidence.is_dir(); shutil.copytree(evidence,D/'evidence',dirs_exist_ok=True)
# Include complete Rmd scripts/figures from the E4 archive; links that are outside evidence are copied from package.
for f in [D/'atlas/index.html']:
    s=BeautifulSoup(f.read_text(),'html.parser')
    for a in s.find_all('a',href=True):
        h=a['href']; u=urlsplit(h)
        if h.startswith('../../'):
            q=(f.parent/unquote(u.path)).resolve(); assert q.is_file(),h
            relative=q.relative_to(P); dest=D/'evidence'/relative; dest.parent.mkdir(parents=True,exist_ok=True)
            if not dest.exists(): shutil.copy2(q,dest)
            a['href']='../evidence/'+relative.as_posix()+('#'+u.fragment if u.fragment else '')
    f.write_text(str(s))
# Remove obsolete native indexes/metadata, but retain historical source Markdown and actual resources.
for n in ['pkgdown.yml','sitemap.xml','search.json','llms.txt']:
    p=D/n
    if p.exists():p.unlink()
# Replace old native reference pages and alias redirects with static pages (117 topics + package overview).
for p in (D/'reference').glob('*.html'):p.unlink()
for name in exports:
    sec=BeautifulSoup(str(sections[name]),'html.parser').find('section'); sec['class']=['topic']; top=sec.select_one('.toplink');
    if top: top.decompose()
    for x in sec.select('h2')[:1]: x.decompose()
    eyebrow=sec.select_one('.eyebrow');
    if eyebrow: eyebrow.decompose()
    match=re.search(r'Primary vignette: (v\d\d-[\w-]+)',sec.get_text(' ',strip=True)); links=''
    if match and match.group(1) in stems: links=f'<p><a href="../articles/{match.group(1)}.html">Read the primary tutorial</a> · <a href="../manual/pcaLab_reference_manual.html#{name}">Full manual entry</a></p>'
    for a in sec.find_all('a',href=True):
        h=a['href']
        if h.startswith('#') and h[1:] in aliases and h[1:] != name: a['href']=aliases[h[1:]]+'.html'
    extra=''
    if 'print.'+name in methods and name.startswith('pca_cluster'):
        extra=f'<h3>Registered print method</h3><pre>print.{name}(x, ...)</pre><p>Prints a summary of an object returned by <code>{name}()</code> and invisibly returns that object. See the updated Rd help topic for S3 dispatch.</p>'
    page(name,links+str(sec)+extra,D/'reference'/f'{name}.html')
page('Package overview','<p>pcaLab integrates classical and advanced PCA, experimental designs, clustering, variable interpretation, resampling uncertainty and scientific graphics.</p><p><a href="../articles/'+stems[0]+'.html">Read the integrated tutorial</a> · <a href="index.html">All reference topics</a></p><p class="note">'+E(status)+'</p>',D/'reference/pcaLab-package.html')
for a,target in aliases.items():
    if a==target:continue
    page(a,f'<p>Documented under <a href="{E(target)}.html">{E(target)}</a>.</p>',D/'reference'/f'{a}.html')
searchbox='<label for="query">Search functions by name or description</label><input id="query" type="search" placeholder="e.g. bootstrap, adjusted means"><p id="matches" role="status" class="small"></p>'
rows=[]
for group,items in groups.items():
    rows.append(f'<h2>{E(group)}</h2><table><thead><tr><th>Topic</th><th>Description</th></tr></thead><tbody>')
    for f in items:
        title=titles.get(f,f); rows.append(f'<tr data-search="{E(f+" "+title+" "+group,quote=True)}"><td><a href="{f}.html"><code>{f}</code></a></td><td>{E(title)}</td></tr>')
    rows.append('</tbody></table>')
page('Function reference', '<p>117 exported functions, organized in explicit families, plus package overview and registered S3 aliases.</p>'+searchbox+''.join(rows),D/'reference/index.html',True)
# Reading editions: add navigation without changing content or evidence; retain existing anchors.
for p in (D/'articles').glob('*.html'):
    if p.name=='frozen_scores_3d.html':continue
    t=p.read_text(); insert='<div style="max-width:100%;padding:12px 16px;margin:0 0 18px;border-bottom:1px solid #b9cbd3;background:#f2f7f8;color:#12354a;font:14px system-ui,sans-serif"><a href="../index.html">pcaLab home</a> · <a href="index.html">Reading collection</a> · <a href="../reference/index.html">Function reference</a> · <a href="../resources/index.html">Resources</a><br>Offline reading edition · source snapshot '+V+' · R recipes not executed.</div>'
    t=re.sub(r'(<body[^>]*>)',lambda m:m.group(1)+insert,t,count=1,flags=re.I); p.write_text(t)
# Native build will copy articles to reading, while preview uses link to avoid duplication.
page('Reading edition','<p><a href="../articles/index.html">Open all 40 integrated reading editions</a>.</p><p><a href="../articles/exercises.html">200 exercises and solutions</a></p>',D/'reading/index.html')
resources=[('Integrated reading edition','../reading/index.html','40 chapters; frozen reference figures, unevaluated R recipes.'),('Reference manual','../manual/pcaLab_reference_manual.html','117 public topics; prior E2 edition.'),('Reference manual PDF','../manual/pcaLab_reference_manual.pdf','Printable edition, 131 pages.'),('Contrasting examples','../manual/pcaLab_contrasting_examples.html','382 calls inventoried in 09E.2; runtime pending.'),('Cheatsheets','../cheatsheets/index.html','12 thematic quick-reference sheets.'),('Cheatsheets PDF','../cheatsheets/pcaLab_cheatsheets_12.pdf','Consolidated A4 landscape edition.'),('Scientific atlas','../atlas/index.html','225 scientific SVGs with evidence links.'),('Atlas PDF','../atlas/pcaLab_scientific_atlas.pdf','227 pages.'),('Bibliography','REFERENCES.bib','Consolidated BibTeX from R12.'),('Evidence and reproducibility','reproducibility.html','Synthetic data and independent generators; see instructions.')]
def tiles(items):return '<div class="grid">'+''.join(f'<div class="tile"><h3><a href="{E(u)}">{E(n)}</a></h3><p>{E(d)}</p></div>' for n,u,d in items)+'</div>'
page('Documentation library','<p>Companion materials from completed editorial phases. Historical editions retain their original version identifiers.</p>'+tiles(resources),D/'resources/index.html')
bib=P/'inst/validation/editorial09BR12/REFERENCES_R12.bib'; print('bib',bib.exists());
assert bib.is_file(); shutil.copy2(bib,D/'resources/REFERENCES.bib')
shutil.copy2(e4/'REPRODUCING.md',D/'resources/REPRODUCING.md')
# Direct link to evidence paths that are verified to exist.
page('Reproducibility and evidence','<p>Figures are independent numerical references or conceptual illustrations, not executed package outputs. Read the <a href="REPRODUCING.md">atlas reproduction instructions</a>. The site includes evidence copies under <code>evidence/</code>. For a complete scientific environment, use the corresponding source snapshot and run the R validation scripts locally.</p><p><a href="../atlas/figure_inventory_09E4.csv">Figure and generator inventory</a> · <a href="../cheatsheets/inventory_09E3.csv">Cheatsheet inventory</a></p><p class="note">Seven historical figures have no identified specific generator; R and WebGL checks are pending.</p>',D/'resources/reproducibility.html')
page('Principal component analysis, from geometry to scientific workflows','<p class="note">'+E(status)+'</p><p>pcaLab combines mathematical foundations with experimental PCA, clustering, bootstrap uncertainty, variable interpretation and reproducible visualization.</p><div class="grid">'+''.join(f'<div class="tile"><div class="metric">{n}</div>{E(t)}</div>' for n,t in [(117,'public functions'),(40,'tutorials'),(12,'cheatsheets'),(225,'scientific figures')])+'</div><h2>Choose a starting point</h2>'+tiles([('Start here','articles/'+stems[0]+'.html','Integrated workflow and mathematical foundations.'),('Function reference','reference/index.html','Search the complete API.'),('Tutorial collection','articles/index.html','Read the 40 English-language chapters.'),('Documentation library','resources/index.html','Manual, examples, figures and quick-reference guides.')])+'<h2>Local installation</h2><pre>install.packages("path/to/pcaLab", repos = NULL, type = "source")\nlibrary(pcaLab)\npca_capabilities()</pre><p>See the package source and Windows validation instructions. No deployment has been performed.</p>',D/'index.html')
# Refresh historical news, institutional pages as clearly labelled text (not native output).
page('Development news','<pre>'+E((P/'NEWS.md').read_text())+'</pre>',D/'news/index.html')
for n in ['IMPLEMENTATION_AUDIT','IMPLEMENTATION_MATRIX','LOCAL_VALIDATION','CRAN_SUBMISSION_CHECKLIST','STATE_OF_ART']:
    page(n.replace('_',' ').title(),'<p class="note">Historical project record. Check current version-specific validation instructions before running commands.</p><pre>'+E((P/(n+'.md')).read_text())+'</pre>',D/(n+'.html'))
page('Authors and citation','<p>Consult the DESCRIPTION and CITATION files in the package source for authoritative authorship and citation metadata.</p><pre>'+E((P/'inst/CITATION').read_text())+'</pre>',D/'authors.html')
page('License','<p>GPL-3; see the LICENSE in the package source.</p><pre>'+E((P/'LICENSE').read_text())+'</pre>',D/'LICENSE-text.html')
page('Page not found','<p><a href="index.html">Return to the documentation homepage</a>.</p>',D/'404.html')
# Remove stale native metadata & unreferenced assets, preserving historical markdown sources.
for d in [D/'deps']:
    if d.exists():shutil.rmtree(d)
for n in ['katex-auto.js','lightswitch.js','pkgdown.js','link.svg']:
    p=D/n
    if p.exists():p.unlink()
# inventory.
with (O/'reference_inventory.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['group','function','Rd','preview','runtime']);
    for g,items in groups.items():
        for x in items:w.writerow([g,x,aliases[x]+'.Rd','reference/'+x+'.html','not_run'])
with (O/'article_inventory.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['group','article','source','preview','runtime']);
    for g,items in article_groups.items():
        for x in items:w.writerow([g,x,x+'.Rmd','articles/'+x+'.html','not_run'])
with (O/'s3_alias_inventory.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['method','Rd','status']);w.writerows((m,aliases[m]+'.Rd','alias_present') for m in methods)
# Check actual path and fragment destinations in active HTML; external links are not tested.
active=[p for p in D.rglob('*.html') if 'evidence' not in p.relative_to(D).parts]; ids={}; parsed={}; broken=[]; refs=0; ext=0
for p in active:
    s=BeautifulSoup(p.read_text(),'html.parser'); parsed[p.resolve()]=s; ids[p.resolve()]={t.get('id') for t in s.find_all(id=True)}|{a.get('name') for a in s.find_all('a',attrs={'name':True})}
for p,s in parsed.items():
    for tag,attr in [('a','href'),('img','src'),('script','src'),('link','href')]:
        for a in s.find_all(tag,attrs={attr:True}):
            h=a[attr]; u=urlsplit(h)
            if u.scheme or u.netloc or h.startswith('//'):ext+=1;continue
            if not h:continue
            refs+=1; q=(p.parent/unquote(u.path)).resolve() if u.path else p
            if not q.exists() or not q.is_relative_to(D): broken.append([str(p.relative_to(D)),h,'missing_or_outside']);continue
            if q.is_dir():q=q/'index.html'
            if u.fragment and q in ids and unquote(u.fragment) not in ids[q]:broken.append([str(p.relative_to(D)),h,'missing_fragment'])
with (O/'link_audit.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['page','target','issue']);w.writerows(broken)
audit={'version':V,'exports':len(exports),'S3_methods':len(methods),'S3_aliases':sum(x in aliases for x in methods),'reference_topics':len(flat),'article_topics':len(stems),'active_html':len(active),'local_links_checked':refs,'external_or_data_uris_not_checked':ext,'broken_local_targets':len(broken),'native_pkgdown':'not_run','R':'not_run','code_preserved_ignoring_roxygen':True}
(O/'audit.json').write_text(json.dumps(audit,indent=2));print(audit);print('first broken',broken[:30]);
