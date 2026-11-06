"""Protect semantic Params migration: caller data and native values stay intact."""
import ast,unittest
from migrate_params_examples import python,destination
class MigrationTests(unittest.TestCase):
 def test_nested_and_js_bindings(self):
  source="import plotengine as pe\nchart=pe.Lines(data=d,x='x',y='y',title=pe.title(text='Revenue',textStyle=pe.textStyle(fontSize=24)),tooltip=pe.tooltip(formatter=pe.JS('function(p){return p.name;}')))\n"
  migrated,count=python(source)
  self.assertGreater(count,0)
  self.assertIn('TitleParams=pe.TitleParams',migrated)
  self.assertIn('TextStyleParams=pe.TextStyleParams',migrated)
  self.assertIn('formatterJS=pe.JS',migrated)
  self.assertEqual(python(migrated),(migrated,0))
 def test_ordinary_and_scientific_roles(self):
  source="chart=pe.Forest(data=d,label='study',estimate='estimate',lower='lower',upper='upper',title='Supplied intervals')\n"
  self.assertEqual(python(source),(source,0))
 def test_data_literals_unchanged(self):
  source="import plotengine as pe\ndata={'x':[1.0000000000000002,-0.0], 'title':['a','b']}\nchart=pe.Lines(data=data,x='x',y='x',lineStyle=pe.lineStyle(width=2))\n"
  migrated,_=python(source)
  self.assertEqual(ast.dump(ast.parse(source).body[1]),ast.dump(ast.parse(migrated).body[1]))
 def test_root_typography_moves_but_gauge_native_context_does_not(self):
  source="chart=pe.Lines(data=d,x='x',y='y',title=pe.title(fontSize=24))\n"
  result,_=python(source)
  self.assertIn('TextStyleParams=pe.TextStyleParams(fontSize=24)',result)
  source="config=pe.SeriesParams(type='gauge',TitleParams=pe.TitleParams(fontSize=24))\n"
  self.assertEqual(python(source),(source,0))
 def test_local_helpers_are_not_exported_constructors(self):
  source="def options(chart): return chart.option\nvalue=options(chart)\n"
  self.assertEqual(python(source),(source,0))
 def test_ambiguous_fields_do_not_guess(self):
  with self.assertRaises(ValueError):destination('Lines','absent','ordinary')
if __name__=='__main__':unittest.main()
