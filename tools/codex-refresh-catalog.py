"""Validate catalog crosswalks and regenerate readable overview (stdlib only)."""
from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]
cdir=root/'inst/catalog'
c=json.loads((cdir/'visualization-capabilities-0.1.1.json').read_text(encoding='utf-8'))
ids={r['id'] for r in c['capabilities']}
assert len(ids)==len(c['capabilities'])
assert len({r['example_key'] for r in c['gallery_crosswalk']})==len(c['gallery_crosswalk'])
assert all(set(r['capability_ids'])<=ids for r in c['gallery_crosswalk'])
assert all(r['capability_id'] in ids for r in c['autoplots_crosswalk'])
for r in c['capabilities']:
 assert all(k in r for k in ('echarts','renderer','api','data','presentation','implementation','priority'))
lines=['# VisualizationIntelligence capability catalog 0.1.1','','Primary reference: [Apache ECharts gallery](https://echarts.apache.org/examples/en/). The catalog groups reusable capabilities and combinations; one example does not imply one constructor.','','Coverage: '+str(len(ids))+' capability records; '+str(len(c['gallery_crosswalk']))+' gallery example mappings (377 core, 59 GL); 82 maintained AutoPlots exports; 36 inventoried theme names. Gallery categories and additional semantic requirements are recorded separately.','','## Using the catalog','','JSON is authoritative. This overview and the RDS reader cache are derived artifacts. `vi_capabilities()` filters the installed catalog for discovery. Each record contains support, renderer requirements, API route, data roles and transformations, presentation controls, implementation gaps and analytical/Product priority. This is documentation/discovery, not scientific admission.','','## Implemented scope','','Native series and axis specifications, mixed Cartesian/multiple-axis composition, palette options, zoom/toolbox and supplied reference lines form the initial coherent subset. Grok owns rendering; Dots owns preparation and semantic validation. `vi_plot()` consumes Dots prepared data for primary-table and mixed-y compositions. 0.1.1 adds grouped/signed bars,supplied histogram/density/QQ/diagnostic coordinates,explicit supplied uncertainty and responsive independent layouts. Full metadata is retained and inspection/redraw revalidate. A generic helper does not implement every family or analytical constructor. Prepared-data constructor status and qualification evidence are explicit per record.','','ECharts GL, BMap/map assets, live action/linked lifecycle and additional accessible DOM controls need separate assets/interfaces. Inventoried AutoPlots theme names do not claim ported assets or qualified contrast.','','## Capability roadmap','','| ID | Capability | API route | Priority | Status |','| --- | --- | --- | --- | --- |']
for r in c['capabilities']:
 lines.append('| '+r['id']+' | '+r['label']+' | '+r['api']['route']+' | '+r['priority']['band']+' | '+r['implementation']['status']+' |')
lines+=['','## Maintenance','','Edit the versioned JSON, run `python tools/codex-refresh-catalog.py`, then `Rscript tools/codex-cache-catalog.R`. Run package tests. The installed reader verifies the JSON/cache checksum. Source snapshots and crosswalks preserve historical evidence; qualified subset evidence does not qualify the entire gallery. No Workstation integration is included.']
(cdir/'README.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
print('Catalog crosswalks validated and overview refreshed:',len(ids),'capabilities')
