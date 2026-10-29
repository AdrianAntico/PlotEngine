"""Generate example states using authenticated producer APIs, never VI kernels."""
from pathlib import Path
import numpy as np,polars as pl,json,hashlib,inspect
import mathematicalintelligence as mi
import probabilityengine as pe
import sys
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
phase=[];signal=[];raw=[];N=32
for direction,sign in [('right',1),('left',-1)]:
 for shift in range(N):
  supplied=np.zeros(N);supplied[(sign*shift)%N]=1.;result=mi.fft(supplied);assert result['ok'];coeff=result['payload']['dft'];assert result['confidence']=='not_established'
  raw.append(dict(direction=direction,shift=shift,method=result['method'],confidence=result['confidence'],real=coeff.real.tolist(),imag=coeff.imag.tolist(),plancherel=result['residual']))
  for k in [1,2,3]:phase.append(dict(direction=direction,shift=shift,frequency=str(k),real=float(coeff[k].real),imag=float(coeff[k].imag)))
  for i,value in enumerate(supplied):signal.append(dict(direction=direction,shift=shift,sample=i,amplitude=float(value)))
pl.DataFrame(phase).write_csv(out/'phase.csv',float_precision=17);pl.DataFrame(signal).write_csv(out/'signal.csv',float_precision=17)
(out/'fft-artifacts.json').write_text(json.dumps(raw,indent=2))
prob=[];interval=[];p=np.linspace(.01,.99,99);maxcdf=0.
for spread,scale in [('narrow',.6),('wide',1.5)]:
 for location in np.linspace(-2,2,17):
  law=pe.Dist('normal',float(location),scale);q=np.asarray(law.quantile(p));density=np.asarray(law.pdf(q));cdf=np.asarray(law.cdf(q));bounds=np.asarray(law.quantile([.025,.5,.975]));mass_cdf=np.asarray(law.cdf(bounds[[0,2]])).reshape(-1);mass=float(mass_cdf[1]-mass_cdf[0]);assert abs(mass-.95)<1e-10;maxcdf=max(maxcdf,float(np.max(np.abs(cdf-p))))
  for i in range(len(p)):prob.append(dict(spread=spread,location=float(location),probability=float(p[i]),quantile=float(q[i]),density=float(density[i]),cumulative=float(cdf[i]),level=f'p{i+1:02d}'))
  interval.append(dict(spread=spread,location=float(location),band='Central 95% model mass',lower=float(bounds[0]),median=float(bounds[1]),upper=float(bounds[2]),represented_mass=mass))
pl.DataFrame(prob).write_csv(out/'probability.csv',float_precision=17);pl.DataFrame(interval).write_csv(out/'interval.csv',float_precision=17)
assert maxcdf<1e-10
receipt=dict(mathematicalintelligence=dict(version=mi.__version__,source='8c0e17e278f65b37090fcbb7dd4046a574bee369',method='fft',authority='Author-defined finite impulse; actual owner DFT outputs, not empirical signal/model validation',confidence='not_established'),probabilityengine=dict(version=pe.__version__,source='48e0b1e7f5cf7220b3a4c783a98149edd37e3f47',methods=['Dist.normal','quantile','pdf','cdf'],authority='Explicit assumed normal laws; distribution mass intervals, NOT confidence intervals or fitted predictions',max_cdf_quantile_error=maxcdf),frames=dict(phase=64,probability=34),rows=dict(phase=len(phase),signal=len(signal),probability=len(prob),interval=len(interval)),scope='No allocation/optimization/dated uncertainty outputs generated; rejected trajectories untouched')
receipt['files']=[dict(path=f.name,sha256=hashlib.sha256(f.read_bytes()).hexdigest())for f in sorted(out.iterdir())if f.is_file()]
(out/'PRODUCER.json').write_text(json.dumps(receipt,indent=2));print(json.dumps(receipt))
