"""Fresh process: reopen a saved donut, edit the theme, keep the slices."""
from pathlib import Path
import sys
import visualization_intelligence as vi

src = Path(sys.argv[1])
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
donut = vi.open_chart(src / 'donut.vi')
rose = vi.open_chart(src / 'rose.vi')
before = [(row['name'], row['value']) for row in donut.option['series'][0]['data']]
before_rose = [(row['name'], row['value']) for row in rose.option['series'][0]['data']]
before_paper = donut.option['backgroundColor']
edited = donut.customize(theme='editorial')
assert [(row['name'], row['value']) for row in donut.option['series'][0]['data']] == before
assert donut.option['backgroundColor'] == before_paper
assert [(row['name'], row['value']) for row in edited.option['series'][0]['data']] == before
assert edited.option['series'][0]['radius'] == ['58%', '72%']
assert edited.option['series'][0]['itemStyle']['borderColor'] == edited.option['backgroundColor']
assert edited.option['backgroundColor'] != before_paper
assert [(row['name'], row['value']) for row in rose.option['series'][0]['data']] == before_rose
assert rose.option['series'][0]['roseType'] == 'radius'
edited.save(out / 'donut-reopened.vi')
again = vi.open_chart(out / 'donut-reopened.vi')
assert [(row['name'], row['value']) for row in again.option['series'][0]['data']] == before
assert again.option['series'][0]['itemStyle']['borderColor'] == again.option['backgroundColor']
again.export(out / 'donut-reopened.html')
print('reopened', len(before), 'slices')
