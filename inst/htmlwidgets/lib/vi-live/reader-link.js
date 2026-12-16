// Runs inside a sandboxed companion, never in the chart's browsing context.
(async () => {
  const send = data => parent.postMessage({peReader: 1, ...data}, '*');
  const listen = fn => addEventListener('message', event => {
    if (event.source !== parent || event.data?.peDisplay !== 1) return;
    Promise.resolve().then(() => fn(event.data)).catch(e => send({error: e.message}));
  });
  // Only the embedded reader owns its viewport. Let the grid own row scrolling.
  const sheet=document.createElement('style');
  sheet.textContent=`
    html {scrollbar-color:#647d99 transparent;scrollbar-width:thin}
    .diagramengine-embed .de-app.de-reader {
      height:100vh!important;max-height:none;min-height:0;border-radius:0;border:0;
    }

    .te-wrap:has(>.te-grid-host) {padding:0}
    .te-wrap>.te-grid-host {margin:0;border-radius:0}
    .te-wrap:has(>.te-grid-host[data-layout="normal"]) {
      height:100vh;box-sizing:border-box;
    }
    .te-wrap>.te-grid-host[data-layout="normal"] {
      display:flex;flex-direction:column;height:100%;box-sizing:border-box;
    }
    .te-wrap>.te-grid-host[data-layout="normal"]>.te-toolbar {flex:none}
    .te-wrap>.te-grid-host[data-layout="normal"]>.te-grid {
      flex:1 1 auto;min-height:100px;height:auto;
    }
  `;
  document.head.append(sheet);
  const diagram=document.querySelector('[data-de-mount]');
  let fit;
  if(diagram){
    let pending;
    fit=()=>{
      cancelAnimationFrame(pending);
      pending=requestAnimationFrame(()=>{
        // Open replaces the canvas. Fit after its own resize observer has run.
        pending=requestAnimationFrame(()=>{
          if(diagram.clientWidth && diagram.clientHeight)
            diagram.diagramEngine.Fit().catch(error=>send({error:error.message}));
        });
      });
    };
    new ResizeObserver(fit).observe(diagram);
    fit();
  }
  const payload = document.getElementById('te-grid-payload');
  if (payload) {
    if (payload.hasAttribute('data-pe-packed')) {
      try {
        const binary=atob(payload.textContent), bytes=new Uint8Array(binary.length);
        for(let i=0;i<bytes.length;i++) bytes[i]=binary.charCodeAt(i);
        const stream=new Blob([bytes]).stream().pipeThrough(
          new DecompressionStream(payload.dataset.pePacked || 'deflate'));
        payload.textContent=await new Response(stream).text();
        TableEngineGrid.mount('te-grid',{linkedReader:true});
      } catch (e) {
        const error='Cannot open the offline table. Use a browser with DecompressionStream. '+e.message;
        document.body.innerText=error;
        send({error});
        return;
      }
    }
    let grid = TableEngineGrid.api(), selectors;
    let reader = TableEngineGrid.linkedReader?.(), spec = reader?.payload ?? JSON.parse(payload.textContent), batch = 0, changing = false;
    const baseTheme = grid.getGridOption('theme');
    listen(({appearance}) => {
      if(!appearance)return;
      const dark=appearance==='dark', surface=dark?'#101d31':'#ffffff',
        foreground=dark?'#e2edff':'#132843', border=dark?'#39506d':'#cbd9eb',
        accent=dark?'#53e4c4':'#006f70';
      const host=document.querySelector('.te-wrap');
      for(const el of [host,document.body,document.documentElement]){
        el.style.colorScheme=appearance;
        el.style.background=surface;
        el.style.color=foreground;
        for(const [name,value] of Object.entries({surface,foreground,label:foreground,border,emphasis:accent,
            background:surface,track:surface,muted:foreground,canvas:surface}))
          el.style.setProperty('--te-'+name,value);
      }
      grid.setGridOption('theme',baseTheme.withParams({
        browserColorScheme:appearance,backgroundColor:surface,foregroundColor:foreground,
        headerBackgroundColor:surface,headerTextColor:foreground,borderColor:border,accentColor:accent,
        oddRowBackgroundColor:dark?'#16283c':'#f0f5fb',rowHoverColor:dark?'#234260':'#deebf8'
      }));
    });
    let fields, aggregate, multiple;
    let pending = Promise.resolve();
    function selectedKeys(key) {
      const model = grid.getFilterModel()[key];
      if (!model || (model.operator && model.operator !== 'OR')) return [];
      const parts = model.conditions || [model];
      return parts.every(p => p.type === 'equals') ? parts.map(p => p.filter) : [];
    }
    function groupRows(key, rows) {
      const groups = new Map();
      for (const i of rows) {
        const label = spec.text[key][i];
        if (!groups.has(label)) groups.set(label, []);
        groups.get(label).push(i);
      }
      const keys = [...groups.keys()];
      const metrics = Object.create(null);
      const counts = [...groups.values()].map(group => group.length);

      for (const col of spec.columns) {
        if (!col.numeric || !spec.sort[col.id]) continue;

        if (aggregate && aggregate !== 'count') {
          metrics[col.id] = [...groups.values()].map(group => {
            let result;
            for (const i of group) {
              const raw = spec.sort[col.id][i], value = Number(raw);
              if (raw == null || !Number.isFinite(value)) return null;
              if (result === undefined) result = value;
              else if (aggregate === 'min') result = Math.min(result,value);
              else if (aggregate === 'max') result = Math.max(result,value);
              else result += value;
            }
            return aggregate === 'mean' ? result/group.length : result;
          });
        }
      }
      return {key, keys, counts, metrics, active:!!grid.getFilterModel()[key], selected:multiple ? selectedKeys(key) : grid.getFilterModel()[key]?.filter ?? null};
    }
    // Fold the common single-dimension report directly over the grid's
    // matching rows. Preserve source order for both totals and group sums.
    // Cache only a complete fold over the immutable source, in source order.
    // For a subset, verify the actual row labels and cardinality. A native
    // search, case-insensitive match or extra filter may split a group.
    let complete;
    function summarize(key, filters) {
      let rows;
      if(reader?.indices) rows=reader.indices();
      else if(!spec.tree && !spec.interaction.editable && !spec.interaction.pagination && aggregate==='sum') {
        // The client grid also owns its filter predicate. Check the IDs
        // it returns, including native search and secondary filters.
        const n=grid.getDisplayedRowCount();
        if(n===spec.count) rows=null;
        else if(complete && n>0) {
          const selectedRows=[];
          grid.forEachNodeAfterFilter(node=>selectedRows.push(node.data.order));
          rows=selectedRows;
        }
      }
      const active=!!filters[key], selected=filters[key]?.filter ?? null;
      if(complete && complete.spec===spec) {
        if(rows===null && !active) {
          send({...complete.report,batch,selectors});
          return;
        }
        if(rows?.length && aggregate==='sum') {
          const label=spec.text[key][rows[0]], j=complete.positions.get(label);
          const group=complete.report.dimensions[0];
          if(j!==undefined && group.counts[j]===rows.length && rows.every(i=>spec.text[key][i]===label)) {
            const sums=Object.create(null), metrics=Object.create(null);
            for(const id of Object.keys(group.metrics)) {
              const value=group.metrics[id][j];
              metrics[id]=[value];
              sums[id]=value===0 ? 0 : value;
            }
            const dimensions=[{key,keys:[label],counts:[rows.length],metrics,active,selected}];
            send({count:rows.length,dimensions,sums,batch,selectors});
            return;
          }
        }
      }
      const labels=spec.text[key], keys=[], positions=new Map(), counts=[];
      const sums=Object.create(null), metrics=Object.create(null);
      const grouped=aggregate && aggregate!=='count';
      const columns=[];
      for(const col of spec.columns) {
        const values=spec.sort[col.id];
        if(!col.numeric || !values) continue;
        const parts=[];
        if(grouped) metrics[col.id]=parts;
        columns.push({id:col.id,values,parts,total:0});
      }
      let count=0;
      function visit(i) {
        const label=labels[i];
        let j=positions.get(label);
        if(j===undefined) {
          j=keys.length;
          keys.push(label);
          positions.set(label,j);
          counts.push(0);
        }
        counts[j]++;
        count++;
        for(let k=0;k<columns.length;k++) {
          const column=columns[k], parts=column.parts;
          const raw=column.values[i], v=Number(raw);
          if(raw==null || !Number.isFinite(v)) {
            column.total=null;
            if(grouped) parts[j]=null;
            continue;
          }
          if(column.total!==null) column.total+=v;
          if(!grouped || parts[j]===null) continue;
          if(parts[j]===undefined) parts[j]=v;
          else if(aggregate==='min') parts[j]=Math.min(parts[j],v);
          else if(aggregate==='max') parts[j]=Math.max(parts[j],v);
          else parts[j]+=v;
        }
      }
      if(rows!==undefined) {
        if(rows) for(let j=0;j<rows.length;j++) visit(rows[j]);
        else for(let j=0;j<spec.count;j++) visit(j);
      } else grid.forEachNodeAfterFilter(node=>visit(node.data.order));
      for(const {id,total,parts} of columns) {
        sums[id]=total;
        if(aggregate==='mean') for(let j=0;j<parts.length;j++)
          if(parts[j]!==null) parts[j]/=counts[j];
      }
      const dimensions=[{key,keys,counts,metrics,active,selected}];
      if(rows===null && !active && keys.length<=1024)
        complete={spec,positions,report:{dimensions,sums,count}};
      send({dimensions,sums,count,batch,selectors});
    }
    let revision = 0;
    async function report() {
      const current = ++revision;
      const filters = grid.getFilterModel();
      if(!multiple && fields.length===1) return summarize(fields[0],filters);
      // Use the grid's own predicate so search, other columns and native OR rules agree.
      const facets = new Map();
      if (multiple && aggregate) {
        await Promise.all(fields.filter(key => filters[key]).map(async key => {
          const filter = await grid.getColumnFilterInstance(key);
          const passes = filter?.params?.doesRowPassOtherFilter;
          if (!passes) throw Error('Linked selectors require the TableEngine text filter.');
          facets.set(key, passes);
        }));
        if (current !== revision) return;
      }
      let rows;
      if (reader?.indices) {
        rows = reader.indices();
        if (!rows) rows = {length:spec.count, *[Symbol.iterator]() {
          for(let i=0;i<spec.count;i++) yield i;
        }};
      } else {
        rows = [];
        grid.forEachNodeAfterFilter(node => rows.push(node.data.order));
      }
      const sums = Object.create(null);
      for (const col of spec.columns) {
        if (!col.numeric || !spec.sort[col.id]) continue;
        const values = spec.sort[col.id];
        let sum = 0;
        for (const i of rows) {
          const raw = values[i], number = Number(raw);
          if (raw == null || !Number.isFinite(number)) { sum = null; break; }
          sum += number;
        }
        sums[col.id] = sum;
      }
      const dimensions = fields.map(key => {
        const group = groupRows(key, rows);
        if (facets.has(key)) {
          const candidates = [], passes = facets.get(key);
          grid.forEachNode(node => {
            if (passes(node)) candidates.push(node.data.order);
          });
          group.overview = groupRows(key, candidates);
        }
        return group;
      });
      send({dimensions, sums, count:rows.length, batch, selectors});
    }
    function bindFilters(){
      // Bound the offscreen DOM churn when linked filters replace every
      // visible row. Keep the grid's ordinary paging and auto-height rules.
      if(!multiple && spec.layout==='normal' && !spec.interaction.pagination)
        grid.setGridOption('rowBuffer',2);
      // The text filter already normalizes both operands for equality.
      // Read display text once rather than resolving the cell again for
      // every row. Retain the owner's matcher for all other operators.
      if(!multiple && !reader?.indices && !spec.tree && !spec.interaction.editable &&
         !spec.cells?.length && !Object.keys(spec.suppressed || {}).length) {
        grid.setGridOption('columnDefs',grid.getColumnDefs().map(col=>{
          if(!fields.includes(col.colId) || !col.field || col.filter!=='agTextColumnFilter' ||
             !col.filterParams?.textMatcher || col.filterParams.caseSensitive)return col;
          return {...col,filterValueGetter:p=>p.data?.[col.field]?.t ?? null,
            filterParams:{...col.filterParams,textMatcher:p=>
              p.filterOption==='equals' && typeof p.value==='string' && typeof p.filterText==='string'
                ? p.value===p.filterText : col.filterParams.textMatcher(p)}};
        }));
      }
      if (multiple) {
        // OR within each native column filter, AND across columns, including CSV export.
        grid.setGridOption('columnDefs',grid.getColumnDefs().map(col => {
          if (!fields.includes(col.colId)) return col;
          const limit = Math.max(2, new Set(spec.text[col.colId]).size);
          return {...col, filterParams:{...col.filterParams, maxNumConditions:limit}};
        }));
      }
      // Report chart-driven filters immediately after the grid commits.
      // Its deferred event is still delivered to other grid listeners.
      const refresh = event => {
        if (!changing && event.source!=='plotengine') report().catch(e => send({error:e.message}));
      };
      grid.addEventListener('filterChanged', refresh);
    }
    listen(async msg => {
      if (msg.replaceRows && fields) {
        pending = pending.then(async () => {
          const next = JSON.parse(msg.replaceRows);
          if (next.count !== next.fullCount || next.window?.materialization !== 'full' ||
              msg.selectors?.some(s=>!next.columns.some(c=>c.id===s.measure && c.numeric)) ||
              JSON.stringify(next.ids)!==JSON.stringify(spec.ids) ||
              fields.some(k=>JSON.stringify(next.text[k])!==JSON.stringify(spec.text[k])))
            throw Error('Use a numeric measure. Remount when row keys or selector domains change.');
          changing = true;
          ++revision;
          try {
            const theme = grid.getGridOption('theme');
            const schema=JSON.stringify(next.columns)!==JSON.stringify(spec.columns);
            const replaced=!schema && TableEngineGrid.replaceRows?.('te-grid',next);
            // A remount discards the old grid. Reset just the persistent inputs.
            if(!replaced && !(schema && TableEngineGrid.replaceRows)){
              document.querySelector('.te-reset').click();
              grid.deselectAll();
            }
            selectors=msg.selectors;
            complete = undefined;
            spec = next;
            payload.textContent = msg.replaceRows;
            if(schema || reader?.indices){
              // The full grid owns its typed columns and CSV closure. Replace
              // just that instance, retaining the sandbox, scripts and theme.
              const host=document.getElementById('te-grid-host');
              host.dataset.cols=String(next.columns.length);
              TableEngineGrid.mount('te-grid',{resetControls:true,linkedReader:!!reader?.indices});
              reader=TableEngineGrid.linkedReader?.();
              grid=TableEngineGrid.api();
              bindFilters();
            } else if(!replaced) TableEngineGrid.update('te-grid', next);
            if(!replaced) grid.setGridOption('theme',theme);
            for(const key of fields){
              const filter=msg.filters?.[key];
              if(filter)await grid.setColumnFilterModel(key,{filterType:'text',type:'equals',filter});
            }
            if(fields.some(k=>msg.filters?.[k]))grid.onFilterChanged('plotengine');
            grid.ensureIndexVisible(0,'top');
            grid.ensureColumnVisible(next.columns[0].id,'start');
            batch = msg.batch;
          } finally { changing = false; }
          await report();
        }).catch(e => send({error:e.message}));
      } else if (msg.fields && !fields) {
        fields = msg.fields;
        aggregate = msg.aggregate;
        if (!spec.interaction.filtering || spec.count !== spec.fullCount || fields.some(k => !spec.text[k]))
          throw Error('Enable filtering and include every linked column in TableEngine.');
        multiple = msg.multiple;
        bindFilters();
        await report();
      } else if (fields?.includes(msg.key) && ('select' in msg || (multiple && Array.isArray(msg.brush)))) {
        const key = msg.key;
        // Serialize quick clicks through the asynchronous column filter API.
        pending = pending.then(async () => {
          const next = new Set(multiple ? selectedKeys(key) : []);
          if (msg.brush) {
            next.clear();
            for (const value of msg.brush) next.add(value);
          } else if (msg.select === null) next.clear();
          else if (!next.delete(msg.select)) next.add(msg.select);
          const conditions = Array.from(next, filter => ({filterType:'text',type:'equals',filter}));
          // Blank is guaranteed to match no rows by link_by validation.
          const model = msg.brush?.length === 0 ? {filterType:'text',type:'blank'} :
            conditions.length > 1 ? {filterType:'text',operator:'OR',conditions} : conditions[0] || null;
          await grid.setColumnFilterModel(key,model);
          if(multiple) grid.onFilterChanged();
          else {
            grid.onFilterChanged('plotengine');
            await report();
          }
        }).catch(e => send({error:e.message}));
      }
    });
  } else {
    const text = document.querySelector('[data-te-value]');
    let model = JSON.parse((text || document.querySelector('[data-de-value]')).textContent);
    let last, mode, batch = 0, rendered, sumFormat;
    const dynamic = doc => String(doc.title).includes('{{') || doc.nodes.some(n=>String(n.label).includes('{{'));
    let staticDiagram=!text && !dynamic(model);
    const slot=text || document.querySelector('[data-de-value]');
    listen(message => {
      if(message.retainModel){
        batch=message.batch;
        last=null;
        return;
      }
      if(message.replaceModel){
        model=JSON.parse(message.replaceModel);
        staticDiagram=!text && !dynamic(model);
        rendered=undefined;
        slot.textContent=message.replaceModel;
        batch=message.batch;
        last=null;
        return;
      }
      if (message.dimensions && (message.batch || 0)!==batch) return;
      if(message.appearance){
        mode=message.appearance==='dark'?'ink':'paper';
        document.body.style.background=mode==='ink'?'#101d31':'#ffffff';
      }
      if(message.dimensions)last=message;
      if(!last)return;
      if(staticDiagram && rendered && !message.appearance)return;
      const {dimensions,sums,count}=last;
      if (!dimensions) return;
      const fill = s => s.replace(/\{\{(count|keys(?::([^{}]+))?|sum:([^{}]+))\}\}/g, (_, token, field, column) => {
        if (token === 'count') return String(count);
        if (token === 'keys' || field) {
          const group = field ? dimensions.find(d => d.key === field) : dimensions[0];
          if (!group) throw Error('Unknown linked field '+field);
          return group.keys.length ? group.keys.join(', ') : 'No matches';
        }
        if (!Object.hasOwn(sums,column)) throw Error('Check the numeric table column for '+token);
        return sums[column] == null ? '—' : (sumFormat ??= new Intl.NumberFormat('en-US',{maximumFractionDigits: 10})).format(sums[column]);
      });
      const doc = structuredClone(model);
      if(mode)(text?doc.theme:doc.ThemeParams).mode=mode;
      if (text) {
        function visit(node) {
          if (node.type === 'text') node.text = fill(node.text);
          node.content?.forEach(visit);
        }
        visit(doc.content);
        const value=JSON.stringify(doc);
        if(value===rendered)return;
        document.querySelector('[data-te-mount]').textEngine.Open(value);
        rendered=value;
      } else {
        doc.title = fill(doc.title);
        for (const node of doc.nodes) node.label = fill(node.label);
        const value=JSON.stringify(doc);
        if(value===rendered)return;
        diagram.diagramEngine.Open(value);
        rendered=value;
        fit();
      }
    });
  }
  send({ready:true});
})();
