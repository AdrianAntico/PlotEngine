"""Custom offline pages for connected Display boards."""
from html import escape
from importlib.metadata import distribution
from pathlib import Path
from .lifecycle import Mount, AssetSources


def _resources(scripts, markup):
    assets = AssetSources()
    chunks = []
    for name in assets["scripts"]:
        if name == "echarts-gl.min.js" and name not in scripts:
            continue
        source = assets["sources"][name].read_text(encoding="utf8")
        chunks.append("<script>" + source.replace("</script", r"<\/script") + "</script>")
    notices = []
    for owner, name in [("", "plotengine"), ("TableEngine", "tableengine"),
                        ("TextEngine", "textengine-py"), ("DiagramEngine", "diagramengine")]:
        if owner and f'data-pe-reader="{owner}"' not in markup:
            continue
        dist = distribution(name)
        files = [f for f in dist.files if ".dist-info/licenses/" in f.as_posix()]
        if not files:
            raise RuntimeError(f"Install the {name} wheel with its license metadata.")
        for item in files:
            notices.append('<template data-pe-license="' + name + '">' +
                          escape(dist.locate_file(item).read_text(encoding="utf8")) + "</template>")
    return "".join(chunks), "".join(notices)


def ExportApplication(chart, path, template, overwrite=False):
    """Publish a connected Display in trusted HTML with one <!--plotengine--> slot.

    Place scripting after the slot. window.plotApplication is the public handle.
    No web resources are required by the generated runtime. The caller owns any
    additional script, style, URL, and image references in the template.
    """
    if not isinstance(template, str) or template.count("<!--plotengine-->") != 1:
        raise ValueError("Place exactly one <!--plotengine--> in your HTML body.")
    if type(overwrite) is not bool:
        raise TypeError("Set overwrite to True or False.")
    dest = Path(path)
    if dest.exists() and not overwrite:
        raise FileExistsError(dest)
    record = Mount(chart)
    if 'data-pe-reader="TableEngine" data-pe-link=' not in record["markup"]:
        raise ValueError("Supply a connected Display with a TableEngine table and link_by.")
    scripts, notices = _resources(record["scripts"], record["markup"])
    chunks = ['<div data-pe-application data-vi-resize="off"></div>', scripts]
    chunks.append('<script type="application/json">' + record["json"].replace("<", r"\u003c") +
                  '</script><script>{const data=document.currentScript.previousElementSibling;'
                  'window.plotApplication=PlotEngine.application.mount(document.querySelector("[data-pe-application]"),'
                  'JSON.parse(data.textContent));data.remove();}</script>')
    chunks.append(notices)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with dest.open("w" if overwrite else "x", encoding="utf8") as stream:
        stream.write(template.replace("<!--plotengine-->", "".join(chunks)))
    return dest


class ApplicationBundle:
    """Publish multiple linked boards with shared offline assets.

    mount(display) returns a separate-reader record. Each document is a tuple
    (before, JSON, after). Join the three strings for the sandbox's srcdoc.
    resources() returns trusted script tags and inert license templates for
    the union of mounted boards. Use a new instance for each publication.
    """

    def __init__(self):
        self._tables = {}
        self._texts = {}
        self._diagram = None
        self._scripts = set()
        self._owners = set()

    def mount(self, display):
        from .display import mount_record
        record = mount_record(display, bundle=self, separate_readers=True)
        self._scripts.update(record["scripts"])
        return record

    def resources(self):
        return _resources(self._scripts, {f'data-pe-reader="{name}"' for name in self._owners})

    @staticmethod
    def _split(body, marker):
        before, found, rest = body.rpartition('<script type="application/json" ' + marker + '>')
        data, end, after = rest.partition('</script>')
        if not found or not end or not data.startswith('{'):
            raise ValueError("Check installed companion reader format for " + marker)
        return before + found, data, end + after

    def _reader(self, panel):
        from ._panels import _engine
        from tempfile import TemporaryDirectory
        import json

        if not panel.link_by:
            raise ValueError("ApplicationBundle requires linked panels. Set Display(link_by=...).")
        name = panel.engine
        self._owners.add(name)
        engine = _engine(name)
        if name == "TextEngine" and panel.document in self._texts:
            return self._texts[panel.document]
        if name == "DiagramEngine" and self._diagram:
            with TemporaryDirectory() as root:
                path = Path(root) / "panel.json"
                path.write_text(panel.document, encoding="utf8")
                value = engine.Open(path)
            if value.get("format") != "DiagramEngine":
                raise ValueError("Supply a linked 2D diagram.")
            # Keep the owner's encoding and bootstrap. Only its assets are shared.
            fragment = str(engine.Render(value, mode="reader", assets=False))
            head, data, tail = self._split(fragment, "data-de-value")
            prefix, suffix, anchor = self._diagram
            if head.endswith(anchor) and suffix.startswith(tail):
                return value.get("title"), (prefix, data, suffix)
            raise ValueError("Unexpected diagram reader shell. Check DiagramEngine version.")
        if name == "TableEngine":
            # Only reuse plain grid shells. Dynamic row styles, hierarchy and
            # conditional cells can emit CSS outside the JSON payload.
            archive = json.loads(panel.document)
            presentation = archive["presentation"]
            plain = not any(presentation.get(key) for key in (
                "ConditionalStyleParams", "CellStyleParams", "HierarchyStyleParams",
                "DataWindowParams", "AnnotationStyleParams"))
            key = json.dumps([presentation, archive["order"], archive["types"],
                              len(archive["columns"][archive["order"][0]])], sort_keys=True)
            if plain and key in self._tables:
                with TemporaryDirectory() as root:
                    path = Path(root) / "panel.json"
                    path.write_text(panel.document, encoding="utf8")
                    table = engine.Open(path)
                payload = engine.grid_payload(table)
                prefix, suffix, shell = self._tables[key]
                if self._structure(payload) == shell:
                    data = json.dumps(payload, ensure_ascii=True, allow_nan=False,
                                      separators=(',', ':')).replace('<', r'\u003c')
                    return table.get("title"), (prefix, data, suffix)

        documents = []
        panel.markup(documents)
        marker = {"TableEngine": 'id="te-grid-payload"', "TextEngine": "data-te-value",
                  "DiagramEngine": "data-de-value"}[name]
        parts = self._split(documents[0], marker)
        prefix, data, suffix = parts
        title = json.loads(panel.document).get("title")
        if name == "DiagramEngine":
            anchor = '<div data-de-mount></div><script type="application/json" data-de-value>'
            if not prefix.endswith(anchor):
                raise ValueError("Unexpected DiagramEngine reader mount.")
            self._diagram = prefix, suffix, anchor
        elif name == "TextEngine":
            self._texts[panel.document] = title, parts
        elif plain:
            self._tables[key] = prefix, suffix, self._structure(json.loads(data))
        return title, parts

    @staticmethod
    def _structure(payload):
        return {k: v for k, v in payload.items() if k not in ("text", "sort")}
