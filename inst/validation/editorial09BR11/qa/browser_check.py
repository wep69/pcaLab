from pathlib import Path
from playwright.sync_api import sync_playwright
import json,sys
base=Path(sys.argv[1]).resolve(); root=base/'html';rows=[]
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox','--disable-dev-shm-usage'])
 page=browser.new_page(viewport={'width':1440,'height':980}); page.route('**/*',lambda route:route.abort());errors=[];page.on('pageerror',lambda error:errors.append(str(error)))
 for f in sorted(root.glob('*.html')):
  if f.name=='frozen_scores_3d.html':continue
  errors.clear();page.set_content(f.read_text(),wait_until='load'); data=page.evaluate('''() => ({images:document.images.length,failed:[...document.images].filter(i=>!i.complete||i.naturalWidth===0).length,math:document.querySelectorAll('math').length,title:document.title,headings:document.querySelectorAll('h1,h2,h3').length})''')
  rows.append(dict(file=f.name,**data,js_errors=list(errors),pass_=not data['failed'] and not errors and bool(data['title'])))
  if f.name in ['index.html','v00-start-here-integrated-workflow.html','api.html','v33-cluster-graphics.html','exercises.html']:
   page.screenshot(path=str(base/'qa'/f'{f.stem}_preview.png'),full_page=False)
 browser.close()
out={'pages':rows,'passed_pages':sum(r['pass_'] for r in rows),'total_pages':len(rows),'scope':'Chromium set_content with all external requests blocked; loading check, not exhaustive visual review or R execution. Navigation via local HTTP was blocked by environment. Local link targets checked structurally. 3D WebGL excluded.'};(base/'qa/browser_checks.json').write_text(json.dumps(out,indent=2));print(out['passed_pages'],out['total_pages'])
