from pathlib import Path
import polars as pl,json
import visualization_intelligence as vi
root=Path('.qualification/v4/browser/after/python');root.mkdir(parents=True,exist_ok=True)
d=pl.DataFrame(dict(id=['root','north','south','east','west'],label=['Supplied regional network','Northern operations','Southern operations','Eastern observations','Western observations'],parent=[None,'root','root','north','south']))
for theme in ['nocturne','studio','editorial','journal']:
 c=vi.Tree(d,label='label',theme=theme);c.save(root/f'{theme}.vi',overwrite=True);vi.open_chart(root/f'{theme}.vi').export(root/f'tree-{theme}')
d=pl.DataFrame(json.loads(Path('tools/visual_acceptance/parallel-data.json').read_text()));vi.Parallel(d,d.columns[:10],height=650).export(root/'parallel')
