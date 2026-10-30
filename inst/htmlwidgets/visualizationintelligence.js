(function(){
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
  function untrackWidget(el){
    mountedWidgets.delete(el);
    if(!mountedWidgets.size&&mountObserver){mountObserver.disconnect();mountObserver=null;}
  }
// Dispose or merge, init, setOption, then chart.on.
// Option strings are not evaluated. JavaScript functions arrive only as
// htmlwidgets JS values already placed on the object.
var viDefinition={
  name: "visualizationintelligence",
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
        try{if(window.VisualizationIntelligence&&window.VisualizationIntelligence._disposed)window.VisualizationIntelligence._disposed(el,chart,disposalError);}
        finally{
          chart=null;sourceOption=null;motionFrom=null;motionControls=null;authoredView=null;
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

    function resizeTo(widthPx, heightPx) {
      var w = Math.round(Number(widthPx) || 0);
      var h = Math.round(Number(heightPx) || 0);
      lastWidth = w;
      lastHeight = h;
      if (!chartLive() || w <= 0 || h <= 0) {
        return;
      }
      if (w !== appliedWidth || h !== appliedHeight) {
        appliedWidth = w;
        appliedHeight = h;
        chart.resize({width: w, height: h});
      }
      fitCaption();
    }

    // A long provenance caption stays inside the chart. A numeric subtext
    // width is the caller's measure. Overflow other than break is left alone.
    // Grid and legend move only from the built-in tops, and only when the caption wraps.
    function singleComponent(component) {
      if (!component || Array.isArray(component)) return null;
      return component;
    }

    function fitCaption(beforeLayout) {
      if (!chartLive() || !sourceOption) return;
      var width = chart.getWidth(), height = chart.getHeight();
      var title = singleComponent(sourceOption.title), grid = singleComponent(sourceOption.grid);
      if (width < 80 || height < 80 || !title || !grid || !sourceOption.xAxis || !sourceOption.yAxis) return;
      // Multiple/custom title layouts and rich text remain caller-owned.
      if ((title.textStyle && title.textStyle.rich) || (title.subtextStyle && title.subtextStyle.rich)) return;
      if (title.left != null && ![0,12,18,20,24,'left'].includes(title.left)) return;
      if (title.top != null && (typeof title.top !== 'number' || title.top > 32)) return;
      var media=sourceOption.media || [];
      // Recognize only existing generated header/navigation queries. A custom
      // media header remains the author's layout, not a competing fit policy.
      var custom=media.some(function(branch){
        var o=branch.option || {}, w=o.title && o.title.textStyle && o.title.textStyle.width;
        var generated=w===620 || w===268 || (Array.isArray(o.dataZoom) && o.dataZoom.some(function(z){return z && String(z.id || '').indexOf('vi-adaptive-')===0;}));
        return !generated && (o.title || (o.grid && o.grid.top!=null) || (o.legend && o.legend.top!=null) || o.toolbox);
      });
      if (custom) return;
      function mergeHeader(base,patch) {
        var out=Object.assign({},base || {},patch || {});
        ['textStyle','subtextStyle'].forEach(function(k){if(patch && patch[k])out[k]=Object.assign({},(base || {})[k] || {},patch[k]);});
        return out;
      }
      function applyHeader(patch) {
        var update=Object.assign({},patch);
        if (media.length) update.media=media.map(function(branch){
          var out=Object.assign({},branch), options=Object.assign({},branch.option || {});
          ['title','grid','legend'].forEach(function(k){if(patch[k])options[k]=mergeHeader(options[k],patch[k]);});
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
      if (key === captionKey) return;
      captionKey = key;
      function rect(group) {
        if (!group) return null;
        if (group.getComputedTransform) group.getComputedTransform();
        var r=group.getBoundingRect(), p=group.transformCoordToGlobal(r.x,r.y);
        return {x:p[0],y:p[1],width:r.width,height:r.height};
      }
      function textRects() {
        var model=chart.getModel().getComponent('title'), view=model && chart.getViewOfComponentModel(model), out=[];
        if (view) view.group.traverse(function(node){if(node.type==='text')out.push({text:node.style.text,rect:rect(node)});});
        return out;
      }
      var texts=textRects(), main=texts[0] && texts[0].rect;
      if (!main) return;
      var toolbox=singleComponent(sourceOption.toolbox), tool=null;
      if (toolbox && toolbox.show!==false && (toolbox.top===18 || toolbox.top===48) && toolbox.right===20 && (toolbox.orient==null || toolbox.orient==='horizontal')) {
        var model=chart.getModel().getComponent('toolbox'),view=model && chart.getViewOfComponentModel(model);
        tool=view && rect(view.group);
      }
      var full=Math.max(96,Math.floor(width-main.x-24)), measure=full;
      if (tool && tool.width>0 && tool.x>main.x && tool.y<main.y+main.height && tool.y+tool.height>main.y) measure=Math.max(96,Math.floor(tool.x-main.x-12));
      var style=title.textStyle || {}, sub=title.subtextStyle || {}, patch={title:{}};
      var defaultGap=title.itemGap==null || title.itemGap===4 || title.itemGap===10;
      var baseGap=title.itemGap==null ? 10 : title.itemGap;
      if(defaultGap)patch.title.itemGap=baseGap;
      if (typeof style.width!=='number' && (style.overflow==null || style.overflow==='break')) patch.title.textStyle={width:measure,overflow:'break'};
      if (title.subtext && typeof sub.width!=='number' && (sub.overflow==null || sub.overflow==='break')) patch.title.subtextStyle={width:full,overflow:'break'};
      // Measure the native wrapped text, rather than estimating characters/lines.
      if (Object.keys(patch.title).length) applyHeader(patch);
      texts=textRects();var bottom=0, gapDelta=0;
      if(defaultGap && tool && title.subtext && texts[0]) {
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
      // The existing default-header range excludes explicit large/custom insets.
      if (top>=64 && top<=200) next.grid={top:Math.max(top,Math.min(Math.ceil(bottom+clearance),Math.round(height*0.46)))};
      var legend=singleComponent(sourceOption.legend);
      if (legend && (legend.top===44 || legend.top===62)) next.legend={top:Math.max(legend.top,Math.ceil(bottom+8))};
      captionApplied=true;
      if (Object.keys(next).length) {if(next.grid)patch.grid=next.grid;if(next.legend)patch.legend=next.legend;applyHeader(patch);}
    }

    function fitHeaderPatch(patch,beforeLayout) {
      if (!sourceOption || !patch) return;
      var next=Object.assign({},sourceOption), changed=false;
      ['title','grid','legend','toolbox','media'].forEach(function(key){
        if (!Object.prototype.hasOwnProperty.call(patch,key)) return;
        changed=true;var old=singleComponent(next[key]),value=singleComponent(patch[key]);
        if (!old || !value) {next[key]=patch[key];return;}
        next[key]=Object.assign({},old,value);
        ['textStyle','subtextStyle'].forEach(function(style){if(value[style])next[key][style]=Object.assign({},old[style] || {},value[style]);});
      });
      if (changed) {sourceOption=next;captionKey='';fitCaption(beforeLayout);}
    }

    function observe() {
      if (observer || typeof ResizeObserver !== "function") {
        return;
      }
      observer = new ResizeObserver(function() {
        if (!chartLive()) {
          return;
        }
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
      var changed = false;
      var series = [];
      for (var i = 0; i < option.series.length; i++) {
        var item = option.series[i];
        var style = item && item.itemStyle;
        var raw = palette[i % palette.length];
        var hexOk = typeof raw === "string" && /^#[0-9A-Fa-f]{6}$/.test(raw);
        if (item && hexOk && (item.type === "line" || item.type === "scatter")) {
          var lineStyle = item.lineStyle;
          var hasLine = lineStyle && Object.prototype.hasOwnProperty.call(lineStyle, "color");
          var hasItem = style && Object.prototype.hasOwnProperty.call(style, "color");
          if (!hasLine && !hasItem) {
            var colored = {};
            for (var lineKey in item) {
              if (Object.prototype.hasOwnProperty.call(item, lineKey)) colored[lineKey] = item[lineKey];
            }
            var nextLine = {};
            if (lineStyle) {
              for (var lineName in lineStyle) {
                if (Object.prototype.hasOwnProperty.call(lineStyle, lineName)) nextLine[lineName] = lineStyle[lineName];
              }
            }
            nextLine.color = raw;
            colored.lineStyle = nextLine;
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

    function shownOption(option, controls, omitDataset) {
      var shown = omitDataset ? displayOption(option || {}) : (option || {});
      shown = keepSpatialCamera(polishBars(shown, (controls && controls.theme) || ""));
      if (shown && Object.prototype.hasOwnProperty.call(shown, "viVisualMotion")) {
        var quiet = {};
        for (var key in shown) {
          if (key !== "viVisualMotion" && Object.prototype.hasOwnProperty.call(shown, key)) quiet[key] = shown[key];
        }
        shown = quiet;
      }
      lastShown = detachVisualMap(accessibleOption(quietMotion(shown)));
      return lastShown;
    }

    function ensureViThemes() {
      if (!echarts || typeof echarts.registerTheme !== "function") return;
      echarts.registerTheme("vi", viTheme(false));
      echarts.registerTheme("vi-dark", viTheme(true));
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
      try { chart = echarts.init(el, controls.theme || "vi", initOpts); }
      catch (initError) { el.__viPaint={ok:false,empty:false,missing:[],code:'VI_RENDER_INIT'}; el.setAttribute('data-vi-render','VI_RENDER_INIT'); throw initError; }
      // Subscribe before the first setOption: animation-disabled engines can finish
      // before the language host attaches. This receipt is consumed once, for this engine.
      var paintedChart=chart, receipt={chart:chart,finished:false};initialPaint=receipt;
      function initialFinished(){receipt.finished=true;paintedChart.off('finished',initialFinished);}
      paintedChart.on('finished',initialFinished);
      try { chart.setOption(shownOption((x && x.option) || {}, controls, true), {notMerge: true}); }
      catch (optionError) { el.__viPaint={ok:false,empty:false,missing:[],code:'VI_RENDER_INIT'}; el.setAttribute('data-vi-render','VI_RENDER_INIT'); throw optionError; }
      viMarkPaint(el, chart, lastShown);
      motionFrom = (x && x.option) || null;
      el.__viMotionPhase = "supplied";
      el.__viMotionT = 1;
      var bound = bindHandlers(controls);
      var connected = applyGroup(controls);
      appliedWidth = 0;
      appliedHeight = 0;
      if (lastWidth > 0 && lastHeight > 0) {
        resizeTo(lastWidth, lastHeight);
      }
      mark(controls, bound, connected);
      observe();
      trackWidget(el,dispose);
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
      style.textContent = ".html-widget:focus-visible,.visualizationintelligence:focus-visible{outline:3px solid #38bdf8;outline-offset:2px;box-shadow:0 0 0 1px #0f172a;}"; /*viFocusHalo*/
      (document.head || document.documentElement).appendChild(style);
    }

    var instance = {
      renderValue: function(x) {
        markFocusable();
        captionKey = "";
        captionApplied = false;
        var controls = (x && x.controls) || {};
        // Named painters are page-global. Register before merge, reset, and init.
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
      fitHeader: fitHeaderPatch,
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
    if(!model || typeof model.eachSeries!=='function') throw new Error('model');
    model.eachSeries(function(series){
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
      painted.textStyle = Object.assign({}, title && title.textStyle, {color: fg, fontFamily: font, overflow: "break", lineHeight: 20});
      painted.subtextStyle = Object.assign({}, title && title.subtextStyle, {color: sub, fontFamily: font, overflow: "break", lineHeight: 16});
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
      painted.axisLabel = Object.assign({}, axis && axis.axisLabel, {color: fg, fontSize: size, fontFamily: font, hideOverlap: true});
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

var viShared = window.VisualizationIntelligence || {};
viShared.mount = viMount;
viShared.instance = viInstanceOf;
viShared.designPatch = viDesignPatch;
viShared.formatSupplied = viFormatSupplied;
viShared.assessPaint = viAssessPaint;
window.VisualizationIntelligence = viShared;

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
