// Dispose or merge, init, setOption, then chart.on.
// Option strings are not evaluated. JavaScript functions arrive only as
// htmlwidgets JS values already placed on the object.
HTMLWidgets.widget({
  name: "visualizationintelligence",
  type: "output",
  factory: function(el, width, height) {
    "use strict";
    var chart = null;
    var lastWidth = width;
    var lastHeight = height;
    var appliedWidth = 0;
    var appliedHeight = 0;
    var boundEvents = [];
    var observer = null;
    var liveRenderer = "canvas";
    var liveTheme = "";
    var registeredSeries = 0;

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
        // vi-share-selection: forward the clicked name. Connected charts
        // apply highlight and select to that name, not the data index.
        var share = function(params) {
          if (!chartLive() || !params || !params.seriesName) {
            return;
          }
          var identity = params.name || (params.data && params.data.id) || "";
          if (!identity) {
            return;
          }
          chart.dispatchAction({
            type: "highlight",
            seriesName: params.seriesName,
            name: identity
          });
          chart.dispatchAction({
            type: "select",
            seriesName: params.seriesName,
            name: identity
          });
        };
        chart.on("click", share);
        boundEvents.push({event: "click", handler: share});
      } else {
        chart.group = "";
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
      if (w === appliedWidth && h === appliedHeight) {
        return;
      }
      appliedWidth = w;
      appliedHeight = h;
      chart.resize({width: w, height: h});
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

    function initChart(x, controls) {
      var initOpts = plainInit(controls.init);
      initOpts.renderer = controls.renderer || "canvas";
      liveRenderer = initOpts.renderer;
      liveTheme = controls.theme || "";
      if (controls.registerTheme && controls.registerTheme.name) {
        echarts.registerTheme(
          controls.registerTheme.name,
          controls.registerTheme.theme || {}
        );
      }
      chart = echarts.init(el, controls.theme || null, initOpts);
      chart.setOption(displayOption((x && x.option) || {}), {notMerge: true});
      var bound = bindHandlers(controls);
      var connected = applyGroup(controls);
      appliedWidth = 0;
      appliedHeight = 0;
      if (lastWidth > 0 && lastHeight > 0) {
        resizeTo(lastWidth, lastHeight);
      }
      mark(controls, bound, connected);
      observe();
    }

    return {
      renderValue: function(x) {
        var controls = (x && x.controls) || {};
        // Named painters are page-global. Register before merge, reset, and init.
        registeredSeries = registerPainters(controls);
        var mode = updateMode(controls);
        if (mode === "merge" && chartLive()) {
          chart.setOption((x && x.option) || {}, mergeUpdate(controls));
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
          chart.setOption(displayOption((x && x.option) || {}), {notMerge: true});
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
          chart.dispose();
        }
        chart = null;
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
      getChart: function() {
        return chart;
      }
    };
  }
});
