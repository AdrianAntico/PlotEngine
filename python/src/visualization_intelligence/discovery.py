"""Read the authoritative catalog; Python availability is derived, not a registry."""
from importlib.resources import files
import json
import inspect
from copy import deepcopy

def capabilities(query: str | None = None) -> list[dict]:
    from .spec import _constructors
    catalog=json.loads(files(__package__).joinpath('assets/capabilities.json').read_text(encoding='utf-8'))
    out=[];constructors=_constructors()
    for item in catalog['capabilities']:
        if query and query.lower() not in json.dumps(item).lower():continue
        row=deepcopy(item);names=[n['name'] for n in row.get('discovery',{}).get('constructors',[])]
        row['python_bindings']=[dict(shared_constructor=n,python=constructors[n].__name__,signature=str(inspect.signature(constructors[n]))) for n in names if n in constructors]
        row['python_constructors']=sorted({b['python'] for b in row['python_bindings']})
        row['python_available']=bool(row['python_constructors']);row['python_scope']='Constructor availability, not independent acceptance or full R capability parity';out.append(row)
    return out

def shared_assets() -> dict:
    return json.loads(files(__package__).joinpath('assets/shared-assets.json').read_text(encoding='utf-8'))
