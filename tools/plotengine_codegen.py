"""Code generation helpers over the single native schema; no runtime registry."""
def python_annotation(spec,nodes,names):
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
