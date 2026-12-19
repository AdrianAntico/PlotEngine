"""Compare shared publication with individual owner renders, including edits."""
import json
from collections import Counter
from unittest.mock import patch
import polars as pl
import plotengine as pe
import tableengine as te
import textengine as tx
import diagramengine as de

from pathlib import Path
from tempfile import TemporaryDirectory
from plotengine._panels import ReaderPanel

# A native capture must preserve the owner's exact archive, including whitespace.
with TemporaryDirectory() as root:
    path = Path(root) / "native.json"
    for engine, doc in (
        (tx, tx.Text(tx.Paragraph("First\nSecond \u2192 {{count}}"))),
        (de, de.Diagram([de.Node("node", "\u03b1 & B")], [], title='A "quote"')),
    ):
        engine.Save(doc, path)
        panel = ReaderPanel.capture(doc)
        assert panel.document == path.read_text(encoding="utf8")
        assert panel.open_value(engine) == engine.Open(path)
        assert panel.to_spec() == ReaderPanel(**panel.to_spec()["args"]).to_spec()

bundle = pe.ApplicationBundle()
text = tx.Text(tx.Paragraph("Read {{count}} rows"))
counts = Counter()
for i in range(5):
    metric = "Units" if i < 3 else "Demand"
    title = 'City & "</script>" ' + str(i)
    data = pl.DataFrame({"Place":["North","South"], metric:[i + 1/3, 1.7e-9]})
    table = te.Table(data, ColumnStyleParams=te.ColumnStyleParams(
        column=[metric], digits=3 if i<2 else 4, align="right"))
    graph = de.Diagram([de.Node("a", "Label "+str(i))], [], title=title)
    board = pe.Display([pe.Bars(data,"Place",metric),text,graph,table],link_by="Place")
    reference = pe.Mount(board, separate_readers=True)
    reader = "OpenBytes" if hasattr(te, "OpenBytes") else "Open"
    with patch.object(te,reader,wraps=getattr(te,reader)) as restores, \
         patch.object(te,"Render",wraps=te.Render) as grid, \
         patch.object(tx,"Render",wraps=tx.Render) as narrative, \
         patch.object(de,"Render",wraps=de.Render) as diagram:
        actual = bundle.mount(board)
        assert restores.call_count == 1
        counts["tables"] += grid.call_count
        counts["texts"] += narrative.call_count
        counts["diagrams"] += sum(call.kwargs.get("assets",True) for call in diagram.call_args_list)
    assert actual["json"] == reference["json"]
    assert len(actual["documents"]) == len(reference["documents"]) == 3
    for (before, raw, after), original in zip(actual["documents"],reference["documents"]):
        assert original.startswith(before) and original.endswith(after)
        assert "</script" not in raw.lower()
        assert json.loads(original[len(before):-len(after)]) == json.loads(raw)
assert counts == dict(tables=3,texts=1,diagrams=1), counts
scripts, notices = bundle.resources()
assert scripts and all('data-pe-license="'+name+'"' in notices for name in
                       ("plotengine","tableengine","diagramengine","textengine-py"))
print("PASS 15 documents, 5 mounts, 4 license sets",counts)


# Compare two full publications when given their HTML paths. Normalize only
# random document IDs, preserving their equality relationships and all data.
import base64
import gzip
import re
import sys


def read(path):
    html = Path(path).read_text(encoding="utf8")
    bundle = html.split('id="bundle" type="application/octet-stream">')[1].split('<')[0]
    scripts, pool = json.loads(gzip.decompress(base64.b64decode(bundle)))
    notices = html.split('<template data-pe-license=',1)[1].split('<script id="bundle"')[0]
    data = json.loads(html.split('id="data" type="application/json">')[1].split('<')[0])
    ids = {}
    def normalize(value):
        if isinstance(value,dict):
            return {k:normalize(v) for k,v in value.items()}
        if isinstance(value,list):
            return [normalize(v) for v in value]
        if isinstance(value,str) and re.fullmatch(r'(n|diagram)-[0-9a-f]{32}',value):
            return ids.setdefault(value, (value.split('-')[0],len(ids)))
        return value

    docs = []
    for label, record, parts, layout, slots in data.pop("boards"):
        assert len(parts) == len(slots) == 3
        for indices,(index,start,end) in zip(parts,slots):
            assert indices.count(index) == 1
            line = pool[index].encode("utf-16-le")
            raw = line[start*2:end*2].decode("utf-16-le")
            shell = ''.join(pool[k] if k!=index else pool[k].replace(raw,'',1) for k in indices)
            docs.append((label,record,layout,shell,normalize(json.loads(raw))))
    assert len(docs)==90
    return scripts, notices, data, docs


if len(sys.argv)==2:
    raise ValueError('Supply both previous and current publications')
if len(sys.argv)>2:
    old,new = map(read,sys.argv[1:])
    assert old[:3] == new[:3], "Runtime, licenses or analysis changed"
    for i,(left,right) in enumerate(zip(old[3],new[3])):
        assert left==right, (i, [k for k in range(len(left)) if left[k]!=right[k]])
    print("PASS 90 reader shells and parsed payloads, 30 board records, analysis, scripts and notices")
