"""Apply theme appearance to existing components, without creating analytical ones.

This is option styling, not a renderer. Coordinates, data, domains, encodings,
component identity and scientific geometry are deliberately excluded. Calendar
header spacing, radar inset and mark widths are visual presentation defaults.
"""
from copy import deepcopy

def clear_theme_series_appearance(option, previous):
    """Remove only matching old theme leaves before applying a new identity."""
    def remove(node, old):
        result=deepcopy(node)
        for key,value in old.items():
            if key not in result:continue
            if isinstance(value,dict) and isinstance(result[key],dict):
                result[key]=remove(result[key],value)
                if not result[key]:result.pop(key)
            elif result[key]==value:result.pop(key)
        return result
    out=dict(option)
    # Remove matching prior theme leaves before changing identity. Authored
    # native choices are reapplied by the shared resolver after theme paint.
    roots={}
    for root,keys in {
        'title':('textStyle','subtextStyle'),
        'tooltip':('backgroundColor','borderColor','borderWidth','padding','textStyle','extraCssText','axisPointer'),
        'toolbox':('iconStyle','emphasis','itemGap','itemSize'),
        'legend':('textStyle','pageTextStyle'),
    }.items():
        if isinstance(previous.get(root),dict):roots[root]={k:v for k,v in previous[root].items() if k in keys}
    if 'darkMode' in previous:roots['darkMode']=previous['darkMode']
    out=remove(out,roots)
    if isinstance(out.get('media'),list):
        out['media']=[dict(branch,option=remove(branch.get('option') or {},roots)) for branch in out['media']]
    if isinstance(out.get('series'),list):
        def prior_paint(s):
            paint={k:v for k,v in (previous.get(s.get('type')) or {}).items() if k in ('lineStyle','itemStyle','areaStyle','labelLine','select','blur','emphasis')}
            for state in ('select','blur','emphasis'):
                if state in paint:paint[state]={k:v for k,v in paint[state].items() if k in ('itemStyle','lineStyle','label','areaStyle')}
            return paint
        out['series']=[remove(s,prior_paint(s)) for s in out['series']]
        if isinstance(out.get('media'),list):
            branches=deepcopy(out['media'])
            for branch in branches:
                for i,s in enumerate((branch.get('option') or {}).get('series') or []):
                    inherited=dict(s)
                    if not inherited.get('type') and i<len(option['series']):
                        inherited['type']=option['series'][i].get('type')
                    branch['option']['series'][i]=remove(s,prior_paint(inherited))
            out['media']=branches
    return out

def authored_media_series_ink(option, recipe):
    """Overlay authored ink on generated queries; never copy scientific arrays."""
    authored=recipe.get('native') or {}
    if 'media' in authored or not isinstance(option.get('media'),list):return option
    entries=authored.get('series') or []
    entries=entries if isinstance(entries,list) else [entries]
    if not entries:return option
    from .design import merge
    keys=('lineStyle','itemStyle','areaStyle','label','labelLine','emphasis','select','blur')
    def ink(node,i):
        roots=option.get('series') or []
        identity=node.get('id') or (roots[i].get('id') if i<len(roots) else None)
        own=next((e for e in entries if isinstance(e,dict) and identity is not None and e.get('id')==identity),None)
        if own is None and i<len(entries) and isinstance(entries[i],dict) and not entries[i].get('id'):own=entries[i]
        return merge(node,{k:deepcopy(own[k]) for k in keys if k in own}) if own else node
    branches=[]
    for branch in option['media']:
        local=branch.get('option') or {}
        if isinstance(local.get('series'),list):local=dict(local,series=[ink(node,i) if isinstance(node,dict) else node for i,node in enumerate(local['series'])])
        branches.append(dict(branch,option=local))
    return dict(option,media=branches)


def apply_theme_appearance(option, theme, choices=None, recipe=None):
    from .design import merge
    choices=choices or {};recipe=recipe or {}
    face=deepcopy(theme.get('textStyle') or {})
    for key,field in [('foreground','color'),('font_family','fontFamily'),('font_size','fontSize')]:
        if choices.get(key) is not None:face[field]=choices[key]
    def components(original, fn):
        if isinstance(original,list):return [fn(x,i) if isinstance(x,dict) else x for i,x in enumerate(original)]
        return fn(original,0) if isinstance(original,dict) else original
    def appearance(current, media=False):
        out=dict(current)
        # Independent narrow panels still need room for a right-axis title.
        # Authored native grids/media resolve after these presentation defaults.
        axes=option.get('yAxis')
        if isinstance(axes,list) and len(axes)>1 and isinstance(out.get('grid'),dict):
            own_grid=(recipe.get('native') or {}).get('grid') or {}
            if 'right' in own_grid:
                out['grid']=merge(out['grid'],dict(right=own_grid['right']))
            else:
                current_right=out['grid'].get('right')
                if current_right is None or isinstance(current_right,(int,float)):
                    out['grid']=merge(out['grid'],dict(right=max(72,current_right or 0)))
        if not media and any(s.get('type')=='candlestick' for s in out.get('series',[]) if isinstance(s,dict)) and isinstance(out.get('grid'),dict):
            if 'left' not in ((recipe.get('native') or {}).get('grid') or {}):
                out['grid']=merge(out['grid'],dict(left=60))
        vm=out.get('visualMap')
        if isinstance(vm,dict) and vm.get('id') in ('vi-theme-value','pe-domain-values'):
            ramp=theme.get('visualMap',{}).get('inRange',{}).get('color')
            if not ramp and vm.get('id')=='pe-domain-values':
                from .design import _rgba
                accent=(theme.get('color') or [face.get('color','#1677ff')])[0]
                ramp=[_rgba(accent,.18),accent]
            if ramp:out['visualMap']=merge(vm,dict(inRange=dict(color=ramp)))
        local_face={k:v for k,v in face.items() if not media or k!='fontSize'}
        paper=theme.get('backgroundColor','#ffffff');ink=face.get('color','#182235')
        from .design import _rgba
        if 'matrix' in out:
            out['matrix']=components(out['matrix'],lambda node,i:merge(node,dict(x=dict(label=local_face),y=dict(label=local_face))))
        if 'calendar' in out:
            out['calendar']=components(out['calendar'],lambda node,i:merge(node,dict(
                top=138,left=64,right=24,bottom=84,
                itemStyle=dict(color=paper,borderColor=_rgba(ink,.16),borderWidth=1),
                splitLine=dict(lineStyle=dict(color=_rgba(ink,.45),width=1)),
                dayLabel=merge(local_face,dict(margin=12)),monthLabel=merge(local_face,dict(margin=14)),
                yearLabel=merge(local_face,dict(position='top',margin=48,fontSize=20,fontWeight=600)))))
        if 'radar' in out:
            out['radar']=components(out['radar'],lambda node,i:merge(node,dict(
                radius='52%',nameGap=12,
                axisName=merge(local_face,dict(fontWeight=600)),
                axisLine=dict(lineStyle=dict(color=_rgba(ink,.32))),
                splitLine=dict(lineStyle=dict(color=_rgba(ink,.24))),
                splitArea=dict(areaStyle=dict(color=[_rgba(ink,.025),_rgba(ink,.055)])))))
        for root in ('xAxis','yAxis','xAxis3D','yAxis3D','zAxis3D','radiusAxis','angleAxis','parallelAxis'):
            if root not in out:continue
            axis=theme.get('yAxis' if root.endswith('3D') or root in ('radiusAxis','parallelAxis') else root,{})
            axis=axis if isinstance(axis,dict) else {}
            paint={k:deepcopy(v) for k,v in axis.items() if k in ('axisLine','axisTick','splitLine','splitArea')}
            if root.endswith('3D') or root=='parallelAxis':
                # GL label alignment relies on the family's visible axis line.
                # A quiet 2D theme transfers stroke paint, not 2D visibility.
                for key in ('axisLine','axisTick'):
                    if key in paint:paint[key].pop('show',None)
            for key in ('axisLabel','nameTextStyle'):
                typography=merge(local_face,{k:v for k,v in (axis.get(key) or {}).items() if k in ('color','fontFamily','fontSize','fontWeight','fontStyle','textShadowBlur','textShadowColor','textShadowOffsetX','textShadowOffsetY') and (not media or k!='fontSize')})
                for field in ('textShadowBlur','textShadowOffsetX','textShadowOffsetY'):typography.setdefault(field,0)
                for name,field in [('foreground','color'),('font_family','fontFamily'),('font_size','fontSize')]:
                    if choices.get(name) is not None and (not media or field!='fontSize'):typography[field]=choices[name]
                paint[key]=typography
            out[root]=components(out[root],lambda node,i:merge(node,paint))
        if 'grid3D' in out:
            out['grid3D']=components(out['grid3D'],lambda node,i:merge(node,{'axisLabel':local_face,'nameTextStyle':local_face}))
        for root,keys in {
            'title':('textStyle','subtextStyle'),
            'legend':('textStyle','pageTextStyle','icon','itemWidth','itemHeight','itemGap','pageIconColor','pageIconInactiveColor','inactiveColor'),
            'tooltip':('textStyle','backgroundColor','borderColor','borderWidth','padding','extraCssText','axisPointer'),
            'toolbox':('iconStyle','emphasis'),
            'dataZoom':('backgroundColor','borderColor','fillerColor','handleStyle','textStyle','dataBackground','selectedDataBackground'),
            'visualMap':('textStyle',),
        }.items():
            if root not in out:continue
            source=theme.get(root) or {};source=source if isinstance(source,dict) else {}
            paint={k:deepcopy(source[k]) for k in keys if k in source}
            for key in ('textStyle','subtextStyle','pageTextStyle'):
                if key in keys:
                    paint[key]=merge(local_face,paint.get(key,{}))
                    for name,field in [('foreground','color'),('font_family','fontFamily'),('font_size','fontSize')]:
                        if choices.get(name) is not None and (not media or field!='fontSize'):paint[key][field]=choices[name]
                    if media:paint[key].pop('fontSize',None)
            if root=='tooltip' and choices.get('background') is not None:paint['backgroundColor']=choices['background']
            out[root]=components(out[root],lambda node,i:merge(node,paint))
        if 'series' in out:
            def series(node,i):
                paper=theme.get('backgroundColor','#ffffff');ink=face.get('color','#182235')
                kind=node.get('type') or ((option.get('series') or [{}])[i].get('type') if media and i<len(option.get('series') or []) else None);profile=theme.get(kind) or {}
                paint={k:deepcopy(v) for k,v in profile.items() if k in ('lineStyle','itemStyle','areaStyle','labelLine','select','blur','emphasis')}
                if kind=='flowGL':paint=merge(paint,dict(itemStyle=dict(color=(theme.get('color') or [ink])[0],opacity=.85)))
                if kind=='map':paint=merge(paint,dict(label=merge(local_face,dict(backgroundColor=paper,padding=[2,4],borderRadius=3))))
                if 'areaStyle' not in node:paint.pop('areaStyle',None)
                if node.get('id')=='supplied-compositions':
                    # ECharts' implicit scatter label is the projected display y,
                    # not a supplied component. Components remain in the tooltip.
                    paint=merge(paint,dict(label=dict(show=False),itemStyle=dict(borderColor=paper,borderWidth=2,opacity=.95)))
                if node.get('id')=='ternary-corners' and isinstance(node.get('data'),list):
                    paint['clip']=False
                    paint['data']=[dict(item,label=merge(item.get('label') or {},dict(color=ink,fontSize=14,fontWeight=600))) for item in node['data']]
                if kind=='lines' and node.get('id') in ('ternary-boundary','ternary-grid','supplied-vectors'):
                    sid=node['id'];ink=face.get('color','#334155');palette=theme.get('color') or [ink]
                    paint['lineStyle']=dict(color=palette[0] if sid=='supplied-vectors' else ink,width=2.4 if sid=='supplied-vectors' else 1.5 if sid=='ternary-boundary' else 1,opacity=.9 if sid=='supplied-vectors' else .8 if sid=='ternary-boundary' else .18)
                if kind=='pie' and 'label' in profile:paint['label']=deepcopy(profile['label'])
                if kind=='radar':
                    paint=merge(paint,dict(lineStyle=dict(width=2.25),itemStyle=dict(borderColor=paper,borderWidth=1),emphasis=dict(lineStyle=dict(width=3.5))))
                if kind=='tree':
                    label=merge(local_face,dict(position='top',distance=7,backgroundColor=paper,padding=[2,4],borderRadius=3))
                    leaf=deepcopy(label)
                    if node.get('layout')!='radial' and node.get('orient','LR') in ('LR','RL'):
                        label.update(width=84,overflow='break',lineHeight=max(16,local_face.get('fontSize',13)*1.25),align='center')
                        leaf=deepcopy(label)
                    paint=merge(paint,dict(symbolSize=9,
                        label=label,
                        leaves=dict(label=leaf),
                        lineStyle=dict(color=_rgba(ink,.5),width=1.5),itemStyle=dict(color=(theme.get('color') or [ink])[0],borderColor=paper,borderWidth=1.5)))
                if kind=='bar3D':
                    paint=merge(paint,dict(barSize=8,itemStyle=dict(color=(theme.get('color') or [ink])[0],opacity=1),emphasis=dict(itemStyle=dict(color=(theme.get('color') or [ink])[1 % len(theme.get('color') or [ink])]))))
                if kind=='treemap':
                    paper=theme.get('backgroundColor','#ffffff');ink=face.get('color','#182235')
                    paint['breadcrumb']=dict(itemStyle=dict(color=paper,borderColor=ink,borderWidth=1,textStyle=deepcopy(local_face)),emphasis=dict(itemStyle=dict(color=ink,textStyle=dict(color=paper))))
                for state in ('select','blur','emphasis'):
                    if state in paint:paint[state]={k:v for k,v in paint[state].items() if k in ('itemStyle','lineStyle','label','areaStyle')}
                for choice,field in [('line_width','width'),('line_type','type')]:
                    if choices.get(choice) is not None and kind=='line':paint.setdefault('lineStyle',{})[field]=choices[choice]
                if kind=='heatmap':
                    # A small opaque plate keeps readings legible at every point
                    # of a continuous color ramp. Native label intent is reapplied.
                    # cell_contrast puts the ink on the cell instead of the plate.
                    contrast=(recipe.get('args') or {}).get('cell_contrast') is True
                    if 'label' in node and contrast:
                        # Dark ink with a light halo stays readable on both ends of the ramp.
                        paint.setdefault('label',{}).update(color='#1C2430',backgroundColor='transparent',padding=0,textBorderColor='#F8FBFF',textBorderWidth=2)
                    elif 'label' in node:
                        paint.setdefault('label',{}).update(color=local_face.get('color',ink),backgroundColor=paper,padding=[1,2],borderRadius=2,textBorderWidth=0)
                    # Only the generated cartesian heatmap reading is replaced.
                    # Authored native formatters are reapplied by the resolver.
                    formatter=(node.get('label') or {}).get('formatter')
                    if recipe.get('family')=='Heatmap' and (formatter=='{@[2]}' or '/*viHeatCell*/' in str(formatter)):
                        from .theme_readings import heat_cell_formatter
                        paint.setdefault('label',{})['formatter']=heat_cell_formatter()
                    for choice,field in [('cell_border_width','borderWidth'),('cell_border_color','borderColor')]:
                        if choices.get(choice) is not None and 'itemStyle' in paint:paint['itemStyle'].pop(field,None)
                label={k:v for k,v in local_face.items() if kind!='heatmap' or k!='color'}
                if 'label' in node:paint['label']=merge(label,paint.get('label',{}))
                if 'edgeLabel' in node:paint['edgeLabel']=label
                if media and kind=='pie' and (node.get('label') or {}).get('position')=='inside':
                    paint.setdefault('label',{}).update(color=theme.get('backgroundColor'),fontSize=14,fontWeight=600)
                    own=(recipe.get('native') or {}).get('series') or {}
                    if isinstance(own,list):own=own[i] if i<len(own) else {}
                    if isinstance(own,dict):paint['label']=merge(paint['label'],own.get('label') or {})
                mapped=recipe.get('mapping',{}).get('YVar',[])
                base_count=1 if isinstance(mapped,str) else len(mapped)
                sid=(node.get('id') or '').split(':')
                # Group identities are typed tokens and may themselves contain colons.
                # Reuse the compiler's existing repeated component order rather
                # than parsing a scientific identity as a positional delimiter.
                span=base_count+len(recipe.get('layers') or [])
                layer_index=(i%span)-base_count if span and recipe.get('family') in ('Lines','Bars','Areas','Points') else None
                for j,layer in enumerate(recipe.get('layers') or []):
                    if layer_index==j or (layer_index is None and node.get('name') in (layer.get('name'),layer.get('y'))):
                        if layer.get('line_width') is not None:paint.setdefault('lineStyle',{})['width']=layer['line_width']
                        own=layer.get('options') or {}
                        paint=merge(paint,{k:v for k,v in own.items() if k in ('lineStyle','itemStyle','label','select','blur','emphasis')})
                return merge(node,paint)
            out['series']=components(out['series'],series)
        if not media and isinstance(out.get('media'),list) and 'media' not in (recipe.get('native') or {}):
            out['media']=[dict(branch,option=appearance(branch.get('option') or {},True)) for branch in out['media']]
            # Root caller typography applies at every viewport; explicit media
            # remains a later native overlay. No responsive dimensions change.
            authored=recipe.get('native') or {}
            for branch in out['media']:
                if 'parallel' in branch['option'] and isinstance(authored.get('parallel'),dict):
                    branch['option']['parallel']=merge(branch['option']['parallel'],authored['parallel'])
                if 'parallelAxis' in branch['option'] and 'parallelAxis' in authored:
                    own=authored['parallelAxis'];own=own if isinstance(own,list) else [own]
                    keys=('name','nameLocation','nameRotate','nameGap','nameTextStyle','axisLabel','axisLine','axisTick','areaSelectStyle')
                    branch['option']['parallelAxis']=[merge(a,{k:v for k,v in own[i].items() if k in keys}) if i<len(own) and isinstance(own[i],dict) else a for i,a in enumerate(branch['option']['parallelAxis'])]
                for key in ('xAxis','yAxis'):
                    own=authored.get(key)
                    if key not in branch['option'] or not isinstance(own,dict):continue
                    paint={p:{k:v for k,v in (own.get(p) or {}).items() if k in ('color','fontFamily')} for p in ('axisLabel','nameTextStyle')}
                    branch['option'][key]=components(branch['option'][key],lambda node,i:merge(node,paint))
        return out
    return authored_media_series_ink(appearance(option),recipe)


def _label_theme_defaults(kind,theme,choices=None):
    """Resolve only metadata skeletons through the existing style compiler."""
    node={'type':kind,'label':{}}
    painted=apply_theme_appearance({'series':[node],'media':[{'option':{'series':[dict(node)]}}]},theme,choices)
    return painted['series'][0].get('label',{}),painted['media'][0]['option']['series'][0].get('label',{})
