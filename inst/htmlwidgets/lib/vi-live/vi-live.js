/* Public VI consumer bridge. Data semantics are upstream; renderer lifecycle is owned separately. */
(function(root) {
  "use strict";
  var batchContext=null;
  var states = new WeakMap(), jobs = [], queueTimer = null, pumping = false, registered = null;
  var mountTimeout = 5000, maxPending = 256;
  function clock(){return root.performance&&root.performance.now?root.performance.now():Date.now();}
  function replacementMedia(t,option,settings) {
    var keys=settings && settings.replaceMerge;
    if(typeof keys==='string')keys=[keys];
    if(!Array.isArray(keys)||!keys.length)return option;
    var source=t.widget.getSuppliedOption && t.widget.getSuppliedOption();
    var media=Object.prototype.hasOwnProperty.call(option,'media')?option.media:source && source.media;
    if(!Array.isArray(media)||!media.length)return option;
    function overlay(base,patch) {
      if(patch==null || typeof patch!=='object')return patch;
      if(Array.isArray(patch))return patch.map(function(v,i){return overlay(Array.isArray(base)?base[i]:base,v);});
      var out=Object.assign({},base && !Array.isArray(base)?base:{});
      Object.keys(patch).forEach(function(k){if(!['__proto__','constructor','prototype'].includes(k))out[k]=overlay(out[k],patch[k]);});
      return out;
    }
    // Native replaceMerge applies to every matched media option too. An absent
    // component there otherwise retires the component just added at the root.
    // Carry root defaults into each existing branch; authored branch leaves win.
    var out=Object.assign({},option);
    out.media=media.map(function(branch){
      var b=Object.assign({},branch),o=Object.assign({},branch.option || {});
      keys.forEach(function(k){
        var value=option[k];
        if(!Object.prototype.hasOwnProperty.call(option,k))return;
        if(!Object.prototype.hasOwnProperty.call(o,k))o[k]=value;
        else if(Array.isArray(value))o[k]=value.length?value.map(function(v,i){var overrides=Array.isArray(o[k])?o[k][i]:o[k];return overlay(v,overrides || {});}):o[k];
        else o[k]=overlay(value,o[k]);
      });b.option=o;return b;
    });return out;
  }
  function object(value, label) {
    if (!value || typeof value !== "object" || Array.isArray(value)) throw new Error(label + ": object required");
  }
  function splitMarked(value) {
    var results = [], escapeMode = false, current = "";
    for (var pos = 0; pos < value.length; pos++) {
      var ch = value.charAt(pos);
      if (!escapeMode) {
        if (ch === ".") { results.push(current); current = ""; }
        else if (ch === "\\") escapeMode = true;
        else current += ch;
      } else {
        current += ch;
        escapeMode = false;
      }
    }
    if (current !== "") results.push(current);
    return results;
  }
  function compileAuthorized(code) {
    /*viCompileAuthorized*/
    if (typeof code === "function") return code;
    if (typeof code === "string") return (new Function("return (" + code + ")"))();
    if (code && typeof code === "object" && typeof code.javascript === "string" && code.trust === "host") {
      return (new Function("return (" + code.javascript + ")"))();
    }
    throw new Error("VI_CALLBACK: untrusted JavaScript was refused");
  }
  function applyMarked(owner, member) {
    var parts = splitMarked(String(member));
    var node = owner;
    for (var i = 0; i < parts.length; i++) {
      var part = parts[i];
      if (node === null || typeof node !== "object" || !(part in node)) return;
      if (i === parts.length - 1) {
        var marked = node[part];
        if (typeof marked === "string" || (marked && typeof marked === "object" && typeof marked.javascript === "string")) node[part] = compileAuthorized(marked);
      } else node = node[part];
    }
  }
  function widgetOf(el) {
    /*viInstanceTarget*/
    if (el && root.HTMLWidgets && typeof root.HTMLWidgets.find === "function" && el.id) {
      try {
        var found = root.HTMLWidgets.find("#" + root.CSS.escape(el.id));
        if (found) return found;
      } catch (ignore) {}
    }
    return el && el.__viInstance || null;
  }
  function target(value) {
    var el = typeof value === "string" ? document.getElementById(value) : value;
    if (!el || !el.id) throw new Error("VI_UPDATE_TARGET: rendered widget required");
    var widget = widgetOf(el);
    var chart = widget && widget.getChart && widget.getChart();
    if (!chart || chart.isDisposed()) throw new Error("VI_UPDATE_TARGET: live VI instance required");
    return {el:el, widget:widget, chart:chart};
  }
  function copy(value) {
    if(typeof value==='function')return {vi_function_text:String(value)};
    if(Array.isArray(value))return value.map(copy);
    if(value && typeof value==='object') {var out=Object.create(null);Object.keys(value).forEach(function(k){out[k]=copy(value[k]);});return out;}
    return value;
  }
  // JSON.stringify changes -0 to 0. Preserve the supplied IEEE sign in metadata/readback.
  function stringify(value) {
    if(typeof value==='number')return Object.is(value,-0) ? '-0.0' : JSON.stringify(value);
    if(value==null)return 'null';
    if(Array.isArray(value))return '['+value.map(function(v){return stringify(v===undefined ? null : v);}).join(',')+']';
    if(typeof value==='object')return '{'+Object.keys(value).filter(function(k){return value[k]!==undefined;}).map(function(k){return JSON.stringify(k)+':'+stringify(value[k]);}).join(',')+'}';
    return JSON.stringify(value);
  }
  function list(value) { return Array.isArray(value) ? value : value && typeof value === "object" ? [value] : []; }
  function controlsFromDOM(el) {
    return {renderer:el.getAttribute('data-vi-renderer') || 'canvas',theme:el.getAttribute('data-vi-theme') || '',
      group:el.getAttribute('data-vi-group') || '',connect:el.getAttribute('data-vi-connect') === 'true',on:[]};
  }
  function state(t) {
    var s = states.get(t.el);
    if (!s) {
      s = {revision:0,metadata:null,metadata_status:'unknown',status:'mounted',stage:'model_applied',
        controls:controlsFromDOM(t.el),tokens:Object.create(null),chart:t.chart,initialized:false,finish:null};
      states.set(t.el,s);
    } else if (s.chart !== t.chart) {
      s.recovery={reason:'external-remount',remounted:true,previous_chart_id:s.chart&&s.chart.id,chart_id:t.chart.id};
      s.revision++;s.metadata=null;s.metadata_status='unknown';s.chart=t.chart;s.initialized=false;s.stage='model_applied';
      s.controls=controlsFromDOM(t.el);s.finish=null;s.disposal=null;s.needsRecovery=false;s.status='externally_reinitialized';
    }
    return s;
  }
  function read(t, includeOption) {
    var s=state(t),selection=null,selectionError=null;
    if(root.VISelection&&!['disposed','unmounted'].includes(s.status))try{selection=root.VISelection.read(t.chart);}catch(e){selectionError=String(e.message||e);}
    var phase=s.needsRecovery||['disposed','unmounted'].includes(s.status)?'unavailable':t.el.__viMotionPhase==='visual'?'interpolating':'supplied';
    var out={visual_state:{phase:phase,progress:phase==='interpolating'?t.el.__viMotionT:phase==='supplied'?1:null,native_coordinates:phase==='interpolating'?'intermediate':phase==='supplied'?'supplied':'unknown'},revision:s.revision,request:s.request || null,status:s.status,stage:s.stage,
      chart_id:t.chart.id,dimensions:{width:t.chart.getWidth(),height:t.chart.getHeight(),cssWidth:t.el.style.width,cssHeight:t.el.style.height},metadata_status:s.metadata_status,metadata:copy(s.metadata),
      handlers:Number(t.el.getAttribute('data-vi-handlers') || 0),state_policy:s.policy || null,error:s.error || null,render:t.el.getAttribute('data-vi-render') || null,selection:selection,selection_error:selectionError,batch:s.batch || null,
      recovery_required:!!s.needsRecovery,recovery:s.recovery || null,rejection:s.rejection || null,delivery:copy(s.delivery||null),superseded:copy(s.superseded||null),disposal:copy(s.disposal||null),playback:['disposed','unmounted'].includes(s.status)?null:root.VIPlayer?root.VIPlayer.state(t.el):null};
    if (includeOption) {
      try{out.option=copy(t.chart.getOption());}catch(e){out.option=null;out.option_error=String(e.message||e);}
      if(phase==='interpolating'&&t.widget.getSuppliedOption)out.supplied_option=copy(t.widget.getSuppliedOption());
      out.callback_readback='text descriptors; not executable';
    }
    return out;
  }
  function emit(t, includeOption) {
    var out=read(t,includeOption);
    if(batchContext){batchContext.targets.set(t.el.id,t);return out;}
    if(root.Shiny && typeof root.Shiny.setInputValue === 'function') {
      root.Shiny.setInputValue(t.el.id+'_vi_state',stringify(out),{priority:'event'});
    }
    return out;
  }
  function stable(option) {
    var out=Object.assign({},option);
    ['series','dataset','xAxis','yAxis','dataZoom','legend'].forEach(function(key){
      if(option[key] == null)return;
      out[key]=list(option[key]).map(function(v,i){
        var item=Object.assign({},v);
        if(item.id == null)item.id='vi:'+key+':'+(key==='series' && item.name != null ? item.name : i);
        return item;
      });
    });
    return out;
  }
  function capture(chart) {
    var model=chart.getModel(), zoom=[],legend=[];
    // Read only small state models; getOption() would duplicate the whole dataset.
    model.eachComponent('dataZoom',function(m){zoom.push({id:m.id,start:m.get('start'),end:m.get('end')});});
    model.eachComponent('legend',function(m){legend.push({id:m.id,selected:copy(m.get('selected')) || {}});});
    var axis=model.getComponent('xAxis',0);
    return {zoom:zoom,legend:legend,xType:axis && axis.get('type'),selection:root.VISelection?root.VISelection.capture(chart):[]};
  }
  function preserve(option, prior) {
    var policy={zoom:'reset-incompatible',legend:'surviving-names',selection:'supplied-identities-preserved'};
    var axis=list(option.xAxis)[0];
    if(axis && axis.type===prior.xType) {
      list(option.dataZoom).forEach(function(z,i){
        var old=prior.zoom.find(function(v){return v.id===z.id;}) || prior.zoom[i];
        if(old){z.start=old.start;z.end=old.end;delete z.startValue;delete z.endValue;policy.zoom='percentage-preserved';}
      });
    }
    var names=list(option.series).map(function(v){return v.name;});
    list(option.legend).forEach(function(z,i){
      if(z.selected != null)return; // explicit supplied selection wins
      var old=prior.legend.find(function(v){return v.id===z.id;}) || prior.legend[i];
      if(old){z.selected={};Object.keys(old.selected).forEach(function(k){if(names.indexOf(k)>=0)z.selected[k]=old.selected[k];});}
    });
    return policy;
  }
  function checkHandlers(on) {
    if(on == null)return;
    if(!Array.isArray(on))throw new Error('VI_EVENTS: handler array required');
    on.forEach(function(v){if(!v || typeof v.event!=='string' || !v.event || typeof v.handler!=='function')throw new Error('VI_EVENTS: explicit function handler required');});
  }
  function checkEngine(t,s,c,allowTheme) {
    var now=controlsFromDOM(t.el);
    var themeChanged=(c.theme || '')!==now.theme || JSON.stringify(c.registerTheme || null)!==JSON.stringify(s.controls.registerTheme || null);
    var themeRemount=allowTheme && themeChanged && c.registerTheme && c.registerTheme.name===c.theme && c.registerTheme.theme && typeof c.registerTheme.theme==='object';
    if((c.renderer || 'canvas')!==now.renderer || (themeChanged && !themeRemount))
      throw new Error('VI_UPDATE_INIT_ONLY: renderer/registered initialization theme change requires explicit remount');
    var init=JSON.stringify(c.init || {}),old=JSON.stringify(s.controls.init || {});
    if(init!==old || (!s.initialized && init!=='{}'))throw new Error('VI_UPDATE_INIT_ONLY: initialization settings cannot change live');
    if(themeChanged && !themeRemount)
      throw new Error('VI_UPDATE_INIT_ONLY: registered theme changes require explicit remount');
    checkHandlers(c.on);
    return !!themeRemount;
  }
  function append(t,params) {
    object(params,'VI_APPEND');
    if(!Number.isInteger(params.seriesIndex) || params.seriesIndex<0 || params.data==null)throw new Error('VI_APPEND: seriesIndex and native data required');
    var model=t.chart.getModel().getSeriesByIndex(params.seriesIndex);
    if(!model || model.get('data')==null || ['scatter','lines'].indexOf(model.subType)<0)
      throw new Error('VI_APPEND_UNSUPPORTED: inline scatter/lines only; update dataset with vi_update');
    t.chart.appendData(params);
  }
  function decode(wire) {
    var envelope=typeof wire==='string' ? JSON.parse(wire) : wire;
    object(envelope,'VI_UPDATE_PACKET');
    var x=envelope.x || envelope;
    if(x.contract!=='plotengine.update' || x.version!=='1.0.0')throw new Error('VI_UPDATE_CONTRACT: unsupported packet');
    // Marked paths become functions. The htmlwidgets runtime keeps its own reader.
    // Unmarked option strings stay strings.
    try {
      var marked = list(envelope.evals);
      if (root.HTMLWidgets && typeof root.HTMLWidgets.evaluateStringMember === "function") {
        marked.forEach(function(path){ root.HTMLWidgets.evaluateStringMember(x, path); });
      } else {
        marked.forEach(function(path){ applyMarked(x, path); });
      }
    } catch (e) { e.vi_packet = x; throw e; }
    return x;
  }
  function hostSize(value) {
    if(value==null)return null;
    object(value,'PE_UPDATE_SIZE');var result={};
    Object.keys(value).forEach(function(key){
      if(key!=='width'&&key!=='height')throw new Error('PE_UPDATE_SIZE: width/height only');
      var item=value[key];
      if(typeof item==='number'){if(!isFinite(item)||item<=0)throw new Error('PE_UPDATE_SIZE: positive finite size required');item=String(item)+'px';}
      if(typeof item!=='string'||!item.trim()||/[;{}<>\x00-\x1f]/.test(item)||(root.CSS&&root.CSS.supports&&!root.CSS.supports(key,item)))throw new Error('PE_UPDATE_SIZE: invalid CSS '+key);
      result[key]=item;
    });
    return result;
  }
  function watch(t,s) {
    if(s.finish){t.chart.off('finished',s.finish);if(s.paint_revision!=null)s.superseded={revision:s.paint_revision,request:s.paint_request,state:'superseded'};}
    var revision=null,done=false;
    function finished() {
      // Intermediate GL paints are not completion of the supplied analytical target.
      if(t.el.__viMotionPhase==='visual')return;
      var renderState=t.el.getAttribute('data-vi-render');
      if(renderState && renderState!=='ready')return;
      done=true;if(revision===null)return;
      t.chart.off('finished',finished);if(s.finish===finished)s.finish=null;
      if(s.revision===revision && s.status==='applied'){s.stage='render_finished';s.paint_revision=null;s.paint_request=null;
        if(s.delivery&&s.delivery.request&&s.request&&s.delivery.request.token===s.request.token&&s.delivery.request.sequence===s.request.sequence)s.delivery.state='painted';emit(t,false);}
    }
    s.finish=finished;t.chart.on('finished',finished);
    return function(rev){revision=rev;s.paint_revision=rev;s.paint_request=s.request;if(done)finished();};
  }
  function preflight(x) {
    if(x.op!=='chart')throw new Error('VI_BATCH: complete chart updates required');
    var t=target(x.id),s=state(t);object(x.widget,'VI_UPDATE_WIDGET');object(x.widget.option,'VI_UPDATE_OPTION');
    checkEngine(t,s,x.widget.controls||{},true);
    if(x.token&&Number.isInteger(x.request)&&(s.tokens[x.token]||0)>=x.request)throw new Error('VI_UPDATE_STALE: duplicate/out-of-order batch request');
    return t;
  }
  function batch(x,delivery) {
    if(!Array.isArray(x.updates)||!x.updates.length)throw new Error('VI_BATCH: nonempty update array required');
    var targets=[],seen=new Set(),id=x.batch_id||('vi-batch-'+Date.now());
    try{x.updates.forEach(function(u){if(seen.has(u.id))throw new Error('VI_BATCH: duplicate target');seen.add(u.id);targets.push(preflight(u));});}
    catch(e){refuse(x,String(e.message||e),delivery?Object.assign({},delivery,{state:'refused'}):null);throw e;}
    var context={targets:new Map()},applied=[],error=null;targets.forEach(function(t){state(t).batch={id:id,status:'applying',applied:[]};});batchContext=context;
    try{for(var i=0;i<x.updates.length;i++){run(x.updates[i],delivery);applied.push(x.updates[i].id);}}catch(e){error=e;}
    batchContext=null;
    targets.forEach(function(t,i){t=target(t.el);var s=state(t);s.batch={id:id,status:error?'partial':'applied',applied:applied.slice()};if(error&&applied.indexOf(t.el.id)<0&&s.status!=='failed'){s.request={token:x.updates[i].token,sequence:x.updates[i].request};s.status='refused';s.stage='not_applied';s.error='VI_BATCH: not applied after earlier engine failure';}emit(t,false);});
    if(error)throw error;return {id:id,status:'applied',outputs:applied};
  }
  function run(x,delivery) {
    if(x.op==='batch')return batch(x,delivery);
    var t=target(x.id),s=state(t),entryRevision=s.revision,mutating=false,known=false,complete=null,linkedPaint=[];
    // A stale packet must not replace the current successful request/status.
    if(x.token && Number.isInteger(x.request) && (s.tokens[x.token] || 0)>=x.request) {
      s.rejection={state:'superseded',request:{token:x.token,sequence:x.request},error:'VI_UPDATE_STALE: duplicate/out-of-order request'};
      emit(t,false);throw new Error(s.rejection.error);
    }
    if(!batchContext&&(x.op==='chart'||x.op==='append'||(x.op==='patch'&&x.option&&('series' in x.option||'dataset' in x.option))))s.batch=null;
    s.request={token:x.token || null,sequence:x.request || null};
    if(delivery)s.delivery=Object.assign({},delivery,{state:'applying',request:s.request});
    try {
    var sizing=hostSize(x.size);
    if(x.token && Number.isInteger(x.request)) {
      s.tokens[x.token]=x.request;
    }
      if(x.op==='readback')return emit(t,true);
      if(s.needsRecovery && !['chart','frames','playback'].includes(x.op))throw new Error('VI_UPDATE_RECOVERY: supply a complete chart after engine failure');
      if(x.op==='frames') {
        root.VIPlayer.attach(t.el,x.spec,x.initial,{update:root.PlotEngine.updateMany,state:root.PlotEngine.state,emit:function(el){return emit(target(el),false);}});
        t=target(t.el);s=state(t);s.request={token:x.token||null,sequence:x.request||null};
      } else if(x.op==='frame_style') {
        root.VIPlayer.restyle(t.el,x.ops,x.collection,x.controls);t=target(t.el);s=state(t);s.request={token:x.token||null,sequence:x.request||null};
      } else if(x.op==='playback') {
        if(x.command==='seek')root.VIPlayer.seek(t.el,x.index);else if(x.command==='play')root.VIPlayer.play(t.el,{interval:x.interval,loop:x.loop});else if(x.command==='pause')root.VIPlayer.pause(t.el);else throw Error('VI_PLAYBACK: unknown command');
        t=target(t.el);s=state(t);s.request={token:x.token||null,sequence:x.request||null};
      } else if(x.op==='chart') {
        object(x.widget,'VI_UPDATE_WIDGET');object(x.widget.option,'VI_UPDATE_OPTION');
        var c=Object.assign({},x.widget.controls || {});
        if(x.player_frame)c.on=s.controls.on;

        // Placement owns the connection group. A retained standalone chart
        // template must not silently disconnect its board/tab consumer.
        if(c.group==null && controlsFromDOM(t.el).group){c.group=controlsFromDOM(t.el).group;c.connect=controlsFromDOM(t.el).connect;}
        var themeRemount=checkEngine(t,s,c,true);
        var selectedKeys=[];
        if(root.VISelection&&x.preserve&&!x.reset){
          selectedKeys=s.needsRecovery?null:root.VISelection.capture(t.chart);
          if(selectedKeys&&selectedKeys.length===0&&!root.VISelection.has(t.chart))selectedKeys=null;
        }
        var option=stable(x.widget.option),prior=x.preserve && !x.reset && s.metadata_status!=='uncertain' ? capture(t.chart) : null;
        s.policy=prior ? preserve(option,prior) : {zoom:'reset',legend:'reset',selection:'reset'};
        var recover=!!s.needsRecovery || themeRemount,oldId=t.chart.id;
        c.update=recover?'replace':'reset';
        s.metadata=null;s.metadata_status='updating';s.status='applying';s.stage='applying';
        if(!x.player_frame&&root.VIPlayer&&root.VIPlayer.has(t.el))root.VIPlayer.pause(t.el);
        if(recover && s.finish){t.chart.off('finished',s.finish);s.finish=null;}
        complete=recover?null:watch(t,s);mutating=true;t.widget.renderValue({option:option,controls:c});
        var painted=t.el.getAttribute('data-vi-render');
        if(painted && painted!=='ready')throw new Error(painted);
        if(recover){
          t.chart=t.widget.getChart();
          if(!t.chart || t.chart.isDisposed())throw new Error('VI_UPDATE_RECOVERY: replacement instance unavailable');
          s.chart=t.chart;s.needsRecovery=false;
          s.recovery={reason:themeRemount?'theme-change':'engine-failure',remounted:true,previous_chart_id:oldId,chart_id:t.chart.id};
          var initialPaint=t.widget.takeInitialPaint&&t.widget.takeInitialPaint();
          complete=watch(t,s);
          // Only a native finished event from this replacement engine can settle it.
          if(initialPaint&&initialPaint.chart===t.chart&&initialPaint.finished){
            t.chart.off('finished',s.finish);s.finish=null;
            complete=function(rev){if(s.revision===rev&&s.status==='applied'){s.stage='render_finished';s.paint_revision=null;s.paint_request=null;if(s.delivery)s.delivery.state='painted';emit(t,false);}};
          }
        } else if(t.widget.getChart()!==t.chart)throw new Error('VI_UPDATE_IDENTITY: unexpected reinitialization');
        if(root.VISelection&&selectedKeys!==null)root.VISelection.select(t.chart,selectedKeys,true,true);
        if(selectedKeys===null)s.policy.selection='linked-if-available';
        s.controls=c;s.initialized=true;known=!!x.metadata_known;
        s.metadata=known ? copy(x.metadata) : null;s.metadata_status=known ? 'current' : 'unknown';
        if(!x.player_frame&&root.VIPlayer)root.VIPlayer.synchronize(t.el,s.metadata);
      } else if(x.op==='selection') {
        if(!root.VISelection)throw new Error('VI_SELECTION: mechanism unavailable');
        if(!Array.isArray(x.keys)||x.keys.some(function(k){return typeof k!=='string';}))throw new Error('VI_SELECTION: identity key array required');
        // Subscribe before native actions: animation-disabled ECharts may finish synchronously.
        root.VISelection.targets(t.chart).forEach(function(chart){
          var peer=target(chart.getDom()),ps=state(peer);
          linkedPaint.push({target:peer,state:ps,complete:watch(peer,ps)});
          ps.status='applying';ps.stage='applying';
        });
        mutating=true;root.VISelection.select(t.chart,x.keys,x.selected,x.replace);
      } else if(x.op==='events') {
        checkHandlers(x.on);var ec=Object.assign({},s.controls,{update:'merge',on:x.on || []});
        checkEngine(t,s,ec);complete=watch(t,s);mutating=true;t.widget.renderValue({option:{},controls:ec});s.controls=ec;
      } else if(x.op==='patch') {
        object(x.option,'VI_UPDATE_OPTION');object(x.settings || {},'VI_UPDATE_SETTINGS');
        var nativePatch=replacementMedia(t,x.option,x.settings || {});
        if(x.metadata_known || ['series','dataset'].some(function(k){return Object.prototype.hasOwnProperty.call(x.option,k);})){s.metadata=null;s.metadata_status='updating';s.status='applying';s.stage='applying';}
        // Cancel old paint attribution before settling an opt-in visual glide.
        complete=watch(t,s);mutating=true;if(t.widget.finishMotion)t.widget.finishMotion();
        var categoryRanges=x.option&&!Object.prototype.hasOwnProperty.call(x.option,'dataZoom')&&t.widget.getCategoryRanges?t.widget.getCategoryRanges():null;
        // Media tooltip overrides rely on the post-layout pass; ordinary patches
        // can apply the owner's tooltip defaults in the same native paint.
        var media=nativePatch.media || (t.widget.getSuppliedOption && (t.widget.getSuppliedOption() || {}).media);
        var combinedTip=t.widget.prepareTooltipPatch && !nativePatch.baseOption && !nativePatch.options &&
          !(media || []).some(function(branch){return branch.option && branch.option.tooltip;}) &&
          t.widget.prepareTooltipPatch(x.option);
        if(combinedTip)nativePatch=Object.assign({},nativePatch,{tooltip:combinedTip});
        complete=watch(t,s);t.chart.setOption(nativePatch,x.settings || {});
        if(t.widget.fitHeader)t.widget.fitHeader(x.option,function(){complete=watch(t,s);},categoryRanges,!!combinedTip);
        if(root.PlotEngine.assessPaint && x.option){
          var paint=root.PlotEngine.assessPaint(t.chart,x.option);
          if(!paint.ok || !paint.empty){
            t.el.__viPaint=paint;t.el.setAttribute('data-vi-render',paint.ok?'ready':paint.code);
            if(!paint.ok)throw new Error(paint.code+': '+(paint.missing||[]).join(','));
          }
        }
        if(x.metadata_known){s.metadata=copy(x.metadata);s.metadata_status='current';}
        else if(['series','dataset'].some(function(k){return Object.prototype.hasOwnProperty.call(x.option,k);})) {s.metadata=null;s.metadata_status='unknown';}
      } else if(x.op==='append') {
        // Unsupported append refuses before mutation, preserving the last good metadata.
        var m=t.chart.getModel().getSeriesByIndex(x.params && x.params.seriesIndex);
        if(!m || m.get('data')==null || ['scatter','lines'].indexOf(m.subType)<0)throw new Error('VI_APPEND_UNSUPPORTED: inline scatter/lines only');
        s.metadata=null;s.metadata_status='updating';s.status='applying';s.stage='applying';
        complete=watch(t,s);mutating=true;append(t,x.params);s.metadata=x.metadata_known ? copy(x.metadata) : null;s.metadata_status=x.metadata_known ? 'current' : 'unknown';
      } else if(x.op==='action') {
        object(x.action,'VI_ACTION');if(typeof x.action.type!=='string')throw new Error('VI_ACTION: type required');
        complete=watch(t,s);mutating=true;var identityAction=root.VISelection&&root.VISelection.has(t.chart)&&['select','unselect','toggleSelect'].indexOf(x.action.type)>=0;var action=identityAction?Object.assign({},x.action,{escapeConnect:true}):x.action;t.chart.dispatchAction(action,x.options);if(identityAction)root.VISelection.adopt(t.chart);
      } else throw new Error('VI_UPDATE_OPERATION: unsupported command');
      if(sizing&&Object.keys(sizing).length) {
        root.PlotEngine.setHostSize(t.el,sizing);
        var width=t.el.clientWidth,height=t.el.clientHeight;
        if(width<=0||height<=0||width!==t.chart.getWidth()||height!==t.chart.getHeight()) {
          complete=watch(t,s);mutating=true;
          if(width>0&&height>0)t.widget.resize(width,height);
        }
      }
      // Frame operations delegate painting to the existing batch lifecycle.
      // Keep its revision so its finished listener remains attributable to this paint.
      var renderState=t.el.getAttribute('data-vi-render');
      if(renderState && renderState!=='ready'){
        s.status='failed';s.stage='not_applied';s.error=renderState;
        if(delivery)s.delivery=Object.assign({},delivery,{state:'failed',request:s.request});
        emit(t,false);return read(t,false);
      }
      var delegated=['frames','playback','frame_style'].includes(x.op)&&s.revision!==entryRevision;
      // Play/pause without a frame change does not create a chart-model revision.
      // Preserve a genuine finished signal or the existing pending native watcher.
      var controlOnly=(x.op==='playback'||(x.op==='frames'&&x.initial))&&!delegated;
      if(!delegated&&!controlOnly)s.revision++;
      s.status='applied';if(!controlOnly&&(!delegated||s.stage!=='render_finished'))s.stage='model_applied';s.error=null;
      linkedPaint.forEach(function(p){
        if(p.target.chart!==t.chart){p.state.revision++;p.state.status='applied';p.state.stage='model_applied';p.state.error=null;}
        p.complete(p.state.revision);emit(p.target,false);
      });
      if(delegated&&s.paint_revision===s.revision)s.paint_request=s.request;
      if(delivery)s.delivery=Object.assign({},delivery,{state:s.stage==='render_finished'?'painted':'applied',request:s.request});
      // Acknowledgement is explicitly model application, not a claim of animation completion.
      var result=emit(t,false);if(complete)complete(s.revision);return result;
    } catch(e) {
      // Replacement can fail after disposing the old engine. Report the current
      // instance, preserving the original exception even if its model is incomplete.
      try{t=target(t.el);s=state(t);if(s.needsRecovery)mutating=true;}catch(ignore){}
      s.status=mutating ? 'failed' : 'refused';s.stage='not_applied';s.error=String(e.message || e);
      if(delivery)s.delivery=Object.assign({},delivery,{state:s.status,request:s.request});
      if(s.finish){t.chart.off('finished',s.finish);s.finish=null;}
      if(mutating){s.metadata=null;s.metadata_status='uncertain';s.needsRecovery=true;}
      // A linked action may fail after mutating earlier peers. Never leave their
      // prior paint receipts looking current or watchers waiting indefinitely.
      linkedPaint.forEach(function(p){if(p.target.chart===t.chart)return;
        if(p.state.finish){p.target.chart.off('finished',p.state.finish);p.state.finish=null;}
        p.state.status='failed';p.state.stage='not_applied';p.state.error=s.error;
        p.state.metadata=null;p.state.metadata_status='uncertain';p.state.needsRecovery=true;emit(p.target,false);
      });
      emit(t,false);throw e;
    }
  }
  function decodeFailure(e) {
    if(e.vi_packet)refuse(e.vi_packet,'VI_UPDATE_CALLBACK: '+e.message);
  }
  function outputs(x) {return x.op==='batch' ? x.updates || [] : [x];}
  function refuse(x,error,delivery) {
    outputs(x).forEach(function(u){
      var receipt={status:'refused',stage:'not_applied',error:error,request:{token:u.token,sequence:u.request}};
      if(delivery)receipt.delivery=Object.assign({},delivery,{request:receipt.request});
      if(x.op==='batch')receipt.batch={id:x.batch_id,status:'refused',applied:[]};
      try{
        var t=target(u.id),s=state(t);
        // Late queue refusal must not invalidate a newer applied state.
        if(u.token && Number.isInteger(u.request) && (s.tokens[u.token]||0)>=u.request){s.rejection={request:receipt.request,error:error};emit(t,false);return;}
        Object.assign(s,receipt);emit(t,false);
      }catch(ignore){if(root.Shiny)root.Shiny.setInputValue(u.id+'_vi_state',stringify(receipt),{priority:'event'});}
    });
  }
  function deliver(wire) {
    var x;
    try{x=decode(wire);}catch(e){decodeFailure(e);return;}
    var ids=outputs(x).map(function(u){return u.id;});
    if(!ids.length || ids.some(function(id){return typeof id!=='string';}))return;
    if(jobs.length>=maxPending){refuse(x,'VI_UPDATE_QUEUE_FULL: pending mount queue is full; retry after targets mount');return;}
    var start=clock();jobs.push({x:x,ids:ids,start:start,queued_at:Date.now(),deadline:start+mountTimeout,notified:false});pump();
  }
  function pump() {
    if(pumping)return;pumping=true;
    if(queueTimer!==null){root.clearTimeout(queueTimer);queueTimer=null;}
    var blocked=new Set();
    try{for(var i=0;i<jobs.length;){
      var job=jobs[i],delivery={queued_at:job.queued_at,wait_ms:Math.max(0,clock()-job.start),timeout_ms:mountTimeout};
      // Expiration is independent of readiness: a blocked event loop must not
      // turn a late mount into success after the public mount deadline.
      if(clock()>=job.deadline){jobs.splice(i,1);delivery.state='timed_out';refuse(job.x,'VI_UPDATE_TARGET: timeout waiting for all live widgets',delivery);continue;}
      var waiting=job.ids.some(function(id){return blocked.has(id);});
      if(!waiting){try{job.ids.forEach(target);}catch(e){waiting=true;}}
      if(waiting){
        if(!job.notified){job.notified=true;outputs(job.x).forEach(function(u){
          var request={token:u.token,sequence:u.request},note={status:'queued',stage:'waiting_for_target',request:request,delivery:Object.assign({},delivery,{state:'queued',request:request})};
          try{var t=target(u.id),s=state(t);s.delivery=note.delivery;note.chart_id=t.chart.id;note.revision=s.revision;}catch(ignore){}
          if(root.Shiny&&typeof root.Shiny.setInputValue==='function')root.Shiny.setInputValue(u.id+'_vi_state',stringify(note),{priority:'event'});
        });}
        job.ids.forEach(function(id){blocked.add(id);});i++;continue;
      }
      jobs.splice(i,1);try{run(job.x,delivery);}catch(e){/* Public receipts report refusal/failure. */}
    }}finally{pumping=false;if(jobs.length)queueTimer=root.setTimeout(pump,25);}
  }
  function register() {
    if(root.Shiny && root.Shiny!==registered && typeof root.Shiny.addCustomMessageHandler==='function') {
      root.Shiny.addCustomMessageHandler('vi-live-1.0',deliver);registered=root.Shiny;
    }
  }
  var viLiveApi={
    serializeState:stringify,
    compileAuthorized:compileAuthorized,
    _disposed:function(el,chart,error){
      var s=states.get(el);if(!s||!chart)return;
      if(s.finish){chart.off('finished',s.finish);s.finish=null;}
      s.paint_revision=null;s.paint_request=null;
      s.disposal={engine_disposed:chart.isDisposed(),error:error||null};
      s.status=s.disposal.engine_disposed?'disposed':'unmounted';s.stage='not_mounted';
      s.request={token:null,sequence:null};s.metadata=null;s.metadata_status='unknown';
      return emit({el:el,widget:widgetOf(el),chart:chart},false);
    },
    attach:function(el,controls,metadata){var t=target(el),s=state(t);if(s.initialized)s.revision++;s.controls=controls || controlsFromDOM(t.el);s.initialized=true;s.metadata=copy(metadata);s.metadata_status=metadata==null ? 'unknown' : 'current';var renderState=t.el.getAttribute('data-vi-render');if(renderState && renderState!=='ready'){s.status='failed';s.stage='not_applied';s.error=renderState;}else{s.error=null;s.stage='model_applied';s.status='applied';var initial=t.widget.takeInitialPaint&&t.widget.takeInitialPaint();if(initial&&initial.chart===t.chart&&initial.finished)s.stage='render_finished';else {var finish=watch(t,s);finish(s.revision);}}if(!s.selectionListener){var element=t.el;s.selectionListener=function(){try{var current=target(element);if(state(current).status!=='applying')emit(current,false);}catch(ignore){}};element.addEventListener('vi-selection',s.selectionListener);}return emit(t,false);},
    updateMany:function(updates){return batch({updates:updates.map(function(u){var t=target(u.id);return {id:t.el.id,op:'chart',widget:{option:u.option,controls:u.controls||state(t).controls},metadata:u.metadata,metadata_known:u.metadata!=null,preserve:u.preserve!==false,reset:!!u.reset,player_frame:u.player_frame};})});},
    registerFrames:function(value,wire,initial){var x=decode(wire);x.id=target(value).el.id;x.initial=initial;return run(x);},
    restyleFrames:function(value,wire){var x=decode(wire);x.id=target(value).el.id;return run(x);},
    seek:function(value,index){var t=target(value);return run({id:t.el.id,op:'playback',command:'seek',index:index});},
    play:function(value,settings){var t=target(value);settings=settings||{};return run({id:t.el.id,op:'playback',command:'play',interval:settings.interval,loop:settings.loop});},
    pause:function(value){var t=target(value);return run({id:t.el.id,op:'playback',command:'pause'});},
    frameState:function(value){return root.VIPlayer.state(target(value).el);},
    select:function(value,keys,settings){var t=target(value);settings=settings||{};return run({id:t.el.id,op:'selection',keys:keys,selected:settings.selected!==false,replace:!!settings.replace});},
    getChart:function(value){return target(value).chart;},
    state:function(value,includeOption){return read(target(value),includeOption);},
    apply:function(wire){try{return run(decode(wire));}catch(e){decodeFailure(e);throw e;}},
    update:function(value,option,settings){var t=target(value);object(option,'VI_UPDATE_OPTION');object(settings || {},'VI_UPDATE_SETTINGS');run({id:t.el.id,op:'patch',option:option,settings:settings || {}});return t.chart;},
    append:function(value,params){var t=target(value);run({id:t.el.id,op:'append',params:params});return t.chart;},
    action:function(value,action,options){var t=target(value);object(action,'VI_ACTION');run({id:t.el.id,op:'action',action:action,options:options});return t.chart;}
  };
  var viPrior=root.PlotEngine||{};
  Object.keys(viPrior).forEach(function(key){
    if(!Object.prototype.hasOwnProperty.call(viLiveApi,key))viLiveApi[key]=viPrior[key];
  });
  root.PlotEngine=viLiveApi;
  register();
  if(root.jQuery)root.jQuery(document).on('shiny:connected.viLive',register);
  document.addEventListener('DOMContentLoaded',register);
})(window);
