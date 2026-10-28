"""Native Python VisualizationIntelligence. No R runtime dependency."""
from ._data import VIError,materialize
from .core import Chart,JS,open_chart,configure
from .charts import Bars,Lines,Areas,Points,layer
from .advanced import Surface3D,Points3D,Path3D,Vectors3D,Forest,Distribution,Boxes,Diagnostics,Heatmap,Candles,Pie,Scene,Network,Transitions,Sankey
from .experience import Display,Tabs,Sections,Evolution
from .design import design,DesignRegistry
from .spec import spec,from_spec,validate_spec,modify_spec,write_spec,read_spec
from .discovery import capabilities,shared_assets
from .data_only import data_only_option
__version__='0.1.0'
__all__=['VIError','materialize','Chart','JS','open_chart','configure','Bars','Lines','Areas','Points','layer','Surface3D','Points3D','Path3D','Vectors3D','Forest','Distribution','Boxes','Diagnostics','Heatmap','Candles','Pie','Scene','Network','Transitions','Sankey','Display','Tabs','Sections','Evolution','design','DesignRegistry','spec','from_spec','validate_spec','modify_spec','write_spec','read_spec','capabilities','shared_assets','data_only_option']
