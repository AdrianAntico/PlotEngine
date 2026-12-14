"""Bind the annotated PlotEngine designs to the observations behind each mark."""
from calendar import month_abbr
from statistics import mean

from fieldnotes import VIEWS, annotated, history
from power import power
from showcase_data import epicenters


def bind(view, key, rows):
    builders = {fn.__name__: fn for fn in VIEWS}
    plot = {"power": power, "epicenters": epicenters}.get(key, lambda: annotated(builders[key]))()
    option = plot.option
    view.update(live=option, width=1040 if plot.width == "100%" else plot.width, height=plot.height)
    series = option["series"]
    points = [s for s in series if s["type"] == "scatter"]
    # The annotations use design coordinates. Never surface those as measurements.
    # Each label is bound to an actual mark, in the same order as the source recipe.
    def labels(s, items):
        s["atlasLabels"] = [text for _, text in zip(s["data"], items, strict=True)]

    def single(s, text):
        s["atlasLabel"] = text

    if key == "climate":
        years = range(1880, 2026)
        months = {(int(r["year"]), int(r["month_number"])): float(r["anomaly_c"]) for r in rows}
        annual = [mean(months[y, m] for m in range(1, 13)) for y in years]
        for i, y in enumerate(years):
            tip = f"{y} · annual mean {annual[i]:+.2f} °C"
            if i >= 9:
                tip += f"\n{y-9}–{y} mean {mean(annual[i-9:i+1]):+.2f} °C"
            single(series[4+i], tip)
        labels(series[150], (series[i+4]["atlasLabel"] for i in range(9, len(years))))
        for m, s in enumerate(points, 1):
            labels(s, (f"{month_abbr[m]} {y} · {months[y,m]:+.2f} °C\nRelative to the 1951–1980 monthly mean" for y in years))
    elif key == "flight":
        for s, airport in zip(points, ["NYC", "EWR", "JFK", "LGA"], strict=True):
            group = sorted((r for r in rows if r["airport"] == airport),
                           key=lambda r: (int(r["hour"]), int(r["month"])))
            labels(s, (f"{airport} · {month_abbr[int(r['month'])]} 2013 · {r['hour']}:00\n"
                       f"{int(r['delayed']):,} of {int(r['departures']):,} late ({int(r['delayed'])/int(r['departures']):.1%})" for r in group))
    elif key == "entry":
        for s, lo, hi in zip(points, [0,1,10,100], [1,10,100,500], strict=True):
            labels(s, (f"{r['utc']} UTC · {r['kt']} kt\n{r['lat']}° latitude · {r['lon']}° longitude"
                       for r in rows if lo <= float(r["kt"]) < hi))
    elif key == "solar":
        for i, r in enumerate(rows):
            single(series[i + 4*(1+i//120)], f"{r['month']} · Sunspot number {r['swpc']}")
    elif key == "ocean":
        tracks = [s for s in series if s["type"] == "lines"]
        for i, s in enumerate(tracks):
            labels(s, (r["segment"]+" UTC" for r in rows
                       if sum(float(r["wind_kt"]) >= cut for cut in (34,64,96,137)) == i))
    elif key == "worlds":
        for s, method in zip(points, [None, "Transit", "Radial Velocity"], strict=True):
            labels(s, (f"{r['planet']} · {r['method']}\n{r['period_days']} days · {r['radius_earth']} Earth radii"
                       for r in rows if (r["method"] if r["method"] in ("Transit","Radial Velocity") else None) == method))
    elif key == "spread":
        rates = {(r["month"], r["series"]): float(r["yield_percent"]) for r in rows}
        for s, m in zip(series[5:], sorted({r["month"] for r in rows}), strict=True):
            a, b = rates[m,"DGS10"], rates[m,"DGS2"]
            single(s, f"{m[:7]} · {round(100*(a-b)):+d} bp\n10 years {a:.2f}% · 2 years {b:.2f}%")
    elif key == "terrain":
        months, keys, _ = history()
        names = {r["series"]: r["maturity"] for r in rows}
        labels(series[0], (f"{months[i][:7]} · {names[keys[j]]} · {rate:.2f}%" for i,j,rate in series[0]["data"]))
    elif key == "carbon":
        for i, year in enumerate(range(1959, 2026)):
            group = [r for r in rows if int(r["year"]) == year]
            avg = mean(float(r["monthly_average"]) for r in group)
            labels(series[i], (f"{month_abbr[int(r['month'])]} {year} · {float(r['monthly_average']):.2f} ppm\n"
                               f"{float(r['monthly_average'])-avg:+.2f} ppm from annual mean" for r in group))
    elif key == "people":
        def children(parent):
            return sorted((r for r in rows if r["parent"] == parent), key=lambda r: -float(r["value"]))
        members = (m for r in children("WLD") for m in children(r["id"]) if float(m["value"])*2.78e-7 >= 1)
        for s, r in zip(points, members, strict=True):
            single(s, f"{r['label']} · {float(r['value']):,.0f} people")
    elif key == "income":
        for s, r in zip(points, sorted(rows, key=lambda r: -float(r["population"])), strict=True):
            single(s, f"{r['country']} · {float(r['life_expectancy']):.2f} years\nGDP per person (PPP) {float(r['gdp_per_capita']):,.0f}")
    elif key == "longevity":
        regions = {k: sorted((r for r in rows if r["region"] == k), key=lambda r: float(r["life_expectancy"]))
                   for k in {r["region"] for r in rows}}
        for s, k in zip(points, sorted(regions, key=lambda k: (mean(float(r["life_expectancy"]) for r in regions[k]), k)), strict=True):
            labels(s, (f"{r['country']} · {float(r['life_expectancy']):.2f} years" for r in regions[k]))
    elif key == "epicenters":
        for s, lo, hi in zip(points, (0,70,300), (70,300,800), strict=True):
            labels(s, (f"{r['place']}\nM {r['mag']} · {r['depth']} km deep · {r['time'][:10]}"
                       for r in rows if lo <= float(r["depth"]) < hi))
    elif key != "power":
        raise ValueError(f"Missing Atlas interaction for {key}")
