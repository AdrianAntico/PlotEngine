"""Resolve pinned TypeScript generic option projections; no runtime authority."""
import re
import extract_echarts_option_schema as parser

class NativeGenerics:
    def __init__(self,declarations):
        self.declarations=declarations;self.cache={}
        self.property_lookup=None;self.constant_type=None
    def literal_keys(self,text,seen=()):
        text=parser.unwrap_parens(text.strip())
        if text in seen:return []
        parts=parser.split_top(text,'|')
        if len(parts)>1:return list(dict.fromkeys(k for p in parts for k in self.literal_keys(p,seen+(text,))))
        literal=re.fullmatch(r"['\"]([^'\"]+)['\"]",text)
        if literal:return [literal.group(1)]
        indexed=re.fullmatch(r'\(?typeof\s+([A-Za-z_$][A-Za-z0-9_$]*)\)?\s*\[number\]',text)
        if indexed and self.constant_type:
            rhs=self.constant_type(indexed.group(1))
            if rhs:
                rhs=re.sub(r'^readonly\s+','',rhs.strip())
                if rhs.startswith('[') and rhs.endswith(']'):
                    return [k for part in parser.split_top(rhs[1:-1],',') for k in self.literal_keys(part,seen+(text,))]
        alias=self.alias(text)
        if alias!=text:return self.literal_keys(alias,seen+(text,))
        if text.startswith('keyof '):return list(self.properties(text[6:],seen+(text,)))
        return []
    def bindings(self,expr):
        generic=re.fullmatch(r'([A-Za-z_$][A-Za-z0-9_$]*)\s*<(.*)>',expr,re.S)
        name=generic.group(1) if generic else expr
        args=parser.split_top(generic.group(2),',') if generic else []
        out={}
        for i,param in enumerate(self.declarations.get(name,{}).get('type_parameters',[])):
            key=re.match(r'[A-Za-z_$][A-Za-z0-9_$]*',param).group(0);parts=parser.split_top(param,'=')
            bound=re.split(r'\bextends\s+',parts[0],maxsplit=1)
            out[key]=args[i].strip() if i<len(args) else parts[-1].strip() if len(parts)>1 else bound[-1].strip() if len(bound)>1 else key
        return out
    def alias(self,expr):
        if not re.fullmatch(r'[A-Za-z_$][A-Za-z0-9_$]*(?:\s*<.*>)?',expr,re.S):return expr
        name=parser.base_name(expr);decl=self.declarations.get(name,{})
        rhs=decl.get('rhs')
        if not rhs or rhs.lstrip().startswith('{'):return expr
        return self.substitute(rhs,self.bindings(expr))
    def substitute(self,text,bindings):
        for key,value in bindings.items():text=re.sub(r'\b'+re.escape(key)+r'\b','('+value+')',text)
        return text
    def expand(self,text,seen=()):
        text=parser.unwrap_parens(text.strip())
        if text in seen:return text
        bottom=re.fullmatch(r'(.+?)\s+extends\s+never\s*\?\s*never\s*:\s*(.+)',text,re.S)
        if bottom:
            subject=parser.unwrap_parens(bottom.group(1).strip())
            if subject=='never':return 'never'
            if subject in self.declarations or subject in ('number','string','boolean'):return self.expand(bottom.group(2),seen+(text,))
        conditional=re.fullmatch(r"['\"]([^'\"]+)['\"]\s+extends\s+keyof\s+(.+?)\s*\?\s*(.+)\s*:\s*(.+)",text,re.S)
        if conditional:
            key,target,yes,no=conditional.groups();props=self.properties(target,seen+(text,))
            target=parser.unwrap_parens(target.strip())
            declared=self.declarations.get(target,{})
            known=bool(props) or target.startswith('{') or declared.get('rhs','').strip()=='{}'
            if known:return self.expand(yes if key in props else no,seen+(text,))
        parts=parser.split_top(text,'|')
        if len(parts)>1:return ' | '.join('('+self.expand(p,seen+(text,))+')' for p in parts)
        parts=parser.split_top(text,'&')
        if len(parts)>1:return ' & '.join('('+self.expand(p,seen+(text,))+')' for p in parts)
        indexed=re.fullmatch(r"(.*)\[['\"]([^'\"]+)['\"]\]",text,re.S)
        if indexed:
            prop=self.properties(indexed.group(1),seen).get(indexed.group(2))
            if prop:return self.expand(prop,seen+(text,))
        return text
    def combine(self,groups,operator):
        keys={}
        for group in groups:
            for key,value in group.items():
                if key in keys and keys[key]!=value:keys[key]='('+keys[key]+') '+operator+' ('+value+')'
                else:keys[key]=value
        return keys
    def properties(self,text,seen=()):
        text=parser.unwrap_parens(text.strip())
        if text in seen or len(seen)>30:return {}
        if text in self.cache:return self.cache[text]
        parts=parser.split_top(text,'|')
        if len(parts)>1:return self.combine([self.properties(p,seen+(text,)) for p in parts],'|')
        parts=parser.split_top(text,'&')
        if len(parts)>1:return self.combine([self.properties(p,seen+(text,)) for p in parts],'&')
        expanded=self.expand(text,seen)
        if expanded!=text:return self.properties(expanded,seen+(text,))
        if text.startswith('{') and text.endswith('}'):
            node=parser.parse_object_body(text[1:-1],{},'__generic__')
            return {k:s['native_type'] for k,s in node['keys'].items() if s.get('native_type')}
        generic=re.fullmatch(r'([A-Za-z_$][A-Za-z0-9_$]*)\s*<(.*)>',text,re.S)
        name=generic.group(1) if generic else text
        arguments=parser.split_top(generic.group(2),',') if generic else []
        if name in ('Omit','Pick') and len(arguments)==2:
            props=self.properties(arguments[0],seen+(text,));keys=self.literal_keys(arguments[1])
            if name=='Pick' and self.property_lookup:
                for key in keys:
                    if key not in props:
                        value=self.property_lookup(parser.base_name(arguments[0]),key)
                        if value:props[key]=value
            return {k:v for k,v in props.items() if (k in keys)==(name=='Pick')}
        if name=='ExtendPropertyType' and len(arguments)==3:
            base=self.properties(arguments[0],seen+(text,));special=self.properties(arguments[2],seen+(text,))
            return {key:'('+value+') | ('+arguments[1]+')'+(' | ('+special[key]+')' if key in special else '') for key,value in base.items()}
        if name in ('Partial','Required','Readonly') and len(arguments)==1:return self.properties(arguments[0],seen+(text,))
        declaration=self.declarations.get(name)
        if not declaration:return {}
        bindings={}
        for i,param in enumerate(declaration.get('type_parameters',[])):
            key=re.match(r'[A-Za-z_$][A-Za-z0-9_$]*',param).group(0)
            default=parser.split_top(param,'=')
            bound=re.split(r'\bextends\s+',default[0],maxsplit=1)
            bindings[key]=arguments[i].strip() if i<len(arguments) else default[-1].strip() if len(default)>1 else bound[-1].strip() if len(bound)>1 else key
        own={k:self.expand(self.substitute(v['native_type'],bindings),seen+(text,)) for k,v in declaration.get('keys',{}).items() if v.get('native_type')}
        parents=declaration.get('extends_expressions') or declaration.get('extends',[])
        groups=[self.properties(self.substitute(p,bindings),seen+(text,)) for p in parents]
        if declaration.get('rhs'):
            rhs=self.substitute(declaration['rhs'],bindings)
            if rhs!=text:groups.append(self.properties(rhs,seen+(text,)))
        out=self.combine(groups,'&');out.update(own);self.cache[text]=out;return out
