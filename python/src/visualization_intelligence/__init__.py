"""Native Python VisualizationIntelligence. No R runtime dependency."""
from ._data import VIError,materialize
from .core import Chart,JS,open_chart,configure
from .charts import Bars,Lines,Areas,Points,layer
from .advanced import Surface3D,Points3D,Path3D,Vectors3D,Forest,Distribution,Boxes,Diagnostics,Heatmap,Candles,Pie,Scene,Network,Transitions,Sankey,TransitionGraph
from .relationships import Chord
from .remaining import Funnel,Gauge,Histogram,Parallel,Treemap,Sunburst,TransitionBoard
from .native_families import Radar, Tree, Calendar, Bar3D
from .scientific import Ternary,Vectors,SurfaceViews
from .experience import Display,Tabs,Sections,Evolution,World
from .design import Theme,theme,design,DesignRegistry,designs,options,option_keys
from .spec import spec,from_spec,validate_spec,modify_spec,write_spec,read_spec
from .discovery import capabilities,shared_assets,discover
from .basis import config_parameters,config_parameter,config_diagnose,config_inspect,representation_policy,data_checks
from .data_only import data_only_option
__version__='0.1.0'
__all__=['Radar','Tree','Calendar','Bar3D','Ternary','Vectors','SurfaceViews','VIError','materialize','Chart','JS','open_chart','configure','Bars','Lines','Areas','Points','layer','Surface3D','Points3D','Path3D','Vectors3D','Forest','Distribution','Boxes','Diagnostics','Heatmap','Candles','Pie','Scene','Network','Transitions','Sankey','Funnel','Gauge','Histogram','Parallel','Treemap','Sunburst','TransitionBoard','Display','Tabs','Sections','Evolution','World','Chord','TransitionGraph','theme','Theme','design','DesignRegistry','designs','options','option_keys','spec','from_spec','validate_spec','modify_spec','write_spec','read_spec','capabilities','shared_assets','discover','data_only_option','config_parameters','config_parameter','config_diagnose','config_inspect','representation_policy','data_checks','LiveSession']


def __getattr__(name):
    # Keep ordinary construction free of the optional live HTTP machinery.
    if name == 'LiveSession':
        from .live import LiveSession
        return LiveSession
    raise AttributeError(f"module {__name__!r} has no attribute {name!r}")

def __dir__():
    return sorted(set(globals()) | {'LiveSession'})
