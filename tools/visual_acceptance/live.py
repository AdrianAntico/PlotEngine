"""Installed LiveSession example. Pass an output directory; write {"revision":1}
to live-command.json there to apply a theme/stroke/save-reopen update.
"""
import json,time
from pathlib import Path
import polars as pl
import sys
import visualization_intelligence as vi
root=Path(sys.argv[1]);root.mkdir(parents=True,exist_ok=True);d=pl.DataFrame(json.loads(Path('tools/visual_acceptance/parallel-data.json').read_text()));chart=vi.Parallel(d,d.columns[:6],height=600)
session=vi.LiveSession(chart,port=8878);(root/'python-live-url.txt').write_text(session.url)
last=0
while True:
 p=root/'live-command.json'
 if p.exists():
  cmd=json.loads(p.read_text(encoding='utf-8-sig'))
  if cmd['revision']>last:
   last=cmd['revision']
   try:
    before=session.state(include_option=True)
    chart=chart.customize(theme='editorial',native={'series':[{'lineStyle':{'width':2}}]})
    chart.save(root/'live-reopen.vi',overwrite=True);chart=vi.open_chart(root/'live-reopen.vi')
    receipt=session.update(chart);paint=session.wait_painted(receipt);after=session.state(include_option=True)
    (root/'python-live-result.json').write_text(json.dumps(dict(before=before,receipt=receipt,paint=paint,after=after),default=str))
   except Exception as e:(root/'python-live-result.json').write_text(json.dumps({'error':str(e)}))
 time.sleep(.2)
