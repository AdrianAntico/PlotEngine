from pathlib import Path
import sys
import polars as pl
import plotengine as vi

out = Path(sys.argv[1] if len(sys.argv) > 1 else "spectacular-output")
out.mkdir(exist_ok=False)
inputs = Path(__file__).parent
sales = pl.read_csv(inputs / "sales.csv")
units = pl.read_csv(inputs / "points.csv")
matrix = pl.read_csv(inputs / "matrix.csv")
signal = pl.read_csv(inputs / "signal.csv")
states = pl.read_csv(inputs / "supplied-probability.csv")

for theme in vi.designs().inspect():
    revenue = vi.Bars(
        data=sales,
        x="month",
        y="revenue",
        layers=[
            vi.layer(
                y="plan",
                name="Plan",
                line_type="dashed",
                line_width=2,
            ),
        ],
        theme=theme,
        TitleParams=vi.TitleParams(text="Revenue and supplied plan"),
        y_label="Revenue",
        height=350,
    )
    area = vi.Areas(
        data=signal,
        x="sample",
        y="response",
        theme=theme,
        TitleParams=vi.TitleParams(text="A closer view of the signal"),
        y_label="Supplied response",
        height=350,
    )
    points = vi.Points(
        data=units,
        x="cost",
        y="value",
        keys="unit",
        selection_group="units",
        symbol_size=12,
        theme=theme,
        TitleParams=vi.TitleParams(text="Trade-offs across supplied units"),
        x_label="Cost",
        y_label="Value",
        height=350,
    )
    heatmap = vi.Heatmap(
        dt=matrix,
        XVar="quarter",
        YVar="channel",
        ZVar="intensity",
        theme=theme,
        TitleParams=vi.TitleParams(text="Supplied channel intensity"),
        height=350,
    )
    dashboard = vi.Display(
        area,
        revenue,
        points,
        heatmap,
        columns=2,
        titles=["Signal", "Performance", "Trade-offs", "Intensity"],
    )
    density = vi.Areas(
        data=states,
        x="quantile",
        y="density",
        theme=theme,
        TitleParams=vi.TitleParams(text="Assumed normal density"),
        x_label="Supplied quantile",
        y_label="Density",
        height=350,
    )
    mass = vi.Lines(
        data=states,
        x="quantile",
        y="cumulative",
        theme=theme,
        TitleParams=vi.TitleParams(text="Distribution mass, not confidence"),
        x_label="Supplied quantile",
        y_label="Cumulative mass",
        height=350,
    )
    world = vi.World(
        states,
        density,
        mass,
        time="location",
        keys="level",
        scenario="spread",
        index=1,
        interval=800,
        titles=["Density", "Cumulative mass"],
    )
    experience = vi.Tabs(
        dashboard,
        world,
        titles=["Analytical overview", "Scientific exploration"],
    )
    experience.save(out / f"{theme}-experience.vi")
    experience.export(out / f"{theme}-experience.html")

print(out.resolve())
