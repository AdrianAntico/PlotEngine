"""Copy canonical language-independent assets, without invoking R."""
from pathlib import Path
import argparse,hashlib,json,subprocess
root=Path(__file__).resolve().parents[2];dest=root/'python/src/plotengine/assets'
files={
 'echarts.min.js':'inst/htmlwidgets/lib/echarts-6.1.0/echarts.min.js',
 'echarts-gl.min.js':'inst/htmlwidgets/lib/echarts-gl-2.1.0/echarts-gl.min.js',
 'vi-selection.js':'inst/htmlwidgets/lib/vi-live/vi-selection.js',
 'vi-live.js':'inst/htmlwidgets/lib/vi-live/vi-live.js',
 'vi-layout.js':'inst/htmlwidgets/lib/vi-live/vi-layout.js',
 'vi-resize.js':'inst/htmlwidgets/lib/vi-live/vi-resize.js',
 'vi-player.js':'inst/htmlwidgets/lib/vi-live/vi-player.js',
 'plotengine.js':'inst/htmlwidgets/plotengine.js',
 'capabilities.json':'inst/catalog/visualization-capabilities-0.3.0.json',
 'spec.schema.json':'inst/schema/visualization-spec-1.0.json',
 'CONTRACT.md':'inst/CONTRACT.md','LICENSE':'LICENSE',
 'LICENSE.echarts':'inst/htmlwidgets/lib/echarts-6.1.0/LICENSE',
 'NOTICE.echarts':'inst/htmlwidgets/lib/echarts-6.1.0/NOTICE',
 'LICENSE.echarts-gl':'inst/htmlwidgets/lib/echarts-gl-2.1.0/LICENSE'}
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--source-ref',default='HEAD')
args=parser.parse_args()
source=subprocess.check_output(['git','rev-parse',args.source_ref+'^{commit}'],cwd=root,text=True).strip()
manifest={'source_sha':source,'echarts':'6.1.0','echarts_gl':'2.1.0','files':{}}
for name,path in files.items():
 canonical=subprocess.check_output(['git','show',source+':'+path],cwd=root)
 target=dest/name
 try:
  existing=subprocess.check_output(['git','show',source+':'+target.relative_to(root).as_posix()],cwd=root,stderr=subprocess.DEVNULL)
 except subprocess.CalledProcessError:
  existing=None
 # Bind the canonical committed package blob, not a CRLF checkout copy.
 # Existing committed legal-file bytes remain unchanged.
 normalized=lambda data:data.replace(b'\r\n',b'\n')
 packaged=existing if existing is not None and normalized(existing)==normalized(canonical) else canonical
 if target.exists() and existing is not None and normalized(target.read_bytes()) not in (normalized(existing),normalized(canonical)):
  raise RuntimeError('Refusing to overwrite an independently modified shared asset: '+name)
 target.write_bytes(packaged)
 manifest['files'][name]={'source':path,'sha256':hashlib.sha256(packaged).hexdigest(),
  'source_sha256':hashlib.sha256(canonical).hexdigest(),
  'source_normalization':'none' if packaged==canonical else 'CRLF-to-LF'}
(dest/'shared-assets.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8',newline='\n')
print(source,len(files))
