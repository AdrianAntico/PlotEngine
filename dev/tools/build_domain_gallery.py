"""Generate the source-bound additional plot-type gallery; preserve the original atlas."""
from pathlib import Path
import argparse,hashlib,json
ROOT=Path(__file__).resolve().parents[2]
EX=ROOT/'inst/examples/plotengine/domains'
MARK='<!-- native-domains-gallery -->'
DISPLAY={'GroupedBars':'Grouped bars','StackedBars':'Stacked bars','StackedAreas':'Stacked areas','StepLines':'Step lines','SmoothLines':'Smooth lines'}

def index(prefix='', heading='## Expanded plot types'):
    catalog=json.loads((EX/'CAPABILITIES.json').read_text(encoding='utf-8'))
    lines=[heading,'','12 additional named plot types use shared native engines. Grouped, stacked, stepped and smoothed charts are parameters of Bars, Areas and Lines. [Full-size views, complete R/Python programs and bounds]('+prefix+'docs-site/source/docs/NATIVE-DOMAINS.md). Geographic examples use a locally bundled Natural Earth 110m country map. SVG maps are not accepted. No online map service is required.','','| Geographic | Native flow and symbols | Matrix and polar | Grouped, stacked, stepped, smoothed |','| --- | --- | --- | --- |']
    groups=[['Choropleth','GeoPoints','GeoBubbles','GeoRoutes'],['ThemeRiver','PictorialBar','EffectScatter','FlowGL'],['MatrixHeatmap','PolarLines','PolarBars','PolarScatter'],['GroupedBars','StackedBars','StackedAreas','StepLines','SmoothLines']]
    for i in range(5):
        cells=[]
        for group in groups:
            if i>=len(group):cells.append('');continue
            name=group[i];label=DISPLAY.get(name,name);src=prefix+'man/figures/domains/'+name+'-python.png';link=prefix+'docs-site/source/docs/NATIVE-DOMAINS.md#'+name.lower()
            cells.append('<a href="'+link+'"><img src="'+src+'" width="172" alt="'+label+' installed native preview"></a><br>[`'+label+'`]('+link+')')
        lines.append('| '+' | '.join(cells)+' |')
    lines+=['','[Capability ledger]('+prefix+'inst/examples/plotengine/domains/CAPABILITIES.json): 28 distinct native series rendering types across the established adapters and this expansion; 45 named public plot constructors (33 families plus 12 domain constructors). Source-specific qualification and remaining outcomes are recorded separately.','']
    return '\n'.join(lines)

def guide():
    c=json.loads((EX/'CAPABILITIES.json').read_text(encoding='utf-8'))
    lines=['# Supplied-data native domains','','[README](../../../README.md) / [Gallery](../GALLERY.md) / [Source-to-capability ledger](../../../inst/examples/plotengine/domains/CAPABILITIES.json)','','These are actual installed R and Python outputs. Construction keeps supplied values authoritative. Typed Params customize native presentation; partial Params inherit the constructor’s coordinate defaults. None/NULL as a constructor configuration argument means no additional configuration; explicit clearing inside Params and subsequent Update follows the existing typed lifecycle.','','MapDefinition is a detached local GeoJSON resource, not an application-global map registry. It supports named Polygon/MultiPolygon FeatureCollections in longitude/latitude, with content-addressed native identity. The geographic examples use Natural Earth 110m admin-0 countries, bundled in this package and dedicated to the public domain by Natural Earth. Properties are reduced to name and coordinates are rounded to 3 decimal degrees. The synthetic three-region CC0 fixture remains for contract tests and is not a country. SVG maps and executable projections are intentionally unsupported. Unknown regions, duplicate choropleth rows and invalid geographic coordinates refuse. No runtime map service is used.','','ThemeRiver requires a complete supplied x/category grid and nonnegative magnitudes. Typed dates/datetimes select native time axes; numeric ordered x selects a value axis. Textual dates require explicit SingleAxisParams(type="time"). Missing observations are never filled with zero. MatrixHeatmap consumes supplied cells, not correlations. Polar angles default to degrees over 0–360. GeoBubbles maps one supplied magnitude to both a native diameter range and a color ramp; diameter is not area or a newly computed observation. Stacks never normalize. Lines(smooth=TRUE) is graphical interpolation, not fitting.','','FlowGL uses the locally bundled GL extension and native continuous particle advection over supplied vector components. Its graphical interpolation/trajectories are not scientific estimates. Actual native particles can remain model_applied indefinitely; wait_painted/Snapshot completion is not promised for continuous animation. No completion acknowledgment is fabricated. Static PNG export of GL is not newly qualified.','','The new native-domain R objects retain their supplied table in supplied_data. Python charts expose data(). Grouped, stacked, stepped and smoothed demonstrations keep the Bars, Areas and Lines retained representation. Save/Open and HTML Export are verified in both hosts. Native map selection is distinct from arbitrary linked scientific identities; universal linked selection and atomic camera/zoom capture are not claimed.','','## Customize, compose and continue','','Use SeriesParams for compatible native presentation, matching coordinate Params for domains/axes and TitleParams for headings. Constructor-owned data and coordinate resource identities cannot be replaced through a style object. Display composes these ordinary charts. Update applies retained/targeted presentation through the existing lifecycle; use explicit full replacement when replacing native-domain observations. The new constructors do not silently reroute a presentation update through data resend.','']
    for row in c['types']:
        name=row['name'];title=DISPLAY.get(name,name);lines+=['## '+title,'','<a id="'+name.lower()+'"></a>','',row['purpose'],'',row['bounds'],'','[![Installed '+title+' Python](../../../'+row['images']['python']+')](../../../'+row['images']['python']+')','']
        for lang in ['python','r']:
            code=(ROOT/row[lang]).read_text(encoding='utf-8')
            lines+=['<details>','<summary>'+('Python / Polars' if lang=='python' else 'R / data.table')+' — complete '+title+' program</summary>','','```'+lang,code.rstrip(),'```','']
            if lang=='r':lines+=['![Installed '+title+' R](../../../'+row['images']['r']+')','']
            lines+=['</details>','']
    lines+=['## Reproduce','','Install the current R source package and Python wheel into isolated libraries. Run each independent program under inst/examples/plotengine/domains, then Export(chart, directory). The maintained browser driver dev/tools/qualify_native_domains.js accepts CASES and OUTPUT substitutions, uses actual native readback and screenshots, and checks exact binary64 values and stable chart instances through 1100 → 390 → 768 → 1100 widths. FlowGL is checked through its native particle surface instead of a fictitious finished event. Regenerate this page with python dev/tools/build_domain_gallery.py, then run python dev/tools/build_readme_m6.py.','','Only implemented and source-bound evidence is counted. The ledger explicitly lists the remaining custom-series, advanced interval/statistical and expanded GL work; generic NativeChart access does not qualify a missing named plot type.','']
    return '\n'.join(lines)

def main():
    args=argparse.ArgumentParser();args.add_argument('--check',action='store_true');opts=args.parse_args()
    outputs={ROOT/'docs-site/source/docs/NATIVE-DOMAINS.md':guide()}
    gallery=(ROOT/'docs-site/source/GALLERY.md').read_text(encoding='utf-8').split(MARK)[0].rstrip()+'\n\n'+MARK+'\n\n'+index('../../').replace('../../docs-site/source/docs/', 'docs/')
    outputs[ROOT/'docs-site/source/GALLERY.md']=gallery
    for file,text in outputs.items():
        if opts.check:
            if file.read_text(encoding='utf-8')!=text:raise ValueError('Native gallery drift: '+str(file))
        else:file.write_text(text,encoding='utf-8',newline='\n')
    print('17 native-domain gallery entries; 34 independent programs retained')

if __name__=='__main__':main()
