"""Supplied funnel, gauge, histogram, parallel, and hierarchy charts.

These constructors draw prepared values. They do not bin, rank, convert,
normalize, or infer a remainder.
"""
from __future__ import annotations
import json
import math
from typing import Any
import polars as pl
from ._data import VIError, columns as need_columns, frame
from .core import library_js
from .advanced import _chart
from .charts import _pick
from .experience import Display


def _finite(value, message: str):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
        raise VIError(message)
    return value


def _text(value, message: str) -> str:
    if not isinstance(value, str) or not value:
        raise VIError(message)
    return value


def _column(table: pl.DataFrame, name: str) -> list:
    need_columns(table, [name])
    return table[name].to_list()


def _narrow(series: dict, extra: dict | None = None) -> list:
    option=dict(title=dict(textStyle=dict(width=240, overflow='break'), subtextStyle=dict(width=240, overflow='break')), series=[series])
    if extra:
        option.update(extra)
    return [dict(query=dict(maxWidth=420), option=option)]


def _note(chart, meaning: str):
    chart._metadata=dict(chart._metadata, meaning=meaning)
    return chart


def Funnel(dt: Any=None, LabelVar: str | None=None, ValueVar: str | None=None, *, data=None, label: str | None=None, value: str | None=None, sort: str='none', title=None, group: str | None=None, display: Any=None, **settings):
    """Supplied stage names and values. Order stays supplied unless sort says otherwise.

    No conversion rate, remainder, or percent of the total is computed.
    ``Funnel(data, label, value)`` is the same chart as ``Funnel(dt, LabelVar, ValueVar)``.
    """
    dt=_pick(dt, data, 'data')
    LabelVar=_pick(LabelVar, label, 'label')
    ValueVar=_pick(ValueVar, value, 'value')
    if sort not in ('none', 'descending', 'ascending'):
        raise VIError('VI_FUNNEL: sort is none, descending, or ascending')
    from .group_display import compose_groups
    child=dict(settings)
    child.update(LabelVar=LabelVar, ValueVar=ValueVar, sort=sort, title=title)
    presented=compose_groups(lambda part, **kw: Funnel(data=part, **kw), dt, group, display, child, series=False, family='Funnel')
    if presented is not None:
        return presented
    d=frame(dt)
    labels=_column(d, LabelVar)
    values=_column(d, ValueVar)
    if not labels:
        raise VIError('VI_FUNNEL: supply at least one stage')
    seen=set()
    rows=[]
    for name, value in zip(labels, values):
        text=_text(name, 'VI_FUNNEL: each stage name must be nonempty text')
        if text in seen:
            raise VIError('VI_FUNNEL: stage names must be unique; no stages are combined')
        seen.add(text)
        number=_finite(value, 'VI_FUNNEL: each stage value must be finite')
        if number<0:
            raise VIError('VI_FUNNEL: stage values must be nonnegative')
        rows.append(dict(name=text, value=number))
    series=dict(id='vi:funnel', type='funnel', data=rows, sort=sort, gap=8, minSize='8%', maxSize='76%',
                top=76, bottom=24, left='18%', width='64%',
                itemStyle=dict(borderWidth=2, borderRadius=6),
                emphasis=dict(focus='self'),
                label=dict(show=True, position='right', fontWeight='600', formatter='{b}\n{c}'),
                labelLayout=dict(hideOverlap=True))
    option=dict(series=[series], legend=dict(show=False),
                tooltip=dict(trigger='item', confine=True, formatter='{b}: {c}'),
                aria=dict(enabled=True, decal=dict(show=False)),
                title=dict(subtext='Supplied stage values. No conversion rate is shown.'))
    if 'media' not in (settings.get('native') or {}):
        option['media']=_narrow(dict(top=120), dict(legend=dict(show=False)))
    chart=_chart(option, 'Funnel', {'data': d}, dict(LabelVar=LabelVar, ValueVar=ValueVar), args=dict(sort=sort), title=title, **settings)
    return _note(chart, 'Supplied stage values; no conversion rates inferred')


def _one_gauge(d: pl.DataFrame, ValueVar: str, lower, upper, LabelVar, title, settings):
    values=_column(d, ValueVar)
    if len(values)!=1:
        raise VIError('VI_GAUGE: one supplied indicator per gauge')
    lo=_finite(lower, 'VI_GAUGE: min must be finite')
    hi=_finite(upper, 'VI_GAUGE: max must be finite')
    value=_finite(values[0], 'VI_GAUGE: the indicator must be finite')
    if lo>=hi or value<lo or value>hi:
        raise VIError('VI_GAUGE: explicit increasing bounds must contain the supplied value; it is not clipped')
    if LabelVar is None:
        name=ValueVar
    else:
        labels=_column(d, LabelVar)
        name=_text(labels[0], 'VI_GAUGE: the indicator name must be nonempty text')
    series=dict(id='vi:gauge', type='gauge', min=lo, max=hi, data=[dict(name=name, value=value)],
                startAngle=210, endAngle=-30, center=['50%', '58%'], radius='76%', splitNumber=4,
                progress=dict(show=True, roundCap=True, width=18),
                pointer=dict(show=True, length='68%', width=5),
                axisLine=dict(roundCap=True, lineStyle=dict(width=18)),
                axisTick=dict(show=False), splitLine=dict(show=False),
                axisLabel=dict(distance=16, fontSize=12),
                anchor=dict(show=True, showAbove=True, size=14),
                title=dict(fontSize=13, offsetCenter=[0, '78%']),
                detail=dict(formatter='{value}', fontWeight='700', fontSize=32, offsetCenter=[0, '40%'], valueAnimation=False))
    option=dict(series=[series], legend=dict(show=False),
                tooltip=dict(trigger='item', confine=True, formatter='{b}: {c}'),
                aria=dict(enabled=True, decal=dict(show=False)),
                title=dict(subtext='Supplied indicator inside explicit bounds. No percentage is inferred.'))
    if 'media' not in (settings.get('native') or {}):
        option['media']=_narrow(dict())
    chart=_chart(option, 'Gauge', {'data': d}, dict(ValueVar=ValueVar, LabelVar=LabelVar), args=dict(min=lo, max=hi), title=title, **settings)
    return _note(chart, 'Supplied indicator and explicit domain; no percentage or target inferred')


def Gauge(dt: Any=None, ValueVar: str | None=None, min=None, max=None, LabelVar: str | None=None, *, data=None, value: str | None=None, label: str | None=None, title=None, columns: int=3, **settings):
    """One supplied indicator and the bounds that contain it.

    Several rows become one gauge each. Nothing is clipped or turned into a percent.
    ``Gauge(data, value, min, max)`` names the same roles as ``ValueVar`` and ``LabelVar``.
    """
    dt=_pick(dt, data, 'data')
    ValueVar=_pick(ValueVar, value, 'value')
    LabelVar=_pick(LabelVar, label, 'label', required=False)
    if min is None or max is None:
        raise VIError('VI_ARGUMENT: supply min and max')
    if isinstance(columns, bool) or not isinstance(columns, int) or columns<1:
        raise VIError('VI_GAUGE: columns requires a positive integer')
    d=frame(dt)
    if d.height>1:
        charts=[]
        titles=[]
        for i in range(d.height):
            piece=d.slice(i, 1)
            charts.append(_one_gauge(piece, ValueVar, min, max, LabelVar, title, dict(settings)))
            titles.append(str(piece[LabelVar][0]) if LabelVar and LabelVar in piece.columns else f'Indicator {i+1}')
        return Display(*charts, columns=columns, titles=titles, height=settings.get('height', 360))
    return _one_gauge(d, ValueVar, min, max, LabelVar, title, settings)


_HISTOGRAM_PAINT=library_js(
    "function(p,api){var a=api.coord([api.value(0),0]),b=api.coord([api.value(1),api.value(2)]);"
    "var q=echarts.graphic.clipRectByRect({x:a[0],y:b[1],width:b[0]-a[0],height:a[1]-b[1]},p.coordSys);"
    "if(!q)return null;var style=api.style({fill:api.visual('color'),stroke:api.visual('color'),lineWidth:1});"
    "var r=Math.min(2,Math.abs(q.width)/8,Math.abs(q.height)/8);"
    "return {type:'rect',shape:{x:q.x,y:q.y,width:q.width,height:q.height,r:r},style:style};}"
)


def Histogram(dt: Any=None, Lower: str | None=None, Upper: str | None=None, Count: str | None=None, closure: str='unspecified', ClosureVar: str | None=None, *, data=None, lower: str | None=None, upper: str | None=None, count: str | None=None, title='Supplied histogram', group: str | None=None, display: Any=None, **settings):
    """Draw supplied bin edges and counts. Width is the supplied numeric width.

    No bins, densities, or normalizations are calculated. A zero count is an empty bin.
    ``Histogram(data, lower, upper, count)`` is the same chart as the long column names.
    """
    dt=_pick(dt, data, 'data')
    Lower=_pick(Lower, lower, 'lower')
    Upper=_pick(Upper, upper, 'upper')
    Count=_pick(Count, count, 'count')
    if not isinstance(closure, str) or not closure:
        raise VIError('VI_HISTOGRAM: closure requires nonempty text, or a closure column')
    from .group_display import compose_groups
    child=dict(settings)
    child.update(Lower=Lower, Upper=Upper, Count=Count, closure=closure, ClosureVar=ClosureVar, title=title)
    presented=compose_groups(lambda part, **kw: Histogram(data=part, **kw), dt, group, display, child, series=False, family='Histogram', bare_title='Supplied histogram')
    if presented is not None:
        return presented
    d=frame(dt)
    lowers=_column(d, Lower)
    uppers=_column(d, Upper)
    counts=_column(d, Count)
    if not lowers:
        raise VIError('VI_HISTOGRAM: supply at least one bin')
    if ClosureVar is None:
        closures=[closure]*len(lowers)
    else:
        closures=_column(d, ClosureVar)
    rows=[]
    for lo, hi, count, closed in zip(lowers, uppers, counts, closures):
        left=_finite(lo, 'VI_HISTOGRAM: bin edges must be finite')
        right=_finite(hi, 'VI_HISTOGRAM: bin edges must be finite')
        height=_finite(count, 'VI_HISTOGRAM: bin counts must be finite')
        if left>=right:
            raise VIError('VI_HISTOGRAM: each lower edge must be below its upper edge')
        if height<0:
            raise VIError('VI_HISTOGRAM: a bin count cannot be negative')
        if not isinstance(closed, str) or not closed:
            raise VIError('VI_HISTOGRAM: each closure must be nonempty text')
        rows.append([left, right, height, closed])
    series=dict(id='vi:histogram', type='custom', name='Supplied bin counts', data=rows,
                renderItem=_HISTOGRAM_PAINT, dimensions=['lower', 'upper', 'count', 'closure'],
                encode=dict(x=[0, 1], y=2, tooltip=[0, 1, 2, 3]))
    option=dict(series=[series],
                xAxis=dict(type='value', name=Lower, nameLocation='middle', nameGap=32, scale=True),
                yAxis=dict(type='value', name=Count, nameLocation='middle', nameGap=42, min=0),
                tooltip=dict(trigger='item', confine=True),
                legend=dict(show=False),
                grid=dict(left=56, right=24, top=88, bottom=56, containLabel=True),
                aria=dict(enabled=True, decal=dict(show=False)),
                title=dict(subtext='Supplied bin counts and numeric widths. Nothing is normalized.'))
    if 'media' not in (settings.get('native') or {}):
        option['media']=_narrow(dict(), dict(grid=dict(top=108, bottom=64)))
    chart=_chart(option, 'Histogram', {'data': d}, dict(Lower=Lower, Upper=Upper, Count=Count),
                 args=dict(closure=closure, ClosureVar=ClosureVar), title=title, **settings)
    return _note(chart, 'Supplied bin counts; true numeric widths; no normalization; closure retained')


def _parallel_ink(rows: int) -> dict:
    if rows<=8:
        return dict(width=2.25, opacity=0.9)
    if rows<=24:
        return dict(width=1.7, opacity=0.62)
    if rows<=80:
        return dict(width=1.2, opacity=0.4)
    if rows<=240:
        return dict(width=1, opacity=0.22)
    if rows<=1000:
        return dict(width=.9, opacity=.12)
    return dict(width=.8, opacity=.06)


def _wrap_name(label: str, width: int) -> str:
    if len(label)<=width or ' ' not in label:
        return label
    lines=[]; current=''
    for word in label.split(' '):
        candidate=word if not current else current+' '+word
        if len(candidate)<=width:
            current=candidate
        else:
            if current:
                lines.append(current)
            current=word
    if current:
        lines.append(current)
    return '\n'.join(lines)


def _parallel_media(labels: list[str], grouped: bool, title) -> list:
    if len(labels)>=5:
        return _parallel_dense_media(labels,grouped,title)
    longest=max((len(name) for name in labels), default=0)
    long_names=longest>14
    title_n=len(title) if isinstance(title, str) else 0
    title_extra=22 if title_n>=28 else 0
    wrapped=labels
    side=32
    lines=1
    if long_names:
        for width in (18, 16, 14, 12, 10, 8):
            wrapped=[_wrap_name(name, width) for name in labels]
            pieces=[part for name in wrapped for part in name.split('\n')]
            longest_piece=max((len(part) for part in pieces), default=1)
            side=max(44, math.ceil(longest_piece*7.2/2)+8)
            lines=max(name.count('\n')+1 for name in wrapped)
            gap=math.inf if len(labels)<=1 else ((360-2*side)/max(len(labels)-1, 1))-longest_piece*7.2
            if side*2<360-48 and gap>=12:
                break
    axes=[]
    for i, name in enumerate(labels):
        axis=dict(nameLocation='start' if long_names else 'end', nameRotate=0, nameGap=6 if long_names else 8,
                  nameTextStyle=dict(fontSize=11, align='center', width=72, overflow='truncate', lineHeight=14),
                  axisLabel=dict(fontSize=11, hideOverlap=True, margin=6))
        if long_names:
            axis['name']=wrapped[i]
        axes.append(axis)
    return [dict(query=dict(maxWidth=420), option=dict(
        title=dict(textStyle=dict(width=300, overflow='break'), subtextStyle=dict(width=300, overflow='break')),
        legend=dict(show=grouped, type='scroll', top=112+title_extra),
        parallel=dict(left=side, right=side if long_names else 72, top=(184 if grouped else 136)+title_extra,
                      bottom=max(44, 12+lines*14) if long_names else 40),
        parallelAxis=axes))]


def _parallel_dense_media(labels,grouped,title):
    def make(viewport,query):
        if viewport<=420 and len(labels)>=8:
            return dict(query=query,option=dict(
                title=dict(textStyle=dict(width=viewport-64,overflow='break'),subtextStyle=dict(width=min(viewport-64,256),overflow='break')),
                legend=dict(show=grouped,type='scroll',top=112,left=24,right=24),
                parallel=dict(layout='vertical',left=154,right=28,top=190,bottom=38),
                parallelAxis=[dict(name=_wrap_name(name,17),nameLocation='start',nameRotate=0,nameGap=28,
                    nameTextStyle=dict(width=114,overflow='break',align='right',fontSize=11,lineHeight=13,textShadowBlur=0,textShadowOffsetX=0,textShadowOffsetY=0),
                    axisLabel=dict(fontSize=9,margin=4,hideOverlap=True,formatter=library_js("function(v,i){if(typeof v!=='number')return v;if(i%2)return '';var a=Math.abs(v);return a!==0&&(a>=10000||a<.01)?v.toExponential(1).replace('e+','e'):String(Number(v.toPrecision(3)));}"))) for name in labels]))
        side=42;slot=max(20,math.floor((viewport-2*side)/(len(labels)-1)-8));chars=max(3,math.floor(slot/6.5))
        wrapped=[_wrap_name(' '.join(word[i:i+chars] for word in name.split(' ') for i in range(0,len(word),chars)),chars) for name in labels]
        room=min(100,max(name.count('\n')+1 for name in wrapped)*14+12)
        header=(152 if grouped else 114)+(24 if isinstance(title,str) and len(title)>=28 else 0)
        return dict(query=query,option=dict(
            title=dict(textStyle=dict(width=viewport-64,overflow='break'),subtextStyle=dict(width=viewport-64,overflow='break')),
            legend=dict(show=grouped,type='scroll',top=112,left=24,right=24),
            parallel=dict(layout='horizontal',left=side,right=side,top=header+room,bottom=room+18),
            parallelAxis=[dict(name=name,nameLocation='end' if i%2==0 else 'start',nameGap=14,nameRotate=0,
                nameTextStyle=dict(fontSize=11,fontWeight='600',align='left' if i==0 else 'right' if i==len(labels)-1 else 'center',width=slot,overflow='break',lineHeight=14),
                axisLabel=dict(fontSize=10,margin=5,hideOverlap=True,formatter=library_js("function(v,i){if(typeof v!=='number')return v;if(i%2)return '';var a=Math.abs(v);return a!==0&&(a>=10000||a<.01)?v.toExponential(1).replace('e+','e'):String(Number(v.toPrecision(3)));}"))) for i,name in enumerate(wrapped)]))
    out=[make(390,dict(maxWidth=420)),make(768,dict(minWidth=421,maxWidth=800))]
    if len(labels)>=8:
        longest=max(map(len,labels));side=168 if longest>22 else 132 if longest>16 else 104 if longest>12 else 44
        out.append(dict(query=dict(minWidth=801),option=dict(
            parallel=dict(layout='horizontal',left=side,right=side,top=144+(28 if grouped else 0),bottom=46),
            parallelAxis=[dict(name=_wrap_name(name,12),nameLocation='end',nameRotate=0,nameGap=16,
                nameTextStyle=dict(width=72,align='center',overflow='break',lineHeight=14,fontSize=11),
                axisLabel=dict(fontSize=11,margin=10,formatter=library_js('function(v){return v;}'))) for name in labels])))
    return out


def Parallel(dt: Any=None, variables: list[str] | None=None, id: str | None=None, group: str | None=None, *, data=None, title=None, labels: list[str] | None=None, line_width: float=1.5, opacity: float=0.45, display: Any=None, **settings):
    """Supplied observations on one axis per variable. Axes are not normalized.

    Missing coordinates are refused because a parallel line would bridge them.
    ``Parallel(data, variables)`` is the same chart as ``Parallel(dt, variables)``.
    """
    dt=_pick(dt, data, 'data')
    if not isinstance(variables, (list, tuple)) or len(variables)<2 or any(not isinstance(name, str) or not name for name in variables):
        raise VIError('VI_PARALLEL: select at least two variable names')
    if len(set(variables))!=len(variables):
        raise VIError('VI_PARALLEL: variable names must be distinct')
    shown=list(variables) if labels is None else list(labels)
    if len(shown)!=len(variables) or any(not isinstance(name, str) for name in shown):
        raise VIError('VI_PARALLEL: supply one display label per variable')
    width=_finite(line_width, 'VI_PARALLEL: line_width must be finite and positive')
    alpha=_finite(opacity, 'VI_PARALLEL: opacity must be finite')
    if width<=0 or not 0<=alpha<=1:
        raise VIError('VI_PARALLEL: line_width must be positive and opacity must be from 0 to 1')
    from .group_display import compose_groups
    child=dict(settings)
    child.update(variables=list(variables), id=id, labels=labels, line_width=line_width, opacity=opacity, title=title)
    presented=compose_groups(lambda part, **kw: Parallel(data=part, **kw), dt, group, display, child, series=True, family='Parallel')
    if presented is not None:
        return presented
    d=frame(dt)
    need_columns(d, list(variables)+([id] if id else [])+([group] if group else []))
    if d.height<1:
        raise VIError('VI_PARALLEL: supply at least one observation')
    source={};categories={}
    for name in variables:
        values=_column(d, name)
        dtype=d.schema[name]
        if dtype==pl.String or dtype==pl.Categorical or isinstance(dtype,pl.Enum):
            if any(v is None for v in values):raise VIError('VI_PARALLEL: a missing coordinate would be bridged; supply complete rows or another view')
            source[name]=values
            categories[name]=dtype.categories.to_list() if isinstance(dtype,pl.Enum) else list(dict.fromkeys(values))
            continue
        cleaned=[]
        for value in values:
            if value is None:
                raise VIError('VI_PARALLEL: a missing coordinate would be bridged; supply complete rows or another view')
            cleaned.append(_finite(value, 'VI_PARALLEL: variables must be plain finite numbers'))
        source[name]=cleaned
    if id:
        identities=_column(d, id)
        if any(value is None or isinstance(value, (list, dict)) for value in identities):
            raise VIError('VI_PARALLEL: identities must be atomic')
        source[id]=identities
    cohorts=None
    if group:
        labels_g=_column(d, group)
        if any(value is None or isinstance(value, (list, dict)) for value in labels_g):
            raise VIError('VI_PARALLEL: cohort labels must be present and atomic')
        source[group]=labels_g
        cohorts=[]
        for value in labels_g:
            if value not in cohorts:
                cohorts.append(value)
    datasets=[dict(id='ensemble-source', dimensions=list(source), source=source)]
    encode={f'dim{i}': name for i, name in enumerate(variables)}
    if id:
        encode['itemName']=id
    default_ink=width==1.5 and alpha==0.45
    if cohorts is None:
        ink=_parallel_ink(d.height) if default_ink else dict(width=width, opacity=alpha)
        series=[dict(id='ensemble-1', name='Supplied ensemble', type='parallel', parallelIndex=0, datasetIndex=0,
                     encode=encode, smooth=False, lineStyle=ink, inactiveOpacity=0.05, activeOpacity=0.9,
                     emphasis=dict(lineStyle=dict(width=3.2, opacity=1)))]
    else:
        series=[]
        for i, value in enumerate(cohorts, start=1):
            rows=sum(item==value for item in source[group])
            ink=_parallel_ink(rows) if default_ink else dict(width=width, opacity=alpha)
            datasets.append(dict(id=f'ensemble-group-{i}', fromDatasetId='ensemble-source',
                                 transform=dict(type='filter', config={'dimension': group, '=': value})))
            series.append(dict(id=f'ensemble-{i}', name=str(value), type='parallel', parallelIndex=0, datasetIndex=i,
                               encode=encode, smooth=False, lineStyle=ink, inactiveOpacity=0.05, activeOpacity=0.9,
                               emphasis=dict(lineStyle=dict(width=3.2, opacity=1))))
    longest=max((len(name) for name in shown), default=0)
    n=len(shown)
    name_size=11 if n>=10 else 12 if n>=6 else 13
    name_width=72 if n>=8 else 108 if longest>18 else 96 if longest>12 else 140
    gap=16 if longest>16 else 12
    side=168 if longest>22 else 132 if longest>16 else 104 if longest>12 else None
    grouped=cohorts is not None
    top=144
    if grouped:
        top+=28
    if longest>16:
        top+=22
    option=dict(animation=False, legend=dict(show=grouped, type='scroll', top=112),
                tooltip=dict(trigger='item', confine=True, formatter=library_js(
                    "function(p){var columns=%s;var labels=%s;var row=p.data;var lines=[];var head='';"
                    "if(p.seriesName)head=String(p.seriesName);if(p.name)head=head?(head+' · '+p.name):String(p.name);"
                    "if(head)lines.push(head);for(var i=0;i<columns.length;i++){var value;if(row&&Object.prototype.toString.call(row)==='[object Object]')value=row[columns[i]];"
                    "else if(Object.prototype.toString.call(row)==='[object Array]'){var enc=p.encode||{};var idx=enc['dim'+i];if(Object.prototype.toString.call(idx)==='[object Array]')idx=idx[0];if(typeof idx!=='number')idx=i;value=row[idx];}"
                    "if(value===undefined||value===null)continue;lines.push(labels[i]+': '+value);}return lines.join('<br/>');}"
                    % (json.dumps(list(variables)), json.dumps(shown)))),
                parallel=dict(left=side or (44 if n>=8 else 68), right=side or (24 if n>=8 else 72), top=top, bottom=46),
                parallelAxis=[dict(dim=i, name=name, type='value', nameGap=gap, scale=True,
                                   nameTextStyle=dict(fontWeight='600', textShadowBlur=0, textShadowOffsetX=0, textShadowOffsetY=0, fontSize=name_size, width=name_width, overflow='break' if longest>12 else 'none'),
                                   axisLine=dict(show=True, lineStyle=dict(width=1.25)),
                                   axisTick=dict(show=True), axisLabel=dict(hideOverlap=True, margin=10), splitLine=dict(show=False))
                              for i, name in enumerate(shown)],
                dataset=datasets, series=series,
                title=dict(text='Parallel coordinates', subtext='Each axis keeps its supplied range. Values are not normalized.'),
                aria=dict(enabled=True, decal=dict(show=False)))
    for i,name in enumerate(variables):
        if name in categories:option['parallelAxis'][i].update(type='category',data=categories[name])
    if 'media' not in (settings.get('native') or {}):
        option['media']=_parallel_media(shown, grouped, title)
    chart=_chart(option, 'Parallel', {'data': d}, dict(variables=list(variables), id=id, group=group),
                 args=dict(labels=shown, line_width=width, opacity=alpha), title=title if title is not None else 'Parallel coordinates', **settings)
    return _note(chart, 'Supplied observations on native display axes; no numerical normalization')


def _hierarchy(dt, roots, label, additive):
    if additive is not True:
        raise VIError('VI_HIERARCHY: area requires declared additive values')
    if not isinstance(roots, (list, tuple)) or not roots or any(not isinstance(name, str) or not name for name in roots):
        raise VIError('VI_HIERARCHY: supply the parentless ids as nonempty text')
    if len(set(roots))!=len(roots):
        raise VIError('VI_HIERARCHY: roots must be unique')
    d=frame(dt)
    need_columns(d, ['id', 'parent', 'value']+([label] if label else []))
    if d.height<1:
        raise VIError('VI_HIERARCHY: supply at least one node')
    ids=_column(d, 'id')
    parents=_column(d, 'parent')
    values=_column(d, 'value')
    names=_column(d, label) if label else ids
    if any(not isinstance(name, str) or not name for name in ids):
        raise VIError('VI_HIERARCHY: ids must be nonempty text')
    if len(set(ids))!=len(ids):
        raise VIError('VI_HIERARCHY: ids must be unique')
    known=set(ids)
    parentless=[]
    for ident, parent in zip(ids, parents):
        if parent is None:
            parentless.append(ident)
            continue
        if not isinstance(parent, str) or parent not in known:
            raise VIError('VI_HIERARCHY: every parent must be null or a supplied id')
    if set(parentless)!=set(roots):
        raise VIError('VI_HIERARCHY: roots must equal the parentless ids')
    index={ident: i for i, ident in enumerate(ids)}
    parent_at=[None if parent is None else index[parent] for parent in parents]
    state=[0]*len(ids)
    for start in range(len(ids)):
        if state[start]:
            continue
        at=start
        path=[]
        while at is not None and state[at]==0:
            state[at]=1
            path.append(at)
            at=parent_at[at]
        if at is not None and state[at]==1:
            raise VIError('VI_HIERARCHY: the parent links contain a cycle')
        for item in path:
            state[item]=2
    cleaned=[]
    children={ident: [] for ident in ids}
    for ident, parent, value, name in zip(ids, parents, values, names):
        number=_finite(value, 'VI_HIERARCHY: node values must be finite')
        if number<0:
            raise VIError('VI_HIERARCHY: area values must be nonnegative')
        if not isinstance(name, str) or not name:
            raise VIError('VI_HIERARCHY: labels must be nonempty text')
        cleaned.append(number)
        if parent is not None:
            children[parent].append(ident)
    for ident, number in zip(ids, cleaned):
        kids=[cleaned[index[child]] for child in children[ident]]
        if kids and sum(kids)>number:
            raise VIError('VI_HIERARCHY: child values exceed the supplied parent; nothing is rebalanced')
    if not any(number>0 for ident, number in zip(ids, cleaned) if ident in set(roots)):
        raise VIError('VI_HIERARCHY: a root value must be positive')
    return d, ids, parents, cleaned, [names[i] if label else ids[i] for i in range(len(ids))], children


def _hierarchy_tree(ids, names, values, children, roots, hide_branch_label: bool):
    index={ident: i for i, ident in enumerate(ids)}
    def node(ident):
        item=dict(id=ident, name=names[index[ident]], value=values[index[ident]])
        kids=children[ident]
        if kids:
            item['children']=[node(child) for child in kids]
            if hide_branch_label:
                item['label']=dict(show=False)
        return item
    return [node(ident) for ident in roots]


def _depth(ids, parents) -> int:
    index={ident: i for i, ident in enumerate(ids)}
    memo={}
    def walk(i):
        if i in memo:
            return memo[i]
        parent=parents[i]
        memo[i]=1 if parent is None else walk(index[parent])+1
        return memo[i]
    return max(walk(i) for i in range(len(ids)))


def _hierarchy_chart(kind, d, ids, parents, values, names, children, roots, label, title, settings):
    n=len(ids)
    depth=_depth(ids, parents)
    formatter='{b}' if kind=='sunburst' and n>60 else '{b}\n{c}'
    size=10 if n>60 else 11 if n>24 else None
    series=dict(id='vi:'+kind, type=kind, data=_hierarchy_tree(ids, names, values, children, roots, kind=='treemap'),
                label=dict(show=True, fontWeight='600', formatter=formatter, overflow='truncate'),
                labelLayout=dict(hideOverlap=True), top=92, bottom=28,
                emphasis=dict(focus='descendant' if kind=='treemap' else 'ancestor'),
                blur=dict(itemStyle=dict(opacity=0.4)), selectedMode='single', sort=None)
    if size is not None:
        series['label']['fontSize']=size
    if kind=='treemap':
        series.update(visibleMin=0, childrenVisibleMin=0, squareRatio=1.15, roam=False, nodeClick='zoomToNode', bottom=40,
                      breadcrumb=dict(show=True, bottom=6, height=22, emptyItemWidth=8,
                                      itemStyle=dict(borderWidth=0, textStyle=dict(fontWeight='600', fontSize=12))),
                      upperLabel=dict(show=True, height=22, fontWeight='600', formatter='{b}', overflow='truncate'))
        if size is not None:
            series['upperLabel']['fontSize']=size
        narrow=dict(top=108, bottom=36, label=dict(fontSize=11, formatter='{b}', overflow='truncate'), upperLabel=dict(fontSize=10), breadcrumb=dict(height=18, bottom=2))
    else:
        inner='4%' if depth>=6 else '8%' if depth>=4 else '12%'
        outer='86%' if depth>=6 else '82%' if depth>=4 else '78%'
        angle=14 if n>60 else 10 if n>24 else 6
        series.update(radius=[inner, outer], center=['50%', '54%'], nodeClick='rootToNode')
        series['label']['minAngle']=angle
        series['minAngle']=angle
        narrow=dict(top=100, radius=['8%', '70%'], center=['50%', '56%'], label=dict(fontSize=10, minAngle=12))
    option=dict(series=[series], tooltip=dict(trigger='item', confine=True, formatter='{b}: {c}'),
                aria=dict(enabled=True, decal=dict(show=False)),
                title=dict(subtext='Supplied additive values. Sibling order is the input order.'))
    if 'media' not in (settings.get('native') or {}):
        option['media']=_narrow(narrow)
    chart=_chart(option, 'Treemap' if kind=='treemap' else 'Sunburst', {'data': d},
                 dict(label=label), args=dict(roots=list(roots), additive=True), title=title, **settings)
    return _note(chart, 'Declared additive hierarchy; parent values, roots, and sibling order retained')


def Treemap(dt: Any=None, roots: list[str] | None=None, label: str | None=None, *, data=None, title=None, additive: bool=True, **settings):
    """Area is the supplied value. `roots` names every parentless id.

    Columns are `id`, `parent`, and `value`. Child mass may not exceed its parent.
    ``Treemap(data, roots)`` is the same chart as ``Treemap(dt, roots)``.
    """
    dt=_pick(dt, data, 'data')
    if roots is None:
        raise VIError('VI_ARGUMENT: supply roots')
    prepared=_hierarchy(dt, roots, label, additive)
    return _hierarchy_chart('treemap', *prepared, roots, label, title, settings)


def Sunburst(dt: Any=None, roots: list[str] | None=None, label: str | None=None, *, data=None, title=None, additive: bool=True, **settings):
    """Rings are the supplied hierarchy. Radius is depth, not a second measurement.

    ``Sunburst(data, roots)`` is the same chart as ``Sunburst(dt, roots)``.
    """
    dt=_pick(dt, data, 'data')
    if roots is None:
        raise VIError('VI_ARGUMENT: supply roots')
    prepared=_hierarchy(dt, roots, label, additive)
    return _hierarchy_chart('sunburst', *prepared, roots, label, title, settings)


def _state_table(states, id_name, label_name):
    d=frame(states)
    need_columns(d, [id_name, label_name])
    ids=d[id_name].to_list()
    labels=d[label_name].to_list()
    if not ids or any(not isinstance(value, str) or not value for value in ids) or len(set(ids))!=len(ids):
        raise VIError('VI_TRANSITION: state ids must be unique nonempty text')
    if any(not isinstance(value, str) or not value for value in labels):
        raise VIError('VI_TRANSITION: state labels must be nonempty text')
    return d, ids, labels


def TransitionBoard(states: Any, transitions: Any, *, id: str='id', label: str='label', source: str='source', target: str='target', value: str='value', holding: Any=None, populations: Any=None, focus: str | None=None, columns: int=2, title=None, **settings):
    """Matrix and directed view of supplied state changes.

    Self-transitions stay in the matrix and are omitted from the arcs.
    Absent cells are not drawn as zero. This is the opt-in board; Transitions()
    remains the single directed chart.
    """
    if isinstance(columns, bool) or not isinstance(columns, int) or columns<1:
        raise VIError('VI_TRANSITION: columns requires a positive integer')
    nodes, ids, labels=_state_table(states, id, label)
    edges=frame(transitions)
    need_columns(edges, [source, target, value])
    src=edges[source].to_list(); dst=edges[target].to_list(); weights=edges[value].to_list()
    known=set(ids)
    pairs=[]
    finite=[]
    for a, b, weight in zip(src, dst, weights):
        if a not in known or b not in known:
            raise VIError('VI_TRANSITION: every endpoint must be a supplied state id')
        if (a, b) in pairs:
            raise VIError('VI_TRANSITION: one supplied value per state pair; nothing is aggregated')
        pairs.append((a, b))
        if weight is not None:
            finite.append(_finite(weight, 'VI_TRANSITION: a transition value must be finite or null'))
    if focus is not None and focus not in known:
        raise VIError('VI_TRANSITION: focus must be one supplied state id')
    lo, hi=(min(finite), max(finite)) if finite else (0, 1)
    where={ident: i for i, ident in enumerate(ids)}
    cells=[]
    for i, ((a, b), weight) in enumerate(zip(pairs, weights)):
        style=dict(borderWidth=2 if focus is not None and a==focus else 0)
        cells.append(dict(name=f'{labels[where[a]]} -> {labels[where[b]]}', value=[where[b], where[a], weight], itemStyle=style))
    matrix_option=dict(animation=False,
                       title=dict(text=title or 'Transition matrix', subtext='Supplied transition values. Absent cells are not zero.'),
                       grid=dict(left=88, right=28, top=84, bottom=96, containLabel=True),
                       tooltip=dict(trigger='item', confine=True, formatter='{b}: {c}'),
                       xAxis=dict(type='category', name='To', nameLocation='middle', nameGap=28, data=labels),
                       yAxis=dict(type='category', name='From', nameLocation='middle', nameGap=48, data=labels, inverse=True),
                       visualMap=dict(min=lo, max=hi, calculable=False, orient='horizontal', left='center', bottom=8,
                                      text=[str(hi), str(lo)]),
                       series=[dict(id='vi:transition-matrix', type='heatmap', data=cells, label=dict(show=True))])
    matrix=_chart(matrix_option, 'Heatmap', {'states': nodes, 'transitions': edges}, title=matrix_option['title']['text'], **dict(settings))
    matrix._metadata=dict(matrix._metadata, meaning='Supplied transition cells. Absent pairs are omitted, not filled with zero.',
                          focus=focus, self_rows=[i for i, (a, b) in enumerate(pairs) if a==b])
    accent=(matrix.option.get('color') or ['#1d4e89'])
    accent=accent[0] if isinstance(accent, list) and accent and isinstance(accent[0], str) else '#1d4e89'
    for cell in matrix.option['series'][0]['data']:
        if cell['itemStyle']['borderWidth']:
            cell['itemStyle']['borderColor']=accent
    marks=[]
    links=[]
    for i, ident in enumerate(ids):
        mark=dict(id=ident, name=labels[i], symbol='roundRect', symbolSize=40 if focus==ident else 26)
        marks.append(mark)
    for (a, b), weight in zip(pairs, weights):
        if a==b:
            continue
        link=dict(source=a, target=b, lineStyle=dict(width=2, curveness=0.42 if where[a]<where[b] else -0.42))
        if weight is not None:
            link['value']=weight
        if focus is None or a==focus:
            link['lineStyle']['color']=accent
        links.append(link)
    network_option=dict(animation=False, tooltip=dict(trigger='item', confine=True),
                        title=dict(text='Directed transitions', subtext='Self-transitions remain in the matrix.'),
                        series=[dict(id='vi:transition-arcs', type='graph', layout='circular', roam=True, data=marks, links=links,
                                     edgeSymbol=['none', 'arrow'], edgeSymbolSize=10,
                                     label=dict(show=True, position='bottom', distance=8, fontWeight='600'),
                                     edgeLabel=dict(show=True, formatter='{c}', fontSize=12, fontWeight='600'),
                                     emphasis=dict(focus='adjacency'),
                                     left=36, right=36, top=96, bottom=56)])
    network=_chart(network_option, 'Transitions', {'states': nodes, 'transitions': edges}, title=network_option['title']['text'], **dict(settings))
    views=[matrix, network]
    view_titles=[matrix.option.get('title', {}).get('text') or 'Transition matrix', 'Directed transitions']

    def curves(table, coordinate, heading, meaning):
        frame_table=frame(table)
        need_columns(frame_table, ['state', coordinate, 'value'])
        states_c=frame_table['state'].to_list()
        xs=frame_table[coordinate].to_list()
        ys=frame_table['value'].to_list()
        if any(state not in known for state in states_c):
            raise VIError('VI_TRANSITION: every curve state must be in the registry')
        for x, y in zip(xs, ys):
            if x is not None:
                _finite(x, 'VI_TRANSITION: curve coordinates must be finite or null')
            if y is not None:
                _finite(y, 'VI_TRANSITION: curve values must be finite or null')
        grouped=[]; position={}
        for i, state in enumerate(states_c):
            if focus is not None and state!=focus:
                continue
            if state not in position:
                position[state]=len(grouped)
                grouped.append([state, []])
            grouped[position[state]][1].append(i)
        series=[]
        for state, rows in grouped:
            series.append(dict(id='vi:transition-'+state, name=labels[where[state]], type='line', smooth=False, connectNulls=False,
                               showSymbol=True, data=[[xs[i], ys[i]] for i in rows]))
        option=dict(animation=False, legend=dict(type='scroll', top=36), tooltip=dict(trigger='axis', confine=True),
                    title=dict(text=heading, subtext=meaning if series else 'No supplied observations for this state'),
                    grid=dict(left=24, right=24, top=84, bottom=48, containLabel=True),
                    xAxis=dict(type='value', name=coordinate, nameLocation='middle', nameGap=32),
                    yAxis=dict(type='value', name='value'), series=series or [dict(type='line', data=[])])
        chart=_chart(option, 'Lines', {'states': nodes, 'curve': frame_table}, title=heading, **dict(settings))
        return _note(chart, meaning)

    if holding is not None:
        views.append(curves(holding, 'duration', 'Holding-time observations', 'Supplied holding times. They are not playback dwells.'))
        view_titles.append('Holding-time observations')
    if populations is not None:
        views.append(curves(populations, 'time', 'Supplied state populations', 'Supplied population counts. No interpolation is added.'))
        view_titles.append('Supplied state populations')
    # Every child retains the same prepared-data contract as its construction.
    datasets={'states':nodes,'transitions':edges}
    if holding is not None:datasets['holding']=frame(holding)
    if populations is not None:datasets['populations']=frame(populations)
    for i,chart in enumerate(views):
        args=dict(id=id,label=label,source=source,target=target,value=value,focus=focus,part=i,title=chart.option.get("title",{}).get("text"))
        args.update({name:{'data_ref':name} for name in datasets})
        chart._datasets=datasets
        chart._recipe.update(family='transition_view',data=None,mapping={},args=args)
    return Display(*views, columns=columns, titles=view_titles, height=settings.get('height', 480))


def _transition_view(states,transitions,*,part=0,title=None,**settings):
    board=TransitionBoard(states,transitions,**settings)
    if type(part) is not int or not 0<=part<len(board.charts):
        raise VIError('VI_TRANSITION: unavailable supplied view')
    return board.charts[part].customize(title=title) if title is not None else board.charts[part]
