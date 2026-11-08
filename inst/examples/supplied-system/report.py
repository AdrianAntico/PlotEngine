"""Optional ReportIntelligence7 adapter: python report.py NEW_OUTPUT_DIRECTORY."""
from pathlib import Path
import sys,json,hashlib
import polars as pl
import plotengine as vi
from reportintelligence import chart_from_visualization,evidence,section,package_report,table_from_polars
from reportintelligence.errors import ReportError
from reportintelligence.spec import save_report

out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
file=Path(__file__).with_name('states.csv');data=pl.read_csv(file)
selected=data.filter((pl.col('scenario')=='stress')&(pl.col('time')==7))
source={'package':'supplied-system-fixture','version':'1.0','commit':hashlib.sha256(file.read_bytes()).hexdigest()}
qualification='Illustrative supplied value and bounds, not an estimate, confidence level, optimizer result or authority to act.'
records=[evidence('outcome-'+row['id'].lower(),'Supplied outcome '+row['id'],row['outcome'],'outcome index',None,'positive',qualification,source) for row in selected.to_dicts()]
ids=[r['evidence_id'] for r in records]
line=vi.Lines(selected,'cost','outcome',TitleParams=vi.TitleParams(text='Supplied resource / outcome states'))
interval=vi.Chart(vi.data_only_option(selected,label='id',estimate='outcome',lower='lower',upper='upper',title='Supplied bounds; no confidence level'))
interval.save(out/'interval.vi');interval=vi.open_chart(out/'interval.vi')
charts=[chart_from_visualization('supplied-path','Supplied path; visual joining only',line,ids,unit='outcome index'),chart_from_visualization('supplied-interval','Supplied bounds',interval,ids,unit='outcome index')]
report=package_report('supplied-system','Supplied analytical states and bounds',source,
 [section('scope','Scientific scope',qualification,ids)],[],records,
 [table_from_polars(selected,'supplied-values','Unchanged supplied values',ids)],charts,[])
save_report(report,out/'report.json')
for extension in ('html','pptx','docx','xlsx'):report.export(out/('report.'+extension),level='analyst')
try:chart_from_visualization('custom-forest','Custom painter',vi.Forest(selected,'id','outcome','lower','upper'),ids,unit='outcome index')
except ReportError as error:
 refusal={'code':error.code,'message':str(error)}
 assert error.code=='ARBITRARY_SCRIPT'
else:raise AssertionError('Report host unexpectedly admitted an executable custom painter')
(out/'CONTRACT.json').write_text(json.dumps({'source':source,'qualification':qualification,'rows':selected.to_dicts(),'forest_refusal':refusal,'html':'native ECharts data-only charts','office':'native line chart where supported; interval supplied-value table; no editable native interval chart claim'},indent=2),encoding='utf8')
print(out/'report.html')
