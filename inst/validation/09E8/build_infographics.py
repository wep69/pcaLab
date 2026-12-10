from pathlib import Path
import argparse, csv, hashlib, json, re, html, base64, shutil, io
import xml.etree.ElementTree as ET
import cairosvg, fitz
from PIL import Image, ImageOps, ImageDraw

p=argparse.ArgumentParser();p.add_argument('source',type=Path);p.add_argument('output',type=Path);p.add_argument('--qa',type=Path);args=p.parse_args()
P=args.source;D=args.output;D.mkdir(parents=True,exist_ok=True);S=D/'svg';S.mkdir(exist_ok=True)
ns='{http://www.w3.org/2000/svg}'; H=html.escape
sha=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
rows=list(csv.DictReader((P/'inst/validation/infographics09D/inventory.csv').open(encoding='utf-8-sig')))
exports=set(re.findall(r'^export\(([^)]+)\)',(P/'NAMESPACE').read_text(),re.M))
assert len(rows)==40
families=[('Integrated workflow',0,0),('Foundations and method choice',1,10),('Clustering overview',11,11),('Data and experimental design',12,17),('Dimension, inference and variable interpretation',18,22),('Bootstrap and uncertainty',23,26),('Clustering and consensus',27,31),('Scientific graphics and applications',32,39)]
notes=[
'Identify the scientific target and the design before analysis; clustering and score graphics do not test effects.',
'The covariance formula uses n−1 for centered sample data; eigenvectors have arbitrary sign, and rank-k training loss is not prediction error.',
'Standardization requires nonzero scales. The displayed spectrum identity assumes centered classical PCA with the sample denominator.',
'Use the full relevant spectrum for the PVE denominator; rank selection and null testing have distinct goals.',
'The reconstruction identity is schematic in the fitted geometry; residual and score distances depend on the fitted model.',
'PPCA assumes a Gaussian latent model with isotropic noise. Missingness and high-dimensional inference require separate checks.',
'Engine-specific components and losses are not interchangeable; compositional logratios require a justified zero policy.',
'The ASCA additive decomposition depends on the fitted design model; unbalanced effects need not be orthogonal.',
'Exploratory tours require records of projections and scales; graphical export is not inference.',
'Comparability depends on common geometry, loss and target; uncorrelated is not equivalent to independent.',
'The Rayleigh optimization assumes a symmetric covariance matrix and a unit direction; tied eigenvalues can yield multiple solutions.',
'Euclidean distances shown use the specified score coordinates without additional axis weighting.',
'Observation keys must be unique in the response table; repeated measurements can share experimental-unit IDs.',
'Randomization and sampling assumptions, not metadata alone, determine admissible resampling.',
'The centered rank upper bound is not a guarantee of that rank; treatment means have a distinct covariance target.',
'The additive model is an example, not a universal adjustment. Incomplete designs need estimability and model checks.',
'Within-between decomposition uses group centering on common rows. ASCA terms and residuals depend on contrasts and model.',
'Projection of a mean commutes with affine preprocessing, not arbitrary nonlinear transformations.',
'All data-dependent preprocessing and rank tuning must be performed within the appropriate training split.',
'The plus-one expression applies to a Monte Carlo randomization test under the stated exchangeability scheme; B denotes valid sampled null statistics, and failed draws require explicit reporting. Exact enumeration has its own denominator.',
'Correlation loading identity assumes unit-variance active columns and positive classical eigenvalues. Zero-variance columns are not interpretable.',
'The strict Ovalles-Collins threshold is algebraically equivalent in the two stated units for positive eigenvalues; the implementation also reports numerical boundary diagnostics. It is not a significance test.',
'The weighted contribution denominator is the sum of eigenvalues for the declared component set, not necessarily the full spectrum.',
'Attempt accounting assumes mutually exclusive success/failure statuses. Eligibility of an individual axis or metric is a separate count.',
'Principal angles require orthonormal bases in the same variable geometry. Rotated bases need not retain diagonal score covariance.',
'Percentile intervals are conditional on eligible draws and use the declared quantile convention; nominal coverage must be assessed separately.',
'The selection frequency is conditional on nonzero eligible support; a missing denominator is not zero selection frequency.',
'For R hclust(method="ward.D2"), supply Euclidean distances; the algorithm handles squaring. Do not pre-square them. The source wording describes the geometry, not the input convention.',
'K-means targets within-cluster sums of squares; PAM/CLARA and density methods have distinct objectives and noise policies.',
'Normalized fuzzy memberships are not posterior probabilities. Gaussian mixture probabilities are conditional on the fitted model.',
'The silhouette expression is for an assigned observation with defined distances and comparison groups; apply the documented singleton/undefined conventions.',
'Coassociation requires positive joint eligible counts. An unsupported pair is missing, not zero.',
'Descriptive regions are not confidence regions; comparisons should identify active and projected observations.',
'Consensus and support maps answer different questions; keep missing support distinct from low agreement.',
'The sum-to-100 identity requires a normalized axis; interval endpoints do not generally sum to 100.',
'For a positive eigenvalue of 2 and cutoff 0.60, the contribution threshold is 18%. Strict selection excludes equality.',
'Four active rows and three variables are necessary but not sufficient for three positive centered eigenvalues.',
'Pixel dimensions are rounded nominal values; inspect physical dimensions, file contents, fonts and readability after export.',
'Teaching scenarios are synthetic; the local Explorer requires native application testing before claims about deployment.',
'113/114 is conditional coverage among emitted intervals; 113/120 is the joint emission-and-coverage fraction, not conditional coverage. The small independent pilot does not establish general calibration.'
]
assert len(notes)==40
pdf=fitz.open();toc=[]; inv=[]; qa=[]; texts=[]; imgs=[]
for i,r in enumerate(rows):
 assert r['vignette']==f'v{i:02}' and int(r['page'])==i+1
 f=P/'vignettes/figures09D'/r['svg'];raw=f.read_bytes();assert sha(f)==r['sha256'];shutil.copy2(f,S/f.name)
 root=ET.fromstring(raw);title=root.findtext(ns+'title');desc=root.findtext(ns+'desc');assert title==r['title'],(i,title,r['title']);assert desc
 assert root.get('viewBox')=='0 0 1600 1000'; assert not root.findall('.//'+ns+'image')
 t=[''.join(x.itertext()) for x in root.iter(ns+'text')];assert f'VIGNETTE {i:02}  /  FIGURE {i+1:02}' in t;assert f'{i+1:02} / 40' in t
 assert r['svg'] in (P/'vignettes'/r['source_vignette']).read_text();api=r['api'].split(' · ');assert set(api)<=exports
 assert (P/'docs/articles'/r['html']).is_file();assert all((P/'docs/reference'/f'{a}.html').is_file() for a in api)
 family=next(a for a,b,c in families if b<=i<=c);rule=t[t.index('KEY RELATION  /  DECISION RULE')+1]
 # PDF pages are 1200 x 750 pt; source aspect ratio preserved.
 converted=cairosvg.svg2pdf(bytestring=raw);part=fitz.open(stream=converted,filetype='pdf'); assert len(part)==1
 page=part[0];assert abs(page.rect.width/page.rect.height-1.6)<1e-9;assert not page.get_images(full=True)
 pdf.insert_pdf(part);toc.append([1,f'{i+1:02} | {title}',i+1]);part.close()
 inv.append(dict(r,family=family,key_relation=rule,source_description=desc,editorial_note=notes[i],svg_sha256_verified=True,source_vignette_link_verified=True,api_verified=True,vector_pdf_page=True))
 texts.append(f'## {i+1:02} / {r["vignette"]}: {title}\n\n- Key relation: {rule}\n- Original interpretation limit: {r["interpretation_limit"]}\n- Editorial clarification: {notes[i]}\n- API: {r["api"]}\n- Source: `{r["source_vignette"]}`\n')
 enc=base64.b64encode(raw).decode();imgs.append(f'<article id="{r["vignette"]}" data-search="{H((title+" "+family+" "+r["api"]+" "+r["vignette"]).lower(),quote=True)}" data-family="{H(family,quote=True)}"><p class="tag">{i+1:02} / 40 · {r["vignette"]} · {H(family)}</p><h2>{H(title)}</h2><img src="data:image/svg+xml;base64,{enc}" alt="{H(desc,quote=True)}" width="1600" height="1000" loading="lazy"><p><strong>Key relation:</strong> {H(rule)}</p><p><strong>Interpretation limit:</strong> {H(r["interpretation_limit"])}</p><p><strong>Editorial clarification:</strong> {H(notes[i])}</p><p class="api"><strong>API:</strong> {H(r["api"])}</p><p><a download="{r["svg"]}" href="data:image/svg+xml;base64,{enc}">Original SVG</a> · <a href="#top">Back to index</a></p></article>')
pdf.set_toc(toc);pdf.set_metadata({'title':'pcaLab | 40 scientific teaching infographics','author':'pcaLab documentation','subject':'Frozen 09D original figures, consolidated in 09E.8','keywords':'PCA, teaching, agronomy, clustering, bootstrap'});pdf.set_page_mode if hasattr(pdf,'set_page_mode') else None
out=D/'pcaLab_infographics_40.pdf';pdf.save(out,garbage=4,deflate=True);pdf.close()
with (D/'inventory_09E8.csv').open('w',encoding='utf-8',newline='') as f:w=csv.DictWriter(f,fieldnames=inv[0].keys());w.writeheader();w.writerows(inv)
(D/'CONCEPTUAL_REVIEW.md').write_text('# Conceptual review of the 40 frozen teaching infographics\n\nEditorial companion, 09E.8. The original SVGs are unchanged; notes delimit the scope of the original expressions and prevent overinterpretation. No native R execution or independent exhaustive scientific peer review was performed.\n\n'+'\n'.join(texts),encoding='utf-8')
css='''*{box-sizing:border-box}body{margin:0;background:#f4f7fa;color:#25394a;font:16px/1.55 system-ui,sans-serif}main{max-width:1120px;margin:auto;padding:32px 22px}header{background:#123552;color:white;padding:30px 24px}header div{max-width:1076px;margin:auto}h1{font-size:clamp(24px,4vw,42px);margin:.25em 0}h2{font-size:23px;line-height:1.3;color:#123552}article{background:white;border:1px solid #d6e1e8;border-radius:12px;padding:20px;margin:20px 0}img{display:block;width:100%;height:auto;border:1px solid #d6e1e8}a{color:#075b8c}header p{margin:.4em 0}.tag,.api{font-size:14px;color:#435d70}.controls{display:flex;flex-wrap:wrap;gap:12px;margin:20px 0}input,select{font:inherit;padding:8px;max-width:100%;border:1px solid #a8bac8;border-radius:6px}input{flex:1;min-width:220px}ol{columns:2;column-gap:35px}li{break-inside:avoid;margin:5px 0}article[hidden],li[hidden]{display:none} @media(max-width:650px){ol{columns:1}main{padding:16px}article{padding:12px}} @media print{article{break-before:page;break-inside:avoid;border:none}header,.controls,nav{display:none}}'''
index=''.join(f'<li data-id="{r["vignette"]}"><a href="#{r["vignette"]}">{H(r["title"])}</a></li>' for r in inv)
options=''.join(f'<option>{H(x[0])}</option>' for x in families)
js='''const q=document.querySelector('#q'),f=document.querySelector('#family'),arts=[...document.querySelectorAll('article')];function filter(){let n=0;for(const a of arts){const match=a.dataset.search.includes(q.value.toLowerCase().trim())&&(!f.value||a.dataset.family===f.value);a.hidden=!match;document.querySelector('li[data-id="'+a.id+'"]').hidden=!match;if(match)n++;}document.querySelector('#count').textContent=n+' / 40 infographics';}q.addEventListener('input',filter);f.addEventListener('change',filter);'''
(D/'pcaLab_infographics_40.html').write_text(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>pcaLab | 40 teaching infographics</title><style>{css}</style></head><body><header id="top"><div><p>pcaLab / 09E.8 / 0.8.0.9027</p><h1>40 scientific teaching infographics</h1><p>Frozen 09D originals, in vignette order. Historical version labels are preserved. Schematic illustrations are not native R results.</p></div></header><main><nav aria-label="Infographic index"><h2>Find a topic</h2><div class="controls"><input id="q" type="search" placeholder="Search title, chapter or R function" aria-label="Search infographics"><select id="family" aria-label="Filter thematic family"><option value="">All themes</option>{options}</select></div><p id="count" aria-live="polite">40 / 40 infographics</p><ol>{index}</ol></nav>{"".join(imgs)}</main><script>{js}</script></body></html>',encoding='utf-8')
# Numeric identities selected from the original text, not package runtime tests.
import math
num=[('v26 and v31','2/3 as percentage',100*2/3,66.7,.051),('v35','100*c^2/lambda',100*.6**2/2,18,1e-12),('v37','width px',round(180/25.4*600),4252,0),('v37','height px',round(120/25.4*600),2835,0),('v39','conditional coverage percent',100*113/114,99.1,.051),('v39','joint coverage percent',100*113/120,94.1666666667,1e-8),('v39','emission percent',100*114/120,95,1e-12),('v34','illustrative contributions sum',sum([36,27,20,11,6]),100,0)]
with (D/'numeric_checks.csv').open('w',newline='') as f:w=csv.writer(f);w.writerow(['vignette','check','calculated','expected','absolute_tolerance','passed']);w.writerows([(*x,abs(x[2]-x[3])<=x[4]) for x in num]);assert all(abs(x[2]-x[3])<=x[4] for x in num)
# Rasterize all PDF pages for review and compare dimensions, nonblank pages and raster objects.
if args.qa:
 Q=args.qa;Q.mkdir(parents=True,exist_ok=True)
 with fitz.open(out) as d:
  assert len(d)==len(d.get_toc())==40
  for i,page in enumerate(d):
   pix=page.get_pixmap(matrix=fitz.Matrix(.85,.85),alpha=False);im=Image.frombytes('RGB',[pix.width,pix.height],pix.samples);im.save(Q/f'page_{i+1:02}.png');assert ImageOps.grayscale(im).getextrema()[0]<100;assert not page.get_images(full=True);qa.append({'page':i+1,'width_pt':page.rect.width,'height_pt':page.rect.height,'raster_xobjects':len(page.get_images(full=True)),'text_chars':len(page.get_text()),'rendered':True})
 for start in range(0,40,10):
  sheet=Image.new('RGB',(1320,5*430),'#e6edf2');draw=ImageDraw.Draw(sheet)
  for k in range(10):
   i=start+k;im=Image.open(Q/f'page_{i+1:02}.png');im.thumbnail((640,400));x=10+(k%2)*660;y=20+(k//2)*430;sheet.paste(im,(x,y));draw.text((x,y+402),f'{i+1:02} / {inv[i]["vignette"]}',fill='#123552')
  sheet.save(Q/f'contact_{start+1:02}.png')
 (D/'pdf_render_audit.json').write_text(json.dumps(qa,indent=2))
print(json.dumps({'infographics':len(inv),'unique_hashes':len({x['sha256'] for x in inv}),'api':len({a for x in inv for a in x['api'].split(' · ')}),'themes':len(families),'pdf_pages':40,'numerical_checks':len(num)},indent=2))
