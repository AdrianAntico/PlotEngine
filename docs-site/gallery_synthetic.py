"""Deterministic illustrative data for the dark design shelf, never measurements."""

import datetime as dt
from math import cos, exp, pi, sin
import random

import plotengine as pe
import polars as pl


def bars3d():
    x, y, z = zip(*[(x,y,round(3+15*exp(-((x-2)**2+(y-3)**2)/7) +
          12*exp(-((x-7)**2+(y-1)**2)/5)+2*cos(x-y), 2)) for y in range(6) for x in range(10)])
    return pe.Bar3D(pl.DataFrame({"x":x,"y":y,"z":z}), x="x", y="y", z="z")


def calendar():
    days = [dt.date(2025,1,1)+dt.timedelta(days=i) for i in range(365)]
    rng=random.Random(54)
    values=[max(0,round(32+17*sin(i*.046)+14*sin(i*.19)+
              11*cos(i*.36)+12*rng.random()-(18 if day.weekday()>4 else 0)))
            for i,day in enumerate(days)]
    return pe.Calendar(pl.DataFrame({"day":days,"activity":values}), date="day", value="activity")


def diagnostics():
    rng=random.Random(82)
    x=[i/1.1 for i in range(120)]
    y=[round(rng.gauss(.35*sin(i/16), .34+i/88), 3) for i in range(120)]
    return pe.Diagnostics(pl.DataFrame({"fitted":x,"residual":y}), x="fitted", y="residual")


def grouped(stacked):
    months="Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()
    labels=["Baseline","Channel A","Channel B"]
    data=pl.DataFrame({"month":months*3,
        "scenario":[v for v in labels for _ in months],
        "amount":[round(19+7*j+9*sin(i*.56-j)+13*exp(-((i-8+j)/3)**2))
                 for j in range(3) for i in range(12)]})
    return pe.Bars(data, x="month", y="amount", group="scenario",
                   **({"stacked":True} if stacked else {"barGap":"9%"}))


def polar(kind):
    rng=random.Random(6)
    step=5 if kind=="polarscatter" else 15
    angles=list(range(0,360,step))
    data=pl.DataFrame({"angle":angles,"radius":[round(
        3+1.21*sin(a*pi/45)+.78*cos(a*pi/65)+.5*rng.random(),2) for a in angles]})
    return {"polarscatter":pe.PolarScatter,"polarbars":pe.PolarBars,"polarlines":pe.PolarLines}[kind](
        data, angle="angle", radius="radius")


def matrix():
    x,y,z=zip(*[(f"C{c+1:02d}",f"S{r+1:02d}",
        round(2*sin(c*.49-r*.65)+cos(c*r*.095)+1.7*exp(-((c-r)/2.2)**2),3))
        for r in range(9) for c in range(14)])
    return pe.MatrixHeatmap(pl.DataFrame({"column":x,"row":y,"value":z}),
                            x="column", y="row", value="value")


def effects():
    rng=random.Random(29)
    x,y=zip(*[(round(cx+rng.gauss(0,.42),3),round(cy+rng.gauss(0,.38),3))
              for cx,cy in [(1,1.7),(2.4,3.4),(3.9,1.4),(5.2,4.6),(7,3.1)]
              for _ in range(9)])
    return pe.EffectScatter(pl.DataFrame({"x":x,"y":y}), x="x", y="y",
        SeriesParams=pe.SeriesParams(RippleEffectParams=pe.RippleEffectParams(scale=2.1,period=4)))


def clouds():
    rng=random.Random(63)
    x,y,z=zip(*[(r*cos(a),r*sin(a),.78*cos(2*a)+rng.gauss(0,.32))
                for r,a in [(2.3+rng.gauss(0,.35),i*2*pi/310) for i in range(310)]])
    return pe.Points3D(pl.DataFrame({"x":x,"y":y,"z":z}), x="x", y="y", z="z")


def paths():
    x,y,z,step,lane = zip(*[(2.4*cos(a+j*.7),2.4*sin(a+j*.7),i/18+j*.41,i,f"Lane {j+1}")
        for j in range(3) for i in range(73) for a in [i*pi/31]])
    return pe.Path3D(pl.DataFrame({"x":x,"y":y,"z":z,"step":step,"lane":lane}),
                     x="x", y="y", z="z", path="lane", order="step")


def profiles(mode):
    n = 36 if mode=="themeriver" else 20
    rows=[]
    for name, j in [("Cyan",0),("Violet",1),("Mint",2)]:
        for i in range(n):
            signal=12+4*j+4*cos(i*.28-j)+6*sin(i*.38-j*.6)+18*exp(-((i-9-4*j)/5)**2)
            step=8+5*j+3*(i//(3+j))+2*cos((i//(3+j))*2-j)
            rows.append((i+1,round(step if mode=="steplines" else signal,1),name))
    df=pl.DataFrame(rows,schema=["index","amount","group"],orient="row")
    if mode=="themeriver":
        return pe.ThemeRiver(df,x="index",value="amount",group="group")
    if mode=="stackedareas":
        return pe.Areas(df,x="index",y="amount",group="group",stacked=True)
    return pe.Lines(df,x="index",y="amount",group="group",
                    **({"step":"end"} if mode=="steplines" else {"smooth":.28}))


def arrows(spatial):
    if spatial:
        x,y,z,u,v,w=zip(*[(1.6*cos(a),1.6*sin(a),h,
                           1.6*cos(a)-.85*sin(a),1.6*sin(a)+.85*cos(a),h+.55)
                          for h in (0.0,1.0,2.0) for a in [i*pi/4+h/3 for i in range(8)]])
        frame=pl.DataFrame({"x":x,"y":y,"z":z,"u":u,"v":v,"w":w})
        return pe.Vectors3D(frame,x="x",y="y",z="z",xend="u",yend="v",zend="w")
    x,y,u,v=zip(*[(i,j,i-.82*j/(2+abs(i)+abs(j)),j+.82*i/(2+abs(i)+abs(j)))
                  for i in range(-4,5) for j in range(-3,4) if i or j])
    return pe.Vectors(pl.DataFrame({"x":x,"y":y,"u":u,"v":v}),x="x",y="y",xend="u",yend="v")


DESIGNED = {
    "bar3d":bars3d, "calendar":calendar, "diagnostics":diagnostics,
    "groupedbars":lambda: grouped(False), "stackedbars":lambda: grouped(True),
    "polarlines":lambda: polar("polarlines"),"polarbars":lambda: polar("polarbars"),
    "polarscatter":lambda: polar("polarscatter"),"matrixheatmap":matrix,
    "effectscatter":effects,"points3d":clouds,"path3d":paths,
    "themeriver":lambda:profiles("themeriver"), "smoothlines":lambda:profiles("smoothlines"),
    "stackedareas":lambda:profiles("stackedareas"), "steplines":lambda:profiles("steplines"),
    "vectors":lambda:arrows(False), "vectors3d":lambda:arrows(True),
}
