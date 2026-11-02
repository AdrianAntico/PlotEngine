import json,time
from pathlib import Path
import polars as pl
import visualization_intelligence as vi
root=Path('.qualification/v2/live');root.mkdir(exist_ok=True)
d=pl.DataFrame({'x':list(range(1,13)),'temperature':[12,14,16,13,15,18,17,20,18,16,15,19],'volume':[1200,1400,1300,1700,1800,2100,1900,1600,2200,2400,1900,2500]})
chart=vi.Lines(d,'x','temperature',layers=[vi.layer(y='volume',type='bar',axis=1,name='Volume')],secondary_label='Volume (L)',height=600)
session=vi.LiveSession(chart,port=8892);(root/'url.txt').write_text(session.url)
last=0
while True:
 p=root/'command.json'
 if p.exists():
  cmd=json.loads(p.read_text(encoding='utf-8-sig'))
  if cmd['revision']>last:
   last=cmd['revision']
   try:
    chart=chart.customize(theme='journal',native={'series':[{'lineStyle':{'width':4}}]})
    chart.save(root/'secondary.vi',overwrite=True);chart=vi.open_chart(root/'secondary.vi')
    receipt=session.update(chart);paint=session.wait_painted(receipt)
    (root/'result.json').write_text(json.dumps({'receipt':receipt,'paint':paint,'state':session.state(include_option=True)},default=str))
   except Exception as e:(root/'result.json').write_text(json.dumps({'error':str(e)}))
 time.sleep(.2)
