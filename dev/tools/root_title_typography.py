"""One-time root-title shorthand migration, never a runtime compatibility layer."""
import ast,copy,json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
SCHEMA=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))
FLAT=set(SCHEMA['nodes']['TitleTextStyleOption']['keys'])-set(SCHEMA['nodes']['TitleOption']['keys'])
ROOTS=set(SCHEMA['public_api']['interface']['operations'])|{'option','OptionParams','options','OptionsParams','baseOption','BaseOptionParams'}
def called(call):
 if isinstance(call,ast.Call):
  f=call.func
  if isinstance(f,ast.Attribute) and isinstance(f.value,ast.Name) and f.value.id in ('pe','plotengine'):return f.attr
 return None
def migrate(text):
 tree=ast.parse(text);parents={child:parent for parent in ast.walk(tree) for child in ast.iter_child_nodes(parent)};starts=[0]
 for line in text.splitlines(keepends=True):starts.append(starts[-1]+len(line))
 edits=[]
 for node in ast.walk(tree):
  name=called(node)
  if name not in ('title','TitleParams'):continue
  parent=parents.get(node)
  while parent is not None and not isinstance(parent,ast.Call):parent=parents.get(parent)
  if called(parent) not in ROOTS:continue
  aliases=[k for k in node.keywords if k.arg in FLAT]
  if not aliases:continue
  kept=[k for k in node.keywords if k not in aliases];field='textStyle' if name=='title' else 'TextStyleParams'
  nested=next((k for k in kept if k.arg==field),None)
  if nested:
   if not isinstance(nested.value,ast.Call):raise ValueError('Cannot merge opaque title typography')
   if set(k.arg for k in aliases)&set(k.arg for k in nested.value.keywords):raise ValueError('Conflicting title typography')
   nested=copy.deepcopy(nested);nested.value.keywords+=copy.deepcopy(aliases)
   kept=[nested if k.arg==field else k for k in kept]
  else:
   f=ast.Attribute(copy.deepcopy(node.func.value),field,ast.Load())
   kept.append(ast.keyword(field,ast.Call(f,[],copy.deepcopy(aliases))))
  new=copy.deepcopy(node);new.keywords=kept
  start=starts[node.lineno-1]+node.col_offset;end=starts[node.end_lineno-1]+node.end_col_offset
  edits.append((start,end,ast.unparse(new)))
 for start,end,value in sorted(edits,reverse=True):text=text[:start]+value+text[end:]
 return text,len(edits)
