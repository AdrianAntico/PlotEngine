"""Arrow keys highlight a category on the mounted chart and Enter emits its name."""
import shutil
import subprocess
from pathlib import Path

import plotengine as pe
import polars as pl


def test_arrow_keys_highlight_a_category_and_enter_emits_its_name(tmp_path):
    chrome = "/usr/bin/google-chrome-stable"
    if not Path(chrome).exists():
        chrome = shutil.which("google-chrome") or ""
    if not chrome:
        return
    frame = pl.DataFrame({"month": ["Jan", "Feb", "Mar"], "amount": [1.0, 4.0, 2.0]})
    chart = pe.Bars(frame, x="month", y="amount", TitleParams=pe.TitleParams(show=False))
    record = pe.Mount(chart)
    assets = tmp_path / "assets"
    pe.Assets(assets)
    page = tmp_path / "index.html"
    page.write_text(
        "<!doctype html><html><head><meta charset='utf-8'><title>keys</title></head><body><div id='pe-host'></div>"
        "<script type='application/json' id='pe-record'>" + record["json"] + "</script>"
        "<script src='assets/vi-layout.js'></script><script src='assets/python-mount.js'></script>"
        "<script src='assets/echarts.min.js'></script><script src='assets/echarts-gl.min.js'></script>"
        "<script src='assets/vi-selection.js'></script><script src='assets/vi-live.js'></script>"
        "<script src='assets/vi-player.js'></script><script src='assets/vi-resize.js'></script>"
        "<script src='assets/plotengine.js'></script><script>"
        "const api=window.VIPython;"
        "const record=JSON.parse(document.getElementById('pe-record').textContent);"
        "record.charts[0].value.option.animation=false;"
        "const el=document.getElementById('pe-host'); el.innerHTML=record.markup; api.install(el);"
        "record.charts.forEach(chart=>api.mount(document.getElementById(chart.id), chart.value));"
        "const node=document.querySelector('.plotengine');"
        "let emitted='';"
        "node.addEventListener('pe-chart-key', event=>{ emitted=event.detail && event.detail.name || ''; });"
        "node.dispatchEvent(new KeyboardEvent('keydown', {key:'ArrowRight', bubbles:true}));"
        "node.dispatchEvent(new KeyboardEvent('keydown', {key:'Enter', bubbles:true}));"
        "document.documentElement.setAttribute('data-pe-key', node.dataset.peKeyName || '');"
        "document.documentElement.setAttribute('data-pe-emit', emitted);"
        "</script></body></html>",
        encoding="utf-8",
    )
    profile = tmp_path / "chrome"
    completed = subprocess.run(
        ["timeout", "20", chrome, "--headless=new", "--disable-gpu", "--no-sandbox", f"--user-data-dir={profile}", "--virtual-time-budget=4000", "--dump-dom", page.as_uri()],
        check=False, capture_output=True,
    )
    assert completed.returncode == 0, completed.stderr.decode(errors="replace")[-2000:]
    html = completed.stdout.decode(errors="replace")
    assert 'data-pe-key="Jan"' in html
    assert 'data-pe-emit="Jan"' in html
