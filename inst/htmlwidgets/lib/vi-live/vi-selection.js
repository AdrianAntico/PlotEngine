/* Identity selection shared by scene, ordinary widget and live lifecycle. */
(function(root){'use strict';
 var states=new WeakMap();
 if(root.echarts&&!root.__viSelectionAction){root.echarts.registerAction({type:'viSelection',event:'viselectionchanged',update:'none'},function(p){return {selection:p.selection,escapeConnect:true};});root.__viSelectionAction=true;}
 function edgeFeedback(s,d,i){
   var group=d.getItemGraphicEl(i),line=group&&group.childOfName?group.childOfName('line'):group;
   if(!line||!line.ensureState)return;
   var chosen=d.getItemModel(i),width=chosen.get(['select','lineStyle','width']),opacity=chosen.get(['select','lineStyle','opacity']);
   var selected=line.ensureState('select'),style=selected.style||(selected.style={});
   // This is native interaction feedback, derived from the current stroke. An
   // authored select width/opacity remains authoritative; scientific shape stays.
   if(width==null){var normal=chosen.get(['lineStyle','width']);style.lineWidth=Math.max(1,normal==null?1:normal)*2;}
   if(opacity==null)style.opacity=1;
 }
 function items(c){var out=[];c.getModel().getSeries().forEach(function(s){
   if(!s.get('selectedMode'))return;
   var kinds=['graph','chord'].indexOf(s.subType)>=0?[null,'edge']:[null];
   kinds.forEach(function(kind){var d=s.getData(kind),dimension=kind?null:s.get('viKeyDimension');if(!d)return;
    for(var i=0;i<d.count();i++){var raw=d.getRawDataItem(i),key=raw&&raw.viKey;if(!key&&dimension!==undefined&&dimension!==null){
     var at=d.getDimensionIndex(dimension),value=d.get(dimension,i);
     if(typeof value==='string')key=value;
     else if(Array.isArray(raw))key=raw[at];
     else if(raw&&typeof raw==='object'&&Object.prototype.hasOwnProperty.call(raw,dimension))key=raw[dimension];
     else if(raw&&Array.isArray(raw.value))key=raw.value[at];
    }
    if(kind==='edge'&&typeof key==='string'&&key)edgeFeedback(s,d,i);
    if(typeof key==='string'&&key)out.push({key:String(key),parent:raw&&raw.viGroup,series:s.seriesIndex,dataType:kind,index:i,name:d.getName(i),id:d.getId(i),selected:s.isSelected(i,kind)});
   }});
 });return out;}
 function state(c){var s=states.get(c);if(!s){var all=items(c);s={roots:new Set(all.filter(function(i){return i.selected;}).map(function(i){return i.key;})),active:[],mapped:all.length>0};states.set(c,s);
   // Native restore resets its selectedMap. VI identity roots are independent
   // of viewport/legend state; reconcile them through the existing native
   // selection path after the engine has rebuilt its current series models.
   // Native finished remains the only paint authority. One listener per chart.
   c.on('restore',function(){if(!c.isDisposed()&&(s.mapped||s.roots.size))select(c,Array.from(s.roots),true,true);});
  }return s;}
 function read(c){var s=state(c);return {keys:Array.from(s.roots),active:s.active.slice(),latent:Array.from(s.roots).filter(function(k){return s.active.indexOf(k)<0;})};}
 function notify(c){c.dispatchAction({type:'viSelection',selection:read(c),escapeConnect:true});var el=c.getDom();el.dispatchEvent(new CustomEvent('vi-selection',{detail:read(c)}));}
 function apply(c,roots,shared){var s=state(c);s.roots=new Set(roots);var all=items(c),expanded=new Set(shared||roots),children=new Map();
   all.forEach(function(i){if(i.parent){if(!children.has(i.parent))children.set(i.parent,[]);children.get(i.parent).push(i.key);}});
   var q=Array.from(expanded);for(var h=0;h<q.length;h++)(children.get(q[h])||[]).forEach(function(k){if(!expanded.has(k)){expanded.add(k);q.push(k);}});
   var per=new Map();all.forEach(function(i){var group=i.series+':'+(i.dataType||'main');if(!per.has(group))per.set(group,{series:i.series,dataType:i.dataType,all:[],selected:[]});var v=per.get(group);v.all.push(i.index);if(expanded.has(i.key))v.selected.push(i.index);});
   per.forEach(function(v){c.dispatchAction({type:'unselect',seriesIndex:v.series,dataType:v.dataType,dataIndex:v.all,escapeConnect:true},{silent:true});if(v.selected.length)c.dispatchAction({type:'select',seriesIndex:v.series,dataType:v.dataType,dataIndex:v.selected,escapeConnect:true},{silent:true});});
   // Some native series apply selection without scheduling a visible update.
   // Invalidate only the existing display list so the engine can genuinely paint
   // that state. Completion still comes exclusively from native finished; this
   // does not emit an event, replace data, rebuild a model or recreate a chart.
   c.getZr().refresh();
   s.active=Array.from(new Set(all.filter(function(i){return expanded.has(i.key);}).map(function(i){return i.key;})));notify(c);return read(c);
 }
 function identityGroup(c){var s=states.get(c);return s&&s.group!==undefined?s.group:c.group;}
 function peers(c){var group=identityGroup(c);if(!group)return [c];var out=[];document.querySelectorAll('[_echarts_instance_]').forEach(function(el){var p=root.echarts.getInstanceByDom(el);if(p&&!p.isDisposed()&&identityGroup(p)===group)out.push(p);});return out;}
 function select(c,keys,selected,replace){if(!Array.isArray(keys)||keys.some(function(k){return typeof k!=='string';}))throw new Error('VI_SELECTION: identity key array required');var roots=replace?new Set():new Set(state(c).roots);keys.forEach(function(k){if(selected!==false)roots.add(k);else roots.delete(k);});var result,linked=peers(c),expanded=new Set(roots),children=new Map();
 linked.forEach(function(p){items(p).forEach(function(i){if(i.parent){if(!children.has(i.parent))children.set(i.parent,[]);children.get(i.parent).push(i.key);}});});
 var queue=Array.from(expanded);for(var h=0;h<queue.length;h++)(children.get(queue[h])||[]).forEach(function(k){if(!expanded.has(k)){expanded.add(k);queue.push(k);}});
 linked.forEach(function(p){var r=apply(p,roots,expanded);if(p===c)result=r;});return result;}
 root.VISelection={has:function(c){var mapped=items(c).length>0;state(c).mapped=mapped;return mapped;},ready:function(c,group){var fresh=!states.has(c),s=state(c);if(arguments.length>1)s.group=group;if(fresh||!s.mapped){s.mapped=items(c).length>0;if(s.mapped){var other=peers(c).find(function(p){return p!==c&&states.has(p)&&(state(p).mapped||state(p).roots.size>0);});if(other)select(c,Array.from(state(other).roots),true,true);}}},read:read,capture:function(c){return Array.from(state(c).roots);},targets:peers,restore:function(c,keys){return apply(c,keys||[]);},select:select,
 adopt:function(c){return select(c,Array.from(new Set(items(c).filter(function(i){return i.selected;}).map(function(i){return i.key;}))),true,true);},
 click:function(c,p){var all=items(c),hit=all.find(function(i){return i.series===p.seriesIndex&&i.index===p.dataIndex&&(i.dataType||null)===(p.dataType==='edge'?'edge':null);});if(!hit)return false;var s=state(c),mode=c.getModel().getSeriesByIndex(p.seriesIndex).get('selectedMode'),on=!s.roots.has(hit.key);Promise.resolve().then(function(){if(!c.isDisposed()){if(root.PlotEngine&&root.PlotEngine.select)root.PlotEngine.select(c.getDom(),[hit.key],{selected:on,replace:mode==='single'});else select(c,[hit.key],on,mode==='single');}});return true;}}
})(window);

/* Native graph relationship geometry: display ports only, never new edges. */
(function(root){'use strict';
 if(!root.echarts||root.__viRelationshipLayout)return;
 root.__viRelationshipLayout=true;
 var descriptors=new WeakMap(),views=new WeakSet();
 function repair(s){
  if(!s.get('viGraphRelations'))return;
  var d=s.getData('edge'),graph=s.getGraph(),cs=s.coordinateSystem;if(!d||!cs||cs.type!=='view')return;
  var sx=Math.abs(cs.transform&&cs.transform[0]||1),sy=Math.abs(cs.transform&&cs.transform[3]||1),cached=descriptors.get(d),store=d.getStore();
  var rows=cached&&cached.store===store&&cached.graph===graph&&cached.count===d.count()?cached.rows:null;
  if(!rows){var loops=new Map(),pairs=new Map();rows=[];
   for(var i=0;i<d.count();i++){var r=d.getRawDataItem(i),a=graph.getNodeById(r.source),b=graph.getNodeById(r.target);if(!a||!b)continue;
    var same=a===b,key=JSON.stringify([r.source,r.target]),map=same?loops:pairs,k=map.get(key)||0;map.set(key,k+1);
    rows.push({index:i,a:a,b:b,loop:same,slot:k,key:key});
   }
   rows.forEach(function(r){r.count=(r.loop?loops:pairs).get(r.key);});descriptors.set(d,{rows:rows,store:store,graph:graph,count:d.count()});
  }
  rows.forEach(function(r){var p=r.a.getLayout(),q=r.b.getLayout();if(!p||!q)return;
   if(r.loop){var size=r.a.getVisual('symbolSize'),n=Array.isArray(size)?Math.max.apply(null,size):+size||35;
    var rect=cs.getViewRect(),pixel=cs.dataToPoint(p),dx=pixel[0]<rect.x+rect.width/2?1:-1,dy=pixel[1]<rect.y+rect.height/2?1:-1;
    var rx=(n*.5+5)/sx,ry=(n*.5+5)/sy,h=n*2.8+45*r.slot;
    d.setItemLayout(r.index,[[p[0],p[1]+dy*ry],[p[0]+dx*rx,p[1]],[p[0]+dx*h/sx,p[1]+dy*h/sy]]);
   }else if(r.count>1){var raw=d.getRawDataItem(r.index),base=raw.lineStyle&&raw.lineStyle.curveness,curve=(typeof base==='number'?base:.12)+r.slot*.16,dx=q[0]-p[0],dy=q[1]-p[1];
    d.setItemLayout(r.index,[p.slice(),q.slice(),[(p[0]+q[0])/2-dy*curve,(p[1]+q[1])/2+dx*curve]]);
   }
  });
 }
 root.echarts.registerLayout(5000,function(model,api){model.eachSeriesByType('graph',function(s){
  if(!s.get('viGraphRelations'))return;
  // Force steps and native node dragging update this same existing view.
  var view=api.getViewOfSeriesModel&&api.getViewOfSeriesModel(s);
  if(view&&!views.has(view)){var update=view.updateLayout;view.updateLayout=function(series){repair(series);return update.apply(this,arguments);};views.add(view);}
  repair(s);
 });});
 function shown(v){return typeof v==='number'&&Object.is(v,-0)?'-0':String(v);}
 function escape(v){return shown(v).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
 root.VIGraphRelations={tooltip:function(p){var d=p.data||{};if(p.dataType==='edge')return (d.viLabel!=null?escape(d.viLabel)+'<br>':'')+escape(d.source)+' -> '+escape(d.target)+(d.value!=null?': '+escape(d.value):'');return escape(d.name||p.name||'');}};
})(window);

// Opt-in, scoped to a single Display. Only its table can issue a filtered set.
(function () {
  const selector = '[data-pe-link]';
  const scope = frame => frame.closest('.vi-sections,[data-pe-sections],.vi-layout-grid,.vi-layout,[data-vi-tabs],.vi-tabs');
  const states = new WeakMap();
  const post = (frame, data) => frame.contentWindow.postMessage({peDisplay:1,...data}, '*');
  function connect(root, table) {
    const fields = table.dataset.peFields ? JSON.parse(table.dataset.peFields) : [table.dataset.peLink];
    const points = JSON.parse(table.dataset.pePoints || "{}");
    const aggregate = table.dataset.peAggregate;
    const multiple = table.dataset.peMultiple === "true";
    const bindings = JSON.parse(table.dataset.peMarks || '[]');
    // A native selector keeps its geometry. Only the linked detail view
    // recomputes measures. Filtering a flow must never invent new weights.
    function connectMarks(chart, binding) {
      const {field:key, labels, kind} = binding;
      const series = chart.getOption().series;
      const forest = series[0].id === 'supplied-effect-intervals' && series[1]?.id === 'supplied-effect-estimates';
      const index = forest ? 1 : series[3]?.id === 'supplied-compositions' ? 3 : 0;
      const s = series[index];
      const columnData = !s.data && !s.nodes;
      const tree = ['tree','sunburst','treemap'].includes(kind);
      const flow = ['graph','sankey','chord'].includes(kind);
      const items = [];
      function collect(nodes) {
        for (const node of nodes) {
          items.push(node);
          if (node?.children) collect(node.children);
        }
      }
      collect(s.data || s.nodes || []);
      if (s.type !== kind || (columnData ? chart.getModel().getSeriesByIndex(index).getRawData().count() : items.length) !== labels.length)
        throw Error('The linked plot changed. Rebuild Display with current mark keys.');
      const nodes = new Map();
      items.forEach((item,i) => {
        if (item?.name != null) nodes.set(item.name,labels[i]);
      });
      items.forEach((item,i) => {
        if (item?.id != null) nodes.set(item.id,labels[i]);
      });
      const endpoint = id => typeof id === 'number' ? labels[id] : nodes.get(id);
      const info = {key,labels,marks:true};
      // WebGL scatter reports the picked point on hover, but some renderers
      // omit the series click. Use a single click authority for this series.
      const choose = value => {
        if (value != null) post(table,{key,select:!multiple && info.group.selected === value ? null : value});
      };
      if (kind === 'scatter3D') {
        let picked;
        chart.on('mouseover', event => { if (event.seriesIndex === 0) picked = event.dataIndex; });
        chart.on('mouseout', () => { picked = undefined; });
        chart.getZr().on('globalout', () => { picked = undefined; });
        // WebGL may forward the same pointer twice to zrender. Coalesce
        // those callbacks and the native series click into a single commit.
        let scheduled = false, index;
        function commit(i) {
          if (i == null) return;
          index = i;
          if (scheduled) return;
          scheduled = true;
          setTimeout(() => { scheduled = false; choose(labels[index]); }, 0);
        }
        chart.getZr().on('click', () => commit(picked));
        chart.on('click', event => { if (event.seriesIndex === 0) commit(event.dataIndex); });
      } else chart.on('click', event => {
        if (event.componentType !== 'series') return;
        if (forest) {
          choose(labels[event.seriesIndex === 0 ? Math.floor(event.dataIndex/3) : event.dataIndex]);
          return;
        }
        if (event.seriesIndex !== index) return;
        if (flow && event.dataType === 'edge') {
          const values = [...new Set([endpoint(event.data.source),endpoint(event.data.target)])];
          if (multiple && values.every(v => v != null)) post(table,{key,brush:values});
          return;
        }
        const value = tree || flow || kind === 'map'
          ? nodes.get(event.data?.id ?? event.data?.name ?? event.name) : labels[event.dataIndex];
        choose(value);
      });
      info.paint = group => {
        const visible = new Set(group.keys);
        if (columnData) {
          const indices = labels.flatMap((k,i) => visible.has(k) ? [i] : []);
          chart.dispatchAction({type:'downplay',seriesIndex:index});
          if (indices.length && indices.length < labels.length)
            chart.dispatchAction({type:'highlight',seriesIndex:index,dataIndex:indices});
          return;
        }
        if (kind === 'custom') {
          const data = chart.getModel().getSeriesByIndex(0).getData();
          data.eachItemGraphicEl((el,i) => {
            const opacity = visible.has(labels[data.getRawIndex(i)]) ? 1 : 0.22;
            const dim = child => { if (child.setStyle) child.setStyle('opacity',opacity); };
            dim(el);
            if (el.isGroup) el.traverse(dim);
          });
          return;
        }
        const chosen = new Set(multiple ? group.selected : [group.selected]);
        let i = 0;
        function paint(item) {
          const key = labels[i++];
          const obj = Array.isArray(item) || typeof item !== 'object' || !item ? {value:item} : {...item};
          const opacity = visible.has(key) ? (obj.itemStyle?.opacity ?? 1) : 0.22;
          obj.itemStyle = {...obj.itemStyle,opacity};
          if (chosen.has(key)) obj.itemStyle.borderWidth = Math.max(3,obj.itemStyle.borderWidth || 0);
          if (obj.children) obj.children = obj.children.map(paint);
          if (['radar','parallel','lines'].includes(kind)) obj.lineStyle = {...obj.lineStyle,opacity};
          return obj;
        }
        const update = {data:(s.data || s.nodes).map(paint)};
        if (flow && (s.links || s.edges)) {
          update.links = (s.links || s.edges).map(edge =>
            visible.has(endpoint(edge.source)) && visible.has(endpoint(edge.target)) ? edge :
              {...edge,lineStyle:{...edge.lineStyle,opacity:0.08}});
        }
        const patches = [update];
        if (s.id) update.id = s.id;
        if (forest) patches.unshift({data:series[0].data.map((line,j) =>
          visible.has(labels[Math.floor(j/3)]) ? line :
            {...line,lineStyle:{...line.lineStyle,opacity:0.22}})});
        chart.setOption({series:patches}, {silent:true});
      };
      return info;
    }

    const state = {table, fields, current:null, charts:new WeakMap()};
    const controls = document.createElement('div');
    controls.style.cssText = 'display:flex;flex-wrap:wrap;align-items:center;gap:12px;padding:8px 14px;font:600 14px system-ui;background:var(--vi-surface,#15243a);color:var(--vi-ink,#fff)';
    const status = document.createElement('span');
    status.role = 'status';
    controls.append(status);
    const groups = fields.map(key => {
      const clear = document.createElement('button'), chips = document.createElement('span');
      clear.textContent = 'Clear '+key;
      clear.style.cssText = 'border:1px solid currentColor;border-radius:6px;background:transparent;color:inherit;cursor:pointer;padding:5px 10px';
      clear.onclick = () => post(table,{key,select:null});
      chips.style.display = 'contents';
      controls.append(chips,clear);
      return {key,clear,chips};
    });
    (root.closest(".vi-layout-frame") && root.matches(".vi-layout-grid,.vi-layout") ? root.parentNode : root).before(controls);
    state.error = reason => { status.textContent = 'Linked display: '+reason; };
    state.refresh = () => {
      if (!state.current) return;
      const first = new Set();
      for (const [slot,el] of root.querySelectorAll('.plotengine').entries()) {
        const chart = window.echarts?.getInstanceByDom(el);
        if (!chart) continue;
        let info = state.charts.get(chart);
        if (bindings[slot]) {
          try {
            if (!info) {
              info = connectMarks(chart,bindings[slot]);
              state.charts.set(chart,info);
            }
            first.add(info.key);
            if (info.last !== state.current) {
              info.group = state.current.dimensions.find(d => d.key === info.key);
              if (info.last || state.current.count !== info.group.keys.length || info.group.active)
                info.paint(info.group);
              info.last = state.current;
            }
          } catch (err) { return state.error(err.message); }
          continue;
        }
        if (!info) {
          const {dataset, series} = chart.getOption();
          let source = dataset?.[0]?.source;
          const ids = series[0]?.type === 'scatter' && source?.[series[0].viKeyDimension];
          const pointKey = ids && fields.find(k => points[k] && ids.every(id => Object.hasOwn(points[k], id)));
          if (pointKey) source = {...source,[pointKey]:ids.map(id => points[pointKey][id])};
          const axis = series[0]?.encode;
          const key = pointKey || (fields.length === 1 ? fields[0] : fields.find(k => axis?.x === k || axis?.y === k));
          if (!Array.isArray(source?.[key])) return state.error('Expected a column dataset keyed by '+key);
          const measures = pointKey ? new Set() : new Set(series.map(({encode}) =>
            encode?.x === key ? encode.y : encode?.x));
          info = {source, key, measures, last:null};
          state.charts.set(chart, info);
          if (multiple && chart.getOption().brush?.length) {
            // Only commit a user gesture. setOption also emits brushSelected.
            let pending = false;
            chart.on('brushEnd', () => { pending = true; });
            chart.on('brush', ev => {
              if (ev.areas?.length === 0) {
                pending = false;
                post(table,{key,select:null});
              }
            });
            chart.on('brushSelected', ev => {
              if (!pending) return;
              pending = false;
              const batch = ev.batch[0];
              if (!batch?.areas?.length) return;
              const keys = new Set();
              for (const series of batch.selected) {
                for (const i of series.dataIndex) keys.add(info.keys[i]);
              }
              chart.dispatchAction({type:'brush',areas:[]},{silent:true});
              post(table,{key,brush:[...keys]});
            });
          }
          if (!pointKey && multiple && aggregate && !first.has(key)) {
            // Labels are hit targets even when a zero-height bar has no area.
            const category = axis.x === key ? 'xAxis' : 'yAxis';
            // A hidden chart can resize and change its domain together. Keep hit
            // targets at the final coordinates even on the first frame after reveal.
            chart.setOption({animationDurationUpdate:0,[category]:{triggerEvent:true},series:series.map(() => ({
              animationDurationUpdate:0,
              blur:{itemStyle:{opacity:0.55},label:{opacity:0.9}}
            }))});
            chart.on('click', category, event => {
              if (event.targetType === 'axisLabel') post(table,{key,select:String(event.value)});
            });
          }
          chart.on('click','series',event => {
            const value = event.value?.[key] ?? info.keys[event.dataIndex];
            if (value != null) post(table,{key,select:!multiple && info.group.selected === value ? null : value});
          });
        }
        const key = info.key;
        const binding=state.current.selectors?.[slot];
        const measure=binding?.measure;
        const rebind=measure && info.measures.size===1 && !info.measures.has(measure);
        if(rebind){
          info.source={[key]:info.source[key]};
          info.measures=new Set([measure]);
          info.previous=null;
        }
        const overview = multiple && !first.has(key);
        first.add(key);
        if (info.last === state.current && info.overview === overview) continue;
        info.overview = overview;
        const group = info.group = state.current.dimensions.find(d => d.key === key);
        const view = overview && group.overview ? group.overview : group;
        const visible = new Map(view.keys.map((k,i) => [k,i]));
        const subset = info.source[key].map(k => overview || visible.has(k));
        const filtered = Object.fromEntries(Object.entries(info.source).map(([k,v]) =>
          [k,v.filter((_,i) => subset[i])]));
        if (aggregate) {
          for (const measure of info.measures) {
            const values = aggregate === 'count' ? view.counts : view.metrics[measure];
            if (!values) return state.error('Missing numeric column '+measure);
            const empty = aggregate === 'count' || aggregate === 'sum' ? 0 : null;
            filtered[measure] = filtered[key].map(k => visible.has(k) ? values[visible.get(k)] : empty);
          }
        }
        info.keys = filtered[key];
        info.last = state.current;
        const changed = !overview || !info.previous || [...info.measures].some(name =>
          filtered[name]?.some((v,i) => v !== info.previous[name]?.[i]));
        if (changed && ((aggregate && info.measures.size) || info.keys.length !== info.source[key].length || info.filtered)) {
          chart.dispatchAction({type:'hideTip'});
          if(rebind){
            chart.setOption({
              dataset:[{dimensions:[key,measure],source:filtered}],
              series:[structuredClone(binding.series)],
              aria:{label:{description:binding.description}},
              yAxis:[{name:binding.axis}],title:{text:binding.title}
            },{replaceMerge:['dataset','series']});
          } else chart.setOption({dataset:[{source:filtered}]});
          chart.dispatchAction({type:'hideTip'});
        }
        info.previous = filtered;
        info.filtered = info.keys.length !== info.source[key].length;
        if (overview) {
          const selected = new Set(group.selected);
          const indices = info.keys.flatMap((k,i) => selected.has(k) ? [i] : []);
          chart.dispatchAction({type:'downplay'});
          if (indices.length) chart.dispatchAction({type:'highlight',dataIndex:indices});
        }
      }
    };
    state.update = data => {
      state.current = data;
      // Queue sandbox updates before synchronous chart layout.
      for (const frame of root.querySelectorAll(selector)) {
        if (frame !== table) post(frame,data);
      }
      status.textContent = data.count ? data.count+' matching '+(data.count===1?'row':'rows') : 'No matching rows';
      groups.forEach(({key,clear,chips},i) => {
        const {selected} = data.dimensions[i];
        clear.disabled = multiple ? !data.dimensions[i].active : selected == null;
        if (multiple) {
          chips.replaceChildren(...selected.map(value => {
            const chip = document.createElement('button');
            chip.style.cssText = clear.style.cssText+';background:rgba(65,163,255,.18);border-radius:18px';
            chip.textContent = value+' ×';
            chip.setAttribute('aria-label','Remove '+(fields.length > 1 ? key+' ' : '')+value);
            chip.onclick = () => post(table,{key,select:value});
            return chip;
          }));
        }
      });
      state.refresh();
    };
    // A canvas redraw can mutate tooltip and label children. Only a new
    // chart, visibility change or interaction needs a binding refresh.
    let scheduled=false;
    function scheduleRefresh() {
      if (scheduled) return;
      scheduled=true;
      requestAnimationFrame(()=>{scheduled=false;state.refresh();});
    }
    const observer = new MutationObserver(records => {
      for(const change of records) {
        if(change.type==='attributes')return scheduleRefresh();
        for(const node of [...change.addedNodes,...change.removedNodes])
          if(node.nodeType===1 && (node.matches('.plotengine') || node.querySelector('.plotengine')))
            return scheduleRefresh();
      }
    });
    observer.observe(root,{subtree:true,childList:true,attributeFilter:['_echarts_instance_','hidden']});
    root.addEventListener('click', scheduleRefresh);
    states.set(root,state);
    return state;
  }
  window.addEventListener('message', event => {
    const data = event.data;
    if (data?.peReader !== 1) return;
    const frame = Array.from(document.querySelectorAll(selector)).find(f => f.contentWindow === event.source);
    const root = frame && scope(frame);
    if (!root) return;
    const table = root.querySelector('iframe[data-pe-link][data-pe-reader="TableEngine"]');
    if (!table) return;
    const state = states.get(root) || connect(root,table);
    if (data.error) state.error(data.error);
    else if (data.ready) {
      if (frame === table) post(frame,{fields:state.fields,aggregate:table.dataset.peAggregate,multiple:table.dataset.peMultiple === 'true'});
      else if (state.current) post(frame,state.current);
    } else if (frame === table && Array.isArray(data.dimensions)) state.update(data);
  });
})();
