"""One-time semantic migration of maintained examples to the Params contract.
Edits only called constructor identifiers and their named arguments. Data literals,
comments, formatting and native values are not rewritten. R uses R's parse tree;
Python uses Python's AST. Ambiguous bindings fail instead of guessing.
"""
import ast,json,re,subprocess,argparse
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
SCHEMA=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text())
INTERFACE=SCHEMA['public_api']['interface']
CONFIG=INTERFACE['constructors'];OPS=INTERFACE['operations']
PUBLIC={n[0].upper()+n[1:]+'Params':n for n in CONFIG}
def fields(name):return CONFIG.get(name,OPS.get(name))
def destination(name,key,kind):
 spec=fields(name)
 if spec is None:return key
 if key in spec and (spec[key]['kind']==kind or spec[key]['kind']=='model' or (spec[key]['kind']=='title' and kind=='ordinary') or key.endswith(('Params','JS'))):return key
 options=[(k,v) for k,v in spec.items() if v['native']==key]
 if not options:raise ValueError(f'{name}.{key}: absent from new contract')
 chosen=[k for k,v in options if v['kind']==kind]
 if not chosen and kind=='ordinary':chosen=[k for k,v in options if v['kind']=='model']
 if not chosen and len(options)==1:chosen=[options[0][0]]
 if len(chosen)!=1:raise ValueError(f'{name}.{key}: ambiguous {kind}: {options}')
 return chosen[0]
def offsets(text):
 starts=[0]
 for line in text.splitlines(keepends=True):starts.append(starts[-1]+len(line))
 return starts
def apply(text,edits):
 for start,end,value in sorted(set(edits),reverse=True):text=text[:start]+value+text[end:]
 return text
def python(text,preserve_invalid=False):
 from root_title_typography import migrate as migrate_typography
 text,typography_edits=migrate_typography(text)
 tree=ast.parse(text);starts=offsets(text);edits=[];variables={}
 aliases={'pe','plotengine'}|{a.asname or a.name for n in ast.walk(tree) if isinstance(n,ast.Import) for a in n.names if a.name=='plotengine'}
 imported={a.asname or a.name:a.name for n in ast.walk(tree) if isinstance(n,ast.ImportFrom) and n.module in ('plotengine','plotengine.styles','plotengine.api') for a in n.names}
 def name(call):
  f=call.func
  return f.attr if isinstance(f,ast.Attribute) and isinstance(f.value,ast.Name) and f.value.id in aliases else (imported.get(f.id) if isinstance(f,ast.Name) else None)
 def kind(value):
  if isinstance(value,ast.Call):
   n=name(value)
   if n in CONFIG or n in PUBLIC:return 'params'
   if n=='JS':return 'js'
   if n in ('perTarget','scalar') and value.args:return kind(value.args[0])
  if isinstance(value,ast.Name):return variables.get(value.id,'ordinary')
  if isinstance(value,(ast.List,ast.Tuple,ast.Dict)):
   values=value.values if isinstance(value,ast.Dict) else value.elts
   ks={kind(x) for x in values if x is not None}
   if 'js' in ks:return 'js'
   if 'params' in ks:return 'params'
  return 'ordinary'
 for node in ast.walk(tree):
  if isinstance(node,ast.Assign):
   for target in node.targets:
    if isinstance(target,ast.Name):variables[target.id]=kind(node.value)
 for node in ast.walk(tree):
  if not isinstance(node,ast.Call):continue
  n=name(node)
  already=n in PUBLIC
  if already:n=PUBLIC[n]
  if fields(n) is None:continue
  if n in CONFIG and not already:
   f=node.func;end=starts[f.end_lineno-1]+f.end_col_offset
   edits.append((end-len(n),end,n[0].upper()+n[1:]+'Params'))
  for kw in node.keywords:
   if kw.arg is None:
    if preserve_invalid:continue
    raise ValueError('Opaque kwargs in example')
   try:new=destination(n,kw.arg,kind(kw.value))
   except ValueError:
    if not preserve_invalid:raise
    new=kw.arg
   if new!=kw.arg:
    start=starts[kw.lineno-1]+kw.col_offset;edits.append((start,start+len(kw.arg),new))
 for node in ast.walk(tree):
  if isinstance(node,ast.Attribute) and isinstance(node.value,ast.Name) and node.value.id in aliases and node.attr in CONFIG:
   end=starts[node.end_lineno-1]+node.end_col_offset
   edits.append((end-len(node.attr),end,node.attr[0].upper()+node.attr[1:]+'Params'))
 result=apply(text,edits);ast.parse(result);return result,len(set(edits))+typography_edits
def rlang(text,rows,preserve_invalid=False):
 starts=offsets(text);byid={x['id']:x for x in rows};children={};edits=[];variables={}
 for row in rows:children.setdefault(row['parent'],[]).append(row)
 for values in children.values():values.sort(key=lambda x:(x['line1'],x['col1'],x['id']))
 def leaves(node):
  return [node] if node['terminal'] else [leaf for c in children.get(node['id'],[]) for leaf in leaves(c)]
 def callname(node):
  cs=children.get(node['id'],[])
  if not any(c['text']=='(' for c in cs):return None,None
  first=next((c for c in cs if c['token']=='expr'),None)
  if first is None:return None,None
  ls=leaves(first);funcs=[x for x in ls if x['token']=='SYMBOL_FUNCTION_CALL']
  if not funcs:return None,None
  # Only unqualified functions or PlotEngine namespace calls.
  if any(x['token'] in ('NS_GET','NS_GET_INT') for x in ls) and not any(x['text']=='PlotEngine' for x in ls):return None,None
  return funcs[-1]['text'],funcs[-1]
 def kind(node):
  n,_=callname(node)
  if n in CONFIG or n in PUBLIC:return 'params'
  if n=='JS':return 'js'
  ls=leaves(node)
  if len(ls)==1 and ls[0]['token']=='SYMBOL':return variables.get(ls[0]['text'],'ordinary')
  if n in ('list','c','perTarget','scalar'):
   ks={kind(c) for c in children.get(node['id'],[]) if c['token']=='expr' and c!=children[node['id']][0]}
   if 'js' in ks:return 'js'
   if 'params' in ks:return 'params'
  return 'ordinary'
 for node in rows:
  cs=children.get(node['id'],[])
  if any(c['token']=='LEFT_ASSIGN' for c in cs):
   exprs=[c for c in cs if c['token']=='expr']
   if len(exprs)==2:
    ls=leaves(exprs[0])
    if len(ls)==1 and ls[0]['token']=='SYMBOL':variables[ls[0]['text']]=kind(exprs[1])
 for node in rows:
  n,token=callname(node)
  already=n in PUBLIC
  if already:n=PUBLIC[n]
  if fields(n) is None:continue
  if n in CONFIG and not already:
   start=starts[token['line1']-1]+token['col1']-1;edits.append((start,start+len(token['text']),n[0].upper()+n[1:]+'Params'))
  cs=children.get(node['id'],[])
  for index,c in enumerate(cs):
   if c['token']!='SYMBOL_SUB':continue
   value=next((x for x in cs[index+1:] if x['token']=='expr'),None)
   try:new=destination(n,c['text'],kind(value) if value else 'ordinary')
   except ValueError:
    if not preserve_invalid:raise
    new=c['text']
   if new!=c['text']:
    start=starts[c['line1']-1]+c['col1']-1;edits.append((start,start+len(c['text']),new))
 return apply(text,edits),len(edits)
def main(evidence,example=None,recursive=False,skip_readme=False):
 example=(example or ROOT/'inst/examples/plotengine/readme').resolve();evidence.mkdir(parents=True,exist_ok=True)
 files=sorted(example.rglob('*.py') if recursive else example.glob('*.py'))+sorted(example.rglob('*.R') if recursive else example.glob('*.R'))
 if skip_readme:files=[p for p in files if 'readme' not in p.relative_to(example).parts]
 before=evidence/'examples-before-params';before.mkdir(exist_ok=True)
 for path in files:
  saved=before/path.relative_to(example);saved.parent.mkdir(parents=True,exist_ok=True)
  if not saved.exists():saved.write_bytes(path.read_bytes())
 script=evidence/'parse-example-r.R';parsed=evidence/'example-r-parse.json'
 script.write_text('library(jsonlite)\na<-commandArgs(TRUE)\nbase<-normalizePath(a[[1]],winslash="/")\nf<-list.files(base,pattern="[.]R$",full.names=TRUE,recursive=TRUE)\nout<-setNames(lapply(f,function(p){v<-getParseData(parse(p,keep.source=TRUE));v$text<-as.character(v$text);v}),substring(f,nchar(base)+2L))\nwrite_json(out,a[[2]],auto_unbox=TRUE,pretty=FALSE)\n',encoding='ascii')
 subprocess.run(['C:/Program Files/R/R-4.5.2/bin/Rscript.exe',str(script),str(example),str(parsed)],check=True)
 rdata=json.loads(parsed.read_text());report=[]
 for path in files:
  text=path.read_text(encoding='utf-8-sig')
  result,count=python(text) if path.suffix=='.py' else rlang(text,rdata[path.relative_to(example).as_posix()])
  path.write_text(result,encoding='utf-8',newline='\n');report.append({'file':path.relative_to(example).as_posix(),'binding_edits':count})
 subprocess.run(['C:/Program Files/R/R-4.5.2/bin/Rscript.exe',str(ROOT/'dev/tools/migrate_root_title_typography.R'),str(example),str(ROOT/'inst/schema/echarts-option-6.1.0.json'),str(evidence/'R-ROOT-TYPOGRAPHY-MIGRATION.json')],check=True)
 (evidence/'EXAMPLE-PARAMS-MIGRATION.json').write_text(json.dumps(report,indent=2)+'\n')
 print(json.dumps({'programs':len(report),'changed':sum(x['binding_edits']>0 for x in report),'binding_edits':sum(x['binding_edits'] for x in report)}))
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--evidence',type=Path,required=True);p.add_argument('--root',type=Path);p.add_argument('--recursive',action='store_true');p.add_argument('--skip-readme',action='store_true');a=p.parse_args();main(a.evidence,a.root,a.recursive,a.skip_readme)
