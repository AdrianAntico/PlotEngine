"""Registration is independent of native legend filtering; paint remains separate."""
import json,shutil,subprocess
from importlib.resources import files
import pytest

@pytest.mark.parametrize('requested,registered,visible,expected,code',[
 (['line','line'],['line','line'],['line'],True,None),
 (['line','line'],['line','line'],[],True,None),
 (['line','scatter'],['line','scatter'],['scatter'],True,None),
 (['line','line'],['line'],['line'],False,'VI_RENDER_SERIES'),
 (['line'],['bar'],['bar'],False,'VI_RENDER_SERIES'),
 (['surface'],[],[],False,'VI_RENDER_EXTENSION'),
 (['line'],None,[],False,'VI_RENDER_INIT'),
 ([],[],[],True,None),
])
def test_registered_models_survive_filtering_without_admitting_missing_types(requested,registered,visible,expected,code):
 node=shutil.which('node')
 if not node:pytest.skip('Node is needed for the shipped native registration guard')
 source=files('visualization_intelligence').joinpath('assets/visualizationintelligence.js').read_text(encoding='utf-8')
 start=source.index('var VI_GL_SERIES=');end=source.index('function viMarkPaint(',start)
 script=source[start:end]+"\nconst input="+json.dumps(dict(requested=requested,registered=registered,visible=visible))+""";
 const model=input.registered===null?{}:{
  eachRawSeries:f=>input.registered.forEach(type=>f({subType:type})),
  eachSeries:f=>input.visible.forEach(type=>f({subType:type}))
 };
 console.log(JSON.stringify(viAssessPaint({getModel:()=>model},{series:input.requested.map(type=>({type}))})));
 """
 result=json.loads(subprocess.check_output([node,'-e',script],text=True))
 assert result['ok'] is expected and result['code']==code
