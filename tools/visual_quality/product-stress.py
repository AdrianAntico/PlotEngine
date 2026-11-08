# Prepared-observation visual quality fixtures; no scientific estimation.
from pathlib import Path
import sys,json,hashlib,struct
import polars as pl
import plotengine as pe
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
records=[]
for rows,cols in [(4,7),(150,7),(150,200)]:
    d=pl.DataFrame({'column':[f'C{x:03d}' for y in range(rows) for x in range(cols)],'row':[f'R{y:03d}' for y in range(rows) for x in range(cols)],'value':[float(y*cols+x)for y in range(rows)for x in range(cols)]})
    if rows>4:d=d.with_columns(pl.when(pl.col('value')==1).then(pl.lit(1.0000000000000002)).otherwise(pl.col('value')).alias('value'))
    c=pe.Heatmap(d,x='column',y='row',value='value',TitleParams=pe.TitleParams(text=f'{rows} rows x {cols} columns'))
    name=f'matrix-{rows}-{cols}'
    pe.Save(c,out/(name+'.json'));opened=pe.Open(out/(name+'.json'))
    assert opened._datasets['data'].equals(d)
    pe.Export(opened,out/name,overwrite=True)
    records.append({'id':name,'rows':rows,'columns':cols,'height':c.height,'source_rows':d.height,'values_sha256':hashlib.sha256(b''.join(struct.pack('<d',v) for v in d['value'])).hexdigest()})
(out/'SOURCE.json').write_text(json.dumps(records,indent=2))
