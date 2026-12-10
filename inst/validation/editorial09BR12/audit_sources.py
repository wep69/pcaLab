from pathlib import Path
import re,csv,json,sys,hashlib,collections,xml.etree.ElementTree as ET
P=Path(sys.argv[1]); O=Path(sys.argv[2]); V=P/'vignettes'
def save(name,rows,fields=None):
 rows=list(rows); fields=fields or list(rows[0]);
 with (O/name).open('w',newline='',encoding='utf-8') as f:
  w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(rows)
# Lexical scanner, not an R parser: recognizes quoted strings/comments and nesting.
tok=re.compile(r'#[^\n]*|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|`(?:\\.|[^`\\])*`|[A-Za-z_.][A-Za-z0-9_.]*|\s+|==|>=|<=|!=|<-|=>|::|.',re.S)
def parts(s,start):
 stack=['(']; args=[]; a=start+1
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
exports=re.findall(r'^export\(([^)]+)\)',(P/'NAMESPACE').read_text(),re.M)
formal={}; sigs=[]
for f in sorted((P/'R').glob('*.R')):
 s=f.read_text()
 for m in re.finditer(r'^([\w.]+)\s*<-\s*function\s*\(',s,re.M):
  name=m[1]
  if name not in exports:continue
  z=parts(s,m.end()-1)
  if z:
   args=[x.split('=',1)[0].strip() for x in z[0]]; formal[name]=args
   sigs.append(dict(function=name,file=f.name,line=s[:m.start()].count('\n')+1,formals=';'.join(args)))
save('api_signatures.csv',sigs)
pat=re.compile(r'^```(?:\{r[^\n]*\}|r)\s*\n(.*?)^```[ \t]*$',re.M|re.S)
calls=[]; problems=[]; chapters=[]; math=[]; figures=[]; unknown=[]
for f in sorted(V.glob('v[0-9][0-9]-*.Rmd')):
 s=f.read_text(); blocks=list(pat.finditer(s)); id=f.name[:3]
 clean=pat.sub('',s)
 for j,b in enumerate(blocks,1):
  code=b[1]; masked=''.join((' '*(len(m[0])-m[0].count('\n'))+'\n'*m[0].count('\n')) if m[0].startswith(('#','"',"'",'`')) else m[0] for m in tok.finditer(code))
  for m in re.finditer(r'(?<![\w.])(pca_[\w.]+)\s*\(',masked):
   name=m[1]; ln=s[:b.start(1)].count('\n')+code[:m.start()].count('\n')+1
   if name not in formal:
    unknown.append(dict(chapter=id,line=ln,function=name));continue
   z=parts(code,m.end()-1)
   if not z:continue
   args=z[0]; fs=formal[name]; named=[]; pos=0; issues=[]
   for a in args:
    ma=re.match(r'^([\w.]+)\s*=(?!=)',a)
    if ma:named.append(ma[1])
    else:pos+=1
   matched=[]
   for n in named:
    if n in fs:matched.append(n)
    elif '...' not in fs:
     prefix=[x for x in fs if x.startswith(n)]
     if len(prefix)==1:matched+=prefix;issues.append('partial argument '+n)
     else:issues.append('unknown or ambiguous argument '+n)
   if len(set(matched))!=len(matched):issues.append('duplicate named argument')
   if '...' not in fs and pos>len(fs)-len(set(matched)):issues.append('too many positional arguments')
   row=dict(chapter=id,file=f.name,line=ln,block=j,function=name,named=';'.join(named),positional=pos,screen='; '.join(issues) or 'no obvious mismatch',call=code[m.start():z[1]].replace('\n',' ')[:800]);calls.append(row)
   if issues:problems.append(row)
 for m in re.finditer(r'\$\$(.*?)\$\$|(?<!\$)\$([^\n$]+)\$(?!\$)',clean,re.S):
  expr=(m[1] or m[2]).strip();math.append(dict(chapter=id,expression=expr,kind='display' if m[1] is not None else 'inline'))
 for m in re.finditer(r'!\[([^\n]*?)\]\(([^\n)]+)\)',s):
  p=V/m[2]; valid=False
  if p.is_file():
   try: ET.parse(p);valid=True
   except ET.ParseError:pass
  figures.append(dict(chapter=id,file=m[2],valid_svg=valid,sha256=hashlib.sha256(p.read_bytes()).hexdigest() if p.is_file() else '',caption=m[1]))
 chapters.append(dict(chapter=id,file=f.name,R_blocks=len(blocks),math_spans=sum(x['chapter']==id for x in math),figure_links=sum(x['chapter']==id for x in figures),call_flags=sum(x['chapter']==id for x in problems),unknown_calls=sum(x['chapter']==id for x in unknown),runtime='not_run'))
save('call_audit.csv',calls);save('call_flags.csv',problems,list(calls[0]));save('unknown_calls.csv',unknown,['chapter','line','function']);save('math_inventory.csv',math);save('figure_audit.csv',figures);save('chapter_audit.csv',chapters)
print(json.dumps(dict(exports=len(exports),signatures=len(formal),calls=len(calls),flags=len(problems),unknown=len(unknown),math=len(math),figures=len(figures),chapters=len(chapters))))
