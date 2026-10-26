"""Execute from the installed wheel in a pinned clean Python image."""
import sys,shutil,importlib.util,json,platform,subprocess
from pathlib import Path
from unittest.mock import patch
import polars as pl
import pandas as pd
import visualization_intelligence as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
assert shutil.which('R') is None and shutil.which('Rscript') is None
assert importlib.util.find_spec('rpy2') is None and not Path('/usr/lib/R').exists()
assert 'site-packages' in vi.__file__
from visualization_intelligence.examples.complete_workflow import build
with patch('subprocess.Popen',side_effect=AssertionError('No subprocess is needed for Python compilation or export')):
    views=build(out/'no-r-demo')
    pandas_chart=vi.Bars(pd.DataFrame({'x':['a','b'],'y':pd.array([1,None],dtype='Int64')}),'x','y')
    pandas_chart.export(out/'no-r-pandas')
    assert views['report']._repr_html_().startswith('<iframe')
    (out/'notebook.html').write_text(views['ordinary'].iframe(),encoding='utf-8')
    (out/'standalone.html').write_text(views['ordinary'].to_html(),encoding='utf-8')
    from visualization_intelligence.examples.gallery import build as gallery
    gallery(out/'gallery')
result={'no_R_installed':True,'R_path':shutil.which('R'),'Rscript_path':shutil.which('Rscript'),'rpy2':False,'installed_package':vi.__file__,'python':sys.version,'platform':platform.platform(),'polars':pl.__version__,'pandas':pd.__version__,'no_subprocess_compilation_export':True,'notebook_iframe':True,'shared_assets':vi.shared_assets()}
(out/'no-r.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
freeze=subprocess.run([sys.executable,'-m','pip','freeze','--all'],capture_output=True,text=True)
(out/'pip-freeze.txt').write_text(freeze.stdout,encoding='utf-8')
r=subprocess.run([sys.executable,'-m','pytest','tests','-q','--junitxml='+str(out/'native-tests.xml')],capture_output=True,text=True)
(out/'native-tests.log').write_text(r.stdout+r.stderr,encoding='utf-8');print(r.stdout);assert r.returncode==0
print(json.dumps({k:v for k,v in result.items() if k!='shared_assets'},indent=2))
