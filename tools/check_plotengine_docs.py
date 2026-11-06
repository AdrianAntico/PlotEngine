"""Refuse corrupt generated text, broken local references and malformed disclosures."""
from pathlib import Path
import argparse,html,json,re,unicodedata
from html.parser import HTMLParser
from urllib.parse import unquote,urlsplit
ROOT=Path(__file__).resolve().parents[1]
CURRENT=['README.md','GALLERY.md','THEMES.md','API.md','docs/PUBLIC-API-WORKFLOWS.md','docs/NATIVE-NAME-CONFIGURATION.md']
BAD=['\u00c3\u0192','\u00c3\u201a','\u00c2\u00b7','\u00e2\u20ac','\ufffd']
def text_integrity(text):
    found=[p for p in BAD if p in text]
    if found:raise ValueError('Known mojibake: '+repr(found))
def current_readme_api(text):
    """Current README teaching must not leak historical API inventory labels.

    Apply to the complete document (including fenced examples). Original-source
    metadata is checked for correspondence separately, not treated as usage.
    """
    patterns = [r'\bvi_[A-Za-z0-9_]+', r'\bchart\.update\b',
                r'\bLiveSession\.select\b', r'\blive\.relayout\b',
                r'\bselection_keys\b', r'\bdesigns?\s*=',
                r'spec and NativeChart record', r'NativeChart and NativeChart']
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
def check_documents(root=ROOT,files=CURRENT):
    root=Path(root);errors=[];count=0
    for relative in files:
        path=root/relative
        try:
            text=path.read_text(encoding='utf-8');text_integrity(text);body=prose(text)
            if relative=='README.md':current_readme_api(text)
            parser=Elements();parser.feed(body)
            if parser.stack:raise ValueError('Unclosed disclosure tags')
            links=parser.links+re.findall(r'!?\[[^]\n]*\]\(([^)\n]+)\)',body)
            for link in links:
                link=html.unescape(link.strip().strip('<>'));parts=urlsplit(link)
                if parts.scheme or parts.netloc:continue
                target=(path.parent/unquote(parts.path)).resolve() if parts.path else path
                if not target.exists():errors.append(relative+': missing '+link);continue
                count+=1
                if parts.fragment and target.suffix=='.md' and unquote(parts.fragment) not in anchors(target.read_text(encoding='utf-8')):
                    errors.append(relative+': missing anchor '+link)
        except (ValueError,UnicodeError)as ex:errors.append(relative+': '+str(ex))
    if errors:raise ValueError('\n'.join(errors))
    result={'documents':list(files),'local_references':count,'errors':[]};print(json.dumps(result));return result
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--root',type=Path,default=ROOT);a=p.parse_args();check_documents(a.root)
