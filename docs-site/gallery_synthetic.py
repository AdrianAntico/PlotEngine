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


def sculpture(*series):
    return pe.NativeChart(
        SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(*series)),
        Grid3DParams=pe.Grid3DParams(show=True),
        XAxis3DParams=pe.XAxis3DParams(type="value",splitNumber=4),
        YAxis3DParams=pe.YAxis3DParams(type="value",splitNumber=4),
        ZAxis3DParams=pe.ZAxis3DParams(type="value",splitNumber=4),
        TooltipParams=pe.TooltipParams(show=True,confine=True),
    )


def clouds():
    """Two interlaced torus knots, as noisy samples."""
    rng = random.Random(63)
    series = []
    for label, phase in (("Violet orbit", 0), ("Ice orbit", pi)):
        values = []
        for i in range(690):
            t = i * 2*pi/690
            r = 2.25 + .87*cos(3*t + phase)
            values.append([round(x,3) for x in (r*cos(2*t)+rng.gauss(0,.075),
                r*sin(2*t)+rng.gauss(0,.075), 1.04*sin(3*t+phase)+rng.gauss(0,.095))])
        series.append(pe.SeriesParams(type="scatter3D",name=label,data=values))
    return sculpture(*series)


def paths():
    """Three distinct, ordered paths along a twisting conduit."""
    return sculpture(*(pe.SeriesParams(type="line3D",name=name,
        data=[[round(2.15*cos(t+j*2*pi/3),3),round(2.15*sin(t+j*2*pi/3),3),round(i/27,3)]
              for i in range(170) for t in [i*2*pi/127]])
        for j,name in enumerate(("Aqua","Violet","Mint"))))


def density():
    """Analytical Gaussian profiles with unit-integral weights."""
    from math import sqrt
    rows = [(x, exp(-.5*((x-mu)/sigma)**2)/(sqrt(2*pi)*sigma), group)
            for group,mu,sigma in (("Narrow", -1.8, .56), ("Diffuse", .4, 1.24), ("Shifted",2.25,.75))
            for i in range(221) for x in [-5+i/22]]
    data = pl.DataFrame(rows,schema=["position","density","profile"],orient="row")
    return pe.Distribution(data,x="position",y="density",group="profile")


def branching(kind):
    """Purpose-built hierarchy with changing branch counts and uneven leaf mass."""
    weights = [14,8,12,11,6,9,7,5,12,10,10,5]
    names = ("Optics","Motion","Signal","Matter","Field","Energy")
    rows = []
    for i, name in enumerate(names):
        branches = []
        for j in (2*i,2*i+1):
            leaves = [(f"{j+1}.{k+1}",f"b{j}",f"Cell {j+1}.{k+1}",weights[j]*(k+1)+5*(1+j%3))
                      for k in range(2+j%3)]
            branches.append((f"b{j}",f"s{i}",f"{name} {j%2+1}",sum(r[3] for r in leaves)))
            rows.extend(leaves)
        rows.extend(branches)
        rows.append((f"s{i}","root",name,sum(r[3] for r in branches)))
    rows.append(("root",None,"Atlas",sum(r[3] for r in rows if r[1]=="root")))
    frame = pl.DataFrame(rows,schema=["id","parent","label","value"],orient="row")
    if kind == "tree":
        return pe.Tree(frame,value="value",SeriesParams=pe.SeriesParams(
            layout="radial",initialTreeDepth=-1,symbolSize=7,
            LabelParams=pe.LabelParams(show=False)))
    return {"sunburst":pe.Sunburst,"treemap":pe.Treemap}[kind](
        frame,roots=["root"],label="label")


def search_funnel():
    data = pl.DataFrame({"stage":["Impressions","Visits","Explorations","Trials","Completions"],
                         "count":[24000,14800,9350,6300,3780]})
    return pe.Funnel(data,label="stage",value="count")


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


def manifold():
    """Regular field with two ridges, a basin and an oblique ripple."""
    rows = [(x,y,round(1.06*exp(-((x-1.1)**2+(y-.8)**2)*.9) -
                        .88*exp(-((x+.7)**2+(y+.5)**2)*1.5) +
                        .31*cos(3.1*(x+y))+.23*sin(2.1*(x-2*y)),4))
            for i in range(-18,19) for j in range(-24,25) for x,y in [(j/10,i/10)]]
    return pe.SurfaceViews(pl.DataFrame(rows,schema=["x","y","z"],orient="row"),
                           x="x",y="y",z="z",at_x=0,at_y=0,columns=2)


def mixture():
    rng = random.Random(18)
    rows=[]
    for name, means in (("Amber",(13,3,3)),("Blue",(3,14,4)),("Violet",(4,5,14))):
        for _ in range(220):
            a,b,c=(rng.gammavariate(m,1) for m in means)
            n=a+b+c
            rows.append((a/n,b/n,c/n,name))
    data=pl.DataFrame(rows,schema=["a","b","c","blend"],orient="row")
    return pe.Ternary(data,a="a",b="b",c="c")


def prism():
    """Fiber-like bundles across comparable 0–100 input scales."""
    rng = random.Random(28)
    rows=[]
    for j, name in enumerate(("Cyan","Mint","Violet")):
        for i in range(48):
            values = [max(0,min(100,50+34*cos(.85*k+j*2*pi/3)+rng.gauss(0,5)))
                      for k in range(6)]
            rows.append((f"{j}-{i}",name,*values))
    dims=["Lift","Drag","Glide","Surge","Range","Depth"]
    data=pl.DataFrame(rows,schema=["id","band",*dims],orient="row")
    return pe.Parallel(data,id="id",variables=dims,group="band")


def state_machine():
    states=["Approach","Capture","Verify","Commit","Release","Retire"]
    nodes=pl.DataFrame({"id":states,"label":states,
                        "x":[1,3,5,7,9,11],"y":[3,1,3,1,3,1]})
    links = [(states[i],states[j],v) for i,j,v in
             [(0,1,225),(1,2,182),(2,3,145),(3,4,113),(4,5,81),
              (0,2,35),(1,3,34),(2,1,48),(3,2,40),(4,2,28),(4,3,33),(5,0,15)]]
    return pe.Transitions(nodes,pl.DataFrame(links,schema=["source","target","value"],orient="row"),
                          x="x",y="y",value="value")


def relay():
    nodes=[("origin","SOURCE")] + [(f"relay{i}",f"RELAY {i:02d}") for i in range(1,6)] + [
        (f"out{i}",f"OUTPUT {i:02d}") for i in range(1,10)]
    links=[("origin",f"relay{i}",9+i) for i in range(1,6)]
    links.extend((f"relay{i}",f"out{j}",(i*j)%7+4)
                 for i in range(1,6) for j in range(1,10) if (i+2*j)%5 in (1,3))
    return pe.Scene(pl.DataFrame(nodes,schema=["id","label"],orient="row"),
                    pl.DataFrame(links,schema=["source","target","value"],orient="row"),
                    layout="layered")


def histogram():
    rng=random.Random(41)
    vals=[rng.gauss(-2.1,.62) for _ in range(550)] + [rng.gauss(1.65,1.06) for _ in range(1120)]
    rows=[]
    for i in range(41):
        lo=-4.8+i*.24
        hi=-4.8+(i+1)*.24
        rows.append((lo,hi,sum(lo<=x<hi for x in vals)))
    return pe.Histogram(pl.DataFrame(rows,schema=["lower","upper","count"],orient="row"),
                        lower="lower",upper="upper",count="count",closure="left")


def pictorial():
    bins=[f"{i:02d}" for i in range(1,17)]
    values=[round(9+17*exp(-((i-4)/3.2)**2)+23*exp(-((i-11)/2.6)**2)+4*sin(i*.9))
            for i in range(16)]
    return pe.PictorialBar(pl.DataFrame({"channel":bins,"units":values}),x="channel",y="units",
        SeriesParams=pe.SeriesParams(symbol="rect",symbolSize=["76%",4],symbolMargin=1,
                                     symbolRepeat=True,symbolClip=True))


def signatures():
    dims=["Range","Load","Surge","Speed","Damping","Lift","Noise","Draw"]
    values=[[8,9,3,7,4,6,8,6],[4,5,9,4,8,9,3,8],[6,3,6,9,5,3,9,4]]
    data=pl.DataFrame({"profile":["Vela","Nova","Aurora"],**dict(zip(dims,zip(*values)))})
    return pe.Radar(data,variables=dims,label="profile",bounds={d:[0,10] for d in dims})


DESIGNED = {
    "pictorialbar":pictorial, "radar":signatures, "surfaceviews":manifold, "ternary":mixture, "parallel":prism, "transitions":state_machine,
    "scene":relay, "histogram":histogram, "distribution":density, "tree":lambda:branching("tree"),
    "treemap":lambda:branching("treemap"),"sunburst":lambda:branching("sunburst"),
    "funnel":search_funnel, "bar3d":bars3d, "calendar":calendar, "diagnostics":diagnostics,
    "groupedbars":lambda: grouped(False), "stackedbars":lambda: grouped(True),
    "polarlines":lambda: polar("polarlines"),"polarbars":lambda: polar("polarbars"),
    "polarscatter":lambda: polar("polarscatter"),"matrixheatmap":matrix,
    "effectscatter":effects,"points3d":clouds,"path3d":paths,
    "themeriver":lambda:profiles("themeriver"), "smoothlines":lambda:profiles("smoothlines"),
    "stackedareas":lambda:profiles("stackedareas"), "steplines":lambda:profiles("steplines"),
    "vectors":lambda:arrows(False), "vectors3d":lambda:arrows(True),
}
