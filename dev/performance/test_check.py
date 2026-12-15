"""Negative controls use copies of timing receipts only, never the original reports."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def score(directory, *args):
    return subprocess.run([sys.executable, Path(__file__).with_name("check.py"), directory, *args],
                          capture_output=True, text=True)


def change(path, key, value):
    data = json.loads(path.read_text())
    data[key] = value
    path.write_text(json.dumps(data))


if __name__ == "__main__":
    root = Path(sys.argv[1]).resolve()
    reference = root / "result.json"
    if not json.loads(reference.read_text())["passed"]:
        raise ValueError("Requires a passing reference")
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp)
        for source in list(root.glob("*/*/*-?.json")) + list(root.glob("line*/*.json")):
            target = out / source.relative_to(root)
            target.parent.mkdir(exist_ok=True, parents=True)
            shutil.copyfile(source, target)
        path = out / "volume10000/py/volume-0.json"
        change(path, "csv", 2499)
        assert "Wrong export" in score(out).stderr
        change(path, "csv", 2500)
        for path in (out / "volume1000000/r").glob("volume-*.json"):
            change(path, "open", 20000)
        result = score(out)
        assert result.returncode and "r/volume1000000/open_ms" in result.stdout, result
        for path in (out / "volume1000000/r").glob("volume-*.json"):
            shutil.copyfile(root / path.relative_to(out), path)
        (out / "result.json").unlink()
        ref = json.loads(reference.read_text())
        ref["metrics"]["r/volume10000/open_ms"] *= .8
        (root_copy := out / "prior").mkdir()
        prior = root_copy / "result.json"
        prior.write_text(json.dumps(ref))
        result = score(out, "--baseline", prior)
        assert result.returncode and "r/volume10000/open_ms" in result.stdout, result
        (out / "result.json").unlink()
        path.unlink()
        assert "FileNotFoundError" in score(out).stderr
    print("Rejected wrong CSV, absolute overrun, relative regression and incomplete evidence.")
