"""Public linked views on supplied display fixtures; no fitted relationship."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
data = pl.read_csv(Path(__file__).parent / 'signals.csv')
line = vi.Lines(
    data=data,
    x='step',
    y='alpha',
    keys='step',
    selection_group='supplied-step',
    theme='nocturne',
    TitleParams=vi.TitleParams(text='Select a supplied observation'),
)
relationship = vi.Points(
    data=data,
    x='beta',
    y='alpha',
    keys='step',
    selection_group='supplied-step',
    theme='nocturne',
    TitleParams=vi.TitleParams(text='Same identity, another supplied view'),
)
experience = vi.Display(
    line,
    relationship,
    columns=2,
)
experience.save(out / 'linked.vi')
restored = vi.open_chart(out / 'linked.vi')
restored.export(out / 'linked.html')
edited = restored.edit_view(
    view=0,
    series='alpha',
    line_width=4,
)
edited.save(out / 'linked-edited.vi')
edited.export(out / 'linked-edited.html')
assert all(chart.data().equals(data) for chart in edited.charts)
print('Linked retained create/save/reopen/named edit: tables exact. Browser selection is a separate action.')
