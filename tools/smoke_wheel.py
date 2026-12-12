"""Run the PyPI quickstart with just the installed wheel and its core dependencies."""
from importlib.metadata import distribution
from pathlib import Path
import re
import tempfile
import subprocess
import sys

import plotengine

package = distribution("plotengine")
assert Path(plotengine.__file__).resolve().is_relative_to(Path(sys.prefix).resolve())
page = package.read_text("METADATA")
example, = re.findall(r"```python\n(.*?)```", page, re.S)
with tempfile.TemporaryDirectory() as directory:
    subprocess.run([sys.executable, "-I", "-c", example], cwd=directory, check=True)
    export = Path(directory) / "counter-report"
    assert "Counter takings" in (export / "index.html").read_text(encoding="utf8")
    notice = (export / "README.txt").read_text(encoding="utf8")
    assert "Apache-2.0" in notice
    print(sys.version, package.version, notice)
