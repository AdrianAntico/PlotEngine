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
    let key;
    function report() {
      const rows = [];
      grid.forEachNodeAfterFilter(node => rows.push(node.data.order));
      const keys = rows.map(i => spec.text[key][i]);
      const sums = Object.create(null);
      for (const col of spec.columns) {
        if (!col.numeric || !spec.sort[col.id]) continue;
        const values = rows.map(i => spec.sort[col.id][i]);
        sums[col.id] = values.every(v => v != null && Number.isFinite(Number(v)))
          ? values.reduce((a,v) => a + Number(v), 0) : null;
      }
      send({keys, sums, selected:grid.getFilterModel()[key]?.filter ?? null});
    }
    listen(async msg => {
      if (msg.key && !key) {
        key = msg.key;
        if (!spec.interaction.filtering || spec.count !== spec.fullCount || !spec.text[key])
          throw Error('Enable filtering and include the full key column in TableEngine.');
        grid.addEventListener('filterChanged', report);
        report();
      } else if (key && 'select' in msg) {
        const filter = msg.select === null ? null : {filterType:'text',type:'equals',filter:msg.select};
        await grid.setColumnFilterModel(key,filter);
        grid.onFilterChanged();
      }
    });
  } else {
    const text = document.querySelector('[data-te-value]');
    const model = JSON.parse((text || document.querySelector('[data-de-value]')).textContent);
    listen(({keys,sums}) => {
      if (!keys) return;
      const fill = s => s.replace(/\{\{(count|keys|sum:([^{}]+))\}\}/g, (_, token, column) => {
        if (token === 'count') return String(keys.length);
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
