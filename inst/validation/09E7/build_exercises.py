from pathlib import Path
import re,csv,json,hashlib,subprocess,sys,collections,html,shutil
from bs4 import BeautifulSoup
P,D,W=map(Path,sys.argv[1:4]); D.mkdir(parents=True,exist_ok=True); W.mkdir(parents=True,exist_ok=True)
version='0.8.0.9026'
files=sorted((P/'vignettes').glob('v[0-9][0-9]-*.Rmd')); assert len(files)==40
exports=set(re.findall(r'^export\(([^)]+)\)',(P/'NAMESPACE').read_text(),re.M))
coverage=list(csv.DictReader((P/'inst/validation/editorial09BR11/api_coverage_R11.csv').open()))
old={(x['chapter'],int(x['number'])):x for x in csv.DictReader((P/'inst/validation/editorial09BR12/exercise_audit.csv').open())}
# Difficulty is an editorial recommendation, not an empirical measure. F=foundation, I=intermediate, A=advanced.
levels=['IIIAA','FFFAA','FFFAA','IIIII','IIIAA','IIIAA','IIIAA','IIIAA','FFIAA','IIIAA','FFIAA','IIIAA','FIIAA','FIIAA','IFIII','IIIAA','IIIAA','IIIAA','IIIAA','IIIAA','IIIIA','IIIIA','IIIAA','IIIAA','IIIAA','IIIAA','IIIAA','IIIII','IIIAA','IIIII','IIIII','IIIAA','IIIAA','IIIIA','IIIII','IIIII','IIIAA','FFIII','FIIII','IIIAA']; assert len(levels)==40
names={'F':'Foundation','I':'Intermediate','A':'Advanced'}
groups=[(0,0,'Integrated workflow'),(1,11,'Foundations, methods and teaching'),(12,17,'Data and experimental designs'),(18,22,'Dimensionality, inference and variables'),(23,26,'Bootstrap and uncertainty'),(27,31,'Clustering and validation'),(32,39,'Scientific graphics and applications')]
rows=[]; chapters=[]
for i,f in enumerate(files):
 raw=f.read_text(); title=re.search(r'^title:\s*["\']?(.*?)["\']?\s*$',raw,re.M)[1]; cid=f'v{i:02d}'; theme=next(g for a,b,g in groups if a<=i<=b)
 # Mask fences using equal-length whitespace; keeps source line offsets.
 clean=re.sub(r'^```[^\n]*\n.*?^```[ \t]*$',lambda m:re.sub(r'[^\n]',' ',m[0]),raw,flags=re.M|re.S)
 if i==0:
  m=re.search(r'^## Practice problems\s*\n(.*?)^## Solutions and checks\s*\n(.*?)(?=^# )',clean,re.M|re.S); assert m
  q=list(re.finditer(r'(?m)^(\d+)\.\s+(.*?)(?=^\d+\.\s|\Z)',m[1],re.S|re.M)); a=list(re.finditer(r'(?m)^(\d+)\.\s+(.*?)(?=^\d+\.\s|\Z)',m[2],re.S|re.M)); assert len(q)==len(a)==5
  pairs=[(int(x[1]),x[2].strip(),y[2].strip(),clean[:m.start(1)+x.start()].count('\n')+1,clean[:m.start(2)+y.start()].count('\n')+1) for x,y in zip(q,a)]
 else:
  pat=r'^\*\*Exercise\s+(\d+)[^\n]*?\*\*\s*(.*?)\n\s*\*\*Solution[^\n]*?\*\*\s*(.*?)(?=^\*\*Exercise\s+\d+|^#{1,6}\s|\Z)'
  pairs=[(int(m[1]),m[2].strip(),m[3].strip(),clean[:m.start()].count('\n')+1,clean[:m.start(3)].count('\n')+1) for m in re.finditer(pat,clean,re.M|re.S)]
 assert [p[0] for p in pairs]==list(range(1,6)),(f,pairs)
 primary=[r['function'] for r in coverage if r['primary_vignette']==cid]
 related=[r['function'] for r in coverage if cid in r['code_call_chapters'].split(';')]
 chapters.append(dict(chapter=cid,title=title,source=f.name,theme=theme,primary_functions=primary,chapter_functions=related,sha256=hashlib.sha256(f.read_bytes()).hexdigest()))
 for n,q,a,ql,al in pairs:
  prev=old[(cid,n)]; refs=sorted({x for x in exports if re.search(r'(?<![\w.])'+re.escape(x)+r'(?![\w.])',q+' '+a)})
  context=bool(re.search(r'\bG\d{2}\b|\bCase [A-C]\b|\bPart [IVX]+\b|teaching covariance|hand example|reference example|stream example|irregular.grid example|four.row (?:exact|teaching) example',q+' '+a,re.I))
  rows.append(dict(id=f'{cid.upper()}-{n:02d}',chapter=cid,number=n,theme=theme,difficulty=names[levels[i][n-1]],question=q,solution=a,source=f.name,question_line=ql,solution_line=al,context_required=context,explicit_functions=';'.join(refs),chapter_primary_functions=';'.join(primary),prior_R12_status=prev['independent_numeric_check'],question_matches_R12=q==prev['question'],solution_matches_R12=a==prev['solution'],runtime='not_run'))
assert len(rows)==200
with (D/'exercise_inventory_09E7.csv').open('w') as fh:w=csv.DictWriter(fh,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
(D/'chapter_inventory.json').write_text(json.dumps(chapters,indent=2))
# Create portable Markdown. Chapter sources are identified rather than linked outside standalone edition.
meta='''---
title: "pcaLab | 200 worked exercises"
subtitle: "Scientific companion to the 40 tutorials | 09E.7 | 0.8.0.9026"
lang: en
---

'''
intro='''# How to use this workbook

This English-language companion reproduces the five numbered exercises and their solutions from each of the forty current Rmd tutorials. It does not replace the surrounding derivations, data and code. Start with the question, attempt a solution, then compare the reasoning. Exercises that refer to a teaching case, dataset or earlier chapter section require the original context. The source filename and line numbers in the accompanying CSV identify the exact location; the complete source snapshot and offline documentation portal supply the context. The labels Foundation, Intermediate and Advanced are editorial study recommendations, not validated measures of difficulty. Chapter-level API suggestions are not necessarily required by every exercise. The R examples have not been run in this edition. Numerical spot checks are independent, not certification of the R engine.

'''
md=meta+intro+'# Thematic reading routes\n\n'
for a,b,g in groups:md+=f'- **{g}:** chapters '+', '.join(f'[v{i:02d}](#v{i:02d})' for i in range(a,b+1))+'.\n'
for c in chapters:
 cid=c['chapter']; md+=f'\n# {cid.upper()} | {c["title"]} {{#{cid}}}\n\n**Theme:** {c["theme"]}.\n\n'
 if c['primary_functions']:md+='**Primary API topics:** '+', '.join('`'+x+'`' for x in c['primary_functions'])+'.\n\n'
 else:md+='**API context:** consult the source chapter and the package reference manual.\n\n'
 for e in [r for r in rows if r['chapter']==cid]:
  md+=f'## {e["id"]} | {e["difficulty"]} {{#{e["id"].lower()}}}\n\n**Question.** {e["question"]}\n\n**Solution.** {e["solution"]}\n\n'
  if e['context_required']:md+='*Source context may be needed; consult the original chapter.*\n\n'
md+='\n# Source locator\n\nThe chapter identifiers match the original vignette filenames. The inventory CSV records the precise question and solution line numbers and the source hashes are in `chapter_inventory.json`.\n\n'
for c in chapters:md+=f'- [{c["chapter"]}](#{c["chapter"]}): {c["source"]}\n'
(D/'pcaLab_worked_exercises.md').write_text(md)
(W/'book.md').write_text(md)
css='''body{font:17px/1.65 Georgia,serif;color:#20303d;max-width:950px;margin:auto;padding:32px 30px}h1,h2,nav,header,.subtitle{font-family:system-ui,sans-serif}header{border-top:7px solid #163954;border-bottom:1px solid #afc4d0;padding:18px 0}h1{color:#163954;line-height:1.25;margin-top:2em}header h1{margin-top:0}h2{color:#266783;font-size:1.18rem;border-top:1px solid #d5e0e7;padding-top:12px}nav{background:#eef4f7;padding:14px 20px;border-radius:5px}a{color:#075e85}code{font-size:.88em;overflow-wrap:anywhere}math[display=block]{overflow:auto}details{border-left:3px solid #287998;padding:8px 16px;margin:12px 0 20px;background:#f6f8fa}summary{cursor:pointer;font-family:system-ui,sans-serif;font-weight:600;color:#205b76}p{overflow-wrap:break-word}@media print{details{background:white}body{padding:0}}'''
(W/'style.css').write_text(css)
def run(args,name):
 r=subprocess.run(args,cwd=W,capture_output=True,text=True);(W/name).write_text(r.stdout+r.stderr);assert r.returncode==0,(name,r.stdout[-5000:],r.stderr[-2000:]);return r
run(['pandoc','book.md','--standalone','--toc','--toc-depth=1','--mathml','--embed-resources','--css=style.css','-o','book.html'],'html.log')
soup=BeautifulSoup((W/'book.html').read_text(),'html.parser')
for p in soup.select('p'):
 strong=p.find('strong',recursive=False)
 if strong and strong.get_text()=='Solution.':
  detail=soup.new_tag('details',open=''); summary=soup.new_tag('summary');summary.string='Worked solution';detail.append(summary);p.insert_before(detail);detail.append(p.extract());strong.extract()
assert len(soup.select('details'))==200
(D/'pcaLab_worked_exercises.html').write_text(str(soup))
# PDF uses native mathematical typesetting, with continuous chapter flow.
latex=r'''\usepackage{fancyhdr}
\pagestyle{fancy}\fancyhf{}
\fancyhead[L]{\small\sffamily pcaLab | Worked exercises}
\fancyhead[R]{\small\sffamily 09E.7}
\fancyfoot[C]{\small\thepage}
\setlength{\headheight}{15pt}
\setlength{\emergencystretch}{3em}
\usepackage{sectsty}\definecolor{pcaBlue}{HTML}{163954}\allsectionsfont{\sffamily\color{pcaBlue}}
\raggedbottom
'''
(W/'header.tex').write_text(latex+'\n\\sloppy\n')
shutil.copy2(Path(__file__).with_name('breakcode.lua'),W/'breakcode.lua')
(W/'book_pdf.md').write_text(md.replace('# How to use this workbook', '\\clearpage\n\n# How to use this workbook',1))
run(['pandoc','book_pdf.md','--standalone','--toc','--toc-depth=1','--include-in-header=header.tex','--lua-filter=breakcode.lua','-V','documentclass=article','-V','papersize=a4','-V','geometry=top=24mm,bottom=23mm,left=21mm,right=21mm','-V','fontsize=11pt','-V','mainfont=DejaVu Serif','-V','sansfont=DejaVu Sans','-V','monofont=DejaVu Sans Mono','-V','colorlinks=true','-V','linkcolor=blue','-V','linestretch=1.04','-o','book.tex'],'pandoc_latex.log')
for j in range(2):run(['xelatex','-interaction=nonstopmode','-halt-on-error','book.tex'],f'latex{j}.log')
shutil.copy2(W/'book.pdf',D/'pcaLab_worked_exercises.pdf')
print('exercises',len(rows),'levels',collections.Counter(r['difficulty'] for r in rows),'context',sum(r['context_required'] for r in rows),'R12 question matches',sum(r['question_matches_R12'] for r in rows),'solution matches',sum(r['solution_matches_R12'] for r in rows),'math',len(soup.select('math')))
