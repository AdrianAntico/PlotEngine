"""Protect comprehensive original-to-current README teaching and correspondence."""
from pathlib import Path
import ast,json,re,unittest,collections,hashlib
from build_readme_m6 import render as generate_handbook
def render():
 return (ROOT/'docs-site/docs/handbook.md').read_text(encoding='utf-8')
from check_plotengine_docs import current_readme_api,check_readme_disclosures
ROOT=Path(__file__).resolve().parents[2];EX=ROOT/'inst/examples/plotengine/readme'
class RestorationTests(unittest.TestCase):
 def test_original_coverage(self):
  c=json.loads((EX/'COVERAGE.json').read_text(encoding='utf-8'));self.assertEqual(c['reference_commit'],'bb42b5f25b908d25706591798ade181985b570a1');self.assertEqual(len(c['examples']),266);self.assertEqual(len({(r['original_id'],r['language'])for r in c['examples']}),266)
 def test_original_prepared_tables(self):
  import hashlib
  for r in json.loads((EX/'COVERAGE.json').read_text(encoding='utf-8'))['examples']:
   if r['language']!='python':continue
   tables={n.targets[0].id:hashlib.sha256(ast.dump(n.value).encode()).hexdigest()for n in ast.parse((ROOT/r['source']).read_text(encoding='utf-8')).body if isinstance(n,ast.Assign)and isinstance(n.targets[0],ast.Name)and isinstance(n.value,ast.Call)and isinstance(n.value.func,ast.Attribute)and isinstance(n.value.func.value,ast.Name)and n.value.func.value.id=='pl'and n.value.func.attr=='DataFrame'}
   for name,value in r['prepared_table_literal_sha256'].items():self.assertEqual(tables.get(name),value,(r['original_id'],name))
 def test_comprehensive_not_thumbnail_index(self):
  t=render();self.assertGreater(len(t.splitlines()),8000);self.assertNotIn('/thumbs/',t);self.assertIn('man/figures/plotengine-architecture.png',t);self.assertGreater(t.count('!['),325);self.assertEqual(generate_handbook(),t)
 def test_current_programs_and_images(self):
  import hashlib
  m=json.loads((EX/'MANIFEST.json').read_text(encoding='utf-8'));self.assertEqual(len(m['examples']),344);self.assertEqual(sum(bool(r['artifact'])for r in m['examples']),326)
  for r in m['examples']:
   p=ROOT/r['source'];self.assertEqual(hashlib.sha256(p.read_bytes()).hexdigest(),r['source_sha256']);self.assertEqual(r['installed_returncode'],0)
   if r['artifact']:self.assertEqual(hashlib.sha256((ROOT/r['artifact']).read_bytes()).hexdigest(),r['artifact_sha256'])
 def test_no_retired_calls(self):
  for r in json.loads((EX/'MANIFEST.json').read_text(encoding='utf-8'))['examples']:
   text=(ROOT/r['source']).read_text(encoding='utf-8');self.assertNotRegex(text,r'\bvi_[a-z]+\s*\(|visualization_intelligence|\.customize\s*\(|\.save\s*\(|\.export\s*\(')
 def test_current_explanatory_content(self):
  current_readme_api(render())
  content=json.loads((EX/'CONTENT.json').read_text(encoding='utf-8'))
  for category in content['categories']:current_readme_api(' '.join(category[:3]))
  for family in content['families']:
   current_readme_api(family['blurb'])
   for example in family['examples']:
    current_readme_api(example['title']+' '+example.get('note',''))
  # Historical api labels stay in the original-source inventory, never teaching prose.
  self.assertTrue(any('vi_update' in e.get('api',[]) for f in content['families'] for e in f['examples']))
 def test_presentation_preserves_every_code_block_and_image(self):
  baseline=json.loads((ROOT/'dev/tools/readme-presentation-baseline.json').read_text(encoding='utf-8'));text=render()
  def digest(values):return hashlib.sha256(json.dumps(sorted(collections.Counter(values).items()),ensure_ascii=False).encode()).hexdigest()
  codes=[x.strip() for x in re.findall(r'^```[^\n]*\n.*?^```\s*$',text,re.M|re.S)]
  images=re.findall(r'!\[([^]\n]*)\]\(([^)\n]+)\)',text)
  self.assertEqual(len(codes),baseline['fenced_blocks']);proof=json.loads((EX/'DISPLAY-PARAMS-MIGRATION.json').read_text(encoding='utf-8'));self.assertEqual(proof['prior_presentation_code_sha256'],baseline['code_multiset_sha256']);migration=json.loads((EX/'CONFIGURATION-MIGRATION.json').read_text(encoding='utf-8'));self.assertEqual(migration['prior_presentation_code_sha256'],proof['current_presentation_code_sha256']);named=json.loads((EX/'BREAKPOINT-MIGRATION.json').read_text(encoding='utf-8'))
  self.assertEqual(named['previous'],migration['current_presentation_code_sha256'])
  typed=json.loads((EX/'COLLECTION-MIGRATION.json').read_bytes())
  self.assertEqual(typed['previous'],named['current'])
  short=json.loads((EX/'VECTOR-MIGRATION.json').read_bytes())
  self.assertEqual(short['previous'],typed['current'])
  self.assertEqual(set(short['programs']),set(typed['programs']))
  self.assertEqual(digest(codes),short['current'])
  self.assertEqual(len(typed['programs']),4)
  for path,(before,after,option) in typed['programs'].items():
   data=(ROOT/path).read_bytes()
   prior,now,serialized=short['programs'][path]
   self.assertEqual((prior,serialized),(after,option))
   self.assertEqual(hashlib.sha256(data).hexdigest(),now)
   # Reconstruct the prior singleton wrapper and authenticate all historical hashes.
   lines=data.decode().splitlines(True)
   i=next(j for j,s in enumerate(lines) if s.lstrip().startswith('SeriesParams'))
   pad='    ' if path.endswith('.py') else '  '
   prefix='pe.' if path.endswith('.py') else ''
   end=next(j for j in range(i+1,len(lines)) if lines[j].startswith(pad+')'))
   lines[i:end+1]=[lines[i].rstrip()+'ComponentsParams='+prefix+'ComponentsParams(\n',
                   pad*2+prefix+'SeriesParams(\n']+[pad+x for x in lines[i+1:end]]+[
                   pad*2+('),\n' if prefix else ')\n'),pad+')'+lines[end].lstrip()]
   data=''.join(lines).encode()
   self.assertEqual(hashlib.sha256(data).hexdigest(),after)
   original,n=re.subn(rb'(SeriesParams\s*=\s*)(?:pe\.)?SeriesParams\(ComponentsParams=((?:pe\.)?ComponentsParams\(.*?\n *)\)\)',rb'\1\2)',data,flags=re.S)
   self.assertEqual(n,1)
   if Path(path).stem=='gauge-advanced':original=original.replace(b'\n',b'\r\n')
   self.assertEqual(hashlib.sha256(original).hexdigest(),before,path)
  self.assertEqual(len(named['programs']),64)
  for path,(before,after) in named['programs'].items():
   data=(ROOT/path).read_bytes()
   self.assertEqual(hashlib.sha256(data).hexdigest(),after)
   original=re.sub(rb'(DisplayBreakpointParams\(\s*)max_width *= *(700L?,\s*)layout *= *',rb'\1\2',data)
   self.assertNotEqual(original,data)
   self.assertEqual(hashlib.sha256(original).hexdigest(),before)
  self.assertEqual(len(images),baseline['image_references']);self.assertEqual(digest(images),baseline['image_multiset_sha256'])
 def test_no_anonymous_configuration_returns(self):
  from check_configuration_consistency import inventory
  result=inventory();self.assertEqual(result['errors'],[]);self.assertEqual(result['native_constructors'],238);links = {f['parameter'] for f in result['fields'] if f['owner']=='Display' and f['parameter'].startswith('link_')}
  self.assertEqual(links, {'link_by', 'link_aggregate', 'link_selection', 'link_marks'})
  application_fields = [(f['owner'], f['parameter']) for f in result['fields']
                        if f['owner'] == 'ExportApplication' or (f['owner'], f['parameter']) == ('Mount', 'separate_readers')]
  self.assertCountEqual(application_fields, [('ExportApplication', name) for name in ('chart', 'path', 'template', 'overwrite')] + [('Mount', 'separate_readers')])
  additions=[f['parameter'] for f in result['fields']
             if (f['kind']=='collection' and f['owner']!='DataZoomParams')
             or (f['owner'],f['parameter'])==('ComponentsParams','items')]
  self.assertCountEqual(additions,['ComponentsParams']*66+['NamedComponentsParams']*11+['items'])
  self.assertEqual(len(result['fields']) - len(links) - len(application_fields) - len(additions), 11004)
  layout=[f for f in result['fields'] if f['owner']=='DataViewParams' and f['parameter']=='layout']
  self.assertEqual([f['native'] for f in layout],['layout'])
 def test_progressive_disclosure_and_visible_indexes(self):
  from build_readme_m6 import THEME_GROUPS,family_anchor
  text=render();stats=check_readme_disclosures(text);self.assertEqual(stats['maximum_depth'],3)
  self.assertGreater(stats['disclosures'],400)
  themes=json.loads((ROOT/'inst/designs/theme-catalog.json').read_text(encoding='utf-8'))
  names=[n for _,_,ns in THEME_GROUPS for n in ns];self.assertEqual(set(names),set(themes));self.assertEqual(len(names),32)
  for name in names:self.assertIn('['+name+'](#theme-'+name+')',text)
  content=json.loads((EX/'CONTENT.json').read_text(encoding='utf-8'))
  for family in content['families']:
   self.assertTrue(family['blurb'] in text,family['family'])
   for example in family['examples']:
    if example.get('note'):self.assertTrue(example['note'] in text,example['id'])
    self.assertIn('id="example-'+example['id']+'"',text)
  charts=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))['public_api']['charts']
  for name in charts:
   if not name.endswith('Layer'):self.assertIn('['+name+'](#'+family_anchor(name)+')',text)
 def test_purposeful_public_api_index(self):
  text=render().split('## Public API index',1)[1].split('## Limitations',1)[0]
  for label in ('Plot types','Layers and composition','Themes and visual customization','Typed configuration constructors','Advanced native construction','Updates, interaction, and persistence'):
   self.assertIn(label,text)
  self.assertGreaterEqual(text.count('<details>'),5)
  self.assertNotIn('`World / Evolution`',text)
 def test_authorized_api_migration_preserves_authored_native_values(self):
  proof=json.loads((EX/'API-MIGRATION.json').read_text(encoding='utf-8'))
  self.assertEqual(len(proof['programs']),344)
  for row in proof['programs']:
   self.assertTrue(row['authored_ast_equal_after_native_name_normalization'],row['source'])
   self.assertEqual(row['prior_native_ast_sha256'],row['current_native_ast_sha256'],row['source'])
   current=hashlib.sha256((ROOT/row['source']).read_bytes()).hexdigest()
   shortened=json.loads((EX/'VECTOR-MIGRATION.json').read_bytes())['programs']
   if row['source'] in shortened:
    before,after,_=shortened[row['source']]
    self.assertEqual(current,after)
    current=before
   collections_changed=json.loads((EX/'COLLECTION-MIGRATION.json').read_bytes())['programs']
   if row['source'] in collections_changed:
    before,after,_=collections_changed[row['source']]
    self.assertEqual(current,after)
    current=before
   widths=json.loads((EX/'BREAKPOINT-MIGRATION.json').read_text(encoding='utf-8'))['programs']
   if row['source'] in widths:
    before,after=widths[row['source']]
    self.assertEqual(current,after)
    current=before
   config_changes={r['source']:r for r in json.loads((EX/'CONFIGURATION-MIGRATION.json').read_text(encoding='utf-8'))['changes']}
   config_change=config_changes.get(row['source'])
   if config_change:
    self.assertEqual(current,config_change['after_sha256']);self.assertTrue(config_change['installed_execution']);current=config_change['before_sha256']
   formatted={r['source']:r for r in json.loads((EX/'FORMATTING.json').read_text(encoding='utf-8'))['programs']}
   self.assertEqual(len(formatted),344);fmt=formatted[row['source']]
   migration={r['source']:r for r in json.loads((EX/'DISPLAY-PARAMS-MIGRATION.json').read_text(encoding='utf-8'))['changes']}
   if row['source'] in migration:
    change=migration[row['source']];self.assertEqual(change['before_sha256'],fmt['after_sha256']);self.assertEqual(current,change['after_sha256']);self.assertTrue(change.get('normalized_ast_equal') or change.get('outside_display_expression_equal'))
   else:self.assertEqual(current,fmt['after_sha256'])
   followup=json.loads((EX/'VISUAL-CLOSURE-EXAMPLE-CHANGES.json').read_text(encoding='utf-8'))
   self.assertEqual(followup['historical_api_migration_sha256'],hashlib.sha256((EX/'API-MIGRATION.json').read_bytes()).hexdigest())
   changes={r['source']:r for r in followup['changes']};self.assertEqual(len(changes),6)
   if row['source'] in changes:
    change=changes[row['source']];self.assertEqual(change['prior_api_migration_sha256'],row['current_source_sha256']);self.assertTrue(change['reason']);self.assertEqual(fmt['before_sha256'],change['current_source_sha256'])
   else:self.assertEqual(fmt['before_sha256'],row['current_source_sha256'])
 def test_readable_sources_and_architecture(self):
  m=json.loads((EX/'MANIFEST.json').read_text(encoding='utf-8'))
  for row in m['examples']:
   code=(ROOT/row['source']).read_text(encoding='utf-8')
   self.assertLessEqual(max(map(len,code.splitlines())),88,row['source'])
   if row['language']=='r':
    self.assertIn('library(PlotEngine)',code)
    self.assertNotIn('PlotEngine::',code)
  import build_architecture_hero
  self.assertEqual((ROOT/'docs-site/source/docs/architecture/plotengine.svg').read_text(encoding='utf-8'),build_architecture_hero.render())
  self.assertTrue((ROOT/'man/figures/plotengine-architecture.png').is_file())
  self.assertIn('align="right"',render())
  self.assertLess(len(render().encode('utf-8')),500*1024,'GitHub truncates README content above 500 KiB')
  for code in re.findall(r'^```[^\n]*\n(.*?)^```',render(),re.M|re.S):
   self.assertLessEqual(max(map(len,code.splitlines()),default=0),96)
 def test_all_families_and_themes(self):
  records=json.loads((EX/'MANIFEST.json').read_text(encoding='utf-8'))['examples'];calls=set()
  for r in records:
   if r['language']=='python':calls|={n.func.attr for n in ast.walk(ast.parse((ROOT/r['source']).read_text(encoding='utf-8')))if isinstance(n,ast.Call)and isinstance(n.func,ast.Attribute)and isinstance(n.func.value,ast.Name)and n.func.value.id=='pe'}
  families={n for n in json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))['public_api']['charts']if not n.endswith('Layer')};self.assertEqual(len(families),33);self.assertTrue(families<=calls)
  themes=json.loads((ROOT/'inst/designs/theme-catalog.json').read_text(encoding='utf-8'));self.assertEqual(len(themes),32)
  for theme in themes:self.assertEqual(sum(r['id']=='theme-'+theme for r in records),2)
if __name__=='__main__':unittest.main()
