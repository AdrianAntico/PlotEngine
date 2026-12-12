"""Focusable resize separators expose an integer value and satisfy aria-required-attr."""
import json
import shutil
import subprocess
from importlib.resources import files
from pathlib import Path

import plotengine as pe
import polars as pl

ROOT = Path(__file__).resolve().parents[2]
# These rules already fail on the same pages before the separator value exists.
# aria-required-attr is the critical rule this change removes.
ALLOWED_AXE = {'landmark-one-main', 'page-has-heading-one', 'region', 'color-contrast'}
RUNNER = (ROOT / 'tests/testthat/resize-separator-runner.mjs').read_text(encoding='utf-8')


def _chrome():
    path = '/usr/bin/google-chrome-stable'
    if Path(path).exists():
        return path
    import os
    windows = Path(os.environ.get('ProgramFiles', '')) / 'Google/Chrome/Application/chrome.exe'
    return shutil.which('google-chrome') or (str(windows) if windows.is_file() else '')


def _frame():
    return pl.DataFrame({'month': ['Jan', 'Feb'], 'amount': [1.0, 2.0]})


def _chart():
    return pe.Lines(_frame(), x='month', y='amount', width=640, height=400, TitleParams=pe.TitleParams(text='Hosted'))


def _grid_page(directory: Path) -> Path:
    directory.mkdir()
    script = files('plotengine').joinpath('assets/vi-resize.js').read_bytes()
    (directory / 'vi-resize.js').write_bytes(script)
    page = directory / 'grid.html'
    page.write_text(
        "<!doctype html><html lang='en'><head><meta charset='utf-8'><title>grid</title></head><body>"
        "<div class='vi-layout-grid' id='board' style='display:grid;position:relative;width:818px;"
        "grid-template-columns:320px 480px;grid-template-rows:300px;column-gap:18px;row-gap:18px'>"
        "<section data-vi-panel='view_1'><div class='plotengine' role='img' aria-label='Left'></div></section>"
        "<section data-vi-panel='view_2'><div class='plotengine' role='img' aria-label='Right'></div></section>"
        "</div><script src='vi-resize.js'></script></body></html>",
        encoding='utf-8',
    )
    return page


def _pair(text):
    left, right = text.split(',')
    return int(left.split()[2]), int(right.split()[2])


def test_resize_runtime_copies_and_installed_bytes_match():
    canonical = (ROOT / 'inst/htmlwidgets/lib/vi-live/vi-resize.js').read_bytes()
    packaged = (ROOT / 'python/src/plotengine/assets/vi-resize.js').read_bytes()
    installed = files('plotengine').joinpath('assets/vi-resize.js').read_bytes()
    assert canonical == packaged == installed


def test_focusable_separators_have_values_keyboard_and_no_required_attr(tmp_path):
    chrome = _chrome()
    node = shutil.which('node')
    assert chrome and node
    chart = tmp_path / 'chart.html'
    chart.write_text(_chart().to_html(), encoding='utf-8')
    board = tmp_path / 'board.html'
    board.write_text(pe.Display([
        pe.Lines(_frame(), x='month', y='amount', TitleParams=pe.TitleParams(text='Left')),
        pe.Bars(_frame(), x='month', y='amount', TitleParams=pe.TitleParams(text='Right')),
    ], columns=2, titles=['Left', 'Right']).to_html(), encoding='utf-8')
    sections = tmp_path / 'sections.html'
    sections.write_text(pe.Display([
        pe.Lines(_frame(), x='month', y='amount', width=640, height=400, TitleParams=pe.TitleParams(text='Section')),
    ], kind='sections', titles=['Section'], height=400).to_html(), encoding='utf-8')
    tabs = tmp_path / 'tabs.html'
    tabs.write_text(pe.Display([
        pe.Lines(_frame(), x='month', y='amount', TitleParams=pe.TitleParams(text='One')),
        pe.Lines(_frame(), x='month', y='amount', TitleParams=pe.TitleParams(text='Two')),
    ], kind='tabs', titles=['One', 'Two'], height=400).to_html(), encoding='utf-8')
    grid = _grid_page(tmp_path / 'grid')
    axe_dir = tmp_path / 'axe'
    subprocess.run([shutil.which('npm.cmd') or 'npm', 'install', '--silent', '--prefix', str(axe_dir), 'axe-core@4.10.3'], check=True, capture_output=True, text=True)
    axe_js = axe_dir / 'node_modules/axe-core/axe.js'
    pages = [
        {'name': 'standalone', 'url': chart.as_uri()},
        {'name': 'grid', 'url': grid.as_uri()},
        {'name': 'board', 'url': board.as_uri()},
        {'name': 'sections', 'url': sections.as_uri()},
        {'name': 'tabs', 'url': tabs.as_uri()},
    ]
    spec = tmp_path / 'pages.json'
    spec.write_text(json.dumps(pages), encoding='utf-8')
    runner = tmp_path / 'run.mjs'
    runner.write_text(RUNNER, encoding='utf-8')
    completed = subprocess.run([node, str(runner), str(axe_js), str(spec), chrome], check=False, capture_output=True, text=True)
    assert completed.returncode == 0, completed.stderr[-4000:]
    report = json.loads(completed.stdout)
    versions = {
        'python': __import__('sys').version.split()[0],
        'chrome': subprocess.check_output([chrome, '--version'], text=True).strip(),
        'axe': json.loads((axe_dir / 'node_modules/axe-core/package.json').read_text())['version'],
        'node': subprocess.check_output([node, '--version'], text=True).strip(),
    }
    print('resize_separator_versions=' + json.dumps(versions))
    print('resize_separator_report=' + json.dumps({name: {'axe': item['axe'], 'separators': item['separators'], 'capture': item['result']['capture'], 'keyboard': item['result']['keyboard'], 'column': item['result']['column'], 'rowKey': item['result']['rowKey'], 'sectionKey': item['result']['sectionKey'], 'tabKey': item['result']['tabKey']} for name, item in report.items()}))

    standalone = report['standalone']['result']
    assert standalone['capture'] == {'version': 1, 'hosts': [{'id': 'host-0', 'width': 640, 'height': 400}], 'boards': []}
    focusable = [handle for handle in standalone['before'] if handle['tabIndex'] >= 0 and handle['ariaHidden'] != 'true' and not handle['hidden']]
    assert len(focusable) == 2
    assert all(handle['inRange'] and handle['text'] for handle in focusable)
    corner = next(handle for handle in standalone['before'] if 'vi-resize-se' in handle['className'])
    assert corner['tabIndex'] == -1 and corner['ariaHidden'] == 'true'
    assert standalone['keyboard']['step'] == 16
    assert standalone['keyboard']['shift'] == 32
    assert standalone['keyboard']['home'] == standalone['keyboard']['min'] == 160
    assert standalone['keyboard']['height']['step'] == 16
    assert standalone['keyboard']['height']['pageStep'] == 160

    grid_result = report['grid']['result']
    assert grid_result['capture']['version'] == 1 and grid_result['capture']['hosts'] == []
    assert grid_result['capture']['boards'][0]['widths'] == [0.8, 1.2]
    grid_focusable = [handle for handle in grid_result['before'] if handle['tabIndex'] >= 0 and not handle['hidden']]
    assert grid_focusable and all(handle['inRange'] for handle in grid_focusable)
    assert any('vi-resize-col' in handle['className'] for handle in grid_focusable)
    assert any('vi-resize-row' in handle['className'] for handle in grid_focusable)
    before_left, before_right = _pair(grid_result['column']['text'])
    step_left, step_right = _pair(grid_result['column']['stepped'])
    assert (step_left, step_right) == (before_left + 16, before_right - 16)
    home_left, home_right = _pair(grid_result['column']['homeText'])
    assert home_left == 100 and home_left + home_right == before_left + before_right
    assert grid_result['column']['home'] == grid_result['column']['min']
    assert grid_result['rowKey']['step'] == 16
    assert grid_result['rowKey']['home'] == grid_result['rowKey']['min'] == 100

    board_focusable = [handle for handle in report['board']['result']['before'] if handle['tabIndex'] >= 0 and not handle['hidden']]
    assert board_focusable and all(handle['inRange'] and handle['text'] for handle in board_focusable)
    assert report['board']['result']['capture']['hosts'] == []
    assert report['board']['result']['capture']['boards'][0]['widths'] == [1, 1]
    board_left, board_right = _pair(report['board']['result']['column']['text'])
    board_step_left, board_step_right = _pair(report['board']['result']['column']['stepped'])
    assert (board_step_left, board_step_right) == (board_left + 16, board_right - 16)
    assert report['board']['result']['column']['home'] == report['board']['result']['column']['min']
    assert report['board']['result']['rowKey']['step'] == 16
    assert report['board']['result']['rowKey']['home'] == report['board']['result']['rowKey']['min']

    assert report['sections']['result']['sectionKey']['orientation'] == 'horizontal'
    assert report['sections']['result']['sectionKey']['label'] == 'Resize section'
    assert report['sections']['result']['sectionKey']['step'] == 16
    assert report['tabs']['result']['tabKey']['orientation'] == 'horizontal'
    assert report['tabs']['result']['tabKey']['step'] == 16

    for name, item in report.items():
        assert item['error'] is None, item['error']
        violations = item['axe']['violations']
        assert all(row['id'] != 'aria-required-attr' for row in violations), violations
        assert {row['id'] for row in violations} <= ALLOWED_AXE, violations
        assert item['axe']['version'] == '4.10.3'
