"""Installed LiveSession example. Pass an output directory; write {"revision":1}
to live-command.json there to apply a theme/stroke/save-reopen update.
"""
import json,time
from pathlib import Path
import polars as pl
import sys
import visualization_intelligence as vi
root=Path(sys.argv[1]);root.mkdir(parents=True,exist_ok=True);d=pl.DataFrame({'x':list(range(1,13)),'y':[2,4,7,3,8,5,9,4,8,12,7,10]});chart=vi.Lines(d,'x','y',height=560)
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
    chart=chart.customize(theme='editorial',line_width=5)
    chart.save(root/'live-reopen.vi',overwrite=True);chart=vi.open_chart(root/'live-reopen.vi')
    receipt=session.update(chart);paint=session.wait_painted(receipt);after=session.state(include_option=True)
    (root/'python-live-result.json').write_text(json.dumps(dict(before=before,receipt=receipt,paint=paint,after=after),default=str))
   except Exception as e:(root/'python-live-result.json').write_text(json.dumps({'error':str(e)}))
 time.sleep(.2)
