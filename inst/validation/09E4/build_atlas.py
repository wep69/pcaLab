from pathlib import Path
import csv, re, hashlib, json, html, base64, shutil, io, sys, collections, xml.etree.ElementTree as ET
import cairosvg, fitz
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import A4, landscape
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle
P=Path(sys.argv[1]); O=Path(sys.argv[2]); O.mkdir(parents=True,exist_ok=True)
V=P/'vignettes'; VA=P/'inst/validation'; out=O/'atlas'; out.mkdir(exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
read=lambda p:list(csv.DictReader(p.open(encoding='utf-8-sig')))
refs=collections.defaultdict(list)
for row in read(VA/'editorial09BR11/figure_inventory_R11.csv'):
 refs[row['path']].append(row)
chapters={int(p.name[1:3]):p for p in V.glob('v*.Rmd')}
exports=set(re.findall(r'^export\(([^)]+)\)',(P/'NAMESPACE').read_text(),re.M))
metas={}; builders={}
for n in range(2,11):
 folder=VA/f'editorial09BR{n:02d}'; fn=folder/'figure_inventory.csv'; builder=next(folder.glob('build_reference*.py')); builders[n]=builder
 for r in read(fn): metas[(n,r['file'])]=r
families={1:'PCA geometry and reconstruction',2:'Preprocessing, diagnostics and method choice',3:'Dimension selection and inference',4:'Experimental designs and effect decomposition',5:'Experimental scores, means and projections',6:'Variable geometry, ranking and contributions',7:'Ovalles-Collins selection and sensitivity',8:'Bootstrap, alignment and variable uncertainty',9:'Clustering methods, validation and consensus',10:'Scientific graphics, 3D and export',11:'Teaching, integrated workflows and benchmarks'}
chfam={0:11,1:1,2:2,3:3,4:2,5:2,6:2,7:4,8:10,9:2,10:11,11:9,12:2,13:4,14:5,15:5,16:4,17:5,18:3,19:3,20:6,21:7,22:6,23:8,24:8,25:8,26:7,27:9,28:9,29:9,30:9,31:9,32:5,33:9,34:6,35:7,36:10,37:10,38:11,39:11}
api={1:'pca_fit pca_reconstruct pca_teach_eigen pca_teach_svd',2:'pca_preprocess pca_doctor pca_diagnose pca_compare',3:'pca_ncomp pca_parallel pca_cv pca_test',4:'pca_design pca_design_audit pca_asca pca_within_between',5:'pca_experiment pca_project_replicates pca_project_centroids pca_plot_experiment',6:'pca_variable_metrics pca_variable_rank pca_variable_redundancy pca_plot_variable',7:'pca_ovalles_collins pca_oc_sensitivity pca_boot_oc pca_plot_oc',8:'pca_boot_plan pca_boot_design pca_boot_align pca_boot_variable_metrics',9:'pca_cluster_hierarchical pca_cluster_partition pca_cluster_validate pca_cluster_consensus pca_plot_cluster',10:'pca_plot_3d pca_plot_3d_static pca_export_figure pca_graphic_audit',11:'pca_explorer_analyze pca_teach_lab_data pca_report_data pca_report_render'}
notes={1:'Interpret directions up to sign; training reconstruction is not prediction error.',2:'Check units, missingness and estimator assumptions before interpreting axes.',3:'Separate heuristic rank rules, validation and calibrated inference.',4:'Respect randomization, estimability and experimental strata.',5:'Do not equate means-trained and observation-trained coordinate systems; hulls and descriptive ellipses are not confidence regions.',6:'Distinguish signed loadings, percentage contributions and quality of representation.',7:'The strict Ovalles-Collins magnitude screen is not a significance test; bootstrap frequencies need eligible denominators.',8:'Record failed draws and spectral ambiguity; fixed-axis and refitted uncertainty differ.',9:'Use consistent distance geometry; report noise coverage and pairwise support; cluster stability is not proof of scientific validity.',10:'Display aspect, export resolution and camera do not alter the fitted model.',11:'Teaching and pilot references are not validation of native R execution or evidence of field effects.'}
r02fam=[2,1,1,3,1,2,6,2,3,4,5,5,5,5,6,6,7,8,8,9,9,9,10]
legacy={'rayleigh.svg':(1,'Rayleigh variance by direction','Algebraic teaching illustration; no current vignette link.'),'reconstruction.svg':(1,'Reconstruction error by retained rank','Teaching illustration; no current vignette link.'),'spectra.svg':(3,'Ordered eigenvalue spectra','09A fixed matrices; independent NumPy reference.'),'experimental-levels.svg':(5,'Individual and profile-level variance fractions','Independent reference; denominators differ between fitted geometries.'),'oc-threshold.svg':(7,'Ovalles-Collins contribution thresholds','Analytically computed thresholds for positive eigenvalues.'),'coverage.svg':(8,'Conditional and joint coverage','09A independent Python pilot; not native R coverage.'),'coassociation.svg':(9,'Pairwise coassociation numerator and denominator','Independent arithmetic example; undefined support is not zero association.')}
rows=[]
for p in sorted(V.glob('figures*/*.svg')):
 folder=p.parent.name; rel=p.relative_to(V).as_posix()
 if folder=='figures09D':continue
 rr=refs.get(rel,[]); cs=sorted({int(x['chapter'][1:]) for x in rr}); n=None; meta={}; script=''; source=''; legacy_flag=folder=='figures09B'
 if legacy_flag:
  fam,title,cap=legacy[p.name]; source='Legacy 09B reference; figure-specific generator not located in snapshot'; provenance='Archived teaching or independent reference';
 else:
  n=int(folder[-2:]); meta=metas[(n,p.name)]; primary=int(str(meta.get('chapter') or meta.get('vignette') or '0').lstrip('v')); fam=r02fam[int(meta['number'])-1] if n==2 else chfam[primary]
  title=meta.get('title') or re.sub(r'^\d+(?:-\d+)?-','',p.stem).replace('-',' ').capitalize(); cap=meta.get('caption') or meta.get('description') or (rr[0]['alt'] if rr else title)
  source=meta.get('source') or meta.get('dataset') or meta.get('data') or 'See original generator and caption for exact inputs'
  script=builders[n].relative_to(P).as_posix(); provenance='Independent numerical / teaching reference (not native R output)'
 if not cap:cap=rr[0]['alt'] if rr else title
 if n==10 and rr:cap=rr[0]['alt']
 if n==10 and meta.get('source'):source='data/'+meta['source'].replace('; ','; data/')
 if n==9:source=meta.get('data','')
 chapter_links=';'.join(f'v{x:02}' for x in cs); recipes=';'.join(f'inst/validation/editorial09BR11/scripts/{chapters[x].stem}.R' for x in cs)
 selected=api[fam].split(); assert set(selected)<=exports
 rows.append(dict(family_id=fam,family=families[fam],file=rel,title=title,caption=cap,source=source,provenance=provenance,chapter_links=chapter_links,related_api=';'.join(selected),reference_generator=script,R_recipes=recipes,sha256=sha(p),note=notes[fam],link_status='linked' if cs else 'archived; no direct current link'))
rows.sort(key=lambda x:(x['family_id'],x['file']))
for i,r in enumerate(rows,1):r['id']=f'A{i:03}';r['pdf_page']=i+2
assert len(rows)==225
assert len({r['file'] for r in rows})==225
# Original figures plus primary supporting files, preserving paths in independent evidence tree.
E=O/'evidence';
def cp(p):
 dst=E/p.relative_to(P);dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dst)
for r in rows:cp(V/r['file'])
for d in [VA/'editorial09BR01',VA/'benchmark09A'/'reference']:
 for p in d.rglob('*'):
  if p.is_file() and p.suffix in {'.csv','.py','.json','.md','.txt'}:cp(p)
for n,b in builders.items():
 cp(b); d=b.parent
 for p in d.rglob('*'):
  if p.is_file() and p.suffix in {'.csv','.json','.txt'}:cp(p)
for p in (VA/'editorial09BR11/scripts').glob('v*.R'):cp(p)
for p in chapters.values():cp(p)
widget=VA/'editorial09BR10/interactive/frozen_scores_3d.html';cp(widget)
with (out/'figure_inventory_09E4.csv').open('w',newline='',encoding='utf-8') as f:w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
# Self-contained visual catalog, optional evidence links when opened from extracted ZIP.
esc=lambda s:html.escape(str(s),quote=True)
counts=collections.Counter(r['family_id'] for r in rows)
nav=''.join(f'<a href="#fam{k}">{k:02} {esc(v)} ({counts[k]})</a>' for k,v in families.items())
parts=['''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>pcaLab scientific figure atlas</title><style>body{font:16px system-ui,sans-serif;margin:0;background:#f5f7fa;color:#142a40}main{max-width:1120px;margin:auto;padding:24px}h1{font-size:2rem}h2{border-top:3px solid #276789;padding-top:18px}nav{display:flex;flex-wrap:wrap;gap:12px}nav a{background:#fff;padding:8px;border:1px solid #d9e3ec;border-radius:6px}a{color:#145d83}article{background:white;border:1px solid #d9e3ec;padding:18px;margin:18px 0;border-radius:8px}article img{display:block;width:auto;max-width:100%;height:auto;max-height:680px;margin:12px auto}small{overflow-wrap:anywhere}dt{font-weight:bold}dd{margin:0 0 8px}input{width:min(100%,650px);padding:12px;font:inherit;border:1px solid #718da4;border-radius:6px} .note{color:#425970} .top{float:right} @media print{article{break-inside:avoid}nav,input{display:none}}</style><main id="top"><h1>pcaLab scientific figure atlas</h1><p>09E.4 | 0.8.0.9023 | 225 frozen SVG figures in 11 thematic families.</p><p>Figures are archived scientific teaching references, primarily independent Python calculations on synthetic data or explicit algebra. They are not certified native pcaLab output. The 40 original conceptual infographics are reserved for 09E.8. Related API names are navigation aids, not an assertion of exact numerical reproduction. Evidence links work when the full ZIP is extracted; all figures are embedded in this HTML.</p><p><a href="../evidence/inst/validation/editorial09BR10/interactive/frozen_scores_3d.html">Open archived interactive 3D demonstration (WebGL required for interactive rendering)</a></p><label for="q">Search by topic, caption, data, chapter or function</label><p><input id="q" type="search" placeholder="e.g. Ovalles, G03, v32, pca_boot_align"><span id="count" aria-live="polite"></span></p><nav>'''+nav+'</nav>']
for k,fam in families.items():
 parts.append(f'<section id="fam{k}"><h2>{k:02} | {esc(fam)}</h2>')
 for r in [x for x in rows if x['family_id']==k]:
  b64=base64.b64encode((V/r['file']).read_bytes()).decode(); scripts='; '.join(f'<a href="../evidence/{esc(s)}">{esc(Path(s).name)}</a>' for s in r['R_recipes'].split(';') if s) or 'No directly linked chapter recipe'
  gen=f'<a href="../evidence/{esc(r["reference_generator"])}">{esc(r["reference_generator"])}</a>' if r['reference_generator'] else 'Not located; archived SVG only'
  parts.append(f'<article id="{r["id"]}"><a class="top" href="#top">Index</a><h3>{r["id"]} | {esc(r["title"])}</h3><img loading="lazy" alt="{esc(r["caption"])}" src="data:image/svg+xml;base64,{b64}"><p>{esc(r["caption"])}</p><dl><dt>Data / source note</dt><dd>{esc(r["source"])}</dd><dt>Provenance</dt><dd>{esc(r["provenance"])}</dd><dt>Vignettes</dt><dd>{esc(r["chapter_links"] or r["link_status"])}</dd><dt>Related public API</dt><dd>{esc(r["related_api"].replace(";",", "))}</dd><dt>Original SVG</dt><dd><a href="../evidence/vignettes/{esc(r["file"])}">{esc(r["file"])}</a></dd><dt>Independent reference generator</dt><dd>{gen}</dd><dt>Chapter R recipes (review chunks before executing)</dt><dd>{scripts}</dd></dl><p class="note"><b>Interpretation:</b> {esc(r["note"])}</p><small>SHA-256: {r["sha256"]}</small></article>')
 parts.append('</section>')
parts.append('''<script>const q=document.getElementById('q'),articles=[...document.querySelectorAll('article')],secs=[...document.querySelectorAll('section')];function filter(){let s=q.value.toLowerCase().trim();let n=0;for(let a of articles){a.hidden=!a.textContent.toLowerCase().includes(s);if(!a.hidden)n++}for(let x of secs)x.hidden=![...x.querySelectorAll('article')].some(a=>!a.hidden);document.getElementById('count').textContent=' '+n+' figures'}q.addEventListener('input',filter);filter()</script></main></html>''')
(out/'index.html').write_text('\n'.join(parts),encoding='utf-8')
# Page layout; vector figure insertion after metadata composition.
for name,file in [('D','DejaVuSans.ttf'),('DB','DejaVuSans-Bold.ttf')]:pdfmetrics.registerFont(TTFont(name,'/usr/share/fonts/truetype/dejavu/'+file))
W,H=landscape(A4); c=canvas.Canvas(str(O/'metadata_tmp.pdf'),pagesize=(W,H)); c.setTitle('pcaLab Scientific Figure Atlas'); c.setAuthor('pcaLab documentation')
navy='#15334b'; blue='#176587'; grey='#455a6c'
def para(text,x,top,width,size=10,bold=False,color=navy):
 st=ParagraphStyle('p',fontName='DB' if bold else 'D',fontSize=size,leading=size*1.28,textColor=HexColor(color)); p=Paragraph(esc(text),st); w,h=p.wrap(width,999);p.drawOn(c,x,top-h);return top-h

def frame(title,sub,page):
 c.setFillColor(HexColor(navy));c.rect(0,H-51,W,51,fill=1,stroke=0);c.setFillColor(HexColor('#ffffff'));c.setFont('DB',15);c.drawString(28,H-30,title);c.setFont('D',8);c.drawRightString(W-28,H-30,sub);c.setStrokeColor(HexColor('#d0dde5'));c.line(28,26,W-28,26);c.setFillColor(HexColor(grey));c.setFont('D',8);c.drawString(28,13,'pcaLab | 0.8.0.9023 | 09E.4 | Independent scientific reference atlas');c.drawRightString(W-28,13,str(page))
frame('Scientific figure atlas','225 figures | 11 families',1)
y=para('A curated atlas of frozen scientific visualizations',35,H-95,W-70,24,True)-18
y=para('Scope: principal component analysis, experimental designs, clustering, variable interpretation, bootstrap and publication graphics.',35,y,W-70,14)-16
y=para('The figures originate in previous editorial phases. They are primarily independent Python references, synthetic datasets or exact algebraic examples, not certified outputs of native R. The original SVG assets and their checksums are preserved. This atlas excludes the 40 original conceptual infographics, which will be assembled separately in 09E.8.',35,y,W-70,12)-16
y=para('How to use: consult the thematic index, read each figure caption and interpretation note, then use the linked chapter recipes and the original generators in the accompanying archive. The related API lists identify relevant functions, not guaranteed one-to-one graphical reproduction. Archived 09B figures without direct chapter links are marked explicitly.',35,y,W-70,12)-16
para('Validation status: source and rendering checks in this phase; R examples, statistical calibration, WebGL and native exports remain to be validated locally.',35,y,W-70,12,True);c.showPage()
frame('Thematic index','PDF page numbers | bookmarks',2)
y=H-76
for k,fam in families.items():
 rs=[r for r in rows if r['family_id']==k];c.setFillColor(HexColor('#edf3f7' if k%2 else '#ffffff'));c.rect(28,y-24,W-56,27,fill=1,stroke=0);c.setFillColor(HexColor(navy));c.setFont('DB',11);c.drawString(38,y-13,f'{k:02}  {fam}');c.setFont('D',10);c.drawRightString(W-38,y-13,f'{len(rs)} figures | pp. {rs[0]["pdf_page"]}-{rs[-1]["pdf_page"]}');y-=29
c.showPage()
rects=[]
for r in rows:
 frame(f'{r["id"]} | {r["family"]}',f'Figure {r["id"][1:]} / 225',r['pdf_page'])
 y=para(r['title'],28,H-64,W-56,14,True)-8
 # lower metadata panel, dynamic height
 # render at bottom from top estimate
 blocks=[('Caption: ',r['caption']),('Data / source: ',r['source']),('Vignettes: ',r['chapter_links'].replace(';',', ') or 'Archived; no direct current link'),('Related API: ',r['related_api'].replace(';',', ')),('Interpretation: ',r['note']),('Asset: ',r['file'])]
 widths=[]
 for label,txt in blocks:
  st=ParagraphStyle('b',fontName='D',fontSize=8.6,leading=11,textColor=HexColor(navy));par=Paragraph('<b>'+esc(label)+'</b>'+esc(txt),st);_,ph=par.wrap(W-72,999);widths.append((par,ph))
 bottom=38; panelh=sum(ph+3 for _,ph in widths)+12; top=bottom+panelh
 c.setFillColor(HexColor('#edf3f7'));c.roundRect(28,bottom,W-56,panelh,5,fill=1,stroke=0); yy=top-6
 for par,ph in widths:par.drawOn(c,36,yy-ph); yy-=ph+3
 # fitz top-origin
 rects.append((28,H-y,W-28,H-top-8));assert rects[-1][3]-rects[-1][1]>180
 c.showPage()
c.save()
doc=fitz.open(O/'metadata_tmp.pdf'); toc=[[1,'Overview',1],[1,'Thematic index',2]]; failures=[]; dimensions=[]
for i,r in enumerate(rows):
 if i==0 or r['family_id']!=rows[i-1]['family_id']:toc.append([1,r['family'],r['pdf_page']])
 toc.append([2,r['id']+' '+r['title'],r['pdf_page']])
 path=V/r['file']; root=ET.parse(path).getroot();assert root.tag.endswith('svg')
 try:
  pdf=cairosvg.svg2pdf(bytestring=path.read_bytes()); vec=fitz.open(stream=pdf,filetype='pdf');rect=fitz.Rect(*rects[i]); doc[i+2].show_pdf_page(rect,vec,0,keep_proportion=True);dimensions.append(dict(id=r['id'],svg_width=vec[0].rect.width,svg_height=vec[0].rect.height,page=r['pdf_page'],conversion='vector PDF embedding'));vec.close()
 except Exception as e:failures.append({'id':r['id'],'error':str(e)}); raise
# Add clickable page links to thematic index
for k,fam in families.items():
 y=H-76-(k-1)*29; page=next(r['pdf_page'] for r in rows if r['family_id']==k); doc[1].insert_link({'kind':fitz.LINK_GOTO,'from':fitz.Rect(28,H-y-3,W-28,H-y+24),'page':page-1})
doc.set_toc(toc); pdfout=out/'pcaLab_scientific_atlas.pdf';doc.save(pdfout,garbage=4,deflate=True);doc.close();(O/'metadata_tmp.pdf').unlink()
with (out/'render_inventory.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=list(dimensions[0]));w.writeheader();w.writerows(dimensions)
# Reproduction instructions intentionally describe scripts as archived, not validated.
(O/'REPRODUCING.md').write_text('''# Reproducing and interpreting the atlas\n\nThe full source snapshot is the authoritative package. This ZIP contains the unchanged 225 SVG files, original independent Python generators for R02–R10, selected numerical evidence and the chapter R recipes and Rmd sources. The legacy seven 09B SVG files have no figure-specific generator located; they are retained as archived references. The 40 conceptual infographics are not part of this atlas.\n\nExtract to a new directory. The `atlas/index.html` includes all images inline. Evidence links point to `evidence/`. Do not run historical generators against the only copy of the package: some write into the source tree. Use a disposable copy of the package or of the evidence tree (including a `vignettes` directory). Install the dependencies required by each generator (NumPy, pandas, SciPy, scikit-learn, Matplotlib, Plotly, as applicable). The exact output hash can differ with library versions and rendering metadata.\n\nFor R02, R03, R05–R10 use the generator path recorded in the inventory, followed by the package root and a scratch output directory. R04 instead expects `inst/validation/editorial09BR01` as its first argument. R05 writes SVGs under `vignettes/figuresR05` within the supplied root, so use a copy. Other dependencies are read from the recorded datasets and benchmark directories. These commands are documented from the source; the generators were not rerun in 09E.4.\n\nExample (from the extracted ZIP, PowerShell or shell with Python):\n\n```text\npython evidence/inst/validation/editorial09BR09/build_reference.py evidence scratch_R09\npython evidence/inst/validation/editorial09BR04/build_reference_figures.py evidence/inst/validation/editorial09BR01 scratch_R04\n```\n\nR recipes: install the candidate package in a separate library, then review the relevant Rmd prose and run individual chunks. The extracted R files are historical chapter recipes, not a validated run-all program; optional dependencies and interactive examples may need manual handling. Related public API names in the atlas are thematic navigation aids. Native R output is not assumed numerically identical to the independent Python reference. Inspect labels, units, geometry, eligibility, denominators and uncertainty before using any plot in a paper.\n\nThe archived interactive HTML is in `evidence/inst/validation/editorial09BR10/interactive/frozen_scores_3d.html`. It requires browser WebGL for interactive 3D.\n''',encoding='utf-8')
summary={'figures':len(rows),'families':dict((families[k],counts[k]) for k in families),'linked':sum(bool(r['chapter_links']) for r in rows),'legacy_without_generator':sum(not r['reference_generator'] for r in rows),'unique_hashes':len({r['sha256'] for r in rows}),'pdf_pages':227,'converted':len(dimensions),'failures':failures,'related_api_distinct':len(set(';'.join(r['related_api'] for r in rows).split(';'))),'original_infographics_excluded':40,'version':'0.8.0.9023'}
(O/'atlas_summary.json').write_text(json.dumps(summary,indent=2),encoding='utf-8');print(json.dumps(summary,indent=2))
