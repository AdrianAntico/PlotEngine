import polars as pl
import visualization_intelligence as vi

def test_dense_parallel_keeps_all_dimensions_and_exact_values(tmp_path):
 d=pl.DataFrame({f'Long dimension {i}':[float(j)*10**i for j in range(640)] for i in range(6)})
 c=vi.Parallel(d,d.columns);source=c.option['dataset'];axes=c.option['parallelAxis']
 assert c.option['series'][0]['lineStyle']==dict(width=.9,opacity=.12)
 narrow=c.option['media'][0]['option']
 assert [a['nameLocation'] for a in narrow['parallelAxis']]==['end','start']*3
 assert narrow['parallelAxis'][0]['nameTextStyle']['align']=='left'
 assert narrow['parallelAxis'][-1]['nameTextStyle']['align']=='right'
 assert all('splitNumber' not in a and 'min' not in a and 'max' not in a for a in narrow['parallelAxis'])
 for raw,a in zip(d.columns,narrow['parallelAxis']):assert ''.join(a['name'].split())==''.join(raw.split())
 assert all('min' not in a and 'max' not in a for a in axes)
 c=c.customize(theme='journal');assert c.option['dataset']==source
 c.save(tmp_path/'dense.vi');assert vi.open_chart(tmp_path/'dense.vi').option['dataset']==source
 own=vi.Parallel(d,d.columns,opacity=.7,line_width=3,native={'media':[{'query':{'maxWidth':500},'option':{'parallel':{'left':90}}}]})
 assert own.option['series'][0]['lineStyle']['opacity']==.7
 assert own.option['media'][0]['option']['parallel']['left']==90
 own=c.customize(native={'parallelAxis':[{'axisLabel':{'formatter':'OWN','fontSize':15}}]})
 assert own.option['media'][0]['option']['parallelAxis'][0]['axisLabel']['formatter']=='OWN'
 assert own.customize(theme='aurora').option['media'][0]['option']['parallelAxis'][0]['axisLabel']['fontSize']==15

def test_theme_change_resets_axis_glow_and_candles_keep_name_room():
 d=pl.DataFrame({'day':['a','b'],'open':[2.,3.],'close':[3.,2.],'low':[1.,1.],'high':[4.,4.]})
 c=vi.Candles(d,'day').customize(theme='journal')
 assert c.option['xAxis']['nameTextStyle']['textShadowBlur']==0
 assert c.option['grid']['left']==60
 own=vi.Candles(d,'day',native={'grid':{'left':88},'xAxis':{'nameTextStyle':{'textShadowBlur':7}}}).customize(theme='journal')
 assert own.option['grid']['left']==88
 assert own.option['xAxis']['nameTextStyle']['textShadowBlur']==7
