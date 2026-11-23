"""Compact discovery over the exported public API."""
from __future__ import annotations


def Discover(name=None):
    """Index exported families, or describe one constructor.

    Discover() lists families, operations and themes. Discover("Lines") returns
    that function's parameter names, required names, data roles and one example.
    Full documentation stays on the function; this does not return docstrings.
    """
    import inspect
    import plotengine as pe
    from ._configuration import SCHEMA
    from .design import designs
    from . import domains

    role_map = SCHEMA['public_api']['family_roles']
    families = sorted(
        set(chart for chart in SCHEMA['public_api']['charts'] if not chart.endswith('Layer'))
        | (set(domains.__all__) - {'MapDefinition'})
    )
    operations = ['Update', 'Save', 'Open', 'Export', 'AddToSlide', 'SlideCapabilities', 'AddToDocument', 'DocumentCapabilities', 'SavePDF', 'Assets', 'Mount', 'Display', 'PlotOption', 'CaptureSize', 'Live', 'State', 'Play', 'Pause', 'Seek', 'Snapshot', 'Theme']
    if name is None:
        return {
            'families': families,
            'operations': operations,
            'themes': sorted(designs().inspect()),
            'example': "Discover('Lines')",
        }
    if not isinstance(name, str) or not name or name not in pe.__all__ or not callable(getattr(pe, name, None)):
        raise ValueError("Discover: " + repr(name) + " is not an exported PlotEngine name. Call Discover() for families, operations and themes.")
    fn = getattr(pe, name)
    signature = inspect.signature(fn)
    parameters = list(signature.parameters)
    required = [key for key, param in signature.parameters.items() if param.default is inspect.Parameter.empty]
    skip = {'date_range', 'domain', 'relationships', 'relationship_id', 'reference', 'group', 'display', 'theme', 'width', 'height'}
    roles = [key for key in parameters if key in (role_map.get(name) or {}) and key not in skip]
    if not roles and 'x' in parameters and 'y' in parameters:
        roles = ['x', 'y']
    shown = ', '.join(role + "='" + role + "'" for role in roles[:3])
    return {
        'name': name,
        'parameters': parameters,
        'required': required,
        'roles': roles,
        'example': (name + "(data, " + shown + ")") if roles else (name + "(...)"),
    }
