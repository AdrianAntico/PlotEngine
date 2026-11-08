"""Run with installed VI: python worlds.py NEW_OUTPUT. No producer runtime needed."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

def build(source):
    phase=pl.read_csv(source/'phase.csv',schema_overrides={'frequency':pl.String})
    signal=pl.read_csv(source/'signal.csv')
    probability=pl.read_csv(source/'probability.csv')
    intervals=pl.read_csv(source/'interval.csv')
    first=phase.head(3)
    phase_world=vi.World(phase,
        vi.Points(first,'real','imag',group='frequency',TitleParams=vi.TitleParams(text='A shift becomes rotation'),x_label='Real coefficient',y_label='Imaginary coefficient',xlim=[-1.2,1.2],ylim=[-1.2,1.2],symbol_size=16,
            native={'animation':False,'grid':{'containLabel':False,'outerBoundsMode':'none','left':65,'top':110,'width':280,'height':280},'media':[{'query':{'maxWidth':440},'option':{'grid':{'width':210,'height':210}}}]}),
        vi.Bars(first,'frequency',['real','imag'],TitleParams=vi.TitleParams(text='Same coefficients, Cartesian components'),legend='bottom',native={'animation':False}),
        time='shift',scenario='direction',keys='frequency',playback_group='fourier-shift',interval=650,height=480,
        caption='MathI DFT of supplied impulses; shift is NOT elapsed time',description='Actual MathematicalIntelligence FFT outputs; confidence not established.')
    signal_player=vi.Bars(signal.head(32),'sample','amplitude',TitleParams=vi.TitleParams(text='The supplied circularly shifted impulse'),x_label='Sample index',y_label='Amplitude',native={'animation':False}).evolve(signal,time='shift',scenario='direction',keys='sample',playback_group='fourier-shift',interval=650)
    fourier=vi.Tabs(phase_world,signal_player,titles=['Coefficients','Supplied signal'],height=520,label='Fourier shift explanation')
    first=probability.head(99)
    probability_world=vi.World(probability,
        vi.Lines(first,'quantile','density',TitleParams=vi.TitleParams(text='Where does probability live?'),x_label='Value',y_label='Density',native={'animation':False}),
        vi.Lines(first,'quantile','cumulative',TitleParams=vi.TitleParams(text='Same law, cumulative mass'),x_label='Value',y_label='Cumulative probability',ylim=[0,1],native={'animation':False}),
        time='location',scenario='spread',keys='level',playback_group='normal-law',interval=650,height=480,
        caption='Assumed normal laws; location is NOT time; no fitted prediction',description='ProbabilityEngine public quantile, pdf and cdf outputs.')
    band=vi.Forest(intervals.head(1),'band','median','lower','upper',TitleParams=vi.TitleParams(text='Central 95% distribution mass, NOT confidence'),reference=0,native={'animation':False}).evolve(intervals,time='location',scenario='spread',keys='band',playback_group='normal-law',interval=650)
    laws=vi.Tabs(probability_world,band,titles=['Distribution','Mass interval'],height=520,label='Assumed probability laws')
    return vi.Tabs(fourier,laws,titles=['Fourier shift','Probability mass'],height=560,label='Living mathematical explanations')

if __name__=='__main__':
    out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
    world=build(Path(__file__).parent)
    world.save(out/'worlds.vi');world.export(out/'worlds.html')
    reopened=vi.open_chart(out/'worlds.vi')
    edited=reopened.edit_view(('Fourier shift','Coefficients','A shift becomes rotation'),title='Edited phase view; same supplied coefficients')
    edited.save(out/'edited.vi');edited.export(out/'edited.html')
    assert edited.charts[1] is reopened.charts[1]
    print(out/'worlds.html')
