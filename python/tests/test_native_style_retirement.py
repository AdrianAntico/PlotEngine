"""Host translation tests; native paint is checked separately in real browsers."""
import json,subprocess,shutil
from importlib.resources import files
import pytest

@pytest.mark.parametrize('mode',['style','native','authored'])
def test_empty_style_media_retires_without_changing_native_patch_semantics(mode):
 node=shutil.which('node')
 if not node:pytest.skip('Node required for shipped host adapter')
 source=files('visualization_intelligence').joinpath('assets/python-mount.js').read_text(encoding='utf-8')
 script="""const vm=require('vm');let got;
 const vi={apply:x=>got=x,update:(id,option,settings)=>got={id,option,settings},state:()=>({status:'applied'})};
 const root={VisualizationIntelligence:vi};const doc={querySelectorAll:()=>[{id:'target'}],addEventListener:()=>{}};
 vm.runInNewContext(SOURCE,{window:root,document:doc});
 const option={dataZoom:[],media:MODE==='authored'?[{query:{maxWidth:500},option:{grid:{bottom:131}}}]:[]};
 root.VIPython.apply({op:MODE==='native'?'patch':'style',option,settings:{replaceMerge:['dataZoom']}});
 console.log(JSON.stringify({got,original:option}));
 """.replace('SOURCE',json.dumps(source)).replace('MODE',json.dumps(mode))
 result=json.loads(subprocess.check_output([node,'-e',script],text=True));media=result['got']['option']['media']
 if mode=='style':assert media==[{'query':{'minWidth':0},'option':{}}] and result['original']['media']==[]
 elif mode=='native':assert media==[]
 else:assert media==result['original']['media']
 assert result['got']['settings']=={'replaceMerge':['dataZoom']}
