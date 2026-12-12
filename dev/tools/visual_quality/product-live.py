# Public installed-package lifecycle acceptance. Prepared display fixtures only.
from pathlib import Path
import sys,json
import polars as pl
import plotengine as pe
mode=sys.argv[1];out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
if mode=='matrix':
    data=pl.DataFrame({'column':[f'C{x:03d}'for y in range(150)for x in range(200)],'row':[f'R{y:03d}'for y in range(150)for x in range(200)],'value':[float(y*200+x)for y in range(150)for x in range(200)]})
    chart=pe.Heatmap(data,x='column',y='row',value='value',TitleParams=pe.TitleParams(text='Prepared matrix navigation'))
elif mode=='linked':
    data=pl.DataFrame({'id':['p1','p2','p3'],'x':[1.,2.,3.],'value':[-0.,1.0000000000000002,4.]})
    left=pe.Points(data,x='x',y='value',keys='id',selection_group='product-closure',TitleParams=pe.TitleParams(text='Supplied identities'))
    right=pe.Points(data,x='x',y='value',keys='id',selection_group='product-closure',TitleParams=pe.TitleParams(text='Linked observations'))
    chart=pe.Display({'left':left,'right':right},columns=2)
elif mode=='layer':
    data=pl.DataFrame({'month':['Jan','Feb','Mar'],'amount':[10.,20.,15.]})
    chart=pe.Bars(data,x='month',y='amount',layers=[pe.LineLayer(y='amount',name='amount line',LineStyleParams=pe.LineStyleParams(width=40))],TitleParams=pe.TitleParams(text='Same supplied column, independent layers'))
else:raise ValueError('matrix, linked or layer')
with pe.Live(chart) as live:
    (out/'URL.txt').write_text(live.url,encoding='utf-8');print('URL',live.url,flush=True)
    step=0
    while True:
        command=input('COMMAND title / style / theme / snapshot / quit: ').strip()
        if command=='quit':break
        if not command:continue
        step+=1
        if command=='snapshot':
            snapshot=pe.Snapshot(live,timeout=30)
            filename=out/(str(step)+'-snapshot.json');pe.Save(snapshot,filename)
            pe.Export(pe.Open(filename),out/(str(step)+'-reopened'),overwrite=True)
            result={'operation':'snapshot/save/open/export','file':filename.name}
        else:
            if command=='title':kwargs={'TitleParams':pe.TitleParams(text='Presentation changed; supplied values retained')}
            elif command=='theme':kwargs={'theme':'editorial'}
            elif command=='style' and mode=='layer':kwargs={'SeriesParams':pe.SeriesParams(target='amount line',LineStyleParams=pe.LineStyleParams(width=4))}
            elif command=='style' and mode=='linked':kwargs={'view':'left','symbolSize':15}
            else:raise ValueError('Unsupported fixture command')
            receipt=pe.Update(live,**kwargs)
            painted=live.wait_painted(receipt,timeout=30)
            result={'receipt':receipt,'painted':painted}
        (out/(str(step)+'-'+command+'.receipt.json')).write_text(json.dumps(result,indent=2),encoding='utf-8')
        print('COMPLETE',step,command,flush=True)
