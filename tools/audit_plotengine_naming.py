"""Generation-time public naming contract over the existing native schema."""
from pathlib import Path
import ast,json,keyword
from plotengine_native_names import object_refs
ROOT=Path(__file__).resolve().parents[1]
def audit(write=True):
    schema=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))
    public=schema['public_api'];constructors=public['constructors'];nodes=schema['nodes']
    syntax=ast.parse((ROOT/'python/src/plotengine/styles.py').read_text(encoding='utf-8'))
    classes={n.name:n for n in syntax.body if isinstance(n,ast.ClassDef)}
    pairs=[];errors=[]
    for owner,rec in constructors.items():
        if owner not in classes:errors.append('Missing callable: '+owner);continue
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
    # Every original native typed field is included, including arrays/unions.
    native=[]
    for owner,node in nodes.items():
        if node.get('public_projection_of'):continue
        for key,spec in node.get('keys',{}).items():
            if object_refs(spec,nodes):native.append({'native_path':owner+'.'+key,'constructor':key if key in constructors else None})
    if any(r['constructor'] is None for r in native):errors.append('Missing native typed-field projection')
    record={'contract':'parameter = constructor at every typed depth','constructors':len(constructors),'typed_public_pairs':len(pairs),
        'native_typed_fields':len(native),'pairs':pairs,'operation_pairs':operation_pairs,'typed_operation_pairs':len(operation_pairs),'native_fields':native,'exceptions':public['naming']['exceptions'],
        'errors':errors,'scope':'Source/signature generation check, not exhaustive runtime qualification.'}
    if write:
        (ROOT/'inst/config/plotengine-naming-audit.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8')
        lines=['# Native-name configuration discovery','','Copy a typed parameter name and call it. This holds recursively in R and Python.','','```r','Update(chart, grid3D = grid3D(','  viewControl = viewControl(alpha = 32, beta = 35, distance = 260)', '))','```','','```python','pe.Update(chart, grid3D=pe.grid3D(','    viewControl=pe.viewControl(alpha=32, beta=35, distance=260)', '))','```','','A shared constructor exposes the union of applicable native fields. Its enclosing native component or series validates the authored fields and values. Incompatible use refuses before admission; it is never silently dropped. An explicit `series(type=...)` validates against that native series immediately. Use `series(target=...)` to update an exact existing id or unambiguous name.','','Omitted fields inherit; `NULL`/`None` explicitly clears. Native arrays remain arrays; scalar/callback alternatives remain available where declared. Python `global_` maps to R/native `global`. No retired Style-name aliases are exported.','','R native constructors can share names with base, graphics, utils or data.table functions. Use `PlotEngine::matrix(...)`, for example, for native configuration and `base::matrix(...)` for a data matrix. Namespace qualification preserves the same parameter/callable spelling. Internal base calls are qualified.','','The schema projects three former type-descriptor constructors out of the public API: legend page-formatter and axis-mapper callback inputs are engine-supplied; pictorial-bar `positionExtra` is a generic type descriptor, not an emitted field.','','[Machine-readable field/constructor/native-path/applicability audit](../inst/config/plotengine-naming-audit.json). The audit checks generated signatures and original native declarations; it does not claim exhaustive runtime or browser verification.','','## Component applicability','','Every row is generated from the pinned native schema. See installed constructor help for accepted scalar values, arrays and literal domains. The original native-node paths identify applicability more precisely than family names alone. Use `NativeChart` with the same typed native fields for expert construction; arbitrary executable callbacks remain subject to explicit Trust and safe-export rules.','','| Callable / typed parameter | Applicable native nodes | Native paths |','| --- | --- | --- |']
        for name,rec in constructors.items():
            lines.append('| `'+name+'` | '+', '.join('`'+x+'`' for x in rec['applicable_native_nodes'])+' | '+', '.join('`'+x+'`' for x in rec['native_paths'])+' |')
        (ROOT/'docs/NATIVE-NAME-CONFIGURATION.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    if errors:raise RuntimeError('Naming invariant failed: '+repr(errors[:20]))
    return record
if __name__=='__main__':
    result=audit();print({k:result[k] for k in ('constructors','typed_public_pairs','typed_operation_pairs','native_typed_fields','errors')})
