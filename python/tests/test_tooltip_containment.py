import json,subprocess
from pathlib import Path
import plotengine

def test_native_tooltip_defaults_preserve_explicit_semantics():
    asset=Path(plotengine.__file__).parent/'assets/plotengine.js'
    source=asset.read_text(encoding='utf-8')
    helper=source.split('function boundedTooltips(option) {',1)[1].split('// Dispose or merge, init, setOption, then chart.on.',1)[0]
    code="function boundedTooltips(option) {"+helper+"""
    let styles=[];global.document={getElementById:id=>styles.find(x=>x.id===id),createElement:()=>({}),head:{appendChild:s=>styles.push(s)}};
    const formatter=p=>'<a href="#">'+p.name+'</a>';
    const input={tooltip:{confine:true,formatter,enterable:true},series:[{data:[-0,1.0000000000000002]}]};
    const got=boundedTooltips(input);
    if(got===input||got.tooltip===input.tooltip||input.tooltip.className!==undefined)throw Error('mutated input');
    if(got.tooltip.formatter!==formatter||!got.tooltip.enterable||got.series!==input.series)throw Error('changed native payload');
    if(got.tooltip.transitionDuration!==0||!got.tooltip.className.includes('pe-confined-tooltip'))throw Error('missing defaults');
    const explicit={className:'mine',transitionDuration:0.7,confine:false,appendTo:'body',position:formatter,extraCssText:'max-width:900px'};
    const native=boundedTooltips({tooltip:explicit}).tooltip;
    for(const k of Object.keys(explicit))if(native[k]!==explicit[k])throw Error('overrode '+k);
    const rich={renderMode:'richText',formatter};if(boundedTooltips({tooltip:rich}).tooltip!==rich)throw Error('changed canvas tooltip');
    boundedTooltips({tooltip:[{confine:true},{confine:false}]});
    if(styles.length!==1||styles[0].textContent.includes('overflow-x'))throw Error('unscoped stylesheet');
    if(boundedTooltips({series:[]}).tooltip!==undefined)throw Error('created tooltip');
    console.log(JSON.stringify({native_callbacks:true,caller_overrides:true,no_data_copy:true,stylesheet_count:styles.length}));
    """
    result=subprocess.run(['node','-e',code],capture_output=True,text=True,check=True)
    assert json.loads(result.stdout)['caller_overrides']
