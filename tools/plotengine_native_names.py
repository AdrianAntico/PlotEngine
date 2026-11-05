"""Native-field projections of the existing schema, shared by both languages.
A projection broadens discovery only; the enclosing native node remains the
runtime applicability authority. No second option compiler or registry.
"""
import collections, keyword,re

def object_refs(spec,nodes):
    refs=set(spec.get('refs',[])+spec.get('array_refs',[])+spec.get('nested_refs',[]))
    refs.update(x for x in (spec.get('node'),spec.get('object_values_ref')) if x)
    def walk(value):
        if isinstance(value,dict):
            if isinstance(value.get('node'),str):refs.add(value['node'])
            for v in value.values():walk(v)
        elif isinstance(value,list):
            for v in value:walk(v)
    walk(spec.get('accepted_shapes',[]))
    return sorted(r for r in refs if r in nodes and nodes[r].get('keys')
        and not any(nodes[r].get(k) for k in ('native_instance_type','native_callable_type','native_callback_input'))
        and all(k.isidentifier() for k in nodes[r]['keys']))

def project_native_names(schema,old,union_properties):
    nodes=schema['nodes'];owners=collections.defaultdict(set);contexts=collections.defaultdict(list)
    for node,record in list(nodes.items()):
        if record.get('public_projection_of'):continue
        for key,spec in record.get('keys',{}).items():
            refs=object_refs(spec,nodes)
            if not key.isidentifier() or not refs:continue
            owners[key].update(refs);contexts[key].append(node+'.'+key)
    # The native root option and targeted axis are intentionally public too.
    owners['option'].add('EChartsOption')
    owners['series'].update(schema['series_types'].values())
    owners['axis'].update(nodes['PlotEngineAxisOption']['public_projection_of'])
    result={};names={}
    for key,refs in sorted(owners.items()):
        native_nodes=sorted(refs);projection='PlotEngineField_'+key
        props=union_properties(native_nodes)
        for field,spec in props.items():spec['applicable_native_nodes']=[n for n in native_nodes if field in nodes[n].get('keys',{})]
        # Native series selection is distinct from scientific observations.
        targets=['target'] if key=='series' else ['axis','index'] if key=='axis' else []
        nodes[projection]={'keys':props,'open':False,'public_projection_of':native_nodes}
        result[key]={'node':projection,'properties':props,'mappings':{},'targets':targets,
            'applicable_native_nodes':native_nodes,'native_paths':sorted(contexts[key])}
        for ref in native_nodes:names.setdefault(ref,key)
    schema['axis_targets']={
        (key[:-6]+'3D' if key.endswith('Axis3D') else key[:-4]):key
        for key in nodes['EChartsOption']['keys'] if key.endswith('Axis') or key.endswith('Axis3D')}
    # Preserve the existing title's documented shorthand fields, not old callables.
    title=old['TitleStyle'];result['title']['properties'].update(title['properties'])
    result['title']['mappings']=title['mappings']
    legacy={}
    for old_name,rec in old.items():
        node=rec['node'];leaf=node.rsplit('.',1)[-1]
        candidate=old_name[:1].lower()+old_name[1:]
        roots=[k for k in nodes['EChartsOption']['keys'] if node in owners.get(k,set())]
        normal=lambda v:re.sub(r'\$[0-9]+(?=\.|$)','',v)
        if old_name=='AxisStyle':chosen='axis'
        elif old_name=='SeriesStyle':chosen='series'
        elif old_name=='EChartsStyle':chosen='option'
        elif '.' in node and leaf in result:chosen=leaf
        elif roots:chosen=roots[0]
        elif candidate in result:chosen=candidate
        elif any(normal(node)==normal(n) for n in schema['series_types'].values()):chosen='series'
        elif old_name=='GradientObjectStyle':chosen='color'
        else:chosen=names.get(node)
        legacy[old_name]=chosen
    # Prefer the root native spelling for nodes reachable at multiple paths.
    for key,spec in nodes['EChartsOption']['keys'].items():
        for ref in object_refs(spec,nodes):
            if key in result:names[ref]=key
    names['PlotEngineAxisOption']='axis';names['PlotEngineSeriesTarget']='series'
    collisions=set(result)&{'Lines','Bars','Areas','Points','Update','Theme','Save','Open','Export','Display','World','Live','State','JS'}
    if collisions:raise ValueError('Native name collides with public operation: '+repr(collisions))
    type_inputs={
        'LegendComponentOption.pageFormatter':'Native callback input: current/total are supplied by ECharts, not an authored option object.',
        'MapperParamAxisInfo':'Native dataZoom mapper callback input, supplied by ECharts.',
        'PictorialBarDataItemOption.label':'Generic type parameter positionExtra augments label.position; it is not an emitted ECharts property.'}
    predecessors=[]
    for name,rec in old.items():
        fields=set(rec['properties'])
        cover=sorted((key for key,value in result.items() if fields<=set(value['properties'])),key=lambda key:(len(result[key]['properties']),key))
        if not cover and rec['node'] not in type_inputs:raise ValueError('Unaccounted predecessor configuration: '+name)
        predecessors.append({'former_constructor':name,'native_node':rec['node'],'field_count':len(fields),
            'replacement':legacy.get(name),'covering_field_projections':cover,
            'disposition':type_inputs.get(rec['node'],'Authorable fields preserved in native-field projections; enclosing native context still validates applicability.')})
    naming={'invariant':'typed parameter = callable constructor',
        'property_nodes':{k:sorted(v) for k,v in owners.items()},'predecessor_audit':predecessors,
        'legacy_constructor_dispositions':legacy,
        'exceptions':[{'native':k,'python':k+'_','reason':'Python reserved keyword','r':k} for k in result if keyword.iskeyword(k)],
        'context_validation':'Original native nodes; shared projections never authorize incompatible fields.',
        'r_namespace_collisions':['body','force','levels','matrix','options','single','source','transform','axis','grid','legend','rect','title','data','stack','line','hour','minute','month','second','year'],
        'keyword_fields':[{'native':k,'python':k+'_','r':k} for k in sorted({k for rec in result.values() for k in rec['properties'] if keyword.iskeyword(k)})],
        'target_selector':'series(target=exact_id_or_unambiguous_name); axis(axis=kind,index=zero_based_index)'}
    return result,names,naming


def target_leaf(spec):
    """Declaration-only scalar classification; runtime validates each assignment."""
    kinds=set(spec.get('kinds',[]))
    for shape in spec.get('accepted_shapes',[]):
        if 'array' in shape or 'tuple' in shape or 'record' in shape or 'node' in shape:return False
        if shape.get('kind')=='native_value' or 'intersection' in shape:return False
        if shape.get('kind'):kinds.add(shape['kind'])
    return bool(kinds) and not spec.get('any') and not kinds.intersection(('object','array')) and not spec.get('array') and not spec.get('nested')
