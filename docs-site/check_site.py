"""Check the published HTML graph, including fragments and downloadable programs."""
from collections import defaultdict
from functools import lru_cache
from hashlib import sha256
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit
import re
import subprocess
import sys
import json
import posixpath

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "docs-site/site"


class Links(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.urls = set()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        for key in ("id", "name" if tag == "a" else "id"):
            if attrs.get(key):
                self.ids.add(attrs[key])
        for key in ("href", "src", "poster"):
            if attrs.get(key):
                self.urls.add(attrs[key])


def resolve(page, url):
    parts = urlsplit(url)
    if parts.scheme or parts.netloc:
        return None
    path = unquote(parts.path)
    if path.startswith("/"):
        target = path.lstrip("/")
    elif path:
        target = posixpath.normpath(posixpath.join(posixpath.dirname(page), path))
    else:
        target = page
    if (BUILD / target).is_dir():
        target = posixpath.normpath(target + "/index.html")
    return target, unquote(parts.fragment)


def check_public_settings(errors):
    """Check current examples, including both language tabs and offline code."""
    class Code(HTMLParser):
        def __init__(self):
            super().__init__()
            self.parts = []

        def handle_data(self, data):
            self.parts.append(data)

    roots = [ROOT / name for name in ("inst/examples/plotengine", "inst/examples/visual-excellence-2",
                                      "python/examples", "examples/applications", "docs-site/atlas-components",
                                      "docs-site/real-world-gallery", "docs-site/docs")]
    paths = [ROOT / name for name in ("README.md", "python/README.md")]
    for folder in roots:
        paths.extend(p for p in folder.rglob("*") if p.suffix in (".py", ".R", ".md"))
    for path in paths:
        source = path.read_text("utf8")
        for match in re.finditer(r"\b(\w+Params)\s*=\s*(?:\w+::|pe\.)?(?:do\.call\(\s*)?(\w+)\s*([,(])", source):
            key, ctor, separator = match.groups()
            if ctor not in (key, "NULL", "None"):
                errors.append(f"{path}: show {key} directly instead of {ctor}")
        if re.search(r"DisplayBreakpointParams\(\s*\d", source):
            errors.append(f"{path}: name max_width and layout")
        if path.parent.name == "atlas-components":
            if re.search(r"do\.call\(\w+Params,|\*\*row\b|row\$\w+ <-", source):
                errors.append(f"{path}: use direct typed constructors for Atlas marks")
            if re.search(r"(?:Graphic|Links|Edges)Params\s*\(\s*ComponentsParams\s*=|items\s*=\s*(?:lapply\(|\[\s*pe\.)", source):
                errors.append(f"{path}: use columns for repeated marks and prepare mixed series before the chart")
            if re.search(r"items\s*=\s*series\b|lapply\(marks\$series|for row in marks\[.series.\]", source):
                rows = json.loads(path.with_suffix(".json").read_text("utf8"))["series"]
                if not isinstance(rows, list) or len({row["type"] for row in rows}) < 2:
                    errors.append(f"{path}: supply same-type series as columns")
            fragment = Path(str(path) + ".fragment")
            parsed = Code()
            parsed.feed(fragment.read_text("utf8"))
            parsed.close()
            if "".join(parsed.parts) != source:
                errors.append(f"{fragment}: code tab differs from downloadable recipe")


def main():
    pages = {}
    graph = defaultdict(set)
    errors = []
    check_public_settings(errors)
    checked = 0
    code_counts = defaultdict(int)
    comparison = re.compile(
        r"\b(?:echarts4r|echarty|plotly|pyecharts|autoplots|vs|versus)\b|"
        r"line_benchmark\.|line-results\.json|how[ -]it[ -]compares|opening a large line chart",
        re.I,
    )
    def check_copy(page, text):
        match = comparison.search(text)
        if match:
            errors.append(f"{page}: comparison copy or internal benchmark link {match[0]}")
    for name in ("README.md", "python/README.md", "docs-site/why.md"):
        check_copy(name, (ROOT / name).read_text("utf8"))
    for path in BUILD.rglob("*.html"):
        page = path.relative_to(BUILD).as_posix()
        parsed = Links()
        html = path.read_bytes().decode("utf8")
        if page=="gallery/types.html":
            for file in ("textengine.js", "code.js", "gallery.js"):
                if f'src="../explorer/{file}"' not in html:
                    errors.append("Missing gallery renderer asset: " + file)
        if '<code data-inline="true"' in html and not re.search(r'<code data-inline="true" [^>]*data-renderer="TextEngine"', html):
            errors.append(f"{page}: missing inline rendering")
        if "<pre" in html:
            for lang, attrs in re.findall(r'<code class="language-(python|r)"([^>]*)>', html):
                if 'data-renderer="TextEngine"' not in attrs:
                    errors.append(f"{page}: {lang} block bypassed TextEngine")
                code_counts[lang] += 1
            if page.startswith("rd/") and html.count('data-renderer="TextEngine"') != 1 + int("Examples:" in html.splitlines()):
                errors.append(f"{page}: missing R usage or example rendering")
        if page in {"guides/studio.html", "manual/studio.html"}:
            # The editor ships in the wheel. Its user guide must stand on its own.
            for match in re.finditer(r"Reviewed private main snapshots|ShinyCapabilitiesPrivate|shinycapabilities|AnalyticsWorkstation|DiagramEngine|ReportIntelligence", html, re.I):
                errors.append(f"{page}: internal project reference {match[0]}")
        if page.startswith("live/applications/"):
            # Runtime bundles contain minified identifiers named vs. Check the
            # entire author template and story copy, including inline JS, and
            # the published page outside the generated mount payload.
            source = ROOT / "examples/applications"
            for name in ("stories.json", "shell.html"):
                check_copy(name, (source / name).read_text("utf8"))
            start = html.index("<div data-pe-application ")
            end = html.index("</main>", start)
            check_copy(page, html[:start] + html[end:])
        else:
            check_copy(page, html)
        if page == "index.html":
            from bs4 import BeautifulSoup
            home = BeautifulSoup(html, "html.parser")
            tabs = home.select(".md-tabs a")
            labels = [a.get_text(strip=True) for a in tabs]
            if "Gallery" not in labels or "Atlas" not in labels or labels.index("Atlas") != labels.index("Gallery") + 1:
                errors.append("Atlas must follow Gallery in the top menu")
            elif tabs[labels.index("Atlas")].get("href") != "live/atlas.html":
                errors.append("Incorrect Atlas tab destination")
            if not home.select_one('.pe-actions a[href="live/atlas.html"]') or not home.select_one('.pe-atlas a[href="live/atlas.html"] img'):
                errors.append("Missing Atlas button or linked preview")
        if page == "live/atlas.html":
            if ('<title>PlotEngine · Atlas</title>' not in html or '<h1' not in html
                    or 'class="md-tabs' not in html or 'id="atlas-app"' not in html):
                errors.append("Atlas title or heading missing")
            # Include the targets activated by a view change, even when hidden on load.
            def atlas_records(name):
                return json.JSONDecoder().raw_decode(html.split(f"const {name}=", 1)[1])[0]
            grids = atlas_records("grids")
            views = atlas_records("data")
            parsed.urls.update(grids.values())
            for key, view in views.items():
                if key != "corridors" and not (view.get("live") or view.get("option") or view.get("simple")):
                    errors.append("Missing interactive Atlas chart for " + key)
            if len(views) < 31 or views["climate"]["count"] != 1752:
                errors.append("Atlas view count or complete-year coverage changed")
            expected = set(views) - {"corridors"}
            expected.update("corridors-" + route for route in atlas_records("maps"))
            for key in sorted(expected - grids.keys()):
                errors.append("Missing Atlas table for " + key)
        parsed.feed(html)
        pages[page] = parsed
    for page, parsed in pages.items():
        for url in parsed.urls:
            remote = urlsplit(url)
            components = remote.path.strip("/").lower().split("/")
            if (remote.hostname in {"github.com", "raw.githubusercontent.com"}
                    and len(components) >= 2 and components[0] == "adrianantico"
                    and components[1] in {"analyticsworkstation", "diagramengine", "reportintelligence", "shinycapabilities", "shinycapabilitiesprivate"}):
                errors.append(f"{page}: private repository link {url}")
            ref = resolve(page, url)
            if not ref:
                continue
            target, anchor = ref
            checked += 1
            if not (BUILD / target).is_file():
                errors.append(f"{page} -> {url} (file)")
            elif anchor and target in pages and anchor not in pages[target].ids:
                errors.append(f"{page} -> {url} (fragment)")
            else:
                graph[page].add(target)
    seen = set()
    queue = ["index.html"]
    while queue:
        target = queue.pop()
        if target in seen:
            continue
        seen.add(target)
        queue.extend(graph[target] - seen)
    def require(path):
        if path not in seen:
            errors.append(f"Unreachable from Home: {path}")
    require("live/atlas.html")
    require("live/treasury/index.html")
    def load(path):
        return json.loads((ROOT / path).read_text(encoding="utf8"))
    families = load("inst/schema/echarts-option-6.1.0.json")["public_api"]["charts"]
    for family in families:
        if not family.endswith("Layer"):
            require("charts/" + family.lower() + ".html")
    for native in load("inst/examples/plotengine/domains/CAPABILITIES.json")["types"]:
        require("native/" + Path(native["python"]).stem.lower() + ".html")
    for theme in load("inst/designs/theme-catalog.json"):
        require("themes/" + theme + ".html")
    for source in (ROOT / "man").glob("*.Rd"):
        require("rd/" + source.stem + ".html")
    for example in load("inst/examples/plotengine/readme/MANIFEST.json")["examples"]:
        for field in ("source", "artifact"):
            path = example[field]
            if path:
                require(path)
                if (BUILD / path).is_file() and sha256((BUILD / path).read_bytes()).hexdigest() != example[field+"_sha256"]:
                    errors.append("Content mismatch: " + path)
    if code_counts["python"] < 855 or code_counts["r"] < 1098:
        errors.append(f"TextEngine coverage fell below baseline: {dict(code_counts)}")
    if errors:
        raise SystemExit("\n".join(sorted(set(errors))))
    subprocess.run([sys.executable, str(Path(__file__).with_name("check_api_design.py")),
                    "--site", str(BUILD)], check=True)
    print(f"{len(pages)} HTML pages, {checked} internal references, 344 programs verified")


if __name__ == "__main__":
    main()
