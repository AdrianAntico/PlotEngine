"""Measure selection to content in the browser without locator/scroll overhead."""
from pathlib import Path
import json, sys, statistics
from playwright.sync_api import sync_playwright

path=Path(sys.argv[1]).resolve()
with sync_playwright() as pw:
    browser=pw.chromium.launch()
    p=browser.new_page(offline=True,viewport={'width':1440,'height':2400})
    errors=[]
    p.on('pageerror',lambda e:errors.append(str(e)))
    probe="""{
      if (parent!==window) {
        // Respond to a probe only when this panel's rendered content matches.
        let token=0
        addEventListener('message',e=>{
          const probe=e.data?.probe
          if(e.source!==parent||!probe)return
          token=probe.id
          requestAnimationFrame(function check(){
            if(token!==probe.id)return
            const kind=probe.kind
            const ok=kind==='TableEngine'?
              document.querySelector('.ag-row[row-index="0"] [col-id="'+probe.key+'"]')?.innerText===probe.cell:
              kind==='DiagramEngine'?probe.nodes.every(label=>[...document.querySelectorAll('.react-flow__node')].some(n=>n.textContent.includes(label))):
              document.body.innerText.includes(probe.text)&&document.body.innerText.includes('1,111,901')
            if(!ok)return requestAnimationFrame(check)
            requestAnimationFrame(()=>parent.postMessage({paint:kind,id:token},'*'))
          })
        })
      }
    }"""
    if "--trace-grid" in sys.argv[2:]:
        probe = probe.replace("if (parent!==window) {", "if (parent!==window) {\n" +
                              Path(__file__).with_name("trace_grid.js").read_text(encoding="utf8"))
    p.goto(path.as_uri())
    p.wait_for_function("D.pool && live.size")
    p.locator('nav a').last.click()
    p.wait_for_function("page===6")
    p.evaluate("""probe=>{
      D.pool=D.pool.map(x=>x.replace("// Runs inside a sandboxed companion",()=>probe+"\\n// Runs inside a sandboxed companion"))
      window.samples=[]
      const board=document.getElementById('board')
      board.addEventListener('change',()=>{
        samples.push({id:+board.value,start:performance.now()})
      },true)
      window.addEventListener('message',e=>{
        const t=samples.at(-1)
        if(!t)return
        if(e.data?.timing)t.stages=e.data.timing
        const frames=[...document.querySelectorAll('#host iframe')]
        if(!frames.some(f=>f.contentWindow===e.source))return
        if(e.data?.paint && e.data.id===t.id)t[e.data.paint]=performance.now()-t.start
        if(!e.data?.dimensions||!e.data.peReader||t.data)return
        t.data=performance.now()-t.start
        document.getElementById('host').scrollIntoView({block:'end'})
        const [,record,parts]=D.boards[t.id]
        const [text,diagram,rows]=parts.map(part=>{
          const line=part.map(i=>D.pool[i]).find(l=>l.startsWith('</script><div data-te-mount>')||l.startsWith('</script><div data-de-mount>')||l.startsWith('<script type="application/json" id="te-grid-payload">'))
          return JSON.parse(line.split('<script type="application/json" ')[1].split('>').slice(1).join('>').split('</script>')[0])
        })
        const key=rows.columns[2].id
        for(const f of frames)f.contentWindow.postMessage({probe:{id:t.id,kind:f.dataset.peReader,key,cell:rows.text[key][0],
          text:text.content.content[1].content[0].text,nodes:diagram.nodes.map(n=>n.label)}},'*')
        requestAnimationFrame(function check(){
          const elements=[...document.querySelectorAll('#host .plotengine')]
          if(!record.charts.every(({value},i)=>{
            const actual=echarts.getInstanceByDom(elements[i]).getOption().dataset[0].source
            return Object.entries(value.option.dataset[0].source).every(([key,values])=>values.every((v,j)=>v===actual[key]?.[j]||Math.abs(v-actual[key]?.[j])<1e-7))
          }))return requestAnimationFrame(check)
          requestAnimationFrame(()=>t.PlotEngine=performance.now()-t.start)
        })
      })
    }""",probe)
    for i in range(30):
        p.locator('#board').select_option(str(i))
        p.wait_for_function("()=>['TableEngine','TextEngine','DiagramEngine','PlotEngine'].every(k=>samples.at(-1)[k])",timeout=4000)
        if i in [0,1,12,24]:print(p.evaluate("samples.at(-1)"),flush=True)
    result=p.evaluate('samples')
    for r in result:
        r['all']=max(v for k,v in r.items() if k.endswith('Engine'))
    assert not errors,errors
    path.with_name('grid-trace.json' if '--trace-grid' in sys.argv[2:] else 'paint.json').write_text(json.dumps(result,indent=2))
    for k in ('data','PlotEngine','TableEngine','TextEngine','DiagramEngine','all'):
        vals=[r[k] for r in result]
        print(k, round(statistics.median(vals)),round(sum(vals)))
    browser.close()
