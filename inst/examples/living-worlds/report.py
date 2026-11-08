"""Optional owner ReportIntelligence adapter: report.py EXPERIENCE_DIR NEW_OUTPUT."""
from pathlib import Path
import sys,json,hashlib
import polars as pl
import plotengine as vi
from reportintelligence import chart_from_visualization,evidence,section,package_report,table_from_rows
from reportintelligence.spec import save_report
source_dir=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=False)
file=source_dir/'supplied-states.csv';data=pl.read_csv(file);scope=json.loads((source_dir/'SCOPE.json').read_text(encoding='utf8'))
source={'package':'supplied-owner-frontier-branches','version':'fixture-constraints-1','commit':'sha256:'+hashlib.sha256(file.read_bytes()).hexdigest()}
qualification=scope['scope']+' Uncertainty is UNAVAILABLE. Traversal step is not time. The source commit field is a content identity marker, not a Git commit. The companion frontiers.vi retains editable VI navigation; Office charts do not claim playback.'
records=[];charts=[]
for group in data.partition_by('scenario',maintain_order=True):
 name=group['scenario'][0];row=group.row(0,named=True)
 record=evidence('initial-'+name,'Supplied first-state outcome: '+name,row['outcome'],'fixture outcome',None,'positive',qualification,source);records.append(record)
 chart=vi.Lines(group,'resource','outcome',TitleParams=vi.TitleParams(text='Supplied frontier: '+name),x_label='Resource',y_label='Outcome',native={'animation':False})
 charts.append(chart_from_visualization('frontier-'+name,'Supplied frontier: '+name,chart,[record['evidence_id']],unit='fixture outcome'))
ids=[x['evidence_id'] for x in records]
# The owner table contract rejects null/boolean cells. Display explicit text
# labels, preserving the unchanged typed CSV alongside this report snapshot.
def display_cell(value):
    if value is None:return 'MISSING (supplied)'
    if isinstance(value,bool):return ('TRUE' if value else 'FALSE')+' (supplied)'
    return value
rows=[[display_cell(v) for v in row] for row in data.iter_rows()]
qualification+=' Report table null/boolean cells are explicitly labelled text, not imputed values. The companion supplied-states.csv preserves typed source values.'
report=package_report('living-frontiers','Supplied optimization constraint branches',source,[section('scope','Scientific and playback scope',qualification,ids)],[],records,[table_from_rows('returned-states','Owner-returned states; explicit missing/boolean labels',data.columns,rows,ids)],charts,[])
save_report(report,out/'report.json')
for ext in ('html','pptx','docx','xlsx'):report.export(out/('report.'+ext),level='analyst')
(out/'SOURCE.json').write_text(json.dumps(dict(source=source,producer=scope['producer'],rows=data.height,scope=qualification,owner='ReportIntelligence exports through its public APIs; no VI report renderer.'),indent=2),encoding='utf8')
print(out/'report.html')
