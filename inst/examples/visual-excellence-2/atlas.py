"""Run with the installed public VI package. CSVs are explicit display fixtures."""
from pathlib import Path
import json,sys,polars as pl
import plotengine as vi
HERE=Path(__file__).parent
OUT=Path(sys.argv[1]);OUT.mkdir(parents=True,exist_ok=True)
baseline='--baseline'in sys.argv
d=pl.read_csv(HERE/'area.csv');m=pl.read_csv(HERE/'heatmap.csv')
# Stack only the complete beta/gamma components; alpha has an unknown value at step47.
charts={
 'area-gradient':vi.Areas(
     data=d,
     x='step',
     y='alpha',
     theme='nocturne',
     TitleParams=vi.TitleParams(text='A luminous signal'),
     y_label='Supplied display units',
 ),
 'area-overlap':vi.Areas(
     data=d,
     x='step',
     y=['alpha','beta','gamma'],
     theme='aurora',
     TitleParams=vi.TitleParams(text='Three signals, one visual language'),
 ),
 'area-stack':vi.Areas(
     data=d,
     x='step',
     y=['beta','gamma'],
     stacked=True,
     theme='copper',
     TitleParams=vi.TitleParams(text='Composition through supplied steps'),
 ),
 'area-share':vi.Areas(
     data=d,
     x='step',
     y=['share_a','share_b','share_c'],
     stacked=True,
     theme='editorial',
     TitleParams=vi.TitleParams(text='Supplied composition (%)'),
     ylim=(0,100),
 ),
 'area-signed':vi.Areas(
     data=d,
     x='step',
     y='net',
     theme='studio',
     TitleParams=vi.TitleParams(text='Values on both sides of zero'),
     native={'series':[{'markLine':{'silent':True,'symbol':'none','data':[{'yAxis':0,'name':'Zero'}]}}]},
 ),
 'area-mixed':vi.Areas(
     data=d,
     x='step',
     y='alpha',
     theme='nocturne',
     TitleParams=vi.TitleParams(text='A supplied reference, not a forecast'),
     layers=[vi.layer(
     'reference',
     name='Supplied reference',
     line_type='dashed',
     color='#FFB454',
 )],
 ),
}
for name,theme in [('heat-intensity','nocturne'),('heat-editorial','editorial'),('heat-copper','copper')]:
 kw=dict(theme=theme,TitleParams=vi.TitleParams(text='Supplied temporal matrix'),height=540)
 if baseline:charts[name]=vi.Heatmap(
     m,
     'period',
     'feature',
     'intensity',
     **kw,
 )
 else:charts[name]=vi.Heatmap(
     data=m,
     x='period',
     y='feature',
     value='intensity',
     domain=(-1,1),
     **kw,
 )
if not baseline:
 charts['area-overlap']=charts['area-overlap'].customize(
     fill_opacity=.55,
     area_gradient=True,
 )
 charts['area-stack']=charts['area-stack'].customize(
     fill_opacity=.8,
     area_gradient=False,
 )
 charts['area-share']=charts['area-share'].customize(
     fill_opacity=.85,
     area_gradient=False,
 )
 charts['heat-diverging']=vi.Heatmap(
     data=m,
     x='period',
     y='feature',
     value='intensity',
     domain=(-1,1),
     palette=['#3182bd','#F1F5F9','#ef6a55'],
     theme='nocturne',
     TitleParams=vi.TitleParams(text='Signed supplied values - missing cells remain gaps'),
     cell_border_width=1,
     cell_border_color='#18283D',
     height=540,
 )
 charts['heat-order']=vi.Heatmap(
     data=m.sort('feature',descending=True),
     x='period',
     y='feature',
     value='intensity',
     domain=(-1,1),
     theme='aurora',
     TitleParams=vi.TitleParams(text='Explicit supplied row order - no clustering'),
     labels=False,
     height=540,
 )
 charts['heat-annotated']=vi.Heatmap(
     data=m.filter(pl.col('period').is_in(['Jan','Feb','Mar','Apr'])),
     x='period',
     y='feature',
     value='intensity',
     domain=(-1,1),
     theme='editorial',
     TitleParams=vi.TitleParams(text='Readable supplied cell values'),
     labels=True,
     palette=['#3182bd','#F8FAFC','#ef6a55'],
     height=540,
 )
# Compact finance-inspired presentation; figures are supplied display fixtures.
if not baseline:
 card=pl.DataFrame(dict(step=list(range(12)),value=[100.,100.4,100.1,99.8,100.2,99.9,99.6,99.8,99.2,99.0,98.7,98.44]))
 charts['area-compact-card']=vi.Areas(
     data=card,
     x='step',
     y='value',
     theme='nocturne',
     TitleParams=vi.TitleParams(text='Illustrative asset'),
     palette=['#E65C70'],
     height=250,
     show_symbol=False,
     zoom=False,
     legend=False,
     fill_opacity=.35,
     native={'backgroundColor':'#191D22','grid':{'top':90,'bottom':18,'left':16,'right':16},'xAxis':{'show':False},'yAxis':{'show':False,'min':97,'max':102},'toolbox':{'show':False},
          'title':{'subtext':'98.44 • supplied display value'},'graphic':[{'type':'text','right':22,'top':22,'style':{'text':'−1.56%','fill':'#E65C70','font':'600 18px sans-serif'}}],
          'series':[{'markLine':{'silent':True,'symbol':'none','label':{'show':False},'lineStyle':{'color':'#7D8794','type':'dashed','width':1},'data':[{'yAxis':100}]}}]},
 )
records=[]
for name,c in charts.items():
 c.export(OUT/(name+'.html'));c.save(OUT/(name+'.vi'));r=vi.open_chart(OUT/(name+'.vi'));assert r.data().equals(c.data()) and r.option==c.option
 records.append(dict(name=name,rows=c.data().height,option=c.option,source_equal=True))
(OUT/'VALUES.json').write_text(json.dumps(records,indent=2))
print('Installed public charts',len(charts),'save/open exact; fixtures not measured or estimated')
