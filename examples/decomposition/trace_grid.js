// Optional probe in paint.py. Nested durations overlap. Exclude from timing trials.
if (window.TableEngineGrid && document.getElementById('te-grid-payload')) {
  let metrics;
  let lastGrid;
  addEventListener('message', e => {
    if (!e.data?.replaceRows) return;
    metrics={};
    const grid=TableEngineGrid.api();
    if(grid!==lastGrid){
      lastGrid=grid;
      for(const k of ['applyTransaction','applyColumnState','onFilterChanged','refreshCells','setGridOption'])wrap(grid,k);
    }
  });
  function wrap(obj,key,label) {
    const orig=obj[key];
    if(!orig)return;
    obj[key]=function(...args){
      if(!metrics)return orig.apply(this,args);
      let t=performance.now();
      try{return orig.apply(this,args)}finally{
        const k=label||key; metrics[k]=(metrics[k]||0)+performance.now()-t;
      }
    }
  }
  wrap(document.querySelector('.te-reset'),'click','reset');
  for(const k of ['mount','update','replaceRows'])wrap(TableEngineGrid,k);
  addEventListener('message',e=>{if(e.data?.probe && metrics)parent.postMessage({timing:metrics},'*')});
}
