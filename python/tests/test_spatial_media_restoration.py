import json,subprocess
from pathlib import Path
import plotengine

def test_effective_native_media_geometry_and_caller_priority():
 source=(Path(plotengine.__file__).parent/'assets/plotengine.js').read_text(encoding='utf-8')
 helper='function spatialMedia(source,width,height) {'+source.split('function spatialMedia(source,width,height) {',1)[1].split('// Dispose or merge, init, setOption, then chart.on.',1)[0]
 code=helper+"""
 const source={grid3D:{boxWidth:48,boxDepth:48,boxHeight:120,viewControl:{alpha:30,distance:300}},media:[{query:{maxWidth:700},option:{grid3D:{boxWidth:90,boxDepth:90,boxHeight:64}}},{query:{maxWidth:420},option:{grid3D:{boxWidth:72,boxDepth:72,boxHeight:50}}}]};
 const before=JSON.stringify(source);const live={boxWidth:72,boxDepth:72,boxHeight:50};
 const wide=spatialBoxPatch(source,1060,520,live);if(JSON.stringify(wide)!==JSON.stringify({boxWidth:48,boxDepth:48,boxHeight:120}))throw Error('desktop did not restore');
 if(spatialBoxPatch(source,350,520,live)!==null)throw Error('unnecessary patch');
 if(Object.keys(wide).some(k=>!k.startsWith('box')))throw Error('camera/data touched');
 source.media.push({query:{minWidth:701,minHeight:500,maxAspectRatio:3},option:{grid3D:{boxWidth:133}}});
 if(spatialBoxPatch(source,1060,520,live).boxWidth!==133)throw Error('explicit native media lost');
 source.media.push({option:{grid3D:{boxWidth:155}}});
 if(spatialBoxPatch(source,1600,400,live).boxWidth!==155)throw Error('default branch lost');
 const multi={grid3D:source.grid3D,media:[{query:{maxWidth:420},option:{grid3D:[{boxWidth:88},{boxWidth:99}]}}]};
 if(spatialBoxPatch(multi,390,520,live)!==null)throw Error('caller-owned multiple grids changed');
 if(JSON.stringify(source).indexOf('"alpha":30')<0)throw Error('source changed');
 const rectSource={grid3D:{left:15,top:60,width:300,height:350},media:[]};
 if(JSON.stringify(spatialRectanglePatch(rectSource,1060,520,{left:12,top:6,width:988,height:506}))!==JSON.stringify(rectSource.grid3D))throw Error('authored rectangle lost');
 if(spatialRectanglePatch(source,1060,520,live)!==null)throw Error('generated viewport incorrectly owned');
 console.log(JSON.stringify({desktop:wide,native_queries:true,multiple_grids_owned:true}));
 """
 result=subprocess.run(['node','-e',code],capture_output=True,text=True,check=True)
 assert json.loads(result.stdout)['native_queries']
