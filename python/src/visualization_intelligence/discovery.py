"""Read the authoritative catalog; Python availability is derived, not a registry."""
from importlib.resources import files
import json
from copy import deepcopy

def capabilities(query: str | None = None) -> list[dict]:
    from .spec import _constructors
    catalog=json.loads(files(__package__).joinpath('assets/capabilities.json').read_text(encoding='utf-8'))
    out=[];constructors=_constructors()
    for item in catalog['capabilities']:
        if query and query.lower() not in json.dumps(item).lower():continue
        row=deepcopy(item);names=[n['name'] for n in row.get('discovery',{}).get('constructors',[])]
        row['python_constructors']=[n for n in names if n in constructors]
        row['python_available']=bool(row['python_constructors']);out.append(row)
    return out

def shared_assets() -> dict:
    return json.loads(files(__package__).joinpath('assets/shared-assets.json').read_text(encoding='utf-8'))
