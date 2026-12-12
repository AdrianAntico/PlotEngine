"""Verify public-API example migration without hiding authored-value changes.
This is an AST correspondence proof, not native/browser rendering evidence.
"""
import ast,json,argparse,hashlib
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
INTERFACE=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text())['public_api']['interface']
REVERSE={n[0].upper()+n[1:]+'Params':n for n in INTERFACE['constructors']}
class Canonical(ast.NodeTransformer):
 def visit_Attribute(self,node):
  node=self.generic_visit(node)
  if isinstance(node.value,ast.Name) and node.value.id in ('pe','plotengine'):node.attr=REVERSE.get(node.attr,node.attr)
  return node
 def visit_Call(self,node):
  # Inspect the public name before constructor normalization.
  func=node.func.attr if isinstance(node.func,ast.Attribute) else node.func.id if isinstance(node.func,ast.Name) else None
  native=REVERSE.get(func,func)
  fields=INTERFACE['constructors'].get(native,INTERFACE['operations'].get(native,{}))
  node=self.generic_visit(node)
  for kw in node.keywords:
   if kw.arg in fields:kw.arg=fields[kw.arg]['native']
   if native in INTERFACE['operations'] and kw.arg=='title' and isinstance(kw.value,ast.Constant) and isinstance(kw.value.value,str):
    f=ast.Attribute(ast.Name('pe',ast.Load()),'title',ast.Load())
    kw.value=ast.Call(f,[],[ast.keyword('text',kw.value)])
  return node
def canonical(text):
 from root_title_typography import migrate
 text,_=migrate(text)
 return ast.dump(Canonical().visit(ast.parse(text)),include_attributes=False)
def verify(before):
 manifest=json.loads((ROOT/'inst/examples/plotengine/readme/MANIFEST.json').read_text());rows=[]
 for item in manifest['examples']:
  if item['language']!='python':continue
  after=ROOT/item['source'];prior=before/after.name
  before_ast=canonical(prior.read_text(encoding='utf-8'));after_ast=canonical(after.read_text(encoding='utf-8'));equal=before_ast==after_ast
  rows.append({'source':item['source'],'authored_ast_equal_after_native_name_normalization':equal,'prior_native_ast_sha256':hashlib.sha256(before_ast.encode()).hexdigest(),'current_native_ast_sha256':hashlib.sha256(after_ast.encode()).hexdigest()})
 return rows
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--before',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args();rows=verify(a.before);a.output.write_text(json.dumps(rows,indent=2)+'\n');print('AST equivalent',sum(x['authored_ast_equal_after_native_name_normalization'] for x in rows),'of',len(rows));raise SystemExit(any(not x['authored_ast_equal_after_native_name_normalization'] for x in rows))
