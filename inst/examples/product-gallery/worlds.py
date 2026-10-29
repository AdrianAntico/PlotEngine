"""Build all three source-bound scientific worlds using installed VI."""
from pathlib import Path
import importlib.util,sys,json
import visualization_intelligence as vi
def load(name,path):
 s=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def build():
 here=Path(__file__).parent;source=here.parent/'spectacular-worlds'
 guided=load('vi_guided_example',source/'guided.py').build(source,here/'decision-frontiers.json')
 phase=load('vi_callout_example',source/'callouts.py').build(source)
 return vi.Tabs(phase,guided.charts[1],guided.charts[2],titles=['Fourier motion','Probability evolution','Decision branches'],height=720,label='Explore supplied mathematics')
if __name__=='__main__':
 out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False);world=build();world.save(out/'worlds.vi');world.export(out/'worlds.html')
 reopened=vi.open_chart(out/'worlds.vi')
 for ref in world.data_refs:assert reopened.data(ref).equals(world.data(ref))
 edited=reopened.edit_view((0,0,0),title='An editable supplied coefficient')
 edited.save(out/'edited.vi');edited.export(out/'edited.html')
 (out/'RECEIPT.json').write_text(json.dumps(dict(retained_tables=len(world.data_refs),tables_equal=True,editing='Only the first nested chart title changes; existing public lifecycle.',scope='Shift/location/traversal are NOT calendar time. Assumed mass is NOT confidence. Decision uncertainty UNAVAILABLE.'),indent=2))
 print(out/'worlds.html')
