import unittest
from check_plotengine_docs import text_integrity,anchors,check_documents
class Integrity(unittest.TestCase):
 def test_refuses_known_corruption(self):
  for text in ['\u00c3\u0192\u00e2\u20ac\u0161\u00c3\u201a\u00c2\u00b7','\ufffd']:
   with self.assertRaises(ValueError):text_integrity(text)
 def test_preserves_scientific_unicode(self):text_integrity('\u03b1 = 1; \u0394x = 0.1; 95% supplied mass')
 def test_explicit_and_duplicate_anchors(self):
  self.assertTrue({'surface-views','a','a-1'}<=anchors('<a id="surface-views"></a>\n## A\n## A'))
 def test_current_documents(self):check_documents()
if __name__=='__main__':unittest.main()
