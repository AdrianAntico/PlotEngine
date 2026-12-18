"""Refined Gallery-only chart designs; the Atlas keeps its own examples."""

import random

from showcase import BG, BLUE, CORAL, GOLD, ICE, MINT, PURPLE, S, chart, exp, many, mix, pe, pi, ramp, sin, cos
from showcase_data import observations, title


def luminous(top, bottom, color_class=pe.ColorParams):
    return color_class(type="linear", x=0, y=0, x2=0, y2=1,
        ColorStopsParams=many(pe.ColorStopsParams(offset=0, color=top),
                              pe.ColorStopsParams(offset=1, color=bottom)))


def bars():
    x = list(range(1, 20))
    layers = [[round(6 + 23 * (1 + sin(.45*i+j*1.6))*.5 + 27*exp(-((i-12)/3)**2))
               for i in range(len(x))] for j in range(3)]
    series = [S(type="bar", name=name, stack="layers", barWidth="68%",
                data=data, ItemStyleParams=pe.ItemStyleParams(
                    ColorParams=luminous(top, base), borderColor=BG, borderWidth=1,
                    borderRadius=[4, 4, 2, 2], shadowColor=top, shadowBlur=4))
              for name, data, top, base in zip(
                  ("Foundation", "Momentum", "Surge"), layers,
                  ("#6295ff", ICE, "#9bffca"), ("#2f32bb", "#086dbe", "#168778"), strict=True)]
    series.append(S(type="line", name="Total", data=[sum(v) for v in zip(*layers, strict=True)],
        symbol="circle", symbolSize=5, showSymbol=True,
        LineStyleParams=pe.LineStyleParams(color="#d7faff", width=1.65, shadowColor=ICE, shadowBlur=8),
        ItemStyleParams=pe.ItemStyleParams(color="#d7faff"), z=9))
    return chart(series, XAxisParams=pe.XAxisParams(type="category", show=False, data=x),
        YAxisParams=pe.YAxisParams(type="value", show=False),
        GridParams=pe.GridParams(top=20, bottom=20, left=15, right=15))


def pie():
    sectors=[]
    for i in range(28):
        angle=2*pi*i/28
        c=ramp([MINT,ICE,BLUE,PURPLE,CORAL,GOLD,MINT],i/28)
        sectors.append(pe.DataParams(name=str(i),value=8+3.5*sin(angle*3+.8)+2.1*cos(angle*5),
                                     ItemStyleParams=pe.ItemStyleParams(
                                         ColorParams=luminous(mix(c, "#f1fbff", .27), mix(c, BG, .36)),
                                         borderRadius=3, shadowColor=c, shadowBlur=7)))
    center = [pe.DataParams(name="Inner ring", value=1,
                            ItemStyleParams=pe.ItemStyleParams(color="#365078"))]
    return chart([S(type="pie",roseType="area",radius=["25%","92%"],padAngle=1.8,
                    DataParams=many(*sectors),LabelParams=pe.LabelParams(show=False)),
        S(type="pie", radius=["19%", "19.8%"], silent=True, TooltipParams=pe.TooltipParams(show=False),
          DataParams=many(*center), LabelParams=pe.LabelParams(show=False))])


def candles():
    rng = random.Random(71)
    data = []
    for i in range(43):
        a = 22+.95*i+10*sin(i*.39)+rng.uniform(-3,3)
        b = a+rng.uniform(-10,12)
        data.append([a,b,min(a,b)-rng.uniform(1,8),max(a,b)+rng.uniform(1,8)])
    mean = [None] * 6 + [round(sum(row[1] for row in data[i-6:i+1])/7, 2)
                         for i in range(6, len(data))]
    series = [
        S(type="candlestick", name="Synthetic OHLC", data=data, barWidth="61%",
          ItemStyleParams=pe.ItemStyleParams(ColorParams=luminous("#86ffda", "#17978d"),
              Color0Params=luminous("#ff90bc", "#a22471", pe.Color0Params), borderColor="#7affd2", borderColor0="#ff6da7"),
          z=5),
        S(type="line", name="7-session mean close", data=mean, showSymbol=False,
          LineStyleParams=pe.LineStyleParams(color="#7faeff", width=2.1, shadowColor="#6260ff", shadowBlur=8),
          AreaStyleParams=pe.AreaStyleParams(ColorParams=luminous("#5678ef49", "#1516470a")), z=2),
    ]
    rule = pe.SplitLineParams(show=True, LineStyleParams=pe.LineStyleParams(color="#233453", type="dashed"))
    return chart(series, XAxisParams=pe.XAxisParams(type="category",show=False,data=list(range(1,len(data)+1))),
        YAxisParams=pe.YAxisParams(type="value", scale=True, splitNumber=4, SplitLineParams=rule,
            AxisLabelParams=pe.AxisLabelParams(show=False), AxisTickParams=pe.AxisTickParams(show=False),
            AxisLineParams=pe.AxisLineParams(show=False)),
        GridParams=pe.GridParams(top=19,bottom=17,left=15,right=15))


def planets():
    rows = observations("exoplanets")
    methods = [
        ("Other methods", PURPLE, .78),
        ("Radial Velocity", "#ffba89", .86),
        ("Transit", ICE, .42),
    ]
    series = []
    for method, color, opacity in methods:
        points = [dict(name=r["planet"], value=[float(r["period_days"]), float(r["radius_earth"])])
                  for r in rows
                  if (r["method"] if r["method"] in ("Transit", "Radial Velocity")
                      else "Other methods") == method]
        series.append(S(type="scatter", name=method, data=points, symbolSize=3.7 if method=="Transit" else 5.5,
            ItemStyleParams=pe.ItemStyleParams(color=color, opacity=opacity,
                shadowColor=color, shadowBlur=4 if method!="Transit" else 0)))
    axes = dict(type="log", AxisTickParams=pe.AxisTickParams(show=False),
        AxisLabelParams=pe.AxisLabelParams(color="#a4bee8", fontSize=10, hideOverlap=True),
        SplitLineParams=pe.SplitLineParams(show=True, LineStyleParams=pe.LineStyleParams(color="#1b2c52", type="dashed")))
    return chart(series, height=310, GridParams=pe.GridParams(left=40, right=27, top=82, bottom=56),
        XAxisParams=pe.XAxisParams(**axes,min=.1,max=1e9),
        YAxisParams=pe.YAxisParams(**axes,min=.1,max=100),
        GraphicParams=pe.ComponentsParams(
            pe.GraphicParams(type="text", left="center", bottom=12, silent=True, StyleParams=pe.StyleParams(
                text="ORBITAL PERIOD  /  DAYS", fill="#a8c0ec", font="10px sans-serif")),
            pe.GraphicParams(type="text", right=28, top=94, silent=True, StyleParams=pe.StyleParams(
                text="PLANET RADIUS\nEARTH RADII", fill="#a8c0ec", font="10px sans-serif", lineHeight=15))),
        TitleParams=title("Distant worlds", f"{len(rows):,} worlds  /  NASA Exoplanet Archive"),
        )


def yields():
    rows = observations("yields")
    months = sorted({r["month"] for r in rows})
    terms = dict((r["series"], r["maturity"]) for r in rows)
    highlighted = {"DGS2": "#75e5ff", "DGS10": "#ffc581"}
    values = {}
    for row in rows:
        if row["yield_percent"]:
            values[(row["series"], row["month"])] = float(row["yield_percent"])
    series = []
    for key in sorted(terms, key=lambda key: key in highlighted):
        focus = key in highlighted
        color = highlighted.get(key, "#7588c0")
        series.append(S(type="line", name=terms[key], data=[values.get((key,m)) for m in months],
            showSymbol=False, z=6 if focus else 1,
            LineStyleParams=pe.LineStyleParams(color=color, width=2.6 if focus else .85,
                opacity=1 if focus else .31, shadowColor=color, shadowBlur=8 if focus else 0),
            ItemStyleParams=pe.ItemStyleParams(color=color),
            **({"AreaStyleParams": pe.AreaStyleParams(ColorParams=luminous("#28aeef32", "#233f8006"))}
               if key=="DGS2" else {})))
    marks = pe.ComponentsParams(*[
        pe.GraphicParams(type="text", bottom=12, left=48+92*i, silent=True, StyleParams=pe.StyleParams(
            text=label, fill=color, font="bold 11px sans-serif"))
        for i, (label, color) in enumerate([("2-YEAR", highlighted["DGS2"]),
                                         ("10-YEAR", highlighted["DGS10"]),
                                         ("OTHER TERMS", "#9aadd9")])
    ])
    return chart(series, height=310, GridParams=pe.GridParams(left=43,right=22,top=77,bottom=54),
        XAxisParams=pe.XAxisParams(type="category", boundaryGap=False, data=months,
            AxisLabelParams=pe.AxisLabelParams(color="#a4bee8", fontSize=10, hideOverlap=True, interval=119),
            AxisTickParams=pe.AxisTickParams(show=False)),
        YAxisParams=pe.YAxisParams(type="value", min=0,
            AxisLabelParams=pe.AxisLabelParams(color="#a4bee8", fontSize=10, formatter="{value}%"),
            SplitLineParams=pe.SplitLineParams(show=True, LineStyleParams=pe.LineStyleParams(color="#203253", type="dashed"))),
        GraphicParams=marks,
        TitleParams=title("Treasury yields", f"{len(terms)} maturities   /   {months[0][:4]}–{months[-1][:4]}   /   FRED"))
