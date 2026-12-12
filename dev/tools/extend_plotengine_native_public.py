"""Source-backed public native flags omitted from bundled TypeScript declarations.

These enrich the existing authority; they do not change or replace the renderer.
"""
import hashlib

def apply_supported_public_fields(schema,root):
    guide='https://echarts.apache.org/handbook/en/basics/release-note/v6-upgrade-guide/'
    renderer=root/'inst/htmlwidgets/lib/echarts-6.1.0/echarts.min.js'
    assert 'richInheritPlainLabel' in renderer.read_text(encoding='utf-8')
    spec={'kinds':['boolean'],'refs':[],'array':False,'any':False,'native_type':'boolean',
          'value_domains':{'boolean':None},'accepted_shapes':[{'kind':'boolean'}],
          'description':'Whether rich label text inherits the corresponding plain label styles (native ECharts 6 behavior). False restores independent rich styling. This is a documented native flag omitted from the shipped TypeScript declaration.',
          'source_documentation':guide}
    changed=[]
    for name,record in schema['nodes'].items():
        if record.get('public_projection_of'):continue
        keys=record.get('keys',{})
        if name in ('ECBasicOption','ECUnitOption','EChartsOption') or 'rich' in keys:
            keys['richInheritPlainLabel']=dict(spec);changed.append(name)
    schema.setdefault('extensions',{})['documented_public_rich_inheritance']={
        'native_version':'6.1.0','native_property':'richInheritPlainLabel','contexts':changed,
        'documentation':guide,'renderer_sha256':hashlib.sha256(renderer.read_bytes()).hexdigest(),
        'type_declaration_gap':True,'renderer_modified':False,'runtime_qualification':'pending focused native rich-label witness'}
