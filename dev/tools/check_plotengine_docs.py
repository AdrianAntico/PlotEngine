"""Refuse corrupt generated text, broken local references and malformed disclosures."""
from pathlib import Path
import argparse,html,json,re,unicodedata
from html.parser import HTMLParser
from urllib.parse import unquote,urlsplit
ROOT=Path(__file__).resolve().parents[2]
CURRENT=['README.md','docs-site/docs/handbook.md','docs-site/source/GALLERY.md','docs-site/source/THEMES.md','docs-site/source/API.md','docs-site/source/docs/PUBLIC-API-WORKFLOWS.md','docs-site/source/docs/NATIVE-NAME-CONFIGURATION.md','docs-site/source/docs/NATIVE-DOMAINS.md','docs-site/source/docs/DISPLAY-PARAMS.md']
BAD=['\u00c3\u0192','\u00c3\u201a','\u00c2\u00b7','\u00e2\u20ac','\ufffd']
def text_integrity(text):
    found=[p for p in BAD if p in text]
    if found:raise ValueError('Known mojibake: '+repr(found))
def current_readme_api(text):
    """Current README teaching must not leak historical API inventory labels.

    Apply to the complete document (including fenced examples). Original-source
    metadata is checked for correspondence separately, not treated as usage.
    """
    patterns = [r'\b[A-Z][A-Za-z0-9]*Params\s*=\s*(?:list\s*\(|\[|\{)', r'\bDataZoomParams\s*\(\s*type\s*=', r'\bdisplay\s*=\s*(?:list\(|\{|[\"\'])', r'\bvi_[A-Za-z0-9_]+', r'\bchart\.update\b',
                r'\bLiveSession\.select\b', r'\blive\.relayout\b',
                r'\bselection_keys\b', r'\bdesigns?\s*=',
                r'spec and NativeChart record', r'NativeChart and NativeChart']
    schema_path=Path(__file__).resolve().parents[2]/'inst/schema/echarts-option-6.1.0.json'
    if schema_path.exists():
        constructors=json.loads(schema_path.read_text(encoding='utf-8'))['public_api']['constructors']
        old='(?:'+'|'.join(re.escape(n) for n in sorted(constructors,key=len,reverse=True))+')'
        patterns.extend([r'\b(?:pe\.|PlotEngine::)'+old+r'\b',
                         r'\b(?:formals|inspect\.signature)\(\s*(?:pe\.|PlotEngine::)?'+old+r'\s*\)',
                         r'\bformatter\s*=\s*(?:pe\.)?JS\s*\('])
    for pattern in patterns:
        match = re.search(pattern, text)
        if match:
            line = text.count('\n', 0, match.start()) + 1
            raise ValueError(f'Obsolete README API instruction at line {line}: {match.group()}')

def prose(text):
    return re.sub(r'^```[^\n]*\n.*?^```\s*$', '',text,flags=re.M|re.S)
def anchors(text):
    out=set(re.findall(r'<a\s+[^>]*id=[\"\']([^\"\']+)',text));seen={}
    for title in re.findall(r'^#{1,6}\s+(.+)$',prose(text),re.M):
        title=re.sub('<[^>]+>','',title);title=re.sub(r'\[([^]]+)\]\([^)]+\)',r'\1',title)
        slug=re.sub(r'[^\w\- ]','',html.unescape(title).lower()).replace(' ','-')
        n=seen.get(slug,0);seen[slug]=n+1;out.add(slug+('-'+str(n) if n else ''))
    return out
class Elements(HTMLParser):
    def __init__(self):super().__init__();self.links=[];self.stack=[]
    def handle_starttag(self,tag,attrs):
        a=dict(attrs)
        if tag in ('details','summary'):self.stack.append(tag)
        for name in ('href','src'):
            if a.get(name):self.links.append(a[name])
    def handle_endtag(self,tag):
        if tag in ('details','summary'):
            if not self.stack or self.stack.pop()!=tag:raise ValueError('Malformed '+tag)
class Disclosures(HTMLParser):
    """Validate the supported GitHub details/summary subset without scripts or CSS."""
    def __init__(self):
        super().__init__();self.frames=[];self.in_summary=False;self.label='';self.count=0;self.maximum=0;self.ids=set()
    def handle_starttag(self,tag,attrs):
        attrs=dict(attrs)
        if 'id' in attrs:
            if attrs['id'] in self.ids:raise ValueError('Duplicate explicit anchor: '+attrs['id'])
            self.ids.add(attrs['id'])
        if tag=='details':
            if self.in_summary:raise ValueError('Disclosure inside summary')
            if 'open' in attrs:raise ValueError('README disclosures must initially be collapsed')
            self.frames.append(0);self.count+=1;self.maximum=max(self.maximum,len(self.frames))
        elif tag=='summary':
            if not self.frames or self.in_summary or self.frames[-1]:raise ValueError('Invalid or repeated summary')
            self.frames[-1]+=1;self.in_summary=True;self.label=''
    def handle_data(self,data):
        if self.in_summary:self.label+=data
    def handle_endtag(self,tag):
        if tag=='summary':
            if not self.in_summary or not self.label.strip():raise ValueError('Empty or unmatched summary')
            self.in_summary=False
        elif tag=='details':
            if not self.frames or self.in_summary or self.frames.pop()!=1:raise ValueError('Disclosure needs exactly one summary')
    def finish(self):
        if self.frames or self.in_summary:raise ValueError('Unclosed disclosure')
        if self.maximum>3:raise ValueError('README disclosure depth exceeds three')
        return {'disclosures':self.count,'maximum_depth':self.maximum}

def check_readme_disclosures(text):
    parser=Disclosures();parser.feed(prose(text))
    automatic=anchors(re.sub(r'<a\b[^>]*>','',text))
    overlap=parser.ids & automatic
    if overlap:raise ValueError('Explicit anchor duplicates heading: '+', '.join(sorted(overlap)))
    return parser.finish()

def check_documents(root=ROOT,files=CURRENT):
    root=Path(root);errors=[];count=0
    for relative in files:
        path=root/relative
        try:
            text=path.read_text(encoding='utf-8');text_integrity(text);body=prose(text)
            if relative=='docs-site/docs/handbook.md':
                current_readme_api(text);check_readme_disclosures(text)
            parser=Elements();parser.feed(body)
            if parser.stack:raise ValueError('Unclosed disclosure tags')
            links=parser.links+re.findall(r'!?\[[^]\n]*\]\(([^)\n]+)\)',body)
            for link in links:
                link=html.unescape(link.strip().strip('<>'));parts=urlsplit(link)
                if parts.scheme or parts.netloc:continue
                target=((root if relative=="docs-site/docs/handbook.md" else path.parent)/unquote(parts.path)).resolve() if parts.path else path
                if not target.exists():errors.append(relative+': missing '+link);continue
                count+=1
                if parts.fragment and target.suffix=='.md' and unquote(parts.fragment) not in anchors(target.read_text(encoding='utf-8')):
                    errors.append(relative+': missing anchor '+link)
        except (ValueError,UnicodeError)as ex:errors.append(relative+': '+str(ex))
    if errors:raise ValueError('\n'.join(errors))
    result={'documents':list(files),'local_references':count,'errors':[]};print(json.dumps(result));return result
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--root',type=Path,default=ROOT);a=p.parse_args();check_documents(a.root)
