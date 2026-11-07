import hashlib,json,unittest,ast,re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
class NativeDomainDocumentation(unittest.TestCase):
 def test_all_types_have_paired_executed_programs_and_native_images(self):
  catalog=json.loads((ROOT/'inst/examples/plotengine/domains/CAPABILITIES.json').read_text(encoding='utf-8'))
  evidence=json.loads((ROOT/'validation/native-domains/EXAMPLES.json').read_text(encoding='utf-8'))
  self.assertEqual(len(catalog['types']),17);self.assertEqual(len(evidence['records']),34)
  for row in evidence['records']:
   with self.subTest(name=row['name'],language=row['language']):
    self.assertEqual(hashlib.sha256((ROOT/row['source']).read_bytes()).hexdigest(),row['source_sha256'])
    self.assertEqual(hashlib.sha256((ROOT/row['image']).read_bytes()).hexdigest(),row['image_sha256'])
    self.assertTrue(row['installed_execution']);self.assertTrue(row['save_open']);self.assertTrue(row['exact_native_bits_on_resize']);self.assertTrue(row['stable_engine_on_resize'])
    if row['name']=='FlowGL':self.assertGreater(row['native_particle']['elapsed'],0)
    else:self.assertEqual(row['native_stage'],'render_finished')
 def test_gallery_exposes_each_constructor_and_preserves_old_inventory(self):
  catalog=json.loads((ROOT/'inst/examples/plotengine/domains/CAPABILITIES.json').read_text(encoding='utf-8'))
  text=(ROOT/'README.md').read_text(encoding='utf-8');guide=(ROOT/'docs/NATIVE-DOMAINS.md').read_text(encoding='utf-8')
  for row in catalog['types']:
   self.assertIn('alt="'+row['name']+' installed native preview"',text)
   self.assertIn('## '+row['name']+'\n',guide)
   for lang in ['python','r']:self.assertTrue((ROOT/row[lang]).exists())
  old=json.loads((ROOT/'inst/examples/plotengine/readme/MANIFEST.json').read_text(encoding='utf-8'))
  self.assertEqual(len(old['examples']),344)
  self.assertEqual(sum(bool(r.get('artifact')) for r in old['examples']),326)
  self.assertLess(len(text.encode()),500*1024)
 def test_progressive_disclosure_and_code_integrity(self):
  from check_plotengine_docs import text_integrity
  for rel in ['README.md','GALLERY.md','docs/NATIVE-DOMAINS.md']:
   text=(ROOT/rel).read_text(encoding='utf-8');text_integrity(text)
   self.assertEqual(text.count('<details>'),text.count('</details>'))
   self.assertEqual(text.count('<summary>'),text.count('</summary>'))
  for f in (ROOT/'inst/examples/plotengine/domains').glob('*.py'):ast.parse(f.read_text(encoding='utf-8'))
if __name__=='__main__':unittest.main()
