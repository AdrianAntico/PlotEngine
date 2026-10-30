"""Fresh process: reopen a saved points archive, edit presentation, keep the table."""
from pathlib import Path
import sys
import visualization_intelligence as vi

src = Path(sys.argv[1])
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
chart = vi.open_chart(src / 'point-cloud.vi')
before = chart.data()
edited = chart.customize(theme='editorial', symbol_size=18)
assert chart.option['series'][0]['symbolSize'] == 12
assert edited.option['series'][0]['symbolSize'] == 18
assert edited.option['series'][0]['itemStyle']['borderColor'] == edited.option['backgroundColor']
assert edited.data().equals(before)
assert edited.data().get_column('y').null_count() == 1
edited.save(out / 'point-reopened.vi')
again = vi.open_chart(out / 'point-reopened.vi')
assert again.data().equals(before)
assert again.option['series'][0]['symbolSize'] == 18
again.export(out / 'point-reopened.html')
print('reopened', again.data().height, 'missing', again.data().get_column('y').null_count())
