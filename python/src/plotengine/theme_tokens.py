"""Small semantic edits compile to the existing portable native theme contract."""
from ._data import VIError

def token_patch(**values):
    out={}
    def put(path,value):
        node=out
        for part in path[:-1]:node=node.setdefault(part,{})
        node[path[-1]]=value
    colors={'background','foreground','grid_color','selection_color'}
    numbers={'font_size':(8,72),'title_size':(8,72),'line_width':(.5,12),'corner_radius':(0,24)}
    for name,value in values.items():
        if value is None:continue
        if name in colors:
            import re
            if not isinstance(value,str) or not re.fullmatch(r'#[0-9a-fA-F]{6}',value):raise VIError('VI_THEME: '+name+' requires #RRGGBB')
        elif name in numbers:
            lo,hi=numbers[name]
            if isinstance(value,bool) or not isinstance(value,(int,float)) or not lo<=value<=hi:raise VIError('VI_THEME: '+name+' outside supported range')
        elif name=='grid_type' and value not in ('solid','dashed','dotted','none'):raise VIError('VI_THEME: grid_type is solid, dashed, dotted or none')
        elif name=='font_family' and (not isinstance(value,str) or not value.strip()):raise VIError('VI_THEME: font_family must be nonempty')
        elif name not in ('grid_type','font_family'):raise VIError('VI_THEME: unknown token '+name)
        axes=('xAxis','yAxis','categoryAxis','valueAxis','timeAxis','logAxis')
        if name=='background':
            for path in [('backgroundColor',),('tooltip','backgroundColor'),('dataZoom','backgroundColor')]:put(path,value)
        elif name in ('foreground','font_family','font_size'):
            key={'foreground':'color','font_family':'fontFamily','font_size':'fontSize'}[name]
            for root in ('textStyle','title.textStyle','title.subtextStyle','legend.textStyle','legend.pageTextStyle','tooltip.textStyle','visualMap.textStyle','dataZoom.textStyle'):
                put(tuple(root.split('.'))+(key,),value)
            for axis in axes:
                for part in ('axisLabel','nameTextStyle'):put((axis,part,key),value)
            if name=='foreground':put(('toolbox','iconStyle','borderColor'),value)
        elif name=='title_size':put(('title','textStyle','fontSize'),value)
        elif name in ('grid_color','grid_type'):
            for axis in axes:
                if name=='grid_color':put((axis,'splitLine','lineStyle','color'),value)
                else:
                    put((axis,'splitLine','show'),value!='none')
                    put((axis,'splitLine','lineStyle','type'),'solid' if value=='none' else value)
        elif name=='line_width':put(('line','lineStyle','width'),value)
        elif name=='corner_radius':
            put(('bar','itemStyle','borderRadius'),[value,value,0,0])
            put(('tooltip','extraCssText'),f'border-radius:{value:g}px;box-shadow:0 8px 24px rgba(0,0,0,.18);')
        elif name=='selection_color':
            for family in ('line','bar','scatter','heatmap','pie','boxplot','candlestick'):put((family,'select','itemStyle','borderColor'),value)
    # A specific heading choice outranks the shared typography size regardless
    # of keyword order at the public entry point.
    if values.get('title_size') is not None:put(('title','textStyle','fontSize'),values['title_size'])
    return out

def option_tokens(native):
    """Family/slider defaults register with ECharts; never invent components."""
    return {k:v for k,v in native.items() if k in ('backgroundColor','textStyle','title','legend','tooltip','xAxis','yAxis','toolbox')}
