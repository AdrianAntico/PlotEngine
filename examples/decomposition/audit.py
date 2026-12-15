"""Cross-check published values from source using independent regression and PCA calculations."""
import json,sys,csv
import numpy as np
from pathlib import Path
raw=Path(sys.argv[1]).read_text('utf8')
data=json.loads(raw.split('<script id="data" type="application/json">')[1].split('</script>')[0])
rows=list(csv.DictReader(Path(__file__).with_name('day.csv').open()))
x=[]
for i,r in enumerate(rows):
    t=float(r['temp'])
    w=int(r['workingday'])
    x.append([t,100*float(r['hum']),float(r['windspeed']),int(r['weathersit']),w,t*w,
              r['weekday']=='6',r['weekday']=='0',i+1,np.cos(i*2*np.pi/365.25),
              np.sin(i*2*np.pi/365.25),(t-.5)**2])
a=np.array(x)
z=(a-a[:547].mean(0))/a[:547].std(0)
design=np.column_stack([np.ones(len(a)),a])
y=np.array([int(r['cnt']) for r in rows])
coef=np.linalg.pinv(design[:547])@y[:547]
pred=design[547:]@coef
actual=y[547:]
lag=y[540:-7]
eig=np.linalg.eigvalsh(np.corrcoef(a[:547].T))[::-1]
np.testing.assert_allclose(eig/12*100,data['variance'],atol=1e-9)
np.testing.assert_allclose(np.array(data['v'])@np.array(data['v']).T,np.eye(12),atol=1e-10)
assert len(data['rows'])==184
for i,r in enumerate(data['rows']):
    assert r['Date']==rows[547+i]['dteday'] and r['Actual']==actual[i] and r['Prior']==lag[i]
    assert abs(pred[i]-r['Estimate'])<.00051
    assert abs(actual[i]-pred[i]-r['Error'])<.00051
    np.testing.assert_allclose(np.array(r['pc'])@data['v'],z[547+i],atol=1e-9)
    fitted=np.array(data['base'])+np.array(r['z'])@data['b']
    assert abs(fitted[0]-pred[i])<1e-6 and abs(fitted[0]-sum(fitted[1:]))<1e-6
for month in ['All','07','08','09','10','11','12']:
    keep=np.array([month=='All' or r['Date'][5:7]==month for r in data['rows']])
    print(month,keep.sum(),actual[keep].sum(),*[round(abs(actual-v)[keep].mean(),2) for v in [pred,lag]])
print('Reconciled all days and components')
