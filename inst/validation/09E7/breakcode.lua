function Code(el)
  if FORMAT ~= 'latex' then return nil end
  local map = {['\\']='\\textbackslash{}',['{']='\\{',['}']='\\}',['%']='\\%',['$']='\\$',['#']='\\#',['&']='\\&',['_']='\\_',['^']='\\textasciicircum{}',['~']='\\textasciitilde{}',['<']='\\textless{}',['>']='\\textgreater{}'}
  local parts = {}
  for c in el.text:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
    table.insert(parts,map[c] or c)
    if c:match('[_,;%)%]%s=]') then table.insert(parts,'\\allowbreak{}') end
  end
  return pandoc.RawInline('latex','{\\small\\ttfamily '..table.concat(parts)..'}')
end
