import unittest
from check_plotengine_docs import text_integrity,anchors,check_documents,current_readme_api
class Integrity(unittest.TestCase):
 def test_refuses_known_corruption(self):
  for text in ['\u00c3\u0192\u00e2\u20ac\u0161\u00c3\u201a\u00c2\u00b7','\ufffd']:
   with self.assertRaises(ValueError):text_integrity(text)
 def test_preserves_scientific_unicode(self):text_integrity('\u03b1 = 1; \u0394x = 0.1; 95% supplied mass')
 def test_explicit_and_duplicate_anchors(self):
  self.assertTrue({'surface-views','a','a-1'}<=anchors('<a id="surface-views"></a>\n## A\n## A'))
 def test_refuses_retired_usage_in_prose_and_code(self):
  for phrase in ['Use vi_path_3d.', 'chart.update replaces data.', 'LiveSession.select sends keys.',
                 'live.relayout changes placement.', 'Use design="studio".',
                 'spec and NativeChart record the construction.',
                 'NativeChart and NativeChart build the chart.']:
   for text in [phrase, '```python\n'+phrase+'\n```']:
    with self.assertRaises(ValueError):current_readme_api(text)
 def test_accepts_replacement_api(self):
  current_readme_api('R supports Update(chart, session=session). Use Update(chart, data=revised), Theme("nocturne"), and NativeChart.\n```r\nPoints3D(data, theme="editorial")\n```')
 def test_current_documents(self):check_documents()
if __name__=='__main__':unittest.main()
