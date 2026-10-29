"""Prospective native-event attribution checks; actual ECharts is checked separately."""
import json
import shutil
import subprocess
from importlib.resources import files
import pytest

PROGRAM = r"""
const vm=require('node:vm'),fs=require('node:fs'),input=JSON.parse(fs.readFileSync(0,'utf8'));
const charts=[],els=[],widgets=[],pending=[];
for(let i=0;i<2;i++){
 const el={id:'c'+i,nodeType:1,getAttribute:k=>k==='data-vi-render'?'ready':null,addEventListener(){}};
 const handlers=new Set();
 const c={id:'engine'+i,getDom:()=>el,isDisposed:()=>false,on:(n,f)=>handlers.add(f),off:(n,f)=>handlers.delete(f),finish:()=>[...handlers].forEach(f=>f()),getOption:()=>({}),getModel:()=>({getSeries:()=>[]})};
 const widget={getChart:()=>c,takeInitialPaint:()=>({chart:c,finished:input.mode!=='pending'})};el.__viInstance=widget;els.push(el);charts.push(c);widgets.push(widget);
}
const root={VIPlayer:{state:()=>({playing:false}),pause(){},play(){},has:()=>false},VISelection:{read:()=>({keys:[],active:[],latent:[]}),targets:()=>charts,select(){charts.forEach((c,i)=>{if(input.mode==='failure'&&i===1)throw Error('native action failed');if(input.mode==='delayed')pending.push(c);else c.finish();});}},setTimeout(){},clearTimeout(){}};
const context={window:root,document:{getElementById:id=>els.find(e=>e.id===id),addEventListener(){}},WeakMap,Map,Set,JSON,Object,Array,Number,Error};
vm.runInNewContext(input.source,context);const vi=root.VisualizationIntelligence;
els.forEach(el=>vi.attach(el,{},{}));
let result={initial:els.map(el=>vi.state(el))};
if(input.mode==='pending'){
 vi.pause(els[0]);result.paused=vi.state(els[0]);charts[0].finish();result.finished=vi.state(els[0]);
}else if(input.mode==='control'){
 vi.play(els[0]);vi.pause(els[0]);result.paused=vi.state(els[0]);
}else{
 try{vi.select(els[0],input.mode==='malformed'?[42]:['supplied-A'],{replace:true});}catch(e){result.error=e.message;}
 result.applied=els.map(el=>vi.state(el));pending.forEach(c=>c.finish());result.finished=els.map(el=>vi.state(el));
}
process.stdout.write(JSON.stringify(result));
"""


def probe(mode):
    node=shutil.which('node')
    if not node:pytest.skip('Node required for native-event attribution unit checks')
    source=files('visualization_intelligence').joinpath('assets/vi-live.js').read_text()
    return json.loads(subprocess.check_output([node,'-e',PROGRAM],input=json.dumps(dict(mode=mode,source=source)).encode()))


def test_control_only_preserves_real_paint_and_revision():
    r=probe('control')
    assert r['paused']['revision']==r['initial'][0]['revision']
    assert r['paused']['stage']=='render_finished'


def test_pause_does_not_manufacture_pending_native_paint():
    r=probe('pending')
    assert r['paused']['stage']=='model_applied'
    assert r['finished']['stage']=='render_finished'
    assert r['finished']['revision']==r['paused']['revision']


@pytest.mark.parametrize('mode',['sync','delayed'])
def test_linked_selection_attributes_each_real_native_event(mode):
    r=probe(mode)
    assert all(x['revision']==1 for x in r['finished'])
    assert all(x['stage']=='render_finished' for x in r['finished'])
    if mode=='delayed':assert all(x['stage']=='model_applied' for x in r['applied'])


def test_partial_native_selection_failure_is_not_prior_paint():
    r=probe('failure')
    assert r['error']=='native action failed'
    assert all(x['status']=='failed' and x['stage']=='not_applied' and x['recovery_required'] for x in r['finished'])


def test_malformed_selection_refuses_before_peer_mutation():
    r=probe('malformed')
    assert 'identity key array' in r['error']
    assert r['finished'][1]['revision']==r['initial'][1]['revision']
    assert r['finished'][1]['stage']=='render_finished'
