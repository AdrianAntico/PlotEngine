// Dispose, init, setOption(notMerge), then chart.on.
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

    return {
      renderValue: function(x) {
        if (chart) {
          chart.dispose();
          chart = null;
        }
        var controls = (x && x.controls) || {};
        var initOpts = plainInit(controls.init);
        initOpts.renderer = controls.renderer || "canvas";
        if (controls.registerTheme && controls.registerTheme.name) {
          echarts.registerTheme(
            controls.registerTheme.name,
            controls.registerTheme.theme || {}
          );
        }
        chart = echarts.init(el, controls.theme || null, initOpts);
        chart.setOption((x && x.option) || {}, {notMerge: true});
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
          bound += 1;
        }
        if (controls.group) {
          chart.group = controls.group;
        }
        if (lastWidth > 0 && lastHeight > 0) {
          chart.resize({width: lastWidth, height: lastHeight});
        }
        el.setAttribute("data-vi-handlers", String(bound));
        el.setAttribute("data-vi-renderer", initOpts.renderer);
        el.setAttribute("data-vi-theme", controls.theme || "");
        el.setAttribute("data-vi-group", controls.group || "");
      },
      resize: function(newWidth, newHeight) {
        lastWidth = newWidth;
        lastHeight = newHeight;
        if (chart && newWidth > 0 && newHeight > 0) {
          chart.resize({width: newWidth, height: newHeight});
        }
      },
      getChart: function() {
        return chart;
      }
    };
  }
});
