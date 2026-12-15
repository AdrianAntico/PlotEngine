"""PlotEngine construction/update compiler over the retained native engine."""
from __future__ import annotations
from dataclasses import dataclass
from copy import deepcopy, copy
from threading import local
import re, math
from ._configuration import UNSET,ComponentsParams,Configuration,SCHEMA,_native,_configuration,_shape_matches,_resolve_target,_has_assignments
from .design import merge, native_overlay

@dataclass(frozen=True)
class _Layer:
    family:str
    y:str|tuple[str,...]
    axis:int
    id:str|None
    name:str|None
    option:dict

def _items(value,name):
    if isinstance(value,Configuration):return [value]
    if isinstance(value,(list,tuple)) and all(isinstance(x,Configuration) for x in value):return list(value)
    raise TypeError(name+' requires a typed '+name+' value or ordered collection')

_DIRECT_AXES={'xAxis','yAxis','angleAxis','radiusAxis','singleAxis','parallelAxis'}
_ENGINE_AXIS_ID=re.compile(r'^pe-[A-Za-z0-9]+-\d+$')

def _axis_entries(config):
    """One vectorized AxisParams, or one direct role constructor, as (role, index, child)."""
    if isinstance(config,Configuration) and config._name in _DIRECT_AXES:
        index=config._values.get('index',0)
        return [(config._name,index,config)]
    if not isinstance(config,Configuration) or config._name!='axis':raise TypeError('axis requires AxisParams(...)')
    found=[]
    for key,value in config._values.items():
        items=list(value) if isinstance(value,(list,tuple)) else [value]
        for item in items:
            index=item._values.get('index',0)
            if type(index) is not int or isinstance(index,bool) or index<0:raise ValueError(key+' index is a zero-based nonnegative integer')
            found.append((key,index,item))
    return found

def _axis_original(option,key):
    original=option.get(key,[])
    if isinstance(original,dict):return [original]
    if isinstance(original,list):return original
    return []

def _apply_axis_roles(option,root,config):
    grouped={}
    for key,index,item in _axis_entries(config):
        grouped.setdefault(key,[]).append((index,item))
    for key,pairs in grouped.items():
        if key in root:raise ValueError(key+' is configured by both AxisParams and a direct axis constructor')
        if key not in option and key not in root:raise ValueError(key+' is not an axis on this chart')
        original=_axis_original(option,key)
        natives=[item.native() for _,item in pairs]
        supplied=[native.get('id') for native in natives]
        if any(item is not None for item in supplied) and any(item is None for item in supplied):raise ValueError(key+' ids must identify every targeted axis, or none of them')
        resolved=[]
        for (index,item),native,supplied_id in zip(pairs,natives,supplied):
            if supplied_id is not None:
                hits=[i for i,axis in enumerate(original) if isinstance(axis,dict) and axis.get('id')==supplied_id]
                if len(hits)>1:raise ValueError(key+' id '+str(supplied_id)+' matches more than one axis')
                if len(hits)==1:index=hits[0]
                else:
                    slot=original[index] if index<len(original) and isinstance(original[index],dict) else None
                    existing=None if slot is None else slot.get('id')
                    if existing and not _ENGINE_AXIS_ID.match(str(existing)):raise ValueError(key+' id '+str(supplied_id)+' does not match an existing axis')
            if index>len(original):raise ValueError(key+' index '+str(index)+' skips an axis')
            if index==len(original):
                native=dict(native)
                if 'type' not in native:
                    sibling=original[0] if original and isinstance(original[0],dict) else {}
                    native['type']=sibling.get('type','value')
                original=original+[{'type':native['type']}]
            resolved.append((index,native))
        if len({index for index,_ in resolved})!=len(resolved):raise ValueError('duplicate '+key+' target')
        # Cover every existing slot. An empty object keeps that axis unchanged.
        width=len(original)
        parts=[{} for _ in range(width)]
        for index,native in resolved:parts[index]=native
        single=option.get(key)
        root[key]=parts[0] if width==1 and isinstance(single,dict) else parts

def _anchor_line_labels(option,patch):
    """ECharts anchors line and area labels on a symbol graphic.

    The line default hides symbols, which also hides an explicit label. Give
    that label an anchor. Visible markers stay only when the caller asked for
    them; an explicit showSymbol false keeps markers hidden via a zero size.
    """
    series=_series(option)
    incoming=_series(patch) if isinstance(patch,dict) else []
    changed=False
    for i,s in enumerate(series):
        if not isinstance(s,dict) or s.get('type')!='line':continue
        label=s.get('label')
        if not isinstance(label,dict) or label.get('show') is not True:continue
        inc=incoming[i] if i<len(incoming) and isinstance(incoming[i],dict) else {}
        explicit_symbol='showSymbol' in inc
        explicit_size='symbolSize' in inc
        hidden=explicit_symbol and inc.get('showSymbol') is False
        if hidden or (not explicit_symbol and s.get('showSymbol') is not True):
            s['showSymbol']=True
            if not explicit_size:s['symbolSize']=0
            label.setdefault('position','top')
            s['label']=label
            changed=True
    if changed and isinstance(option.get('series'),list):option['series']=series
    return option

def _present(values):return {k:v for k,v in values.items() if v is not UNSET}

def _layer(family,values):
    values=_present(values);y=values.pop('y',None);axis=values.pop('axis',0);identity=values.pop('id',None);name=values.pop('name',None)
    dimensions={'CandlestickLayer':4,'BoxplotLayer':5}.get(family)
    if dimensions:
        if not isinstance(y,(list,tuple)) or len(y)!=dimensions or any(not isinstance(v,str) or not v for v in y) or len(set(y))!=dimensions:raise ValueError(family+'.y requires '+str(dimensions)+' distinct supplied columns in native order')
        y=tuple(y)
    elif not isinstance(y,str) or not y:raise ValueError(family+'.y requires one supplied column')
    if type(axis) is not int or axis<0:raise ValueError('Layer axis uses a native zero-based nonnegative integer')
    if identity is not None and not isinstance(identity,str):raise TypeError('Layer id must be a stable string')
    rec=SCHEMA['public_api']['charts'][family];option={}
    for k,v in values.items():
        if k in rec['components']:
            if v is not None and (not isinstance(v,Configuration) or v._name!=k):raise TypeError(k+' requires '+k+'(...)')
            option[rec['components'][k]]=None if v is None else v.native()
        else:option[k]=_native(v)
    bad=[k for k,v in option.items() if not _supports_native_property(rec['native'],k,v)]
    if bad:raise ValueError(family+' properties not applicable: '+','.join(bad))
    return _Layer(family,y,axis,identity,name,option)

def _series(option):
    value=option.get('series',[])
    return value if isinstance(value,list) else [value]

def _supports_native_property(kind,key,value):
    spec=SCHEMA['nodes'].get(SCHEMA['series_types'].get(kind),{}).get('keys',{}).get(key)
    return spec is not None and (value is None or not spec.get('accepted_shapes') or _shape_matches(value,spec['accepted_shapes'],missing=key in ('data','coord')))

def _validate_label_dimensions(option, patch):
    # Validate only declared metadata; never scan observations or infer encodings.
    datasets=option.get('dataset',[])
    if isinstance(datasets,dict):datasets=[datasets]
    for original,changes in zip(_series(option),patch.get('series') or []):
        index=original.get('datasetIndex',0)
        dataset=next((d for d in datasets if d.get('id')==original.get('datasetId')),None) if 'datasetId' in original else (datasets[index] if isinstance(index,int) and 0<=index<len(datasets) else None)
        dimensions=original.get('dimensions') or (dataset or {}).get('dimensions')
        if not dimensions:continue
        names=[d.get('name') if isinstance(d,dict) else d for d in dimensions]
        def visit(value):
            if not isinstance(value,dict):return
            for key,item in value.items():
                if key=='formatter' and isinstance(item,str):
                    for ref in re.findall(r'\{@([^}]+)\}',item):
                        valid=ref in names or (re.fullmatch(r'\[\d+\]',ref) and int(ref[1:-1])<len(names))
                        if not valid:raise ValueError('Label formatter references an unencoded dimension: '+ref)
                elif key in ('label','endLabel','emphasis','blur','select'):visit(item)
        visit(changes)

def _patch(option,values,components):
    values=_present(values);root={};common={};axes=[];targeted=[]
    if 'aspect' in values:
        if not any(s.get('id')=='supplied-vectors' for s in _series(option)):raise ValueError('aspect is supported by planar Vectors only')
        if values['aspect'] not in ('equal','auto'):raise ValueError('Vectors.aspect requires equal or auto')
        root['viEqualUnit']=values['aspect']=='equal'

    for k,v in values.items():
        if k in ('data','x','y','y_axis','group','display','keys','selection_group','layers','theme','width','height','chart','view','timeout','name','extends','replacement','replaceMerge','_applicable_types','columns','widths','breakpoints','min_column','row_height','aspects','aspect'):continue
        if k=='axis':
            if v is None:raise ValueError('AxisParams.axis requires the axis types to configure')
            if isinstance(v,(list,tuple)) or (isinstance(v,ComponentsParams)):raise TypeError('AxisParams is one vectorized configuration, not a list or ComponentsParams')
            if not isinstance(v,Configuration) or v._name!='axis':raise TypeError('AxisParams requires AxisParams(...)')
            axes.append(v);continue
        if k in _DIRECT_AXES:
            if not isinstance(v,Configuration) or v._name!=k:raise TypeError(k+' requires its matching axis constructor')
            axes.append(v);continue
        if k=='series':targeted.extend(_items(v,'series'));continue
        if k in SCHEMA['public_api']['root_components']:
            native=SCHEMA['public_api']['root_components'][k];spec=SCHEMA['nodes']['EChartsOption']['keys'][native]
            aliases={name for name,path in SCHEMA['public_api']['root_components'].items() if path==native}
            if k=='dataZoom':aliases.update(('insideZoom','sliderZoom'))
            if native in root:raise ValueError('Multiple configurations target '+native+'; use one ordered typed component collection')
            if v is None:root[native]=None;continue
            if isinstance(v,Configuration):
                if v._name not in aliases:raise TypeError(k+' requires a typed native '+native+' component')
                actual=v.native()
                actual=[actual] if set(spec.get('value_domains',{}))=={'array'} else actual
                if spec.get('accepted_shapes') and not _shape_matches(actual,spec['accepted_shapes']):raise ValueError(k+' properties not applicable to native '+native)
                root[native]=actual
            elif isinstance(v,(list,tuple)) and (spec.get('array') or spec.get('component_array')):
                if not all(isinstance(c,Configuration) and c._name in aliases for c in v):raise TypeError(k+' requires an ordered collection of '+k+'(...)')
                root[native]=[c.native() for c in v]
                if spec.get('accepted_shapes') and not _shape_matches(root[native],spec['accepted_shapes']):raise ValueError(k+' collection properties not applicable to native '+native)
            else:raise TypeError(k+' requires '+k+'(...)'+(' or an ordered typed collection' if spec.get('array') else ''))
            continue
        if k in components:
            if v is not None and (not isinstance(v,Configuration) or v._name!=k):raise TypeError(k+' requires '+k+'(...)')
            common[components[k]]=None if v is None else v.native()
        elif k in SCHEMA['nodes']['EChartsOption']['keys']:
            root[k]=_native(_configuration('option',{k:v})[k])
        else:common[k]=_native(v)
    applicable=values.get('_applicable_types') or [s.get('type') for s in _series(option)]
    allowed_common=set().union(*(set(SCHEMA['nodes'].get(SCHEMA['series_types'].get(t),{}).get('keys',{})) for t in applicable))
    bad=set(common)-allowed_common
    if bad:raise ValueError('Configuration properties not applicable to existing series: '+','.join(sorted(bad)))
    incompatible=[k for k,v in common.items() if not any(_supports_native_property(kind,k,v) for kind in applicable)]
    if incompatible:raise ValueError('Nested configuration not applicable to existing series: '+','.join(incompatible))
    entries={}
    for i,s in enumerate(_series(option)):
        native=SCHEMA['series_types'].get(s.get('type'));allowed=SCHEMA['nodes'].get(native,{}).get('keys',{})
        selected={k:v for k,v in common.items() if k in allowed and _supports_native_property(s.get('type'),k,v)}
        if selected:entries[i]=dict(id=s['id'],**selected) if s.get('id') else selected
    for config in targeted:
        if config._name!='series':raise TypeError('series requires SeriesParams(...)')
        selector=config._values.get('target');native_series=_series(option)
        targets=list(selector) if isinstance(selector,(list,tuple)) else [selector]
        if not isinstance(selector,(list,tuple)) and _has_assignments(config):raise ValueError('Per-target values require an explicit multiple series target')
        indices=list(range(len(native_series))) if selector is None else []
        if selector is None:targets=[s.get('id') or s.get('name') for s in native_series]
        else:
            for name in targets:
                hits=[i for i,s in enumerate(native_series) if s.get('id')==name]
                if not hits:hits=[i for i,s in enumerate(native_series) if s.get('name')==name]
                if len(hits)!=1:raise ValueError('series target is absent or ambiguous; use an exact stable id')
                if hits[0] in indices:raise ValueError('Duplicate resolved series target identity')
                indices.append(hits[0])
        for at,i in enumerate(indices):
            resolved=_resolve_target(config,targets,at)
            native=SCHEMA['series_types'].get(native_series[i].get('type'));allowed=SCHEMA['nodes'].get(native,{}).get('keys',{})
            patch=resolved.native();bad=set(patch)-set(allowed)
            if bad:raise ValueError('series properties not applicable to '+str(native_series[i].get('type'))+': '+','.join(sorted(bad)))
            incompatible=[k for k,v in patch.items() if not _supports_native_property(native_series[i].get('type'),k,v)]
            if incompatible:raise ValueError('series nested properties not applicable to '+str(native_series[i].get('type'))+': '+','.join(incompatible))
            entries[i]=merge(entries.get(i,dict(id=native_series[i]['id']) if native_series[i].get('id') else {}),patch)
    if entries:
        # Address by stable id. No data/encode arrays are copied into a presentation patch.
        root['series']=[entries.get(i,{}) for i in range(max(entries)+1)]
    claimed=set()
    for config in axes:
        keys={key for key,_,_ in _axis_entries(config)}
        overlap=keys&claimed
        if overlap:raise ValueError(', '.join(sorted(overlap))+' is configured by both AxisParams and a direct axis constructor')
        claimed.update(keys)
        _apply_axis_roles(option,root,config)
    # Keep required supplied/source context visible when a local subtitle is authored.
    authored=root.get('title');prior=option.get('title')
    if isinstance(prior,list):prior=prior[0] if len(prior)==1 else None
    if isinstance(authored,dict) and isinstance(prior,dict):
        local=authored.get('subtext');required=prior.get('subtext')
        if isinstance(local,str) and isinstance(required,str) and required and required not in local:authored['subtext']=local+'\n'+required
    _validate_label_dimensions(option,root)
    return root

def _nested_presentations(patch):
    base=patch.get('baseOption')
    if isinstance(base,dict):yield base
    for option in patch.get('options') or []:
        if isinstance(option,dict):yield option
    media=patch.get('media') or []
    if isinstance(media,dict):media=[media]
    for branch in media:
        if isinstance(branch,dict) and isinstance(branch.get('option'),dict):yield branch['option']


def _host_dimensions(values):
    sizes={}
    for key,default in (('width','100%'),('height',460)):
        value=values.get(key,UNSET)
        if value is UNSET:continue
        if value is None:value=default
        if type(value) in (int,float):
            if not math.isfinite(value) or value<=0:raise ValueError('Update.'+key+' requires a positive finite size')
        elif not isinstance(value,str) or not value.strip() or re.search(r'[;{}<>\x00-\x1f]',value):raise ValueError('Update.'+key+' requires a supported CSS length')
        sizes[key]=value
    return sizes


def _component_replacement(patch, requested=UNSET):
    components={k for k,v in SCHEMA['nodes']['EChartsOption']['keys'].items() if v.get('component_array') and k not in ('media','options')}|{'timeline'}
    if requested is UNSET or requested is None:requested=[]
    if isinstance(requested,str):requested=[requested]
    if not isinstance(requested,(list,tuple)) or any(not isinstance(k,str) or k not in components for k in requested):raise ValueError('replaceMerge requires canonical native component names')
    patch=dict(patch);keys=list(dict.fromkeys(requested))
    for k,v in list(patch.items()):
        if k in components and (v is None or isinstance(v,list) and not v):
            patch[k]=[]
            if k not in keys:keys.append(k)
    for k in keys:patch.setdefault(k,[])
    return patch,keys


def _replacement_overlay(base,patch,keys):
    if not keys:return native_overlay(base,patch,copy_on_write=True)
    patch=dict(patch)
    for key in keys:
        incoming=patch.get(key,[]);incoming=incoming if isinstance(incoming,list) else [incoming]
        prior=base.get(key,[]);prior=prior if isinstance(prior,list) else [prior]
        resolved=[]
        for item in incoming:
            old=next((v for v in prior if isinstance(v,dict) and isinstance(item,dict) and 'id' in item and v.get('id')==item['id']),{})
            resolved.append(merge(old,item) if isinstance(item,dict) else item)
        patch[key]=resolved
    return native_overlay({k:v for k,v in base.items() if k not in keys},patch,copy_on_write=True)


def _validate_visual_dimensions(option,patch):
    """Refuse ineffective explicit native mappings against transported metadata.

    Lightweight Update never admits a column that was not transported. Supply a
    chart replacement to change the dataset schema; no hidden data resend occurs.
    """
    datasets=option.get('dataset',[])
    datasets=[datasets] if isinstance(datasets,dict) else datasets
    series=_series(option)
    for mapping in ([patch['visualMap']] if isinstance(patch.get('visualMap'),dict) else patch.get('visualMap') or []):
        if not isinstance(mapping,dict) or 'dimension' not in mapping:continue
        dimension=mapping['dimension']
        if dimension is None:continue
        if type(dimension) not in (int,float) or not math.isfinite(dimension) or dimension<0 or int(dimension)!=dimension:
            raise ValueError('VISUAL_DIMENSION: dimension requires a nonnegative native integer')
        target=mapping.get('seriesIndex','all')
        targets=list(range(len(series))) if target=='all' else target if isinstance(target,list) else [target]
        for index in targets:
            if type(index) is not int or index<0 or index>=len(series):continue # native applicability validates selectors separately
            item=series[index]
            if 'data' in item or 'nodes' in item:continue
            dataset=next((d for d in datasets if d.get('id')==item['datasetId']),None) if 'datasetId' in item else datasets[item.get('datasetIndex',0)] if datasets and item.get('datasetIndex',0)<len(datasets) else None
            dimensions=dataset.get('dimensions',[]) if dataset else []
            if dimensions and dimension>=len(dimensions):
                raise ValueError('VISUAL_DIMENSION: unencoded dimension; construct with VisualMapParams or use explicit Update(replacement=...)')
    for key in ('baseOption','option'):
        if isinstance(patch.get(key),dict):_validate_visual_dimensions(option,patch[key])
    for key in ('media','options'):
        for branch in patch.get(key,[]) or []:_validate_visual_dimensions(option,branch)


def _updated_chart(chart,patch,*,constructing=False,replace_merge=()):
    from .basis import refuse as _refuse_native
    _refuse_native(patch)
    geometry={'top','bottom','left','right','width','height','center','radius'}
    parts=patch.get('series',[]);parts=parts if isinstance(parts,list) else [parts]
    for part in parts:
        if isinstance(part,dict) and geometry.intersection(part):part['viHeaderAuto']=False
    if 'media' in patch:
        base_parts=chart._option.get('series',[])
        if not parts:parts=[{k:s[k] for k in ('id','type') if k in s} for s in base_parts];patch['series']=parts
        for part in parts:
            if isinstance(part,dict):part['viHeaderAuto']=False
    for key in ('xAxis','yAxis'):
        parts=patch.get(key,[]);parts=parts if isinstance(parts,list) else [parts]
        for part in parts:
            if isinstance(part,dict) and (set(part) & {'nameGap','nameRotate','nameLocation','position','offset'} or isinstance(part.get('nameTextStyle'),dict) and set(part['nameTextStyle']) & {'align','verticalAlign','width','height','padding'}):part['viLayoutOwned']=True
    result=copy(chart)
    result._option=_replacement_overlay(chart._option,patch,replace_merge)
    if 'media' in patch and isinstance(result._option.get('grid'),dict):
        media=patch.get('media') or []
        if any(isinstance(m,dict) and isinstance(m.get('option'),dict) and any(k in m['option'] for k in ('grid','xAxis','yAxis')) for m in media):
            result._option['grid']=dict(result._option['grid'],viLayoutOwned=True)
            patch['grid']=dict(patch.get('grid') or {},viLayoutOwned=True)
    if 'dataZoom' in patch and isinstance(result._option.get('grid'),dict) and result._option['grid'].get('viCategoryAuto'):
        result._option['grid']=dict(result._option['grid'],viCategoryAuto=False)
        patch['grid']=dict(patch.get('grid') or {},viCategoryAuto=False)
    if isinstance(patch.get('toolbox'),dict) and set(patch['toolbox']) & {'top','bottom','left','right','width','height','orient'}:
        result._option['toolbox']=dict(result._option.get('toolbox') or {},viLayoutOwned=True)
        patch['toolbox']=dict(patch['toolbox'],viLayoutOwned=True)
    if isinstance(patch.get('grid'),dict) and set(patch['grid']) & {'top','bottom','left','right','width','height','containLabel','outerBoundsMode','outerBounds','outerBoundsContain','outerBoundsClampWidth','outerBoundsClampHeight'}:
        result._option['grid']=dict(result._option['grid'],viLayoutOwned=True)
        patch['grid']=dict(patch['grid'],viLayoutOwned=True)
    if result._option.get('viEqualUnit') is True:
        for dim in ('xAxis','yAxis'):
            axis=result._option.get(dim);axis=axis[0] if isinstance(axis,list) and axis else axis
            if not isinstance(axis,dict) or axis.get('type')!='value':raise ValueError('Vectors equal aspect requires linear value axes; use aspect="auto" for independent scales')

    if chart._recipe and chart._recipe.get('family') in ('Forest','Vectors') and 'grid' in patch and 'media' not in patch:
        from .design import _interval_native_media
        authored=_replacement_overlay(chart._recipe.get('native',{}),patch,replace_merge)
        result._option=_interval_native_media(result._option,authored)
    from .core import presentation_patch
    before=chart._option
    if constructing:
        before=dict(before,series=[dict(old,id=new.get('id'),**{k:new.get(k) for k in ('stack','stackStrategy') if k in new}) for old,new in zip(_series(before),_series(result._option))])
    presentation_patch(before,result._option)
    _validate_visual_dimensions(result._option,patch)
    for nested in _nested_presentations(patch):
        presentation_patch(before,native_overlay(before,nested,copy_on_write=True))
        for deeper in _nested_presentations(nested):presentation_patch(before,native_overlay(before,deeper,copy_on_write=True))
    if chart._recipe is not None:
        result._recipe=dict(chart._recipe)
        result._recipe['native']=_replacement_overlay(chart._recipe.get('native',{}),patch,replace_merge)
        if 'series' in patch:
            from .theme_application import authored_media_series_ink,_label_theme_defaults
            result._option=authored_media_series_ink(result._option,result._recipe)
            # Resolve defaults only for requested labels. Styling the entire
            # option here would overwrite unrelated authored series leaves.
            label_requests=[entry for entry in _series(patch) if isinstance(entry.get('label'),dict)]
            if label_requests and result._recipe.get('design'):
                definition=result._designs._read_record(result._recipe['design'])
                entries=list(_series(result._option));media_defaults={}
                for at,entry in enumerate(entries):
                    request=next((p for p in label_requests if p.get('id')==entry.get('id')),None) if entry.get('id') else next((p for i,p in enumerate(_series(patch)) if i==at and isinstance(p.get('label'),dict)),None)
                    if request is None or not isinstance(entry.get('label'),dict):continue
                    defaults,media_defaults[at]=_label_theme_defaults(entry.get('type'),definition.get('native') or {},result._recipe.get('args') or {})
                    label=merge(defaults,entry['label'])
                    entries[at]=dict(entry,label=label)
                    # The sparse live packet needs the same resolved label.
                    # The retained recipe above keeps only authored intent.
                    request['label']=label
                result._option=dict(result._option,series=entries)
                if media_defaults and 'media' not in result._recipe.get('native',{}) and isinstance(result._option.get('media'),list):
                    branches=[]
                    for branch in result._option['media']:
                        option=branch.get('option') or {};nodes=[]
                        for j,node in enumerate(_series(option)):
                            at=next((i for i,s in enumerate(entries) if node.get('id') and node.get('id')==s.get('id')),j)
                            nodes.append(dict(node,label=merge(media_defaults[at],node['label'])) if at in media_defaults and isinstance(node.get('label'),dict) else node)
                        branches.append(dict(branch,option=dict(option,series=nodes)) if 'series' in option else branch)
                    result._option=dict(result._option,media=branches)
            presentation_patch(before,result._option)
    count=lambda value:len(value) if isinstance(value,list) else 1 if isinstance(value,dict) else 0
    component_shape=any(key not in ('media','options') and spec.get('component_array') and key in patch and count(chart._option.get(key))!=count(result._option.get(key)) for key,spec in SCHEMA['nodes']['EChartsOption']['keys'].items())
    if (replace_merge or component_shape) and result._recipe is not None and not chart._frames:
        # Component shape changes resolve through the same canonical compiler
        # used after reopening, locally. The live patch still contains no data.
        from .spec import from_spec
        canonical=from_spec(result._recipe,result._datasets,designs=result._designs,trust_javascript=True)
        if 'dataset' in chart._option:canonical._option['dataset']=chart._option['dataset']
        canonical._datasets=chart._datasets;canonical._controls=result._controls
        canonical.width=result.width;canonical.height=result.height
        canonical._selection_keys=result._selection_keys
        canonical._fixed_size=getattr(result,'_fixed_size',())
        result=canonical
    if chart._frames and component_shape and result._recipe and result._recipe.get('design'):
        # Reintroduced components inherit the same canonical appearance as
        # reopening. Reuse design/appearance resolution, not retired authored
        # component fields or a recompilation of supplied observations.
        from .design import design_option
        from .theme_application import apply_theme_appearance
        definition=result._designs._read_record(result._recipe['design'])
        defaults=design_option(definition.get('settings') or definition)
        for key in ('title','legend','tooltip','toolbox','dataZoom','visualMap'):
            current=result._option.get(key)
            if key not in patch or count(chart._option.get(key)) or not count(current):continue
            inherited=apply_theme_appearance({key:defaults.get(key,{})},definition.get('native') or {},result._recipe.get('args') or {},result._recipe)
            result._option=dict(result._option,**native_overlay(inherited,{key:current},copy_on_write=True))
    if chart._frames:
        structural={'data','encode','datasetIndex','datasetId','id','type','nodes','links','edges','dimensions'}
        if 'dataset' in patch or any(set(x)-{'id'} & structural for x in patch.get('series',[])):
            raise ValueError('Structural frame changes require supplied-frame replacement, not a presentation update')
        # Existing frame_style operations and stable identity admission are retained.
        operations=[]
        def delta(a,b,path):
            if a is b:return
            if path and path[0]=='dataset':return
            if len(path)>2 and path[0]=='series' and path[2] in structural:return
            if isinstance(a,dict) and isinstance(b,dict):
                for key in set(a)|set(b):
                    if key not in b:operations.append(dict(path=path+[key],remove=True))
                    else:delta(a.get(key),b[key],path+[key])
            elif isinstance(a,list) and isinstance(b,list) and len(a)==len(b):
                for i,(x,y) in enumerate(zip(a,b)):delta(x,y,path+[str(i)])
            elif a!=b:operations.append(dict(path=path,value=b,remove=False))
        delta(chart._option,result._option,[])
        prior=list(chart._frame_ops)
        for op in operations:
            prior=[old for old in prior if old['path'][:len(op['path'])]!=op['path']];prior.append(op)
        signatures={tuple((x.get('id'),x.get('type')) for x in f['widget']['option'].get('series',[])) for f in chart._frames['frames']}
        if len(signatures)>1 and any(op['path'][0]=='series' for op in operations):raise ValueError('Frame series identities vary; author the style in the supplied collection')
        result._frame_ops=prior
    result._option=_anchor_line_labels(result._option,patch)
    from .native_families import release_calendar_fill
    authored=patch.get('calendar') if isinstance(patch,dict) else None
    result._option=release_calendar_fill(result._option,authored)
    return result

def _bar_key(values, table, x, y):
    """Only cache plain categorical layouts. Never capture supplied rows."""
    import polars as pl
    from .design import _chart_defaults
    if (type(x) is not str or type(y) is not str or x == y or
            table.columns != [x, y] or table[x].dtype != pl.String or
            type(values.get("theme")) is not str or values["theme"] not in _chart_defaults()):
        return None

    # Restrict reuse to scalar presentation and typed visibility settings.
    # Grouping, linked identities, layers, formatters and custom themes go
    # through the full compiler. Include types to distinguish False from 0.
    signature = []
    for name, value in values.items():
        if name == "data":
            continue
        if name in ("x","y","width","height","theme","animation","y_axis"):
            if type(value) not in (str,int,bool) or (type(value) is str and len(value)>256):
                return None
            signature.append((name,type(value),value))
        elif name == "layers" and type(value) is tuple and not value:
            continue
        elif name == "display" and value is None:
            continue
        elif name in ("label","title","toolbox","dataZoom"):
            items = value if type(value) is list else [value]
            options = []
            for item in items:
                if (not isinstance(item,Configuration) or set(item._values)!={"show"}
                        or type(item._values["show"]) is not bool):
                    return None
                options.append((type(item),item._name,item._values["show"]))
            signature.append((name,type(value),tuple(options)))
        else:
            return None
    # Row count controls label density, bar widths and responsive media.
    # Cardinality controls the short-category tick policy.
    return (_chart_defaults(),tuple(signature),str(table[y].dtype),table.height,
            table[x].n_unique()<=8)


# A thread's publishers can reuse up to 32 data-free templates.
_bar_local = local()


def _bar_from_layout(template, data, x, y):
    from ._data import transport
    source,_ = transport(data,[x,y])
    chart = deepcopy(template, {id(template._designs):template._designs})
    chart._option["dataset"][0]["source"] = source
    chart._datasets = {"data":data}
    return chart


def _remember_bar(layouts, key, chart):
    # Strip observations before copying so even the first call on a large
    # frame never duplicates its columns or retains the originating frame.
    template = copy(chart)
    template._datasets = {}
    dataset, = chart._option["dataset"]
    template._option = dict(chart._option,dataset=[dict(dataset,source={})])
    if len(layouts)>=32:
        del layouts[next(iter(layouts))]
    layouts[key] = deepcopy(template, {id(chart._designs):chart._designs})


def _construct(family,values):
    from .core import Chart
    from .charts import _cartesian,_native_label_dimensions
    values=_present(values)
    stacked=values.pop('stacked',UNSET)
    if stacked is not UNSET and stacked is not None:
        if type(stacked) is not bool:raise TypeError('stacked requires true or false')
        if 'stack' in values:raise ValueError('stacked and stack configure the same series stack')
        if stacked:values['stack']='supplied'
    data=values.get('data');x=values.get('x');y=values.get('y',UNSET)
    if isinstance(data,Chart):raise TypeError(family+' constructs from supplied observations; use Update for an existing chart')
    if not isinstance(x,str) or not x:raise ValueError('x requires one supplied column')
    ys=[y] if isinstance(y,str) else list(y) if y is not UNSET else []
    if not ys or len(set(ys))!=len(ys):raise ValueError('y requires distinct supplied column names')
    axes=values.get('y_axis',0);axes=[axes]*len(ys) if type(axes) is int else list(axes)
    if len(axes)!=len(ys) or any(type(i) is not int or i<0 for i in axes):raise ValueError('y_axis requires one native zero-based index per y column')
    layers=values.get('layers',());layers=[] if layers is None else list(layers)
    if not all(isinstance(x,_Layer) for x in layers):raise TypeError('layers requires typed LineLayer/BarLayer/AreaLayer/ScatterLayer values')
    ids=[l.id for l in layers if l.id is not None]
    if len(ids)!=len(set(ids)):raise ValueError('Layer ids must be unique')
    # Validate public charts without blocking empty internal widget templates.
    from ._data import frame, columns, VIError
    table = frame(data)
    value_names = list(dict.fromkeys([*ys, *(name for layer in layers for name in
                         (layer.y if isinstance(layer.y, tuple) else (layer.y,)))]))
    columns(table, [x, *value_names])
    if not table.height:
        raise VIError("VI_MAPPING: no rows to plot. Check the data filter.")
    for name in value_names:
        column = table[name]
        if column.null_count() == table.height:
            import warnings
            message = f"VI_MAPPING: y column {name!r} has no observed values. Supply numeric observations."
            if not column.dtype.is_numeric():
                raise VIError(message)
            warnings.warn(message, UserWarning, stacklevel=3)
        if not column.dtype.is_numeric():
            raise VIError(f"VI_MAPPING: y column {name!r} must be numeric, got {column.dtype}. Select a numeric column or cast it with pl.col({name!r}).cast(pl.Float64).")
    data = table
    from .group_display import compose_groups
    def build_group(subset,**settings):
        child=dict(values,data=subset,group=None,display=None)
        child.update(settings)
        return _construct(family,child)
    composed=compose_groups(build_group,data,values.get('group'),values.get('display'),{},series=True,family=family)
    if composed is not None:return composed
    key = _bar_key(values, data, x, y) if family == "Bars" else None
    if key is not None:
        if not hasattr(_bar_local,"layouts"):
            _bar_local.layouts = {}
        if key in _bar_local.layouts:
            return _bar_from_layout(_bar_local.layouts[key],data,x,y)
    kind={'Lines':'line','Bars':'bar','Areas':'area','Points':'scatter'}[family]
    encoded=[]
    for l in layers:
        multiple=isinstance(l.y,tuple)
        native=merge(l.option,{'id':l.id} if l.id is not None else {})
        if multiple:native=merge(native,dict(type={'CandlestickLayer':'candlestick','BoxplotLayer':'boxplot'}[l.family],encode=dict(x=x,y=list(l.y))))
        encoded.append(dict(y=l.y[0] if multiple else l.y,type={'LineLayer':'line','BarLayer':'bar','AreaLayer':'area','ScatterLayer':'scatter','EffectScatterLayer':'scatter','CandlestickLayer':'scatter','BoxplotLayer':'scatter'}[l.family],axis=0,name=l.name or (' / '.join(l.y) if multiple else l.y),native=native))
    initial=_patch({'series':[]},dict({k:v for k,v in values.items() if k not in ('axis','series') and k not in _DIRECT_AXES},_applicable_types=[SCHEMA['public_api']['charts'][family]['native']]+[SCHEMA['public_api']['charts'][l.family]['native'] for l in layers]),SCHEMA['public_api']['charts'][family]['components'])
    def validate_branches(parent):
        for branch in _nested_presentations(parent):
            protected=set(SCHEMA['representation_policy']['scientific_series_fields'])|{'id'}
            if 'dataset' in branch or any(set(s)&protected for s in _series(branch)):raise ValueError('Presentation mapping/data changed in a nested native option; supply explicit scientific replacement')
            validate_branches(branch)
    validate_branches(initial)
    chart=_cartesian(data,x,ys,kind=kind,layers=encoded,native=initial,_label_transport=_native_label_dimensions({k:v for k,v in values.items() if k not in ('data','replacement')}),group=values.get('group') or None,keys=values.get('keys') or None,selection_group=values.get('selection_group') or None,theme=values.get('theme','nocturne'),width=values.get('width','100%'),height=values.get('height',460))
    axes=axes+[l.axis for l in layers];count=max(axes)+1;old=chart._option['yAxis'];base=old[0] if isinstance(old,list) else old
    # Native zero-based axes; scientific data is untouched and no new values are estimated.
    axis_routes=[dict(id='pe-y-'+str(i),position='left' if i==0 else 'right',offset=max(0,i-1)*64) for i in range(count)]
    columns=ys+[l.y[0] if isinstance(l.y,tuple) else l.y for l in layers]
    for i,route in enumerate(axis_routes):
        routed=list(dict.fromkeys(column for column,axis in zip(columns,axes) if axis==i))
        route['name']=' / '.join(routed)
    native_axes=[merge(deepcopy(base),route) for route in axis_routes]
    # Routing is authored; resolved theme typography is not. Retaining a full
    # styled axis as native intent freezes Nocturne colors through light themes.
    patch={'yAxis':axis_routes,'series':[]};span=len(axes)
    for i,s in enumerate(_series(chart._option)):
        j=i%span;entry={'id':s['id'],'yAxisIndex':axes[j]}
        if j>=len(ys) and layers[j-len(ys)].id is not None:entry['id']=s['id'] # Existing stable engine identity stays authoritative.
        if j>=len(ys) and layers[j-len(ys)].family=='EffectScatterLayer':entry['type']='effectScatter'
        patch['series'].append(entry)
    chart._option['yAxis']=native_axes
    for s,entry in zip(_series(chart._option),patch['series']):s.update(entry)
    if chart._recipe is not None:chart._recipe['native']=merge(chart._recipe.get('native',{}),patch)
    from .theme_application import apply_theme_appearance
    if chart._recipe and chart._recipe.get('design'):
        theme_record=chart._designs._read_record(chart._recipe['design'])
        chart._option=apply_theme_appearance(chart._option,theme_record.get('native') or {},chart._recipe.get('args') or {},chart._recipe)
    config=_patch(chart._option,values,SCHEMA['public_api']['charts'][family]['components'])
    if config:chart=_updated_chart(chart,config,constructing=True)
    if key is not None:
        _remember_bar(_bar_local.layouts,key,chart)
    return chart

def _keep_mounted_initialization(edited,template):
    # Same initialization contract as the existing LiveSession presentation path.
    edited._controls=dict(edited._controls)
    for field in ('theme','renderer','registerTheme','init'):
        if field in template._controls:edited._controls[field]=template._controls[field]
        else:edited._controls.pop(field,None)
    return edited


def _update(chart,values):
    from .core import Chart
    from .live import LiveSession
    components={}
    for rec in SCHEMA['public_api']['charts'].values():components.update(rec['components'])
    sizes=_host_dimensions(values)
    from .experience import Composition
    layout_target=chart.chart if isinstance(chart,LiveSession) else chart
    if values.get('view') is not None and isinstance(layout_target,Composition):
        path=values['view']
        while isinstance(layout_target,Composition):
            at,tail=layout_target._view_child(path);layout_target=layout_target.charts[at]
            if not tail:break
            path=tail
    placement={k:v for k,v in values.items() if k in ('columns','widths','breakpoints','min_column','row_height','aspects') and v is not UNSET}
    if isinstance(layout_target,Composition) and values.get('gap',UNSET) is not UNSET:placement['gap']=values['gap']
    if values.get('layout',UNSET) is not UNSET and not isinstance(values['layout'],str):placement['layout']=values['layout']
    if isinstance(chart,LiveSession) and placement:
        other={k:v for k,v in _present(values).items() if k not in set(placement)|{'chart','view','timeout'}}
        if other:raise ValueError('Update live layout and leaf presentation are separate acknowledged operations; target leaf configuration in the next Update')
        from .core import _UNSET
        return chart._relayout(view=_UNSET if values.get('view') is None else values['view'],timeout=values.get('timeout',10.0),**placement)
    if isinstance(chart,LiveSession):
        index=0 if values.get('view') is None else chart._view_index(values['view'],0);template=chart._templates.get(index)
        if template is None:raise ValueError('Update requires acknowledged retained live context')
        if values.get('data',UNSET) is not UNSET or values.get('replacement',UNSET) is not UNSET:
            edited=_keep_mounted_initialization(_update(template,dict(values,view=None)),template)
            return chart._replace_chart(edited,index=index,timeout=values.get('timeout',10.0))

        if values.get('theme',UNSET) is not UNSET:
            from .core import presentation_patch
            edited=_keep_mounted_initialization(_update(template,dict(values,view=None)),template)
            patch=presentation_patch(template._option,edited._option)
        else:
            patch=_patch(template._option,values,components)
            patch,replaced=_component_replacement(patch,values.get('replaceMerge',UNSET))
            edited=_updated_chart(template,patch,replace_merge=replaced)
            if edited._option.get('media') is not template._option.get('media') and 'media' not in patch:
                patch=dict(patch,media=edited._option.get('media',[]))
        # Native OptionManager ignores empty media/timeline-option collections.
        # Refuse before sending rather than acknowledge a clear that never occurs.
        for key in ('media','options'):
            if key in patch and (patch[key] is None or patch[key]==[]):
                raise ValueError('UPDATE_OPTION_COLLECTION: clearing native '+key+' requires explicit Update(replacement=...)')
        patch,replaced=_component_replacement(patch,values.get('replaceMerge',UNSET))
        for key in replaced:patch[key]=edited._option.get(key,[])
        if sizes:
            edited=copy(edited)
            for key,value in sizes.items():setattr(edited,key,value)
            edited._fixed_size=tuple(dict.fromkeys((*getattr(edited,'_fixed_size',()),*sizes)))
        if template._frames:return chart._send('frame_style',index=index,timeout=values.get('timeout',10.0),ops=edited._frame_ops,size=sizes,_retain={index:edited},_expected={index:template})
        return chart._send('style',index=index,timeout=values.get('timeout',10.0),option=patch,settings={'replaceMerge':replaced} if replaced else {},size=sizes,metadata=edited._metadata,_retain={index:edited},_expected={index:template})
    from .experience import Composition
    if isinstance(chart,Composition):
        selector=values.get('view')
        if selector is None:
            if placement:
                if chart.kind!='board':raise ValueError('Layout placement belongs to a board; nest a board inside tabs or sections')
                chart=chart._relayout(**placement)
                values={k:v for k,v in values.items() if k not in placement}
            def types(node):
                if isinstance(node,Composition):return [t for c in node.charts for t in types(c)]
                return [s.get('type') for s in _series(node._option)]
            values=dict(values,_applicable_types=values.get('_applicable_types') or types(chart))
            from ._panels import ReaderPanel
            charts=[child if isinstance(child,ReaderPanel) else _update(child,dict(values,view=None)) for child in chart.charts]
            if all(a is b for a,b in zip(charts,chart.charts)):return chart
            return Composition(charts,kind=chart.kind,columns=chart.columns,titles=chart.titles,height=chart.height,width=chart.width,label=chart.label,partitioned=chart.partitioned,**chart._placement_args)
        at,tail=chart._view_child(selector)
        child_values=dict(values,view=tail if tail else None)
        from ._panels import ReaderPanel
        if isinstance(chart.charts[at],ReaderPanel):
            raise ValueError('Edit this panel in its own engine and rebuild Display')
        charts=list(chart.charts);charts[at]=_update(charts[at],child_values)
        return Composition(charts,kind=chart.kind,columns=chart.columns,titles=chart.titles,height=chart.height,width=chart.width,label=chart.label,partitioned=chart.partitioned,**chart._placement_args)
    if not isinstance(chart,Chart):raise TypeError('Update requires an existing chart or mounted live handle')
    if placement:raise ValueError('Layout placement requires an existing composition')
    if values.get('view') is not None:raise ValueError('view targets a mounted composition; use an explicit chart leaf here')
    if values.get('replacement',UNSET) is not UNSET:
        replacement=values['replacement']
        if not isinstance(replacement,Chart):raise TypeError('Update.replacement requires a newly constructed retained chart')
        chart=replacement
    if values.get('data',UNSET) is not UNSET:
        if values['data'] is None:raise ValueError('Update.data requires explicitly supplied observations')
        chart=chart._replace_data(values['data'])

    if values.get('theme',UNSET) is not UNSET:
        if values['theme'] is None:raise ValueError('Choose an explicit theme value or built-in name')
        previous=chart
        chart=chart._customize(theme=values['theme'])
        if chart._recipe and not chart._frames:
            # Theme replacement affects the whole target's appearance. Resolve it
            # through the canonical shared-spec compiler, not a second theme model.
            from .spec import from_spec
            canonical=from_spec(chart.to_spec(),chart._datasets,designs=chart._designs,trust_javascript=True)
            if 'dataset' in previous._option:canonical._option['dataset']=previous._option['dataset']
            canonical.width=chart.width;canonical.height=chart.height
            canonical._selection_keys=chart._selection_keys
            chart=canonical
    if sizes:
        chart=copy(chart)
        for key,value in sizes.items():setattr(chart,key,value)
        chart._fixed_size=tuple(dict.fromkeys((*getattr(chart,'_fixed_size',()),*sizes)))
    patch=_patch(chart._option,values,components)
    patch,replaced=_component_replacement(patch,values.get('replaceMerge',UNSET))
    return _updated_chart(chart,patch,replace_merge=replaced) if patch else chart


def _construct_family(family,values):
    """Use the retained family's supplied-data engine, then apply canonical configuration."""
    from importlib import import_module
    from inspect import signature
    from .core import Chart
    modules={'Network':'advanced','Scene':'advanced','Chord':'relationships','Transitions':'advanced','SurfaceViews':'scientific','Heatmap':'advanced','Candles':'advanced','Pie':'advanced','Sankey':'advanced','Boxes':'advanced','Diagnostics':'advanced','Distribution':'advanced','Forest':'advanced','Surface3D':'advanced','Points3D':'advanced','Path3D':'advanced','Vectors3D':'advanced','Tree':'native_families','Radar':'native_families','Calendar':'native_families','Bar3D':'native_families','Treemap':'remaining','Sunburst':'remaining','Parallel':'remaining','Funnel':'remaining','Gauge':'remaining','Histogram':'remaining','Vectors':'scientific','Ternary':'scientific'}
    values=_present(values);presentation=values.pop('_params_presentation',{});data=values.get('data')
    if isinstance(data,Chart):raise TypeError(family+' creates a chart; use Update for retained charts')
    engine=getattr(import_module('.'+modules[family],__package__),family)
    accepted=signature(engine).parameters;accepts_settings=any(p.kind==p.VAR_KEYWORD for p in accepted.values());roles=SCHEMA['public_api']['family_roles'][family]
    display=values.get('display')
    if display not in (None,'single') and 'display' not in accepted:
        raise ValueError(family+' does not support constructor DisplayParams partitioning; compose charts with Display')
    args={k:values[k] for k in roles if values.get(k) is not None}
    if family=='Candles':args={dict(open='Open',close='Close',low='Low',high='High').get(k,k):v for k,v in args.items()}
    if family=='Boxes':args={dict(q1='q1',q3='q3').get(k,k):v for k,v in args.items()}
    for k in ('group','display','keys','selection_group','theme','width','height','cell_contrast'):
        if (k in accepted or accepts_settings) and values.get(k) is not None:args[k]=values[k]
    if family in ('Network','Scene','Chord'):args['nodes']=data
    elif family=='Transitions':args['states']=data
    elif family in ('Treemap','Sunburst'):args['dt']=data
    else:args['data']=data
    if family in ('Network','Scene') and values.get('layout') is not None:args['layout']=values['layout']
    if family=='Transitions':
        args['display']='grid' if isinstance(display,dict) else display or 'single'
        if values.get('layout') is not None:args['layout']=values['layout']
    chart=engine(**args)
    if family=='Transitions' and isinstance(display,dict) and (display.get('type')!='grid' or len(display)>1):
        from .lifecycle import Display
        config=dict(display);mode=config.pop('type');label=config.pop('label',None)
        config.setdefault('ids',list(chart.ids));config.setdefault('height',chart.height);config.setdefault('columns',chart.columns)
        retained_headers=bool(chart.partitioned)
        chart=Display(list(chart.charts),kind='board' if mode=='grid' else mode,titles=chart.titles,**config)
        if not retained_headers and chart.partitioned:
            chart.partitioned=False
            chart._recipe['args'].pop('partitioned',None)
        if label is not None:chart.label=label
    from .experience import Composition
    if isinstance(chart,Composition):return _update(chart,dict({k:v for k,v in values.items() if k not in roles and k not in ('data','cell_contrast')},**presentation))
    if chart._recipe and chart._recipe.get('design'):
        from .theme_application import apply_theme_appearance
        record=chart._designs.inspect(chart._recipe['design'])
        chart._option=apply_theme_appearance(chart._option,record.get('native') or {},chart._recipe.get('args') or {},chart._recipe)
    config_values={k:v for k,v in values.items() if k not in roles and k!='cell_contrast'}
    config_values.update(presentation)
    # Scene placement has already been consumed by its supplied-geometry engine.
    # It is not a native custom-series option.
    if family=='Scene':config_values.pop('layout',None)
    patch=_patch(chart._option,config_values,SCHEMA['public_api']['charts'][family]['components'])
    if patch:chart=_updated_chart(chart,patch,constructing=True)
    return chart


def _theme(values):
    from .design import theme,designs,Theme as ThemeValue
    values=_present(values);name=values.pop('name','nocturne');extends=values.pop('extends',None)
    semantic={key:values.pop(key) for key in ('colors','fill','background','foreground','grid_color','grid_type') if key in values}
    if not values:return theme(name,extends=extends,**semantic)
    components={}
    for rec in SCHEMA['public_api']['charts'].values():components.update(rec['components'])
    kinds=list(SCHEMA['series_types'])
    option={'series':[dict(type=k,id=k,name=k) for k in kinds], 'xAxis':{'type':'value'},'yAxis':{'type':'value'}}
    patch=_patch(option,values,components)
    for entry in patch.pop('series',[]):
        if not entry:continue
        kind=entry.pop('id',None)
        if kind is None:raise ValueError('Theme series style requires a native family target')
        protected=set(entry)&{'data','encode','datasetIndex','datasetId','type','nodes','links','dimensions'}
        if protected:raise ValueError('Theme cannot supply scientific roles or observations: '+','.join(sorted(protected)))
        patch[kind]=entry
    parent=extends if extends is not None else name if name in designs().inspect() else 'nocturne'
    return theme(name,extends=parent,native=patch,**semantic)


def _native_chart(values):
    """Same native renderer, same typed configuration authority; no raw-option fallback."""
    from .core import Chart
    from .design import _theme_design,design_option,native_overlay
    from .theme_application import apply_theme_appearance
    values=_present(values);supplied=values.get('series')
    if isinstance(supplied,Configuration):supplied=[supplied]
    if not isinstance(supplied,(list,tuple)) or not supplied:raise TypeError('NativeChart.series requires typed native series constructors')
    series=[]
    for config in supplied:
        if not isinstance(config,Configuration):raise TypeError('NativeChart.series requires typed series objects, not dictionaries')
        kinds=list(SCHEMA['series_types']) if config._name=='series' else []
        option=config.native()
        if 'type' not in option and len(kinds)==1:option['type']=kinds[0]
        if not kinds or option.get('type') not in kinds:raise ValueError('Use the typed constructor for an installed native series type')
        series.append(option)
    option={'series':series}
    for config in [values['axis']] if isinstance(values.get('axis'),Configuration) else []:
        for key,index,item in _axis_entries(config):
            if not isinstance(index,int):continue
            items=option.setdefault(key,[])
            while len(items)<=index:items.append({'type':'value'})
    for key in _DIRECT_AXES:
        config=values.get(key)
        if isinstance(config,Configuration) and config._name==key:
            index=config._values.get('index',0)
            items=option.setdefault(key,[])
            while len(items)<=index:items.append({'type':'value'})
    configs={k:v for k,v in values.items() if k not in ('series','metadata','renderer')}
    components={}
    for rec in SCHEMA['public_api']['charts'].values():components.update(rec['components'])
    if values.get('dataset',UNSET) is not UNSET and values['dataset'] is not None:
        option['dataset']=values['dataset'].native();configs.pop('dataset',None)
    patch=_patch(option,configs,components);option=native_overlay(option,patch,copy_on_write=True)
    if 'xAxis' in option and 'yAxis' in option and 'grid' not in option:
        option['grid']=dict(top=100,bottom=70,left=64,right=32,containLabel=True)
    design,registry=_theme_design(values.get('theme','nocturne'))
    from .spec import spec,from_spec
    from .core import trust_enabled
    recipe=spec('native',native=option,args={'width':values.get('width','100%'),'height':values.get('height',460)},design=design,interactions={'renderer':values.get('renderer','canvas')})
    chart=from_spec(recipe,designs=registry,trust_javascript=trust_enabled())
    chart._metadata=values.get('metadata')
    return chart
