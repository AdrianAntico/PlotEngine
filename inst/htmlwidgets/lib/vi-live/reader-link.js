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
      return {key, keys, counts, metrics, selected:multiple ? selectedKeys(key) : grid.getFilterModel()[key]?.filter ?? null};
    }
    function report() {
      const rows = [];
      grid.forEachNodeAfterFilter(node => rows.push(node.data.order));
      const sums = Object.create(null);
      for (const col of spec.columns) {
        if (!col.numeric || !spec.sort[col.id]) continue;
        const values = rows.map(i => spec.sort[col.id][i]);
        sums[col.id] = values.every(v => v != null && Number.isFinite(Number(v)))
          ? values.reduce((a,v) => a + Number(v), 0) : null;
      }
      send({dimensions:fields.map(key => groupRows(key,rows)), sums, count:rows.length});
    }
    listen(async msg => {
      if (msg.fields && !fields) {
        fields = msg.fields;
        aggregate = msg.aggregate;
        if (!spec.interaction.filtering || spec.count !== spec.fullCount || fields.some(k => !spec.text[k]))
          throw Error('Enable filtering and include every linked column in TableEngine.');
        multiple = msg.multiple;
        if (multiple) {
          // OR within each native column filter, AND across columns, including CSV export.
          grid.setGridOption('columnDefs',grid.getColumnDefs().map(col => {
            if (!fields.includes(col.colId)) return col;
            const limit = Math.max(2, new Set(spec.text[col.colId]).size);
            return {...col, filterParams:{...col.filterParams, maxNumConditions:limit}};
          }));
        }
        grid.addEventListener('filterChanged', report);
        report();
      } else if (fields?.includes(msg.key) && 'select' in msg) {
        const key = msg.key;
        // Serialize quick clicks through the asynchronous column filter API.
        pending = pending.then(async () => {
          const next = new Set(multiple ? selectedKeys(key) : []);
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
    listen(({dimensions,sums,count}) => {
      if (!dimensions) return;
      const fill = s => s.replace(/\{\{(count|keys(?::([^{}]+))?|sum:([^{}]+))\}\}/g, (_, token, field, column) => {
        if (token === 'count') return String(count);
        if (token === 'keys' || field) {
          const group = field ? dimensions.find(d => d.key === field) : dimensions[0];
          if (!group) throw Error('Unknown linked field '+field);
          return group.keys.length ? group.keys.join(', ') : 'No matches';
        }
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
