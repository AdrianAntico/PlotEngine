// Field charts use a fixed annotation grid. Fit the entire live canvas, including
// its axes, then use the chart projection for hit testing in design pixels.
let fieldChart;
function fitField() {
  const view = data[key];
  if (!view?.live) return;
  const width = Math.min($("field").clientWidth, view.width * 1.4);
  const scale = width / view.width;
  $("field").style.height = view.height * scale + "px";
  $("fieldPlot").style.transform = "scale(" + scale + ")";
  $("fieldPlot").style.left = ($("field").clientWidth - width) / 2 + "px";
}
window.addEventListener("resize", fitField);

function showReading(text, x, y) {
  const tip=$("reading");
  if (text !== tip.textContent) tip.textContent = text;
  tip.hidden=false;
  tip.style.left = Math.max(6,Math.min(innerWidth-tip.offsetWidth-6,x+14))+"px";
  tip.style.top = (y>tip.offsetHeight+22 ? y-tip.offsetHeight-14 : y+14)+"px";
}

function inspectMarks(chart, option, routeRows) {
  const targets = [];
  const tip = $("reading");
  for (const [idx, s] of option.series.entries()) {
    const project = value => chart.convertToPixel({seriesIndex:idx}, value);
    if (s.atlasLabel && s.type === "line") {
      // The whole column or spoke can be inspected, even near its baseline.
      const [a,b] = s.data.map(project);
      targets.push({a,b,label:s.atlasLabel});
    } else if (s.atlasLabel || s.atlasLabels) {
      s.data.forEach((item,i) => {
        const [a,b] = item.coords ? item.coords.map(project) : [project(item.value || item)];
        const size = item.symbolSize || s.symbolSize;
        targets.push({a,b,label:s.atlasLabel || s.atlasLabels[i],
          box:s.symbol==="rect" ? size : null});
      });
    }
  }
  if (routeRows) {
    const dots = option.series.filter(s=>s.type==="scatter").slice(0,-1).reverse();
    routeRows.forEach(([dest,am,n,early,pm,m,late],i)=>{
      targets.push({a:dots[i].data[0],
        label:dest+" · "+early.toFixed(2)+"% morning → "+late.toFixed(2)+"% evening\n"+
              am+"/"+n+" and "+pm+"/"+m+" late departures"});
    });
  }
  if (!targets.length) return;
  const host = chart.getDom();
  function hide() { tip.hidden = true; }
  function read(event) {
    const bounds = host.getBoundingClientRect();
    const scale = bounds.width / chart.getWidth();
    const x = (event.clientX - bounds.left) / scale;
    const y = (event.clientY - bounds.top) / scale;
    let best = (10 / scale)**2, text;
    for (const {a,b,label,box} of targets) {
      let dx = x-a[0], dy = y-a[1];
      if (b) {
        const u = b[0]-a[0], v = b[1]-a[1];
        const t = Math.max(0,Math.min(1,(dx*u+dy*v)/(u*u+v*v || 1)));
        dx -= t*u; dy -= t*v;
      }
      if (box) {
        if (Math.abs(dx)>box[0]/2+.5 || Math.abs(dy)>box[1]/2+.5) continue;
      }
      const distance = box ? 0 : dx*dx+dy*dy;
      if (distance < best) { best=distance; text=label; }
    }
    if (!text) return hide();
    showReading(text,event.clientX,event.clientY);
  }
  host.onpointermove=read;
  host.onpointerdown=read;
  host.onpointerleave=hide;
}
window.addEventListener("scroll",()=>{$("reading").hidden=true},true);

function drawField(view) {
  const el = $("fieldPlot");
  el.style.width=view.width+"px";
  el.style.height=view.height+"px";
  fitField();
  fieldChart=echarts.init(el,null,{devicePixelRatio:Math.max(2,devicePixelRatio)});
  const option=view.live;
  if (key==="power") {
    option.tooltip={...option.tooltip,trigger:"item",confine:true,renderMode:"richText",
      formatter:p=>p.name+" · "+Number(p.value).toLocaleString("en-US")+" TWh"};
    option.series[0].emphasis={focus:"adjacency"};
  } else {
    option.tooltip={show:false};
  }
  fieldChart.setOption(option);
  if (key==="terrain") {
    let pointer;
    el.onpointermove=e=>{pointer=e};
    el.onpointerleave=()=>{$("reading").hidden=true};
    fieldChart.on("mouseover", p=>{
      if (pointer && p.dataIndex!=null)
        showReading(option.series[0].atlasLabels[p.dataIndex],pointer.clientX,pointer.clientY);
    });
    fieldChart.on("mouseout",el.onpointerleave);
  } else if (key!=="power") inspectMarks(fieldChart,option);
}
