"""Copy canonical language-independent assets, without invoking R."""
from pathlib import Path
import hashlib,json,shutil,subprocess
root=Path(__file__).resolve().parents[2];dest=root/'python/src/plotengine/assets'
files={
 'echarts.min.js':'inst/htmlwidgets/lib/echarts-6.1.0/echarts.min.js',
 'echarts-gl.min.js':'inst/htmlwidgets/lib/echarts-gl-2.1.0/echarts-gl.min.js',
 'vi-selection.js':'inst/htmlwidgets/lib/vi-live/vi-selection.js',
 'vi-live.js':'inst/htmlwidgets/lib/vi-live/vi-live.js',
 'vi-layout.js':'inst/htmlwidgets/lib/vi-live/vi-layout.js',
 'vi-player.js':'inst/htmlwidgets/lib/vi-live/vi-player.js',
 'plotengine.js':'inst/htmlwidgets/plotengine.js',
 'capabilities.json':'inst/catalog/visualization-capabilities-0.3.0.json',
 'spec.schema.json':'inst/schema/visualization-spec-1.0.json',
 'CONTRACT.md':'CONTRACT.md','LICENSE':'LICENSE',
 'LICENSE.echarts':'inst/htmlwidgets/lib/echarts-6.1.0/LICENSE',
 'NOTICE.echarts':'inst/htmlwidgets/lib/echarts-6.1.0/NOTICE',
 'LICENSE.echarts-gl':'inst/htmlwidgets/lib/echarts-gl-2.1.0/LICENSE'}
source=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
manifest={'source_sha':source,'echarts':'6.1.0','echarts_gl':'2.1.0','files':{}}
for name,path in files.items():
 shutil.copyfile(root/path,dest/name);manifest['files'][name]={'source':path,'sha256':hashlib.sha256((dest/name).read_bytes()).hexdigest()}
(dest/'shared-assets.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
print(source,len(files))
