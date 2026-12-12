"""Bind Python Scene to the maintained R registered painter bodies, without a second renderer."""
from pathlib import Path
import hashlib
import json
import re

root=Path(__file__).resolve().parents[2]
source=(root/'R/scene.R').read_text(encoding='utf-8')
part=source[source.index('.vi_scene_painters <-'):source.index('.vi_scene_layout_mode <-')]
items=re.findall(r'name = "([^"]+)",\s*render = \.vi_js\(\s*("(?:[^"\\]|\\.)*")',part)
if [name for name,_ in items]!=['vi.scene.node','vi.scene.edge','vi.scene.group','vi.scene.note']:
 raise RuntimeError('Maintained scene registration shape changed; review the shared engine contract')
asset={'source':'R/scene.R:.vi_scene_painters','source_sha256':hashlib.sha256(part.encode()).hexdigest(),'painters':[{'name':name,'render':json.loads(body)} for name,body in items]}
(root/'python/src/plotengine/assets/scene-painters.json').write_text(json.dumps(asset,indent=2)+'\n',encoding='utf-8',newline='\n')
