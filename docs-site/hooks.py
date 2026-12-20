"""Resolve shipped figures, programs and interactive exports without duplicating them in Git."""
from pathlib import Path
import os
import posixpath
import re
import runpy
import subprocess
import tempfile
from urllib.parse import urlsplit

import yaml
from mkdocs.structure.files import File

SITE = Path(__file__).resolve().parent
ROOT = SITE.parent
REPO = "https://github.com/AdrianAntico/PlotEngine/blob/main/"
RAW = "https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/"
MANUALS = {"gallery":"docs-site/source/GALLERY.md","themes":"docs-site/source/THEMES.md","api":"docs-site/source/API.md","params":"docs-site/source/docs/PARAMS-REFERENCE.md","domains":"docs-site/source/docs/NATIVE-DOMAINS.md","display":"docs-site/source/docs/DISPLAY-PARAMS.md","slides":"docs-site/source/docs/SLIDES.md","documents":"docs-site/source/docs/DOCUMENTS.md","studio":"docs-site/source/docs/PLOT-STUDIO.md","workflows":"docs-site/source/docs/PUBLIC-API-WORKFLOWS.md","contract":"inst/CONTRACT.md"}
REVERSE = {v:"manual/"+k+".md" for k,v in MANUALS.items()}
REVERSE["README.md"]="handbook.md"

def on_config(config):
    config.nav=yaml.safe_load((SITE/"nav.yml").read_text(encoding="utf8"))
    # Merge additional destinations into the generated Markdown navigation.
    gallery = next(i for i, item in enumerate(config.nav) if "Gallery" in item)
    config.nav[gallery + 1:gallery + 1] = config.extra["after_gallery"]
    return config

def on_files(files, config):
    import plotengine as pe
    global temp
    temp=tempfile.TemporaryDirectory()
    output=Path(temp.name)
    import sys
    sys.path.insert(0, str(SITE))
    try:
        import code_display
        code_display.assets(output)
        import connected
        connected.build(output)
        apps = runpy.run_path(str(ROOT / "examples/applications/build.py"))
        apps["build"](output / "live/applications")
        from yield_lab import build
        build(output)
        # Material supplies the same navigation, search and footer as every guide.
        # Keep the standalone document out of the published file set.
        files.append(File.generated(config, "live/atlas.md", content=(
            "---\ntitle: Atlas\ntemplate: atlas-page.html\nhide: [navigation, toc]\n---\n"
            "Explore the Atlas with interactive charts, data tables and R and Python code."
        )))
        shop = runpy.run_path(str(SITE / "counter.py"))
        pe.Export(shop["comparison"](shop["sales"]), output/"live"/"comparison")
    finally:
        sys.path.pop(0)
    for slug,key in [("counter","lines-single-minimal"),("density","distribution-facet"),("theme","theme-aurora")]:
        script=ROOT/"inst/examples/plotengine/readme"/(key+".py")
        chart=runpy.run_path(str(script))["chart"]
        pe.Export(chart,str(output/"live"/slug))
    (output/"rd").mkdir()
    subprocess.run(["Rscript",str(SITE/"reference.R"),str(ROOT/"man"),str(output/"rd")],check=True)
    for path in sorted(output.rglob("*")):
        if path == output / "live/atlas.html":
            continue
        if path.is_file(): files.append(File(path.relative_to(output).as_posix(),str(output),config.site_dir,False))
    # Exports keep their relative JS, geo resources and notices, including nested files.
    for folder in ["man/figures","docs-site/real-world-gallery/screenshots","docs-site/real-world-gallery/html","docs-site/real-world-gallery/r-html","inst/examples/plotengine/readme","inst/examples/plotengine/atlas","inst/examples/plotengine/domains","docs-site/source/docs/architecture"]:
        for path in sorted((ROOT/folder).rglob("*")):
            if path.is_file() and path.suffix.lower() not in (".md",".json",".csv",".txt") or (path.is_file() and (folder.startswith("docs-site/real-world-gallery/") or folder.endswith("/domains")) and path.suffix!=".md"):
                files.append(File(path.relative_to(ROOT).as_posix(),str(ROOT),config.site_dir,False))
    for slug,source in MANUALS.items():
        files.append(File.generated(config,"manual/"+slug+".md",content=(ROOT/source).read_text(encoding="utf8")))
    return files

def on_page_markdown(markdown,page,config,files):
    uri=page.file.src_uri
    source=MANUALS.get(Path(uri).stem) if uri.startswith("manual/") else ("README.md" if uri=="handbook.md" else None)
    def resolve(url,raw_html=False):
        if url.startswith(("#","mailto:","data:")):return url
        base,sep,fragment=url.partition("#")
        if base.startswith((REPO,RAW)):
            target=base.removeprefix(REPO).removeprefix(RAW)
        elif urlsplit(base).scheme or base.startswith("//") or not source:
            return url
        else:
            target=posixpath.normpath(posixpath.join(posixpath.dirname(source),base))
        if target in REVERSE:
            local=REVERSE[target]
        elif files.get_file_from_path(target):
            local=target
        else:
            if not (ROOT/target).exists():raise ValueError(f"{uri}: absent repository target {target}")
            return REPO+target+sep+fragment
        if raw_html and local.endswith(".md"):local=local[:-3]+".html"
        return posixpath.relpath(local,posixpath.dirname(uri) or ".")+sep+fragment
    def prose(s):
        s=re.sub(r'(\]\()([^)\s]+)(\))',lambda m:m[1]+resolve(m[2])+m[3],s)
        s=re.sub(r'(?:href|src)="([^"]+)"',lambda m:m[0].replace(m[1],resolve(m[1],True)),s)
        return s
    # Keep examples literal, including host code which itself contains URLs.
    chunks=re.split(r'(?ms)(^ *```[^\n]*\n.*?^ *```[ \t]*$)',markdown)
    markdown="".join(prose(chunk) if i%2==0 else chunk for i,chunk in enumerate(chunks))
    if source:
        markdown=markdown.replace("<details>",'<details markdown="1">')
        # The historical source uses a nested disclosure for each host.
        # Present adjacent host disclosures as synchronized Material tabs.
        paired=r'<details markdown="1">\s*<summary>Python / Polars</summary>\s*((?:(?!</details>).)*?)\s*</details>\s*<details markdown="1">\s*<summary>R / data.table</summary>\s*((?:(?!</details>).)*?)\s*</details>'
        import textwrap
        markdown=re.sub(paired, lambda m:'=== "R"\n\n'+textwrap.indent(m[2],"    ")+'\n\n=== "Python"\n\n'+textwrap.indent(m[1],"    ")+'\n',markdown,flags=re.S)
    return markdown

def on_page_content(html, page, config, files):
    if page.file.src_uri == "gallery/types.md":
        return (SITE/"gallery.html").read_text(encoding="utf8") + html
    if page.file.src_uri == "index.md":
        return (SITE/"welcome.html").read_text(encoding="utf8") + html
    return html


def on_page_context(context, page, config, nav):
    if page.file.src_uri == "live/atlas.md":
        document = (Path(temp.name) / "live/atlas.html").read_text("utf8")
        context["atlas"] = document[document.index("<style>"):document.rindex("</html>")]
    return context


def on_post_build(config):
    import sys

    sys.path.insert(0, str(SITE))
    try:
        import code_display
        code_display.render(Path(config.site_dir))
        compile_site = runpy.run_path(str(SITE/"explorer_build.py"))["compile_site"]
        compile_site(Path(config.site_dir))
        from doc_tables import render_tables
        render_tables(Path(config.site_dir))
    finally:
        sys.path.pop(0)
    temp.cleanup()
