(function(){
  // The source is resolved at click time so Update and zoom never stale the table.
  let viewNumber = 0;
  function displayName(value, fallback) {
    const label = String(value || "");
    return !label || label.includes("\0") ? fallback : label.replace(/_/g, " ");
  }

  function chartRows(chart, layout) {
    const models = chart.getModel().getSeries();
    const headers = [], vectors = [], roles = [], seen = new Map();
    let count = 0;
    function append(names, fields, rows) {
      const used = new Set();
      const columns = names.map((name,i) => {
        let label = name, k = 2;
        while (used.has(label)) label = name+" ("+(k++)+")";
        used.add(label);
        if (!seen.has(label)) {
          headers.push(label);
          roles.push(fields[i]);
          vectors.push([]);
          seen.set(label,vectors.length-1);
        }
        return vectors[seen.get(label)];
      });
      for (const row of rows) {
        columns.forEach((col,j) => {col[count] = row[j];});
        count++;
      }
    }
    const heat = models.length===1 && models[0].subType==="heatmap";
    const compare = models.length>1 && models.every(m=>["line","bar"].includes(m.subType));
    const series = [], pivot = new Map(), visits = new Map();
    let xName, yName;
    for (const model of models) {
      const data = model.getRawData(), s = model.option;
      const axes = ["x","y"].map(k=>model.coordinateSystem?.type==="cartesian2d" ?
        model.coordinateSystem.getAxis(k) : null);
      const dims = data.dimensions;
      const coords = ["x","y"].map((k,i)=>{
        const mapped = dims.indexOf(data.mapDimensionsAll(k)[0]);
        return mapped<0 ? i : mapped;
      });
      const names = axes.map((axis,i)=>displayName(axis?.model.get("name"),
        displayName(dims[coords[i]], i ? "Y" : "X")));
      const label = displayName(s.name, "Series "+(model.seriesIndex+1));
      const raw = i=>data.getRawDataItem(i);
      const unwrap = item=>item?.value !== undefined ? item.value : item;
      const first = unwrap(raw(0));
      const dataset = s.data == null;
      const scalar = !dataset && !Array.isArray(first) && !ArrayBuffer.isView(first);
      const horizontal = !heat && axes[1]?.type==="category" && axes[0]?.type!=="category";
      const category = horizontal ? 1 : 0, measure = 1-category;
      const rows = [];
      const scatter = ["scatter","effectScatter"].includes(model.subType);
      const positions = [...coords];
      if (model.subType==="candlestick") {
        names.splice(0,2,axes[0]?.model.get("name") || "Date","Open","Close","Low","High");
        positions.splice(0,2,0,1,2,3);
      }
      const extras = [];
      if (!compare && !heat && !scalar) {
        const length = Array.isArray(first) ? first.length : dims.length;
        for(let j=0;j<length;j++) if (!positions.includes(j)) {
          positions.push(j);
          const size = data.mapDimensionsAll("symbolSize").includes(dims[j]);
          extras.push(displayName(dims[j],size || scatter && j===2 ? "Size" : "Value "+(j+1)));
        }
      }
      const group = models.length>1 && !compare;
      for(let i=0;i<data.count();i++) {
        const item=raw(i), value=unwrap(item);
        const cells = scalar ? [] : positions.map(j=>Array.isArray(value)||ArrayBuffer.isView(value) ?
          value[j] : value?.[dims[j]]);
        if (model.subType==="candlestick" && cells.length===4) {
          cells.unshift(axes[0]?.model.getCategories?.()?.[i] ?? i+1);
        }
        if (scalar) {
          cells[category]=item?.name ?? axes[category]?.model.getCategories?.()?.[i] ?? i+1;
          cells[measure]=value;
        }
        axes.forEach((axis,j)=>{
          const x=cells[j];
          if(axis?.type==="category" && Number.isInteger(x) && !scalar)
            cells[j]=axis.model.getCategories()[x] ?? x;
        });
        if (heat || compare) {
          xName=names[category]; yName=names[measure];
          const x=cells[category], key=heat ? cells[1] : label;
          const v=heat ? (Array.isArray(value) || ArrayBuffer.isView(value) ? value[2] : value?.[dims[2]]) : cells[measure];
          if(layout==="long") rows.push([x,key,v]);
          else {
            if(!series.includes(key)) series.push(key);
            // Preserve repeated x values by occurrence, never sum or overwrite.
            if(!visits.has(key)) visits.set(key,new Map());
            const index=visits.get(key), occurrence=index.get(x)||0;
            index.set(x,occurrence+1);
            if(!pivot.has(x)) pivot.set(x,[]);
            const groupRows=pivot.get(x);
            if(!groupRows[occurrence]) groupRows.push(new Map());
            groupRows[occurrence].set(key,v);
          }
        } else rows.push(group ? [...cells,label] : cells);
      }
      if(heat || compare) {
        if(layout==="long") append([xName,heat?yName:"Series","Value"],[axes[category],null,null],rows);
      } else {
        // A grouped dataset can already carry the group field.
        const already = extras.findIndex((_,j)=>rows.length && rows.every(r=>r[j+2]===label));
        if (group && already>=0) rows.forEach(r=>r.pop());
        else if(group) extras.push("Group");
        append([...names,...extras],axes,rows);
      }
    }
    if(pivot.size) {
      const coord=models[0].coordinateSystem;
      const axis=coord?.type==="cartesian2d" ? coord.getAxis(!heat && coord.getAxis("y").type==="category" ? "y":"x") : null;
      append([xName,...series.map(k=>String(k))],[axis],
        Array.from(pivot,([x,items])=>items.map(r=>[x,...series.map(k=>r.get(k))])).flat());
    }
    // Pivoted measures share a unit. Use one scale for their numeric cells.
    return {headers,vectors,roles,count,pivoted:pivot.size>0};
  }

  function tableSpec(chart, layout, blueprint, name) {
    const {headers,vectors,roles,count,pivoted}=chartRows(chart,layout);
    function precision(values) {
      let digits=0;
      for(const v of values) {
        if(typeof v!=="number" || !Number.isFinite(v)) continue;
        const [mantissa,exponent]=String(v).split("e");
        digits=Math.min(6,Math.max(digits,(mantissa.split(".")[1]?.length||0)-Number(exponent||0)));
      }
      return digits;
    }
    const scale=pivoted ? vectors.slice(1).reduce((m,v)=>Math.max(m,precision(v)),0) : null;
    const template=blueprint.spec, text={}, sort={};
    const columns=vectors.map((values,i)=>{
      const id="field"+i, axis=roles[i];
      const present=values.filter(v=>v!=null);
      const date=axis?.type==="time" || (present.length && present.every(v=>typeof v==="string" && /^\d{4}-\d\d-\d\d(?:T.*)?$/.test(v)));
      const numeric=!date && present.length && present.every(v=>typeof v==="number");
      const digits=numeric ? (i && pivoted ? scale : precision(present)) : 0;
      const kind=date?"Day":!numeric?"Label":digits?"Fixed"+digits:"Count";
      const field=blueprint.fields[kind];
      const fmt=numeric && new Intl.NumberFormat("en-US",{useGrouping:field.grouping,
        minimumFractionDigits:field.digits,maximumFractionDigits:field.digits});
      const formatDate=(v,j)=>{
        const time=typeof v==="number"?v:Date.parse(v);
        if(!Number.isFinite(time)) return String(v);
        const format=axis?.model.get("axisLabel.formatter");
        if(typeof format==="function") return String(format(axis.type==="time"?time:v,j));
        if(typeof format==="string" && axis.type==="time") return echarts.time.format(time,format,true);
        return new Date(time).toISOString().replace(/T00:00:00\.000Z$/,"");
      };
      sort[id]=Array.from({length:count},(_,j)=>{
        const v=values[j];
        if(v==null || typeof v==="number"&&!Number.isFinite(v)) return null;
        return String(v);
      });
      text[id]=sort[id].map((raw,j)=>{
        if(raw==null) return null;
        const v=values[j];
        if(date) return formatDate(v,j);
        if(!numeric) return raw;
        return v && Math.abs(v)<1e-6 ? v.toExponential(3) : fmt.format(v);
      });
      const header=headers[i];
      return {...blueprint.fields[kind],id,field:"c"+i,header,
        min:Math.min(320,Math.max(date?174:122,header.length*9+60)),max:undefined};
    });
    return {...template,theme:name,dark:blueprint.themes[name].dark,layout:"normal",
      window:{...template.window,fullCount:count,limit:count},count,fullCount:count,columns,text,sort,
      ids:Array.from({length:count},(_,i)=>"r"+i)};
  }
  function tableView(chart, theme, option, view) {
    const host=document.createElement("div"), id="pe-table-"+(++viewNumber);
    host.id=id+"-host";
    host.className="pe-data-view te-grid-host";
    requestAnimationFrame(()=>{
      if(!host.isConnected || chart.isDisposed()) return;
      const panel=host.parentElement;
      panel.style.overflow="hidden";
      let renderer, resize, observer, restore;
      const destroy=()=>{
        resize?.disconnect();
        observer?.disconnect();
        if(restore) window.removeEventListener("afterprint",restore);
        renderer?.destroy(id);
      };
      try {
        if(!window.PlotEngineTable) throw Error("Load vi-table.js from Assets or re-export the chart.");
        renderer=window.PlotEngineTable();
        const blueprint=renderer.blueprint;
        const name=Object.hasOwn(blueprint.themes,theme)?theme:
          (option.darkMode===true || theme==="vi-dark"?"nocturne":"studio");
        const look=blueprint.themes[name];
        const tokens={...look.tokens,"font-size":"15px"};
        if(option.textStyle?.fontFamily) tokens.font=option.textStyle.fontFamily;
        if(view.backgroundColor) tokens.surface=view.backgroundColor;
        if(view.textColor) tokens.foreground=view.textColor;
        for(const [key,value] of Object.entries(tokens)) host.style.setProperty("--te-"+key,value);
        const payload=tableSpec(chart,view.layout||"wide",blueprint,name);
        if(!payload.count) { host.textContent="No chart observations to display.";return; }
        Object.assign(host.dataset,{theme:name,layout:"normal",renderer:payload.renderer,
          agGrid:payload.ag,dark:look.dark,density:payload.density,rows:payload.count,
          fullCount:payload.count,cols:payload.columns.length,materialization:"full",print:payload.print});
        const title=panel.previousElementSibling;
        const heading=(Array.isArray(option.title)?option.title[0]:option.title)?.text;
        const close=panel.nextElementSibling?.firstElementChild;
        if(close) {
          Object.assign(close.style,{fontFamily:tokens.font,fontWeight:"600",fontSize:"13px",
            borderRadius:"14px",padding:"3px 16px",lineHeight:"16px",cursor:"pointer"});
        }
        if(title) {
          title.style.cssText+=";font:650 17px/1.5 var(--pe-font);white-space:nowrap;overflow:hidden;text-overflow:ellipsis";
          title.style.setProperty("--pe-font",tokens.font);
          title.style.display="flex";
          const caption=document.createElement("span"), total=document.createElement("span");
          caption.style.cssText="min-width:0;overflow:hidden;text-overflow:ellipsis";
          caption.textContent=heading||"Chart data";
          total.className="pe-data-count";
          total.style.cssText="flex:none;white-space:pre";
          total.textContent=" · "+payload.count.toLocaleString("en-US")+(payload.count===1?" row":" rows");
          title.replaceChildren(caption,total);
          title.title=title.textContent;
        }
        const styles=document.createElement("style");
        styles.textContent=`
          .pe-data-view.te-grid-host{display:flex;flex-direction:column;box-sizing:border-box;width:100%;height:100%;margin:0;color:var(--te-foreground);font:var(--te-font-size) var(--te-font)}
          .pe-data-view .te-grid{min-height:0;flex:1 1 0}
          .pe-data-view .te-toolbar{padding:8px 12px;gap:8px}
          .pe-data-view .te-toolbar button{cursor:pointer;font-weight:600}
          .pe-data-view .te-toolbar button:hover{background:color-mix(in srgb,var(--te-emphasis) 20%,var(--te-surface))}
          .pe-data-view .te-toolbar .te-export{background:var(--te-emphasis);border-color:transparent;color:var(--pe-contrast)}
          .pe-data-view .ag-header-cell.te-align-right .te-header,.pe-data-view .ag-header-cell.te-align-right .ag-header-cell-label{justify-content:flex-end;text-align:right}
          .pe-data-view .ag-header-cell.te-align-right .ag-header-cell-comp-wrapper{justify-content:flex-end;text-align:right}
          .pe-data-view .ag-header{background:color-mix(in srgb,var(--te-emphasis) 10%,var(--te-surface))}
          .pe-data-view .te-toolbar .te-export-pop{right:0;left:auto}
          .pe-data-view .te-toolbar .te-search{min-width:5em;width:8em}
          .pe-data-view .te-toolbar .te-jump-label{display:none}
          .pe-data-view .ag-cell.te-number{font-variant-numeric:tabular-nums;text-align:right}
          .pe-data-view .te-number .ag-cell-wrapper{justify-content:flex-end}
          .pe-data-view .ag-header-cell{font-weight:700}
          .pe-data-view .te-align-right .ag-cell-value{text-align:right}
        `;
        const rgb=tokens.emphasis.match(/[a-f0-9]{2}/gi)?.map(x=>parseInt(x,16)/255);
        const lum=rgb?.reduce((t,c,i)=>t+[.2126,.7152,.0722][i]*Math.pow((c+.055)/1.055,2.4),0);
        host.style.setProperty("--pe-contrast",lum>.179?"#000":"#fff");
        host.style.colorScheme=look.dark?"dark":"light";
        const grid=document.createElement("div"),slot=document.createElement("script");
        grid.id=id;grid.className="te-grid";grid.setAttribute("role","region");grid.setAttribute("aria-label","Chart data");
        slot.id=id+"-payload";slot.type="application/json";slot.textContent=JSON.stringify(payload);
        // Only trusted, build-time TableEngine markup enters this template.
        const toolbar=document.createElement("template");
        toolbar.innerHTML=blueprint.toolbar.replaceAll("te-grid-jump",id+"-jump");
        host.append(styles,toolbar.content,grid,slot);
        const copy=host.querySelector(".te-copy");
        copy.title="Select a row to copy it, or copy all matching rows when no row is selected";
        const api=renderer.mount(id);
        slot.remove();
        // Data View has a fixed viewport even for short tables.
        const contain=()=>{
          host.dataset.layout="normal";
          api.setGridOption("domLayout","normal");
          grid.style.height="100%";
        };
        contain();
        window.addEventListener("afterprint",contain);
        restore=contain;
        // TableEngine handles selected rows. With no selection, copy visible results in sort order.
        copy.addEventListener("click",event=>{
          if(api.getSelectedRows().length) return;
          event.stopImmediatePropagation();
          const lines=[payload.columns.map(c=>c.header)];
          api.forEachNodeAfterFilterAndSort(node=>lines.push(payload.columns.map(c=>node.data[c.field]?.t??"")));
          const value=lines.map(row=>row.join("\t")).join("\n");
          if(!navigator.clipboard?.writeText) {copy.textContent="Clipboard unavailable";return;}
          navigator.clipboard.writeText(value).then(()=>{copy.textContent="Copied";setTimeout(()=>copy.textContent="Copy",1200);},
            ()=>copy.textContent="Clipboard blocked");
        },true);
        const fit=()=>{
          if(!grid.isConnected || api.isDestroyed()) {destroy();return;}
          if(grid.clientWidth) api.sizeColumnsToFit();
        };
        fit();
        resize=new ResizeObserver(fit);resize.observe(grid);
        observer=new MutationObserver(()=>{if(!host.isConnected) destroy();});
        observer.observe(document.documentElement,{childList:true,subtree:true});
      } catch(error) {
        destroy();
        host.textContent="Data View could not display this chart. "+error.message;
        console.error(error);
      }
    });
    return host;
  }

  function installDataView(option,chart,theme) {
    const boxes=Array.isArray(option.toolbox)?option.toolbox:[option.toolbox];
    let changed=false;
    const updated=boxes.map(box=>{
      const view=box?.feature?.dataView;
      if(!view || view.show===false || view.optionToContent || view.onclick) return box;
      const dark=option.darkMode===true || theme==="vi-dark";
      const fg=option.textStyle?.color || (dark?"#edf4ff":"#142337");
      const bg=typeof option.backgroundColor==="string" && option.backgroundColor!=="transparent"?
        option.backgroundColor:(dark?"#101829":"#ffffff");
      const dataView=Object.assign({backgroundColor:bg,textColor:fg,buttonColor:fg,buttonTextColor:bg,
        title:"Data",lang:["Chart data","Close","Refresh"]},view,{
        readOnly:true,optionToContent:()=>tableView(chart,theme,option,view)
      });
      changed=true;
      return {...box,feature:{...box.feature,dataView}};
    });
    return changed?{...option,toolbox:Array.isArray(option.toolbox)?updated:updated[0]}:option;
  }

  // One document observer releases the existing renderer when a mounted widget leaves.
  // Hiding a tab or synchronously moving a node keeps its instance intact.
  var mountedWidgets=new Map(),mountObserver=null;
  function trackWidget(el,dispose){
    mountedWidgets.set(el,{dispose:dispose,connected:el.isConnected});
    if(!mountObserver&&typeof MutationObserver==='function'){
      mountObserver=new MutationObserver(function(){
        mountedWidgets.forEach(function(entry,node){
          if(node.isConnected)entry.connected=true;
          else if(entry.connected)try{entry.dispose();}catch(e){node.setAttribute('data-vi-dispose-error',String(e.message||e));}
        });
      });
      mountObserver.observe(document.documentElement,{childList:true,subtree:true});
    }
  }
  // ECharts 6 high-DPI export replays only its 2D display list. GL layers are
  // custom native layers, so use the existing complete compositor at its native
  // resolution before scaling the resulting bitmap. This does not resample data,
  // move the camera, change a model, or manufacture a paint acknowledgement.
  function retainGLExport(chart){
    var nativeCanvas=chart.renderToCanvas;
    chart.renderToCanvas=function(options){
      var painter=this.getZr().painter,ratio=options&&options.pixelRatio||1;
      var model=this.getModel();
      var gl=model&&model.getSeries().some(function(s){return s.subType==='surface'||/3D$|GL$/.test(s.subType);});
      if(painter.getType()==='canvas'&&gl&&Number.isFinite(ratio)&&ratio>painter.dpr){
        var base=nativeCanvas.call(this,Object.assign({},options,{pixelRatio:painter.dpr}));
        var output=document.createElement('canvas');
        output.width=Math.round(this.getWidth()*ratio);output.height=Math.round(this.getHeight()*ratio);
        output.getContext('2d').drawImage(base,0,0,output.width,output.height);
        return output;
      }
      return nativeCanvas.call(this,options);
    };
  }
  function untrackWidget(el){
    mountedWidgets.delete(el);
    if(!mountedWidgets.size&&mountObserver){mountObserver.disconnect();mountObserver=null;}
  }
// Native HTML tooltips retain their last transformed box when hidden. That box
// still contributes to document overflow after a narrower resize. Remove only
// invisible tooltip boxes from layout; visible rich content remains scrollable.
function boundedTooltips(option) {
  if (!option || !option.tooltip || typeof option.tooltip !== "object") return option;
  function one(value) {
    if (!value || typeof value !== "object" || value.renderMode === "richText") return value;
    var tip=Object.assign({},value);
    if (tip.className == null) {
      tip.className="pe-native-tooltip"+(tip.confine === false ? "" : " pe-confined-tooltip");
      if (!document.getElementById("pe-native-tooltip-style")) {
        var style=document.createElement("style");style.id="pe-native-tooltip-style";
        style.textContent='.pe-native-tooltip[style*="visibility: hidden"]{display:none!important}' +
          '.pe-confined-tooltip{box-sizing:border-box;max-width:min(100%,calc(100vw - 16px));max-height:calc(100vh - 16px);overflow:auto;overflow-wrap:anywhere}';
        document.head.appendChild(style);
      }
    }
    // Animated transforms cross the old, wider viewport before reaching the
    // new confined position. Explicit native animation choices remain intact.
    if (tip.transitionDuration == null) tip.transitionDuration=0;
    return tip;
  }
  return Object.assign({},option,{tooltip:Array.isArray(option.tooltip)?option.tooltip.map(one):one(option.tooltip)});
}
// Resolve existing native media queries without mutating their authored values.
// A queryless default is active only when no query matches (ECharts semantics).
function spatialMedia(source,width,height) {
  var media=source&&source.media||[],matched=[],fallback=null;
  var actual={width:width,height:height,aspectratio:width/height};
  media.forEach(function(branch){
    if(!branch||!branch.query){if(branch)fallback=branch;return;}
    var yes=Object.keys(branch.query).every(function(key){
      var m=/^(min|max)?(width|height|aspectratio)$/i.exec(key),value=Number(branch.query[key]);
      if(!m||!isFinite(value))return false;
      var current=actual[m[2].toLowerCase()];
      return m[1]&&m[1].toLowerCase()==='min'?current>=value:m[1]&&m[1].toLowerCase()==='max'?current<=value:current===value;
    });
    if(yes)matched.push(branch);
  });
  if(!matched.length&&fallback)matched.push(fallback);
  var out={grid:null,hasGraphic:false,hasVisual:false,owned:false};
  matched.forEach(function(branch){
    var option=branch.option||{};
    if(Array.isArray(option.grid3D)){out.owned=true;return;}
    if(option.grid3D&&typeof option.grid3D==='object')out.grid=Object.assign({},out.grid||{},option.grid3D);
    if(Object.prototype.hasOwnProperty.call(option,'graphic')){out.graphic=option.graphic;out.hasGraphic=true;}
    if(Object.prototype.hasOwnProperty.call(option,'visualMap')){out.visual=option.visualMap;out.hasVisual=true;}
  });
  return out;
}
function spatialBoxPatch(source,width,height,live) {
  var active=spatialMedia(source,width,height);
  if(active.owned)return null;
  var base=source.grid3D,patch={};
  if(!base||Array.isArray(base))return null;
  ['boxWidth','boxDepth','boxHeight'].forEach(function(key){
    var value=active.grid&&Object.prototype.hasOwnProperty.call(active.grid,key)?active.grid[key]:base[key];
    if(typeof value==='number'&&isFinite(value)&&live[key]!==value)patch[key]=value;
  });
  return Object.keys(patch).length?patch:null;
}
function spatialRectanglePatch(source,width,height,live) {
  var active=spatialMedia(source,width,height),base=source&&source.grid3D;
  if(active.owned||!base||Array.isArray(base))return null;
  var grid=Object.assign({},base,active.grid||{});
  if(grid.width==null&&grid.height==null)return null;
  var patch={};
  ['left','right','top','bottom','width','height'].forEach(function(key){
    if(grid[key]!=null&&live[key]!==grid[key])patch[key]=grid[key];
  });
  return patch;
}
// Dispose or merge, init, setOption, then chart.on.
// Option strings are not evaluated. JavaScript functions arrive only as
// htmlwidgets JS values already placed on the object.
var viDefinition={
  name: "plotengine",
  type: "output",
  factory: function(el, width, height) {
    "use strict";
    var chart = null, initialPaint = null;
    var lastWidth = width;
    var lastHeight = height;
    var appliedWidth = 0;
    var appliedHeight = 0;
    var boundEvents = [];
    var observer = null;
    var liveRenderer = "canvas";
    var liveTheme = "";
    var registeredSeries = 0;
    var sourceOption = null;
    var captionKey = "";
    var captionApplied = false;
    var authoredView = null;
    var plateKey = "";
    var glideToken = 0;
    var glideFrame = null;
    var motionFrom = null;
    var motionControls = null;
    var lastShown = null;

    function stopGlide() {
      glideToken += 1;
      if(glideFrame!==null){cancelAnimationFrame(glideFrame);glideFrame=null;}
    }
    function releaseGpu(root) {
      var released = 0; /*viGpuRelease*/
      if (!root || typeof root.querySelectorAll !== "function") return released;
      var canvases = root.querySelectorAll("canvas");
      for (var i = 0; i < canvases.length; i++) {
        var gl = null;
        var kinds = ["webgl2", "webgl", "experimental-webgl"];
        for (var k = 0; k < kinds.length && !gl; k++) {
          try { gl = canvases[i].getContext(kinds[k]); } catch (ignore) { gl = null; }
        }
        if (!gl || (typeof gl.isContextLost === "function" && gl.isContextLost())) continue;
        try {
          var ext = gl.getExtension("WEBGL_lose_context");
          if (ext && typeof ext.loseContext === "function") { ext.loseContext(); released += 1; }
        } catch (ignore2) {}
      }
      try { root.setAttribute("data-vi-gpu-released", String(released)); } catch (ignore3) {}
      return released;
    }
    function dispose() {
      stopGlide();
      unbind();
      if(observer){observer.disconnect();observer=null;}
      if(window.VIPlayer)window.VIPlayer.dispose(el);
      var disposalError=null;
      try{if(chartLive()){releaseGpu(el);chart.dispose();}}
      catch(e){disposalError=String(e.message||e);throw e;}
      finally{
        try{if(window.PlotEngine&&window.PlotEngine._disposed)window.PlotEngine._disposed(el,chart,disposalError);}
        finally{
          chart=null;sourceOption=null;motionFrom=null;motionControls=null;authoredView=null;plateKey="";
          el._viSpatialFrame=null;el._viSpatialScaled=false;el._viMediaKey="";
          var reset=el.querySelector(":scope > .vi-spatial-reset");
          if(reset)reset.remove();
          el.__viSuppliedFrame=null;el.__viSuppliedRows=null;
          el.__viMotionPhase='disposed';el.__viMotionT=null;
          el.__viInstance=null;
          try { el.removeAttribute("data-vi-render"); } catch (ignoreRender) {}
          untrackWidget(el);
        }
      }
    }

    function finishMotion() {
      if(!chartLive()||el.__viMotionPhase!=='visual')return false;
      stopGlide();el.__viMotionPhase='supplied';el.__viMotionT=1;
      var shownMotion=shownOption(sourceOption,motionControls||{},true);
      try{chart.setOption(shownMotion,{notMerge:true});}
      catch(motionError){el.__viPaint={ok:false,empty:false,missing:[],code:'VI_RENDER_INIT'};el.setAttribute('data-vi-render','VI_RENDER_INIT');throw motionError;}
      viMarkPaint(el,chart,shownMotion);
      motionFrom=sourceOption;el.__viSuppliedRows=null;return true;
    }

    function plainInit(incoming) {
      var initOpts = {};
      if (incoming && !Array.isArray(incoming)) {
        for (var key in incoming) {
          if (Object.prototype.hasOwnProperty.call(incoming, key)) {
            initOpts[key] = incoming[key];
          }
        }
      }
      return initOpts;
    }

    function chartLive() {
      return !!(chart && (typeof chart.isDisposed !== "function" || !chart.isDisposed()));
    }

    function unbind() {
      if (!chartLive()) {
        boundEvents = [];
        return;
      }
      for (var i = 0; i < boundEvents.length; i++) {
        var item = boundEvents[i];
        chart.off(item.event, item.handler);
      }
      boundEvents = [];
    }

    function bindHandlers(controls) {
      var handlers = Array.isArray(controls.on) ? controls.on : [];
      var bound = 0;
      for (var i = 0; i < handlers.length; i++) {
        var handler = handlers[i];
        if (!handler || !handler.event || typeof handler.handler !== "function") {
          continue;
        }
        var query = handler.query;
        var useQuery = query != null && !Array.isArray(query) &&
          !(typeof query === "object" && Object.keys(query).length === 0);
        if (useQuery) {
          chart.on(handler.event, query, handler.handler);
        } else {
          chart.on(handler.event, handler.handler);
        }
        boundEvents.push({event: handler.event, handler: handler.handler});
        bound += 1;
      }
      return bound;
    }

    function applyGroup(controls) {
      // echarts.connect flags the group id. Membership is chart.group.
      // Clearing it removes this chart. echarts.disconnect would clear the
      // shared id for every chart.
      var connected = false;
      if (controls.connect === true && controls.group) {
        chart.group = controls.group;
        if (typeof echarts.connect === "function") {
          echarts.connect(controls.group);
          connected = true;
        }
      } else {
        chart.group = "";
      }
      // vi-share-selection: supplied identities are authoritative; names are display only.
      if(window.VISelection) {
        VISelection.ready(chart,controls.group || '');
        var share=function(params){if(chartLive())VISelection.click(chart,params);};
        chart.on('click',share);boundEvents.push({event:'click',handler:share});
      }
      return connected;
    }

    function mark(controls, bound, connected) {
      el.setAttribute("data-vi-handlers", String(bound));
      el.setAttribute("data-vi-renderer", liveRenderer);
      el.setAttribute("data-vi-theme", liveTheme);
      el.setAttribute("data-vi-group", controls.group || "");
      el.setAttribute("data-vi-connect", controls.connect === true ? "true" : "false");
      el.setAttribute("data-vi-update", updateMode(controls));
      el.setAttribute("data-vi-series", String(registeredSeries));
      el.setAttribute("data-vi-connected", connected ? "true" : "false");
    }

    function fitVectorAspect(beforeLayout) {
      if(!chartLive() || !sourceOption || !sourceOption.grid || Array.isArray(sourceOption.grid))return;
      var vectors=(sourceOption.series || []).some(function(s){return s && s.id==='supplied-vectors';});
      if(!vectors || (sourceOption.viEqualUnit!==true && !el._viEqualUnitApplied))return;
      // Resolve the authored rectangle first. Native containLabel and header
      // fitting determine the available physical plot area, not the canvas.
      var grid=Object.assign({width:'auto',height:'auto',outerBoundsMode:'auto'},sourceOption.grid);
      function applyGrid(value,restore) {
        if(typeof beforeLayout==='function')beforeLayout();
        if(initialPaint && initialPaint.chart===chart){
          var receipt=initialPaint,owner=chart;receipt.finished=false;
          function aspectFinished(){receipt.finished=true;owner.off('finished',aspectFinished);}
          owner.on('finished',aspectFinished);
        }
        var update={grid:value};
        if(sourceOption.media)update.media=restore?sourceOption.media:sourceOption.media.map(function(branch){
          var next=Object.assign({},branch),option=Object.assign({},branch.option || {});
          option.grid=Object.assign({},option.grid || {},value);
          var header=el._viHeaderPatch;
          if(header && header.title){var title=Object.assign({},option.title || {},header.title);['textStyle','subtextStyle'].forEach(function(k){if(header.title[k])title[k]=Object.assign({},(option.title || {})[k] || {},header.title[k]);});option.title=title;}
          next.option=option;return next;
        });
        chart.setOption(update);
      }
      // First restore the original queries so ECharts resolves the active
      // rectangle (including generated scientific squares) at this width.
      applyGrid(grid,true);
      el._viEqualUnitApplied=false;
      el._viHeaderPatch=null;captionKey='';fitCaption(beforeLayout);
      if(sourceOption.viEqualUnit!==true)return;
      var model=chart.getModel().getComponent('grid',0),coord=model && model.coordinateSystem;
      var xa=chart.getModel().getComponent('xAxis',0),ya=chart.getModel().getComponent('yAxis',0);
      if(!coord || !xa || !ya || xa.axis.type!=='value' || ya.axis.type!=='value')return;
      var xs=xa.axis.scale.getExtent(),ys=ya.axis.scale.getExtent(),dx=Math.abs(xs[1]-xs[0]),dy=Math.abs(ys[1]-ys[0]);
      var nativeRect=coord.getRect(),left=Math.max(16,nativeRect.x),top=Math.max(16,nativeRect.y);
      var rect={x:left,y:top,width:Math.min(chart.getWidth()-24,nativeRect.x+nativeRect.width)-left,
        height:Math.min(chart.getHeight()-32,nativeRect.y+nativeRect.height)-top};
      if(!(dx>0 && dy>0 && rect.width>0 && rect.height>0))return;
      var w=Math.min(rect.width,rect.height*dx/dy),h=w*dy/dx;
      applyGrid({left:rect.x+(rect.width-w)/2,top:rect.y+(rect.height-h)/2,
        width:w,height:h,right:'auto',bottom:'auto',containLabel:false,outerBoundsMode:'none'});
      el._viEqualUnitApplied=true;
    }

    function resizeTo(widthPx, heightPx) {
      var w = Math.round(Number(widthPx) || 0);
      var h = Math.round(Number(heightPx) || 0);
      lastWidth = w;
      lastHeight = h;
      if (!chartLive() || w <= 0 || h <= 0) {
        return;
      }
      // Responsive native media may restore its authored initial zoom values.
      // Carry only this synchronous native readback through the existing resize.
      var categoryRanges=readCategoryRanges();
      if (w !== appliedWidth || h !== appliedHeight) {
        appliedWidth = w;
        appliedHeight = h;
        chart.resize({width: w, height: h});
      }
      fitCaption();
      fitCartesianAxes();
      fitCategoryViewport(null,categoryRanges);
      fitCaption();
      fitVectorAspect();
      layoutSpatialInstrument();
      ensureSpatialReset();
    }

    // grid3D defaults width and height to 100%. left and right then only
    // translate the viewport origin; the frustum stays the full canvas.
    // An explicit width and height is what sizes the view and the camera aspect.
    // The perspective camera is constructed at fov 50. Distance 180 already
    // fills a normal display box: a closer default clips the tick labels, and
    // a wider field shrinks the subject. This plate sizes the viewport and
    // does not write viewControl. Widths of 700 and below keep the media
    // rectangle, with a pixel width and height so that rectangle is real.
    function axisNode(axis) {
      if (Array.isArray(axis)) return axis[0] || null;
      return axis || null;
    }

    function axisEnds(axis) {
      var node = axisNode(axis);
      if (!node) return null;
      var a = Number(node.min), b = Number(node.max);
      if (!isFinite(a) || !isFinite(b)) return null;
      return [a, b];
    }

    function projectBox(chart, source) {
      var gridModel = chart.getModel && chart.getModel().getComponent("grid3D", 0);
      var coord = gridModel && gridModel.coordinateSystem;
      var view = chart.getViewOfComponentModel && chart.getViewOfComponentModel(gridModel);
      var control = view && view._control;
      var cam = control && control.getCamera && control.getCamera();
      var vp = control && control.viewGL && control.viewGL.viewport;
      if (!coord || !cam || !vp || !cam.viewMatrix || !cam.projectionMatrix) return null;
      if (!(vp.width > 20) || !(vp.height > 20)) return null;
      if (cam.update) cam.update();
      var vm = cam.viewMatrix.array || cam.viewMatrix;
      var pm = cam.projectionMatrix.array || cam.projectionMatrix;
      function readExtent(axis) {
        var extent = axis && axis.scale && axis.scale.getExtent && axis.scale.getExtent();
        if (extent && isFinite(Number(extent[0])) && isFinite(Number(extent[1]))) return [Number(extent[0]), Number(extent[1])];
        return null;
      }
      function modelExtent(dim, optionAxis) {
        var ends = axisEnds(optionAxis);
        if (ends) return ends;
        var fromCoord = readExtent(coord.getAxis && coord.getAxis(dim));
        if (fromCoord) return fromCoord;
        var component = chart.getModel().getComponent(dim + "Axis3D", 0);
        return readExtent(component && component.axis);
      }
      var xs = modelExtent("x", source.xAxis3D), ys = modelExtent("y", source.yAxis3D), zs = modelExtent("z", source.zAxis3D);
      if (!xs || !ys || !zs) return null;
      function mul(m, v) {
        return [
          m[0] * v[0] + m[4] * v[1] + m[8] * v[2] + m[12] * v[3],
          m[1] * v[0] + m[5] * v[1] + m[9] * v[2] + m[13] * v[3],
          m[2] * v[0] + m[6] * v[1] + m[10] * v[2] + m[14] * v[3],
          m[3] * v[0] + m[7] * v[1] + m[11] * v[2] + m[15] * v[3]
        ];
      }
      var canvasH = chart.getHeight();
      function project(data) {
        var world = coord.dataToPoint(data);
        if (!world) return null;
        var clip = mul(pm, mul(vm, [world[0], world[1], world[2], 1]));
        if (!clip[3]) return null;
        var ndcX = clip[0] / clip[3], ndcY = clip[1] / clip[3];
        return {
          x: vp.x + (ndcX * 0.5 + 0.5) * vp.width,
          y: canvasH - (vp.y + (ndcY * 0.5 + 0.5) * vp.height)
        };
      }
      var corners = [];
      for (var ix = 0; ix < 2; ix++) for (var iy = 0; iy < 2; iy++) for (var iz = 0; iz < 2; iz++) {
        var p = project([xs[ix], ys[iy], zs[iz]]);
        if (p && isFinite(p.x) && isFinite(p.y)) corners.push(p);
      }
      if (corners.length < 8) return null;
      var minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
      for (var i = 0; i < corners.length; i++) {
        minX = Math.min(minX, corners[i].x); maxX = Math.max(maxX, corners[i].x);
        minY = Math.min(minY, corners[i].y); maxY = Math.max(maxY, corners[i].y);
      }
      return {
        minX: minX, minY: minY, maxX: maxX, maxY: maxY,
        viewport: {x: vp.x, y: vp.y, width: vp.width, height: vp.height},
        project: project, xs: xs, ys: ys, zs: zs
      };
    }

    function titleTextOf(source) {
      var title = source && source.title;
      if (!title) return "";
      if (Array.isArray(title)) title = title[0];
      return title && title.text ? String(title.text) : "";
    }

    function chooseFrame(box, width, height, source) {
      var vp = box.viewport;
      var top = Math.max(titleTextOf(source) ? 52 : 6,(el._viSpatialHeaderBottom || 0)+16) + (source.legend && source.legend.show ? 24 : 0);
      var frameH = Math.max(240, height - top - 8);
      var scale = frameH / vp.height;
      if (!isFinite(scale) || scale <= 0) return null;
      var subjectW = (box.maxX - box.minX) * scale;
      var offset = ((box.minX + box.maxX) / 2 - (vp.x + vp.width / 2)) * scale;
      if (!isFinite(subjectW) || subjectW < 40) return null;
      var hasScale = source.viSpatialScale === true && !!source.visualMap;
      var gutter = hasScale ? 156 : 48;
      var padL = 96;
      var padR = 120;
      if (padL - 2 * offset < padR) padL += padR - (padL - 2 * offset);
      var frameW = subjectW + 2 * padL - 2 * offset;
      var frameX = Math.round((width - frameW - gutter) / 2);
      if (frameX < 12) frameX = 12;
      var maxW = width - frameX - gutter - 12;
      if (frameW > maxW) frameW = Math.max(360, maxW);
      return {x: Math.round(frameX), top: Math.round(top), w: Math.round(frameW), h: Math.round(frameH), gutter: gutter};
    }

    function axisEdges(box, axis) {
      var edges = [];
      var project = box.project, xs = box.xs, ys = box.ys, zs = box.zs;
      for (var i = 0; i < 2; i++) for (var k = 0; k < 2; k++) {
        var p0, p1;
        if (axis === "x") {
          p0 = project([xs[0], ys[i], zs[k]]);
          p1 = project([xs[1], ys[i], zs[k]]);
        } else {
          p0 = project([xs[i], ys[0], zs[k]]);
          p1 = project([xs[i], ys[1], zs[k]]);
        }
        if (!p0 || !p1) continue;
        edges.push({mid: {x: (p0.x + p1.x) / 2, y: (p0.y + p1.y) / 2}});
      }
      return edges;
    }

    function mediaNumber(value) {
      var n = Number(value);
      return isFinite(n) ? n : null;
    }

    function mergedMedia(width) {
      return spatialMedia(sourceOption,width,chart.getHeight());
    }

    function applyVisualPatch(base, patch) {
      if (!patch || typeof patch !== "object") return base;
      function one(entry) {
        var copy = {};
        if (entry && typeof entry === "object") {
          for (var key in entry) if (Object.prototype.hasOwnProperty.call(entry, key)) copy[key] = entry[key];
        }
        for (var name in patch) if (Object.prototype.hasOwnProperty.call(patch, name)) copy[name] = patch[name];
        return copy;
      }
      if (Array.isArray(base)) return base.map(one);
      if (Array.isArray(patch)) return patch;
      return one(base);
    }

    function restoreAuthoredRectangle() {
      var authored = sourceOption.grid3D;
      if (!authored || Array.isArray(authored) || typeof authored !== "object") return;
      var option = chart.getOption();
      var live = option && option.grid3D && (Array.isArray(option.grid3D) ? option.grid3D[0] : option.grid3D);
      if (!live) return;
      var patch = {};
      ["left", "width", "height"].forEach(function(key) {
        if (authored[key] != null && live[key] !== authored[key]) patch[key] = authored[key];
      });
      var width = chart.getWidth();
      if (width > 1100) {
        ["top", "right", "bottom"].forEach(function(key) {
          if (authored[key] != null && live[key] !== authored[key]) patch[key] = authored[key];
        });
      }
      var authoredDistance = authored.viewControl && Number(authored.viewControl.distance);
      var liveDistance = live.viewControl && Number(live.viewControl.distance);
      if (!el._viUserZoom && width > 1100 && isFinite(authoredDistance) && isFinite(liveDistance) && Math.abs(liveDistance - authoredDistance) > 1) {
        patch.viewControl = {distance: authoredDistance};
      }
      var key = JSON.stringify(patch);
      if (key === "{}" || key === el._viAuthoredKey) return;
      el._viAuthoredKey = key;
      chart.setOption({grid3D: patch});
    }

    function layoutSpatialInstrument(beforeLayout) {
      function applySpatial(option,settings) {
        if(typeof beforeLayout==='function')beforeLayout();
        if(initialPaint && initialPaint.chart===chart){
          var receipt=initialPaint,owner=chart;receipt.finished=false;
          function spatialFinished(){receipt.finished=true;owner.off('finished',spatialFinished);}
          owner.on('finished',spatialFinished);
        }
        chart.setOption(option,settings);
      }
      if (!chartLive() || !sourceOption || !sourceOption.grid3D) return;
      if (sourceOption.viSpatialPlate !== true) {
        restoreAuthoredRectangle();
        return;
      }
      if (!el._viSpatialListen) {
        el._viSpatialListen = true;
        var refresh = function() {
          var option = chartLive() ? chart.getOption() : null;
          var node = option && option.grid3D && (Array.isArray(option.grid3D) ? option.grid3D[0] : option.grid3D);
          var dist = node && node.viewControl ? Number(node.viewControl.distance) : NaN;
          if (el._viSpatialFrame && isFinite(dist) && Math.abs(dist - el._viSpatialFrame.distance) > 10) {
            el._viUserZoom = true;
            el._viSpatialFrame = null;
          }
          plateKey = "";
          layoutSpatialInstrument();
        };
        el.addEventListener("pointerup", refresh);
        el.addEventListener("wheel", function() {
          clearTimeout(el._viWheelTimer);
          el._viWheelTimer = setTimeout(refresh, 140);
        }, {passive: true});
      }
      var width = chart.getWidth();
      var height = chart.getHeight();
      var grid = sourceOption.grid3D;
      if (!grid || Array.isArray(grid) || typeof grid !== "object") return;
      if (height < 120) {
        if (el._viSpatialFrame) {
          var tiny = grid;
          applySpatial({
            grid3D: {
              left: tiny.left != null ? tiny.left : 0,
              right: tiny.right != null ? tiny.right : "auto",
              top: tiny.top != null ? tiny.top : 0,
              bottom: tiny.bottom != null ? tiny.bottom : "auto",
              width: tiny.width != null ? tiny.width : "100%",
              height: tiny.height != null ? tiny.height : "100%"
            }
          });
          el._viSpatialFrame = null;
          el._viSpatialScaled = false;
          el._viMediaKey = "";
          plateKey = "";
        }
        return;
      }
      // Native setOption for the generated viewport can retain active media
      // box dimensions in its base option. Reassert only effective geometry
      // from the existing retained recipe plus currently matching queries.
      // Never replace the chart/series or write camera, domains or data here.
      var activeMedia=mergedMedia(width);
      if(activeMedia.owned)return;
      var currentGrid=chart.getModel().getComponent("grid3D",0);
      var geometry=currentGrid&&spatialBoxPatch(sourceOption,width,height,currentGrid.option);
      if(geometry){
        el._viSpatialFrame=null;plateKey="";
        applySpatial({grid3D:geometry});
      }
      // A caller-sized native viewport is not an automatic spatial plate.
      // Restore its effective authored rectangle after native media merging.
      var authoredRectangle=spatialRectanglePatch(sourceOption,width,height,currentGrid.option);
      if(authoredRectangle!==null){
        el._viSpatialFrame=null;
        if(Object.keys(authoredRectangle).length)applySpatial({grid3D:authoredRectangle});
        return;
      }
      if (!(width > 700)) {
        var spec = activeMedia;
        var update = {};
        var replace = [];
        var mediaGrid = spec.grid;
        var mediaLeft = mediaGrid && mediaNumber(mediaGrid.left);
        var mediaRight = mediaGrid && mediaNumber(mediaGrid.right);
        var mediaTop = mediaGrid && mediaNumber(mediaGrid.top);
        if(mediaTop!=null)mediaTop=Math.max(mediaTop,(el._viSpatialHeaderBottom || 0)+16);
        var mediaBottom = mediaGrid && mediaNumber(mediaGrid.bottom);
        if (mediaLeft != null && mediaRight != null && mediaTop != null && mediaBottom != null) {
          var innerW = Math.round(width - mediaLeft - mediaRight);
          var innerH = Math.round(height - mediaTop - mediaBottom);
          if (innerW >= 80 && innerH >= 80) {
            update.grid3D = {
              left: mediaLeft, top: mediaTop, width: innerW, height: innerH, right: "auto", bottom: "auto"
            };
          }
        } else if (el._viSpatialFrame) {
          update.grid3D = {
            left: grid.left != null ? grid.left : 0,
            right: grid.right != null ? grid.right : "auto",
            top: grid.top != null ? grid.top : 0,
            bottom: grid.bottom != null ? grid.bottom : "auto",
            width: grid.width != null ? grid.width : "100%",
            height: grid.height != null ? grid.height : "100%"
          };
        }
        if (spec.hasGraphic) {
          update.graphic = spec.graphic || [];
          replace.push("graphic");
        } else if (el._viSpatialFrame && sourceOption.graphic) {
          update.graphic = sourceOption.graphic;
          replace.push("graphic");
        }
        if (spec.hasVisual && spec.visual) update.visualMap = applyVisualPatch(sourceOption.visualMap, spec.visual);
        else if (el._viSpatialScaled && sourceOption.visualMap) update.visualMap = sourceOption.visualMap;
        var mediaKey = [Math.round(width), Math.round(height),
          update.grid3D ? update.grid3D.left : "",
          update.grid3D ? update.grid3D.width : "",
          update.grid3D ? update.grid3D.height : ""].join(":");
        if (el._viMediaKey !== mediaKey && (update.grid3D || update.graphic || update.visualMap)) {
          el._viMediaKey = mediaKey;
          el._viSpatialFrame = null;
          el._viSpatialScaled = false;
          plateKey = "";
          if(update.grid3D && sourceOption.media)update.media=sourceOption.media.map(function(branch){
            var next=Object.assign({},branch),option=Object.assign({},branch.option || {});
            option.grid3D=Object.assign({},option.grid3D || {},update.grid3D);
            var header=el._viSpatialTitlePatch;
            if(header){var title=Object.assign({},option.title || {});['textStyle','subtextStyle'].forEach(function(k){if(header[k])title[k]=Object.assign({},title[k] || {},header[k]);});option.title=title;}
            next.option=option;return next;
          });
          applySpatial(update, replace.length ? {replaceMerge: replace} : {});
        }
        return;
      }
      if (el._viPlateLock) return;
      var box = projectBox(chart, sourceOption);
      if (!box) {
        el._viPlateTries = (el._viPlateTries || 0) + 1;
        if (!el._viPlateFinished && chartLive()) {
          el._viPlateFinished = true;
          var onFinished = function() {
            if (!chartLive()) return;
            if (el._viSpatialFrame) {
              chart.off("finished", onFinished);
              return;
            }
            el._viPlateTries = 0;
            layoutSpatialInstrument();
          };
          chart.on("finished", onFinished);
          boundEvents.push({event: "finished", handler: onFinished});
        }
        if (el._viPlateTries > 40 || el._viPlateWait) return;
        el._viPlateWait = true;
        requestAnimationFrame(function() {
          el._viPlateWait = false;
          layoutSpatialInstrument();
        });
        return;
      }
      el._viPlateTries = 0;
      var authoredView = grid.viewControl || {};
      var authoredDistance = Number(authoredView.distance) || 180;
      var homeKey = [Math.round(width), Math.round(height),
        Math.round(authoredDistance),
        Math.round(Number(authoredView.alpha) || 24),
        Math.round(Number(authoredView.beta) || 40)].join(":");
      var live = chart.getOption();
      var liveGrid = live && live.grid3D && (Array.isArray(live.grid3D) ? live.grid3D[0] : live.grid3D);
      var liveDistance = liveGrid && liveGrid.viewControl ? Number(liveGrid.viewControl.distance) : NaN;
      // A phone query can leave its distance in the base option after the
      // viewport grows past every query. Put the authored distance back.
      // An in-range query, including an explicit camera, is left alone.
      if (!el._viUserZoom && width > 1100 && isFinite(liveDistance) && Math.abs(liveDistance - authoredDistance) > 1 && (el._viDistanceTries || 0) < 2) {
        el._viDistanceTries = (el._viDistanceTries || 0) + 1;
        el._viSpatialFrame = null;
        plateKey = "";
        applySpatial({grid3D: {viewControl: {distance: authoredDistance}}});
        syncSpatialCamera({distance: authoredDistance});
        requestAnimationFrame(function() { layoutSpatialInstrument(); });
        return;
      }
      el._viDistanceTries = 0;
      el._viPlateLock = true;
      try {
        var frame = el._viSpatialFrame;
        if (!frame || frame.homeKey !== homeKey) {
          var remembered = el._viSpatialHome;
          if (remembered && remembered.homeKey === homeKey && isFinite(liveDistance) && Math.abs(liveDistance - authoredDistance) <= 2) {
            frame = {
              homeKey: homeKey, x: remembered.x, top: remembered.top, w: remembered.w, h: remembered.h,
              gutter: remembered.gutter, distance: liveDistance
            };
          } else {
            frame = chooseFrame(box, width, height, sourceOption);
            if (!frame) return;
            frame.homeKey = homeKey;
            frame.distance = isFinite(liveDistance) ? liveDistance : authoredDistance;
            if (!isFinite(liveDistance) || Math.abs(liveDistance - authoredDistance) <= 10) {
              el._viSpatialHome = {
                homeKey: homeKey, x: frame.x, top: frame.top, w: frame.w, h: frame.h,
                gutter: frame.gutter, distance: authoredDistance
              };
            }
          }
          el._viSpatialFrame = frame;
          el._viMediaKey = "";
          applySpatial({
            grid3D: {left: frame.x, top: frame.top, width: frame.w, height: frame.h, right: "auto", bottom: "auto"}
          });
          var fitted = projectBox(chart, sourceOption);
          var ready = fitted && Math.abs(fitted.viewport.width - frame.w) < 3 && Math.abs(fitted.viewport.height - frame.h) < 3;
          if (!ready) {
            if (!frame.waiting) {
              frame.waiting = true;
              requestAnimationFrame(function() {
                if (el._viSpatialFrame) el._viSpatialFrame.waiting = false;
                plateKey = "";
                layoutSpatialInstrument();
              });
            }
            return;
          }
          box = fitted;
        }
        var labelKey = [homeKey, frame.x, frame.w, frame.h, Math.round(box.minX), Math.round(box.maxX), Math.round(box.minY), Math.round(box.maxY), sourceOption.viScaleName || ""].join(":");
        if (labelKey === plateKey) return;
        plateKey = labelKey;
        var graphics = sourceOption.graphic;
        if (graphics && !Array.isArray(graphics)) graphics = [graphics];
        var ink = paperDark(sourceOption) ? "#f1f5f9" : "#14253d";
        (graphics || []).some(function(node) {
          var fill = node && node.style && node.style.fill;
          if (typeof fill === "string") { ink = fill; return true; }
          return false;
        });
        var font = "650 18px \"Segoe UI\", system-ui, sans-serif";
        var center = {x: (box.minX + box.maxX) / 2, y: (box.minY + box.maxY) / 2};
        function outwardOf(mid, preferDown) {
          var dx = mid.x - center.x, dy = mid.y - center.y;
          var len = Math.hypot(dx, dy) || 1;
          dx /= len; dy /= len;
          if (preferDown && dy < 0.35) {
            dy = 0.85; dx *= 0.35;
            len = Math.hypot(dx, dy) || 1;
            dx /= len; dy /= len;
          }
          return {x: dx, y: dy};
        }
        var xEdge = null, yEdge = null, yScore = -1;
        axisEdges(box, "x").forEach(function(edge) {
          if (!xEdge || edge.mid.y > xEdge.mid.y) xEdge = edge;
        });
        axisEdges(box, "y").forEach(function(edge) {
          var dx = edge.mid.x - center.x, dy = edge.mid.y - center.y;
          var score = dx * dx + dy * dy;
          if (score > yScore) { yScore = score; yEdge = edge; }
        });
        var scaleLeft = frame.x + frame.w + 28;
        var nextGraphic = [];
        (graphics || []).forEach(function(node) {
          if (!node || typeof node !== "object") return;
          var copy = {};
          for (var name in node) if (Object.prototype.hasOwnProperty.call(node, name)) copy[name] = node[name];
          var style = {};
          var prior = node.style || {};
          for (var field in prior) if (Object.prototype.hasOwnProperty.call(prior, field)) style[field] = prior[field];
          style.font = prior.font || font;
          style.fill = ink;
          style.textAlign = "center";
          style.textVerticalAlign = "middle";
          var edge = node.id === "vi-axis-x" ? xEdge : (node.id === "vi-axis-y" ? yEdge : null);
          if (edge) {
            var anchorX, anchorY, away;
            if (node.id === "vi-axis-x") {
              anchorX = edge.mid.x;
              anchorY = edge.mid.y + 80;
            } else {
              away = outwardOf(edge.mid, false);
              anchorX = edge.mid.x + away.x * 42;
              anchorY = edge.mid.y + away.y * 36;
            }
            var text = style.text ? String(style.text) : "";
            var half = Math.min(92, Math.max(18, text.length * 5.2));
            if (anchorX > scaleLeft - half - 8) anchorX = scaleLeft - half - 12;
            copy.left = Math.max(half + 8, Math.min(width - half - 8, anchorX));
            copy.top = Math.max(12, Math.min(height - 18, anchorY));
            copy.right = "auto";
            copy.bottom = "auto";
            copy.z = 5;
          }
          copy.style = style;
          nextGraphic.push(copy);
        });
        var update = {};
        var hasScale = sourceOption.viSpatialScale === true && sourceOption.visualMap;
        if (hasScale && scaleLeft + 72 < width) {
          var scaleTop = Math.max(frame.top + 8, Math.round(box.minY));
          var scaleH = Math.max(180, Math.round((box.maxY - box.minY) * 0.92));
          if (scaleTop + scaleH > height - 20) scaleH = Math.max(140, height - 20 - scaleTop);
          var placed = {
            orient: "vertical", left: Math.round(scaleLeft), right: "auto",
            top: scaleTop, bottom: "auto", itemWidth: 20, itemHeight: Math.round(scaleH)
          };
          var vm = sourceOption.visualMap;
          if (Array.isArray(vm)) {
            update.visualMap = vm.map(function(entry) {
              var copy = {};
              if (entry && typeof entry === "object") {
                for (var scaleKey in entry) if (Object.prototype.hasOwnProperty.call(entry, scaleKey)) copy[scaleKey] = entry[scaleKey];
              }
              for (var placeKey in placed) copy[placeKey] = placed[placeKey];
              return copy;
            });
          } else if (vm && typeof vm === "object") {
            update.visualMap = Object.assign({}, vm, placed);
          } else {
            update.visualMap = placed;
          }
          el._viSpatialScaled = true;
          var scaleName = sourceOption.viScaleName;
          if (typeof scaleName === "string" && scaleName) {
            nextGraphic.push({
              id: "vi-scale-name", type: "text", silent: true, z: 5,
              left: Math.round(scaleLeft), top: Math.max(8, scaleTop - 22),
              style: {text: scaleName, fill: ink, font: "650 15px \"Segoe UI\", system-ui, sans-serif", textAlign: "left", textVerticalAlign: "bottom"}
            });
          }
        }
        if (nextGraphic.length) update.graphic = nextGraphic;
        if (update.graphic || update.visualMap) {
          applySpatial(update, nextGraphic.length ? {replaceMerge: ["graphic"]} : {});
        }
      } finally {
        el._viPlateLock = false;
      }
    }


    function ensureSpatialReset() {
      if (!sourceOption || !sourceOption.grid3D) {
        var stale = el.querySelector(":scope > .vi-spatial-reset");
        if (stale) stale.remove();
        return;
      }
      if (!document.getElementById("vi-spatial-chrome")) {
        var style = document.createElement("style");
        style.id = "vi-spatial-chrome";
        style.textContent = ".vi-spatial-reset{position:absolute;z-index:5;top:10px;right:12px;border:1px solid rgba(23,45,74,0.22);background:rgba(255,255,255,0.92);color:#172D4A;font:600 13px/1 system-ui,sans-serif;letter-spacing:0.01em;padding:8px 12px;border-radius:999px;cursor:pointer}.vi-spatial-reset:hover{border-color:#2458A6}.vi-spatial-reset:focus-visible{outline:2px solid #2458A6;outline-offset:2px}";
        (document.head || document.documentElement).appendChild(style);
      }
      if (window.getComputedStyle(el).position === "static") el.style.position = "relative";
      var button = el.querySelector(":scope > .vi-spatial-reset");
      if (!button) {
        button = document.createElement("button");
        button.type = "button";
        button.className = "vi-spatial-reset";
        button.textContent = "Reset view";
        button.setAttribute("aria-label", "Reset the 3D camera to the authored view");
        button.addEventListener("pointerdown", function(event) { event.stopPropagation(); });
        button.addEventListener("click", function(event) {
          event.preventDefault();
          event.stopPropagation();
          resetSpatialCamera();
        });
        el.appendChild(button);
      }
      var dark = paperDark(sourceOption);
      button.style.color = dark ? "#e8eef6" : "#172D4A";
      button.style.background = dark ? "rgba(16,26,46,0.88)" : "rgba(255,255,255,0.92)";
      button.style.borderColor = dark ? "rgba(232,238,246,0.35)" : "rgba(23,45,74,0.22)";
    }

    function paperDark(option) {
      var paper = option && (option.backgroundColor || (option.grid3D && option.grid3D.environment));
      if (typeof paper !== "string" || paper.charAt(0) !== "#" || paper.length < 7) return false;
      var r = parseInt(paper.slice(1, 3), 16);
      var g = parseInt(paper.slice(3, 5), 16);
      var b = parseInt(paper.slice(5, 7), 16);
      if (!isFinite(r) || !isFinite(g) || !isFinite(b)) return false;
      return r * 0.2126 + g * 0.7152 + b * 0.0722 < 140;
    }

    function syncSpatialCamera(view) {
      try {
        var model = chart.getModel().getComponent("grid3D", 0);
        var control = chart.getViewOfComponentModel(model)._control;
        if (!control) return;
        if (typeof view.alpha === "number") control.setAlpha(view.alpha);
        if (typeof view.beta === "number") control.setBeta(view.beta);
        if (typeof view.distance === "number") control._setDistance(view.distance);
        if (view.center) control.setCenter(view.center);
        if (control._updateTransform) control._updateTransform();
        var cam = control.getCamera && control.getCamera();
        if (cam && cam.update) cam.update();
      } catch (ignore) {}
    }

    function resetSpatialCamera() {
      var grid = sourceOption && sourceOption.grid3D;
      if (!chartLive() || !grid || Array.isArray(grid)) return;
      var home = grid.viewControl || {};
      var view = {};
      if (typeof home.alpha === "number") view.alpha = home.alpha;
      if (typeof home.beta === "number") view.beta = home.beta;
      if (typeof home.distance === "number") view.distance = home.distance;
      if (Array.isArray(home.center)) view.center = home.center.slice();
      el._viUserZoom = false;
      var width = chart.getWidth();
      var height = chart.getHeight();
      var homeKey = [Math.round(width), Math.round(height),
        Math.round(Number(home.distance) || 180),
        Math.round(Number(home.alpha) || 24),
        Math.round(Number(home.beta) || 40)].join(":");
      var remembered = el._viSpatialHome;
      var patch = {viewControl: view};
      if (remembered && remembered.homeKey === homeKey) {
        patch.left = remembered.x;
        patch.top = remembered.top;
        patch.width = remembered.w;
        patch.height = remembered.h;
        patch.right = "auto";
        patch.bottom = "auto";
        el._viSpatialFrame = {
          homeKey: homeKey, x: remembered.x, top: remembered.top, w: remembered.w, h: remembered.h,
          gutter: remembered.gutter, distance: Number(home.distance) || 180
        };
      } else {
        el._viSpatialFrame = null;
      }
      // Native orbit damping otherwise reapplies the last drag after Reset.
      // Retire only input momentum; retain authored auto-rotation and geometry.
      var resetModel = chart.getModel().getComponent("grid3D", 0);
      var resetControl = resetModel && chart.getViewOfComponentModel(resetModel)._control;
      if (resetControl) {
        if (resetControl.stopAllAnimation) resetControl.stopAllAnimation();
        if (resetControl._rotateVelocity) resetControl._rotateVelocity.set(0, 0);
        if (resetControl._panVelocity) resetControl._panVelocity.set(0, 0);
        resetControl._zoomSpeed = 0;
      }
      chart.setOption({grid3D: patch});
      syncSpatialCamera(view);
      plateKey = "";
      requestAnimationFrame(function() { layoutSpatialInstrument(); });
    }

    // A long provenance caption stays inside the chart. A numeric subtext
    // width is the caller's measure. Overflow other than break is left alone.
    // Grid and legend move only from the built-in tops, and only when the caption wraps.
    function singleComponent(component) {
      if (!component || Array.isArray(component)) return null;
      return component;
    }

    function fitSpatialHeader(beforeLayout) {
      if (!chartLive() || !sourceOption || !sourceOption.grid3D) return;
      var title=singleComponent(sourceOption.title);
      if (!title || (title.textStyle && title.textStyle.rich) || (title.subtextStyle && title.subtextStyle.rich) ||
          (title.left!=null && ![0,12,18,20,24,'left'].includes(title.left)) ||
          (title.top!=null && (typeof title.top!=='number' || title.top>32))) {
        el._viSpatialTitlePatch=null;el._viSpatialHeaderBottom=0;return;
      }
      ensureSpatialReset();
      var button=el.querySelector(':scope > .vi-spatial-reset'), width=chart.getWidth();
      if (!button || width<120) return;
      var key='spatial:'+width+':'+chart.getHeight()+':'+JSON.stringify(title);
      if (key===captionKey) return;
      captionKey=key;
      var left=typeof title.left==='number'?title.left:24, style=title.textStyle || {}, sub=title.subtextStyle || {};
      var measure=Math.max(64,Math.floor(width-left-button.getBoundingClientRect().width-36)), patch={};
      if (typeof style.width!=='number' && (style.overflow==null || style.overflow==='break'))patch.textStyle={width:measure,overflow:'break'};
      if (title.subtext && typeof sub.width!=='number' && (sub.overflow==null || sub.overflow==='break'))patch.subtextStyle={width:Math.max(64,width-left-24),overflow:'break'};
      el._viSpatialTitlePatch=patch;
      if (Object.keys(patch).length) {
        if (typeof beforeLayout==='function')beforeLayout();
        if(initialPaint && initialPaint.chart===chart) {
          var receipt=initialPaint,owner=chart;receipt.finished=false;
          function headerFinished(){receipt.finished=true;owner.off('finished',headerFinished);}
          owner.on('finished',headerFinished);
        }
        var update={title:patch};
        if(sourceOption.media)update.media=sourceOption.media.map(function(branch){
          var result=Object.assign({},branch),option=Object.assign({},branch.option || {}),t=Object.assign({},option.title || {});
          ['textStyle','subtextStyle'].forEach(function(k){if(patch[k])t[k]=Object.assign({},t[k] || {},patch[k]);});
          option.title=t;result.option=option;return result;
        });
        chart.setOption(update);
      }
      var model=chart.getModel().getComponent('title'),view=model && chart.getViewOfComponentModel(model),bottom=0;
      if(view)view.group.traverse(function(node){if(node.type==='text'){
        if(node.getComputedTransform)node.getComputedTransform();
        var r=node.getBoundingRect(),point=node.transformCoordToGlobal(r.x,r.y);bottom=Math.max(bottom,point[1]+r.height);
      }});
      el._viSpatialHeaderBottom=bottom;
      plateKey='';
    }

    function readCategoryRanges() {
      var g=sourceOption&&singleComponent(sourceOption.grid);
      if(!chartLive()||!g||g.viCategoryAuto!==true)return null;
      var out={};chart.getModel().queryComponents({mainType:'dataZoom'}).forEach(function(z){
        if(String(z.id||'').indexOf('vi-category-')!==0)return;
        var range=typeof z.getValueRange==='function'?z.getValueRange():[z.get('startValue'),z.get('endValue')];
        if(range&&range.length===2)out[z.id]=range.slice();
      });
      return out;
    }
    function fitCartesianAxes(beforeLayout) {
      if(!chartLive()||!sourceOption||sourceOption.viEqualUnit||sourceOption.grid3D)return;
      if(sourceOption.graphic&&(Array.isArray(sourceOption.graphic)?sourceOption.graphic.length:true))return;
      var grid=singleComponent(sourceOption.grid);
      if(!grid||grid.viLayoutOwned||!sourceOption.xAxis||!sourceOption.yAxis)return;
      var axes=chart.getModel().queryComponents({mainType:'yAxis'});
      if(axes.some(function(a){return a.get('viLayoutOwned')===true;}))return;
      var gm=chart.getModel().getComponent('grid'),gr=gm&&gm.coordinateSystem&&gm.coordinateSystem.getRect();
      if(!gr||chart.getWidth()<160||gr.height<60)return;
      var sides={left:[],right:[]},edge={left:16,right:16};
      chart.getModel().queryComponents({mainType:'dataZoom'}).forEach(function(z){
        if(z.get('type')!=='slider'||z.get('show')===false)return;
        if(z.get('orient')==='vertical'||(z.get('yAxisIndex')!=null&&z.get('xAxisIndex')==null)) {
          var r=Number(z.get('right')),w=Number(z.get('width'));
          if(Number.isFinite(r)&&Number.isFinite(w))edge.right=Math.max(edge.right,r+w+12);
        }
      });
      chart.getModel().queryComponents({mainType:'visualMap'}).forEach(function(v){
        if(v.get('show')===false||v.get('orient')==='horizontal')return;
        var view=chart.getViewOfComponentModel(v);if(!view)return;
        var r=view.group.getBoundingRect().clone();r.applyTransform(view.group.getComputedTransform());
        if(r.x>chart.getWidth()/2)edge.right=Math.max(edge.right,Math.ceil(chart.getWidth()-r.x+12));
        else if(r.x+r.width<chart.getWidth()/2)edge.left=Math.max(edge.left,Math.ceil(r.x+r.width+12));
      });
      chart.getModel().getSeries().forEach(function(v){
        if(v.subType!=='line'||v.get('endLabel.show')!==true)return;
        var view=chart.getViewOfSeriesModel(v),n=view&&view._endLabel;
        if(n&&!n.ignore&&!n.invisible)edge.right=Math.max(edge.right,Math.ceil(n.getBoundingRect().width+(Number(v.get('endLabel.distance'))||0)+12));
      });
      axes.forEach(function(axis){
        if(axis.get('show')===false)return;
        var labels=axis.get('axisLabel')||{},view=chart.getViewOfComponentModel(axis),tick=0,thick=0;
        if(!view)return;
        view.group.traverse(function(n){
          if(n.type!=='text'||n.ignore||n.invisible||!n.style.text)return;
          var r=n.getBoundingRect().clone(),t=n.getComputedTransform();
          if(t)r.applyTransform([t[0],t[1],t[2],t[3],0,0]);
          if(n.anid==='name'){if(axis.get('nameLocation')==='middle')thick=Math.max(thick,r.width);}
          else if(labels.inside!==true)tick=Math.max(tick,r.width);
        });
        var ticks=axis.get('axisTick')||{},space=tick+(labels.inside===true?0:Number(labels.margin)||0)+(ticks.show===true?Number(ticks.length)||0:0);
        var side=axis.get('position')==='right'?'right':'left';
        sides[side].push({axis:axis,tick:space,thick:thick});
      });
      var patch={grid:{containLabel:false,outerBoundsMode:'same',outerBoundsContain:'axisLabel'},yAxis:[]},changed=gm.get('outerBoundsContain')!=='axisLabel'||gm.get('containLabel')!==false;
      ['left','right'].forEach(function(side){
        var parts=sides[side],offset=0,total=0,maxTick=0;
        parts.forEach(function(v,i){
          var gap=v.thick?12:0,owned=v.axis.option;
          var next={};if(owned.id!=null)next.id=owned.id;
          else next.id=v.axis.id;
          if(v.thick){next.nameGap=Math.ceil(v.tick+gap);if(Math.abs(Number(v.axis.get('nameGap'))-next.nameGap)>.5)changed=true;}
          next.offset=Math.ceil(offset);if(Math.abs((Number(v.axis.get('offset'))||0)-next.offset)>.5)changed=true;
          patch.yAxis[v.axis.componentIndex]=next;
          total=offset+v.tick+v.thick+gap;maxTick=Math.max(maxTick,v.tick);offset=total+12;
        });
        var margin=Math.ceil(edge[side]+total-maxTick);
        if(Math.abs(Number(gm.get(side))-margin)>.5){patch.grid[side]=margin;changed=true;}
      });
      if(!changed)return;
      // Refuse to consume scientific plot geometry just to fill a tiny host.
      var left=patch.grid.left==null?Number(gm.get('left'))||0:patch.grid.left,right=patch.grid.right==null?Number(gm.get('right'))||0:patch.grid.right;
      if(left+right>chart.getWidth()-80)return;
      for(var i=0;i<axes.length;i++)if(!patch.yAxis[i])patch.yAxis[i]={};
      if(typeof beforeLayout==='function')beforeLayout();
      if(initialPaint&&initialPaint.chart===chart){var receipt=initialPaint,owner=chart;receipt.finished=false;function axesFinished(){receipt.finished=true;owner.off('finished',axesFinished);}owner.on('finished',axesFinished);}
      var header=el._viHeaderPatch||{},update=Object.assign({},header,patch);
      update.grid=Object.assign({},header.grid||{},patch.grid);
      var media=sourceOption.media||[];
      if(media.length)update.media=media.map(function(branch){
        var out=Object.assign({},branch),o=Object.assign({},branch.option||{});
        ['title','legend','toolbox'].forEach(function(k){if(header[k])o[k]=Object.assign({},o[k]||{},header[k]);});
        o.grid=Object.assign({},o.grid||{},header.grid||{},patch.grid);
        var old=Array.isArray(o.yAxis)?o.yAxis:o.yAxis?[o.yAxis]:[];
        o.yAxis=patch.yAxis.map(function(v,i){return Object.assign({},old[i]||{},v);});out.option=o;return out;
      });
      chart.setOption(update);
    }

    function fitCategoryViewport(beforeLayout,retainedRanges) {
      if(!chartLive()||!sourceOption)return;
      var rootGrid=singleComponent(sourceOption.grid);if(!rootGrid||rootGrid.viCategoryAuto!==true)return;
      var pairs=sourceOption.dataZoom;
      var generated=(Array.isArray(pairs)?pairs:pairs?[pairs]:[]).filter(function(z){return z&&String(z.id||'').indexOf('vi-category-')===0;});
      if(!generated.length)return; // explicit native zoom collections remain caller-owned
      var model=chart.getModel(),gm=model.getComponent('grid'),area=gm&&gm.coordinateSystem&&gm.coordinateSystem.getRect();
      if(!area||area.width<30||area.height<30)return;
      // The color key owns a real native rectangle, including its labels and
      // handles. Place horizontal navigation above it, not on a fixed row that
      // can intersect a calculable key in a different theme or host size.
      var xBottom=76,vm=model.getComponent('visualMap'),vv=vm&&chart.getViewOfComponentModel(vm);
      if(vv&&vm.get('show')!==false&&vm.get('orient')==='horizontal') {
        var vr=vv.group.getBoundingRect().clone(),vt=vv.group.getComputedTransform();if(vt)vr.applyTransform(vt);
        xBottom=Math.max(76,Math.ceil(chart.getHeight()-vr.y+24));
      }
      if(!rootGrid.viLayoutOwned&&generated.some(function(z){return z.type==='slider'&&z.xAxisIndex!=null;})) {
        var xa=model.getComponent('xAxis'),xf=xa&&(Number(xa.get('axisLabel.fontSize'))||12);
        var needsX=xa&&(xa.get('data')||[]).length>Math.max(2,Math.floor(area.width/Math.max(36,xf*2.8)));
        var reserve=needsX?Math.max(Number(rootGrid.bottom)||0,xBottom+64):(Number(rootGrid.bottom)||140);
        reserve=Math.max(reserve,Number(el._viHeaderPatch&&el._viHeaderPatch.grid&&el._viHeaderPatch.grid.bottom)||0);
        if(Number(gm.get('bottom'))!==reserve) {
          if(typeof beforeLayout==='function')beforeLayout();
          chart.setOption({grid:{bottom:reserve}});
          model=chart.getModel();gm=model.getComponent('grid');area=gm.coordinateSystem.getRect();
        }
      }
      var key=chart.getWidth()+':'+chart.getHeight()+':'+area.x+':'+area.y+':'+area.width+':'+area.height+':'+xBottom;
      if(el._viCategoryFitKey===key)return;
      var updates=[];
      ['x','y'].forEach(function(axis){
        var am=model.getComponent(axis+'Axis');if(!am||am.get('type')!=='category')return;
        var n=(am.get('data')||[]).length,font=Number(am.get('axisLabel.fontSize'))||12;
        var capacity=Math.max(2,Math.floor((axis==='x'?area.width:area.height)/Math.max(axis==='x'?36:22,font*(axis==='x'?2.8:1.7))));
        var active=n>capacity;
        generated.filter(function(z){return z[axis+'AxisIndex']!=null;}).forEach(function(z){
          var cm=model.queryComponents({mainType:'dataZoom',id:z.id})[0];
          var range=retainedRanges&&retainedRanges[z.id];if(!range&&cm)range=typeof cm.getValueRange==='function'?cm.getValueRange():[cm.get('startValue'),cm.get('endValue')];
          var start=range?Number(range[0]):0;
          // An actively panned final window stays at the final supplied category.
          // An untouched full domain still anchors at its first category.
          if(range&&start>0&&Number(range[1])>=n-1)start=n-capacity;
          start=isFinite(start)?Math.max(0,Math.min(start,n-capacity)):0;
          var patch={id:z.id,disabled:!active,startValue:active?start:0,endValue:active?Math.min(n-1,start+capacity-1):Math.max(0,n-1)};
          if(z.type==='slider') {
            patch.show=active;
            if(axis==='x'){patch.left=area.x;patch.width=area.width;patch.bottom=xBottom;patch.height=18;}
            else{patch.top=area.y;patch.height=area.height;patch.right=8;patch.width=18;}
          }
          updates.push(patch);
        });
      });
      el._viCategoryFitKey=key;
      if(typeof beforeLayout==='function')beforeLayout();
      if(initialPaint&&initialPaint.chart===chart){var receipt=initialPaint,owner=chart;receipt.finished=false;function done(){receipt.finished=true;owner.off('finished',done);}owner.on('finished',done);}
      chart.setOption({dataZoom:updates});
    }

    function fitCaption(beforeLayout) {
      if(sourceOption && sourceOption.grid3D){fitSpatialHeader(beforeLayout);return;}
      if (!chartLive() || !sourceOption) return;
      var width = chart.getWidth(), height = chart.getHeight();
      var title = singleComponent(sourceOption.title), grid = singleComponent(sourceOption.grid);
      var cartesian=grid&&sourceOption.xAxis&&sourceOption.yAxis;
      var families=sourceOption.series||[];
      var inset=!cartesian&&families.length&&families.every(function(s){return s.viHeaderAuto===true&&['funnel','treemap','sunburst','chord'].includes(s.type);});
      if(width<80||height<80||(!cartesian&&!inset)||(cartesian&&grid.viLayoutOwned))return;
      grid=grid||{};
      // Multiple/custom title layouts and rich text remain caller-owned.
      if (title && ((title.textStyle && title.textStyle.rich) || (title.subtextStyle && title.subtextStyle.rich))) return;
      if (title && title.left != null && ![0,12,18,20,24,'left'].includes(title.left)) return;
      if (title && title.top != null && (typeof title.top !== 'number' || title.top > 32)) return;
      var media=sourceOption.media || [];
      // Recognize only existing generated header/navigation queries. A custom
      // media header remains the author's layout, not a competing fit policy.
      var custom=media.some(function(branch){
        var o=branch.option || {}, w=o.title && o.title.textStyle && o.title.textStyle.width;
        // The existing quickstart chrome query has no title/dataZoom. Match
        // only its exact generated leaves; arbitrary media layouts stay owned.
        var q=branch.query || {}, g=o.grid || {}, t=o.toolbox || {}, l=o.legend || {};
        var chrome=q.maxWidth===480 && Object.keys(q).length===1 &&
          Object.keys(o).every(function(k){return ['grid','toolbox','legend'].includes(k);}) &&
          Object.keys(g).every(function(k){return k==='top' ? g[k]===156 : (k==='bottom' && [40,44,65,96,112].includes(g[k])) || (k==='right' && [56,72].includes(g[k]));}) &&
          Object.keys(t).every(function(k){return k==='itemSize' ? t[k]===14 : (k==='itemGap' && t[k]===7) || ['iconStyle','emphasis'].includes(k);}) &&
          Object.keys(l).every(function(k){return k==='top' ? l[k]==='auto' : (k==='bottom' && [12,50,56].includes(l[k])) || ['textStyle','pageTextStyle','icon','itemWidth','itemHeight','itemGap'].includes(k);}) &&
          (g.top===156 || t.itemSize===14 || t.itemGap===7);
        var scientific=(sourceOption.series || []).some(function(s){return s.id==='supplied-vectors';}) && Array.isArray(o.graphic) && (([420,700,980].includes(q.maxWidth) && [280,360,420].includes(g.width) && g.width===g.height && o.graphic.length>0 && o.graphic.every(function(v){return v.viGeometryPlate===true;})) || (q.maxWidth===980 && g.left===48 && g.right===36 && g.top===78 && g.bottom===58 && o.graphic.length===0));
        var histogram=families.some(function(s){return s.id==='vi:histogram';}) && q.maxWidth===420 && w===240 && g.top===108 && g.bottom===64 && Object.keys(o).every(function(k){return ['title','series','grid'].includes(k);}) && Array.isArray(o.series) && o.series.length===1 && Object.keys(o.series[0]).length===0;
        var generated=histogram || scientific || chrome || w===620 || w===268 || (inset&&w===240&&q.maxWidth===420) || (Array.isArray(o.dataZoom) && o.dataZoom.some(function(z){return z && String(z.id || '').indexOf('vi-adaptive-')===0;}));
        return !generated && (o.title || (o.grid && o.grid.top!=null) || (o.legend && o.legend.top!=null) || o.toolbox);
      });
      if (custom) return;
      if (!title) {fitFooter();return;}
      function mergeHeader(base,patch) {
        var out=Object.assign({},base || {},patch || {});
        ['textStyle','subtextStyle'].forEach(function(k){if(patch && patch[k])out[k]=Object.assign({},(base || {})[k] || {},patch[k]);});
        return out;
      }
      function applyHeader(patch) {
        el._viHeaderPatch=patch;
        var update=Object.assign({},patch);
        if (media.length) update.media=media.map(function(branch){
          var out=Object.assign({},branch), options=Object.assign({},branch.option || {});
          ['title','grid','legend','toolbox'].forEach(function(k){if(patch[k])options[k]=mergeHeader(options[k],patch[k]);});
          if(patch.series){var prior=Array.isArray(options.series)?options.series:options.series?[options.series]:[];options.series=patch.series.map(function(p,i){return Object.assign({},prior[i]||{},p);});}
          out.option=options;return out;
        });
        // Header geometry is another real native paint, not the earlier
        // setOption's receipt. Re-arm existing observers before each reflow.
        if (typeof beforeLayout==='function') beforeLayout();
        if (initialPaint && initialPaint.chart===chart) {
          var receipt=initialPaint, owner=chart;receipt.finished=false;
          function headerFinished(){receipt.finished=true;owner.off('finished',headerFinished);}
          owner.on('finished',headerFinished);
        }
        chart.setOption(update);
      }
      var key = width + ':' + height + ':' + JSON.stringify(title);
      if (key === captionKey) {fitFooter();return;}
      captionKey = key;
      function rect(group) {
        if (!group) return null;
        if (group.getComputedTransform) group.getComputedTransform();
        var r=group.getBoundingRect(), p=group.transformCoordToGlobal(r.x,r.y);
        return {x:p[0],y:p[1],width:r.width,height:r.height};
      }
      function textRects() {
        var model=chart.getModel().getComponent('title'), view=model && chart.getViewOfComponentModel(model), out=[];
        if(view)view.group.traverse(function(node){if(node.type==='text') {
          // A constrained Text box can span the full caption measure even when
          // the heading is short. Measure its real native glyphs for placement.
          var spans=typeof node.childrenRef==='function'?node.childrenRef().filter(function(n){return n.type==='tspan'&&!n.ignore;}):[];
          var bounds=spans.map(rect),r=rect(node);
          if(bounds.length){var x=Math.min.apply(null,bounds.map(function(b){return b.x;})),y=Math.min.apply(null,bounds.map(function(b){return b.y;}));r={x:x,y:y,width:Math.max.apply(null,bounds.map(function(b){return b.x+b.width;}))-x,height:Math.max.apply(null,bounds.map(function(b){return b.y+b.height;}))-y};}
          out.push({text:node.style.text,rect:r});
        }});
        return out;
      }
      var texts=textRects(), main=texts[0] && texts[0].rect;
      if (!main) {fitFooter();return;}
      var toolbox=singleComponent(sourceOption.toolbox), tool=null;
      if (toolbox && !toolbox.viLayoutOwned && toolbox.show!==false && [18,48,74,81,111].includes(toolbox.top) && toolbox.right===20 && (toolbox.orient==null || toolbox.orient==='horizontal')) {
        var model=chart.getModel().getComponent('toolbox'),view=model && chart.getViewOfComponentModel(model);
        tool=view && rect(view.group);
      }
      var full=Math.max(96,Math.floor(width-main.x-24)), measure=full;
      if (tool && tool.width>0 && tool.x>main.x && tool.y<main.y+main.height && tool.y+tool.height>main.y) measure=Math.max(96,Math.floor(tool.x-main.x-12));
      var style=title.textStyle || {}, sub=title.subtextStyle || {}, patch={title:{}};
      var defaultGap=title.itemGap==null || title.itemGap===4 || title.itemGap===8 || title.itemGap===10;
      var baseGap=title.itemGap==null ? 10 : title.itemGap;
      if(defaultGap)patch.title.itemGap=baseGap;
      if (typeof style.width!=='number' && (style.overflow==null || style.overflow==='break')) patch.title.textStyle={width:measure,overflow:'break'};
      if (title.subtext && typeof sub.width!=='number' && (sub.overflow==null || sub.overflow==='break')) patch.title.subtextStyle={width:full,overflow:'break'};
      // Measure the native wrapped text, rather than estimating characters/lines.
      // A single unwrapped title already fitting the new measure has the
      // same height. Apply its width with the mandatory Cartesian grid patch.
      var sharesGridPaint = cartesian && grid.top >= 64 && grid.top <= 200 &&
        !title.subtext && texts.length === 1 && texts[0].text === title.text &&
        !/[\r\n]/.test(title.text) && main.width + 1 < measure &&
        main.height <= Number(style.lineHeight || 0) + 1;
      if (Object.keys(patch.title).length && !sharesGridPaint) {
        applyHeader(patch);
        texts=textRects();
      }var bottom=0, gapDelta=0;
      if(defaultGap && tool && toolbox.top<=48 && title.subtext && texts[0]) {
        var m=texts[0].rect, gap=Math.max(baseGap,Math.ceil(tool.y+tool.height+8-m.y-m.height));
        gapDelta=gap-baseGap;patch.title.itemGap=gap;
      }
      texts.forEach(function(t,i){bottom=Math.max(bottom,t.rect.y+t.rect.height+(i>0?gapDelta:0));});
      var clearance=20;
      // End-position scientific axis names sit above the plot. Measure their
      // native text height, independent of any in-flight position animation.
      chart.getModel().queryComponents({mainType:'yAxis'}).forEach(function(axis){
        var location=axis.get('nameLocation'), upper=axis.get('inverse') ? location==='start' : location==='end';
        var name=axis.get('name'), view=chart.getViewOfComponentModel(axis);
        if(!upper || !name || !view)return;
        view.group.traverse(function(node){if(node.type==='text' && node.style.text===name)clearance=Math.max(clearance,(Number(axis.get('nameGap')) || 0)+node.getBoundingRect().height+8);});
      });
      var next={}, top=typeof grid.top==='number' ? grid.top : 72;
      if(tool && toolbox.top>=74) {
        var heading=texts[0]&&texts[0].rect;
        var inline=heading&&heading.x+heading.width+24<width-tool.width-20;
        var toolTop=inline?Math.max(18,Math.ceil(heading.y+(heading.height-tool.height)/2)):Math.max(toolbox.top,Math.ceil(bottom+12));
        next.toolbox={top:toolTop};
        bottom=Math.max(bottom,toolTop+tool.height);
      }
      if(inset) {
        var floor=Math.ceil(bottom+18),limit=height-24,lm=chart.getModel().getComponent('legend'),lv=lm&&chart.getViewOfComponentModel(lm);
        if(lm&&lm.get('show')!==false&&lv){var lr=rect(lv.group);if(lr&&lr.y>height/2)limit=Math.min(limit,lr.y-20);}
        var room=Math.max(40,limit-floor),outer=Math.max(20,Math.min((width-100)/2,room/2-14));
        var patches=families.map(function(s,index){
          var p={type:s.type};if(s.id!=null)p.id=s.id;
          if(s.type==='funnel'||s.type==='treemap'){p.top=floor;p.bottom=Math.max(24,height-limit);}
          else {
            var nativeSeries=chart.getModel().getSeries()[index];
            var r=s.radius==null&&nativeSeries?nativeSeries.get("radius"):s.radius,inner=Array.isArray(r)?r[0]:0,previous=Array.isArray(r)?r[1]:r;
            var px=function(v){return typeof v==='string'&&v.indexOf('%')>=0?parseFloat(v)*Math.min(width,height)/200:Number(v)||0;};
            var ratio=previous?Math.max(0,Math.min(.95,px(inner)/px(previous))):0;
            p.center=[width/2,(floor+limit)/2];p.radius=[outer*ratio,outer];
          }
          return p;
        });
        patch.series=patches;if(next.toolbox)patch.toolbox=next.toolbox;applyHeader(patch);captionApplied=true;return;
      }
      // The existing default-header range excludes explicit large/custom insets.
      if (top>=64 && top<=200) next.grid={top:Math.max(64,Math.min(Math.ceil(bottom+clearance),Math.round(height*0.46)))};
      var legend=singleComponent(sourceOption.legend);
      if (legend && (legend.top===44 || legend.top===62)) next.legend={top:Math.max(legend.top,Math.ceil(bottom+8))};
      captionApplied=true;
      if (Object.keys(next).length) {if(next.grid)patch.grid=next.grid;if(next.legend)patch.legend=next.legend;if(next.toolbox)patch.toolbox=next.toolbox;applyHeader(patch);}
      // A native toolbox's padding and themed icon extents resolve only after
      // its authored row is placed. Reserve that actual control region as well.
      // The existing default-grid admission above excludes caller layout.
      if(tool && top>=64 && top<=200) {
        var tm=chart.getModel().getComponent('toolbox'),tv=tm&&chart.getViewOfComponentModel(tm);
        var finalTool=tv&&rect(tv.group), gm=chart.getModel().getComponent('grid');
        var gr=gm&&gm.coordinateSystem&&gm.coordinateSystem.getRect();
        if(finalTool&&gr&&finalTool.y+finalTool.height+12>gr.y) {
          patch.grid=Object.assign({},patch.grid||{},{top:Math.ceil(finalTool.y+finalTool.height+12)});
          applyHeader(patch);
        }
      }

      if(legend && [44,62].includes(legend.top)) {
        var lm=chart.getModel().getComponent('legend'),lv=lm&&chart.getViewOfComponentModel(lm),lg=lv&&rect(lv.group),pg=chart.getModel().getComponent('grid');
        var pr=pg&&pg.coordinateSystem&&pg.coordinateSystem.getRect();
        if(lm&&lm.get('show')!==false&&lg&&pr&&lg.y<height/2&&lg.y+lg.height+10>pr.y) {
          patch.grid=Object.assign({},patch.grid||{},{top:Math.ceil(lg.y+lg.height+10)});applyHeader(patch);
        }
      }

      // Automatic Cartesian space follows the actual native bottom controls.
      // Explicit grid geometry has already opted out above; category matrices
      // and equal-unit scientific views keep their existing family fitting.
      function fitFooter() {
      if(cartesian && !sourceOption.viEqualUnit) {
        var gm=chart.getModel().getComponent('grid'),gr=gm&&gm.coordinateSystem&&gm.coordinateSystem.getRect();
        var endGutter=0;
        chart.getModel().getSeries().forEach(function(series){
          if(series.subType!=='line'||series.get('endLabel.show')!==true)return;
          var view=chart.getViewOfSeriesModel(series),node=view&&view._endLabel;
          if(node&&!node.ignore&&!node.invisible)endGutter=Math.max(endGutter,Math.ceil(node.getBoundingRect().width+(Number(series.get('endLabel.distance'))||0)+12));
        });
        var right=gm&&gm.get('right');
        var hasRightAxis=chart.getModel().queryComponents({mainType:'yAxis'}).some(function(a){return a.get('position')==='right'&&a.get('show')!==false;});
        var endpointRight=Math.max(24,endGutter,hasRightAxis&&typeof right==='number'?right:0);
        if(gr&&typeof right==='number'&&endGutter>0&&Math.abs(endpointRight-right)>.5&&endGutter<width*.45) {
          patch=patch||{};patch.grid=Object.assign({},patch.grid||{},{right:endpointRight});applyHeader(patch);
          gr=gm.coordinateSystem.getRect();
        }
        var controlTop=Infinity;
        if(gr)['legend','visualMap','dataZoom'].forEach(function(kind) {
          chart.getModel().queryComponents({mainType:kind}).forEach(function(z) {
            if(z.get('show')===false||z.get('orient')==='vertical'||
               (kind==='dataZoom'&&z.get('type')!=='slider'))return;
            var view=chart.getViewOfComponentModel(z),r=view&&rect(view.group);
            if(r&&r.width>1&&r.height>1&&r.y>gr.y+gr.height/2)controlTop=Math.min(controlTop,r.y);
          });
        });
        if(Number.isFinite(controlTop)) {
          var inkBottom=0;
          chart.getModel().queryComponents({mainType:'xAxis'}).forEach(function(axis){
            if(axis.get('position')==='top')return;
            var view=chart.getViewOfComponentModel(axis);if(!view)return;
            view.group.traverse(function(node){
              if(node.type!=='text'||node.ignore||node.invisible||!node.style.text)return;
              // Axis labels may still be animating from the previous width.
              // Their native glyph extent is stable; place it at the native
              // target axis anchor instead of reading an in-flight translation.
              var r=node.getBoundingRect().clone(),transform=node.getComputedTransform();
              if(transform)r.applyTransform([transform[0],transform[1],transform[2],transform[3],0,0]);
              var anchor=gr.y+gr.height+(Number(axis.get('offset'))||0);
              if(node.anid==='name') {
                if(axis.get('nameLocation')==='middle')anchor+=Number(axis.get('nameGap'))||0;
              } else {
                var labels=axis.get('axisLabel')||{},ticks=axis.get('axisTick')||{};
                var distance=(Number(labels.margin)||0)+(ticks.show===true?(Number(ticks.length)||0):0);
                anchor+=labels.inside===true?-distance:distance;
              }
              inkBottom=Math.max(inkBottom,anchor+r.y+r.height);
            });
          });
          var room=Math.min(Math.max(0,Math.ceil(inkBottom+12-controlTop)),Math.max(0,Math.floor(gr.height-80)));
          var baseBottom=Number(gm.get('bottom'));
          if(room>0&&Number.isFinite(baseBottom)){patch=patch||{};patch.grid=Object.assign({},patch.grid||{},{bottom:baseBottom+room});applyHeader(patch);}
        }
      }
      separateEndLabels();
      }
      function separateEndLabels() {
        if(!chartLive()||el._viSeparatingEnds)return;
        var labels=[];
        chart.getModel().getSeries().forEach(function(series){
          if(series.subType!=='line'||series.get('endLabel.show')!==true)return;
          var view=chart.getViewOfSeriesModel(series),node=view&&view._endLabel;
          if(!node||node.ignore||node.invisible)return;
          var box=node.getBoundingRect().clone(),transform=node.getComputedTransform();
          if(transform)box.applyTransform(transform);
          if(!(box.width>1)||!(box.height>1))return;
          labels.push({series:series,box:box,id:series.get('id')});
        });
        if(labels.length<2)return;
        labels.sort(function(a,b){return a.box.y-b.box.y||a.box.x-b.box.x;});
        var gap=6,shifts=labels.map(function(){return 0;});
        function hits(a,b){return a.x<b.x+b.width&&b.x<a.x+a.width;}
        for(var i=1;i<labels.length;i++){
          var above=labels[i-1].box,top=labels[i].box.y+shifts[i];
          var floor=above.y+shifts[i-1]+above.height+gap;
          if(hits(above,labels[i].box)&&top<floor)shifts[i]+=floor-top;
        }
        var height=chart.getHeight(),margin=4;
        var last=labels[labels.length-1];
        var overflow=last.box.y+shifts[shifts.length-1]+last.box.height+margin-height;
        if(overflow>0)for(var j=0;j<shifts.length;j++)shifts[j]-=overflow;
        var underflow=margin-(labels[0].box.y+shifts[0]);
        if(underflow>0)for(var k=0;k<shifts.length;k++)shifts[k]+=underflow;
        var changed=false,patchSeries=[];
        labels.forEach(function(item,i){
          if(!item.id||Math.abs(shifts[i])<1)return;
          changed=true;
          var current=item.series.get('endLabel.offset');
          var cx=Array.isArray(current)?Number(current[0])||0:0;
          var cy=Array.isArray(current)?Number(current[1])||0:0;
          var end={show:true,offset:[cx,cy+shifts[i]]};
          var formatter=item.series.get('endLabel.formatter');
          if(formatter!=null)end.formatter=formatter;
          var distance=item.series.get('endLabel.distance');
          if(distance!=null)end.distance=distance;
          patchSeries.push({id:item.id,endLabel:end});
        });
        if(!changed)return;
        el._viSeparatingEnds=true;
        try{chart.setOption({series:patchSeries});}
        finally{el._viSeparatingEnds=false;}
      }
      fitFooter();

    }

    function tooltipPatch(patch) {
      if (!sourceOption || !patch || !Object.prototype.hasOwnProperty.call(patch,'tooltip') ||
          !patch.tooltip || Array.isArray(patch.tooltip) || typeof patch.tooltip !== 'object') return null;
      var previous=singleComponent(sourceOption.tooltip) || {};
      return Object.assign({},previous,patch.tooltip);
    }

    function fitHeaderPatch(patch,beforeLayout,categoryRanges,combinedTooltip) {
      if (!sourceOption || !patch) return;
      var authoredTip=tooltipPatch(patch);
      if (authoredTip) {
        sourceOption=Object.assign({},sourceOption,{tooltip:authoredTip});
        if (!combinedTooltip) {
          if (beforeLayout) beforeLayout();
          chart.setOption(boundedTooltips({tooltip:authoredTip}));
        }
      }
      var next=Object.assign({},sourceOption), changed=false;
      ['title','grid','grid3D','legend','toolbox','media','viEqualUnit','xAxis','yAxis','dataZoom'].forEach(function(key){
        if (!Object.prototype.hasOwnProperty.call(patch,key)) return;
        changed=true;var old=singleComponent(next[key]),value=singleComponent(patch[key]);
        if (!old || !value) {next[key]=patch[key];return;}
        next[key]=Object.assign({},old,value);
        ['textStyle','subtextStyle','viewControl'].forEach(function(style){if(value[style])next[key][style]=Object.assign({},old[style] || {},value[style]);});
      });
      if (changed) {sourceOption=next;captionKey='';el._viCategoryFitKey='';fitCaption(beforeLayout);fitCartesianAxes(beforeLayout);fitCategoryViewport(beforeLayout,categoryRanges);fitCaption(beforeLayout);fitVectorAspect(beforeLayout);if(next.grid3D)layoutSpatialInstrument(beforeLayout);}
    }

    function fillHostBox() {
      if (!el.closest) return;
      if (el.closest(".vi-resize-host, .vi-layout, .vi-layout-grid, [data-vi-panel], [data-vi-tabs], .vi-tabs, .vi-resize-section, [data-vi-sizing='host']")) {
        el.style.setProperty("width", "100%", "important");
        el.style.setProperty("height", "100%", "important");
      }
    }

    function observe() {
      if (window.PlotEngine && window.PlotEngine.sizing && typeof window.PlotEngine.sizing.prepare === "function") {
        try { window.PlotEngine.sizing.prepare(el); } catch (ignore) {}
      }
      fillHostBox();
      if (observer || typeof ResizeObserver !== "function") {
        return;
      }
      observer = new ResizeObserver(function() {
        if (!chartLive()) {
          return;
        }
        fillHostBox();
        resizeTo(el.clientWidth, el.clientHeight);
      });
      observer.observe(el);
    }

    /* vi-display-start */
    function displayOption(option) {
      if (!option || option.dataset == null) {
        return option;
      }
      if (datasetPipeline(option.dataset) || option.visualMap != null || seriesNeedsDataset(option.series)) {
        return option;
      }
      var copy = {};
      for (var key in option) {
        if (Object.prototype.hasOwnProperty.call(option, key) && key !== "dataset") {
          copy[key] = option[key];
        }
      }
      return copy;
    }

    function seriesNeedsDataset(series) {
      if (!Array.isArray(series) || series.length === 0) {
        return true;
      }
      for (var i = 0; i < series.length; i++) {
        var item = series[i];
        if (!item || typeof item !== "object") {
          return true;
        }
        if (item.datasetIndex != null || item.datasetId != null) {
          return true;
        }
        if (!ownsData(item)) {
          return true;
        }
        if (encodeNames(item.encode)) {
          return true;
        }
      }
      return false;
    }

    function ownsData(item) {
      return Array.isArray(item.data) || Array.isArray(item.nodes) ||
        Array.isArray(item.links) || Array.isArray(item.edges);
    }

    function encodeNames(encode) {
      if (!encode || typeof encode !== "object") {
        return false;
      }
      for (var key in encode) {
        if (!Object.prototype.hasOwnProperty.call(encode, key)) {
          continue;
        }
        var value = encode[key];
        if (typeof value === "string") {
          return true;
        }
        if (Array.isArray(value)) {
          for (var j = 0; j < value.length; j++) {
            if (typeof value[j] === "string") {
              return true;
            }
          }
        }
      }
      return false;
    }

    function datasetPipeline(dataset) {
      var list = Array.isArray(dataset) ? dataset : [dataset];
      for (var i = 0; i < list.length; i++) {
        var item = list[i];
        if (!item || typeof item !== "object") {
          return true;
        }
        if (item.transform != null || item.fromDatasetId != null || item.fromTransformResult != null) {
          return true;
        }
      }
      return false;
    }
    /* vi-display-end */

    function updateMode(controls) {
      var mode = controls && controls.update;
      if (mode === "merge" || mode === "reset") {
        return mode;
      }
      return "replace";
    }

    function sameEngine(controls) {
      var renderer = (controls && controls.renderer) || "canvas";
      var theme = (controls && controls.theme) || "";
      return renderer === liveRenderer && theme === liveTheme;
    }

    function mergeUpdate(controls) {
      var update = {notMerge: false};
      var replaceMerge = controls && controls.replaceMerge;
      if (Array.isArray(replaceMerge) && replaceMerge.length > 0) {
        update.replaceMerge = replaceMerge;
      }
      return update;
    }

    /* vi-series-start */
    function registerMaps(controls) {
      var resources = controls && controls.registerMaps;
      if (!Array.isArray(resources)) return;
      resources.forEach(function(resource) {
        if (!resource || typeof resource.id !== "string" || !resource.geoJSON ||
            resource.geoJSON.type !== "FeatureCollection") throw new Error("PE_MAP: invalid local resource");
        // Content-addressed names prevent same-name chart resources colliding.
        if (!echarts.getMap(resource.id)) echarts.registerMap(resource.id, resource.geoJSON);
      });
    }

    function registerPainters(controls) {
      var series = controls && controls.registerSeries;
      var registered = 0;
      if (Array.isArray(series)) {
        for (var i = 0; i < series.length; i++) {
          var item = series[i];
          if (!item || typeof item.name !== "string" || item.name.length === 0 ||
              typeof item.render !== "function") {
            continue;
          }
          echarts.registerCustomSeries(item.name, item.render);
          registered += 1;
        }
      }
      return registered;
    }
    /* vi-series-end */

    // Built-in presentation. Explicit option fields still win. Omitted
    // controls.theme selects "vi". "vi-dark" is the matching dark theme.
    // "dark" remains the ECharts built-in. Smooth stays off.
    var viFont = "\"Segoe UI\", system-ui, -apple-system, BlinkMacSystemFont, sans-serif";

    function viTheme(dark) {
      var ink = dark ? "#e5e7eb" : "#18263b";
      var muted = dark ? "#d6dee8" : "#5c6b80";
      var rule = dark ? "rgba(214,222,232,0.42)" : "#e3eaf2";
      var accent = dark ? "#7cb4ff" : "#1d4e89";
      var palette = dark
        ? ["#7cb4ff", "#ffb15a", "#5eead4", "#fb7185", "#c4b5fd", "#7dd3fc", "#f5d27a", "#9dcc8a"]
        : ["#1d4e89", "#e07a2f", "#0e8f7a", "#c43b52", "#6b46c1", "#3c7ea6", "#c4962c", "#4a6741"];
      var title = {
        left: "center",
        top: 6,
        itemGap: 4,
        textStyle: {
          color: dark ? "#f8fafc" : ink,
          fontSize: 20,
          fontWeight: "700",
          fontFamily: viFont
        },
        subtextStyle: {
          color: muted,
          fontSize: 11,
          fontWeight: "500",
          lineHeight: 15,
          fontFamily: viFont
        }
      };
      if (dark) {
        title.textStyle.textShadowColor = "#38bdf8";
        title.textStyle.textShadowBlur = 14;
        title.textStyle.textShadowOffsetX = 0;
        title.textStyle.textShadowOffsetY = 0;
      }
      function guideAxis(split) {
        return {
          axisLine: {
            show: !split,
            lineStyle: { color: dark ? "rgba(214,222,232,0.78)" : "#c5d0dc", width: 1 }
          },
          axisTick: { show: false },
          axisLabel: { color: ink, fontSize: 12, fontFamily: viFont, margin: 12, hideOverlap: true },
          nameTextStyle: { color: muted, fontSize: 12, fontFamily: viFont, fontWeight: "600" },
          nameGap: 26,
          splitLine: { show: split, lineStyle: { color: rule, type: "dashed", width: 1 } },
          splitArea: { show: false }
        };
      }
      return {
        color: palette,
        backgroundColor: dark ? {
          type: "linear", x: 0, y: 0, x2: 0, y2: 1,
          colorStops: [
            { offset: 0, color: "#162033" },
            { offset: 1, color: "#101826" }
          ]
        } : "#ffffff",
        textStyle: { color: ink, fontFamily: viFont, fontSize: 13 },
        title: title,
        legend: {
          type: "scroll",
          icon: "roundRect",
          itemWidth: 14,
          itemHeight: 8,
          itemGap: 16,
          textStyle: { color: ink, fontSize: 12, fontFamily: viFont }
        },
        tooltip: {
          confine: true,
          backgroundColor: dark ? "rgba(15,23,42,0.96)" : "rgba(255,255,255,0.98)",
          borderColor: dark ? "rgba(148,163,184,0.35)" : "#e2e8f0",
          borderWidth: 1,
          padding: [10, 12],
          textStyle: { color: ink, fontSize: 13, fontFamily: viFont },
          extraCssText: dark
            ? "border-radius:12px;box-shadow:0 12px 32px rgba(0,0,0,0.38);"
            : "border-radius:12px;box-shadow:0 10px 28px rgba(15,23,42,0.12);",
          axisPointer: { type: "line", lineStyle: { color: muted, width: 1, type: "dashed" } }
        },
        toolbox: {
          right: 8,
          top: 4,
          iconStyle: { borderColor: muted },
          emphasis: { iconStyle: { borderColor: accent } }
        },
        grid: { containLabel: true, left: 28, right: 24, top: 72, bottom: 40 },
        dataZoom: {
          borderColor: "transparent",
          backgroundColor: dark ? "rgba(148,163,184,0.12)" : "#eef2f6",
          fillerColor: dark ? "rgba(124,180,255,0.24)" : "rgba(29,78,137,0.16)",
          handleStyle: { color: accent, borderColor: accent },
          textStyle: { color: muted },
          brushSelect: false,
          moveHandleSize: 6
        },
        categoryAxis: guideAxis(false),
        timeAxis: guideAxis(false),
        logAxis: guideAxis(true),
        valueAxis: guideAxis(true),
        line: {
          lineStyle: { width: 2.5, cap: "round", join: "round" },
          symbol: "circle",
          symbolSize: 7,
          smooth: false,
          emphasis: { focus: "series", lineStyle: { width: 3.5 } },
          select: { lineStyle: { width: 3.5 }, itemStyle: { borderWidth: 2, borderColor: dark ? "#f8fafc" : "#18263b" } }
        },
        bar: {
          barMaxWidth: 64,
          itemStyle: {
            borderRadius: [5, 5, 0, 0],
            shadowBlur: dark ? 10 : 8,
            shadowColor: dark ? "rgba(0,0,0,0.35)" : "rgba(15,23,42,0.10)",
            shadowOffsetY: 2
          },
          emphasis: { focus: "series" },
          select: { itemStyle: { borderWidth: 2, borderColor: dark ? "#f8fafc" : "#18263b" } }
        },
        scatter: {
          symbolSize: 12,
          itemStyle: {
            shadowBlur: 6,
            shadowColor: dark ? "rgba(0,0,0,0.35)" : "rgba(15,23,42,0.12)"
          },
          emphasis: { focus: "series", scale: 1.25 },
          select: { itemStyle: { borderWidth: 2, borderColor: dark ? "#f8fafc" : "#18263b" } }
        },
        pie: {
          itemStyle: {
            borderColor: dark ? "#111827" : "#ffffff",
            borderWidth: 2,
            borderRadius: 5
          },
          label: { color: ink, fontFamily: viFont, fontSize: 12 },
          emphasis: { scale: true, scaleSize: 6 }
        },
        candlestick: {
          itemStyle: {
            color: "#0e8f7a",
            color0: "#c43b52",
            borderColor: "#0e8f7a",
            borderColor0: "#c43b52"
          }
        },
        sankey: {
          nodeWidth: 16,
          nodeGap: 12,
          lineStyle: { color: "gradient", curveness: 0.5, opacity: 0.62 },
          itemStyle: { borderWidth: 0 },
          label: { color: ink, fontFamily: viFont, fontSize: 12, fontWeight: "600" }
        },
        funnel: {
          gap: 6,
          label: { color: ink, fontFamily: viFont, fontSize: 12, fontWeight: "600" }
        },
        gauge: {
          progress: { show: true, roundCap: true, width: 16 },
          axisLine: {
            roundCap: true,
            lineStyle: { width: 16, color: [[1, dark ? "rgba(148,163,184,0.25)" : "#e6edf5"]] }
          },
          pointer: { width: 5, length: "62%", itemStyle: { color: accent } },
          anchor: { show: true, showAbove: true, size: 12, itemStyle: { color: accent } },
          axisTick: { lineStyle: { color: muted } },
          splitLine: { lineStyle: { color: muted } },
          axisLabel: { color: ink, fontFamily: viFont },
          detail: { fontSize: 28, fontWeight: "700", color: ink, fontFamily: viFont },
          title: { color: muted, fontSize: 13, fontFamily: viFont }
        },
        heatmap: {
          itemStyle: {
            borderRadius: 3,
            borderWidth: 2,
            borderColor: dark ? "#111827" : "#ffffff"
          }
        },
        graph: {
          itemStyle: { borderWidth: 1, borderColor: dark ? "rgba(255,255,255,0.7)" : "#ffffff" },
          lineStyle: { width: 1.5, opacity: 0.75, curveness: 0.08 },
          label: { color: ink, fontFamily: viFont, fontWeight: "600" },
          emphasis: { focus: "adjacency" },
          select: { itemStyle: { borderWidth: 2, borderColor: dark ? "#f8fafc" : "#18263b" } }
        },
        treemap: {
          itemStyle: { borderWidth: 2, gapWidth: 2, borderColor: dark ? "#111827" : "#ffffff" },
          label: { fontFamily: viFont, fontWeight: "600" }
        },
        sunburst: {
          itemStyle: { borderWidth: 2, borderColor: dark ? "#111827" : "#ffffff" },
          label: { fontFamily: viFont, fontWeight: "600" }
        },
        radar: {
          axisName: { color: ink, fontFamily: viFont, fontSize: 12 },
          splitLine: { lineStyle: { color: rule } },
          splitArea: { areaStyle: { color: dark ? ["rgba(124,180,255,0.06)", "rgba(124,180,255,0.02)"] : ["rgba(29,78,137,0.05)", "rgba(255,255,255,0.0)"] } },
          axisLine: { lineStyle: { color: rule } }
        },
        boxplot: {
          itemStyle: {
            color: dark ? "rgba(124,180,255,0.35)" : "rgba(29,78,137,0.18)",
            borderColor: accent,
            borderWidth: 1.5
          }
        },
        parallel: {
          lineStyle: { width: 1.5, opacity: 0.55 },
          inactiveOpacity: 0.05,
          activeOpacity: 0.9
        },
        parallelAxis: {
          nameTextStyle: { color: muted, fontFamily: viFont, fontWeight: "600" },
          axisLabel: { color: ink, fontFamily: viFont },
          axisLine: { lineStyle: { color: rule } }
        },
        tree: {
          itemStyle: { color: accent, borderColor: dark ? "#111827" : "#ffffff", borderWidth: 1 },
          lineStyle: { color: muted, width: 1.25, curveness: 0.45 },
          label: { color: ink, fontFamily: viFont, fontSize: 12 }
        },
        calendar: {
          itemStyle: { borderWidth: 2, borderColor: dark ? "#111827" : "#ffffff" },
          dayLabel: { color: muted, fontFamily: viFont },
          monthLabel: { color: ink, fontFamily: viFont, fontWeight: "600" },
          yearLabel: { color: muted, fontFamily: viFont }
        },
        lines: {
          lineStyle: { width: 1.5, opacity: 0.85, curveness: 0.2 }
        },
        visualMap: {
          textStyle: { color: ink, fontFamily: viFont, fontSize: 12 },
          inRange: { color: dark ? ["#1e3a5f", "#7cb4ff", "#ffb15a"] : ["#d6e4f0", "#1d4e89", "#e07a2f"] }
        },
        grid3D: {
          environment: dark ? "#101826" : "#ffffff",
          axisLine: { lineStyle: { color: dark ? "rgba(214,222,232,0.78)" : "#c5d0dc" } },
          axisPointer: {
            show: true,
            lineStyle: { color: accent },
            label: { textStyle: { color: ink, fontFamily: viFont, backgroundColor: dark ? "rgba(15,23,42,0.92)" : "rgba(255,255,255,0.94)" } }
          },
          splitLine: { lineStyle: { color: rule } },
          light: {
            main: { intensity: 1.12, shadow: false, alpha: 38, beta: 32 },
            ambient: { intensity: 0.52 }
          },
          viewControl: {
            projection: "perspective",
            autoRotate: false,
            damping: 0.82,
            rotateSensitivity: 1,
            zoomSensitivity: 1,
            panSensitivity: 1,
            minDistance: 40,
            maxDistance: 480,
            alpha: 24,
            beta: 40
          }
        },
        xAxis3D: {
          nameTextStyle: { color: muted, fontFamily: viFont, fontWeight: "600" },
          axisLabel: { color: ink, fontFamily: viFont, textStyle: { color: ink, fontFamily: viFont } },
          axisLine: { lineStyle: { color: dark ? "rgba(214,222,232,0.78)" : "#c5d0dc" } },
          splitLine: { lineStyle: { color: rule } }
        },
        yAxis3D: {
          nameTextStyle: { color: muted, fontFamily: viFont, fontWeight: "600" },
          axisLabel: { color: ink, fontFamily: viFont, textStyle: { color: ink, fontFamily: viFont } },
          axisLine: { lineStyle: { color: dark ? "rgba(214,222,232,0.78)" : "#c5d0dc" } },
          splitLine: { lineStyle: { color: rule } }
        },
        zAxis3D: {
          nameTextStyle: { color: muted, fontFamily: viFont, fontWeight: "600" },
          axisLabel: { color: ink, fontFamily: viFont, textStyle: { color: ink, fontFamily: viFont } },
          axisLine: { lineStyle: { color: dark ? "rgba(214,222,232,0.78)" : "#c5d0dc" } },
          splitLine: { lineStyle: { color: rule } }
        },
        scatter3D: {
          symbolSize: 10,
          itemStyle: { opacity: 0.9 },
          emphasis: { itemStyle: { opacity: 1 }, label: { show: false } }
        },
        surface: {
          shading: "lambert",
          wireframe: { show: true, lineStyle: { width: 0.6, color: dark ? "rgba(232,238,246,0.22)" : "rgba(24,38,59,0.18)" } }
        },
        line3D: {
          lineStyle: { width: 3 }
        },
        animationDuration: 480,
        animationEasing: "cubicOut",
        animationDurationUpdate: 450
      };
    }

    function shiftHex(hex, amount) {
      var n = parseInt(hex.slice(1), 16);
      var channels = [(n >> 16) & 255, (n >> 8) & 255, n & 255];
      return "#" + channels.map(function(channel) {
        var mixed = Math.round(channel + (255 - channel) * amount);
        var text = mixed.toString(16);
        return text.length === 1 ? "0" + text : text;
      }).join("");
    }

    function barGradient(hex) {
      return {
        type: "linear", x: 0, y: 0, x2: 0, y2: 1,
        colorStops: [
          {offset: 0, color: shiftHex(hex, 0.5)},
          {offset: 1, color: hex}
        ]
      };
    }

    // Unstyled bars pick up a vertical highlight of their own series color.
    // An explicit itemStyle.color, including a cleared color, stays as supplied.
    function polishBars(option, themeName) {
      if (!option || !Array.isArray(option.series)) return option;
      var dark = themeName === "vi-dark" || themeName === "dark" || themeName === "midnight" ||
        option.backgroundColor === "#111827" || option.backgroundColor === "#0f172a";
      var builtin = !themeName || themeName === "vi" || themeName === "vi-dark" ||
        themeName === "dark" || themeName === "midnight";
      var palette = Array.isArray(option.color) && option.color.length
        ? option.color
        : viTheme(dark).color;
      var stampColor = builtin && !(Array.isArray(option.color) && option.color.length);
      var maps = option.visualMap == null ? [] : (Array.isArray(option.visualMap) ? option.visualMap : [option.visualMap]);
      var changed = false;
      var series = [];
      for (var i = 0; i < option.series.length; i++) {
        var item = option.series[i];
        var style = item && item.itemStyle;
        var raw = palette[i % palette.length];
        var hexOk = typeof raw === "string" && /^#[0-9A-Fa-f]{6}$/.test(raw);
        // A native visualMap owns its targeted color channel. Do not stamp a
        // categorical fallback over the renderer's Y-dependent visual metadata.
        var colorMapped = maps.some(function(map) {
          if (!map || !map.inRange || !map.inRange.color) return false;
          var targets = map.seriesIndex;
          return targets == null || targets === "all" || targets === i || (Array.isArray(targets) && targets.indexOf(i) >= 0);
        });
        if (item && hexOk && !colorMapped && (item.type === "line" || item.type === "scatter")) {
          var lineStyle = item.lineStyle;
          var hasLine = lineStyle && Object.prototype.hasOwnProperty.call(lineStyle, "color");
          var hasItem = style && Object.prototype.hasOwnProperty.call(style, "color");
          if (!hasLine && !hasItem) {
            var colored = {};
            for (var lineKey in item) {
              if (Object.prototype.hasOwnProperty.call(item, lineKey)) colored[lineKey] = item[lineKey];
            }
            if (item.type === "line") {
              var nextLine = {};
              if (lineStyle) {
                for (var lineName in lineStyle) {
                  if (Object.prototype.hasOwnProperty.call(lineStyle, lineName)) nextLine[lineName] = lineStyle[lineName];
                }
              }
              nextLine.color = raw;
              colored.lineStyle = nextLine;
            }
            var nextItem = {};
            if (style) {
              for (var itemName in style) {
                if (Object.prototype.hasOwnProperty.call(style, itemName)) nextItem[itemName] = style[itemName];
              }
            }
            nextItem.color = raw;
            colored.itemStyle = nextItem;
            series.push(colored);
            changed = true;
            continue;
          }
        }
        if (!item || item.type !== "bar" || item.stack != null ||
            (style && Object.prototype.hasOwnProperty.call(style, "color")) || !hexOk) {
          series.push(item);
          continue;
        }
        var next = {};
        for (var key in item) {
          if (Object.prototype.hasOwnProperty.call(item, key)) next[key] = item[key];
        }
        var painted = {};
        if (style) {
          for (var name in style) {
            if (Object.prototype.hasOwnProperty.call(style, name)) painted[name] = style[name];
          }
        }
        painted.color = barGradient(raw);
        next.itemStyle = painted;
        series.push(next);
        changed = true;
      }
      if (!changed && !stampColor) return option;
      var copy = {};
      for (var optionKey in option) {
        if (Object.prototype.hasOwnProperty.call(option, optionKey)) copy[optionKey] = option[optionKey];
      }
      if (changed) copy.series = series;
      if (stampColor) copy.color = palette;
      return copy;
    }

    function viewPose(grid) {
      if (!grid || typeof grid !== "object") return null;
      var item = Array.isArray(grid) ? grid[0] : grid;
      if (!item || typeof item !== "object") return null;
      var view = item.viewControl || {};
      return {
        alpha: view.alpha == null ? null : view.alpha,
        beta: view.beta == null ? null : view.beta,
        distance: view.distance == null ? null : view.distance
      };
    }

    function sameView(a, b) {
      return !!a && !!b && a.alpha === b.alpha && a.beta === b.beta && a.distance === b.distance;
    }

    // A frame that repeats the authored camera keeps the pose the user is
    // already holding. A frame that supplies a different pose uses that pose.
    function keepSpatialCamera(option) {
      var next = viewPose(option && option.grid3D);
      if (!next) return option;
      var live = null;
      if (chartLive() && sameView(authoredView, next)) {
        try {
          var grid = chart.getModel().getComponent("grid3D", 0);
          live = grid && grid.option && grid.option.viewControl;
        } catch (ignore) {
          live = null;
        }
      }
      authoredView = next;
      if (!live) return option;
      var copy = {};
      for (var key in option) {
        if (Object.prototype.hasOwnProperty.call(option, key)) copy[key] = option[key];
      }
      var source = Array.isArray(option.grid3D) ? (option.grid3D[0] || {}) : option.grid3D;
      var gridCopy = {};
      for (var name in source) {
        if (Object.prototype.hasOwnProperty.call(source, name)) gridCopy[name] = source[name];
      }
      var view = {};
      var sourceView = source.viewControl || {};
      for (var field in sourceView) {
        if (Object.prototype.hasOwnProperty.call(sourceView, field)) view[field] = sourceView[field];
      }
      if (typeof live.alpha === "number") view.alpha = live.alpha;
      if (typeof live.beta === "number") view.beta = live.beta;
      if (typeof live.distance === "number") view.distance = live.distance;
      if (Array.isArray(live.center)) view.center = live.center.slice();
      gridCopy.viewControl = view;
      copy.grid3D = gridCopy;
      return copy;
    }

    // ECharts writes its visual-map state back onto the object it was given.
    // A later frame that reuses that object draws the surface in default gray.
    function detachVisualMap(option) {
      if (!option || option.visualMap == null) return option;
      var copy = {};
      for (var key in option) {
        if (Object.prototype.hasOwnProperty.call(option, key)) copy[key] = option[key];
      }
      // Detach mutable presentation containers without serializing away JS callbacks.
      function clone(value) {
        if (Array.isArray(value)) return value.map(clone);
        if (value && typeof value === "object" &&
            (Object.getPrototypeOf(value) === Object.prototype || Object.getPrototypeOf(value) === null)) {
          var out = {};
          Object.keys(value).forEach(function(key) { out[key] = clone(value[key]); });
          return out;
        }
        return value;
      }
      copy.visualMap = clone(option.visualMap);
      return copy;
    }

    // Describe authored intent, not private selection/transport dimensions.
    // Callers can supply detailed accessible text or explicitly disable aria.
    function accessibleOption(option) {
      if (!option || (option.aria && option.aria.enabled === false)) return option;
      var aria = option.aria || {}, label = aria.label || {};
      if (label.description != null) return option;
      var title = Array.isArray(option.title) ? option.title[0] : option.title;
      var series = Array.isArray(option.series) ? option.series : option.series ? [option.series] : [];
      var names = series.map(function(s) { return (s.name ? String(s.name) + " (" : "") + String(s.type || "custom") + (s.name ? ")" : ""); });
      var description = (title && title.text ? String(title.text) + ". " : "") + "Interactive visualization" + (names.length ? ". Supplied series: " + names.join(", ") + "." : ".");
      return Object.assign({}, option, {aria: Object.assign({}, aria, {enabled: true, label: Object.assign({}, label, {description: description})})});
    }

    // The reader setting wins at display time. The supplied option is unchanged.
    function quietMotion(option) {
      if (!option) return option; /*viQuietMotion*/
      if (!(window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches)) return option;
      var copy = {};
      for (var key in option) {
        if (Object.prototype.hasOwnProperty.call(option, key)) copy[key] = option[key];
      }
      copy.animation = false;
      copy.animationDuration = 0;
      copy.animationDurationUpdate = 0;
      return copy;
    }

    function containPointLabels(option) {
      if(!option || !Array.isArray(option.series))return option;
      function series(entry) {
        if(!entry || !['scatter','effectScatter'].includes(entry.type))return entry;
        var layout=entry.labelLayout;
        if(layout!=null && (typeof layout!=='object' || Object.keys(layout).some(function(k){return k!=='hideOverlap';})))return entry;
        var out=Object.assign({},entry),label=Object.assign({},entry.label || {});
        // Native explicit width/overflow/layout remain caller owned. The default
        // uses the native label manager and measures the full literal text.
        if(label.width!=null || label.rich || label.rotate || Array.isArray(label.position) || typeof label.position==='function' || (typeof label.position==='string' && !['top','bottom','left','right'].includes(label.position)) || (label.overflow!=null && label.overflow!=='break'))return entry;
        if(label.overflow==null)label.overflow='break';
        out.label=label;
        // Native collision hiding remains available, but its supplied label
        // columns must remain readable on ordinary native hover. An authored
        // tooltip formatter or explicit tooltip encode stays authoritative.
        var encode=entry.encode || {},tip=option.tooltip || {};
        if(typeof label.formatter==='string' && encode.tooltip==null && tip.formatter==null && !(entry.tooltip && entry.tooltip.formatter!=null)) {
          var fields=[],match,pattern=/\{@([^}]+)\}/g;
          while((match=pattern.exec(label.formatter))!==null)fields.push(/^\[\d+\]$/.test(match[1])?Number(match[1].slice(1,-1)):match[1]);
          if(fields.length)out.encode=Object.assign({},encode,{tooltip:[].concat(encode.x || [],encode.y || [],fields).filter(function(value,i,a){return a.indexOf(value)===i;})});
        }
        out.labelLayout=function(params) {
          var margin=8,w=Math.max(16,chart.getWidth()-2*margin),h=chart.getHeight(),r=params.labelRect;
          if(!r)return {};
          var model=chart.getModel().getSeriesByIndex(params.seriesIndex),data=model && model.getData(params.dataType);
          var mark=data && data.getItemGraphicEl(params.dataIndex),text=mark && mark.getTextContent();
          // Scatter items are native symbol groups; the label belongs to the
          // symbol path, not the group. Measure its actual themed font.
          if(!text && mark && mark.traverse)mark.traverse(function(node){if(!text && node.getTextContent)text=node.getTextContent();});
          var labelModel=data && data.getItemModel(params.dataIndex).getModel('label');
          var style=Object.assign({},text && text.style || {},{text:params.text,width:null,height:null,align:'left',verticalAlign:'top'});
          if(!text && labelModel && labelModel.getFont)style.font=labelModel.getFont();
          var natural=new echarts.graphic.Text({style:style}).getBoundingRect(),measure=Math.min(Math.ceil(natural.width)+1,w);
          style.width=measure;style.overflow='break';
          var measured=new echarts.graphic.Text({style:style}).getBoundingRect();
          // Preserve the native anchor: a top label grows upward when it
          // wraps, rather than covering its own point and intercepting hover.
          var position=labelModel && labelModel.get('position');
          var align=(labelModel && labelModel.get('align')) || (position==='top'||position==='bottom'?'center':position==='left'?'right':position==='right'?'left':params.align || 'left');
          var vertical=(labelModel && labelModel.get('verticalAlign')) || (position==='top'?'bottom':position==='bottom'?'top':position==='left'||position==='right'?'middle':params.verticalAlign || 'top');
          var ax=align==='center'?.5:align==='right'?1:0,ay=vertical==='middle'?.5:vertical==='bottom'?1:0;
          var x=r.x+ax*r.width,y=r.y+ay*r.height;
          return Object.assign({},layout || {},{
            x:Math.max(margin+ax*measured.width,Math.min(x,chart.getWidth()-margin-(1-ax)*measured.width)),
            y:Math.max(margin+ay*measured.height,Math.min(y,h-margin-(1-ay)*measured.height)),
            width:measure,align:align,verticalAlign:vertical});
        };
        return out;
      }
      return Object.assign({},option,{series:option.series.map(series)});
    }

    function calendarCellAxes(cell) {
      function num(v){return typeof v==="number"&&isFinite(v);}
      if(num(cell))return ["x","y"];
      if(Array.isArray(cell)&&cell.length===2){
        if(num(cell[0])&&num(cell[1]))return ["x","y"];
        if(num(cell[0])&&cell[1]==="auto")return ["x"];
        if(cell[0]==="auto"&&num(cell[1]))return ["y"];
      }
      return [];
    }

    function releaseCalendarFill(option) {
      if(!option||!option.calendar)return option;
      var many=Array.isArray(option.calendar);
      var items=many?option.calendar:[option.calendar];
      var stretch={x:["right","width"],y:["bottom","height"]};
      var changed=false;
      var out=items.map(function(cal){
        if(!cal||typeof cal!=="object")return cal;
        var axes=calendarCellAxes(cal.cellSize);
        if(!axes.length)return cal;
        var copy=Object.assign({},cal);
        axes.forEach(function(axis){
          stretch[axis].forEach(function(key){
            if(Object.prototype.hasOwnProperty.call(copy,key)){delete copy[key];changed=true;}
          });
        });
        return copy;
      });
      if(!changed)return option;
      var next=Object.assign({},option);
      next.calendar=many?out:out[0];
      return next;
    }

    // ECharts otherwise paints a fixed blue label on both crosshair axes.
    // Invert the chart's own text and paper. Keep formatter, precision and
    // explicit label choices at global, tooltip and individual axis scope.
    function pointerContrast(option) {
      var text = option.textStyle || {};
      var paper = option.backgroundColor;
      if (!text.color || typeof paper !== "string" || paper === "transparent") return option;
      var pointer = option.axisPointer || {};
      if (Array.isArray(pointer) || option.axisPointer === false) return option;
      var label = Object.assign({
        color: paper, backgroundColor: text.color, fontFamily: text.fontFamily || viFont,
        fontSize: text.fontSize || 14, fontWeight: 600, padding: [4, 7]
      }, pointer.label);
      return Object.assign({}, option, {axisPointer: Object.assign({}, pointer, {label: label})});
    }

    function shownOption(option, controls, omitDataset) {
      var shown = omitDataset ? displayOption(option || {}) : (option || {});
      shown = pointerContrast(releaseCalendarFill(shown));
      shown = containPointLabels(boundedTooltips(keepSpatialCamera(polishBars(shown, (controls && controls.theme) || ""))));
      if (shown && Object.prototype.hasOwnProperty.call(shown, "viVisualMotion")) {
        var quiet = {};
        for (var key in shown) {
          if (key !== "viVisualMotion" && Object.prototype.hasOwnProperty.call(shown, key)) quiet[key] = shown[key];
        }
        shown = quiet;
      }
      lastShown = installDataView(detachVisualMap(accessibleOption(quietMotion(shown))),chart,controls && controls.theme);
      return lastShown;
    }

    function ensureViThemes() {
      if (!echarts || typeof echarts.registerTheme !== "function") return;
      echarts.registerTheme("vi", viTheme(false));
      echarts.registerTheme("vi-dark", viTheme(true));
    }

    function chartKeySpec(option) {
      var series = (option && option.series) || [];
      var map = null;
      var histogram = null;
      for (var i = 0; i < series.length; i++) {
        var item = series[i];
        if (!item) continue;
        if (item.id === "regions" && item.data) map = item;
        if (item.id === "vi:histogram" && item.data) histogram = item;
      }
      if (map) return { kind: "category", names: map.data.map(function(row) { return row && row.name; }) };
      if (histogram && histogram.data.length) return { kind: "bin", rows: histogram.data };
      var source = option && option.dataset && option.dataset[0] && option.dataset[0].source;
      if (source && !Array.isArray(source)) {
        var fields = Object.keys(source).filter(function(key) { return key !== "value" && Array.isArray(source[key]); });
        if (fields.length) return { kind: "category", names: source[fields[0]].slice() };
      }
      return null;
    }

    function bindChartKeys() {
      if (!el || el.__peKeys) return;
      el.__peKeys = true;
      if (el.tabIndex < 0) el.tabIndex = 0;
      var index = -1;
      el.addEventListener("keydown", function(event) {
        if (event.altKey || event.ctrlKey || event.metaKey) return;
        if (event.key !== "ArrowLeft" && event.key !== "ArrowRight" && event.key !== "Enter") return;
        var option;
        try { option = chart.getOption(); } catch (error) { return; }
        var spec = chartKeySpec(option);
        if (!spec) return;
        event.preventDefault();
        event.stopPropagation();
        if (spec.kind === "bin") {
          if (!spec.rows.length || event.key === "Enter") return;
          index = event.key === "ArrowRight" ? (index + 1) % spec.rows.length : (index - 1 + spec.rows.length) % spec.rows.length;
          try {
            chart.dispatchAction({ type: "downplay", seriesId: "vi:histogram" });
            chart.dispatchAction({ type: "highlight", seriesId: "vi:histogram", dataIndex: index });
          } catch (error) {}
          var row = spec.rows[index];
          el.dataset.peKeyName = String(row[0]) + "-" + String(row[1]);
          el.dispatchEvent(new CustomEvent("pe-chart-key", { bubbles: true, detail: { kind: "bin", index: index, low: Number(row[0]), high: Number(row[1]) } }));
          return;
        }
        var names = (spec.names || []).filter(function(name) { return name != null; });
        if (!names.length) return;
        if (event.key === "ArrowRight" || event.key === "ArrowLeft") {
          index = event.key === "ArrowRight" ? (index + 1) % names.length : (index - 1 + names.length) % names.length;
          try {
            chart.dispatchAction({ type: "downplay" });
            chart.dispatchAction({ type: "highlight", seriesIndex: 0, dataIndex: index });
            chart.dispatchAction({ type: "showTip", seriesIndex: 0, dataIndex: index });
          } catch (error) {}
          el.dataset.peKeyName = String(names[index]);
          return;
        }
        if (index < 0) index = 0;
        el.dataset.peKeyName = String(names[index]);
        el.dispatchEvent(new CustomEvent("pe-chart-key", { bubbles: true, detail: { kind: "category", index: index, name: String(names[index]) } }));
      });
    }

    // Measure automatic chrome with the real numeric extents. Only the
    // synchronous layout pass sees this scaffold, never the public model.
    function lineLayout(option) {
      function one(v) { return Array.isArray(v) ? (v.length===1 ? v[0] : null) : v; }
      var series=one(option.series), ds=one(option.dataset);
      if(!series || series.type!=='line' || series.data || series.stack || series.showSymbol!==false ||
         series.endLabel?.show || series.label?.show || series.markLine || series.markArea || series.markPoint ||
         option.animation!==false || option.options || !ds || !ds.source || ds.transform || option.graphic ||
         option.timeline || option.baseOption || Array.isArray(option.media) && option.media.some(m=>m?.option?.series || m?.option?.dataset) ||
         one(option.xAxis)?.type!=='value' || one(option.yAxis)?.type!=='value' ||
         !Array.isArray(option.media || []) || !Array.isArray(ds.dimensions) || ds.dimensions.length!==2 || !series.encode) return;
      var src=ds.source, x=src[series.encode.x], y=src[series.encode.y];
      if(!Array.isArray(x) || !Array.isArray(y) || x.length<50000 || x.length!==y.length ||
         Object.keys(src).length!==2 || x===y) return;
      var loX=0,hiX=0,loY=0,hiY=0;
      for(var i=0;i<x.length;i++){
        if(!Number.isFinite(x[i])||!Number.isFinite(y[i])) return;
        if(x[i]<x[loX])loX=i;
        if(x[i]>x[hiX])hiX=i;
        if(y[i]<y[loY])loY=i;
        if(y[i]>y[hiY])hiY=i;
      }
      var indices=[0,loX,hiX,loY,hiY,x.length-1].sort((a,b)=>a-b);
      var source=Object.fromEntries(Object.keys(src).map(k=>[k,indices.map(i=>src[k][i])]));
      var small=Object.assign({},ds,{source:source});
      return Object.assign({},option,{dataset:Array.isArray(option.dataset)?[small]:small});
    }

    // The line consumes the gradient metadata. Only a tooltip or highlight
    // needs the individual marker colour. Use the renderer's own colour map.
    function paintDenseDataset(option) {
      var model=chart.getModel(), s=model.getSeriesByIndex(0), vm=model.getComponent('visualMap');
      var spec=Array.isArray(option.visualMap)?option.visualMap[0]:option.visualMap;
      // Measuring the gradient bounds rebuilds the path proxy. Detach the
      // layout canvas so that measurement cannot append the entire line
      // to the live stroke. The painter attaches its context for drawing.
      var view=chart.getViewOfSeriesModel(s);
      view.group.traverse(function(node) {
        if(node.type==='ec-polyline') node.path?.setContext(null);
      });
      var update={dataset:option.dataset};
      if(!spec || spec.id!=='vi-theme-value' || spec.show!==false || spec.type!=='continuous' ||
         spec.seriesIndex!==0 || spec.dimension!==1 || !spec.inRange || Object.keys(spec.inRange).join()!=='color' ||
         spec.outOfRange || spec.range || spec.target || !vm || typeof vm.targetVisuals?.inRange?.color?.mapValueToVisual!=='function' ||
         Object.keys(vm.targetVisuals.inRange).join()!=='color' || spec.calculable || spec.pieces || spec.categories ||
         model.getComponent('visualMap',1) || !s || 'large' in s.option || 'largeThreshold' in s.option ||
         s.option.sampling!=='none' || s.option.showSymbol!==false || s.option.colorBy==='data') {
        chart.setOption(update);
        return;
      }
      // Large mode suppresses the per-row visual pass. Limit it to this
      // update so later option changes, brush and zoom use normal semantics.
      s.option.large=true;
      s.option.largeThreshold=50000;
      try { chart.setOption(update); }
      finally {
        delete s.option.large;
        delete s.option.largeThreshold;
      }
      var data=s.getData(), meta=data.getVisual('visualMeta'), get=data.getItemVisual;
      if(!s.pipelineContext.large || !meta?.length) return;
      var dim=vm.getDataDimensionIndex(data), clear=data.clearAllVisual;
      // Drop the lookup when the same data object is restyled or filtered.
      data.clearAllVisual=function() {
        this.getItemVisual=get;
        this.clearAllVisual=clear;
        return clear.apply(this,arguments);
      };
      data.getItemVisual=function(index,key) {
        var value=get.call(this,index,key);
        if((key!=='style' && key!=='colorFromPalette') || this.getVisual('visualMeta')!==meta ||
           !Number.isInteger(index) || index<0 || index>=this.count()) return value;
        if(key==='colorFromPalette') return false;
        var v=this.getStore().get(dim,index), map=vm.targetVisuals[vm.getValueState(v)].color;
        if(!map) return value;
        return Object.assign({},value,{[this.getVisual('drawType')]:map.mapValueToVisual(v)});
      };
    }

    function initChart(x, controls) {
      var initOpts = plainInit(controls.init);
      initOpts.renderer = controls.renderer || "canvas";
      liveRenderer = initOpts.renderer;
      liveTheme = controls.theme || "";
      ensureViThemes();
      if (controls.registerTheme && controls.registerTheme.name) {
        echarts.registerTheme(
          controls.registerTheme.name,
          controls.registerTheme.theme || {}
        );
      }
      if (window.PlotEngine && window.PlotEngine.sizing && typeof window.PlotEngine.sizing.prepare === "function") {
        try { window.PlotEngine.sizing.prepare(el); } catch (ignore) {}
      }
      if (el.clientWidth > 0 && el.clientHeight > 0) {
        lastWidth = el.clientWidth;
        lastHeight = el.clientHeight;
      }
      try { chart = echarts.init(el, controls.theme || "vi", initOpts); }
      catch (initError) { el.__viPaint={ok:false,empty:false,missing:[],code:'VI_RENDER_INIT'}; el.setAttribute('data-vi-render','VI_RENDER_INIT'); throw initError; }
      retainGLExport(chart);
      // Subscribe before the first setOption: animation-disabled engines can finish
      // before the language host attaches. This receipt is consumed once, for this engine.
      var paintedChart=chart, receipt={chart:chart,finished:false};initialPaint=receipt;
      function initialFinished(){receipt.finished=true;paintedChart.off('finished',initialFinished);}
      paintedChart.on('finished',initialFinished);
      var full=shownOption((x && x.option) || {}, controls, true);
      var layout=lastWidth>0 && lastHeight>0 && initOpts.renderer==='canvas' && !controls.on?.length && lineLayout(full);
      try { chart.setOption(layout || full, {notMerge: true}); }
      catch (optionError) { el.__viPaint={ok:false,empty:false,missing:[],code:'VI_RENDER_INIT'}; el.setAttribute('data-vi-render','VI_RENDER_INIT'); throw optionError; }
      viMarkPaint(el, chart, lastShown);
      motionFrom = (x && x.option) || null;
      el.__viMotionPhase = "supplied";
      el.__viMotionT = 1;
      var bound = bindHandlers(controls);
      var connected = applyGroup(controls);
      // init has already sized the renderer. Still run the responsive fits,
      // and resize normally if explicit init dimensions differ from the host.
      appliedWidth = chart.getWidth();
      appliedHeight = chart.getHeight();
      if (lastWidth > 0 && lastHeight > 0) {
        resizeTo(lastWidth, lastHeight);
      }
      if(layout) {
        receipt.finished=false;
        paintedChart.on('finished',initialFinished);
        try { paintDenseDataset(full); }
        catch (error) {
          el.__viPaint={ok:false,empty:false,missing:[],code:'VI_RENDER_INIT'};
          el.setAttribute('data-vi-render','VI_RENDER_INIT');
          throw error;
        }
        viMarkPaint(el,chart,full);
      }
      mark(controls, bound, connected);
      observe();
      trackWidget(el,dispose);
      bindChartKeys();
    }

    function finite3(value) {
      return Array.isArray(value) && value.length >= 3 &&
        typeof value[0] === "number" && typeof value[1] === "number" && typeof value[2] === "number" &&
        isFinite(value[0]) && isFinite(value[1]) && isFinite(value[2]);
    }

    function coordsOf(data) {
      if (!Array.isArray(data) || !data.length) return null;
      var rows = [];
      for (var i = 0; i < data.length; i++) {
        var item = data[i];
        var value = Array.isArray(item) ? item : (item && Array.isArray(item.value) ? item.value : null);
        if (!finite3(value)) return null;
        var key = null;
        if (item && !Array.isArray(item)) {
          if (item.id != null && item.id !== "") key = String(item.id);
          else if (item.name != null && item.name !== "") key = "name:" + String(item.name);
        }
        rows.push({x: value[0], y: value[1], z: value[2], key: key, template: item});
      }
      return rows;
    }

    function spatialKind(type) {
      return type === "line3D" || type === "scatter3D" || type === "surface";
    }

    // Same supplied identity, same vertex count. A changed topology snaps.
    function glidePlan(fromOption, toOption) {
      if (!toOption || toOption.viVisualMotion !== "matched-vertices") return null;
      if (window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches) return null;
      var fromSeries = fromOption && Array.isArray(fromOption.series) ? fromOption.series : null;
      var toSeries = Array.isArray(toOption.series) ? toOption.series : null;
      if (!fromSeries || !toSeries) return null;
      var fromBy = {};
      var fromCount = 0;
      for (var i = 0; i < fromSeries.length; i++) {
        var prior = fromSeries[i];
        if (!prior || !spatialKind(prior.type) || prior.id == null || prior.id === "") continue;
        fromBy[String(prior.id)] = prior;
        fromCount += 1;
      }
      var plans = [];
      var vertices = 0;
      var moved = false;
      for (var k = 0; k < toSeries.length; k++) {
        var next = toSeries[k];
        if (!next || !spatialKind(next.type) || next.id == null || next.id === "") continue;
        var prev = fromBy[String(next.id)];
        if (!prev || prev.type !== next.type) return null;
        if (next.type === "surface" && JSON.stringify(prev.dataShape || null) !== JSON.stringify(next.dataShape || null)) return null;
        var fromRows = coordsOf(prev.data);
        var toRows = coordsOf(next.data);
        if (!fromRows || !toRows) return null;
        var order = [];
        var fromKeys = {};
        var keyed = true;
        for (var r = 0; r < fromRows.length; r++) {
          if (!fromRows[r].key) { keyed = false; break; }
          if (Object.prototype.hasOwnProperty.call(fromKeys, fromRows[r].key)) return null;
          fromKeys[fromRows[r].key] = r;
        }
        if (keyed) {
          var seen = {};
          for (var t = 0; t < toRows.length; t++) {
            if (!toRows[t].key || !Object.prototype.hasOwnProperty.call(fromKeys, toRows[t].key)) return null;
            if (seen[toRows[t].key]) return null;
            seen[toRows[t].key] = true;
            order.push(fromKeys[toRows[t].key]);
          }
          if (order.length !== fromRows.length) return null;
        } else if (fromRows.length !== toRows.length) {
          return null;
        } else {
          for (var n = 0; n < toRows.length; n++) order.push(n);
        }
        for (var p = 0; p < toRows.length; p++) {
          var origin = fromRows[order[p]];
          if (origin.x !== toRows[p].x || origin.y !== toRows[p].y || origin.z !== toRows[p].z) moved = true;
        }
        vertices += toRows.length;
        plans.push({index: k, fromRows: fromRows, toRows: toRows, order: order});
        delete fromBy[String(next.id)];
      }
      if (Object.keys(fromBy).length || plans.length !== fromCount || !plans.length || !moved || vertices > 8000) return null;
      return plans;
    }

    function motionTriple(value) {
      function n(v) {
        return typeof v === "number" && isFinite(v) ? String(Math.round(v * 10000) / 10000) : String(v);
      }
      return n(value[0]) + ", " + n(value[1]) + ", " + n(value[2]);
    }

    // Hover text during a glide names the paint and the supplied target.
    // A surface row stays an array, so the supplied triple comes from the plan.
    function motionTooltip(params, plan) {
      var item = params && params.data;
      var visual = Array.isArray(item) ? item : (item && Array.isArray(item.value) ? item.value : null);
      var supplied = item && Array.isArray(item.supplied) ? item.supplied : null;
      if (!supplied && plan && params && typeof params.dataIndex === "number") {
        var dest = plan.toRows[params.dataIndex];
        if (dest) supplied = [dest.x, dest.y, dest.z];
      }
      if (!visual) return "";
      if (!supplied) return "Drawn " + motionTriple(visual);
      return "Drawn " + motionTriple(visual) + "<br>Supplied " + motionTriple(supplied);
    }

    function paintGlide(base, plans, t) {
      var copy = {};
      for (var key in base) {
        if (Object.prototype.hasOwnProperty.call(base, key)) copy[key] = base[key];
      }
      var series = base.series.slice();
      for (var p = 0; p < plans.length; p++) {
        var plan = plans[p];
        var source = series[plan.index];
        var data = new Array(plan.toRows.length);
        var surface = source.type === "surface";
        for (var i = 0; i < plan.toRows.length; i++) {
          var origin = plan.fromRows[plan.order[i]];
          var dest = plan.toRows[i];
          var x = origin.x + (dest.x - origin.x) * t;
          var y = origin.y + (dest.y - origin.y) * t;
          var z = origin.z + (dest.z - origin.z) * t;
          var template = dest.template;
          var supplied = [dest.x, dest.y, dest.z];
          if (surface || Array.isArray(template)) {
            var row = (Array.isArray(template) ? template : template.value).slice();
            row[0] = x;
            row[1] = y;
            row[2] = z;
            // A surface keeps array rows so visualMap still colors dimension 2.
            // Paths and point clouds carry the seek target on the vertex.
            data[i] = surface ? row : {value: row, supplied: supplied, viPaint: "visual"};
          } else {
            var item = {};
            for (var field in template) {
              if (Object.prototype.hasOwnProperty.call(template, field) && field !== "supplied" && field !== "viPaint") {
                item[field] = template[field];
              }
            }
            var value = template.value.slice();
            value[0] = x;
            value[1] = y;
            value[2] = z;
            item.value = value;
            item.supplied = supplied;
            item.viPaint = "visual";
            data[i] = item;
          }
        }
        var seriesCopy = {};
        for (var name in source) {
          if (Object.prototype.hasOwnProperty.call(source, name)) seriesCopy[name] = source[name];
        }
        seriesCopy.data = data;
        seriesCopy.tooltip = {show: true, formatter: (function(bound) {
          return function(params) { return motionTooltip(params, bound); };
        })(plan)};
        series[plan.index] = seriesCopy;
      }
      copy.series = series;
      var notes = Array.isArray(copy.graphic) ? copy.graphic.slice() : [];
      notes.push({
        id: "vi-motion-state",
        type: "text",
        left: 18,
        bottom: 10,
        z: 100,
        zlevel: 10,
        style: {
          text: "Visual paint. The supplied frame is the seek target.",
          fill: "#9a3412",
          font: "600 13px \"Segoe UI\", system-ui, sans-serif"
        }
      });
      copy.graphic = notes;
      return copy;
    }

    function markFocusable() {
      if (!el || el.tabIndex >= 0) return;
      el.tabIndex = 0; /*viFocus*/
      if (document.getElementById("vi-focus-style")) return;
      var style = document.createElement("style");
      style.id = "vi-focus-style";
      style.textContent = ".html-widget:focus-visible,.plotengine:focus-visible{outline:3px solid #38bdf8;outline-offset:2px;box-shadow:0 0 0 1px #0f172a;}"; /*viFocusHalo*/
      (document.head || document.documentElement).appendChild(style);
    }

    var instance = {
      renderValue: function(x) {
        if(x&&x.size)viApplyHostSize(el,x.size);
        markFocusable();
        captionKey = "";
        captionApplied = false;
        plateKey = "";
        el._viSpatialFrame = null;
        el._viSpatialScaled = false;
        el._viMediaKey = "";
        el._viPlateTries = 0;
        el._viPlateFinished = false;
        var controls = (x && x.controls) || {};
        // Named painters are page-global. Register before merge, reset, and init.
        registerMaps(controls);
        registeredSeries = registerPainters(controls);
        var mode = updateMode(controls);
        if(mode==='merge')finishMotion();
        sourceOption=(x&&x.option)||null;
        if (mode === "merge" && chartLive()) {
          stopGlide();
          motionFrom = null;
          el.__viMotionPhase = "supplied";
          el.__viMotionT = 1;
          el.__viSuppliedRows = null;
          chart.setOption(shownOption((x && x.option) || {}, controls, false), mergeUpdate(controls));
          var mergePaint=viAssessPaint(chart, lastShown);
          if(!mergePaint.ok || !mergePaint.empty){el.__viPaint=mergePaint;el.setAttribute('data-vi-render',mergePaint.ok?'ready':mergePaint.code);}
          unbind();
          var bound = bindHandlers(controls);
          var connected = applyGroup(controls);
          if (lastWidth > 0 && lastHeight > 0) {
            resizeTo(lastWidth, lastHeight);
          }
          mark(controls, bound, connected);
          observe();
          return;
        }
        if (mode === "reset" && chartLive() && sameEngine(controls)) {
          var nextOption = (x && x.option) || {};
          motionControls=controls;
          el.__viSuppliedFrame = nextOption;
          var plan = glidePlan(motionFrom, nextOption);
          stopGlide();
          var token = glideToken;
          var keys = null;
          function applySpatial(option, phase, at) {
            if (!chartLive() || token !== glideToken) return false;
            el.__viMotionPhase = phase;
            el.__viMotionT = at;
            var shownSpatial=shownOption(option, controls, true);
            chart.setOption(shownSpatial, {notMerge: true});
            viMarkPaint(el, chart, shownSpatial);
            motionFrom = option;
            if (phase === "visual" && plan) {
              el.__viSuppliedRows = plan.map(function(item) {
                return item.toRows.map(function(row) { return [row.x, row.y, row.z]; });
              });
            } else {
              el.__viSuppliedRows = null;
            }
            return true;
          }
          var reduceMotion = !!(window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches); /*viReducedGlide*/
          if (!plan || reduceMotion) {
            applySpatial(nextOption, "supplied", 1);
          } else {
            var started = (window.performance && performance.now) ? performance.now() : Date.now();
            var glideMs = 1500;
            var glideGap = 100;
            var lastPaint = started;
            applySpatial(paintGlide(nextOption, plan, 0), "visual", 0);
            function tick(now) {
              glideFrame=null;
              if (token !== glideToken || !chartLive()) return;
              if (keys === null && window.VISelection) {
                try { keys = window.VISelection.capture(chart) || []; } catch (ignore) { keys = []; }
              }
              var elapsed = now - started;
              if (elapsed >= glideMs) {
                applySpatial(nextOption, "supplied", 1);
                if (keys && keys.length && window.VISelection) {
                  try { window.VISelection.select(chart, keys, true, true); } catch (ignore) {}
                }
                return;
              }
              if (now - lastPaint >= glideGap) {
                lastPaint = now;
                var u = elapsed / glideMs;
                var eased = u * u * (3 - 2 * u);
                applySpatial(paintGlide(nextOption, plan, eased), "visual", eased);
              }
              glideFrame=requestAnimationFrame(tick);
            }
            glideFrame=requestAnimationFrame(tick);
          }
          unbind();
          var resetBound = bindHandlers(controls);
          var resetConnected = applyGroup(controls);
          if (lastWidth > 0 && lastHeight > 0) {
            resizeTo(lastWidth, lastHeight);
          }
          mark(controls, resetBound, resetConnected);
          observe();
          return;
        }
        unbind();
        if (chartLive()) {
          releaseGpu(el);
          chart.dispose();
        }
        chart = null;
        stopGlide();
        motionFrom = null;
        el.__viMotionPhase = "supplied";
        el.__viMotionT = 1;
        el.__viSuppliedRows = null;
        authoredView = null;
        appliedWidth = 0;
        appliedHeight = 0;
        initChart(x, controls);
      },
      resize: function(newWidth, newHeight) {
        fillHostBox();
        var w = el.clientWidth;
        var h = el.clientHeight;
        if (w > 0 && h > 0) {
          resizeTo(w, h);
          return;
        }
        resizeTo(newWidth, newHeight);
      },
      dispose: dispose,
      finishMotion: finishMotion,
      prepareTooltipPatch: function(patch) {
        var tip=tooltipPatch(patch);
        return tip && boundedTooltips({tooltip:tip}).tooltip;
      },
      fitHeader: fitHeaderPatch,
      getCategoryRanges: readCategoryRanges,
      getSuppliedOption: function(){return sourceOption;},
      takeInitialPaint: function(){var receipt=initialPaint;initialPaint=null;return receipt;},
      getChart: function() {
        return chart;
      }
    };
    el.__viInstance = instance;
    return instance;
  }
};

function viInstanceOf(el) {
  if (!el) return null;
  if (typeof HTMLWidgets !== "undefined" && HTMLWidgets && typeof HTMLWidgets.find === "function" && el.id) {
    try {
      var found = HTMLWidgets.find("#" + CSS.escape(el.id));
      if (found) return found;
    } catch (ignore) {}
  }
  return el.__viInstance || null;
}

var VI_GL_SERIES={scatter3D:1,line3D:1,bar3D:1,surface:1,lines3D:1,polygons3D:1,scatterGL:1,graphGL:1,flowGL:1,map3D:1,linesGL:1};
function viRequestedTypes(option) {
  var series=option && option.series, types=[];
  if(!series) return types;
  if(!Array.isArray(series)) series=[series];
  for(var i=0;i<series.length;i++){
    if(series[i] && typeof series[i].type==='string' && series[i].type) types.push(series[i].type);
  }
  return types;
}
function viAssessPaint(chart, option) {
  /*viPaintAssess*/
  var requested=viRequestedTypes(option);
  if(!requested.length) return {ok:true, empty:true, missing:[], code:null};
  var present=Object.create(null);
  try {
    var model=chart && chart.getModel && chart.getModel();
    // Legend filtering changes visibility, not registered scientific series.
    if(!model || typeof model.eachRawSeries!=='function') throw new Error('model');
    model.eachRawSeries(function(series){
      var kind=series && (series.subType || (series.option && series.option.type));
      if(kind) present[kind]=(present[kind]||0)+1;
    });
  } catch (ignore) {
    return {ok:false, empty:false, missing:requested.slice(), code:'VI_RENDER_INIT'};
  }
  var wanted=Object.create(null);
  requested.forEach(function(kind){wanted[kind]=(wanted[kind]||0)+1;});
  var missing=[];
  Object.keys(wanted).forEach(function(kind){
    var short=(wanted[kind]||0)-(present[kind]||0);
    for(var n=0;n<short;n++) missing.push(kind);
  });
  if(!missing.length) return {ok:true, empty:false, missing:[], code:null};
  var extension=missing.every(function(kind){return VI_GL_SERIES[kind];});
  return {ok:false, empty:false, missing:missing, code:extension?'VI_RENDER_EXTENSION':'VI_RENDER_SERIES'};
}
function viMarkPaint(el, chart, option) {
  var result=viAssessPaint(chart, option);
  el.__viPaint=result;
  el.setAttribute('data-vi-render', result.ok ? 'ready' : result.code);
  return result;
}

function viMount(el, x) {
  /*viSharedMount*/
  if (!el || el.nodeType !== 1) throw new Error("VI_MOUNT: element required");
  var prior = el.__viInstance;
  if (prior && typeof prior.dispose === "function") {
    try { prior.dispose(); } catch (ignore) {}
  }
  var instance = viDefinition.factory(el, el.clientWidth || 0, el.clientHeight || 0);
  instance.renderValue(x || {});
  return instance;
}

function viFormatSupplied(value, policy) {
  policy = policy || {};
  var digits = policy.digits == null ? 4 : (policy.digits | 0);
  var fraction = policy.fraction == null ? 2 : (policy.fraction | 0);
  var kind = policy.kind || "number";
  var unit = policy.unit || "";
  var notation = policy.notation || "decimal";
  var v = value;
  if (typeof v !== "number" || !isFinite(v)) return "";
  var sym = "";
  var key = String(unit || "").toLowerCase();
  if (key === "usd" || key === "dollar" || key === "dollars") sym = "$";
  else if (key === "eur" || key === "euro" || key === "euros") sym = "\u20ac";
  else if (key === "gbp") sym = "\u00a3";
  else if (key === "jpy" || key === "cny") sym = "\u00a5";
  function money(n) {
    var neg = n < 0 || Object.is(n, -0);
    var body = Math.abs(n).toLocaleString(undefined, {minimumFractionDigits: 2, maximumFractionDigits: fraction});
    if (body.indexOf(".") >= 0) {
      var cut = body.replace(/0+$/, "");
      var frac = cut.slice(cut.indexOf(".") + 1);
      body = frac.length < 2 ? cut + "0".repeat(2 - frac.length) : cut;
    }
    if (n !== 0 && body === "0.00") body = Math.abs(n).toExponential(1);
    return (neg ? "-" : "") + sym + body + (sym ? "" : (unit ? " " + unit : ""));
  }
  if (v === 0) {
    if (kind === "currency") return money(v);
    return Object.is(v, -0) ? "-0" : "0";
  }
  var magnitude = Math.abs(v);
  if (notation === "scientific" || (notation !== "decimal" && (magnitude < 1e-3 || magnitude >= 1e6))) {
    return v.toExponential(Math.max(0, digits - 1));
  }
  if (kind === "currency") return money(v);
  function trimFixed(text) {
    if (text.indexOf("e") < 0 && text.indexOf(".") >= 0) text = text.replace(/0+$/, "").replace(/\.$/, "");
    return text;
  }
  if (kind === "percent") {
    var percent = trimFixed(v.toFixed(fraction));
    return unit === "%" ? percent + "%" : percent + (unit ? " " + unit : "");
  }
  if (kind === "proportion") return trimFixed(v.toFixed(fraction));
  return trimFixed(v.toPrecision(digits));
}

function viDesignPatch(option, spec) {
  /*viDesignPatch*/
  spec = spec || {};
  function oneOf(value, allowed, fallback) {
    return allowed.indexOf(value) >= 0 ? value : fallback;
  }
  var mode = spec.mode;
  if (mode == null && (spec.theme === "vi-dark" || spec.theme === "dark")) mode = "dark";
  if (mode == null && (spec.theme === "vi" || spec.theme === "light")) mode = "light";
  mode = oneOf(mode, ["light", "dark"], "light");
  var style = oneOf(spec.style, ["professional", "minimal", "presentation", "scientific"], "professional");
  var contrast = oneOf(spec.contrast, ["standard", "high"], "standard");
  var spacing = oneOf(spec.spacing, ["normal", "compact", "roomy"], "normal");
  var labels = oneOf(spec.labels, ["auto", "none", "all"], "auto");
  var interaction = oneOf(spec.interaction, ["interactive", "quiet"], "interactive");
  var dark = mode === "dark";
  var font = spec.font_family || (style === "scientific" ? "Georgia, serif" : "system-ui, sans-serif");
  var size = spec.font_size == null ? (style === "presentation" ? 18 : 13) : spec.font_size;
  if (typeof size !== "number" || !isFinite(size) || size < 8 || size > 72) size = style === "presentation" ? 18 : 13;
  var fg = spec.foreground || (contrast === "high" ? (dark ? "#ffffff" : "#000000") : (dark ? "#f1f5f9" : "#14253d"));
  var sub = dark ? "#e2e8f0" : "#52657a";
  var gap = spacing === "compact" ? 24 : spacing === "roomy" ? 64 : 44;
  var axisLine = contrast === "high" ? (dark ? "#e2e8f0" : "#334155") : "#94a3b8";
  var split = dark ? "#4b6078" : "#e2e8f0";
  var splitType = style === "scientific" ? "solid" : "dashed";
  function captionRoom(subtext, floor) {
    if (typeof subtext !== "string" || !subtext) return floor;
    var breaks = subtext.split("\n").length;
    var per = Math.max(22, Math.floor(320 / Math.max(size, 11)));
    var wraps = Math.max(breaks, Math.ceil(subtext.length / per));
    return Math.max(floor, 24 + size + 8 + wraps * Math.max(14, size - 1));
  }
  function isLeafArray(value) {
    return Array.isArray(value) && value.every(function(item) {
      return item == null || typeof item !== "object";
    });
  }
  function clone(value) {
    if (typeof value === "function" || value == null || typeof value !== "object") return value;
    if (typeof ArrayBuffer !== "undefined" && ArrayBuffer.isView(value)) return value;
    if (isLeafArray(value)) return value;
    if (Array.isArray(value)) return value.map(clone);
    var out = {};
    Object.keys(value).forEach(function(key) {
      if (key === "__proto__" || key === "prototype" || key === "constructor") return;
      out[key] = clone(value[key]);
    });
    return out;
  }
  function mergeInto(base, patch) {
    if (typeof patch === "function" || patch == null || typeof patch !== "object") return patch;
    if (Array.isArray(patch)) {
      if (!Array.isArray(base)) return clone(patch);
      return patch.map(function(item, index) { return mergeInto(base[index], item); });
    }
    var out = (base && typeof base === "object" && !Array.isArray(base)) ? Object.assign({}, base) : {};
    Object.keys(patch).forEach(function(key) {
      if (key === "__proto__" || key === "prototype" || key === "constructor") return;
      out[key] = mergeInto(out[key], patch[key]);
    });
    return out;
  }
  function components(node) {
    if (node == null) return [];
    return Array.isArray(node) ? node : [node];
  }
  function restore(original, list) {
    if (original == null) return null;
    return Array.isArray(original) ? list : list[0];
  }
  var next = clone(option || {});
  var textStyle = Object.assign({}, next.textStyle, {color: fg, fontFamily: font, fontSize: size});
  next.textStyle = textStyle;
  if (next.title) {
    var titles = components(next.title).map(function(title) {
      var painted = Object.assign({}, title);
      painted.width = title && title.width != null ? title.width : "92%";
      painted.textStyle = Object.assign({overflow: "break", lineHeight: 20}, title && title.textStyle, {color: fg, fontFamily: font});
      painted.subtextStyle = Object.assign({overflow: "break", lineHeight: 16}, title && title.subtextStyle, {color: sub, fontFamily: font});
      return painted;
    });
    next.title = restore(next.title, titles);
  }
  var legends = components(next.legend).map(function(legend) {
    var painted = Object.assign({}, legend);
    painted.textStyle = Object.assign({}, legend && legend.textStyle, {color: fg, fontFamily: font});
    if (style === "presentation") painted.itemGap = 22;
    if (style === "minimal") painted.itemGap = 8;
    return painted;
  });
  if (legends.length) next.legend = restore(next.legend, legends);
  var tip = Object.assign({}, next.tooltip);
  tip.backgroundColor = dark ? "#172337" : "#ffffff";
  tip.textStyle = Object.assign({}, tip.textStyle, {color: fg, fontFamily: font});
  tip.show = interaction === "interactive";
  next.tooltip = tip;
  next.backgroundColor = spec.background || (dark ? "#0f172a" : "#ffffff");
  next.animation = interaction === "interactive";
  if (Array.isArray(spec.colors) && spec.colors.length) next.color = spec.colors.slice();
  if (next.grid) {
    var title0 = components(next.title)[0];
    var subtext = title0 && title0.subtext;
    var top = captionRoom(subtext, gap + 20);
    var grids = components(next.grid).map(function(grid) {
      return Object.assign({}, grid, {left: gap, right: gap, top: top, bottom: gap});
    });
    next.grid = restore(next.grid, grids);
  }
  if (next.grid3D) {
    var grids3 = components(next.grid3D).map(function(grid) {
      var painted = Object.assign({}, grid);
      painted.axisLabel = Object.assign({}, grid && grid.axisLabel, {color: fg, fontSize: size, fontFamily: font});
      painted.nameTextStyle = Object.assign({}, grid && grid.nameTextStyle, {color: fg, fontSize: size, fontFamily: font});
      return painted;
    });
    next.grid3D = restore(next.grid3D, grids3);
  }
  ["xAxis", "yAxis", "xAxis3D", "yAxis3D", "zAxis3D"].forEach(function(name) {
    if (next[name] == null) return;
    var axes = components(next[name]).map(function(axis) {
      var painted = Object.assign({}, axis);
      var prior = axis && axis.axisLabel || {};
      var count = Array.isArray(axis && axis.data) ? axis.data.length : 0;
      var rotate = prior.rotate != null ? prior.rotate : (name.indexOf("x") === 0 && count > 10 ? 40 : 0);
      var hide = prior.hideOverlap != null ? prior.hideOverlap : (count === 0 || count > 18);
      painted.axisLabel = Object.assign({}, prior, {color: fg, fontSize: size, fontFamily: font, hideOverlap: hide, rotate: rotate});
      if (count > 0 && count <= 36 && prior.interval == null) painted.axisLabel.interval = 0;
      if (name.indexOf("y") === 0 && count > 8 && prior.width == null) {
        painted.axisLabel.width = 72;
        painted.axisLabel.overflow = "truncate";
      }
      painted.nameTextStyle = Object.assign({}, axis && axis.nameTextStyle, {color: fg, fontSize: size, fontFamily: font});
      painted.nameGap = name.indexOf("x") === 0 ? 24 : 40;
      painted.axisLine = Object.assign({}, axis && axis.axisLine, {
        lineStyle: Object.assign({}, axis && axis.axisLine && axis.axisLine.lineStyle, {color: axisLine})
      });
      var showSplit = style !== "minimal";
      painted.splitLine = Object.assign({}, axis && axis.splitLine, {
        show: axis && axis.splitLine && axis.splitLine.show != null ? axis.splitLine.show : showSplit,
        lineStyle: Object.assign({}, axis && axis.splitLine && axis.splitLine.lineStyle, {color: split, type: splitType})
      });
      return painted;
    });
    next[name] = restore(next[name], axes);
  });
  if (labels !== "auto" && next.series) {
    var series = components(next.series).map(function(item) {
      if (!item || typeof item !== "object") return item;
      var painted = Object.assign({}, item);
      painted.label = Object.assign({}, item.label, {show: labels === "all", color: fg, fontFamily: font, fontSize: size});
      return painted;
    });
    next.series = restore(next.series, series);
  }
  if (spec.native && typeof spec.native === "object") next = mergeInto(next, spec.native);
  if (dark) viLiftDarkText(next, spec.native || null, spec.foreground || null);
  var controls = {theme: dark ? "vi-dark" : "vi", renderer: spec.renderer || "canvas"};
  if (spec.group) controls.group = String(spec.group);
  if (spec.connect === true) controls.connect = true;
  if (spec.update === "merge" || spec.update === "reset" || spec.update === "replace") controls.update = spec.update;
  return {option: next, controls: controls};
}

function viLiftDarkText(option, native, foreground) {
  var ink = "#f1f5f9";
  var muted = "#d6dee8";
  var line = "#94a3b8";
  var rule = "#4b6078";
  function same(color, locked) {
    return typeof locked === "string" && typeof color === "string" && color.toLowerCase() === locked.toLowerCase();
  }
  function text(color) {
    if (same(color, foreground) || typeof color !== "string") return color;
    var key = color.toLowerCase();
    if (key === "#18263b" || key === "#14253d") return ink;
    if (key === "#5c6b80" || key === "#6d6256" || key === "#9aa8bd" || key === "#52657a") return muted;
    return color;
  }
  function stroke(color) {
    if (same(color, foreground) || typeof color !== "string") return color;
    var key = color.toLowerCase();
    if (key === "#c5d0dc" || key === "#d9cbb8" || key === "#64748b") return line;
    return color;
  }
  function grid(color) {
    if (same(color, foreground) || typeof color !== "string") return color;
    var key = color.toLowerCase();
    if (key === "#e3eaf2" || key === "#e2e8f0" || key === "#eadfce" || key === "#334155") return rule;
    return color;
  }
  function componentAt(root, index) {
    if (!native || native[root] == null) return null;
    var node = native[root];
    if (Array.isArray(node)) return index < node.length ? node[index] : null;
    return node;
  }
  function nativeSet(root, index, rest) {
    var node = root == null ? native : componentAt(root, index);
    if (!node) return false;
    for (var i = 0; i < rest.length; i++) {
      if (!node || typeof node !== "object" || node[rest[i]] == null) return false;
      node = node[rest[i]];
    }
    return true;
  }
  function one(node, root, index) {
    if (!node || typeof node !== "object") return node;
    if (node.axisLabel && !nativeSet(root, index, ["axisLabel", "color"])) node.axisLabel.color = text(node.axisLabel.color);
    if (node.nameTextStyle && !nativeSet(root, index, ["nameTextStyle", "color"])) node.nameTextStyle.color = text(node.nameTextStyle.color);
    if (node.axisLine && node.axisLine.lineStyle && !nativeSet(root, index, ["axisLine", "lineStyle", "color"])) node.axisLine.lineStyle.color = stroke(node.axisLine.lineStyle.color);
    if (node.splitLine && node.splitLine.lineStyle && !nativeSet(root, index, ["splitLine", "lineStyle", "color"])) node.splitLine.lineStyle.color = grid(node.splitLine.lineStyle.color);
    if (node.textStyle && !nativeSet(root, index, ["textStyle", "color"])) node.textStyle.color = text(node.textStyle.color);
    return node;
  }
  function walk(original, painter) {
    if (original == null) return;
    var list = Array.isArray(original) ? original : [original];
    list.forEach(painter);
  }
  if (option.textStyle && !nativeSet(null, 0, ["textStyle", "color"])) option.textStyle.color = text(option.textStyle.color);
  walk(option.title, function(node, index) {
    if (!node) return;
    if (node.textStyle && !nativeSet("title", index, ["textStyle", "color"])) node.textStyle.color = text(node.textStyle.color);
    if (node.subtextStyle && !nativeSet("title", index, ["subtextStyle", "color"])) node.subtextStyle.color = text(node.subtextStyle.color);
  });
  walk(option.legend, function(node, index) { one(node, "legend", index); });
  if (option.tooltip && typeof option.tooltip === "object") {
    var tipBg = option.tooltip.backgroundColor;
    var lightTip = typeof tipBg === "string" && ["rgba(255,255,255,0.98)", "#ffffff", "#fff", "white"].indexOf(tipBg.toLowerCase()) >= 0;
    if (lightTip && !nativeSet("tooltip", 0, ["backgroundColor"])) {
      option.tooltip.backgroundColor = "rgba(15,23,42,0.96)";
      if (!nativeSet("tooltip", 0, ["borderColor"])) option.tooltip.borderColor = "rgba(148,163,184,0.45)";
      if (typeof option.tooltip.extraCssText === "string" && option.tooltip.extraCssText.indexOf("rgba(15,23,42,0.12)") >= 0) {
        option.tooltip.extraCssText = "border-radius:12px;box-shadow:0 12px 32px rgba(0,0,0,0.38);";
      }
    }
    if (option.tooltip.textStyle && !nativeSet("tooltip", 0, ["textStyle", "color"])) option.tooltip.textStyle.color = text(option.tooltip.textStyle.color);
  }
  ["xAxis", "yAxis", "xAxis3D", "yAxis3D", "zAxis3D", "parallelAxis", "singleAxis", "angleAxis", "radiusAxis"].forEach(function(root) {
    walk(option[root], function(node, index) { one(node, root, index); });
  });
  walk(option.series, function(node, index) {
    if (!node || typeof node !== "object") return;
    if (node.label && !nativeSet("series", index, ["label", "color"])) {
      var before = node.label.color;
      node.label.color = text(before);
      if (before !== node.label.color && typeof node.label.textBorderColor === "string" && ["#ffffff", "#fff"].indexOf(node.label.textBorderColor.toLowerCase()) >= 0 && !nativeSet("series", index, ["label", "textBorderColor"])) {
        node.label.textBorderColor = "#0f172a";
      }
    }
    ["axisLabel", "title", "detail"].forEach(function(part) {
      if (node[part] && typeof node[part] === "object" && !nativeSet("series", index, [part, "color"])) node[part].color = text(node[part].color);
    });
    if (node.select == null && ["bar", "line", "scatter", "graph"].indexOf(node.type) >= 0 && !nativeSet("series", index, ["select", "itemStyle", "borderColor"])) {
      node.select = {itemStyle: {borderWidth: 2, borderColor: "#f8fafc"}};
    }
  });
  walk(option.visualMap, function(node, index) {
    if (node && node.textStyle && !nativeSet("visualMap", index, ["textStyle", "color"])) node.textStyle.color = text(node.textStyle.color);
  });
  walk(option.graphic, function(node, index) {
    if (!node || !node.style) return;
    if (node.type !== "text" && node.style.text == null) return;
    if (!nativeSet("graphic", index, ["style", "fill"])) node.style.fill = text(node.style.fill);
  });
  if (option.calendar && typeof option.calendar === "object") {
    ["dayLabel", "monthLabel", "yearLabel"].forEach(function(part) {
      if (option.calendar[part] && !nativeSet("calendar", 0, [part, "color"])) option.calendar[part].color = text(option.calendar[part].color);
    });
  }
  if (native == null || native.media == null) {
    walk(option.media, function(entry) {
      if (entry && entry.option) viLiftDarkText(entry.option, null, foreground);
    });
  }
}

function viApplyHostSize(el, size) {
  if(!size)return;
  var values={};
  Object.keys(size).forEach(function(key){
    if(key!=='width'&&key!=='height')throw Error('PE_UPDATE_SIZE: width/height only');
    var v=size[key];if(typeof v==='number'){if(!isFinite(v)||v<=0)throw Error('PE_UPDATE_SIZE: positive finite size required');v=String(v)+'px';}
    if(typeof v!=='string'||!v.trim()||/[;{}<>\x00-\x1f]/.test(v)||(window.CSS&&CSS.supports&&!CSS.supports(key,v)))throw Error('PE_UPDATE_SIZE: invalid CSS '+key);
    values[key]=v;
  });
  var host=el.closest&&el.closest('.vi-resize-host');
  var target=host||el;
  Object.keys(values).forEach(function(key){target.style.setProperty(key,values[key],'important');});
  if(host){
    el.style.setProperty('width','100%','important');
    el.style.setProperty('height','100%','important');
  }
  if(values.height && !host) {
    var panel=el.parentElement;
    if(panel&&(panel.hasAttribute('data-vi-panel')||panel.classList.contains('vi-board-cell'))) {
      var span=getComputedStyle(panel).gridRowEnd;
      if(!span||span==='auto'||span==='span 1')panel.style.minHeight=el.getBoundingClientRect().height+'px';
    }
  }
}
var viShared = window.PlotEngine || {};
viShared.mount = viMount;
viShared.setHostSize = viApplyHostSize;
viShared.instance = viInstanceOf;
viShared.designPatch = viDesignPatch;
viShared.formatSupplied = viFormatSupplied;
viShared.assessPaint = viAssessPaint;
window.PlotEngine = viShared;

// The supported class-bound adapter avoids htmlwidgets' per-static-widget global
// resize/slide closures. VI already observes its own container and disposes that
// observer. Keep the legacy callback fallback for browsers without ResizeObserver.
var binding={name:viDefinition.name,type:viDefinition.type,
  initialize:viDefinition.factory,
  renderValue:function(el,x,instance){return instance.renderValue(x);}};
if(typeof ResizeObserver!=='function')binding.resize=function(el,w,h,instance){return instance.resize(w,h);};
/*viHtmlwidgetsOptional*/
if (typeof HTMLWidgets !== "undefined" && HTMLWidgets && typeof HTMLWidgets.widget === "function") {
  HTMLWidgets.widget(binding);
}
})();
