// Runs inside a sandboxed companion, never in the chart's browsing context.
(() => {
  const send = data => parent.postMessage({peReader: 1, ...data}, '*');
  const listen = fn => addEventListener('message', event => {
    if (event.source !== parent || event.data?.peDisplay !== 1) return;
    Promise.resolve().then(() => fn(event.data)).catch(e => send({error: e.message}));
  });
  const payload = document.getElementById('te-grid-payload');
  if (payload) {
    const grid = TableEngineGrid.api(), spec = JSON.parse(payload.textContent);
    let key, aggregate, multiple;
    let pending = Promise.resolve();
    function selectedKeys() {
      const model = grid.getFilterModel()[key];
      if (!model || (model.operator && model.operator !== 'OR')) return [];
      const parts = model.conditions || [model];
      return parts.every(p => p.type === 'equals') ? parts.map(p => p.filter) : [];
    }
    function report() {
      const rows = [];
      grid.forEachNodeAfterFilter(node => rows.push(node.data.order));
      const groups = new Map();
      for (const i of rows) {
        const label = spec.text[key][i];
        if (!groups.has(label)) groups.set(label, []);
        groups.get(label).push(i);
      }
      const keys = [...groups.keys()];
      const metrics = Object.create(null);
      const counts = [...groups.values()].map(group => group.length);
      const sums = Object.create(null);
      for (const col of spec.columns) {
        if (!col.numeric || !spec.sort[col.id]) continue;
        const values = rows.map(i => spec.sort[col.id][i]);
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
        sums[col.id] = values.every(v => v != null && Number.isFinite(Number(v)))
          ? values.reduce((a,v) => a + Number(v), 0) : null;
      }
      send({keys, sums, counts, metrics, count:rows.length, selected:multiple ? selectedKeys() : grid.getFilterModel()[key]?.filter ?? null});
    }
    listen(async msg => {
      if (msg.key && !key) {
        key = msg.key;
        aggregate = msg.aggregate;
        if (!spec.interaction.filtering || spec.count !== spec.fullCount || !spec.text[key])
          throw Error('Enable filtering and include the full key column in TableEngine.');
        multiple = msg.multiple;
        if (multiple) {
          // Use real OR conditions so TableEngine scopes both the grid and its CSV.
          const limit = Math.max(2, new Set(spec.text[key]).size);
          grid.setGridOption('columnDefs',grid.getColumnDefs().map(col => col.colId !== key ? col :
            {...col, filterParams:{...col.filterParams, maxNumConditions:limit}}));
        }
        grid.addEventListener('filterChanged', report);
        report();
      } else if (key && 'select' in msg) {
        // Serialize quick clicks through the asynchronous column filter API.
        pending = pending.then(async () => {
          const next = new Set(multiple ? selectedKeys() : []);
          if (msg.select === null) next.clear();
          else if (!next.delete(msg.select)) next.add(msg.select);
          const conditions = Array.from(next, filter => ({filterType:'text',type:'equals',filter}));
          const model = conditions.length > 1 ? {filterType:'text',operator:'OR',conditions} : conditions[0] || null;
          await grid.setColumnFilterModel(key,model);
          grid.onFilterChanged();
        }).catch(e => send({error:e.message}));
      }
    });
  } else {
    const text = document.querySelector('[data-te-value]');
    const model = JSON.parse((text || document.querySelector('[data-de-value]')).textContent);
    listen(({keys,sums,count}) => {
      if (!keys) return;
      const fill = s => s.replace(/\{\{(count|keys|sum:([^{}]+))\}\}/g, (_, token, column) => {
        if (token === 'count') return String(count);
        if (token === 'keys') return keys.length ? keys.join(', ') : 'No matches';
        if (!Object.hasOwn(sums,column)) throw Error('Check the numeric table column for '+token);
        return sums[column] == null ? '—' : sums[column].toLocaleString('en-US',{maximumFractionDigits: 10});
      });
      const doc = structuredClone(model);
      if (text) {
        function visit(node) {
          if (node.type === 'text') node.text = fill(node.text);
          node.content?.forEach(visit);
        }
        visit(doc.content);
        document.querySelector('[data-te-mount]').textEngine.Open(JSON.stringify(doc));
      } else {
        doc.title = fill(doc.title);
        for (const node of doc.nodes) node.label = fill(node.label);
        document.querySelector('[data-de-mount]').diagramEngine.Open(JSON.stringify(doc));
      }
    });
  }
  send({ready:true});
})();
