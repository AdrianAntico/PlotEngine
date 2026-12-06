"""Public host-page contract: Assets plus VIPython.mount."""
import hashlib
import json
import struct
from importlib.resources import files
from pathlib import Path

import plotengine as pe
import polars as pl
from plotengine._data import VIError


def _frame():
    return pl.DataFrame({
        'month': ['Jan', 'Feb', 'Mar'],
        'amount': [1.0000000000000002, -0.0, 1.7976931348623157e308],
    })


def test_discover_lists_assets_and_mount():
    index = pe.Discover()
    assert 'Assets' in index['operations'] and 'Mount' in index['operations']
    assert 'Assets' in pe.__all__ and 'Mount' in pe.__all__


def test_assets_copy_runtime_and_refuse_a_different_file(tmp_path):
    receipt = pe.Assets(tmp_path)
    assert receipt['scripts'][0] == 'vi-layout.js'
    assert 'python-mount.js' in receipt['scripts']
    assert 'echarts-gl.min.js' in receipt['scripts']
    host = (tmp_path / 'python-mount.js').read_text(encoding='utf-8')
    assert 'vi.mount(el,x)' in host and 'root.VIPython=' in host and 'compileAuthorized' in host
    assert 'root.HTMLWidgets=' not in host
    resize = (tmp_path / 'vi-resize.js').read_text(encoding='utf-8')
    assert resize.index('frameRequested(el)') < resize.index('if(hostOwned(el))')
    packaged = files('plotengine').joinpath('assets/python-mount.js').read_bytes()
    assert hashlib.sha256((tmp_path / 'python-mount.js').read_bytes()).digest() == hashlib.sha256(packaged).digest()
    pe.Assets(tmp_path)
    (tmp_path / 'python-mount.js').write_text('changed', encoding='utf-8')
    try:
        pe.Assets(tmp_path)
    except VIError as error:
        assert 'existing file differs' in str(error)
    else:
        raise AssertionError('different asset was overwritten')


def test_mount_keeps_precision_tools_and_the_resize_frame_without_copying():
    frame = _frame()
    chart = pe.Lines(frame, x='month', y='amount', TitleParams=pe.TitleParams(text='Say "hello" <b>'))
    held = next(iter(chart._datasets.values()))
    identity = id(held)
    record = pe.Mount(chart)
    assert id(held) == identity and id(frame) == id(frame)
    assert record['contract'] == 'plotengine.mount'
    assert 'data-vi-resize="frame"' in record['markup']
    assert 'vi-mount-0' in record['markup']
    assert '&quot;hello&quot;' in record['markup'] and '&lt;b&gt;' in record['markup']
    assert 'htmlwidgets' not in record['markup'] and '<iframe' not in record['markup']
    payload = json.loads(record['json'])
    source = payload['charts'][0]['value']['option']['dataset'][0]['source']['amount']
    assert [struct.pack('>d', value) for value in source] == [struct.pack('>d', value) for value in frame['amount']]
    text = record['json']
    assert 'toolbox' in text and 'dataZoom' in text
    edited = pe.Update(chart, TitleParams=pe.TitleParams(text='Edited'))
    updated = json.loads(pe.Mount(edited)['json'])
    assert updated['charts'][0]['value']['option']['title']['text'] == 'Edited'
    assert updated['charts'][0]['value']['option']['dataset'][0]['source']['amount'] == source
    try:
        pe.Mount(object())
    except (VIError, AttributeError, TypeError):
        pass
    else:
        raise AssertionError('unrelated object was mounted')


def test_display_mounts_each_leaf():
    frame = pl.DataFrame({'month': ['Jan', 'Feb'], 'amount': [1.0, 2.0]})
    board = pe.Display([
        pe.Lines(frame, x='month', y='amount', TitleParams=pe.TitleParams(text='Line')),
        pe.Bars(frame, x='month', y='amount', TitleParams=pe.TitleParams(text='Bars')),
    ], columns=2, titles=['Line', 'Bars'])
    record = pe.Mount(board)
    assert len(record['charts']) == 2
    assert 'vi-partition-header' in record['markup'] and 'data-vi-panel' in record['markup']
    assert 'data-vi-resize="frame"' not in record['markup']
    assert 'vi-mount-0' in record['markup'] and 'vi-mount-1' in record['markup']


def test_host_page_mounts_updates_and_keeps_the_resize_frame(tmp_path):
    import shutil
    import subprocess
    chrome = '/usr/bin/google-chrome-stable'
    if not Path(chrome).exists():
        chrome = shutil.which('google-chrome') or ''
    if not chrome:
        return
    frame = pl.DataFrame({'month': ['Jan', 'Feb'], 'amount': [1.0, 2.0]})
    chart = pe.Lines(frame, x='month', y='amount', TitleParams=pe.TitleParams(text='Hosted'))
    initial = pe.Mount(chart)
    edited = pe.Mount(pe.Update(chart, TitleParams=pe.TitleParams(text='Updated')))
    assets = tmp_path / 'assets'
    pe.Assets(assets)
    page = tmp_path / 'index.html'
    page.write_text(
        "<!doctype html><html><head><meta charset='utf-8'><title>host</title></head><body><div id='pe-host'></div>"
        "<script type='application/json' id='pe-record'>" + initial['json'] + "</script>"
        "<script type='application/json' id='pe-next'>" + edited['json'] + "</script>"
        "<script src='assets/vi-layout.js'></script><script src='assets/python-mount.js'></script>"
        "<script src='assets/echarts.min.js'></script><script src='assets/echarts-gl.min.js'></script>"
        "<script src='assets/vi-selection.js'></script><script src='assets/vi-live.js'></script>"
        "<script src='assets/vi-player.js'></script><script src='assets/vi-resize.js'></script>"
        "<script src='assets/plotengine.js'></script><script>"
        "const api=window.VIPython;"
        "const record=JSON.parse(document.getElementById('pe-record').textContent);"
        "const next=JSON.parse(document.getElementById('pe-next').textContent);"
        "record.charts[0].value.option.animation=false; next.charts[0].value.option.animation=false;"
        "const el=document.getElementById('pe-host'); el.innerHTML=record.markup; api.install(el);"
        "record.charts.forEach(chart=>api.mount(document.getElementById(chart.id), chart.value));"
        "api.apply({op:'chart', index:0, chart:next.charts[0].value});"
        "const node=document.querySelector('.plotengine');"
        "const title=window.PlotEngine.instance(node).getChart().getOption().title[0].text;"
        "document.documentElement.setAttribute('data-pe-frame', document.querySelector('.vi-resize-handle')?'yes':'no');"
        "document.documentElement.setAttribute('data-pe-render', node.getAttribute('data-vi-render')||'');"
        "document.documentElement.setAttribute('data-pe-title', title);"
        "document.documentElement.setAttribute('data-pe-toolbox', next.charts[0].value.option.toolbox?'yes':'no');"
        "</script></body></html>",
        encoding='utf-8',
    )
    profile = tmp_path / 'chrome'
    dom = tmp_path / 'dom.html'
    completed = subprocess.run(
        ['timeout', '20', chrome, '--headless=new', '--disable-gpu', '--no-sandbox', f'--user-data-dir={profile}', '--virtual-time-budget=4000', '--dump-dom', page.as_uri()],
        check=False, capture_output=True,
    )
    assert completed.returncode == 0, completed.stderr.decode(errors='replace')[-2000:]
    html = completed.stdout.decode(errors='replace')
    dom.write_text(html, encoding='utf-8')
    assert 'data-pe-frame="yes"' in html
    assert 'data-pe-render="ready"' in html
    assert 'data-pe-title="Updated"' in html
    assert 'data-pe-toolbox="yes"' in html
    assert '<iframe' not in html


def test_mount_and_update_cost(tmp_path):
    import time
    n = 10000
    frame = pl.DataFrame({
        'month': (['Jan', 'Feb', 'Mar'] * ((n + 2) // 3))[:n],
        'amount': ([1.0000000000000002, -0.0, 3.0] * ((n + 2) // 3))[:n],
    })
    chart = pe.Lines(frame, x='month', y='amount')
    held = id(next(iter(chart._datasets.values())))
    started = time.perf_counter()
    frame.clone()
    copy_seconds = time.perf_counter() - started
    started = time.perf_counter()
    record = pe.Mount(chart)
    mount_seconds = time.perf_counter() - started
    started = time.perf_counter()
    updated = pe.Mount(pe.Update(chart, TitleParams=pe.TitleParams(text='Next')))
    update_seconds = time.perf_counter() - started
    assert id(next(iter(chart._datasets.values()))) == held
    assert '1.0000000000000002' in record['json']
    assert 'Next' in updated['json']
    assert mount_seconds < 30 and update_seconds < 30
    print(f'python_mount_seconds={mount_seconds:.4f} python_update_seconds={update_seconds:.4f} python_copy_seconds={copy_seconds:.4f} rows={n}')


def test_installed_asset_sources_match_copied_runtime(tmp_path):
    import plotengine as pe
    installed = pe.AssetSources()
    copied = pe.Assets(tmp_path)
    assert installed["scripts"] == copied["scripts"]
    assert list(installed["sources"]) == copied["files"]
    for name, source in installed["sources"].items():
        assert source.read_bytes() == (tmp_path / name).read_bytes()
