"""Native supplied-state notes, linked identities and reversible explanation."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

def build(source):
 d=pl.read_csv(Path(source)/'phase.csv',schema_overrides={'frequency':pl.String})
 d=d.with_columns(pl.lit('Follow the supplied coefficient').alias('chapter'),
     pl.format('Frequency {}: supplied complex coefficient',pl.col('frequency')).alias('note'))
 # Omit only the authored cue at one supplied state, not the scientific rows.
 d=d.with_columns(pl.when(pl.col('shift')==8).then(None).otherwise(pl.col('real')).alias('note_x'),
     pl.when(pl.col('shift')==8).then(None).otherwise(pl.col('imag')).alias('note_y'),
     pl.when(pl.col('shift')==8).then(None).otherwise(pl.col('note')).alias('note'))
 native=dict(animation=True,animationDurationUpdate=400,grid=dict(left=65,top=140,width=260,height=260,containLabel=False,outerBoundsMode='none'),
     media=[dict(query=dict(maxWidth=440),option=dict(grid=dict(width=210,height=210,containLabel=False,outerBoundsMode='none')))])
 phase=vi.World(d,vi.Points(d.head(3),'real','imag',group='frequency',TitleParams=vi.TitleParams(text='An exact supplied coefficient'),legend='bottom',
     xlim=[-1.2,1.2],ylim=[-1.2,1.2],native=native),time='shift',scenario='direction',keys='frequency',columns=1,
     playback_group='supplied-fft-callout',selection_group='supplied-frequency',height=700,interval=850,
     guide={'heading':'chapter','point':['note_x','note_y','note']},caption='MathI FFT. Shift is NOT time; confidence not established.')
 components=vi.World(d,vi.Bars(d.head(3),'frequency',['real','imag'],TitleParams=vi.TitleParams(text='The same supplied components'),legend='bottom'),
     time='shift',scenario='direction',keys='frequency',columns=1,playback_group='supplied-fft-callout',selection_group='supplied-frequency',
     height=700,interval=850,guide={'heading':'chapter'},caption='Exact same supplied coefficients; no reconstruction or estimation.')
 return vi.Display(phase,components,columns=2,titles=['Complex plane','Components'],height=700)

if __name__=='__main__':
 out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False);w=build(Path(__file__).parent)
 w.save(out/'callouts.vi');w.export(out/'callouts.html');print(out/'callouts.html')
