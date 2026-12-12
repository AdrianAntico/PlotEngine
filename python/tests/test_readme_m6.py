"""Execute the README manifest against the installed package."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Surface3D as _engine_Surface3D
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def test_webgl_library_follows_echarts(tmp_path):
    import polars as pl


    data = pl.DataFrame({"x": [0.0, 1.0, 0.0, 1.0], "y": [0.0, 0.0, 1.0, 1.0], "z": [0.0, 1.0, 1.0, 0.0]})
    chart = _engine_Surface3D(data=data, x="x", y="y", z="z", title="Grid")
    html = chart.to_html()
    assert html.find("registerPostInit") > html.find("zrender")
    dest = tmp_path / "surface.html"
    chart.export(dest, overwrite=True)
    saved = dest.read_text(encoding="utf-8")
    assert saved.find("registerPostInit") > saved.find("zrender")


def test_selection_keys_belong_to_the_chart_that_owns_the_rows():
    import polars as pl


    sales = pl.DataFrame({"month": ["Jan", "Feb"], "amount": [3.0, 5.0]})
    chart = _engine_Lines(data=sales, x="month", y="amount", keys="month")
    tokens = chart.selection_keys()
    assert len(tokens) == 2
    assert tokens[0].startswith("node:")
    assert _engine_Display(chart, columns=1).selection_keys() == []


def test_readme_examples_run_and_match_the_page(tmp_path,monkeypatch):
    import ast
    manifest=json.loads((ROOT/'inst/examples/plotengine/MANIFEST.json').read_text(encoding='utf-8'))
    readme=(ROOT/'docs-site/docs/handbook.md').read_text(encoding='utf-8')
    workflows=(ROOT/'docs-site/source/docs/PUBLIC-API-WORKFLOWS.md').read_text(encoding='utf-8')
    rows=[r for r in manifest if r['language']=='python']
    assert {r['workflow'] for r in rows if 'workflow' in r}==set(range(1,11))
    assert {r['gallery'] for r in rows if 'gallery' in r}=={'areas','bars','heatmap','forest','ternary','surface3d','composition'}
    executed=parsed=0
    for i,row in enumerate(rows):
        path=ROOT/'inst/examples/plotengine'/row['path'];code=path.read_text(encoding='utf-8')
        if 'workflow' in row:
            assert code.strip() in readme or code.strip() in workflows
        else:
            assert row['verification'].startswith('historical image;')
        ast.parse(code)
        if row.get('artifact'):assert (ROOT/row['artifact']).is_file()
        if row['interactive']:
            parsed+=1
            continue  # Actual server/browser interaction has its own acceptance driver.
        work=tmp_path/str(i);work.mkdir();monkeypatch.chdir(work)
        exec(compile(code,str(path),'exec'),{'__name__':'__main__'})
        executed+=1
    assert executed==16 and parsed==1

    # The comprehensive maintained manifest replaces the retired atlas's
    # current-source assertion. Historical captures keep their original hashes.
    import hashlib
    current=json.loads((ROOT/'inst/examples/plotengine/readme/MANIFEST.json').read_text(encoding='utf-8'))
    assert len(current['examples'])==344
    assert sum(bool(r['artifact']) for r in current['examples'])==326
    for record in current['examples']:
        assert hashlib.sha256((ROOT/record['source']).read_bytes()).hexdigest()==record['source_sha256']
        assert record['installed_returncode']==0
        if record['artifact']:
            assert hashlib.sha256((ROOT/record['artifact']).read_bytes()).hexdigest()==record['artifact_sha256']
            assert record['scientific_bits_unchanged'] is True
    atlas=json.loads((ROOT/'inst/examples/plotengine/atlas/BUILD-MANIFEST.json').read_text())
    assert atlas['families']==33 and atlas['themes']==32 and len(atlas['images'])==202
    for image in atlas['images']:
        assert hashlib.sha256((ROOT/image['image']).read_bytes()).hexdigest()==image['sha256']
