"""Audit every inventory row. Static and constructor roundtrips are not native paint."""
from pathlib import Path
import argparse,hashlib,inspect,json,keyword,sys,collections,subprocess,typing,re
from datetime import date,datetime
parser=argparse.ArgumentParser()
parser.add_argument('--root',type=Path,required=True)
parser.add_argument('--r-formals',type=Path,required=True)
parser.add_argument('--output',type=Path,required=True)
parser.add_argument('--source',action='store_true')
parser.add_argument('--write-inventory',action='store_true')
parser.add_argument('--r-roundtrips',type=Path,help='Existing schema-bound exported R constructor roundtrip results')
parser.add_argument('--r-cases',type=Path,help='Optional typed constructor samples for the R runtime audit; does not execute native rendering')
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
        if 'intersection' in shape:
            for group in shape['intersection']:result+=issues(group,seen)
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
    if shapes and all(shape.get('never') for shape in shapes):return None
    for shape in shapes:
        if 'literal' in shape:return shape['literal']
        if shape.get('never'):continue
        if 'intersection' in shape:
            from plotengine._configuration import _shape_matches
            for group in shape['intersection']:
                try:value=sample(group,depth+1)
                except Unresolved:continue
                if _shape_matches(value,[shape]):return value
            continue
        kind=shape.get('kind')
        if kind=='host_object':return pe.JS("document.createElement("+repr({'HTMLCanvasElement':'canvas','HTMLImageElement':'img'}.get(shape['native_type'],'div'))+")")
        if kind=='integer':return shape.get('minimum',1)
        if kind=='native_value':return ['sample',.5,None]
        if kind=='date':return date(2020,1,2)
        if kind=='number':return .5
        if kind=='boolean':return True
        if kind=='string':return 'audit'
        if kind=='function':return pe.JS('function(){return 0;}')
        if 'array' in shape:return []
        if 'record' in shape:return {(shape['keys'][0] if shape.get('keys') else 'audit'):sample(shape['record'],depth+1)}
        if 'tuple' in shape:return [sample(f['shapes'],depth+1) for f in shape['tuple'] if not f['optional'] and not f['rest']]
        node=SCHEMA['nodes'].get(shape.get('node'),{})
        if shape.get('node') not in by_node and node.get('union'):
            try:return sample([{'node':member} for member in node['union']],depth+1)
            except Unresolved:pass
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

def root_cause(spec,unresolved,failure):
    if failure:return 'runtime_constructor_or_signature_failure'
    text=' '.join(unresolved)
    if not unresolved:return 'resolved_source_and_serialization'
    if re.search(r'\b(?:HTMLImageElement|HTMLCanvasElement|HTMLElement|HTMLDivElement|Node)\b',text):return 'browser_host_object_arm'
    if 'GL manual array' in text:return 'gl_array_contract'
    if 'native node absent' in text:return 'native_reference_binding'
    if 'native value shape not resolved' in text:return 'missing_declared_value_shape'
    if any(x in text for x in ('MapperParam','ProjectionStream)',"number[]):",'Animator<','TextState','contentSize:')):return 'method_or_callback_signature_parser'
    if re.search(r'\b(T|VAL|ORIITEM|StateOption)\b',text):return 'unbound_generic_or_indexed_type'
    if text.strip()=='no serializable closed sample':return 'no_authorable_sample_or_native_never'
    if '{' in text:return 'anonymous_structural_union'
    return 'unresolved_native_declaration'

def plain(v):
 if isinstance(v,(date,datetime)):return v.isoformat()
 return v.native() if isinstance(v,Configuration) else [plain(x) for x in v] if isinstance(v,(tuple,list)) else {k:plain(x) for k,x in v.items()} if isinstance(v,dict) else v
def r_value(value):
    if isinstance(value,Configuration):return {'kind':'configuration','constructor':value._name,'values':{k:r_value(v) for k,v in value._values.items()}}
    if isinstance(value,pe.JS):return {'kind':'javascript','value':value.javascript}
    if isinstance(value,(date,datetime)):return {'kind':'date','value':value.isoformat()}
    if value is None:return {'kind':'null'}
    if isinstance(value,(list,tuple)):return {'kind':'array','values':[r_value(v) for v in value]}
    if isinstance(value,dict):return {'kind':'record','values':{k:r_value(v) for k,v in value.items()}}
    return {'kind':'scalar','value':value}
r_cases=[]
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
        if a.r_cases:r_cases.append({'id':ctor+'.'+key,'constructor':ctor,'property':key,'native_path':path,'target':target,'input':r_value(value)})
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
    if status=='supported_static_and_constructor_roundtrip' and spec.get('accepted_shapes') and all(s.get('never') for s in spec['accepted_shapes']):status='native_declaration_clear_only'
    result={'id':ctor+'.'+key,'status':status,'root_cause':root_cause(spec,unresolved,failure),'checks':checks,'unresolved':unresolved,'constructor_roundtrip':roundtrip,'failure':failure,'native_execution':'not individually executed; representative installed/browser qualification is separate'}
    results.append(result)
checkpoint_commit='a44d2988333ed5a86762453b75086a9eb6221be2'
checkpoint=json.loads(subprocess.check_output(['git','show',checkpoint_commit+':inst/config/plotengine-coverage-1.0.0.json'],cwd=root))
checkpoint_by_id={row['constructor']+'.'+row['formal_R']:row for row in checkpoint['properties']}
active_by_id={row['id']:row for row in results}
active_by_native={(row['native_node'],row['formal_R'],row['native_property']):row for row in inventory['properties']}
superseded=[]
# Preserve every old record, while removing fake interfaces rather than keeping aliases.
for old_id,old in checkpoint_by_id.items():
    if old_id in active_by_id:continue
    node=SCHEMA['nodes'].get(old['native_node'],{})
    inert=node.get('native_inert_defaults',{}).get(old['formal_R'])
    if inert:
        assert inert['consumers']==[] and inert['source'].startswith('package/src/chart/graphGL/')
        superseded.append({'id':old_id,'status':'unsupported_inert_native_default','root_cause':'native_default_without_consumer','native_node':old['native_node'],'replacement':'no replacement: upstream default has no native consumer','source_proof':inert,'native_runtime':'not a claimed capability'})
        continue
    native_kind=next((key for key in ('native_instance_type','native_callable_type','native_callback_input') if node.get(key)),None)
    if native_kind:
        superseded.append({'id':old_id,'status':'engine_type_not_configuration_constructor','root_cause':native_kind,'native_node':old['native_node'],'replacement':'JS at the actual native property; native instances/callback inputs are not Style objects','source_role_verified':True,'native_runtime':'not separately claimed'})
        continue
    methods=[name for name,params in node.get('method_parameters',{}).items() if old['formal_R'] in params]
    if methods:
        replacements=[old['constructor']+'.'+name for name in methods]
        assert all(name in active_by_id for name in replacements),old_id
        superseded.append({'id':old_id,'status':'corrected_method_parameter_artifact','root_cause':'method_signature_parser','replacement':replacements,'native_node':old['native_node'],'source_role_verified':True,'native_runtime':'not separately claimed'})
        continue
    assert '.' in old['native_node'] and old['native_node'].endswith('$2'),old_id
    node_name=old['native_node'][:-2]
    replacement=active_by_native.get((node_name,old['formal_R'],old['native_property']))
    assert replacement and old['accepted_schema'].get('native_type')==replacement['accepted_schema'].get('native_type'),old_id
    superseded.append({'id':old_id,'status':'superseded_duplicate_generated_constructor','root_cause':'anonymous_namespace_collision','replacement':replacement['constructor']+'.'+replacement['formal_R'],'native_declaration_unchanged':True,'native_runtime':'not separately claimed'})
retired_by_id={row['id']:row for row in superseded}
checkpoint_summary=dict(collections.Counter(active_by_id[row_id]['status'] if row_id in active_by_id else retired_by_id[row_id]['status'] for row_id in checkpoint_by_id))
summary=dict(collections.Counter(x['status'] for x in results))
baseline_commit='31e592123be046d2198919ee592ad7d37b3edc16'
baseline=json.loads(subprocess.check_output(['git','show',baseline_commit+':inst/config/plotengine-coverage-1.0.0.json'],cwd=root))
identity=lambda row:(row['constructor'],row['formal_R'],row['formal_Python'],row['native_property'])
original={identity(row) for row in baseline['properties']}
current={identity(row) for row in inventory['properties']}
missing=sorted(original-current)
assert len(original)==10360,'Original inventory denominator changed'
assert all(row[0]+'.'+row[1] in retired_by_id for row in missing),'Unaccounted original mappings: '+repr(missing)
original_ids={row['constructor']+'.'+row['formal_R'] for row in baseline['properties']}
original_summary=dict(collections.Counter(active_by_id[row_id]['status'] if row_id in active_by_id else retired_by_id[row_id]['status'] for row_id in original_ids))

original_closure=[]
for row_id,old in checkpoint_by_id.items():
    prior=old.get('audit',{})
    if row_id not in original_ids or prior.get('status')!='unresolved':continue
    current_row=active_by_id.get(row_id,retired_by_id.get(row_id))
    original_closure.append({'id':row_id,'checkpoint_status':prior['status'],'checkpoint_unresolved':prior.get('unresolved',[]),'checkpoint_failure':prior.get('failure'),'root_cause':root_cause(old['accepted_schema'],prior.get('unresolved',[]),prior.get('failure')),'current_status':current_row['status'],'current_native_runtime':current_row.get('native_execution',current_row.get('native_runtime'))})
assert len(original_closure)==1137,'Original unresolved denominator changed'

report={'mode':'source' if a.source else 'installed','package_path':pe.__file__,'schema_sha256':hashlib.sha256((Path(pe.__file__).parent/'assets/echarts-option-6.1.0.json').read_bytes()).hexdigest(),'mapping_count':len(results),'baseline_mapping_count':10360,'additional_mappings':len(results)-10360,'summary':summary,'original_mapping_summary':original_summary,'baseline_commit':baseline_commit,'original_mapping_identities_preserved':not missing,'original_mappings_all_accounted':all(row_id in active_by_id or row_id in retired_by_id for row_id in original_ids),'checkpoint_commit':checkpoint_commit,'checkpoint_mapping_count':len(checkpoint_by_id),'checkpoint_mapping_summary':checkpoint_summary,'checkpoint_mappings_all_accounted':len(checkpoint_by_id)==len([i for i in checkpoint_by_id if i in active_by_id])+len(superseded),'superseded_rows':superseded,'original_unresolved_closure':{'count':len(original_closure),'root_causes':dict(collections.Counter(row['root_cause'] for row in original_closure)),'dispositions':dict(collections.Counter(row['current_status'] for row in original_closure)),'rows':original_closure},'root_cause_summary':dict(collections.Counter(row['root_cause'] for row in results)),'scope':{'R':'actual exported formals and help; focused runtime cases separately','Python':'actual signatures, resolved annotations, per-row native serialization roundtrip','browser':'not performed by this audit'},'rows':results,'complete':False}
if a.r_roundtrips:
    rr=json.loads(a.r_roundtrips.read_text(encoding='utf-8-sig'))
    assert rr['schema_sha256']==report['schema_sha256'],'R roundtrips are bound to a different schema'
    by_id={row['id']:row for row in rr['rows']}
    assert set(by_id)=={row['id'] for row in results},'R roundtrip denominator differs'
    for row in results:
        row['R_constructor_roundtrip']=by_id[row['id']]['status']
        row['R_constructor_failure']=by_id[row['id']]['failure']
    report['R_constructor_roundtrip_summary']={**dict(collections.Counter(row['R_constructor_roundtrip'] for row in results)),'clear_only_declarations_included':summary.get('native_declaration_clear_only',0)}
    report['scope']['R']='actual exported formals/help and one sampled constructor admission/native readback per mapping; often empty containers; not exhaustive union-arm, serialization transport or native/browser execution; installation identity is recorded in the supplied R evidence'
    report['R_constructor_evidence_sha256']=hashlib.sha256(a.r_roundtrips.read_bytes()).hexdigest()
a.output.parent.mkdir(parents=True,exist_ok=True);a.output.write_text(json.dumps(report,indent=2),encoding='utf-8')
if a.write_inventory:
    for row,result in zip(inventory['properties'],results):row['audit']=result
    inventory['audit']={k:v for k,v in report.items() if k not in ('rows','package_path')}
    inventory['audit']['package_path']='python/src/plotengine/__init__.py'
    inventory['superseded_mappings']=superseded
    inventory['complete']=False
    inventory_path.write_text(json.dumps(inventory,indent=2),encoding='utf-8')
if a.r_cases:
    a.r_cases.write_text(json.dumps({'schema_sha256':report['schema_sha256'],'scope':'One sampled constructor roundtrip per active mapping, often using empty containers. No exhaustive union-arm, R serialization transport or native/browser execution claim.','cases':r_cases},indent=2),encoding='utf-8')
print(json.dumps({k:v for k,v in report.items() if k not in ('rows','original_unresolved_closure','superseded_rows')},indent=2))
