import json,tempfile
from pathlib import Path
import polars as pl
import visualization_intelligence as vi

def test_intent_discovery_is_compact_actionable_and_caller_isolated():
    queries=["How should I visualize an evolving nonlinear optimization frontier?","How can I represent supplied uncertainty across competing scenarios?","How do I show changes in a relationship network over time?","How can I compare state transitions and holding times?","How can I create linked views of a scientific system?","How do I save reopen and modify the resulting experience?"]
    for q in queries:
        cards=vi.discover(q);assert cards and all(c['routes'] for c in cards)
        assert len(json.dumps(cards))<14000
    a=vi.discover("supplied uncertainty");a[0]['routes'].clear()
    assert vi.discover("supplied uncertainty")[0]['routes']
    assert vi.discover("zzzxqv",limit=1)==[]

def test_discovered_interval_spec_executes_with_external_data():
    cards=vi.discover("supplied uncertainty across scenarios",limit=1)
    route=next(r for r in cards[0]['routes'] if r['kind']=='shared_spec')
    s=route['spec'];mapping=s['mapping'];data=pl.DataFrame({mapping['label']:["A"],mapping['estimate']:[1.],mapping['lower']:[.8],mapping['upper']:[1.2]})
    chart=vi.from_spec(s,{s['data']:data});assert chart.option['series']

def test_generic_uncertainty_evolution_save_modify_and_exact_values():
    d=pl.DataFrame({'time':[7,7,0,0],'scenario':['base']*4,'id':['A','B','A','B'],'estimate':[1.0000000000000002,-0.,1.,2.],'lower':[.9,-1.,.8,1.8],'upper':[1.2,1.,1.2,2.2]})
    c=vi.Forest(d.head(2),'id','estimate','lower','upper')
    e=c.evolve(d,time='time',keys='id',scenario='scenario');assert e.inspect()['frames']==2
    assert e._frames['navigation']['time_labels']==['0','7']
    assert e._frames['frames'][1]['widget']['option']['series'][0]['data'][0][0]==1.0000000000000002
    assert not c._frames
    with tempfile.TemporaryDirectory() as tmp:
        p=e.save(Path(tmp)/'e.vi');restored=vi.open_chart(p)
        assert restored._frames==e._frames
        modified=restored.customize(title='Changed')
        assert modified._frames==restored._frames

def test_declared_scene_node_reference_uses_same_frame_lifecycle():
    nodes=pl.DataFrame({'time':[0,0,2,2],'id':['A','B','A','B'],'x':[0.,1.,0.,2.],'y':[0.,1.,0.,1.]})
    edges=pl.DataFrame({'source':['A'],'target':['B']})
    c=vi.Network(nodes.head(2),edges,x='x',y='y')
    e=c.evolve(nodes,time='time',keys='id')
    assert e.inspect()['frames']==2 and e._frames['frames'][1]['widget']['option']['series'][0]['data'][1]['x']==2.
    assert c._datasets['nodes'].height==2


def test_named_size_and_legend_survive_retained_lifecycle_and_native_overrides():
    d=pl.DataFrame({'x':[1.,2.],'y':[3.,4.]})
    c=vi.Points(d,'x','y',symbol_size=16,legend='bottom')
    assert c.option['series'][0]['symbolSize']==16
    assert c.option['legend']['bottom']==0 and c.option['legend']['show']
    assert c.customize(legend='none').option['legend']['show'] is False
    assert c.customize(legend='right').option['legend']['right']==0
    automatic=c.customize(legend='auto')
    fresh=vi.Points(d,'x','y',symbol_size=16).option['legend']
    assert automatic.option['legend']=={**fresh, 'orient':'horizontal', 'right':None}
    assert automatic.option['legend']['show'] is False
    assert automatic.option['series']==c.option['series']
    assert vi.Points(d,'x','y',legend='bottom',native={'legend':{'bottom':19}}).option['legend']['bottom']==19
    with tempfile.TemporaryDirectory() as tmp:
        restored=vi.open_chart(c.save(Path(tmp)/'points.vi'))
        changed=restored.update(d.with_columns(pl.col('y')+1))
        assert changed.option['series'][0]['symbolSize']==16
        assert changed.option['legend']['bottom']==0
    for settings in ({'symbol_size':-1},{'symbol_size':True},{'symbol_size':float('inf')},{'legend':'somewhere'}):
        try:vi.Points(d,'x','y',**settings)
        except vi.VIError:pass
        else:raise AssertionError(settings)


def test_named_tooltip_fields_use_native_dimensions_without_script_or_data_loss():
    d=pl.DataFrame({'x':[1.],'y':[2.],'lower':[-0.],'upper':[1.+2**-52],'unused':['secret']})
    c=vi.Points(d,'x','y',tooltip_fields=['lower','upper'])
    assert c.option['series'][0]['encode']['tooltip']==['lower','upper']
    assert 'unused' not in c.option['dataset'][0]['source']
    assert c.option['dataset'][0]['source']['upper']==[1.+2**-52]
    assert not c.option['tooltip'].get('formatter')
    with tempfile.TemporaryDirectory() as tmp:
        again=vi.open_chart(c.save(Path(tmp)/'fields.vi'))
        assert again.option==c.option
        updated=again.update(d.with_columns(pl.lit(3.).alias('y')))
        assert updated.option['series'][0]['encode']['tooltip']==['lower','upper']
    for fields in ('lower',[],[None]):
        try:vi.Points(d,'x','y',tooltip_fields=fields)
        except vi.VIError:pass
        else:raise AssertionError(fields)


def test_coordinated_display_update_uses_existing_retained_references():
    d=pl.DataFrame({'time':[0,0,2,2],'id':['A','B','A','B'],'x':[1.,2.,1.,2.],'y':[3.,4.,5.,6.]})
    original=d.clone()
    a=vi.Points(d.head(2),'x','y').evolve(d,time='time',keys='id')
    b=vi.Lines(d.head(2),'x','y').evolve(d,time='time',keys='id')
    board=vi.Display(a,b)
    changed=d.with_columns(pl.when((pl.col('time')==2)&(pl.col('id')=='B')).then(pl.lit(7.)).otherwise(pl.col('y')).alias('y'))
    edited=board.update(changed,title='Changed')
    assert all(c._frames['frames'][1]['widget']['option']['dataset'][0]['source']['y']==[5.,7.] for c in edited.charts)
    assert board.charts[0]._frames['frames'][1]['widget']['option']['dataset'][0]['source']['y']==[5.,6.]
    refs=list(board._datasets)
    one=board.update(data_refs={refs[0]:changed})
    assert one.charts[0]._frames['frames'][1]['widget']['option']['dataset'][0]['source']['y']==[5.,7.]
    assert one.charts[1]._frames['frames'][1]['widget']['option']['dataset'][0]['source']['y']==[5.,6.]
    with tempfile.TemporaryDirectory() as tmp:
        again=vi.open_chart(edited.save(Path(tmp)/'board.vi'))
        assert again.to_spec()==edited.to_spec()
        assert again.charts[0]._frames['frames'][1]['widget']['option']['dataset'][0]['source']['y']==[5.,7.]
        assert again.charts[0]._frames['frames'][1]['widget']['option']['title']['text']=='Changed'
        for i in range(3):
            again=vi.open_chart(again.save(Path(tmp)/('repeat'+str(i)+'.vi')))
            assert again.to_spec()==edited.to_spec()
    assert d.equals(original)
    try:board.update(data_refs={'unknown':d})
    except vi.VIError as e:assert str(e).startswith('VI_UPDATE:')
    else:raise AssertionError('unknown reference accepted')


def test_named_horizontal_axis_label_stays_inside_responsive_panels():
    d=pl.DataFrame({'x':[1.],'y':[2.]})
    c=vi.Points(d,'x','y',x_label='Resource units')
    assert c.option['xAxis']['nameLocation']=='middle' and c.option['xAxis']['nameGap']==32
    native=vi.Points(d,'x','y',x_label='Resource',native={'xAxis':{'nameLocation':'start','nameGap':17}})
    assert native.option['xAxis']['nameLocation']=='start' and native.option['xAxis']['nameGap']==17


def test_nested_discovery_results_cannot_rewrite_supported_interactions():
    q='supplied uncertainty across scenarios'
    cards=vi.discover(q)
    route=next(r for c in cards for r in c['routes'] if r['kind']=='shared_spec' and r['interactions'])
    before=list(route['interactions'])
    route['interactions'].append('caller-mutated-unsupported')
    route['spec']['mapping'].clear()
    fresh=vi.discover(q)
    again=next(r for c in fresh for r in c['routes'] if r['kind']=='shared_spec' and r['interactions'])
    assert again['interactions']==before and again['spec']['mapping']
    try:vi.discover(q,interactions=['caller-mutated-unsupported'])
    except vi.VIError as e:assert str(e).startswith('VI_DISCOVERY: unknown interaction')
    else:raise AssertionError('Caller altered the cached capability contract')

def test_executable_cards_do_not_accept_r_only_composition_children():
    from visualization_intelligence.discovery import _spec_arguments_fit
    invalid={'name':'vi_board','minimal_spec':vi.spec('board',children=[vi.spec('vi_contour_geometry','contours')])}
    assert not _spec_arguments_fit(invalid,vi.Display)
    valid={'name':'vi_board','minimal_spec':vi.spec('board',children=[vi.spec('Points','points',mapping={'XVar':'x','YVar':'y'})])}
    assert _spec_arguments_fit(valid,vi.Display)


def test_live_public_methods_are_discoverable_without_fake_constructors():
    assert vi.LiveSession.__name__=='LiveSession' and 'LiveSession' in dir(vi)
    rows=vi.capabilities('streaming')
    bindings=[b for row in rows for b in row['python_bindings']]
    names={b['python_qualified'] for b in bindings}
    assert {'Chart.serve','LiveSession.update','LiveSession.update_many','LiveSession.patch','LiveSession.dispatch_action'}<=names
    for row in rows:
        for binding in row['python_bindings']:
            target=vi
            for part in binding['python_qualified'].split('.'):target=getattr(target,part)
            assert callable(target)


def test_existing_timeline_discovery_exposes_callable_navigation_and_capture():
    from visualization_intelligence.discovery import _direct_exports
    exports=_direct_exports()
    for name in ['vi_step','vi_rewind','vi_snapshot','LiveSession.snapshot']:
        assert callable(exports[name])
    from importlib.resources import files
    catalog=json.loads(files('visualization_intelligence').joinpath('assets/capabilities.json').read_text())
    for row in catalog['capabilities']:
        if row['id'] in ['compose.timeline','interaction.frame_controls']:
            assert {'vi_step','vi_rewind','vi_snapshot'} <= set(row['api']['candidate_exports'])


def test_world_discovery_names_each_language_callable():
    rows=[row for row in vi.capabilities() if row['id']=='compose.timeline']
    assert len(rows)==1
    row=rows[0]
    assert 'World' not in row['api']['candidate_exports']
    assert 'vi_world' in row['api']['candidate_exports']
    assert 'vi_world' in row['discovery']['public_api']['r']
    assert 'World' in row['discovery']['public_api']['python']
    cards=vi.discover('world board of supplied charts', limit=3)
    hit=next(card for card in cards if card['id']=='compose.timeline')
    assert any(route['callable']=='World' for route in hit['routes'])
    assert all(route['callable']!='vi_world' for route in hit['routes'])
