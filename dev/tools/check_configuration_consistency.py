"""Complete public configuration inventory plus executable-example enforcement.

Signature/admission evidence is distinct from native/runtime/browser evidence.
Run with the installed PlotEngine on PYTHONPATH. No observations are scanned.
"""
import ast,inspect,json,keyword,hashlib,argparse
from pathlib import Path
import plotengine as pe
from plotengine._configuration import SCHEMA
ROOT=Path(__file__).resolve().parents[2]
HOST={'ComponentsParams','NamedComponentsParams','DisplayParams','DisplayBreakpointParams','DisplayAspectParams','GuideParams'}

def inventory():
    api=SCHEMA['public_api'];interface=api['interface'];rows=[];errors=[];routes={}
    for kind in ('constructors','operations'):
        for owner,fields in interface[kind].items():
            public=owner[0].upper()+owner[1:]+'Params' if kind=='constructors' else owner
            fn=getattr(pe,public);sig=inspect.signature(fn)
            expected={k+'_' if keyword.iskeyword(k) else k for k,f in fields.items() if 'Python' in f.get('hosts',['R','Python'])}
            if set(sig.parameters)!=expected:errors.append(public+' signature differs from inventory')
            if any(v.kind in (v.VAR_KEYWORD,v.VAR_POSITIONAL) for v in sig.parameters.values()):errors.append(public+' has opaque configuration arguments')
            for key,f in fields.items():
                mode=f['kind'];native=f['native'];disposition=''
                if mode=='params':
                    child=f['constructor'][0].upper()+f['constructor'][1:]+'Params'
                    disposition='named typed child'
                    if f.get('array'):disposition+='; ComponentsParams preserves arbitrary multiplicity/order/native ids' if f['constructor']!='dataZoom' else '; named InsideZoomParams and SliderZoomParams plus ComponentsParams'
                    if f.get('record'):disposition+='; NamedComponentsParams preserves exact native record keys'
                    routes.setdefault(child,[]).append(public+'.'+key)
                elif mode=='zoom':disposition='explicit named specialized native zoom mode; no type string'
                elif mode=='collection':disposition='ordered typed additional zoom modes' if owner=='dataZoom' else 'typed collection of matching '+public+' values'
                elif mode=='guide':disposition='GuideParams binds supplied column names, existing compiler only'
                elif mode=='display':disposition='DisplayParams with typed breakpoint/aspect children'
                elif mode=='js':disposition='explicit JS argument; existing trust/security boundary'
                elif mode=='title':disposition='simple scalar shortcut; conflicts with typed text refuse'
                elif mode=='model':disposition='data/model/lifecycle argument; charts, layers, tables, identity selectors and replacement are not anonymous configuration'
                else:disposition='ordinary native scalar/array/tuple/identity-keyed data; object configuration requires matching Params route'
                rows.append(dict(owner=public,parameter=key,native=native,kind=mode,disposition=disposition,constructor=f.get('constructor'),repeated=bool(f.get('array')),named_record=bool(f.get('record'))))
    declared_owners={r['owner'] for r in rows}
    exported=[]
    for name in sorted(set(pe.__all__)):
        value=getattr(pe,name)
        if not callable(value):continue
        sig=inspect.signature(value)
        if name not in declared_owners:
            for key,param in sig.parameters.items():
                mode='typed host/configuration child' if key.endswith('Params') else 'typed host layout records' if key in ('breakpoints','aspects') else 'explicit scalar/data/model input'
                rows.append(dict(owner=name,parameter=key,kind=mode,native=key,disposition='Examined exported signature; existing public constructor or explicit data/model semantics',annotation=str(param.annotation)))
        signature=str(sig);exported.append(dict(name=name,signature=signature,scope='native typed configuration' if name.endswith('Params') and name not in HOST else 'typed host configuration' if name in HOST else 'chart/data/lifecycle operation'))
    # Discoverable direct constructors themselves are routes even when only
    # reachable through a native union or explicit NativeChart configuration.
    for native in interface['constructors']:
        public=native[0].upper()+native[1:]+'Params';routes.setdefault(public,[]).insert(0,'help('+public+'); '+public+'(...)')
    routes.update({n:['help('+n+'); '+n+'(...)'] for n in HOST})
    examples=[]
    for base in (ROOT/'inst/examples/plotengine',ROOT/'python/examples'):
        for path in sorted(base.rglob('*.py')):
            tree=ast.parse(path.read_text(encoding='utf-8'));issues=[]
            definitions={n.targets[0].id:n.value for n in ast.walk(tree) if isinstance(n,ast.Assign) and len(n.targets)==1 and isinstance(n.targets[0],ast.Name)}
            for node in ast.walk(tree):
                if not isinstance(node,ast.Call):continue
                owner=node.func.attr if isinstance(node.func,ast.Attribute) else node.func.id if isinstance(node.func,ast.Name) else ''
                fields=interface['constructors'].get(owner[:1].lower()+owner[1:-6],{}) if owner.endswith('Params') else interface['operations'].get(owner,{})
                public_call=isinstance(node.func,ast.Attribute) and isinstance(node.func.value,ast.Name) and node.func.value.id in ('pe','plotengine') and owner in pe.__all__
                allowed=inspect.signature(getattr(pe,owner)).parameters if public_call else None
                for kw in node.keywords:
                    f=fields.get(kw.arg,{})
                    if allowed is not None and kw.arg is not None and kw.arg not in allowed:issues.append(str(node.lineno)+': unknown public keyword '+kw.arg)
                    assigned=definitions.get(kw.value.id) if isinstance(kw.value,ast.Name) else None
                    if f.get('kind')=='params' and isinstance(assigned,(ast.List,ast.Tuple,ast.Dict)):issues.append(str(node.lineno)+': anonymous configuration through helper variable '+kw.value.id)
                    if f.get('kind')=='params' and isinstance(kw.value,(ast.List,ast.Tuple,ast.Dict)):issues.append(str(node.lineno)+': '+kw.arg+' anonymous configuration')
                    if kw.arg=='guide' and isinstance(kw.value,ast.Dict):issues.append(str(node.lineno)+': obsolete guide mapping')
                if owner=='DataZoomParams' and any(k.arg not in ('InsideZoomParams','SliderZoomParams','ComponentsParams') for k in node.keywords):issues.append(str(node.lineno)+': obsolete zoom arguments')
            examples.append(dict(source=path.relative_to(ROOT).as_posix(),sha256=hashlib.sha256(path.read_bytes()).hexdigest(),parsed=True,issues=issues));errors.extend(path.name+': '+i for i in issues)
    return dict(contract='Typed configuration consistency 1.0',baseline='8232ff86197828a4bf38e565204d4fb1d0168d28',scope='All exported public signatures, every declared configuration/operation field, host Params, delegated families and maintained Python examples. R parsed-example and installed signature results recorded separately. This is NOT exhaustive native runtime qualification.',native_constructors=len(interface['constructors']),original_families=len(api['family_roles']),fields=rows,exports=exported,discovery_routes=routes,examples=examples,exceptions=['Prepared data, coordinate/category/color arrays, GeoJSON and native observation records retain their supplied-data semantics.','Native identity-keyed perTarget assignments remain explicit data records; no arbitrary option dictionaries.','Display chart collections, typed layers, World retained templates and replacement charts are model objects, not hidden configuration schemas.','ECharts runtime outputs/PlotOption and safe exports are representations, not authoring constructors.','Historical provenance/qualification inventories retain source-specific obsolete syntax, never current usage instructions.'],errors=errors)
if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--output',type=Path,default=ROOT/'inst/config/public-configuration-audit.json');a=parser.parse_args();result=inventory();a.output.write_text(json.dumps(result,indent=2)+'\n',encoding='utf-8');print(json.dumps({k:len(result[k]) for k in ('fields','exports','discovery_routes','examples','errors')}));raise SystemExit(bool(result['errors']))
