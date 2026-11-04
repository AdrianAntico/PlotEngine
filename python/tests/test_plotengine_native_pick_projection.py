from pathlib import Path
import importlib


def test_finite_native_class_pick_recovers_selected_properties_only(monkeypatch):
    monkeypatch.syspath_prepend(str(Path(__file__).resolve().parents[2]/'tools'))
    module=importlib.import_module('plotengine_native_generics')
    declarations={'Keys':{'rhs':'(typeof COORDINATES)[number]'},'Option':{'keys':{},'extends_expressions':["Partial<Pick<Element, Keys | 'ignore' | 'silent'>>"]}}
    reader=module.NativeGenerics(declarations)
    fields={'x':'number','y':'number','ignore':'boolean','silent':'boolean','dispose':'() => void'}
    lookups=[]
    def lookup(name,key):
        lookups.append((name,key))
        return fields.get(key)
    reader.property_lookup=lookup
    reader.constant_type=lambda name:'readonly ["x", "y"]' if name=='COORDINATES' else None
    assert reader.properties('Option')=={key:fields[key] for key in ('x','y','ignore','silent')}
    assert reader.properties('Element')=={}
    assert ('Element','dispose') not in lookups


def test_graphic_visibility_is_discoverable_and_typed():
    import inspect
    import pytest
    import plotengine as pe
    for cls in (pe.GraphicComponentGroupStyle,pe.GraphicComponentTextStyle,pe.GraphicComponentLooseStyle):
        assert {'ignore','silent','x','y'}.issubset(inspect.signature(cls).parameters)
        value=cls(ignore=True,silent=False,x=2,y=3)
        assert all(value.native()[k]==v for k,v in {'ignore':True,'silent':False,'x':2,'y':3}.items())
        with pytest.raises((TypeError,ValueError)):
            cls(ignore='yes')


def test_recovered_graphic_event_fields_keep_explicit_callback_admission(tmp_path):
    import pytest
    import polars as pl
    import plotengine as pe
    with pytest.raises((TypeError,ValueError,RuntimeError)):
        pe.JS('function(){return null;}')
    with pytest.raises((TypeError,ValueError)):
        pe.GraphicComponentGroupStyle(onclick='function(){return null;}')
    with pe.Trust(True):
        group=pe.GraphicComponentGroupStyle(id='note',children=[],ignore=False,silent=False,onclick=pe.JS('function(){return null;}'))
        graphic=pe.GraphicComponentLooseStyle(elements=[group])
        chart=pe.Lines(pl.DataFrame({'x':[1.,2.],'y':[2.,3.]}),x='x',y='y',GraphicComponentLooseStyle=graphic)
        assert pe.PlotOption(chart)['graphic']['elements'][0]['ignore'] is False
