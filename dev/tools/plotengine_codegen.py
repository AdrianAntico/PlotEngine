"""Code generation helpers over the single native schema; no runtime registry."""
def shape_annotation(shapes,names,depth=0):
    if depth>15:return 'object'
    types=[];literals=[]
    for shape in shapes:
        if 'literal' in shape:literals.append(shape['literal']);continue
        if shape.get('never'):types.append('Never');continue
        if 'intersection' in shape:
            types.extend(shape_annotation(group,names,depth+1) for group in shape['intersection']);continue
        kind=shape.get('kind')
        if kind=='host_object':types.append('JS');continue
        if kind=='integer':types.append('int');continue
        if kind=='native_value':types.append('NativeValue');continue
        if kind in ('number','string','boolean','function','null','date'):
            types.append({'number':'float','string':'str','boolean':'bool','function':'JS','null':'None','date':'date | datetime'}[kind])
        elif 'record' in shape:types.append('Mapping['+('Literal['+', '.join(repr(k) for k in shape['keys'])+']' if shape.get('keys') else 'str')+', '+shape_annotation(shape['record'],names,depth+1)+']')
        elif 'array' in shape:types.append('Sequence['+shape_annotation(shape['array'],names,depth+1)+']')
        elif 'tuple' in shape:
            fields=shape['tuple'];elements=[shape_annotation(f['shapes'],names,depth+1) for f in fields]
            if fields and not any(f['rest'] or f['optional'] for f in fields):types.append('tuple['+', '.join(elements)+']')
            types.append('Sequence['+' | '.join(dict.fromkeys(elements or ['object']))+']')
        elif shape.get('node') in names:types.append(names[shape['node']])
        else:types.append('object')
    if literals:types.insert(0,'Literal['+', '.join(repr(v) for v in literals)+']')
    return ' | '.join(dict.fromkeys(types)) or 'object'

def python_annotation(spec,nodes,names):
    if spec.get('object_values_ref') in names:return 'Mapping[str, '+names[spec['object_values_ref']]+'] | None'
    if spec.get('accepted_shapes'):return shape_annotation(spec['accepted_shapes'],names)+' | None'
    kinds=set(spec.get('kinds',[]));refs=spec.get('refs',[])
    for ref in refs:kinds.update(nodes.get(ref,{}).get('primitives',[]))
    domains=spec.get('value_domains',{})
    scalar_domains=set(domains)-{'array'} if domains else kinds
    types=[]
    spelling={'number':'float','string':'str','boolean':'bool','function':'JS'}
    for kind in sorted(kinds):
        if kind not in spelling or domains and kind not in scalar_domains:continue
        values=domains.get(kind)
        types.append('Literal['+', '.join(repr(v) for v in values)+']' if values else spelling[kind])
    record=spec.get('object_values_ref')
    if record in names:types.append('Mapping[str, '+names[record]+']')
    if not domains or 'object' in domains:
        types.extend(names[ref] for ref in refs if ref in names and ref not in spec.get('array_refs',[]) or ref in names and 'object' in domains)
        if spec.get('node') in names:types.append(names[spec['node']])
    if spec.get('array') or spec.get('nested'):
        elements=[spelling[k] for k in spec.get('array_kinds',[]) if k in spelling]
        for ref in spec.get('array_refs',[]):
            if ref in names:elements.append(names[ref])
            elements.extend(spelling[k] for k in nodes.get(ref,{}).get('primitives',[]) if k in spelling)
        element=' | '.join(dict.fromkeys(elements)) or 'object'
        types.append('Sequence['+element+']')
    if spec.get('any') or not types:types.append('object')
    return ' | '.join(dict.fromkeys(types))+' | None'
