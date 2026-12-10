from pathlib import Path
from playwright.sync_api import sync_playwright
import json,sys
f=Path(sys.argv[1]); out=Path(sys.argv[2]); result={}
with sync_playwright() as p:
 b=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox']); ctx=b.new_context(offline=True);page=ctx.new_page();errors=[];page.on('pageerror',lambda exc: errors.append(str(exc)));page.set_content(f.read_text(),wait_until='load');
 result['details_count']=page.locator('details').count(); result['math_count']=page.locator('math').count(); result['open_initial']=page.locator('details[open]').count(); first=page.locator('details').first; first.locator('summary').click();result['collapse_works']=first.get_attribute('open') is None;first.locator('summary').click();result['expand_works']=first.get_attribute('open') is not None; result['exercise_heading_count']=page.locator('h2[id^="v"]').count();result['page_errors']=errors;result['offline_load']=True; b.close()
assert result['details_count']==200 and result['exercise_heading_count']==200 and result['collapse_works'] and result['expand_works'] and not errors
out.write_text(json.dumps(result,indent=2));print(result)
