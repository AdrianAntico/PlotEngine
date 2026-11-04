# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
import plotengine as vi
import json
import subprocess
from pathlib import Path



def test_shared_relationship_tooltip_preserves_direction_values_and_literal_text():
    source = (Path(vi.__file__).parent / "assets" / "vi-selection.js").read_text(encoding="utf-8")
    start = source.index(" function shown(v)")
    end = source.index("})(window);", start)
    code = source[start:end]
    program = "const vm=require('vm');const root={};vm.runInNewContext(" + json.dumps(code) + ", {root});" + """
const f=root.VIGraphRelations.tooltip;
const cases=[
 [{dataType:'edge',data:{source:'a',target:'b'}},'a -> b'],
 [{dataType:'edge',data:{source:'a',target:'b',value:0}},'a -> b: 0'],
 [{dataType:'edge',data:{source:'a',target:'a',value:-0}},'a -> a: -0'],
 [{dataType:'edge',data:{source:'a',target:'b',value:1.0000000000000002,viLabel:'second'}},'second<br>a -> b: 1.0000000000000002'],
 [{dataType:'edge',data:{source:'<a>',target:'b&c'}},'&lt;a&gt; -> b&amp;c'],
 [{dataType:'node',data:{name:'<node>'}},'&lt;node&gt;']
];
for(const [p,want]of cases)if(f(p)!==want)throw Error(JSON.stringify({p,want,actual:f(p)}));
console.log(cases.length);
"""
    result=subprocess.run(["node","-e",program],capture_output=True,text=True)
    assert result.returncode==0,result.stderr
    assert result.stdout.strip()=="6"
