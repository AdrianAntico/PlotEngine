"""Documentation drift check; does not claim browser qualification."""
from pathlib import Path
import ast,hashlib,json,re
here=Path(__file__).resolve().parent;root=here.parents[2]
cases=json.loads((here/'cases.json').read_text())['cases'];assert len({x['id'] for x in cases})==len(cases)
errors=[]
for c in cases:
 if c['python']:
  try:ast.parse(c['python'])
  except SyntaxError as e:errors.append(str(e))
 for lang in ['python','r']:
  if c[lang] and not(root/'man/figures/product-gallery'/f"{lang}-{c['id']}.png").is_file():errors.append('Missing render: '+lang+' '+c['id'])
for name in ['README.md','GALLERY.md','THEMES.md','inst/examples/product-gallery/README.md']:
 text=(root/name).read_text(encoding='utf-8')
 for link in re.findall(r'!?\[[^\]]*\]\(([^)]+)\)',text):
  if '://' in link or link.startswith('#'):continue
  target=(root/name).parent/link.split('#')[0]
  if not target.exists():errors.append('Broken local documentation link: '+str(target))
for f in ['run.py','worlds.py']:ast.parse((here/f).read_text())
for name,digest in json.loads((here/'documentation-hashes.json').read_text()).items():
 raw=(root/name).read_bytes()
 if Path(name).suffix.lower() in ('.md','.json','.py','.r','.csv'):raw=raw.replace(b'\r\n',b'\n')
 if hashlib.sha256(raw).hexdigest()!=digest:errors.append('Documentation drift: '+name)
assert not errors,'\n'.join(errors)
print(json.dumps({'status':'PASS','python_cards':sum(bool(c['python']) for c in cases),'r_cards':sum(bool(c['r']) for c in cases),'scope':'Source examples, local links and exact documented artifact bindings; browser tests are separate.'}))
