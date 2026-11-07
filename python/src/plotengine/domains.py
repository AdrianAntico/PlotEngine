"""Named native domains. Supplied observations, one retained native lifecycle."""
from copy import deepcopy
import hashlib
import json
import math
import polars as pl
from ._configuration import Configuration

__all__ = ['MapDefinition','Choropleth','GeoPoints','GeoRoutes','ThemeRiver',
           'GeoBubbles','FlowGL','MatrixHeatmap','PictorialBar','EffectScatter','PolarLines','PolarBars','PolarScatter']


def MapDefinition(name: str, geojson: dict) -> dict:
    """A detached local GeoJSON resource; no global Python registry or network fetch.

    name is descriptive. Native registration uses a content hash so independent
    charts with the same name and different geometry cannot replace each other.
    Coordinates must already be geographic longitude/latitude. SVG and executable
    projections are intentionally not accepted by this data-only resource API.
    """
    if not isinstance(name,str) or not name.strip():
        raise ValueError('MapDefinition.name requires a nonempty string')
    if not isinstance(geojson,dict) or geojson.get('type')!='FeatureCollection':
        raise ValueError('MapDefinition requires a GeoJSON FeatureCollection')
    features=geojson.get('features')
    if not isinstance(features,list) or not features:
        raise ValueError('MapDefinition requires supplied features')
    names=[]
    def coordinates(v):
        if not isinstance(v,list) or not v:raise ValueError('Invalid geographic coordinates')
        if isinstance(v[0],(float,int)):
            if len(v)<2 or any(type(x) not in (int,float) or not math.isfinite(x) for x in v):raise ValueError('Invalid geographic coordinates')
            if not -180<=v[0]<=180 or not -90<=v[1]<=90:raise ValueError('Geographic coordinates use longitude/latitude')
        else:
            for child in v:coordinates(child)
    for f in features:
        if not isinstance(f,dict) or f.get('type')!='Feature':raise ValueError('GeoJSON Feature required')
        n=(f.get('properties') or {}).get('name')
        if not isinstance(n,str) or not n:raise ValueError('Each feature requires properties.name')
        names.append(n)
        g=f.get('geometry') or {}
        if g.get('type') not in ('Polygon','MultiPolygon'):raise ValueError('Map regions require Polygon or MultiPolygon')
        coordinates(g.get('coordinates'))
    if len(set(names))!=len(names):raise ValueError('Map region names must be unique')
    encoded=json.dumps(geojson,sort_keys=True,separators=(',',':'),allow_nan=False)
    return dict(name=name,id='pe-map-'+hashlib.sha256(encoded.encode()).hexdigest(),geoJSON=json.loads(encoded))


def _resource(value):
    if not isinstance(value,dict):raise TypeError('map requires MapDefinition(...)')
    validated=MapDefinition(value.get('name'),value.get('geoJSON'))
    if value!=validated:raise ValueError('MapDefinition resource identity mismatch')
    return validated


def _table(data, columns, numeric=()):
    if not isinstance(data,pl.DataFrame):raise TypeError('data requires a Polars DataFrame')
    if not data.height:raise ValueError('Supply at least one observation')
    if any(not isinstance(c,str) or c not in data.columns for c in columns):raise ValueError('Choose existing supplied columns')
    for c in numeric:
        if not data.schema[c].is_numeric() or data[c].null_count() or not data[c].is_finite().all():raise ValueError(c+' requires finite supplied numeric values')
    return data


def _series(base, config):
    from ._api_runtime import _supports_native_property
    for key,value in base.items():
        if key not in ('data','type','id','name') and not _supports_native_property(base['type'],key,value):raise ValueError('Invalid native '+base['type']+' '+key)
    if config is None:return base
    if not isinstance(config,Configuration) or config._name!='series':raise TypeError('SeriesParams requires SeriesParams(...)')
    patch=config.native()
    target=config._values.get('target')
    targets=list(target) if isinstance(target,(list,tuple)) else [target] if target is not None else []
    if any(t not in (base.get('id'),base.get('name'),patch.get('id'),patch.get('name')) for t in targets):raise ValueError('SeriesParams target does not resolve to this supplied series')
    reserved={'type','data','datasetId','datasetIndex','encode','dimensions','coordinateSystem','map'}
    for key in reserved & patch.keys():
        if patch[key]!=base.get(key):raise ValueError('SeriesParams cannot replace constructor-owned '+key)
    from ._api_runtime import _supports_native_property
    for key,value in patch.items():
        if not _supports_native_property(base['type'],key,value):raise ValueError('Option '+key+' is incompatible with '+base['type'])
    from .design import native_overlay
    return native_overlay(base,patch)


def _defaults(base, authored):
    # Layer already-validated typed values through the existing compiler.
    if authored is None:return base
    if not isinstance(authored,Configuration) or authored._name!=base._name:raise TypeError('Use the matching typed Params constructor')
    values=dict(base._values)
    for key,value in authored._values.items():
        if isinstance(value,Configuration) and isinstance(values.get(key),Configuration):value=_defaults(values[key],value)
        values[key]=value
    result=type(base).__new__(type(base));result._initialize(base._name,values)
    return result


def _finish(data, series, components, *, theme, width, height, resources=()):
    from .design import _theme_design
    from .spec import spec,from_spec
    option={'series':series,'dataset':{'dimensions':data.columns,'source':{'data_ref':'supplied'}}}
    for name,config in components.items():
        if not isinstance(config,Configuration):raise TypeError(name+' requires its matching typed configuration')
        from ._configuration import SCHEMA
        expected={**SCHEMA['public_api']['root_components'],**{k:k for k in ('xAxis','yAxis','angleAxis','radiusAxis','singleAxis')}}.get(config._name)
        if config._name!=name[:-6][0].lower()+name[:-6][1:]:raise TypeError(name+' requires its matching typed configuration')
        if expected is None:raise TypeError('Unsupported native component '+name)
        option[expected]=config.native()
    if 'xAxis' in option and 'yAxis' in option:option['grid']=dict(top=75,bottom=65,left=65,right=30,containLabel=True)
    design,registry=_theme_design(theme)
    interactions={'renderer':'canvas'}
    if resources:interactions['register_maps']=list(resources)
    recipe=spec('native',native=option,args={'width':width,'height':height},design=design,interactions=interactions)
    return from_spec(recipe,{'supplied':data},designs=registry)



def _components(**values):
    return {k:v for k,v in values.items() if v is not None}


def Choropleth(data: pl.DataFrame, region: str, value: str, *, map: dict,
               theme='nocturne', width='100%', height=460, SeriesParams=None,
               VisualMapParams=None, TitleParams=None):
    """Color caller-supplied named regions; missing regions stay unmeasured.

    Supply VisualMapParams(min=...,max=...) to select an explicit scientific
    color domain. Native roam, region selection and tooltip remain available.
    """
    from .styles import VisualMapParams as VM
    d=_table(data,[region,value],[value]);resource=_resource(map)
    names=[f['properties']['name'] for f in resource['geoJSON']['features']]
    if d[region].null_count() or d[region].n_unique()!=len(d) or any(n not in names for n in d[region]):raise ValueError('Supply one value per known region; no implicit aggregation')
    s=dict(type='map',id='regions',map=resource['id'],roam=True,top=75,bottom=60,selectedMode='multiple',showLegendSymbol=False,label=dict(show=True),
           data=[dict(name=n,value=v) for n,v in d.select(region,value).iter_rows()])
    s=_series(s,SeriesParams)
    vm=_defaults(VM(id='pe-domain-values',min=d[value].min(),max=d[value].max(),orient='horizontal',left='center',bottom=10),VisualMapParams)
    return _finish(d,[s],_components(VisualMapParams=vm,TitleParams=TitleParams),theme=theme,width=width,height=height,resources=[resource])


def GeoPoints(data: pl.DataFrame, longitude: str, latitude: str, *, map: dict,
              value: str | None=None, symbolSize: float=12, theme='nocturne',
              width='100%',height=460,SeriesParams=None,GeoParams=None,VisualMapParams=None,TitleParams=None):
    """Supplied longitude/latitude points over a local map. No projection inference."""
    from .styles import GeoParams as GP
    d=_table(data,[longitude,latitude]+([value] if value else []),[longitude,latitude]+([value] if value else []));resource=_resource(map)
    if not d[longitude].is_between(-180,180).all() or not d[latitude].is_between(-90,90).all():raise ValueError('Coordinates use longitude [-180,180], latitude [-90,90]')
    s=dict(type='scatter',id='locations',coordinateSystem='geo',symbolSize=symbolSize,selectedMode='multiple',data=[dict(id=str(i),value=list(row)) for i,row in enumerate(d.select(longitude,latitude,*([value] if value else [])).iter_rows())])
    s=_series(s,SeriesParams)
    if GeoParams is not None and 'map' in GeoParams.native() and GeoParams.native()['map']!=resource['id']:raise ValueError('GeoParams.map must match the supplied MapDefinition')
    return _finish(d,[s],_components(GeoParams=_defaults(GP(map=resource['id'],roam=True,top=75,bottom=60),GeoParams),VisualMapParams=VisualMapParams,TitleParams=TitleParams),theme=theme,width=width,height=height,resources=[resource])


def GeoRoutes(data: pl.DataFrame, from_longitude: str, from_latitude: str,
              to_longitude: str, to_latitude: str, *, map: dict,
              theme='nocturne',width='100%',height=460,SeriesParams=None,
              GeoParams=None,TitleParams=None):
    """Directed supplied origin/destination segments; no routing or optimization."""
    from .styles import GeoParams as GP
    cols=[from_longitude,from_latitude,to_longitude,to_latitude]
    d=_table(data,cols,cols);resource=_resource(map)
    for c,bound in zip(cols,[180,90,180,90]):
        if not d[c].is_between(-bound,bound).all():raise ValueError('Routes require geographic longitude/latitude')
    s=dict(type='lines',id='routes',coordinateSystem='geo',symbol=['none','arrow'],symbolSize=9,
           lineStyle=dict(width=2,opacity=.85,curveness=.15),
           data=[dict(id=str(i),coords=[list(row[:2]),list(row[2:])]) for i,row in enumerate(d.select(cols).iter_rows())])
    s=_series(s,SeriesParams)
    if GeoParams is not None and 'map' in GeoParams.native() and GeoParams.native()['map']!=resource['id']:raise ValueError('GeoParams.map must match the supplied MapDefinition')
    return _finish(d,[s],_components(GeoParams=_defaults(GP(map=resource['id'],roam=True,top=75,bottom=60),GeoParams),TitleParams=TitleParams),theme=theme,width=width,height=height,resources=[resource])


def ThemeRiver(data: pl.DataFrame, x: str, value: str, group: str, *,
               theme='nocturne',width='100%',height=460,SeriesParams=None,
               SingleAxisParams=None,LegendParams=None,TitleParams=None):
    """Native stream layout of supplied nonnegative magnitudes, without filling gaps.

    Supply one row per x/category combination. Native ThemeRiver requires every
    category at every x; absent observations refuse instead of becoming zeros.
    """
    from .styles import SingleAxisParams as SA, LegendParams as LP
    d=_table(data,[x,value,group],[value])
    if d[value].min()<0:raise ValueError('ThemeRiver requires nonnegative magnitudes')
    if d[group].null_count() or d[x].null_count() or d.unique([x,group]).height!=d.height:raise ValueError('Unique nonmissing x/category observations required')
    groups=d[group].unique(maintain_order=True).to_list()
    if any(not isinstance(g,str) for g in groups):raise ValueError('ThemeRiver categories must be strings')
    if d.height!=d[x].n_unique()*len(groups):raise ValueError('Supply complete x/category states; missing magnitudes are not zeros')
    temporal=d.schema[x].base_type() in (pl.Date,pl.Datetime)
    axis_type='time' if temporal else 'value'
    if not temporal and not d.schema[x].is_numeric() and (SingleAxisParams is None or SingleAxisParams.native().get('type')!='time'):raise ValueError('ThemeRiver textual x requires explicit SingleAxisParams(type=\"time\")')
    from ._data import transport
    wire=transport(d,[x,value,group])[0]
    s=dict(type='themeRiver',id='river',data=[list(r) for r in zip(wire[x],wire[value],wire[group])])
    s=_series(s,SeriesParams)
    return _finish(d,[s],_components(SingleAxisParams=_defaults(SA(type=axis_type,bottom=45,top=65),SingleAxisParams),LegendParams=_defaults(LP(data=groups,top=8),LegendParams),TitleParams=TitleParams),theme=theme,width=width,height=height)


def PictorialBar(data: pl.DataFrame,x: str,y: str,*,symbol='roundRect',
                 symbolRepeat=True,symbolSize=(18,6),symbolMargin=2,
                 symbolClip=True,theme='nocturne',width='100%',height=460,
                 SeriesParams=None,XAxisParams=None,YAxisParams=None,TitleParams=None):
    """Repeated native symbols representing supplied category magnitudes."""
    from .styles import XAxisParams as XA,YAxisParams as YA
    d=_table(data,[x,y],[y])
    s=dict(type='pictorialBar',id='pictorial',symbol=symbol,symbolRepeat=symbolRepeat,
           symbolSize=list(symbolSize) if isinstance(symbolSize,(list,tuple)) else symbolSize,symbolMargin=symbolMargin,symbolClip=symbolClip,data=d[y].to_list())
    s=_series(s,SeriesParams)
    return _finish(d,[s],_components(XAxisParams=_defaults(XA(type='category',data=d[x].to_list()),XAxisParams),YAxisParams=_defaults(YA(type='value'),YAxisParams),TitleParams=TitleParams),theme=theme,width=width,height=height)


def EffectScatter(data: pl.DataFrame,x: str,y: str,*,symbolSize=12,
                  theme='nocturne',width='100%',height=460,SeriesParams=None,
                  XAxisParams=None,YAxisParams=None,TitleParams=None):
    """Native ripple emphasis at exact supplied Cartesian point coordinates."""
    from .styles import XAxisParams as XA,YAxisParams as YA
    d=_table(data,[x,y],[x,y]);s=dict(type='effectScatter',id='effects',showEffectOn='emphasis',symbolSize=symbolSize,data=[list(r) for r in d.select(x,y).iter_rows()])
    s=_series(s,SeriesParams)
    return _finish(d,[s],_components(XAxisParams=_defaults(XA(type='value'),XAxisParams),YAxisParams=_defaults(YA(type='value'),YAxisParams),TitleParams=TitleParams),theme=theme,width=width,height=height)


def _polar(kind,data,angle,radius,theme,width,height,SeriesParams,PolarParams,AngleAxisParams,RadiusAxisParams,TitleParams):
    from .styles import PolarParams as PP,AngleAxisParams as AA,RadiusAxisParams as RA
    d=_table(data,[angle,radius],[angle,radius])
    s=dict(type=kind,id='polar',coordinateSystem='polar',data=[list(r) for r in d.select(radius,angle).iter_rows()])
    s=_series(s,SeriesParams)
    return _finish(d,[s],_components(PolarParams=_defaults(PP(radius='70%'),PolarParams),AngleAxisParams=_defaults(AA(type='value',min=0,max=360),AngleAxisParams),RadiusAxisParams=_defaults(RA(type='value'),RadiusAxisParams),TitleParams=TitleParams),theme=theme,width=width,height=height)

def PolarLines(data: pl.DataFrame,angle: str,radius: str,*,theme='nocturne',width='100%',height=460,SeriesParams=None,PolarParams=None,AngleAxisParams=None,RadiusAxisParams=None,TitleParams=None):
    """Native polar line with supplied radius and angle (default degrees, 0–360).

    Radius/angle domains, direction and start angle use matching typed Params.
    """
    return _polar('line',data,angle,radius,theme,width,height,SeriesParams,PolarParams,AngleAxisParams,RadiusAxisParams,TitleParams)

def PolarBars(data: pl.DataFrame,angle: str,radius: str,*,theme='nocturne',width='100%',height=460,SeriesParams=None,PolarParams=None,AngleAxisParams=None,RadiusAxisParams=None,TitleParams=None):
    """Native polar bar with supplied radius and angle (default degrees, 0–360).

    Radius/angle domains, direction and start angle use matching typed Params.
    """
    return _polar('bar',data,angle,radius,theme,width,height,SeriesParams,PolarParams,AngleAxisParams,RadiusAxisParams,TitleParams)

def PolarScatter(data: pl.DataFrame,angle: str,radius: str,*,theme='nocturne',width='100%',height=460,SeriesParams=None,PolarParams=None,AngleAxisParams=None,RadiusAxisParams=None,TitleParams=None):
    """Native polar scatter with supplied radius and angle (default degrees, 0–360).

    Radius/angle domains, direction and start angle use matching typed Params.
    """
    return _polar('scatter',data,angle,radius,theme,width,height,SeriesParams,PolarParams,AngleAxisParams,RadiusAxisParams,TitleParams)



def MatrixHeatmap(data: pl.DataFrame,x: str,y: str,value: str,*,
                  theme='nocturne',width='100%',height=460,SeriesParams=None,
                  MatrixParams=None,VisualMapParams=None,TitleParams=None):
    """ECharts 6 matrix cells from supplied labeled row/column values.

    No correlation, covariance, aggregation or missing-cell imputation. First
    supplied category order is preserved. Duplicate cells refuse.
    """
    from .styles import MatrixParams as MP,XParams, YParams, VisualMapParams as VM
    d=_table(data,[x,y,value],[value])
    if d[x].null_count() or d[y].null_count() or d.unique([x,y]).height!=d.height:raise ValueError('Supply unique nonmissing matrix cells')
    xs=d[x].unique(maintain_order=True).to_list();ys=d[y].unique(maintain_order=True).to_list()
    if any(not isinstance(v,str) for v in xs+ys):raise ValueError('Matrix categories must be strings')
    series=_series(dict(type='heatmap',id='matrix-cells',coordinateSystem='matrix',data=[list(r) for r in d.select(x,y,value).iter_rows()]),SeriesParams)
    matrix=_defaults(MP(XParams=XParams(data=xs),YParams=YParams(data=ys),top=75,bottom=70,left=65,right=30),MatrixParams)
    native_matrix=matrix.native()
    if native_matrix.get('x',{}).get('data')!=xs or native_matrix.get('y',{}).get('data')!=ys:raise ValueError('MatrixParams categories must match supplied cell identities')
    vm=_defaults(VM(id='pe-domain-values',min=d[value].min(),max=d[value].max(),dimension=2,orient='horizontal',left='center',bottom=10),VisualMapParams)
    return _finish(d,[series],_components(MatrixParams=matrix,VisualMapParams=vm,TitleParams=TitleParams),theme=theme,width=width,height=height)


def GeoBubbles(data: pl.DataFrame,longitude: str,latitude: str,value: str,*,map: dict,
               symbolSize=(8,40),theme='nocturne',width='100%',height=460,
               SeriesParams=None,GeoParams=None,VisualMapParams=None,TitleParams=None):
    """Geographic symbols sized by an explicit native mapping of supplied values.

    symbolSize is the native diameter range, not area or a new measurement.
    No regional aggregation is performed. Custom visual-map domains override
    the observed min/max display range.
    """
    from .styles import VisualMapParams as VM, InRangeParams
    d=_table(data,[longitude,latitude,value],[longitude,latitude,value])
    if d[value].min()<0:raise ValueError('GeoBubbles requires nonnegative supplied magnitudes')
    if len(symbolSize)!=2 or any(type(v) not in (int,float) or not math.isfinite(v) or v<=0 for v in symbolSize) or symbolSize[0]>symbolSize[1]:raise ValueError('symbolSize requires an ordered positive diameter range')
    vm=_defaults(VM(dimension=2,min=d[value].min(),max=d[value].max(),show=False,InRangeParams=InRangeParams(symbolSize=list(symbolSize))),VisualMapParams)
    return GeoPoints(d,longitude,latitude,map=map,value=value,theme=theme,width=width,height=height,SeriesParams=SeriesParams,GeoParams=GeoParams,VisualMapParams=vm,TitleParams=TitleParams)


def FlowGL(data: pl.DataFrame,x: str,y: str,u: str,v: str,*,particleDensity=32,
           particleSpeed=1,theme='nocturne',width='100%',height=460,
           SeriesParams=None,XAxisParams=None,YAxisParams=None,TitleParams=None):
    """Native continuous WebGL particles over supplied Cartesian vector components.

    ECharts-GL interpolates a display texture and advects visual particles. These
    are graphical trajectories, not newly estimated scientific observations.
    Retained data/Save/Open preserve supplied vectors. Continuous animation may
    keep native completion pending; no painted snapshot is synthesized.
    """
    from .styles import XAxisParams as XA,YAxisParams as YA
    d=_table(data,[x,y,u,v],[x,y,u,v])
    if type(particleDensity) is not int or not 1<=particleDensity<=512:raise ValueError('particleDensity requires an integer from 1 to 512')
    if type(particleSpeed) not in (int,float) or not math.isfinite(particleSpeed) or particleSpeed<0:raise ValueError('particleSpeed requires a nonnegative finite value')
    series=_series(dict(type='flowGL',id='supplied-flow',coordinateSystem='cartesian2d',particleDensity=particleDensity,particleSpeed=particleSpeed,data=[list(r) for r in d.select(x,y,u,v).iter_rows()]),SeriesParams)
    return _finish(d,[series],_components(XAxisParams=_defaults(XA(type='value'),XAxisParams),YAxisParams=_defaults(YA(type='value'),YAxisParams),TitleParams=TitleParams),theme=theme,width=width,height=height)
