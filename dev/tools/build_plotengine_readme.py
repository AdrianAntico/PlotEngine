"""Build the fixed ten workflows from their maintained executable programs.

The programs in inst/examples/plotengine are the authoring source. The
comprehensive README is generated separately by build_readme_m6.py. Keeping
one program per example prevents obsolete API templates from being re-emitted.
"""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[2]
EX=ROOT/'inst/examples/plotengine'

def render():
    manifest=json.loads((EX/'MANIFEST.json').read_text(encoding='utf-8'))
    output=['# PlotEngine public API workflows','','[Visual atlas](../../../README.md) / [Families](../GALLERY.md) / [Themes](../THEMES.md)','']
    for index in range(1,11):
        rows=[r for r in manifest if r.get('workflow')==index]
        if {r['language'] for r in rows}!={'r','python'}:raise ValueError('Missing bilingual workflow '+str(index))
        first=rows[0]
        output+=['## '+str(index)+'. '+first['title'],'',first.get('note',''),'']
        for language,label in [('r','R / data.table'),('python','Python / Polars')]:
            row=next(r for r in rows if r['language']==language)
            code=(EX/row['path']).read_text(encoding='utf-8').strip()
            output+=['<details>','<summary>'+label+' - complete independent program</summary>','','```'+language,code,'```','','[Executable source](../../../inst/examples/plotengine/'+row['path']+')','','</details>','']
    return '\n'.join(output).rstrip()+'\n'

def main():
    text=render()
    from check_plotengine_docs import current_readme_api,text_integrity
    current_readme_api(text);text_integrity(text)
    (ROOT/'docs-site/source/docs/PUBLIC-API-WORKFLOWS.md').write_text(text,encoding='utf-8',newline='\n')
    print('Generated ten bilingual workflows from unchanged maintained programs')

if __name__=='__main__':main()
