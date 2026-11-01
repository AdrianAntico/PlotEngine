import subprocess
from pathlib import Path


PROBE = r"""
const fs = require('fs');
const path = process.argv[2];
const delays = [];
function El(tag) {
  this.tag = tag; this.children = []; this.attrs = {}; this.id = ''; this.className = '';
  this.isConnected = true; this.clientWidth = 800; this.clientHeight = 420; this.textContent = '';
  this.tabIndex = 0; this.type = ''; this.value = ''; this.min = ''; this.max = ''; this.step = '';
  this.disabled = false; this.style = { cssText: '', height: '', setProperty() {}, getPropertyPriority() { return ''; } };
}
El.prototype.setAttribute = function(k, v) { this.attrs[k] = String(v); };
El.prototype.getAttribute = function(k) { return this.attrs[k] || null; };
El.prototype.appendChild = function(c) { this.children.push(c); return c; };
El.prototype.before = function(node) { this.previousSibling = node; };
El.prototype.contains = function() { return false; };
El.prototype.querySelector = function(sel) {
  var label = /aria-label="([^"]+)"/.exec(sel);
  function walk(node) {
    if (!node) return null;
    if (label && node.attrs && node.attrs['aria-label'] === label[1]) return node;
    var kids = node.children || [];
    for (var i = 0; i < kids.length; i++) { var found = walk(kids[i]); if (found) return found; }
    return null;
  }
  return walk(this);
};
El.prototype.querySelectorAll = function() { return []; };
El.prototype.click = function() { (this._listeners && this._listeners.click || []).forEach(function(fn) { fn(); }); };
El.prototype.replaceChildren = function() { this.children = []; };
El.prototype.addEventListener = function(type, fn) { this._listeners = this._listeners || {}; (this._listeners[type] = this._listeners[type] || []).push(fn); };
El.prototype.focus = function() {};
const head = new El('head');
const root = new El('html');
const host = new El('div'); host.id = 'chart';
const document = {
  head, documentElement: root,
  getElementById() { return null; },
  createElement(tag) { return new El(tag); }
};
const window = {
  document, setTimeout(fn, ms) { delays.push(ms); return delays.length; }, clearTimeout() {},
  matchMedia() { return { matches: false, addEventListener() {} }; },
  getComputedStyle() { return { marginTop: '0', marginBottom: '0' }; },
  MutationObserver: function() { this.observe = function() {}; this.disconnect = function() {}; },
  ResizeObserver: function() { this.observe = function() {}; this.disconnect = function() {}; }
};
El.prototype.getBoundingClientRect = function() { return { height: 40, width: 800 }; };
global.window = window; global.document = document; global.MutationObserver = window.MutationObserver; global.ResizeObserver = window.ResizeObserver;
eval(fs.readFileSync(path, 'utf8'));
const frames = [0, 1].map(i => ({ widget: { option: { backgroundColor: '#ffffff', series: [] }, controls: {} }, metadata: { frame: { key: { t: i + 1 } } } }));
const spec = { id: 'probe', frames, keys: ['1', '2'], labels: ['1', '2'], index: 1, interval: 1000, loop: false, autoplay: false, show_controls: true, holdings: [100, 250], group: 'probe' };
const backend = { update() {}, emit() {}, state() { return { batch: { applied: ['chart'] } }; } };
const first = window.VIPlayer.attach(host, spec, frames[0].widget, backend);
if (first.holding !== 100 || first.pace !== 'supplied') throw new Error('initial holding ' + JSON.stringify(first));
window.VIPlayer.play(host);
if (delays[0] !== 100) throw new Error('first dwell ' + delays[0]);
const played = window.VIPlayer.state(host);
if (!played.playing) throw new Error('play did not start');
window.VIPlayer.pause(host);
const uniform = window.VIPlayer.play(host, { interval: 40 });
if (uniform.pace !== 'uniform' || uniform.interval !== 40) throw new Error('override ' + JSON.stringify(uniform));
if (delays.at(-1) !== 40) throw new Error('override dwell ' + delays.at(-1));
window.VIPlayer.pause(host);
const again = window.VIPlayer.play(host);
if (again.pace !== 'supplied' || delays.at(-1) !== 100) throw new Error('button dwell ' + JSON.stringify(again) + ' ' + delays.at(-1));
window.VIPlayer.seek(host, 2);
const jumped = window.VIPlayer.state(host);
if (jumped.index !== 2) throw new Error('seek ' + jumped.index);
host.previousSibling.querySelector('[aria-label="Rewind to the first supplied frame in this scenario"]').click();
const rewound = window.VIPlayer.state(host);
if (rewound.index !== 1 || rewound.playing) throw new Error('rewind ' + JSON.stringify(rewound));
console.log('player-ok');
"""


def test_player_uses_supplied_holdings_until_an_explicit_interval(tmp_path: Path):
    probe = tmp_path / "probe.js"
    probe.write_text(PROBE, encoding="utf-8")
    player = Path(__file__).resolve().parents[1] / "src" / "visualization_intelligence" / "assets" / "vi-player.js"
    completed = subprocess.run(["node", str(probe), str(player)], capture_output=True, text=True, check=False)
    assert completed.returncode == 0, completed.stderr
    assert "player-ok" in completed.stdout
