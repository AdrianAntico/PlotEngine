"""Render the README's synthetic illustrations with the installed PlotEngine.

Run python docs-site/showcase.py from a checkout with PlotEngine and Playwright
installed and Chromium available (playwright install chromium). The browser
captures the actual exported figures at 2x resolution, without the page frame.
"""
import math
from pathlib import Path
import random
import tempfile

import plotengine as pe


def sync_playwright():
    # Chart authorship and documentation builds need no browser.
    from playwright.sync_api import sync_playwright as launch
    return launch()


OUT = Path(__file__).resolve().parent / "docs/images/showcase"
BG = "#071127"
BLUE, ICE, MINT, PURPLE, CORAL, GOLD = (
    "#3986ff", "#64e5ff", "#34f3c0", "#a07aff", "#ff5889", "#ffb969")
sin, cos, exp, pi = math.sin, math.cos, math.exp, math.pi


def mix(a, b, t):
    return "#" + "".join(f"{round(int(a[i:i+2],16)*(1-t)+int(b[i:i+2],16)*t):02x}"
                         for i in (1, 3, 5))


def ramp(colors, t):
    f = min(1, max(0, t)) * (len(colors)-1)
    i = min(int(f), len(colors)-2)
    return mix(colors[i], colors[i+1], f-i)


def chart(series, **options):
    return pe.NativeChart(backgroundColor=BG, animation=False, LegendParams=pe.LegendParams(show=False), height=options.pop("height",240),
                          ToolboxParams=pe.ToolboxParams(show=False),
                          SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(*series)), **options)


def xy(series, xmax, ymax, pad=24, **options):
    return chart(series, XAxisParams=pe.XAxisParams(type="value", show=False, min=0, max=xmax),
                 YAxisParams=pe.YAxisParams(type="value", show=False, min=0, max=ymax),
                 GridParams=pe.GridParams(top=pad, bottom=pad, left=pad, right=pad), **options)


def curve(data, color, width, opacity=1, glow=0):
    return pe.SeriesParams(type="line", data=data, showSymbol=False,
             LineStyleParams=pe.LineStyleParams(color=color, width=width, opacity=opacity,
                                                shadowBlur=glow, shadowColor=color))


def hero():
    # An interference pattern. Each line is a sampled function of x and phase.
    rng = random.Random(31)
    series = [pe.SeriesParams(type="scatter", data=[[rng.uniform(0,100), rng.uniform(0,100)] for _ in range(340)],
                symbolSize=1.4, ItemStyleParams=pe.ItemStyleParams(color=ICE, opacity=.32))]
    for j in range(65):
        t = j/64
        data = []
        for i in range(321):
            x = i/3.2
            envelope = exp(-((x-76)/28)**2)
            y = 12 + 36/(1+exp(-(x-51)/6)) + 3*sin(x*.15+3*t)
            y += .88*envelope*(33*sin(.171*x-5*t+1.7)+16*cos(.25*x-2*t)+18*t)
            data.append([x,y])
        c = ramp([PURPLE, "#4d49fc", "#146aff", ICE, "#e4fcff"],t)
        series.append(curve(data,c,1.1 if j%8 else 2,.68 if j%8 else 1,0 if j%8 else 9))
    return xy(series,100,100,0,height=340,
              TitleParams=pe.TitleParams(text="PlotEngine",subtext="Interactive charts for R and Python",
                left=43,top=84,itemGap=7,TextStyleParams=pe.TextStyleParams(
                    fontSize=76,fontWeight=750,color="#f4fbff",fontFamily="Arial"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=21,color="#a8dcff",fontFamily="Arial")))


def lines():
    series = []
    for i in range(6):
        values = [[x, 37+17*sin(x*.09-i*.73)+9*sin(x*.18+i*.45)+.22*x] for x in range(101)]
        series.append(curve(values,[PURPLE,"#6774ff",BLUE,ICE,MINT,"#e7fcff"][i],3.2,1,7))
    return xy(series,100,94)


def bars():
    series = []
    for j,c in enumerate([BLUE,ICE,MINT]):
        series.append(pe.SeriesParams(type="bar", stack="layers", barWidth=15,
                        data=[round(6+23*(1+sin(.45*i+j*1.6))*.5+27*exp(-((i-12)/3)**2)) for i in range(19)],
                        ItemStyleParams=pe.ItemStyleParams(color=c,borderColor=BG,borderWidth=1)))
    return chart(series, XAxisParams=pe.XAxisParams(type="category",show=False,data=list(range(19))),
                 YAxisParams=pe.YAxisParams(type="value",show=False),
                 GridParams=pe.GridParams(top=12,bottom=24,left=20,right=20))


def points():
    rng=random.Random(27)
    series=[]
    for j,c in enumerate([ICE, PURPLE, CORAL]):
        values=[]
        for i in range(430):
            t=rng.uniform(0,6.3)
            r=rng.gauss(4+5.1*t,1.6)
            a=t+j*2*pi/3
            values.append([50+1.22*r*cos(a),33+r*.84*sin(a)])
        series.append(pe.SeriesParams(type="scatter",data=values,symbolSize=5.7,
                        ItemStyleParams=pe.ItemStyleParams(color=c,opacity=.92)))
    return xy(series,100,66,16)


def heatmap():
    data=[[x,y,sin(.46*x+.63*y)+cos(.64*x-.48*y)+.4*cos(x*y)]
          for x in range(26) for y in range(14)]
    return chart([pe.SeriesParams(type="heatmap",data=data,ItemStyleParams=pe.ItemStyleParams(borderColor=BG,borderWidth=2))],
        XAxisParams=pe.XAxisParams(type="category",show=False,data=list(range(26))),
        YAxisParams=pe.YAxisParams(type="category",show=False,data=list(range(14))),
        GridParams=pe.GridParams(top=20,bottom=20,left=20,right=20),
        VisualMapParams=pe.VisualMapParams(show=False,min=-2.4,max=2.4,
            InRangeParams=pe.InRangeParams(color=["#152553","#3431a4","#843dea","#ff5b9c","#ffcb78"])))


def pie():
    sectors=[]
    for i in range(28):
        angle=2*pi*i/28
        c=ramp([MINT,ICE,BLUE,PURPLE,CORAL,GOLD,MINT],i/28)
        sectors.append(pe.DataParams(name=str(i),value=8+3.5*sin(angle*3+.8)+2.1*cos(angle*5),
                                     ItemStyleParams=pe.ItemStyleParams(color=c)))
    return chart([pe.SeriesParams(type="pie",roseType="area",radius=["21%","89%"],padAngle=1.6,
                    DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(*sectors)),LabelParams=pe.LabelParams(show=False))])


def sankey():
    names="ABCDEFGH"
    colors=[ICE,BLUE,PURPLE,MINT,"#6365ff",CORAL,ICE,GOLD]
    nodes=[pe.DataParams(name=n,ItemStyleParams=pe.ItemStyleParams(color=c)) for n,c in zip(names,colors)]
    flows=["AD6","AE3","BD1","BE5","BF2","CE2","CF4","DG5","DH2","EG7","EH3","FG1","FH5"]
    links=[pe.LinksParams(source=a,target=b,value=int(n)) for a,b,n in flows]
    return chart([pe.SeriesParams(type="sankey",left=24,right=24,top=24,bottom=24,nodeWidth=10,nodeGap=18,
                    DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(*nodes)),LinksParams=pe.LinksParams(ComponentsParams=pe.ComponentsParams(*links)),
                    LineStyleParams=pe.LineStyleParams(color="gradient",opacity=.78,curveness=.55),
                    LabelParams=pe.LabelParams(show=False))])


def network():
    rng=random.Random(21)
    nodes,links=[],[]
    for j,(x,y,c) in enumerate([(0,1,ICE),(1,0,PURPLE),(1.85,1,CORAL),(3,.25,MINT)]):
        for i in range(30):
            a=rng.random()*2*pi
            r=rng.uniform(.22,.85) if i else 0
            name=str(30*j+i)
            nodes.append(pe.DataParams(name=name,x=x+r*cos(a),y=y+r*sin(a),
                symbolSize=22 if i==0 else rng.uniform(3,11),
                ItemStyleParams=pe.ItemStyleParams(color=c,shadowBlur=10,shadowColor=c)))
            if i:
                for k in {0,rng.randrange(i)}:
                    links.append(pe.LinksParams(source=str(30*j+k),target=name))
            if j and i%4==0:
                links.append(pe.LinksParams(source=str(30*(j-1)+i),target=name))
    return chart([pe.SeriesParams(type="graph",layout="none",left=28,right=28,top=30,bottom=30,
                    DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(*nodes)),LinksParams=pe.LinksParams(ComponentsParams=pe.ComponentsParams(*links)),
                    LineStyleParams=pe.LineStyleParams(color="source",opacity=.57,width=1.3))])


def candles():
    rng=random.Random(71)
    data=[]
    for i in range(43):
        a=22+.95*i+10*sin(i*.39)+rng.uniform(-3,3)
        b=a+rng.uniform(-10,12)
        data.append([a,b,min(a,b)-rng.uniform(1,8),max(a,b)+rng.uniform(1,8)])
    return chart([pe.SeriesParams(type="candlestick",data=data,
        ItemStyleParams=pe.ItemStyleParams(color=MINT,color0=CORAL,borderColor=MINT,borderColor0=CORAL))],
        XAxisParams=pe.XAxisParams(type="category",show=False,data=list(range(len(data)))),
        YAxisParams=pe.YAxisParams(type="value",show=False,scale=True),
        GridParams=pe.GridParams(top=24,bottom=24,left=16,right=16))


def surface3d():
    data=[]
    for j in range(51):
        for i in range(51):
            x,y=(i-25)/11,(j-25)/11
            data.append([x,y,cos(4*(x*x+y*y)**.5)*exp(-.41*(x*x+y*y))])
    return chart([pe.SeriesParams(type="surface",data=data,shading="color",
                     WireframeParams=pe.WireframeParams(show=True,LineStyleParams=pe.LineStyleParams(width=.6,color="#081538")))],
        XAxis3DParams=pe.XAxis3DParams(type="value",show=False),
        YAxis3DParams=pe.YAxis3DParams(type="value",show=False),
        ZAxis3DParams=pe.ZAxis3DParams(type="value",show=False),
        Grid3DParams=pe.Grid3DParams(show=False,boxWidth=128,boxDepth=128,boxHeight=92,
            ViewControlParams=pe.ViewControlParams(alpha=26,beta=32,distance=146)),
        VisualMapParams=pe.VisualMapParams(show=False,dimension=2,min=-.8,max=1,
            InRangeParams=pe.InRangeParams(color=["#6932fb", "#2072ff", "#603dfa", ICE, MINT, "#e4ffbc"])))


FIGURES = [hero, lines, bars, points, heatmap, pie, sankey, network, candles, surface3d]

def render():
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--enable-unsafe-swiftshader"])
        for build in FIGURES:
            name = build.__name__
            width, height = (1080, 308) if build is hero else (416, 240)
            folder = Path(tmp) / name
            pe.Export(build(), folder)
            page = browser.new_page(viewport={"width": width+40, "height": height+40},
                                    device_scale_factor=2)
            errors = []
            page.on("pageerror", lambda exc: errors.append(str(exc)))
            page.goto((folder / "index.html").as_uri())
            page.wait_for_selector("canvas", timeout=6000)
            page.wait_for_timeout(1500 if build is surface3d else 280)
            if errors:
                raise RuntimeError((name, errors))
            # Exclude the resize grip and camera button from static previews.
            page.add_style_tag(content=".vi-spatial-reset {visibility:hidden}")
            bounds = page.locator(".plotengine").first.bounding_box()
            inset = 17 if build is hero else 1
            page.screenshot(path=OUT / (name + ".png"),
                            clip=dict(x=bounds["x"]+inset, y=bounds["y"]+1,
                                      width=bounds["width"]-2*inset, height=bounds["height"]-2))
            print(name,flush=True)
            page.close()
        browser.close()


if __name__ == "__main__":
    render()
