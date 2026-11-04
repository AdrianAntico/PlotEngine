"""Audit real installed signatures against the single native configuration authority."""
import inspect,json,keyword,typing,hashlib
import plotengine as pe
from plotengine._configuration import SCHEMA
conflicts=[];formal_count=0
for name,record in SCHEMA['public_api']['constructors'].items():
 constructor=getattr(pe,name);parameters=inspect.signature(constructor).parameters
 assert not any(v.kind in (v.VAR_POSITIONAL,v.VAR_KEYWORD) for v in parameters.values()),name
 typing.get_type_hints(constructor.__init__)
 for native in record['properties']:
  public=native+'_' if keyword.iskeyword(native) else native
  assert public in parameters,(name,native,public)
  formal_count+=1
  if keyword.iskeyword(native):
   assert getattr(pe,name)(**{public:True}).native()[native] is True
   conflicts.append(dict(constructor=name,native=native,Python=public,R=native))
 for public in parameters:
  if public.endswith('_') and public[:-1] in record['properties']:
   assert keyword.iskeyword(public[:-1]),(name,public,'unapproved alias')
for name in pe.__all__:
 obj=getattr(pe,name)
 if inspect.isfunction(obj):typing.get_type_hints(obj)
all_conflicts=[dict(node=n,native=k,Python=k+'_',R=k) for n,r in SCHEMA['nodes'].items() for k in r.get('keys',{}) if keyword.iskeyword(k)]
assert len(conflicts)==len(all_conflicts)
print(json.dumps(dict(package_file=pe.__file__,configuration_constructors=len(SCHEMA['public_api']['constructors']),native_configuration_formals=formal_count,keyword_conflicts=conflicts,all_native_conflicts=all_conflicts,signatures='actual explicit callables',type_hints='resolved',coverage_complete=False),indent=2))
