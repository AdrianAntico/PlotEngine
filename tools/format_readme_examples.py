"""Deterministic executable-example formatting; no runtime dependency.

Python verifies exact AST equality. R verifies parsed-language equality after only
removing redundant PlotEngine qualification and folding split literal paste0.
"""
from pathlib import Path
import argparse,ast,json,hashlib,subprocess,textwrap,tokenize,io
ROOT=Path(__file__).resolve().parents[1];EX=ROOT/'inst/examples/plotengine/readme'

def py_expr(n,level=0):
    pad=' '*level;flat=ast.unparse(n)
    if isinstance(n,ast.Constant)and isinstance(n.value,str)and len(pad+flat)>78:
        chunks=[n.value[i:i+58]for i in range(0,len(n.value),58)]
        return '(\n'+'\n'.join(pad+'    '+repr(x)for x in chunks)+'\n'+pad+')'
    if isinstance(n,ast.Call):
        head=ast.unparse(n.func);args=[(None,x)for x in n.args]+[(k.arg,k.value)for k in n.keywords]
        if not args or (head in ('print','range','len','str','list','dict') and len(pad+flat)<=78):return flat
        lines=[head+'(']
        for name,v in args:
            value=py_expr(v,level+4);prefix=('**'if name is None and isinstance(v,ast.Starred)else '')if name is None else name+'='
            lines.append(pad+'    '+prefix+value+',')
        return '\n'.join(lines+[pad+')'])
    if isinstance(n,(ast.List,ast.Tuple,ast.Set)):
        if len(pad+flat)<=72:return flat
        left,right=('(',')')if isinstance(n,ast.Tuple)else('{','}')if isinstance(n,ast.Set)else('[',']')
        return left+'\n'+'\n'.join(pad+'    '+py_expr(v,level+4)+','for v in n.elts)+'\n'+pad+right
    if isinstance(n,ast.Dict):
        if len(pad+flat)<=72:return flat
        return '{\n'+'\n'.join(pad+'    '+(('**'+py_expr(v,level+4))if k is None else py_expr(k,level+4)+': '+py_expr(v,level+4))+','for k,v in zip(n.keys,n.values))+'\n'+pad+'}'
    return flat

def python_format(code):
    original=ast.parse(code);lines=[]
    for n in original.body:
        if isinstance(n,ast.Assign):line=' = '.join(ast.unparse(t)for t in n.targets)+' = '+py_expr(n.value)
        elif isinstance(n,ast.Expr):line=py_expr(n.value)
        else:line=ast.unparse(n)
        lines.append(line)
    comments=[t.string for t in tokenize.generate_tokens(io.StringIO(code).readline) if t.type==tokenize.COMMENT]
    out=('\n'.join(comments)+'\n\n' if comments else '')+'\n\n'.join(lines)+'\n'
    assert ast.dump(ast.parse(out))==ast.dump(original),'Python formatting changed semantics'
    return out


def main():
    p=argparse.ArgumentParser();p.add_argument('--rscript',required=True);p.add_argument('--evidence',type=Path,required=True);a=p.parse_args();a.evidence.mkdir(parents=True,exist_ok=True)
    files=[ROOT/r['source'] for r in json.loads((EX/'MANIFEST.json').read_text())['examples']];original={f.name:subprocess.check_output(['git','show','HEAD:'+f.relative_to(ROOT).as_posix()],cwd=ROOT)for f in files};before={k:hashlib.sha256(v).hexdigest()for k,v in original.items()}
    saved=a.evidence/'original';saved.mkdir(exist_ok=True)
    for f in files:(saved/f.name).write_bytes(original[f.name])
    for f in files:
        if f.suffix!='.py':continue
        f.write_text(python_format(original[f.name].decode('utf-8')),encoding='utf-8',newline='\n')
    r=ROOT/'tools/format_readme_examples.R'
    result=subprocess.run([a.rscript,str(r),str(EX),str(a.evidence/'R-FORMATTING.json'),str(saved)],capture_output=True);(a.evidence/'R-FORMATTING.log').write_bytes(result.stdout+result.stderr);assert result.returncode==0,result.stderr.decode(errors='replace')
    records=[dict(source=f.relative_to(ROOT).as_posix(),before_sha256=before[f.name],after_sha256=hashlib.sha256(f.read_bytes()).hexdigest(),semantic_equivalence='exact Python AST; R parsed calls after redundant qualification removal and constant text split folding')for f in files]
    (EX/'FORMATTING.json').write_text(json.dumps(dict(programs=records),indent=2)+'\n')
if __name__=='__main__':main()
