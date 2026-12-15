"""PlotEngine: supplied observations, canonical typed configuration, one Update API."""
from .styles import *
from .styles import __all__ as _styles
from .api import *
from .api import __all__ as _api
from .lifecycle import Save, Open, Export, Assets, AssetSources, Mount, PlotOption, Live, State, Display, Trust, World, Play, Pause, Step, Rewind, Seek, Snapshot, DataOnlyOption
from .core import JS
from .applications import ExportApplication, ApplicationBundle
__version__ = '0.5.0'
__all__ = _styles + _api + ['Save','Open','Export','ExportApplication','ApplicationBundle','Assets','AssetSources','Mount','PlotOption','Live','State','Display','JS','Trust','World','Play','Pause','Step','Rewind','Seek','Snapshot','DataOnlyOption']

from .domains import *
from .domains import __all__ as _domains
__all__ += _domains

from .display_params import DisplayParams, DisplayBreakpointParams, DisplayAspectParams
__all__ += ["DisplayParams", "DisplayBreakpointParams", "DisplayAspectParams"]

from .guide_params import GuideParams
__all__ += ["GuideParams"]

from .discover import Discover
__all__ += ["Discover"]

from .histogram_bins import histogram_bins
from .linear_fit import linear_fit
from .density_curves import density_curves
__all__ += ["histogram_bins", "linear_fit", "density_curves"]

from .slides import PptxFrameParams, SlideExportParams, SlideTargetParams, AddToSlide, SlideCapabilities
__all__ += ["PptxFrameParams", "SlideExportParams", "SlideTargetParams", "AddToSlide", "SlideCapabilities"]

from .documents import DocumentParams, DocumentExportParams, AddToDocument, DocumentCapabilities
__all__ += ["DocumentParams", "DocumentExportParams", "AddToDocument", "DocumentCapabilities"]

from .pdfwrite import PDFParams, SavePDF
__all__ += ["PDFParams", "SavePDF"]
