"""Supplied states with linked interval glyphs: intervals.py INPUT_CSV NEW_OUTPUT."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi
d=pl.read_csv(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=False)
mapping=dict(keys='id',selection_group='supplied-entities')
def evolve(chart):return chart.evolve(d,time='time',keys='id',scenario='scenario',playback_group='supplied-states',interval=700)
allocation=evolve(vi.Bars(d.head(3),'id','cost',TitleParams=vi.TitleParams(text='Supplied allocation'),**mapping))
uncertainty=evolve(vi.Forest(d.head(3),'id','outcome','lower','upper',TitleParams=vi.TitleParams(text='Supplied bounds; not estimated'),tooltip_fields=['id','lower','outcome','upper'],**mapping))
experience=vi.Display(allocation,uncertainty)
experience.save(out/'original.vi')
reopened=vi.open_chart(out/'original.vi').customize(font_size=14).evolve(interval=250)
reopened.save(out/'edited.vi');vi.open_chart(out/'edited.vi').export(out/'intervals.html')
