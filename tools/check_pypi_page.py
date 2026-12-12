"""Validate the wheel's actual PyPI description against the source."""
from importlib.metadata import distribution
from io import StringIO
from pathlib import Path
import re
import warnings

from readme_renderer.markdown import render

package = distribution("plotengine")
page = package.read_text("METADATA").split("\n\n", 1)[1]
root = Path(__file__).resolve().parents[1]
assert page.strip() == (root / "python/README.md").read_text(encoding="utf8").strip()
errors = StringIO()
with warnings.catch_warnings():
    warnings.simplefilter("error")
    rendered = render(page, stream=errors)
assert rendered and not errors.getvalue(), errors.getvalue()
images = re.findall(r'<img [^>]*src="([^"]+)"', rendered)
assert 2 <= len(images) <= 3
base = "https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/"
for image in images:
    assert image.startswith(base) and (root / image[len(base):]).is_file(), image
for href in re.findall(r'href="([^"]+)"', rendered):
    assert href.startswith("https://github.com/AdrianAntico/PlotEngine"), href
Path("pypi-preview.html").write_text(rendered, encoding="utf8")
print("Wheel description rendered without warnings.", len(images), "images")
