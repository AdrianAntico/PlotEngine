"""Read the authoritative catalog; Python availability is derived, not a registry."""
from importlib.resources import files
import json
import inspect
from copy import deepcopy

def _direct_exports():
    """Public Python callables named by the catalog but absent from discovery constructors."""
    from .experience import Display, Tabs, Sections, Evolution
    return {'vi_board': Display, 'vi_tabs': Tabs, 'vi_sections': Sections, 'vi_evolution': Evolution}

def capabilities(query: str | None = None) -> list[dict]:
    from .spec import _constructors
    catalog=json.loads(files(__package__).joinpath('assets/capabilities.json').read_text(encoding='utf-8'))
    out=[];constructors=_constructors();direct=_direct_exports()
    for item in catalog['capabilities']:
        if query and query.lower() not in json.dumps(item).lower():continue
        row=deepcopy(item);names=[n['name'] for n in row.get('discovery',{}).get('constructors',[])]
        bindings=[dict(shared_constructor=n,python=constructors[n].__name__,signature=str(inspect.signature(constructors[n])),route='discovery_constructor') for n in names if n in constructors]
        if not bindings:
            for export in (row.get('api') or {}).get('candidate_exports') or []:
                if export in direct:
                    fn=direct[export]
                    bindings.append(dict(shared_constructor=export,python=fn.__name__,signature=str(inspect.signature(fn)),route='direct_call'))
        row['python_bindings']=bindings
        row['python_constructors']=sorted({b['python'] for b in row['python_bindings']})
        row['python_available']=bool(row['python_constructors']);row['python_scope']='Constructor availability, not independent acceptance or full R capability parity';out.append(row)
    return out

def shared_assets() -> dict:
    return json.loads(files(__package__).joinpath('assets/shared-assets.json').read_text(encoding='utf-8'))
