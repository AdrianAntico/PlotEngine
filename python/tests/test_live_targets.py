import json
import shutil
import subprocess
from importlib.resources import files

import pytest


@pytest.mark.parametrize("indices", [[1], [1, 0], [0, 1]])
def test_many_receipt_uses_requested_output_not_unrelated_failed_default(indices):
    node = shutil.which("node")
    if not node:
        pytest.skip("Node required for actual Python host adapter execution")
    source = files("visualization_intelligence").joinpath("assets/python-mount.js").read_text(encoding="utf-8")
    program = r"""
const vm=require('node:vm'),fs=require('node:fs');
const elements=[{id:'left'},{id:'right'}],updates=[];
const states={left:{chart_id:'engine-left',status:'failed',recovery_required:true},right:{chart_id:'engine-right',status:'mounted',revision:0}};
const context={WeakMap,document:{addEventListener(){},querySelectorAll(){return elements;},getElementById(id){return elements.find(e=>e.id===id);}},window:{VisualizationIntelligence:{updateMany(items){updates.push(...items);items.forEach(u=>states[u.id]={chart_id:'engine-'+u.id,status:'applied',revision:1});},state(id){return {...states[id]};}}}};
vm.runInNewContext(fs.readFileSync(0,'utf8'),context);
const receipt=context.window.VIPython.apply({op:'many',index:0,charts:JSON.parse(process.argv[1]).map(index=>({index,chart:{option:{series:[]},controls:{}}}))});
process.stdout.write(JSON.stringify({receipt,updates}));
"""
    result=json.loads(subprocess.check_output([node,"-e",program,json.dumps(indices)],input=source.encode()))
    assert [u["id"] for u in result["updates"]] == [["left", "right"][i] for i in indices]
    receipt=result["receipt"]
    assert receipt["index"] == indices[0]
    assert receipt["status"] == "applied"
    assert receipt["chart_id"] == "engine-" + ["left", "right"][indices[0]]
    assert receipt["outputs"] == [{"index":i,"state":{"chart_id":"engine-"+["left","right"][i],"status":"applied","revision":1}} for i in indices]


def test_single_host_state_includes_nonzero_target():
    node=shutil.which("node")
    if not node:pytest.skip("Node required for host adapter execution")
    source=files("visualization_intelligence").joinpath("assets/python-mount.js").read_text(encoding="utf-8")
    program=r"""
const vm=require('node:vm'),fs=require('node:fs');
const raw={chart_id:'right-engine',revision:7};
const context={WeakMap,document:{addEventListener(){},querySelectorAll(){return [{id:'left'},{id:'right'}];}},window:{VisualizationIntelligence:{state(id){if(id!=='right')throw Error('wrong target');return raw;}}}};
vm.runInNewContext(fs.readFileSync(0,'utf8'),context);
const receipt=context.window.VIPython.apply({op:'state',index:1});
process.stdout.write(JSON.stringify({receipt,raw}));
"""
    result=json.loads(subprocess.check_output([node,"-e",program],input=source.encode()))
    assert result["receipt"]==dict(chart_id='right-engine',revision=7,index=1)
    assert 'index' not in result['raw']  # Host metadata must not mutate renderer state.
