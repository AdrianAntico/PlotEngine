import json, subprocess
from importlib.resources import files

def test_generated_header_media_and_author_layout_boundaries():
    source=(files("plotengine")/"assets"/"plotengine.js").read_text()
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
    script="const cases="+json.dumps(cases)+";const inset=false;const sourceOption={series:[]};const families=sourceOption.series;for(const [branch,expected] of cases){const media=[branch];"+code+"if(custom!==expected)throw Error(JSON.stringify(branch));}"
    subprocess.run(["node","-e",script],check=True,capture_output=True,text=True)


def test_vector_generated_media_requires_its_exact_marked_geometry():
    source=(files("plotengine")/"assets"/"plotengine.js").read_text()
    start=source.index("var custom=media.some(function(branch){")
    code=source[start:source.index("if (custom) return;",start)]
    def square(marker=True,width=280,query=420):
        return {"query":{"maxWidth":query},"option":{"grid":{"left":"center","width":width,"height":width,"top":124},"graphic":[{"type":"rect","viGeometryPlate":marker}]}}
    cases=[(square(),False),(square(False),True),(square(width=281),True),(square(query=390),True),({"query":{"maxWidth":980},"option":{"grid":{"left":48,"right":36,"top":78,"bottom":58},"graphic":[]}},False)]
    script="const cases="+json.dumps(cases)+";const inset=false;const sourceOption={series:[{id:'supplied-vectors'}]};const families=sourceOption.series;for(const [branch,expected] of cases){const media=[branch];"+code+"if(custom!==expected)throw Error(JSON.stringify(branch));}"
    subprocess.run(["node","-e",script],check=True,capture_output=True,text=True)


def test_histogram_generated_media_does_not_admit_other_layouts():
    source=(files("plotengine")/"assets"/"plotengine.js").read_text()
    start=source.index("var custom=media.some(function(branch){")
    code=source[start:source.index("if (custom) return;",start)]
    def branch(width=240,top=108):
        return {"query":{"maxWidth":420},"option":{"title":{"textStyle":{"width":width,"overflow":"break"},"subtextStyle":{"width":width,"overflow":"break"}},"grid":{"top":top,"bottom":64},"series":[{}]}}
    cases=[(branch(),False),(branch(width=123),True),(branch(top=217),True)]
    script="const cases="+json.dumps(cases)+";const inset=false;const sourceOption={series:[{id:'vi:histogram'}]};const families=sourceOption.series;for(const [branch,expected] of cases){const media=[branch];"+code+"if(custom!==expected)throw Error(JSON.stringify(branch));}"
    subprocess.run(["node","-e",script],check=True,capture_output=True,text=True)
