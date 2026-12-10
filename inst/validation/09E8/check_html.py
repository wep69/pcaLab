from pathlib import Path
import sys,json
from playwright.sync_api import sync_playwright
from bs4 import BeautifulSoup
import base64,hashlib,csv
D=Path(sys.argv[1]);f=D/'pcaLab_infographics_40.html';s=BeautifulSoup(f.read_text(),'html.parser');rows=list(csv.DictReader((D/'inventory_09E8.csv').open()));ids={a['id'] for a in s.select('[id]')};assert all(a['href'][1:] in ids for a in s.select('a[href^="#"]'));assert len(s.select('img'))==40
for img,a,r in zip(s.select('img'),s.select('a[download]'),rows):
 for x in [img['src'],a['href']]:assert hashlib.sha256(base64.b64decode(x.split(',',1)[1])).hexdigest()==r['sha256']
with sync_playwright() as p:
 b=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox']);ctx=b.new_context(offline=True);page=ctx.new_page();errors=[];page.on('pageerror',lambda exc:errors.append(str(exc)));page.set_content(f.read_text(),wait_until='load')
 decoded=page.evaluate('''async () => {const imgs=[...document.images];for(const i of imgs)i.loading='eager';return (await Promise.all(imgs.map(async i=>{try{await i.decode();return i.naturalWidth===1600&&i.naturalHeight===1000}catch(e){return false}}))).filter(Boolean).length}''')
 page.locator('#q').fill('pca_boot_oc');search=page.locator('article:visible').count();page.locator('#q').fill('');page.locator('#family').select_option(label='Bootstrap and uncertainty');theme=page.locator('article:visible').count();page.locator('#family').select_option('');reset=page.locator('article:visible').count();b.close()
result={'offline_load':True,'decoded_images':decoded,'matching_embedded_svg_hashes':40,'matching_download_hashes':40,'search_pca_boot_oc_count':search,'bootstrap_theme_count':theme,'reset_count':reset,'page_errors':errors,'broken_internal_anchors':0}
assert decoded==40 and search==1 and theme==4 and reset==40 and not errors,result
(D/'browser_audit.json').write_text(json.dumps(result,indent=2));print(result)
