import json, subprocess
from importlib.resources import files

def test_generated_header_media_and_author_layout_boundaries():
    source=(files("visualization_intelligence")/"assets"/"visualizationintelligence.js").read_text()
    start=source.index("var custom=media.some(function(branch){")
    end=source.index("if (custom) return;",start)
    code=source[start:end]
    cases=[
      ({"query":{"maxWidth":480},"option":{"grid":{"top":156,"bottom":112,"right":72},"toolbox":{"itemSize":14,"itemGap":7,"iconStyle":{"opacity":1}},"legend":{"top":"auto","bottom":56}}},False),
      ({"query":{"maxWidth":480},"option":{"toolbox":{"itemGap":7}}},False),
      ({"query":{"maxWidth":700},"option":{"title":{"textStyle":{"width":620}}}},False),
      ({"query":{"maxWidth":390},"option":{"grid":{"top":217}}},True),
      ({"query":{"maxWidth":480},"option":{"grid":{"top":156},"toolbox":{"itemSize":22}}},True),
      ({"query":{"maxWidth":480},"option":{"title":{"subtextStyle":{"width":123}}}},True),
      ({"query":{"maxWidth":480,"minHeight":400},"option":{"grid":{"top":156}}},True),
      ({"query":{"maxWidth":480},"option":{"grid":{"top":156,"left":80}}},True),
    ]
    script="const cases="+json.dumps(cases)+";for(const [branch,expected] of cases){const media=[branch];"+code+"if(custom!==expected)throw Error(JSON.stringify(branch));}"
    subprocess.run(["node","-e",script],check=True,capture_output=True,text=True)
