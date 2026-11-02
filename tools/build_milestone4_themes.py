"""Reproducible native theme catalog. No chart data or layout is authored here."""
import json
from pathlib import Path
from copy import deepcopy

ROOT = Path(__file__).resolve().parents[1]
UI = 'system-ui, sans-serif'
SERIF = 'Georgia, serif'
MONO = 'Consolas, monospace'
# name, category, paper, ink, palette, face, grid, axis, weight, radius, line, title
DESIGNS = [
 ('laboratory','scientific','#FFFFFF','#162B35',['#006783','#AE4D18','#5A6D16','#765491'],UI,'solid',True,600,0,1.8,18),
 ('fieldnotes','scientific','#F4F2E7','#263628',['#3E663D','#96552A','#426F83','#815878'],SERIF,'dotted',True,400,1,2,20),
 ('blueprint','scientific','#102F50','#E8F4FF',['#85DFFF','#FFCF85','#ADE0B0','#D1B6FF'],MONO,'solid',True,600,0,1.6,19),
 ('observatory','scientific','#141422','#ECECF8',['#B3B4FF','#FFBC98','#85DDD3','#E3A9D5'],UI,'dotted',False,500,3,2,21),
 ('clinical','scientific','#F3FAFA','#183B42',['#006D77','#934F36','#695CA6','#467833'],UI,'solid',True,600,2,2.2,19),
 ('journal','editorial','#FFFDF7','#292620',['#8D3038','#376978','#726431','#725E90'],SERIF,'solid',True,400,0,1.8,24),
 ('gazette','editorial','#F0EFE9','#222824',['#283B45','#A14729','#5A6835','#7A4E68'],SERIF,'dotted',True,700,0,2.5,23),
 ('folio','editorial','#FAF4EF','#442D39',['#8D426A','#276D67','#A45B29','#5D5695'],SERIF,'dashed',False,400,2,2.6,24),
 ('atlas','editorial','#EEF3EC','#203C35',['#2B6B58','#AF542A','#3C6A99','#8B5678'],SERIF,'solid',True,700,1,2,22),
 ('letterpress','editorial','#F7F1DE','#352B20',['#5E4630','#9B342C','#346D66','#7A5A8C'],MONO,'dotted',True,700,0,2.2,21),
 ('contrast-light','high-contrast','#FFFFFF','#000000',['#003F77','#9C3100','#006338','#702B91'],UI,'solid',True,800,0,3.5,22),
 ('contrast-dark','high-contrast','#000000','#FFFFFF',['#6FDFFF','#FFD468','#AAEF90','#F4A6DF'],UI,'solid',True,800,0,3.5,22),
 ('signal','high-contrast','#171C22','#FFFFFF',['#FFD35C','#88D8FF','#F5A5BD','#B3E5A0'],MONO,'dashed',True,700,2,3.2,21),
 ('vellum','minimalist','#FFFEFA','#34332D',['#4A625E','#9A6341','#655E8C','#3F7085'],SERIF,'none',False,400,0,1.8,22),
 ('swiss','minimalist','#FFFFFF','#202124',['#C52E32','#205C8C','#45814D','#7754A1'],UI,'solid',False,800,0,3,24),
 ('graphite','minimalist','#EFF0F2','#30353D',['#414C60','#6D5A45','#456A67','#785F7E'],UI,'dotted',False,500,2,2,19),
 ('silence','minimalist','#15181B','#EDF0F1',['#CBD5DF','#DCC2A5','#AED2C7','#C9B9D8'],UI,'none',False,400,1,1.8,22),
 ('porcelain','light','#F3F6FF','#28334D',['#385EA0','#AE573D','#4C7B6A','#87549E'],UI,'dotted',False,500,8,2.4,21),
 ('linen','light','#F7F5ED','#39382C',['#687839','#A75D39','#427B88','#885D83'],SERIF,'dashed',False,400,3,2.3,23),
 ('arctic','light','#EFF9FC','#193E50',['#146A96','#A84C55','#397D66','#6B5AB1'],UI,'solid',False,600,5,2.5,21),
 ('slate','dark','#222B36','#EDF3FA',['#8DC8FF','#F5BC80','#9AD4BD','#D2B7F3'],UI,'solid',False,600,4,2.5,20),
 ('velvet','dark','#2B1B30','#F9EBF6',['#E6AFE5','#FFCA94','#95DCC9','#A7CAFF'],SERIF,'dotted',False,400,6,2.8,24),
 ('ember','dark','#281D21','#FFF0E8',['#FFAD84','#D2BDFF','#8ED8C9','#F2D77D'],UI,'dashed',True,700,2,3,22),
 ('circuit','expressive','#0E2723','#E4FFF3',['#81E5B0','#EBD28A','#96C8FF','#ECA6C6'],MONO,'solid',True,600,0,2,20),
 ('bauhaus','expressive','#FFF6E5','#272B3B',['#B32D35','#265AA8','#937000','#286C51'],UI,'solid',True,800,0,4,26),
 ('orchid','expressive','#F8EFFC','#482852',['#8539A1','#227A7B','#B04D5C','#727229'],SERIF,'dotted',False,700,9,3,24),
]

def mix(a,b,t):
 return '#'+''.join(f'{round(int(a[i:i+2],16)*(1-t)+int(b[i:i+2],16)*t):02X}' for i in (1,3,5))

def luminance(color):
 channels=[int(color[i:i+2],16)/255 for i in (1,3,5)]
 return sum(w*(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4) for w,v in zip((.2126,.7152,.0722),channels))

def readable_accent(color,paper):
 # Inside pie labels use the theme paper. Keep the hue, adjusting only enough
 # toward black/white for ordinary 14px value labels to retain 4.5:1 contrast.
 target='#000000' if luminance(paper)>.5 else '#FFFFFF'
 for step in range(101):
  candidate=mix(color,target,step/100)
  a,b=sorted((luminance(candidate),luminance(paper)))
  if (b+.05)/(a+.05)>=4.5:return candidate
 return target

def native(row):
 name,category,paper,ink,colors,font,grid,axis,weight,radius,line,title=row
 rule=mix(paper,ink,.20 if category!='high-contrast' else .45)
 face=dict(color=ink,fontFamily=font,fontSize=13)
 ax=dict(axisLine=dict(show=axis,lineStyle=dict(color=mix(paper,ink,.65),width=1.5 if category=='high-contrast' else 1)),axisTick=dict(show=axis,length=4),axisLabel=dict(**face,margin=12,hideOverlap=True),nameTextStyle=face,splitLine=dict(show=grid!='none',lineStyle=dict(color=rule,type='solid' if grid=='none' else grid,width=1)))
 tip=dict(backgroundColor=paper,borderColor=mix(paper,ink,.4),borderWidth=1,padding=[12,16],textStyle=face,confine=True,extraCssText=f'border-radius:{radius}px;box-shadow:0 8px 24px rgba(0,0,0,.18);',axisPointer=dict(lineStyle=dict(color=ink,width=1,type='dashed'),crossStyle=dict(color=ink)))
 selected=dict(itemStyle=dict(borderColor=ink,borderWidth=3))
 out=dict(backgroundColor=paper,color=colors,textStyle=face,
  title=dict(left=24,top=14,textStyle=dict(color=ink,fontFamily=font,fontSize=title,fontWeight=weight,textShadowBlur=0),subtextStyle=dict(**face,opacity=1)),
  legend=dict(textStyle=face,icon='rect' if radius==0 else 'roundRect',itemWidth=16 if radius==0 else 20,itemHeight=7 if category=='minimalist' else 10,itemGap=18,pageTextStyle=face,pageIconColor=ink,pageIconInactiveColor=rule,inactiveColor=mix(paper,ink,.5)),
  tooltip=tip,categoryAxis=deepcopy(ax),valueAxis=deepcopy(ax),timeAxis=deepcopy(ax),logAxis=deepcopy(ax),xAxis=deepcopy(ax),yAxis=deepcopy(ax),
  toolbox=dict(top=74,iconStyle=dict(borderColor=ink,opacity=1),emphasis=dict(iconStyle=dict(borderColor=colors[0]))),
  dataZoom=dict(backgroundColor=paper,borderColor=rule,fillerColor=mix(paper,colors[0],.25),handleStyle=dict(color=colors[0],borderColor=ink),textStyle=face,dataBackground=dict(lineStyle=dict(color=rule),areaStyle=dict(color=rule)),selectedDataBackground=dict(lineStyle=dict(color=colors[0]),areaStyle=dict(color=colors[0]))),
  visualMap=dict(textStyle=face),
  line=dict(lineStyle=dict(width=line),symbol='circle' if radius else 'rect',symbolSize=6,select=selected),
  bar=dict(itemStyle=dict(borderRadius=[radius,radius,0,0]),select=selected),
  scatter=dict(select=selected),boxplot=dict(itemStyle=dict(borderWidth=line)),candlestick=dict(itemStyle=dict(borderWidth=1.5)),
  heatmap=dict(itemStyle=dict(borderWidth=1 if category in ('scientific','high-contrast') else 0,borderColor=paper),select=selected))
 out['xAxis']['splitLine']['show']=False
 out['categoryAxis']['splitLine']['show']=False
 return out


def refine(entries, descriptions):
 # Native design treatments, shared by installed R/Python. No chart data changes.
 for name, record in entries.items():
  nt=record['native']; d=record['settings']; cat=descriptions[name]['category']
  if name=='studio':
   nt['backgroundColor']='#FAFCFF'; nt['textStyle']['color']='#193044'
   d['colors']=['#147D92','#AD5426','#6A66B5','#36836A','#BD5478','#7D883D']
  elif name=='nocturne':
   nt['backgroundColor']='#100C2A'; nt['textStyle']['color']='#DEEAFC'
   nt['darkMode']=True
   nt['textStyle']['fontFamily']='Segoe UI, system-ui, sans-serif'
   d['font_family']=nt['textStyle']['fontFamily']
   d['colors']=['#4992FF','#7CFFB2','#FDDD60','#FF6E76','#58D9F9','#DD79FF']
  paper=nt['backgroundColor']; ink=nt['textStyle']['color']
  colors=[readable_accent(c,paper) for c in d['colors']];d['colors']=colors;nt['color']=colors
  font=nt['textStyle']['fontFamily']; muted=mix(paper,ink,.72); rule=mix(paper,ink,.14)
  high=cat=='high-contrast'; editorial=cat=='editorial'; minimal=cat=='minimalist'; scientific=cat=='scientific'
  d['fill']='flat' if high or editorial or minimal or scientific else 'gradient'
  nt.setdefault('toolbox',{})['top']=74
  nt['textStyle'].update(fontSize=14)
  d['font_size']=14
  heading=nt.setdefault('title',{}); heading.update(left=24,top=22,itemGap=8)
  heading['textStyle'].update(color=ink,fontSize=28 if editorial or name in ('studio','nocturne','bauhaus') else 25,fontWeight=500 if editorial else 700,textShadowBlur=0)
  heading['subtextStyle']=dict(color=muted,fontFamily=font,fontSize=13,lineHeight=20)
  for axis in ('xAxis','yAxis','categoryAxis','valueAxis','timeAxis','logAxis'):
   a=nt.setdefault(axis,{})
   a['axisLabel']=dict(color=muted,fontFamily=font,fontSize=12,margin=14,hideOverlap=True)
   a['nameTextStyle']=dict(color=muted,fontFamily=font,fontSize=13,fontWeight=500,padding=[0,0,0,0])
   a.setdefault('axisLine',{}).setdefault('lineStyle',{}).update(color=mix(paper,ink,.3),width=1)
   a['axisTick']=dict(show=False)
   a.setdefault('splitLine',{}).setdefault('lineStyle',{}).update(color=rule,width=1 if high else .7)
  nt.setdefault('legend',{}).update(itemWidth=18,itemHeight=7,itemGap=24,textStyle=dict(color=muted,fontFamily=font,fontSize=13),icon='roundRect' if not high else 'rect')
  nt['tooltip'].update(backgroundColor=paper,borderColor=rule,borderWidth=1,padding=[14,18],textStyle=dict(color=ink,fontFamily=font,fontSize=14),extraCssText='border-radius:10px;box-shadow:0 10px 32px rgba(10,25,45,.16);')
  nt['aria']=dict(enabled=True,decal=dict(show=high))
  line=nt.setdefault('line',{});line.setdefault('lineStyle',{}).update(cap='round',join='round',shadowBlur=5 if name in ('aurora','circuit') else 0,shadowColor=colors[0])
  # Registering line.areaStyle would silently turn ordinary Lines into Areas.
  line.pop('areaStyle',None)
  line['itemStyle']=dict(borderColor=paper,borderWidth=2)
  nt.setdefault('scatter',{})['itemStyle']=dict(borderColor=paper,borderWidth=1.5)
  nt['pie']=dict(itemStyle=dict(borderColor=paper,borderWidth=3 if not high else 2,borderRadius=0 if high or scientific or editorial else 4),label=dict(color=ink,fontFamily=font,fontSize=13,lineHeight=19),labelLine=dict(length=18,length2=12,lineStyle=dict(width=1,color=muted)))
  nt['visualMap']['inRange']=dict(color=[readable_accent(mix(paper,colors[0],.25),paper),readable_accent(mix(paper,colors[0],.6),paper),colors[0]])
  if name=='nocturne':
   heading['textStyle'].update(fontSize=28,fontWeight=700,lineHeight=34,fontFamily='Segoe UI, system-ui, sans-serif',textShadowColor='#5298FF',textShadowBlur=10)
   heading['subtextStyle'].update(color='#9BAAC2',fontSize=14)
   for axis in ('xAxis','yAxis','categoryAxis','valueAxis','timeAxis','logAxis'):
    a=nt[axis];a['axisLabel'].update(fontSize=14,color='#ABD5FF')
    a['nameTextStyle'].update(fontSize=20,fontWeight=700,color=ink,textShadowColor='#5298FF',textShadowBlur=8)
    a['splitLine']['lineStyle'].update(color='#363448',width=1)
   line['lineStyle'].update(width=2,shadowColor='#DEEAFC',shadowBlur=10,shadowOffsetX=2,shadowOffsetY=2)
   nt['visualMap']['inRange']=dict(color=['#DEEAFC','#91C1FF','#1474FF'])
   nt['tooltip'].update(backgroundColor='#142544',borderColor='#5272A5',padding=[14,18])
   nt['tooltip']['textStyle'].update(color='#DEEAFC',fontFamily=font,fontSize=14)
   nt['tooltip']['axisPointer']=dict(type='cross',lineStyle=dict(color='#91C1FF',type='dashed'),crossStyle=dict(color='#91C1FF'),label=dict(backgroundColor='#27466E',color='#FFFFFF'))
   nt['toolbox'].update(top=74,itemSize=17,itemGap=12,iconStyle=dict(borderColor='#DEEAFC',borderWidth=1.25,opacity=1),emphasis=dict(iconStyle=dict(borderColor='#91C1FF',borderWidth=2,opacity=1)))
   nt['legend']['textStyle'].update(fontSize=14,color='#DEEAFC')
   nt['dataZoom'].update(borderColor='#71708A',fillerColor='rgba(135,163,206,.2)',handleStyle=dict(color='#353450',borderColor='#C5CBE3'),textStyle=dict(color='#DEEAFC',fontFamily=font,fontSize=12))
  # Only actual ECharts root appearance enters the option; theme nodes stay registered.
  d['native']={k:deepcopy(v) for k,v in nt.items() if k in ('darkMode','backgroundColor','textStyle','title','legend','tooltip','xAxis','yAxis','toolbox','aria')}
  descriptions[name]['area_treatment']=d['fill'];descriptions[name]['decal']=high
  descriptions[name]['title_size']=heading['textStyle']['fontSize']

def build():
 path=ROOT/'inst/designs/curated.json'
 payload=json.loads(path.read_text())
 entries={n:payload['entries'][n] for n in ('studio','nocturne','editorial','aurora','copper','ink')}
 descriptions={}
 for n,record in entries.items():
  nt=record['native']; colors=record['settings']['colors'];paper=nt['backgroundColor'];ink=nt['textStyle']['color']
  control=native((n,'light',paper,ink,colors,nt['textStyle']['fontFamily'],'solid',False,600,4,2.5,20))
  nt.setdefault('dataZoom',control['dataZoom'])
  nt.setdefault('visualMap',control['visualMap'])
  for axis in ('xAxis','yAxis','categoryAxis','valueAxis','timeAxis','logAxis'):
   nt.setdefault(axis,{}).setdefault('nameTextStyle',deepcopy(nt['textStyle']))
  for axis in ('xAxis','yAxis'):
   record['settings'].setdefault('native',{}).setdefault(axis,{}).setdefault('nameTextStyle',deepcopy(nt['textStyle']))
  for family in ('line','bar','scatter','heatmap'):
   nt.setdefault(family,{}).setdefault('select',dict(itemStyle=dict(borderColor=ink,borderWidth=3)))
  descriptions[n]=dict(category={'studio':'light','nocturne':'dark','editorial':'editorial','aurora':'expressive','copper':'dark','ink':'minimalist'}[n],
    grid=nt.get('valueAxis',{}).get('splitLine',{}).get('lineStyle',{}).get('type','solid'),
    visible_axes=nt.get('categoryAxis',{}).get('axisLine',{}).get('show',True),
    title_weight=nt['title']['textStyle'].get('fontWeight',600),
    corner_radius=nt.get('bar',{}).get('itemStyle',{}).get('borderRadius',0),
    line_width=nt.get('line',{}).get('lineStyle',{}).get('width',2),title_size=nt['title']['textStyle'].get('fontSize',18))
 for row in DESIGNS:
  n,category,paper,ink,colors,font,*_=row
  nt=native(row)
  option={k:deepcopy(v) for k,v in nt.items() if k in ('backgroundColor','textStyle','title','legend','tooltip','xAxis','yAxis','toolbox')}
  entries[n]=dict(name=n,kind='theme',version='1.0',settings=dict(mode='dark' if sum(int(paper[i:i+2],16) for i in (1,3,5))<350 else 'light',style='scientific' if category=='scientific' else 'minimal' if category=='minimalist' else 'professional',colors=colors,font_family=font,font_size=13,fill='flat',contrast='high' if category=='high-contrast' else 'standard',native=option),native=nt)
  descriptions[n]=dict(category=category,grid=row[6],visible_axes=row[7],title_weight=row[8],corner_radius=row[9],line_width=row[10],title_size=row[11])
 refine(entries,descriptions)
 payload['entries']=entries
 encoded=json.dumps(payload,indent=2)+'\n'
 path.write_text(encoded,encoding='utf-8',newline='\n')
 (ROOT/'python/src/visualization_intelligence/assets/curated-designs.json').write_text(encoded,encoding='utf-8',newline='\n')
 (ROOT/'inst/designs/theme-catalog.json').write_text(json.dumps(descriptions,indent=2)+'\n',encoding='utf-8',newline='\n')

if __name__=='__main__':build()
