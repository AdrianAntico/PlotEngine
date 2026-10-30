"""Fresh process: reopen a saved distribution, edit the theme, keep the table."""
from pathlib import Path
import sys
import visualization_intelligence as vi

src = Path(sys.argv[1])
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
density = vi.open_chart(src / 'density-groups.vi')
boxes = vi.open_chart(src / 'boxes.vi')
before = density.data()
before_boxes = boxes.option['series'][0]['data']
original = density.option['series'][0]['lineStyle']['color']
edited = density.customize(theme='editorial')
assert density.option['series'][0]['lineStyle']['color'] == original
assert edited.option['series'][0]['lineStyle']['color'] != original
assert edited.option['series'][0]['areaStyle']['opacity'] == 0.30
assert edited.option['series'][1]['areaStyle']['opacity'] == 0.30
assert edited.data().equals(before)
assert boxes.option['series'][0]['data'] == before_boxes
edited.save(out / 'density-reopened.vi')
again = vi.open_chart(out / 'density-reopened.vi')
assert again.data().equals(before)
assert again.option['series'][0]['lineStyle']['color'] == edited.option['series'][0]['lineStyle']['color']
assert again.option['series'][0]['areaStyle']['opacity'] == 0.30
again.export(out / 'density-reopened.html')
print('reopened', again.data().height, 'rows')
