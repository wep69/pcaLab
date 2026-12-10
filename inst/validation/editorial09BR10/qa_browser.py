"""Headless Chromium checks using HTML content (local file navigation is blocked in this environment); not native R/Shiny."""
from pathlib import Path
from playwright.sync_api import sync_playwright
import sys,json
O=Path(sys.argv[1]).resolve();Q=O/'qa';Q.mkdir(exist_ok=True)
results={}
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox','--enable-unsafe-swiftshader','--use-angle=swiftshader'])
 ctx=browser.new_context(viewport={'width':1320,'height':1000},offline=True)
 for file in sorted((O/'html').glob('v*.html')):
  page=ctx.new_page(); errs=[];page.on('pageerror',lambda e:errs.append(str(e)))
  page.set_content(file.read_text(),wait_until='load');page.wait_for_timeout(200)
  info=page.evaluate('''() => ({images:document.images.length, decoded:[...document.images].every(i=>i.complete&&i.naturalWidth>0), inlineSVG:document.querySelectorAll('svg').length, maths:document.querySelectorAll('math').length, heading:document.querySelector('h1')?.innerText, horizontalOverflow:document.documentElement.scrollWidth>innerWidth})''')
  info['page_errors']=errs; info['pass']=info['decoded'] and info['images']+info['inlineSVG']>=6 and info['maths']>0 and not errs and not info['horizontalOverflow'];results[file.name]=info
  page.screenshot(path=str(Q/(file.stem+'_top.png')));page.close()
 page=ctx.new_page(); errs=[];page.on('pageerror',lambda e:errs.append(str(e)))
 page.set_content((O/'interactive/frozen_scores_3d.html').read_text(),wait_until='load');page.wait_for_function('''() => !!document.querySelector('.plotly-graph-div')?._fullLayout?.scene''',timeout=15000)
 info=page.evaluate('''async () => {const g=document.querySelector('.plotly-graph-div'); const before=JSON.stringify(g.data.map(t=>[t.x,t.y,t.z])); const initial=g.layout.scene.aspectmode;await Plotly.relayout(g,{'scene.aspectmode':'cube'});const cube=g.layout.scene.aspectmode;await Plotly.relayout(g,{'scene.aspectmode':'data'});return {traces:g.data.length,points:g._fullData.reduce((n,t)=>n+(t.x.length ?? (t.x.bdata ? atob(t.x.bdata).length / ({f8:8,f4:4,i1:1,i2:2,i4:4,u1:1,u2:2,u4:4}[t.x.dtype]||8) : 0)),0),initial,cube,final:g.layout.scene.aspectmode,coordinates_unchanged:before===JSON.stringify(g.data.map(t=>[t.x,t.y,t.z])),canvas:document.querySelectorAll('canvas').length};}''')
 info['page_errors']=errs;info['webgl_context_available']=page.evaluate('''() => {let c=document.createElement('canvas');return !!(c.getContext('webgl2')||c.getContext('webgl'));}''');info['fallback_decoded']=page.evaluate('''() => [...document.images].some(i=>i.complete&&i.naturalWidth>0)''');info['data_and_layout_pass']=info['traces']==5 and info['points']==25 and info['cube']=='cube' and info['final']=='data' and info['coordinates_unchanged'] and not errs;info['pass']=info['data_and_layout_pass'] and info['webgl_context_available'] and info['fallback_decoded'];results['independent_widget']=info
 page.screenshot(path=str(Q/'widget_offline.png'));page.close();browser.close()
(O/'browser_checks.json').write_text(json.dumps(results,indent=2));print(json.dumps(results,indent=2))
