"""Read the authoritative catalog; Python availability is derived, not a registry."""
from importlib.resources import files
import json
import inspect
from copy import deepcopy

def _direct_exports():
    """Public Python callables named by the catalog but absent from discovery constructors."""
    from .data_only import data_only_option
    from .experience import Display, Tabs, Sections, Evolution
    from .core import Chart, open_chart
    return {
        'vi_board': Display, 'vi_tabs': Tabs, 'vi_sections': Sections, 'vi_evolution': Evolution,
        'data_only_option': data_only_option, 'vi_save': Chart.save, 'vi_open': open_chart,
    }

def capabilities(query: str | None = None) -> list[dict]:
    from .spec import _constructors
    catalog=json.loads(files(__package__).joinpath('assets/capabilities.json').read_text(encoding='utf-8'))
    out=[];constructors=_constructors();direct=_direct_exports()
    for item in catalog['capabilities']:
        names=[n['name'] for n in item.get('discovery',{}).get('constructors',[])]
        routes=[(n,constructors[n],'discovery_constructor') for n in dict.fromkeys(names) if n in constructors]
        bound={name for name,_,_ in routes}
        # One capability may have several public routes. An existing discovery
        # constructor must not hide another implemented catalog export.
        for export in (item.get('api') or {}).get('candidate_exports') or []:
            fn=constructors.get(export) or direct.get(export)
            if fn is not None and export not in bound:
                routes.append((export,fn,'candidate_export' if export in constructors else 'direct_call'))
                bound.add(export)
        # Search Python callable names as well as the original catalog, but
        # inspect signatures only for matching rows.
        if query and query.lower() not in json.dumps(dict(catalog=item,python_names=[fn.__name__ for _,fn,_ in routes])).lower():
            continue
        row=deepcopy(item)
        row['python_bindings']=[dict(shared_constructor=name,python=fn.__name__,python_qualified=fn.__qualname__,signature=str(inspect.signature(fn)),route=route) for name,fn,route in routes]
        row['python_constructors']=sorted({b['python'] for b in row['python_bindings']})
        row['python_available']=bool(row['python_constructors']);row['python_scope']='Public callable availability, not shared-spec construction, independent acceptance or full R capability parity';out.append(row)
    return out

def shared_assets() -> dict:
    return json.loads(files(__package__).joinpath('assets/shared-assets.json').read_text(encoding='utf-8'))
