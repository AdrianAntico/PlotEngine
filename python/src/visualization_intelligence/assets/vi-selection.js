/* Identity selection shared by scene, ordinary widget and live lifecycle. */
(function(root){'use strict';
 var states=new WeakMap();
 if(root.echarts&&!root.__viSelectionAction){root.echarts.registerAction({type:'viSelection',event:'viselectionchanged',update:'none'},function(p){return {selection:p.selection,escapeConnect:true};});root.__viSelectionAction=true;}
 function items(c){var out=[];c.getModel().getSeries().forEach(function(s){
   if(!s.get('selectedMode'))return;
   var d=s.getData(),dimension=s.get('viKeyDimension');
   for(var i=0;i<d.count();i++){var raw=d.getRawDataItem(i),key=raw&&raw.viKey;if(!key&&dimension!==undefined&&dimension!==null){
     var at=d.getDimensionIndex(dimension),value=d.get(dimension,i);
     if(typeof value==='string')key=value;
     else if(Array.isArray(raw))key=raw[at];
     else if(raw&&typeof raw==='object'&&Object.prototype.hasOwnProperty.call(raw,dimension))key=raw[dimension];
     else if(raw&&Array.isArray(raw.value))key=raw.value[at];
   }
     if(typeof key==='string'&&key)out.push({key:String(key),parent:raw&&raw.viGroup,series:s.seriesIndex,index:i,name:d.getName(i),id:d.getId(i),selected:s.isSelected(i)});
   }
 });return out;}
 function state(c){var s=states.get(c);if(!s){var all=items(c);s={roots:new Set(all.filter(function(i){return i.selected;}).map(function(i){return i.key;})),active:[],mapped:all.length>0};states.set(c,s);}return s;}
 function read(c){var s=state(c);return {keys:Array.from(s.roots),active:s.active.slice(),latent:Array.from(s.roots).filter(function(k){return s.active.indexOf(k)<0;})};}
 function notify(c){c.dispatchAction({type:'viSelection',selection:read(c),escapeConnect:true});var el=c.getDom();el.dispatchEvent(new CustomEvent('vi-selection',{detail:read(c)}));}
 function apply(c,roots,shared){var s=state(c);s.roots=new Set(roots);var all=items(c),expanded=new Set(shared||roots),children=new Map();
   all.forEach(function(i){if(i.parent){if(!children.has(i.parent))children.set(i.parent,[]);children.get(i.parent).push(i.key);}});
   var q=Array.from(expanded);for(var h=0;h<q.length;h++)(children.get(q[h])||[]).forEach(function(k){if(!expanded.has(k)){expanded.add(k);q.push(k);}});
   var per=new Map();all.forEach(function(i){if(!per.has(i.series))per.set(i.series,{all:[],selected:[]});var v=per.get(i.series);v.all.push(i.index);if(expanded.has(i.key))v.selected.push(i.index);});
   per.forEach(function(v,index){c.dispatchAction({type:'unselect',seriesIndex:index,dataIndex:v.all,escapeConnect:true},{silent:true});if(v.selected.length)c.dispatchAction({type:'select',seriesIndex:index,dataIndex:v.selected,escapeConnect:true},{silent:true});});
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
 click:function(c,p){var all=items(c),hit=all.find(function(i){return i.series===p.seriesIndex&&i.index===p.dataIndex;});if(!hit)return false;var s=state(c),mode=c.getModel().getSeriesByIndex(p.seriesIndex).get('selectedMode'),on=!s.roots.has(hit.key);Promise.resolve().then(function(){if(!c.isDisposed()){if(root.VisualizationIntelligence&&root.VisualizationIntelligence.select)root.VisualizationIntelligence.select(c.getDom(),[hit.key],{selected:on,replace:mode==='single'});else select(c,[hit.key],on,mode==='single');}});return true;}}
})(window);
