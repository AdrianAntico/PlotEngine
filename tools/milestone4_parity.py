"""Compare installed Python theme output with the R check's portable record."""
import json
from pathlib import Path
import sys
import visualization_intelligence as vi

child=vi.theme('report-team',extends='journal',background='#F4F6FA',foreground='#18263B',
               grid_type='dotted',grid_color='#CED4DF',font_size=15,title_size=23,
               corner_radius=4,line_width=3,selection_color='#AF3366')
r=json.loads(Path(sys.argv[1]).read_text())
assert child.inspect()['native']==r['native'], 'native token parity'
child.save(sys.argv[2])
print('PASS: R/Python native semantic token parity; Python portable theme saved')
