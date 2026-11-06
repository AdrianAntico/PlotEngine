import hashlib
import json
from pathlib import Path
import struct
import polars as pl
import pytest
import plotengine as pe


def fixture():
 return (pl.DataFrame({'id':['a','b'],'label':['Input','Output'],'group':['child',None],'x':[-0.,1.0000000000000002],'y':[0.,2.],'width':[.5,.5],'height':[.25,.25]}),pl.DataFrame({'id':['edge'],'source':['a'],'target':['b']}),pl.DataFrame({'id':['root','child'],'parent':[None,'root']}),pl.DataFrame({'id':['note'],'text':['Supplied geometry'],'x':[1.0000000000000002],'y':[-0.]}))


def test_scene_groups_annotations_retain_exact_values_and_lifecycle(tmp_path):
 nodes,edges,groups,notes=fixture()
 chart=pe.Scene(nodes,edges,groups=groups,annotations=notes,layout='supplied')
 option=pe.PlotOption(chart);series={s['id']:s for s in option['series']}
 assert set(series)=={'vi-scene-groups','vi-scene-edges','vi-scene-nodes','vi-scene-notes'}
 actual=series['vi-scene-nodes']['data']
 assert [n['viKey'] for n in actual]==['node:a','node:b']
 assert actual[0]['viGroup']=='group:child'
 assert [g['viKey'] for g in series['vi-scene-groups']['data']]==['group:root','group:child']
 for i in range(2):
  for j,k in enumerate(('x','y','width','height')):assert struct.pack('>d',actual[i]['value'][j])==struct.pack('>d',nodes[k][i])
 note=series['vi-scene-notes']['data'][0]
 assert struct.pack('>d',note['value'][1])==struct.pack('>d',-0.)
 changed=pe.Update(chart,TitleParams=pe.TitleParams(text='Scene updated'))
 assert pe.PlotOption(changed)['series']==option['series']
 file=tmp_path/'scene.json';pe.Save(changed,file);opened=pe.Open(file)
 assert pe.PlotOption(opened)==pe.PlotOption(changed)
 assert {k:v.to_dicts() for k,v in opened._datasets.items()}=={k:v.to_dicts() for k,v in chart._datasets.items()}
 assert [p['name'] for p in opened._controls['registerSeries']]==['vi.scene.node','vi.scene.edge','vi.scene.group','vi.scene.note']


def test_scene_layered_geometry_is_deterministic_and_source_is_not_rewritten():
 nodes,edges,groups,notes=fixture();nodes=nodes.drop('x','y')
 a=pe.Scene(nodes,edges,groups=groups,annotations=notes,layout='layered')
 b=pe.Scene(nodes,edges,groups=groups,annotations=notes,layout='layered')
 assert pe.PlotOption(a)==pe.PlotOption(b)
 assert a._datasets['nodes'].equals(nodes)
 assert 'x' not in a._datasets['nodes'].columns


@pytest.mark.parametrize('bad,match',[
 ({'id':['root'],'parent':['missing']},'unknown group parent'),
 ({'id':['root','child'],'parent':['child','root']},'cycle'),
 ({'id':['root','root']},'distinct'),
 ({'id':['root'],'x':[0.]},'box needs'),
 ({'id':['root'],'pad':[-1.]},'nonnegative')])
def test_scene_refuses_invalid_group_structure(bad,match):
 nodes,edges,_,notes=fixture()
 with pytest.raises(ValueError,match=match):pe.Scene(nodes,edges,groups=pl.DataFrame(bad),annotations=notes)


def test_registered_painters_are_byte_identical_to_existing_r_engine():
 root=Path(__file__).resolve().parents[2];s=(root/'R/scene.R').read_text(encoding='utf-8')
 part=s[s.index('.vi_scene_painters <-'):s.index('.vi_scene_layout_mode <-')]
 asset=json.loads((root/'python/src/plotengine/assets/scene-painters.json').read_text())
 assert asset['source_sha256']==hashlib.sha256(part.encode()).hexdigest()
 import re
 painters=re.findall(r'name = "([^"]+)",\s*render = \.vi_js\(\s*("(?:[^"\\]|\\.)*")',part)
 assert asset['painters']==[{'name':n,'render':json.loads(code)} for n,code in painters]


def test_default_scene_is_supplied_or_layered_and_network_stays_native_graph(tmp_path):
 nodes,edges,_,_=fixture()
 c=pe.Scene(nodes,edges)
 assert {s['type'] for s in pe.PlotOption(c)['series']}=={'custom'}
 assert any(s['id']=='vi-scene-groups' for s in pe.PlotOption(c)['series'])
 for layout in (None,'force','circular'):
  c=pe.Network(nodes,edges,**({'layout':layout} if layout else {}))
  assert c._recipe['family']=='Network'
  assert pe.PlotOption(c)['series'][0]['type']=='graph'
  path=tmp_path/('network-'+str(layout)+'.json');pe.Save(c,path)
  assert pe.PlotOption(pe.Open(path))==pe.PlotOption(c)
 c=pe.Scene(nodes,edges,layout='force');assert pe.PlotOption(c)['series'][0]['type']=='graph'


def test_scene_signature_teaches_supported_placement_modes():
 import inspect,typing
 signature=typing.get_type_hints(pe.Scene)
 assert set(typing.get_args(typing.get_args(signature['layout'])[0]))=={'supplied','layered','none','force','circular'}
 assert 'groups' in inspect.signature(pe.Scene).parameters and 'annotations' in inspect.signature(pe.Scene).parameters
