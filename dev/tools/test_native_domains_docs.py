import hashlib,subprocess,json,unittest,ast,re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
class NativeDomainDocumentation(unittest.TestCase):
 def test_all_types_have_paired_executed_programs_and_native_images(self):
  catalog=json.loads((ROOT/'inst/examples/plotengine/domains/CAPABILITIES.json').read_text(encoding='utf-8'))
  evidence=json.loads((ROOT/'dev/fixtures/native-domains.json').read_text(encoding='utf-8'))
  self.assertEqual(len(catalog['types']),17);self.assertEqual(len(evidence['records']),34)
  for row in evidence['records']:
   with self.subTest(name=row['name'],language=row['language']):
    updates=json.loads((ROOT/'docs-site/native-revisions.json').read_text(encoding='utf-8'))
    for field in ('source','image'):
     path=row[field]; expected=row[field+'_sha256']
     if path in updates:
      historical=subprocess.check_output(['git','show',updates[path]['original']+':'+path],cwd=ROOT)
      self.assertEqual(hashlib.sha256(historical).hexdigest(),expected)
      expected=updates[path]['sha256']
     self.assertEqual(hashlib.sha256((ROOT/path).read_bytes()).hexdigest(),expected)
    self.assertTrue(row['installed_execution']);self.assertTrue(row['save_open']);self.assertTrue(row['exact_native_bits_on_resize']);self.assertTrue(row['stable_engine_on_resize'])
    if row['name']=='FlowGL':self.assertGreater(row['native_particle']['elapsed'],0)
    else:self.assertEqual(row['native_stage'],'render_finished')
 def test_gallery_exposes_each_constructor_and_preserves_old_inventory(self):
  catalog=json.loads((ROOT/'inst/examples/plotengine/domains/CAPABILITIES.json').read_text(encoding='utf-8'))
  text=(ROOT/'docs-site/docs/handbook.md').read_text(encoding='utf-8');guide=(ROOT/'docs-site/source/docs/NATIVE-DOMAINS.md').read_text(encoding='utf-8')
  for row in catalog['types']:
   from build_domain_gallery import DISPLAY
   label=DISPLAY.get(row['name'],row['name'])
   self.assertIn('alt="'+label+' installed native preview"',text)
   self.assertIn('## '+label+'\n',guide)
   for lang in ['python','r']:self.assertTrue((ROOT/row[lang]).exists())
  old=json.loads((ROOT/'inst/examples/plotengine/readme/MANIFEST.json').read_text(encoding='utf-8'))
  self.assertEqual(len(old['examples']),344)
  self.assertEqual(sum(bool(r.get('artifact')) for r in old['examples']),326)
  self.assertLess(len(text.encode()),500*1024)
 def test_progressive_disclosure_and_code_integrity(self):
  from check_plotengine_docs import text_integrity
  for rel in ['README.md','docs-site/docs/handbook.md','docs-site/source/GALLERY.md','docs-site/source/docs/NATIVE-DOMAINS.md']:
   text=(ROOT/rel).read_text(encoding='utf-8');text_integrity(text)
   self.assertEqual(text.count('<details>'),text.count('</details>'))
   self.assertEqual(text.count('<summary>'),text.count('</summary>'))
  for f in (ROOT/'inst/examples/plotengine/domains').glob('*.py'):ast.parse(f.read_text(encoding='utf-8'))
if __name__=='__main__':unittest.main()
