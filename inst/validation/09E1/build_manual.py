from pathlib import Path
import re,csv,json,html,hashlib,subprocess,sys,collections,functools,yaml
from bs4 import BeautifulSoup
P=Path(sys.argv[1]); O=Path(sys.argv[2]); O.mkdir(parents=True,exist_ok=True)
VERSION=re.search(r'^Version: (.+)$',(P/'DESCRIPTION').read_text(),re.M)[1]
exports=re.findall(r'^export\(([^)]+)\)',(P/'NAMESPACE').read_text(),re.M)
S3=re.findall(r'^S3method\(([^,]+),([^)]+)\)',(P/'NAMESPACE').read_text(),re.M)

def csvwrite(name,rows):
 rows=list(rows)
 with (O/name).open('w',newline='',encoding='utf-8') as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def readcsv(p):
 with p.open(encoding='utf-8-sig') as f:return list(csv.DictReader(f))
def brace(s,start):
 assert s[start]=='{'; depth=1;i=start+1
 while i<len(s):
  if s[i]=='\\' and i+1<len(s) and s[i+1] in '{}%\\':i+=2;continue
  if s[i]=='{':depth+=1
  elif s[i]=='}':
   depth-=1
   if depth==0:return s[start+1:i],i+1
  i+=1
 raise ValueError('unclosed '+s[start:start+100])
def sections(s):
 d=collections.defaultdict(list);i=0
 while i<len(s):
  if s[i]=='%':
   j=s.find('\n',i);i=len(s) if j<0 else j+1;continue
  m=re.match(r'\\([A-Za-z]+)\{',s[i:])
  if m:
   v,i=brace(s,i+len(m[0])-1);d[m[1]].append(v.strip('\n'));continue
  i+=1
 return d
# R lexical argument scanner. This is not an R parser.
tok=re.compile(r'#[^\n]*|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|`(?:\\.|[^`\\])*`|[A-Za-z_.][A-Za-z0-9_.]*|\s+|==|>=|<=|!=|<-|::|.',re.S)
def parts(s,start):
 stack=['('];a=start+1;args=[]
 for m in tok.finditer(s,start+1):
  t=m[0]
  if t in ('(','[','{'):stack.append(t)
  elif t in (')',']','}'):
   if not stack or stack[-1]!=dict(zip(')]}','([{'))[t]:return None
   stack.pop()
   if not stack:
    if s[a:m.start()].strip() or args:args.append(s[a:m.start()].strip())
    return args,m.end()
  elif t==',' and len(stack)==1:args.append(s[a:m.start()].strip());a=m.end()
 return None
def norm(s):return ''.join(m[0] for m in tok.finditer(s) if not m[0].isspace() and not m[0].startswith('#'))
def unesc(s):return re.sub(r'\\([%{}\\])',r'\1',s)
formal={}
for p in sorted((P/'R').glob('*.R')):
 s=p.read_text()
 for m in re.finditer(r'^([\w.]+)\s*<-\s*function\s*\(',s,re.M):
  if m[1] not in exports:continue
  a=parts(s,m.end()-1)
  if a:
   if m[1] in formal:raise ValueError('duplicate '+m[1])
   formal[m[1]]=(p.name,s[:m.start()].count('\n')+1,a[0])
# Return descriptions reviewed directly against corresponding bodies. The source
# roxygen blocks and Rd help are kept synchronized; executable code is unchanged.
returns={
'pca_teach_rotation':'An object of class pca_teaching. Its data list contains original coordinates, rotated coordinates, the rotation matrix, and the angle in degrees.',
'pca_teach_variance':'An object of class pca_teaching. Its data frame contains the candidate angles and the sample variances of their projections.',
'pca_teach_eigen':'An object of class pca_teaching. Its data list contains the covariance or correlation matrix, eigenvalues, eigenvectors, and norms of the eigen-equation residuals.',
'pca_teach_svd':'An object of class pca_teaching. Its data list contains U, D (singular values), V, and the corresponding PCA eigenvalues.',
'pca_teach_scores':'An object of class pca_teaching containing the fitted score matrix in its data field.',
'pca_teach_loadings':'An object of class pca_teaching. Its data list contains loadings, correlation loadings, contributions, and cos2 as stored in the supplied fit.',
'pca_teach_reconstruction':'An object of class pca_teaching. Its data frame contains the retained rank k and reconstruction RMSE in processed coordinates.',
'pca_teach_scaling':'An object of class pca_teaching. Its data list contains two-component covariance and correlation PCA fits.',
'pca_teach_ncomp':'An object of class pca_teaching containing the pca_ncomp result in its data field.',
'pca_teach_biplot':'An object of class pca_teaching. Its data list contains scores, loadings, and correlation loadings for the requested component indices.',
'pca_teach_app':'The result of shiny::runApp after launching the installed teaching application; the call runs the application until it stops.',
'pca_export_plot':'Invisibly returns the normalized path to the saved figure. File creation is a side effect of ggplot2::ggsave.',
'pca_theme_publication':'A ggplot2 theme object for use with ggplot2 graphics.',
'pca_tour':'A saved tour history when save_history is TRUE or type is history; an invisible normalized GIF path when gif_file is supplied; otherwise the result of tourr::animate_xy.',
'pca_tour_compare':'A list with pca_basis, local, guided, grand, and note, containing the reference PCA basis, three saved tour histories, and an interpretation note.',
'pca_incremental_init':'An object of class pca_incremental_state with zero observations, running means and cross-product accumulators, centering and scaling flags, and initially unset variable names.',
'pca_incremental_update':'The updated pca_incremental_state containing the accumulated observation count, mean and cross-products. Assign the returned object to retain the update.'}
changes=[]
for fn,desc in returns.items():
 p=P/'man'/f'{fn}.Rd';s=p.read_text();d=sections(s)
 if 'value' not in d:
  s=s.replace('\\description{','\\value{\n'+desc+'\n}\n\\description{',1);p.write_text(s)
  r=P/'R'/formal[fn][0]; rs=r.read_text();m=re.search(r'^'+re.escape(fn)+r'\s*<-\s*function\(',rs,re.M);assert m
  before=rs[:m.start()];idx=before.rfind("#' @examples\n");assert idx>=0 and all(x.startswith("#'") for x in before[idx:].splitlines());rs=rs[:idx]+"#' @return "+desc+'\n'+rs[idx:];r.write_text(rs)
  changes.append(dict(function=fn,file=p.name,change='Added explicit value section and matching roxygen @return',evidence=formal[fn][0],return_description=desc))
# refresh line positions after adding comments
for fn,(rf,_,a) in list(formal.items()):
 s=(P/'R'/rf).read_text();m=re.search(r'^'+re.escape(fn)+r'\s*<-\s*function\s*\(',s,re.M);formal[fn]=(rf,s[:m.start()].count('\n')+1,a)
coverage={x['function']:x for x in readcsv(P/'inst/validation/examples09C/cobertura_exemplos_09C.csv')}
links={x['function']:x for x in readcsv(P/'inst/validation/editorial09BR11/api_coverage_R11.csv')}
chapters={x.name[:3]:x.stem for x in (P/'vignettes').glob('v[0-9][0-9]-*.Rmd')}
# Map the existing pkgdown group organization, and explicitly expose omitted functions.
groups=collections.OrderedDict();assigned=set()
for g in yaml.safe_load((P/'_pkgdown.yml').read_text())['reference']:
 fns=[]
 for item in g['contents']:
  if item=='pcaLab-package':continue
  m=re.match(r'starts_with\("(.*?)"\)',item)
  for fn in ([x for x in exports if x.startswith(m[1])] if m else [item]):
   if fn in exports and fn not in assigned:fns.append(fn);assigned.add(fn)
 if fns:groups[g['title']]=fns
unassigned=[x for x in exports if x not in assigned]
if unassigned:groups['Experimental profiles and level comparison']=unassigned
bygroup={fn:g for g,fns in groups.items() for fn in fns}
E=html.escape
@functools.lru_cache(None)
def mathml(tex):
 out=subprocess.run(['pandoc','-f','markdown','-t','html','--mathml'],input='$'+tex+'$',text=True,capture_output=True,check=True)
 return out.stdout.strip().removeprefix('<p>').removesuffix('</p>')
def inline(s,htmlmode=True):
 out=[];i=0
 while i<len(s):
  m=re.match(r'\\(code|link|doi|eqn|method|dontrun)\{',s[i:])
  if m:
   key=m[1];v,j=brace(s,i+len(m[0])-1);i=j
   if key=='method':
    k,i=brace(s,i);t=v+'.'+k;out.append(E(t) if htmlmode else t)
   elif key=='code':out.append('<code>'+inline(v,True)+'</code>' if htmlmode else '`'+inline(v,False)+'`')
   elif key=='link':out.append(f'<a href="#{E(v)}">{E(v)}</a>' if htmlmode and v in exports else E(v) if htmlmode else v)
   elif key=='doi':out.append(f'<a href="https://doi.org/{E(v)}">{E(v)}</a>' if htmlmode else f'<https://doi.org/{v}>')
   elif key=='eqn':out.append(mathml(v) if htmlmode else '$'+v+'$')
   elif key=='dontrun':out.append(E(v) if htmlmode else v)
   continue
  if s[i]=='\\' and i+1<len(s) and s[i+1] in '{}%\\':i+=1
  out.append(E(s[i]) if htmlmode else s[i]);i+=1
 return ''.join(out)
def code(s):
 s=re.sub(r'\\method\{([^{}]+)\}\{([^{}]+)\}',r'\1.\2',s)
 # Do not imply that manual-only examples are runnable in batch.
 while '\\dontrun{' in s:
  m=s.index('\\dontrun{');v,j=brace(s,m+len('\\dontrun'));s=s[:m]+'\n# BEGIN manual-only (Rd dontrun)\n'+v.strip('\n')+'\n# END manual-only\n'+s[j:]
 return unesc(s).strip('\n')
def argitems(s):
 i=0;out=[]
 while True:
  m=re.search(r'\\item\{',s[i:])
  if not m:break
  a,i=brace(s,i+m.end()-1);b,i=brace(s,i);out.append((a,b))
 return out

def section(d,k):return d.get(k,[''])[0].strip()
rows=[];argrows=[];models={};allaliases={};s3rows=[]
for fn in exports:
 p=P/'man'/f'{fn}.Rd';d=sections(p.read_text());assert section(d,'name')==fn and fn in d['alias'];models[fn]=d
 for alias in d['alias']:allaliases[alias]=fn
 rf,ln,fs=formal[fn];u=section(d,'usage');m=re.search(r'\b'+re.escape(fn)+r'\s*\(',u);assert m
 us=parts(u,m.end()-1)[0];fa=[x.split('=',1)[0].strip() for x in fs];ua=[x.split('=',1)[0].strip() for x in us];items=argitems(section(d,'arguments'));argnames=[x.strip() for a,b in items for x in a.split(',')]
 ex=section(d,'examples');masked=''.join(' '*(len(m[0])) if m[0].startswith(('#','"',"'",'`')) else m[0] for m in tok.finditer(ex))
 calls=len(re.findall(r'(?<![\w.])'+re.escape(fn)+r'\s*\(',masked));c=coverage[fn];l=links[fn]
 rows.append(dict(function=fn,group=bygroup[fn],source=rf,line=ln,topic=p.name,signature_names_match=fa==ua,defaults_lexical_match=[norm(x) for x in fs]==[norm(x) for x in us],undocumented_arguments=';'.join(x for x in fa if x not in argnames),extra_documented_arguments=';'.join(x for x in argnames if x not in fa),value_documented=bool(section(d,'value')),examples_calls=calls,prior_09C_calls=c['after_calls'],optional_guards=c['optional_guards'],manual_interaction=c['manual_interaction'],primary_vignette=l['primary_vignette'],vignette_code_chapters=l['code_call_chapters'],runtime='not_run',source_signature=fn+'('+', '.join(fs)+')',manual_signature=fn+'('+', '.join(us)+')'))
 for a,b in items:argrows.append(dict(function=fn,argument=a,description_rd=b))
for generic,cl in S3:
 a=generic+'.'+cl;s3rows.append(dict(method=a,registered=True,alias_topic=allaliases.get(a,''),documentation='alias' if a in allaliases else 'no explicit Rd alias',runtime='not_run'))
# Standalone HTML, with a printable edition built from the same text.
css='''*{box-sizing:border-box}body{font-family:system-ui,-apple-system,Segoe UI,sans-serif;color:#243244;background:#f7f9fc;margin:0;line-height:1.58}main{max-width:1050px;margin:auto;background:white;padding:38px 52px 70px}header{border-bottom:3px solid #17756c;padding-bottom:20px}h1{font-size:2.4rem;line-height:1.15;margin:0 0 8px;color:#18354a}h2{font-size:1.55rem;color:#18354a;margin:0 0 8px;overflow-wrap:anywhere}h3{font-size:1.05rem;color:#17685d;margin:20px 0 5px}p{margin:5px 0 12px}a{color:#145e80;text-decoration:underline;text-underline-offset:2px}code,pre{font-family:Consolas,DejaVu Sans Mono,monospace;font-size:.9em}code{overflow-wrap:anywhere}pre{background:#f2f5f8;border-left:3px solid #90aab5;padding:12px;white-space:pre-wrap;overflow-wrap:anywhere;line-height:1.48;font-size:.81rem;margin:8px 0 12px}section.topic{border-top:1px solid #c5d3dc;padding:24px 0;margin-top:18px}table{border-collapse:collapse;width:100%;table-layout:fixed}th,td{vertical-align:top;text-align:left;padding:7px 9px;border-bottom:1px solid #dce3e8;overflow-wrap:anywhere}th{background:#eaf1f5;color:#243244}td:first-child,th:first-child{width:25%}.small{font-size:.86rem;color:#526476}.eyebrow{font-size:.82rem;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:#17685d}.notice{background:#edf5f5;padding:12px 16px;border-left:3px solid #17756c;margin:14px 0}.index-list{columns:2;column-gap:30px}.index-list li{break-inside:avoid;margin:4px 0}input{padding:12px;width:100%;font-size:1rem;border:1px solid #a4b4c2;border-radius:6px}nav{margin:16px 0}.group{font-weight:600}.toplink{float:right;font-size:.82rem}math{font-size:1.05em} @page{size:A4;margin:17mm 16mm 17mm 16mm} @media print{body,main{background:white}main{max-width:none;padding:0}header{margin-bottom:12pt}h1{font-size:26pt}h2{font-size:17pt;break-after:avoid}h3{font-size:11pt;break-after:avoid}p,td,th,li{font-size:9.5pt;line-height:1.42}pre{font-size:8.2pt;line-height:1.4;break-inside:auto}section.topic{break-before:auto;margin:15pt 0 0;padding:10pt 0 0;border-top:1px solid #c5d3dc}section.topic .eyebrow{break-after:avoid}section.topic h2+ p{break-after:avoid}tr{break-inside:avoid}.noprint{display:none!important}.index-list{columns:2}a{color:#145e80}header .notice{break-inside:avoid}} @media(max-width:650px){main{padding:20px}.index-list{columns:1}}'''
intro=f'''<header id="top"><div class="eyebrow">API reference · Development edition</div><h1>pcaLab reference manual</h1><p>Version {VERSION} | 117 public functions | 14 registered S3 methods</p><div class="notice"><strong>Validation status:</strong> This offline reading edition is generated from the package's Rd documentation and a static source inventory. Examples have not been executed in R. It is not the native R-generated reference manual. The 09E.2 stage audits contrast between examples, optional branches and manual-only actions.</div><p>Load the installed package with <code>library(pcaLab)</code>. For native help, use <code>help("pca_fit", package="pcaLab")</code>. Arguments, defaults and descriptions below follow the help source; optional engines require their respective packages.</p></header>'''
index=['<nav><h2>Contents</h2><p class="noprint">Search by function or title.</p><input class="noprint" id="search" placeholder="Find a function, e.g. bootstrap" aria-label="Search functions">']
for g,fns in groups.items():
 index.append('<h3>'+E(g)+'</h3><ul class="index-list">')
 for fn in fns:index.append(f'<li><a href="#{fn}">{fn}</a></li>')
 index.append('</ul>')
index.append('<p><a href="#s3">Registered S3 methods</a></p></nav>')
body=[intro,''.join(index)]
md=[f'# pcaLab reference manual\n\nDevelopment edition {VERSION}. Static reading edition; examples not executed.\n']
for g,fns in groups.items():
 md.append('\n## '+g+'\n')
 for fn in fns:
  d=models[fn];r=next(x for x in rows if x['function']==fn);title=section(d,'title');
  body.append(f'<section class="topic" id="{fn}"><a class="toplink noprint" href="#top">Contents ↑</a><div class="eyebrow">{E(g)}</div><h2>{fn}</h2><p><strong>{inline(title)}</strong></p><p class="small">Source: R/{E(r["source"])}:{r["line"]} · Help: man/{fn}.Rd · Primary vignette: {E(chapters.get(r["primary_vignette"],r["primary_vignette"]))}</p>')
  md.append(f'\n### {fn}\n\n{inline(title,False)}\n\nSource: `R/{r["source"]}:{r["line"]}`. Primary vignette: `{chapters.get(r["primary_vignette"],r["primary_vignette"])}`.\n')
  for k,label in [('description','Description'),('usage','Usage'),('arguments','Arguments'),('details','Details'),('value','Returns'),('note','Note'),('references','References'),('seealso','See also'),('examples','Examples')]:
   s=section(d,k)
   if not s:continue
   body.append(f'<h3>{label}</h3>');md.append(f'\n**{label}**\n')
   if k in ('usage','examples'):
    if k=='examples':
     msg=f'{r["examples_calls"]} lexical calls in this topic. Not executed; optional conditions and manual-only markers retained.';body.append(f'<p class="small">{E(msg)}</p>');md.append(msg+'\n')
    x=code(s);body.append('<pre>'+E(x)+'</pre>');md.append('\n```r\n'+x+'\n```\n')
   elif k=='arguments':
    body.append('<table><thead><tr><th>Argument</th><th>Description</th></tr></thead><tbody>')
    for a,b in argitems(s):
     body.append(f'<tr><td><code>{E(a)}</code></td><td>{inline(b)}</td></tr>');md.append(f'- `{a}`: {inline(b,False)}\n')
    body.append('</tbody></table>')
   else:body.append('<p>'+inline(s).replace('\n\n','</p><p>')+'</p>');md.append(inline(s,False)+'\n')
  if r['optional_guards']:body.append('<p class="small">Optional example guards (09C inventory): '+E(r['optional_guards'])+'</p>')
  if r['manual_interaction']!='no':body.append('<p class="small">Manual interaction: '+E(r['manual_interaction'])+'</p>')
  body.append('</section>')
body.append('<section class="topic" id="s3"><h2>Registered S3 methods</h2><p>Registration inventory from NAMESPACE. Methods without explicit aliases are listed as such; this table does not imply individual help pages or runtime validation.</p><table><thead><tr><th>Method</th><th>Help topic</th></tr></thead><tbody>')
md.append('\n## Registered S3 methods\n')
for x in s3rows:
 a=x['method'];f=x['alias_topic'];body.append(f'<tr><td><code>{E(a)}</code></td><td>'+ (f'<a href="#{f}">{f}</a>' if f else 'No explicit Rd alias')+'</td></tr>');md.append(f'- `{a}`: {f or "No explicit Rd alias"}\n')
body.append('</tbody></table></section>')
script='''<script>document.getElementById('search').addEventListener('input',function(){let q=this.value.toLowerCase().trim();document.querySelectorAll('nav li').forEach(li=>{let a=li.querySelector('a'), t=document.querySelector(a.getAttribute('href'));li.hidden=!!q&&!((a.textContent+' '+(t?t.querySelector('p').textContent:'')).toLowerCase().includes(q))})});</script>'''
text='<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>pcaLab reference manual '+VERSION+'</title><style>'+css+'</style></head><body><main>'+''.join(body)+'</main>'+script+'</body></html>'
(O/'pcaLab_reference_manual.html').write_text(text,encoding='utf-8');(O/'pcaLab_reference_manual.md').write_text('\n'.join(md),encoding='utf-8')
csvwrite('manual_inventory.csv',rows);csvwrite('argument_inventory.csv',argrows);csvwrite('s3_inventory.csv',s3rows)
if changes:csvwrite('return_documentation_changes.csv',changes)
issues=[]
for r in rows:
 for flag,condition in [('signature names mismatch',not r['signature_names_match']),('lexical default difference',not r['defaults_lexical_match']),('undocumented argument',bool(r['undocumented_arguments'])),('extra argument (may belong to S3 method)',bool(r['extra_documented_arguments'])),('fewer than three lexical calls',r['examples_calls']<3),('example count differs from 09C',r['examples_calls']!=int(r['prior_09C_calls']))]:
  if condition:issues.append(dict(function=r['function'],issue=flag,details=(r['source_signature']+' vs '+r['manual_signature'] if 'signature' in flag or 'default' in flag else r['undocumented_arguments'] or r['extra_documented_arguments'] or str(r['examples_calls'])),disposition='review in 09E.2 or 10A; no automatic semantic correction'))
for x in s3rows:
 if not x['alias_topic']:issues.append(dict(function=x['method'],issue='S3 registration without explicit Rd alias',details='Registered; no explicit alias',disposition='review S3 help in 09E.2/10A'))
for fn in unassigned:issues.append(dict(function=fn,issue='Missing from explicit pkgdown reference groups',details='Added to offline manual',disposition='09E.5 update native pkgdown config'))
if issues:csvwrite('manual_review_flags.csv',issues)
soup=BeautifulSoup(text,'html.parser');ids=[x['id'] for x in soup.find_all(id=True)];broken=[a['href'] for a in soup.select('a[href^="#"]') if a['href'][1:] not in ids]
audit=dict(version=VERSION,public_functions=len(exports),rd_topics=len(models),s3_methods=len(S3),explicit_s3_aliases=sum(bool(x['alias_topic']) for x in s3rows),return_sections=sum(x['value_documented'] for x in rows),added_return_sections=len(changes),signature_names_match=sum(x['signature_names_match'] for x in rows),lexical_defaults_match=sum(x['defaults_lexical_match'] for x in rows),undocumented_argument_topics=sum(bool(x['undocumented_arguments']) for x in rows),argument_entries=len(argrows),example_calls=sum(x['examples_calls'] for x in rows),topics_three_lexical_calls=sum(x['examples_calls']>=3 for x in rows),example_count_discrepancies=sum(x['examples_calls']!=int(x['prior_09C_calls']) for x in rows),mathml_elements=len(soup.find_all('math')),html_topics=len(soup.select('section.topic')),broken_internal_links=broken,duplicate_ids=[x for x,n in collections.Counter(ids).items() if n>1],pkgdown_unassigned=unassigned,review_flags=len(issues),runtime='not_run')
(O/'audit.json').write_text(json.dumps(audit,indent=2),encoding='utf-8');print(json.dumps(audit,indent=2))
