"""Audit every inventory row. Static and constructor roundtrips are not native paint."""
from pathlib import Path
import argparse,hashlib,inspect,json,keyword,sys,collections,subprocess,typing
parser=argparse.ArgumentParser()
parser.add_argument('--root',type=Path,required=True)
parser.add_argument('--r-formals',type=Path,required=True)
parser.add_argument('--output',type=Path,required=True)
parser.add_argument('--source',action='store_true')
parser.add_argument('--write-inventory',action='store_true')
a=parser.parse_args();root=a.root.resolve()
if a.source:sys.path.insert(0,str(root/'python/src'))
import plotengine as pe
from plotengine._configuration import SCHEMA,PUBLIC,Configuration
inventory_path=root/'inst/config/plotengine-coverage-1.0.0.json'
inventory=json.loads(inventory_path.read_text(encoding='utf-8'))
r=json.loads(a.r_formals.read_text(encoding='utf-8-sig'))
by_node={v['node']:k for k,v in PUBLIC.items()}
class Unresolved(Exception):pass

def issues(shapes,seen=()):
    result=[]
    if not shapes:return ['native value shape not resolved']
    for shape in shapes:
        if 'unresolved' in shape:result.append(shape['unresolved'])
        if 'array' in shape:result+=issues(shape['array'],seen)
        if 'record' in shape:result+=issues(shape['record'],seen)
        for field in shape.get('tuple',[]):result+=issues(field['shapes'],seen)
        node=shape.get('node')
        if node and node not in seen:
            record=SCHEMA['nodes'].get(node)
            if not record:result.append('native node absent: '+node)
            # Child constructors receive their own exhaustive property rows.
    return list(dict.fromkeys(result))

def sample(shapes,depth=0):
    if depth>8:raise Unresolved('recursive sample')
    for shape in shapes:
        if 'literal' in shape:return shape['literal']
        kind=shape.get('kind')
        if kind=='number':return .5
        if kind=='boolean':return True
        if kind=='string':return 'audit'
        if kind=='function':return pe.JS('function(){return 0;}')
        if 'array' in shape:return []
        if 'record' in shape:return {'audit':sample(shape['record'],depth+1)}
        if 'tuple' in shape:return [sample(f['shapes'],depth+1) for f in shape['tuple'] if not f['optional'] and not f['rest']]
        if shape.get('node') in by_node:
            name=by_node[shape['node']]
            return getattr(pe,name)(**({'series':'audit'} if name=='SeriesStyle' else {}))
    raise Unresolved('no serializable closed sample')

def native_path(node,path):
    for at,key in enumerate(path):
        spec=SCHEMA['nodes'].get(node,{}).get('keys',{}).get(key)
        if spec is None:return False
        if at<len(path)-1:
            refs=spec.get('refs',[])+([spec['node']] if spec.get('node') else [])
            node=next((n for n in refs if SCHEMA['nodes'].get(n,{}).get('keys')),None)
    return True

def plain(v):return v.native() if isinstance(v,Configuration) else [plain(x) for x in v] if isinstance(v,(tuple,list)) else {k:plain(x) for k,x in v.items()} if isinstance(v,dict) else v
annotation_checks={}
for name in PUBLIC:
 try:typing.get_type_hints(getattr(pe,name).__init__);annotation_checks[name]=True
 except (NameError,TypeError):annotation_checks[name]=False
results=[]
with pe.Trust(True):
 for row in inventory['properties']:
    ctor=row['constructor'];key=row['formal_R'];public=row['formal_Python'];rec=PUBLIC[ctor]
    signature=inspect.signature(getattr(pe,ctor));parameter=signature.parameters.get(public)
    expected=key+'_' if keyword.iskeyword(key) else key
    target=key in rec.get('targets',[])
    path=row['native_property'].split('.')
    checks={'R_formal':key in r['constructors'].get(ctor,{}).get('formals',[]),'Python_formal':parameter is not None,'canonical_keyword':public==expected,'Python_annotations_resolve':annotation_checks[ctor],'explicit_signature':not any(p.kind in (p.VAR_KEYWORD,p.VAR_POSITIONAL) for p in signature.parameters.values()),'native_path':target or native_path(rec['node'],path),'R_help':('\\item{'+key+'}') in (root/'man'/str(ctor+'.Rd')).read_text(encoding='utf-8')}
    spec=rec['properties'].get(key,{})
    unresolved=[] if target or key in rec.get('components',{}) else issues(spec.get('accepted_shapes',[]))
    roundtrip='not_executed';failure=None
    try:
        value='audit' if target and key!='index' else 0 if target else getattr(pe,key)() if key in rec.get('components',{}) else sample(spec.get('accepted_shapes',[]))
        values={'series':'audit'} if ctor=='SeriesStyle' else {}
        values[public]=value;config=getattr(pe,ctor)(**values)
        if target:assert key not in config.native()
        else:
            actual=config.native()
            for part in path:actual=actual[part]
            assert actual==plain(value)
        roundtrip='passed'
    except Unresolved as exc:unresolved.append(str(exc))
    except Exception as exc:failure=type(exc).__name__+': '+str(exc)
    status='unresolved' if unresolved or failure or not all(checks.values()) else 'supported_static_and_constructor_roundtrip'
    result={'id':ctor+'.'+key,'status':status,'checks':checks,'unresolved':unresolved,'constructor_roundtrip':roundtrip,'failure':failure,'native_execution':'not individually executed; representative installed/browser qualification is separate'}
    results.append(result)
summary=dict(collections.Counter(x['status'] for x in results))
baseline_commit='31e592123be046d2198919ee592ad7d37b3edc16'
baseline=json.loads(subprocess.check_output(['git','show',baseline_commit+':inst/config/plotengine-coverage-1.0.0.json'],cwd=root))
identity=lambda row:(row['constructor'],row['formal_R'],row['formal_Python'],row['native_property'])
original={identity(row) for row in baseline['properties']}
current={identity(row) for row in inventory['properties']}
missing=sorted(original-current)
assert len(original)==10360,'Original inventory denominator changed'
assert not missing,'Original mapping identities were dropped: '+repr(missing)
original_ids={row['constructor']+'.'+row['formal_R'] for row in baseline['properties']}
original_summary=dict(collections.Counter(row['status'] for row in results if row['id'] in original_ids))

report={'mode':'source' if a.source else 'installed','package_path':pe.__file__,'schema_sha256':hashlib.sha256((Path(pe.__file__).parent/'assets/echarts-option-6.1.0.json').read_bytes()).hexdigest(),'mapping_count':len(results),'baseline_mapping_count':10360,'additional_mappings':len(results)-10360,'summary':summary,'original_mapping_summary':original_summary,'baseline_commit':baseline_commit,'original_mapping_identities_preserved':not missing,'scope':{'R':'actual exported formals and help; focused runtime cases separately','Python':'actual signatures, resolved annotations, per-row native serialization roundtrip','browser':'not performed by this audit'},'rows':results,'complete':False}
a.output.parent.mkdir(parents=True,exist_ok=True);a.output.write_text(json.dumps(report,indent=2),encoding='utf-8')
if a.write_inventory:
    for row,result in zip(inventory['properties'],results):row['audit']=result
    inventory['audit']={k:v for k,v in report.items() if k not in ('rows','package_path')}
    inventory['audit']['package_path']='python/src/plotengine/__init__.py'
    inventory['complete']=False
    inventory_path.write_text(json.dumps(inventory,indent=2),encoding='utf-8')
print(json.dumps({k:v for k,v in report.items() if k!='rows'},indent=2))
