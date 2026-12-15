"""Custom offline pages for connected Display boards."""
from html import escape
from importlib.metadata import distribution
from pathlib import Path
from .lifecycle import Mount, AssetSources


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
    assets = AssetSources()
    chunks = ['<div data-pe-application data-vi-resize="off"></div>']
    for name in assets["scripts"]:
        if name == "echarts-gl.min.js" and name not in record["scripts"]:
            continue
        source = assets["sources"][name].read_text(encoding="utf8")
        chunks.append("<script>" + source.replace("</script", r"<\/script") + "</script>")
    chunks.append('<script type="application/json">' + record["json"].replace("<", r"\u003c") +
                  '</script><script>{const data=document.currentScript.previousElementSibling;'
                  'window.plotApplication=PlotEngine.application.mount(document.querySelector("[data-pe-application]"),'
                  'JSON.parse(data.textContent));data.remove();}</script>')
    for owner, name in [("", "plotengine"), ("TableEngine", "tableengine"),
                        ("TextEngine", "textengine-py"), ("DiagramEngine", "diagramengine")]:
        if owner and f'data-pe-reader="{owner}"' not in record["markup"]:
            continue
        dist = distribution(name)
        files = [f for f in dist.files if ".dist-info/licenses/" in f.as_posix()]
        if not files:
            raise RuntimeError(f"Install the {name} wheel with its license metadata.")
        for item in files:
            chunks.append('<template data-pe-license="' + name + '">' +
                          escape(dist.locate_file(item).read_text(encoding="utf8")) + "</template>")
    dest.parent.mkdir(parents=True, exist_ok=True)
    with dest.open("w" if overwrite else "x", encoding="utf8") as stream:
        stream.write(template.replace("<!--plotengine-->", "".join(chunks)))
    return dest
