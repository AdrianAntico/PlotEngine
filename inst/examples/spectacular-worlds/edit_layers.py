"""Installed VI: python edit_layers.py NEW_OUTPUT [PREPARED_PROBABILITY_CSV]."""
from pathlib import Path
import sys
import polars as pl
import visualization_intelligence as vi
from worlds import build

source=Path(__file__).parent
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
world=build(source)
path=("Probability mass","Distribution","Where does probability live?")
# Both density and cumulative mass are supplied by the scientific producer.
layer=vi.layer("cumulative",axis=1,name="Cumulative probability",color="#ea580c",
    native={"lineStyle":{"type":"dashed"},"markLine":{"silent":True,
        "data":[{"yAxis":0.5,"name":"50% model mass"}]}})
prepared=pl.read_csv(sys.argv[2]) if len(sys.argv)>2 else None
layered=world.edit_view(path,data=prepared,layers=[layer],secondary_label="Cumulative probability")
assert layered.charts[0] is world.charts[0]
assert layered.charts[1].charts[0].charts[1] is world.charts[1].charts[0].charts[1]
layered.save(out/'layers.vi');layered.export(out/'layers.html')
opened=vi.open_chart(out/'layers.vi')
removed=opened.edit_view(path,layers=[],secondary_label=None)
removed.save(out/'removed.vi');removed.export(out/'removed.html')
print(out/'layers.html')
