"""Pre-render static code with the gallery's TextEngine renderer, once per program."""
from collections import Counter
from html import unescape
from importlib.metadata import distribution
import json
from pathlib import Path
import re
import tempfile

from bs4 import BeautifulSoup
from playwright.sync_api import sync_playwright
import textengine as tx


def assets(output):
    directory = output / "explorer"
    directory.mkdir(exist_ok=True)
    bundle = tx.Assets(AssetParams=tx.AssetParams(fonts="none"))
    runtime = BeautifulSoup(str(bundle), "html.parser").select_one("script[data-textengine-assets=runtime]")
    package = distribution("textengine-py")
    for name in ("LICENSE", "NOTICE", "THIRD_PARTY_NOTICES"):
        (asset,) = [f for f in package.files if str(f).endswith("/licenses/" + name)]
        (directory / ("textengine-" + name + ".txt")).write_bytes(asset.read_binary())
    specs = {}
    for language in ("r", "python"):
        document = tx.Text(tx.Code("source", language=language, id="source"), id="recipe")
        fragment = BeautifulSoup(str(tx.Render(document, assets=False)), "html.parser")
        specs[language] = fragment.select_one("[data-te-value]").string
    (directory / "textengine.js").write_text(
        runtime.string + "\nconst plotCodeSpecs = " + json.dumps(specs) + ";\n", "utf8"
    )


# Match only the escaped source emitted by superfences with Pygments disabled.
FENCE = re.compile(r'<pre class="highlight"><code class="language-(python|py|r|rscript)">(.*?)</code></pre>', re.I | re.S)
HANDBOOK = re.compile(r'<pre><code>((?:import plotengine|library\(PlotEngine\)).*?)</code></pre>', re.S)
RD = re.compile(r'^(Usage|Examples):\n(.*?)(?=^[A-Z][A-Za-z ]+:\n|</pre>)', re.M | re.S)


INLINE = re.compile(r'<code>([^<\n]*\([^<\n]*\))</code>')
HOST_CALL = re.compile(r'^(?:[A-Z]\w*|link_by=|formals\(|remotes::|inspect\.|chart\.capture_size|df\.reset_index)')


def render(site):
    counts = Counter()
    programs = {}
    pages = {}
    for path in sorted(site.rglob("*.html")):
        source = path.read_text("utf8")
        if "<pre" not in source and "<code>" not in source:
            continue
        rd = path.parent == site / "rd"
        expressions = [RD] if rd else [FENCE, HANDBOOK]
        replacements = []
        for pattern in expressions:
            for match in pattern.finditer(source):
                if rd:
                    lang, code = "r", match[2]
                elif pattern is HANDBOOK:
                    lang, code = ("r" if match[1].startswith("library") else "python"), match[1]
                else:
                    lang, code = ("r" if match[1].lower().startswith("r") else "python"), match[2]
                if "<" in code:
                    raise ValueError(f"Unexpected markup inside {path} code")
                key = (lang, unescape(code))
                programs[key] = None
                counts[lang] += 1
                replacements.append((match, key))
        # Inline calls have no fence language. Keep browser API examples and
        # plain identifiers alone. Shared syntax defaults to the Python spelling.
        occupied = [m.span() for m, _ in replacements]
        for match in INLINE.finditer(source):
            if any(start <= match.start() < stop for start, stop in occupied):
                continue
            text = unescape(match[1])
            if not HOST_CALL.match(text) or text.startswith(("VIR.", "VIPython.", "PlotEngine.application.")):
                continue
            lang = "r" if re.search(r"::|^formals\(|^CaptureSize\(|=c\(|\b(?:TRUE|FALSE|NULL)\b", text) else "python"
            key = (lang, text)
            programs[key] = None
            counts["inline-" + lang] += 1
            replacements.append((match, key))
        if replacements:
            pages[path] = (source, replacements, rd)

    with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
        # A local file supplies the secure context TextEngine requires, even offline.
        blank = Path(tmp) / "render.html"
        blank.write_text("<!doctype html><title>Code</title>", "utf8")
        browser = pw.chromium.launch()
        page = browser.new_page(offline=True)
        page.goto(blank.as_uri())
        for script in ("textengine.js", "code.js"):
            page.add_script_tag(path=site / "explorer" / script)
        keys = list(programs)
        for start in range(0, len(keys), 32):
            batch = keys[start:start + 32]
            rendered = page.evaluate(
                "items=>items.map(([lang,text])=>renderPlotCode(text,lang).outerHTML)", batch
            )
            programs.update(zip(batch, rendered, strict=True))
        browser.close()

    for path, (source, replacements, rd) in pages.items():
        for match, key in sorted(replacements, key=lambda pair: pair[0].start(), reverse=True):
            block = programs[key]
            if match.re == INLINE:
                block = block.replace("<code ", '<code data-inline="true" ', 1)
            elif rd:
                block = match[1] + ":\n" + block
            else:
                block = '<div class="highlight"><pre>' + block + '</pre></div>'
            source = source[:match.start()] + block + source[match.end():]
        if rd:
            source = source.replace("<style>", '<link rel="stylesheet" href="../explorer/code.css"><style>', 1)
        path.write_text(source, "utf8")
    print("TextEngine", dict(counts), len(programs), "distinct programs on", len(pages), "pages")
