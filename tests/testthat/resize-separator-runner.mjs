import {spawn} from 'node:child_process';
import {mkdtempSync, readFileSync, rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import http from 'node:http';

const axeSource = readFileSync(process.argv[2], 'utf8');
const pages = JSON.parse(readFileSync(process.argv[3], 'utf8'));
const chromeBin = process.argv[4];

function get(port, path){
  return new Promise((resolve, reject) => {
    const req = http.get({hostname: '127.0.0.1', port, path, timeout: 2000}, res => {
      let data = '';
      res.on('data', chunk => { data += chunk; });
      res.on('end', () => resolve(data));
    });
    req.on('error', reject);
    req.on('timeout', () => {
      req.destroy();
      reject(new Error('devtools port ' + port + ' timed out'));
    });
  });
}

function debuggingPort(profile){
  try {
    const line = readFileSync(join(profile, 'DevToolsActivePort'), 'utf8').split('\n')[0].trim();
    const port = Number(line);
    if (Number.isInteger(port) && port >= 1024 && port <= 65535) return port;
  } catch (error) {
    return null;
  }
  return null;
}
const probe = `(() => {
  function focusable(handle){
    return handle.tabIndex >= 0 && handle.getAttribute('aria-hidden') !== 'true' && !handle.hidden;
  }
  function integer(handle, name){
    const text = handle.getAttribute(name);
    return {text, ok: /^-?\\d+$/.test(text || '')};
  }
  function read(handle){
    const now = integer(handle, 'aria-valuenow');
    const min = integer(handle, 'aria-valuemin');
    const max = integer(handle, 'aria-valuemax');
    return {
      className: handle.className,
      tabIndex: handle.tabIndex,
      hidden: handle.hidden,
      role: handle.getAttribute('role'),
      orientation: handle.getAttribute('aria-orientation'),
      label: handle.getAttribute('aria-label'),
      ariaHidden: handle.getAttribute('aria-hidden'),
      now, min, max,
      text: handle.getAttribute('aria-valuetext'),
      inRange: now.ok && min.ok && max.ok && Number(now.text) >= Number(min.text) && Number(now.text) <= Number(max.text)
    };
  }
  const before = [...document.querySelectorAll('.vi-resize-handle')].map(read);
  const capture = window.PlotEngine && PlotEngine.sizing ? PlotEngine.sizing.capture() : null;
  function press(handle, key, shiftKey){
    handle.dispatchEvent(new KeyboardEvent('keydown', {key, bubbles: true, shiftKey: !!shiftKey}));
  }
  const east = document.querySelector('.vi-resize-host > .vi-resize-e');
  let keyboard = null;
  if (east) {
    const start = Number(east.getAttribute('aria-valuenow'));
    press(east, 'ArrowRight');
    const stepped = Number(east.getAttribute('aria-valuenow'));
    press(east, 'ArrowRight', true);
    const shifted = Number(east.getAttribute('aria-valuenow'));
    press(east, 'Home');
    keyboard = {start, stepped, step: stepped - start, shifted, shift: shifted - stepped, home: Number(east.getAttribute('aria-valuenow')), min: Number(east.getAttribute('aria-valuemin'))};
    const south = document.querySelector('.vi-resize-host > .vi-resize-s');
    const high = Number(south.getAttribute('aria-valuenow'));
    press(south, 'ArrowDown');
    const down = Number(south.getAttribute('aria-valuenow'));
    press(south, 'PageDown');
    keyboard.height = {start: high, down, step: down - high, page: Number(south.getAttribute('aria-valuenow')), pageStep: Number(south.getAttribute('aria-valuenow')) - down};
  }
  const col = [...document.querySelectorAll('.vi-resize-col')].find(handle => !handle.hidden);
  let column = null;
  if (col) {
    const text = col.getAttribute('aria-valuetext');
    press(col, 'ArrowRight');
    const stepped = col.getAttribute('aria-valuetext');
    press(col, 'Home');
    column = {text, stepped, home: col.getAttribute('aria-valuenow'), min: col.getAttribute('aria-valuemin'), homeText: col.getAttribute('aria-valuetext')};
  }
  const row = [...document.querySelectorAll('.vi-resize-row')].find(handle => !handle.hidden);
  let rowKey = null;
  if (row) {
    const start = Number(row.getAttribute('aria-valuenow'));
    press(row, 'ArrowDown');
    const down = Number(row.getAttribute('aria-valuenow'));
    press(row, 'Home');
    rowKey = {start, down, step: down - start, home: Number(row.getAttribute('aria-valuenow')), min: Number(row.getAttribute('aria-valuemin'))};
  }
  const section = document.querySelector('.vi-resize-section > .vi-resize-s');
  let sectionKey = null;
  if (section) {
    const start = Number(section.getAttribute('aria-valuenow'));
    press(section, 'ArrowDown');
    sectionKey = {start, down: Number(section.getAttribute('aria-valuenow')), step: Number(section.getAttribute('aria-valuenow')) - start, orientation: section.getAttribute('aria-orientation'), label: section.getAttribute('aria-label')};
  }
  const tab = [...document.querySelectorAll('.vi-resize-s')].find(handle => handle.getAttribute('aria-label') === 'Resize tab panel');
  let tabKey = null;
  if (tab) {
    const start = Number(tab.getAttribute('aria-valuenow'));
    press(tab, 'ArrowDown');
    tabKey = {start, down: Number(tab.getAttribute('aria-valuenow')), step: Number(tab.getAttribute('aria-valuenow')) - start, orientation: tab.getAttribute('aria-orientation')};
  }
  return {before, capture, keyboard, column, rowKey, sectionKey, tabKey};
})()`;

const profile = mkdtempSync(join(tmpdir(), 'pe-resize-'));
const chrome = spawn(chromeBin, [
  '--headless=new', '--disable-gpu', '--no-sandbox', '--disable-dev-shm-usage',
  `--user-data-dir=${profile}`, '--remote-debugging-port=0', '--window-size=1280,900', 'about:blank'
], {stdio: ['ignore', 'ignore', 'pipe']});
let stderr = '';
chrome.stderr.on('data', chunk => { stderr += chunk; });
try {
  const port = await new Promise((resolve, reject) => {
    const started = Date.now();
    const timer = setInterval(() => {
      const value = debuggingPort(profile);
      if (value) {
        clearInterval(timer);
        resolve(value);
        return;
      }
      if (Date.now() - started > 8000) {
        clearInterval(timer);
        reject(new Error('Chrome did not write an ephemeral DevTools port'));
      }
    }, 40);
  });
  const list = JSON.parse(await get(port, '/json/list'));
  const target = list.find(item => item.type === 'page');
  const ws = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => {
    ws.addEventListener('open', resolve);
    ws.addEventListener('error', reject);
  });
  let seq = 0;
  const pending = new Map();
  ws.addEventListener('message', event => {
    const message = JSON.parse(event.data);
    if (!message.id || !pending.has(message.id)) return;
    const job = pending.get(message.id);
    pending.delete(message.id);
    if (message.error) job.reject(new Error(JSON.stringify(message.error)));
    else job.resolve(message.result);
  });
  const send = (method, params = {}) => new Promise((resolve, reject) => {
    const id = ++seq;
    pending.set(id, {resolve, reject});
    ws.send(JSON.stringify({id, method, params}));
  });
  await send('Page.enable');
  await send('Runtime.enable');
  await send('Accessibility.enable');
  const out = {};
  for (const page of pages) {
    await send('Page.navigate', {url: page.url});
    for (let i = 0; i < 50; i++) {
      const ready = await send('Runtime.evaluate', {expression: 'document.readyState', returnByValue: true});
      if (ready.result && ready.result.value === 'complete') break;
      await new Promise(resolve => setTimeout(resolve, 40));
    }
    await send('Runtime.evaluate', {expression: 'new Promise(r => requestAnimationFrame(() => requestAnimationFrame(() => r(1))))', awaitPromise: true});
    await send('Runtime.evaluate', {expression: axeSource});
    const tree = await send('Accessibility.getFullAXTree');
    const separators = (tree.nodes || []).filter(node => node.role && node.role.value === 'separator').map(node => ({
      name: node.name && node.name.value,
      ignored: node.ignored,
      value: node.value || null,
      properties: Object.fromEntries((node.properties || []).map(prop => [prop.name, prop.value && prop.value.value]))
    }));
    const axe = await send('Runtime.evaluate', {
      expression: "axe.run(document,{resultTypes:['violations']}).then(r=>({version:axe.version,violations:r.violations.map(v=>({id:v.id,impact:v.impact,nodes:v.nodes.length,targets:v.nodes.slice(0,8).map(n=>n.target)}))}))",
      awaitPromise: true,
      returnByValue: true
    });
    const value = await send('Runtime.evaluate', {expression: probe, returnByValue: true});
    out[page.name] = {
      error: (value.exceptionDetails && (value.exceptionDetails.text || (value.exceptionDetails.exception && value.exceptionDetails.exception.description))) || (axe.exceptionDetails && axe.exceptionDetails.text) || null,
      result: value.result ? value.result.value : null,
      axe: axe.result ? axe.result.value : null,
      separators
    };
  }
  process.stdout.write(JSON.stringify(out));
} catch (error) {
  process.stderr.write(String(error && error.stack || error) + '\n' + stderr);
  process.exitCode = 1;
} finally {
  if (chrome.exitCode === null && chrome.signalCode === null) {
    const closed = new Promise(resolve => chrome.once('close', resolve));
    chrome.kill('SIGKILL');
    await closed;
  }
  rmSync(profile, {recursive: true, force: true, maxRetries: 10, retryDelay: 100});
}
