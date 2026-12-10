from pathlib import Path
from playwright.sync_api import sync_playwright
import json,sys,fitz
O=Path(sys.argv[1]);h=O/'pcaLab_reference_manual.html';p=O/'pcaLab_reference_manual.pdf'
with sync_playwright() as pw:
 b=pw.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox','--disable-dev-shm-usage'])
 page=b.new_page(viewport={'width':1250,'height':850});errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.set_content(h.read_text(),wait_until='load');page.locator('#search').fill('pca_ovalles_collins');visible=page.locator('nav li:visible').count();assert visible>=1;page.locator('#search').fill('');assert page.locator('nav li:visible').count()==117
 page.screenshot(path=str(O/'qa_html_index.png'));page.locator('#pca_ovalles_collins').scroll_into_view_if_needed();page.screenshot(path=str(O/'qa_html_math.png'))
 page.pdf(path=str(p),format='A4',print_background=True,prefer_css_page_size=True,display_header_footer=True,header_template='<div></div>',footer_template='<div style="font-size:8px;width:100%;text-align:center;color:#526476;font-family:sans-serif">pcaLab reference manual | <span class="pageNumber"></span> / <span class="totalPages"></span></div>',margin={'top':'17mm','bottom':'17mm','left':'16mm','right':'16mm'})
 b.close()
with fitz.open(p) as d:
 pages=len(d); texts=[x.get_text() for x in d];blank=[i+1 for i,t in enumerate(texts) if len(t.strip())<100];names=[]
 import csv,re
 with (O/'manual_inventory.csv').open() as f:
  names=[x['function'] for x in csv.DictReader(f)]
 missing=[fn for fn in names if not any(re.search(r'(?<![\w.])'+re.escape(fn)+r'(?![\w.])',t) for t in texts[2:])]
 mathpage=next((i for i,t in enumerate(texts) if 'Select variables using the Ovalles-Collins criterion' in t),0)
 for n in sorted(set([0,2,mathpage,min(pages-1,mathpage+1),pages-1])):
  d[n].get_pixmap(matrix=fitz.Matrix(1.25,1.25),alpha=False).save(str(O/f'qa_pdf_page_{n+1:03d}.png'))
 out=dict(pdf_pages=pages,short_text_pages=blank,public_names_missing_from_pdf=missing,html_js_errors=errors,search_verified=True,math_example_page=mathpage+1)
 (O/'render_audit.json').write_text(json.dumps(out,indent=2));print(out)
