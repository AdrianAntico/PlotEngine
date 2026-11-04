# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
import json
import math
import shutil
import subprocess
import threading
from concurrent.futures import ThreadPoolExecutor
from importlib.resources import files
from urllib.request import Request, urlopen
from urllib.error import HTTPError

import pytest



def encoded(payload):
    node = shutil.which("node")
    if not node:
        pytest.skip("Node is required for the exact host JSON serializer test")
    shared = files("plotengine").joinpath("assets/vi-live.js").read_text(encoding="utf-8")
    program = "const vm=require('node:vm');const input=JSON.parse(require('node:fs').readFileSync(0,'utf8'));const context={window:{},document:{addEventListener(){}},WeakMap,JSON,Object};vm.runInNewContext(input.shared,context);process.stdout.write(context.window.PlotEngine.serializeState(input.payload));"
    return subprocess.check_output([node, "-e", program], input=json.dumps({"shared": shared, "payload": payload}).encode())



def post(live, kind, body):
    try:
        with urlopen(Request(live.url + kind, data=body, headers={"Content-Type": "application/json"}), timeout=3) as result:
            return result.status
    except HTTPError as error:
        return error.code


def test_browser_json_preserves_signed_zero_in_actual_python_state_reply():
    with _engine_Chart({"series": []}).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(live.state, include_option=True)
        with urlopen(live.url + "events", timeout=3) as response:
            command = json.load(response)[0]
        values = [-0.0, 0.0, 1 + 2**-52, None, "-0.0"]
        payload = {"sequence": command["sequence"], "ok": True, "state": {"values": values, "": {"a/b": -0.0}, "0": -0.0}}
        body = encoded(payload)
        assert post(live, "ack", body) == 200
        reply = future.result(timeout=3)
        assert math.copysign(1, reply["values"][0]) < 0
        assert math.copysign(1, reply["values"][1]) > 0
        assert reply["values"][2:] == values[2:]
        assert math.copysign(1, reply[""]["a/b"]) < 0
        assert math.copysign(1, reply["0"]) < 0
        assert "_vi_negative_zero" not in live.receipt(command["sequence"])


def test_signed_zero_reaches_python_callbacks_without_changing_strings():
    delivered, ready = [], threading.Event()
    with _engine_Chart({"series": []}).serve() as live:
        live.on("click", lambda value: (delivered.append(value), ready.set()))
        body = encoded({"event": "click", "value": ["-0.0", -0.0, 0]})
        assert post(live, "event", body) == 200
        assert ready.wait(2)
        value = delivered[0]["value"]
        assert value[0] == "-0.0"
        assert math.copysign(1, value[1]) < 0
        assert type(value[2]) is int and value[2] == 0


def test_existing_serializer_leaves_plain_state_values_unchanged():
    payload = {"ok": False, "value": [0, None, "-0.0", {"a/b": "unchanged"}], "state": {"revision": 1}}
    assert json.loads(encoded(payload)) == payload
