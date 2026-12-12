"""Reproduce the editable PlotEngine architecture diagram from current catalogs.
Render the SVG in a browser to produce man/figures/plotengine-architecture.png.
This is an architecture illustration, not a fabricated chart capture.
"""
from pathlib import Path
import json,html
ROOT=Path(__file__).resolve().parents[2]
def render():
    schema=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text())
    families=[n for n in schema['public_api']['charts']if not n.endswith('Layer')]
    themes=json.loads((ROOT/'inst/designs/theme-catalog.json').read_text())
    assert len(families)==33 and len(themes)==32
    a=["<svg xmlns='http://www.w3.org/2000/svg' width='1680' height='1080' viewBox='0 0 1680 1080' role='img' aria-labelledby='title desc'>",
       "<title id='title'>PlotEngine: prepared values to living visualizations</title><desc id='desc'>R data.table and Python Polars, typed Params, native configuration, themes, saved specifications and scientific metadata enter the existing PlotEngine abstraction. Thirty-three families, layers, composition, adaptive presentation, linked interactions, retained updates and persistence use native ECharts. Outputs are interactive HTML, scientific and 3D views, supplied-state Worlds and editable artifacts for consumers. No unrequested estimation or silent data modification. Explicit customization wins.</desc>",
       "<defs><linearGradient id='paper' x2='1' y2='1'><stop stop-color='#100c2a'/><stop offset='1' stop-color='#0b1930'/></linearGradient><linearGradient id='accent'><stop stop-color='#6aa8ff'/><stop offset='1' stop-color='#70e4d2'/></linearGradient><pattern id='dots' width='28' height='28' patternUnits='userSpaceOnUse'><circle cx='1' cy='1' r='1' fill='#afc9ff' opacity='.10'/></pattern><marker id='arrow' markerWidth='12' markerHeight='12' refX='8' refY='4' orient='auto'><path d='M0 0L8 4L0 8' fill='none' stroke='#74bedb' stroke-width='1.4'/></marker></defs>",
       "<rect width='1680' height='1080' rx='30' fill='url(#paper)'/><rect width='1680' height='1080' rx='30' fill='url(#dots)'/>"]
    def text(x,y,label,size=25,color='#c5d4ed',weight=400):
        a.append(f"<text x='{x}' y='{y}' font-family='Arial, Helvetica, sans-serif' font-size='{size}' font-weight='{weight}' fill='{color}'>{html.escape(label)}</text>")
    def card(x,y,w,h,title,lines,accent='#82b7ff'):
        a.append(f"<rect x='{x}' y='{y}' width='{w}' height='{h}' rx='15' fill='#111e38' stroke='#314264'/><rect x='{x}' y='{y+18}' width='4' height='{h-36}' rx='2' fill='{accent}'/>")
        text(x+22,y+39,title,27,'#f0f5ff',600)
        for i,line in enumerate(lines):text(x+22,y+77+i*31,line,23)
    text(48,65,'PLOTENGINE',44,'#f0f5ff',700)
    text(48,105,'Prepared values. Intelligent presentation. Native power.',28,'#a9c6e9')
    a.append("<rect x='1192' y='34' width='438' height='68' rx='34' fill='#1a2c47' stroke='#48749a'/>")
    text(1225,77,'33 families  /  32 themes',27,'#b4eee5',600)
    for x,label in [(48,'YOUR INPUTS'),(446,'ONE COHERENT ABSTRACTION'),(1252,'YOUR OUTPUTS')]:text(x,181,label,22,'#8cb9e6',700)
    card(48,211,342,174,'Prepared tables',['R \u00b7 data.table','Python \u00b7 Polars'])
    card(48,411,342,174,'Explicit intent',['Typed *Params','Native ECharts options'])
    card(48,611,342,208,'Context & state',['Themes \u00b7 saved specs','Scientific metadata','Supplied qualifications'])
    a.append("<rect x='442' y='207' width='758' height='650' rx='23' fill='#0f1930' stroke='#5f8ab6' stroke-width='2'/>")
    cards=[(466,231,'Construct',['33 chart families','Independent typed layers']),(832,231,'Compose',['Layouts \u00b7 facets \u00b7 panels','Responsive compositions']),(466,415,'Present',['Adaptive native geometry','Themes \u00b7 axes \u00b7 controls']),(832,415,'Explore',['Interactions','Supported linked selection']),(466,599,'Continue',['Retained & live Update','Stable chart identities']),(832,599,'Preserve',['Scientific representation','Save / Open'])]
    for x,y,title,lines in cards:card(x,y,344,158,title,lines,accent='#70dfcc')
    a.append("<rect x='466' y='786' width='710' height='47' rx='10' fill='#244460'/>")
    text(490,817,'ECharts adapter  \u00b7  native rendering & paint',24,'#e4f4ff',600)
    card(1250,211,380,174,'Browser experiences',['Interactive visualizations','Responsive / embedded HTML'])
    card(1250,411,380,174,'Scientific exploration',['Scientific & 3D views','Supplied-state Worlds'])
    card(1250,611,380,208,'Reusable artifacts',['Editable saved charts','HTML / specs for reporting','and Studio consumers'])
    for x1,x2 in [(397,432),(1206,1240)]:
        for y in [295,495,715]:a.append(f"<path d='M{x1} {y}H{x2}' stroke='#74bedb' stroke-width='2' marker-end='url(#arrow)'/>")
    a.append("<rect x='48' y='901' width='1582' height='126' rx='18' fill='#142f3c' stroke='#3d7275'/>")
    text(73,942,'THE SCIENTIFIC BOUNDARY',22,'#8ee6d3',700)
    text(73,987,'No unrequested estimation  \u00b7  No silent data changes  \u00b7  Explicit customization wins',27,'#e6f4f2',500)
    a.append('</svg>');return '\n'.join(a)+'\n'
if __name__=='__main__':
    p=ROOT/'docs-site/source/docs/architecture/plotengine.svg';p.parent.mkdir(exist_ok=True);p.write_text(render(),encoding='utf-8');print(p)
