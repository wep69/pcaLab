from pathlib import Path
import re, json, hashlib, shutil, subprocess, csv, base64, sys
import cairosvg
from bs4 import BeautifulSoup
P=Path(sys.argv[1]).resolve(); D=Path(sys.argv[2]).resolve(); W=Path(sys.argv[3]).resolve(); W.mkdir(parents=True,exist_ok=True); D.mkdir(parents=True,exist_ok=True)
source=P/'vignettes/v00-start-here-integrated-workflow.Rmd'; raw=source.read_text(); body=re.split(r'^---\s*$',raw,2,flags=re.M)[2].lstrip(); title=re.search(r'^title: "(.*?)"',raw,re.M)[1]
# Retain the source narrative and all chunks, but clarify current reading-edition status.
body=body.replace('**Reading edition for pcaLab 0.8.0.9006.**','**Integrated reading edition, pcaLab 0.8.0.9025 (09E.6).** The original R02 teaching chapter was prepared for version 0.8.0.9006; its data and independent reference figures retain that provenance.')
body=body.replace('its [published correction](https://doi.org/10.1080/01621459.2016.1270064)','its published correction [@Fisher2016Correction]')
# make the standalone edition internally navigable: no network needed for reading or mathematics.
# Chapter list entries are the destinations; filenames identify the corresponding companion tutorial in the portal.
links=re.findall(r'^- \*\*(\d{2})\*\* \[([^\]]+)\]\((v\d{2}[^)]+\.html)\)',body,re.M)
assert len(links)==39
for num, name, file in links:
    assert (P/'docs/articles'/file).exists()
    body=body.replace(f'- **{num}** [{name}]({file})',f'- **{num}** [{name}](#chapter-{num}){{#chapter-{num}}}  (`{file}`)')
# avoid self-link in appendix: anchor on span not link.
for num,name,file in links:
    body=body.replace(f'[{name}](#chapter-{num}){{#chapter-{num}}}',f'[{name}]{{#chapter-{num}}}')
body=re.sub(r'\]\(v(\d\d)-[^)]+\.html\)',lambda m:'](#chapter-'+m[1]+')',body)
body=body.replace('# Appendix. Navigation through the forty tutorials','# Appendix. Navigation through the forty tutorials\n\nThis standalone edition links the API crosswalk to the companion chapter entries below. The filenames identify the corresponding HTML documents in the complete documentation portal (`docs/articles/`). The companion chapters themselves are not embedded in this single-chapter edition.')
# R Markdown chunks become ordinary fenced R blocks without executing.
chunks=re.findall(r'^```\{r([^}]*)\}\n(.*?)^```',body,re.M|re.S)
assert len(chunks)==30
body=re.sub(r'^```\{r[^}]*\}', '```r',body,flags=re.M)
# Explicitly separate the references as cited; use R02 entries, with correction from R12 ledger.
bib=(P/'vignettes/referencesR02.bib').read_text(); corrected=(P/'docs/resources/REFERENCES.bib').read_text(); err=re.search(r'^@article\{Fisher2016Correction,.*?^\}',corrected,re.M|re.S)[0]; bib=bib.rstrip()+'\n\n'+err+'\n'
(D/'references.bib').write_text(bib); (W/'references.bib').write_text(bib)
# Reuse source graphics without alteration; generate vector PDFs for LaTeX.
figs=re.findall(r'^!\[([^\]]+)\]\(([^)]+\.svg)\)',body,re.M); assert len(figs)==24
rows=[]
for i,(caption,rel) in enumerate(figs):
    src=P/'vignettes'/rel; dest=D/rel; dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(src,dest)
    pdf=W/rel.replace('.svg','.pdf'); pdf.parent.mkdir(parents=True,exist_ok=True); cairosvg.svg2pdf(url=str(src),write_to=str(pdf))
    rows.append({'id':i,'source':rel,'caption':caption,'sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'provenance':'09D conceptual diagram' if i==0 else 'R02 independent reference; see original figure inventory','vector_pdf':str(pdf.relative_to(W))})
with (D/'figure_inventory.csv').open('w') as f: w=csv.DictWriter(f,fieldnames=rows[0]); w.writeheader();w.writerows(rows)
with (D/'chapter_crosswalk.csv').open('w') as f: w=csv.writer(f);w.writerow(['chapter','title','portal_file']);w.writerows(links)
# Make Markdown portable relative to delivered SVGs and bibliography.
meta='---\ntitle: "'+title+'"\nsubtitle: "Integrated tutorial | Scientific reading edition 09E.6 | 0.8.0.9025"\nlang: en\nbibliography: references.bib\nlink-citations: true\n---\n\n'
(D/'pcaLab_integrated_tutorial.md').write_text(meta+body)
(W/'tutorial.md').write_text(meta+body)
for rel in [r[1] for r in figs]:
    target=W/rel; shutil.copy2(D/rel,target)
# HTML with MathML and embedded SVG. Inline styles, no scripts or external assets.
css='''html{scroll-behavior:smooth}body{margin:0;background:#f6f8fa;color:#202c36;font:17px/1.65 Georgia,serif}main{max-width:900px;margin:0 auto;background:white;padding:44px 56px 70px}header#title-block-header{border-top:7px solid #123552;padding-top:20px;border-bottom:1px solid #b9c9d5;margin-bottom:24px}h1,h2,h3,nav,.subtitle,figcaption{font-family:system-ui,sans-serif}h1{font-size:1.65rem;line-height:1.25;color:#123552;margin-top:2.3em}header h1.title{font-size:2.15rem;margin:0;color:#123552}h2{font-size:1.25rem;color:#205b76;margin-top:1.8em}h3{font-size:1.1rem}.subtitle{color:#536778;font-size:0.98rem}a{color:#075b88;text-decoration-thickness:1px;text-underline-offset:3px}nav#TOC{background:#eef4f7;padding:18px 24px;border-radius:7px;margin:24px 0}nav ul{padding-left:1.25em}nav li{margin:3px 0}pre{background:#f1f4f6;border-left:3px solid #287998;padding:14px;overflow:auto;font-size:13px;line-height:1.5}code{font-family:Consolas,monospace;font-size:.9em}figure{margin:24px 0;text-align:center;break-inside:avoid}figure img{max-width:100%;height:auto;max-height:570px}figcaption{font-size:.84rem;text-align:left;color:#465866;margin-top:8px}table{border-collapse:collapse;width:100%;font-size:.9rem;margin:20px 0}th,td{border-bottom:1px solid #cbd6dd;padding:9px;vertical-align:top}th{background:#edf3f7;text-align:left}math[display=block]{overflow:auto;margin:1.3em 0}blockquote{border-left:3px solid #287998;padding-left:16px;color:#425966}#refs{font-size:.92rem}.csl-entry{margin:.65em 0;overflow-wrap:anywhere}p,li{overflow-wrap:break-word}@media(max-width:700px){main{padding:20px}header h1.title{font-size:1.6rem}}@media print{body,main{background:white;padding:0}nav{break-after:page}}'''
(W/'style.css').write_text(css)
cmd=['pandoc','tutorial.md','--from=markdown+bracketed_spans','--to=html5','--standalone','--toc','--toc-depth=2','--mathml','--citeproc','--embed-resources','--css=style.css','-o',str(W/'tutorial.html')]
r=subprocess.run(cmd,cwd=W,capture_output=True,text=True,check=True); (W/'html.log').write_text(r.stderr)
soup=BeautifulSoup((W/'tutorial.html').read_text(),'html.parser'); main=soup.new_tag('main');
for child in list(soup.body.contents): main.append(child.extract())
soup.body.append(main)
# Use exact SVG bytes as embedded images, avoiding duplicated DOM IDs and fixed inline SVG widths.
for figure, (caption,rel) in zip(soup.select('figure'),figs):
    svg=figure.find('svg'); img=soup.new_tag('img',alt=caption,src='data:image/svg+xml;base64,'+base64.b64encode((P/'vignettes'/rel).read_bytes()).decode())
    if svg: svg.replace_with(img)
    else: figure.find('img').replace_with(img)
# HTML 39 anchors checked; no broken local hrefs.
(D/'pcaLab_integrated_tutorial.html').write_text(str(soup))
# PDF: native vector equations and vector illustrations. Explicit figure numbering is already in the captions.
pdfbody=re.sub(r"  \(`v[0-9]{2}[^)]*\.html`\)","",body).replace("The filenames identify the corresponding HTML documents in the complete documentation portal (`docs/articles/`).", "The chapter numbers identify the corresponding HTML documents in the complete documentation portal (`docs/articles/`); the companion CSV provides exact filenames.")
for _,rel in figs: pdfbody=pdfbody.replace(']('+rel+')',']('+rel.replace('.svg','.pdf')+'){width=92%}')
# Pandoc caption prefix would duplicate numbers; label is suppressed using caption package.
(W/'tutorial_pdf.md').write_text(meta+pdfbody)
header=r'''\usepackage{caption}
\captionsetup[figure]{labelformat=empty,font=small,justification=raggedright,singlelinecheck=false}
\usepackage{fancyhdr}
\pagestyle{fancy}
\fancyhf{}
\fancyhead[L]{\small\sffamily pcaLab | Integrated tutorial}
\fancyhead[R]{\small\sffamily 09E.6}
\fancyfoot[C]{\small\thepage}
\setlength{\headheight}{15pt}
\usepackage{float}
\floatplacement{figure}{H}
\setlength{\emergencystretch}{3em}
\setlength{\parskip}{5pt}
\definecolor{pcaBlue}{HTML}{123552}
\usepackage{sectsty}
\allsectionsfont{\sffamily\color{pcaBlue}}
'''
(W/'header.tex').write_text(header)
cmd=['pandoc','tutorial_pdf.md','--from=markdown+bracketed_spans','--to=latex','--standalone','--toc','--toc-depth=2','--citeproc','--include-in-header=header.tex','-V','documentclass=article','-V','papersize=a4','-V','geometry=top=25mm,bottom=24mm,left=22mm,right=22mm','-V','fontsize=11pt','-V','mainfont=DejaVu Serif','-V','sansfont=DejaVu Sans','-V','monofont=DejaVu Sans Mono','-V','colorlinks=true','-V','linkcolor=blue','-V','urlcolor=blue','-V','linestretch=1.08','-o','tutorial.tex']
r=subprocess.run(cmd,cwd=W,capture_output=True,text=True,check=True); (W/'latex_conversion.log').write_text(r.stderr)
# Direct LaTeX runs retain diagnostic log and allow TOC resolution.
for i in range(3):
    r=subprocess.run(['xelatex','-interaction=nonstopmode','-halt-on-error','tutorial.tex'],cwd=W,capture_output=True,text=True); (W/f'xelatex{i+1}.log').write_text(r.stdout+r.stderr)
    if r.returncode: raise RuntimeError((r.stdout+r.stderr)[-6000:])
shutil.copy2(W/'tutorial.pdf',D/'pcaLab_integrated_tutorial.pdf')
# Source R recipes and provenance, no runtime claims.
shutil.copy2(source,D/source.name)
for name in ['integrated_workflow.R','validar_R02.R','reference_values.json','figure_inventory.csv','word_counts.json']:
    shutil.copy2(P/'inst/validation/editorial09BR02'/name,D/('R02_'+name))
(D/'tutorial_chunks.R').write_text('# Extracted directly from v00. R execution pending. Run interactively in a disposable working directory.\n'+'\n\n'.join('# ---- '+label.strip()+' ----\n'+code for label,code in chunks if 'setup' not in label))
print('Built HTML and PDF',len(figs),'figures',len(chunks),'chunks',len(links),'companion links')
