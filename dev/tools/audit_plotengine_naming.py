"""Generation-time public naming contract over the existing native schema."""
from pathlib import Path
import ast,json,keyword,re
from plotengine_native_names import object_refs
ROOT=Path(__file__).resolve().parents[2]
def audit(write=True):
    schema=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))
    public=schema['public_api'];constructors=public['constructors'];nodes=schema['nodes']
    syntax=ast.parse((ROOT/'python/src/plotengine/styles.py').read_text(encoding='utf-8'))
    if any(isinstance(n,ast.ClassDef) and n.name=='TitleParams' for n in syntax.body):
        from audit_params_surface import check
        source=check(ROOT,write=write)
        record=json.loads((ROOT/'inst/config/plotengine-naming-audit.json').read_text(encoding='utf-8'))
        record['source_verification']=source
        return record
    classes={n.name:n for n in syntax.body if isinstance(n,ast.ClassDef)}
    r_source=(ROOT/'R/zzzz_plotengine_styles.R').read_text(encoding='utf-8')
    namespace=set(re.findall(r'^export\(([^)]+)\)',(ROOT/'NAMESPACE').read_text(encoding='utf-8'),re.M))
    pairs=[];errors=[]
    for owner,rec in constructors.items():
        if owner not in classes:errors.append('Missing callable: '+owner);continue
        match=re.search(r'^'+re.escape(owner)+r'\s*<-\s*function\(([^\n]*)\)\s*\.pe_configuration',r_source,re.M)
        expected=set(rec['targets'])|set(rec['properties'])|set(rec.get('components',{}))
        actual=set(part.split('=')[0].strip().strip('`') for part in match[1].split(',')) if match else set()
        if actual!=expected:errors.append('R/Python formal mismatch: '+owner)
        if owner not in namespace:errors.append('Missing R exported callable: '+owner)
        init=next((x for x in classes[owner].body if isinstance(x,ast.FunctionDef) and x.name=='__init__'),None)
        if init is None:init=next(x for x in syntax.body if isinstance(x,ast.FunctionDef) and x.name=='_init_'+owner)
        signatures={x.arg:ast.unparse(x.annotation) for x in init.args.kwonlyargs}
        for key,spec in rec['properties'].items():
            refs=object_refs(spec,nodes)
            if not refs:continue
            py=key+'_' if keyword.iskeyword(key) else key
            if key not in constructors:errors.append(owner+'.'+key+' has no callable');continue
            annotation=signatures.get(py,'')
            typed={n.id for n in ast.walk(ast.parse(annotation,mode='eval')) if isinstance(n,ast.Name) and n.id in constructors}
            if typed!={key}:errors.append(owner+'.'+key+' annotation candidates '+repr(sorted(typed)))
            pairs.append({'owner':owner,'parameter_R':key,'parameter_Python':py,'constructor_R':key,'constructor_Python':py,
                'native_path':rec.get('mappings',{}).get(key,key),'applicable_native_nodes':rec['applicable_native_nodes'],
                'accepted_native_nodes':refs,'accepted_values':spec.get('value_domains',{}),
                'validation':'Original enclosing native schema refuses incompatible properties; NULL/None clears.'})
    api=ast.parse((ROOT/'python/src/plotengine/api.py').read_text(encoding='utf-8'))
    operation_pairs=[]
    for function in api.body:
        if not isinstance(function,ast.FunctionDef):continue
        for parameter in function.args.args+function.args.kwonlyargs:
            if parameter.annotation is None:continue
            typed={n.id for n in ast.walk(parameter.annotation) if isinstance(n,ast.Name) and n.id in constructors}
            if not typed:continue
            key=parameter.arg[:-1] if parameter.arg.endswith('_') and keyword.iskeyword(parameter.arg[:-1]) else parameter.arg
            if typed!={key}:errors.append(function.name+'.'+key+' ambiguous annotation '+repr(sorted(typed)))
            operation_pairs.append({'operation':function.name,'parameter':parameter.arg,'constructor':key,
                'native_path':public.get('charts',{}).get(function.name,{}).get('components',{}).get(key,key)})
    r_api=(ROOT/'R/zzzzz_plotengine_api.R').read_text(encoding='utf-8')
    for pair in operation_pairs:
        name=pair['operation'];line=next((line for line in r_api.splitlines() if line.startswith(name+' <- function(')),None)
        arguments=line.split('function(',1)[1].split(') .pe_',1)[0] if line else ''
        formal_names={part.split('=')[0].strip().strip('`') for part in arguments.split(',')}
        native=pair['parameter'][:-1] if pair['parameter'].endswith('_') and keyword.iskeyword(pair['parameter'][:-1]) else pair['parameter']
        if native not in formal_names:errors.append('Missing R operation typed formal: '+name+'.'+native)
    # Applicability is derived from native series references, not guessed from names.
    # Root components remain separate: a legend style can be authored on any family
    # even when that family's series does not own the same style field.
    cache={}
    def reachable(seed):
        if seed in cache:return cache[seed]
        seen=set();pending=[seed]
        while pending:
            node=pending.pop()
            if node in seen or node in ('EChartsOption','ECUnitOption','ECBasicOption','SeriesAny'):continue
            seen.add(node)
            for spec in nodes.get(node,{}).get('keys',{}).values():pending.extend(object_refs(spec,nodes))
        cache[seed]=seen;return seen
    family_nodes={}
    for family,rec in public['charts'].items():
        if family.endswith('Layer'):continue
        family_nodes[family]=set().union(*(reachable(schema['series_types'][kind]) for kind in rec.get('native_types',[rec['native']]) if kind in schema['series_types']))
    for pair in pairs:
        spec=constructors[pair['owner']]['properties'][pair['parameter_R']]
        contexts=set(spec.get('applicable_native_nodes',[]))
        pair['series_applicable_chart_families']=[family for family,seen in family_nodes.items() if contexts & seen]
        pair['direct_chart_constructor_exposure']=[row['operation'] for row in operation_pairs if row['constructor']==pair['owner'] and row['operation'] in family_nodes]
        pair['applicability_note']='Series-scoped family reachability; root-component paths are independently permitted and must satisfy their own native context.'
    property_applicability=[]
    for owner,rec in constructors.items():
        for key,spec in rec['properties'].items():
            path=rec.get('mappings',{}).get(key,key).split('.')
            current=list(rec['applicable_native_nodes'])
            for part in path[:-1]:current=[ref for node in current for ref in object_refs(nodes.get(node,{}).get('keys',{}).get(part,{}),nodes)]
            contexts=spec.get('applicable_native_nodes') or [node for node in current if path[-1] in nodes.get(node,{}).get('keys',{})]
            property_applicability.append({'constructor':owner,'parameter':key,'native_path':'.'.join(path),
                'native_contexts':contexts,'series_applicable_chart_families':[family for family,seen in family_nodes.items() if set(contexts)&seen],
                'accepted_values':spec.get('value_domains',{}),'native_declaration':spec.get('native_type'),
                'incompatible_use':'Refused against the enclosing native component/series; a root component is distinct from a series property.'})
    # Every original native typed field is included, including arrays/unions.
    native=[]
    for owner,node in nodes.items():
        if node.get('public_projection_of'):continue
        for key,spec in node.get('keys',{}).items():
            if object_refs(spec,nodes):native.append({'native_path':owner+'.'+key,'constructor':key if key in constructors else None})
    if any(r['constructor'] is None for r in native):errors.append('Missing native typed-field projection')
    record={'contract':'parameter = constructor at every typed depth','constructors':len(constructors),'typed_public_pairs':len(pairs),
        'native_typed_fields':len(native),'property_applicability':property_applicability,'documented_properties':len(property_applicability),'pairs':pairs,'operation_pairs':operation_pairs,'typed_operation_pairs':len(operation_pairs),'native_fields':native,'exceptions':public['naming']['exceptions'],
        'R_source_signature_parity':True,'R_exports_checked':len(constructors),'errors':errors,'scope':'Source/signature generation check, not exhaustive runtime qualification.'}
    if write:
        (ROOT/'inst/config/plotengine-naming-audit.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8')
        lines=['# Native-name configuration discovery','','Copy a typed parameter name and call it. This holds recursively in R and Python.','','```r','Update(chart, grid3D = grid3D(','  viewControl = viewControl(alpha = 32, beta = 35, distance = 260)', '))','```','','```python','pe.Update(chart, grid3D=pe.grid3D(','    viewControl=pe.viewControl(alpha=32, beta=35, distance=260)', '))','```','','A shared constructor exposes the union of applicable native fields. Its enclosing native component or series validates the authored fields and values. Incompatible use refuses before admission; it is never silently dropped. An explicit `series(type=...)` validates against that native series immediately. Use `series(target=...)` to update an exact existing id or unambiguous name.','','Omitted fields inherit; `NULL`/`None` explicitly clears. Native arrays remain arrays; scalar/callback alternatives remain available where declared. Python `global_` maps to R/native `global`. No retired Style-name aliases are exported.','','R native constructors can share names with base, graphics, utils or data.table functions. Use `PlotEngine::matrix(...)`, for example, for native configuration and `base::matrix(...)` for a data matrix. Namespace qualification preserves the same parameter/callable spelling. Internal base calls are qualified.','','The schema projects three former type-descriptor constructors out of the public API: legend page-formatter and axis-mapper callback inputs are engine-supplied; pictorial-bar `positionExtra` is a generic type descriptor, not an emitted field.','','[Machine-readable field/constructor/native-path/applicability audit](../inst/config/plotengine-naming-audit.json). The audit checks generated signatures and original native declarations; it does not claim exhaustive runtime or browser verification.','','## Component applicability','','The machine-readable audit also lists series-scoped chart-family applicability for each typed field, derived by following native references from each family. Root components such as legends and toolboxes have separate native contexts; availability of a constructor does not make every union field applicable to every family.','','Every row is generated from the pinned native schema. See installed constructor help for accepted scalar values, arrays and literal domains. The original native-node paths identify applicability more precisely than family names alone. Use `NativeChart` with the same typed native fields for expert construction; arbitrary executable callbacks remain subject to explicit Trust and safe-export rules.','','| Callable / typed parameter | Applicable native nodes | Native paths |','| --- | --- | --- |']
        for name,rec in constructors.items():
            lines.append('| `'+name+'` | '+', '.join('`'+x+'`' for x in rec['applicable_native_nodes'])+' | '+', '.join('`'+x+'`' for x in rec['native_paths'])+' |')
        (ROOT/'docs-site/source/docs/NATIVE-NAME-CONFIGURATION.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    if errors:raise RuntimeError('Naming invariant failed: '+repr(errors[:20]))
    return record
if __name__=='__main__':
    result=audit();print({k:result[k] for k in ('constructors','typed_public_pairs','typed_operation_pairs','native_typed_fields','errors')})
