/* Public external-consumer incremental API. Requires an already rendered VI widget. */
(function(root) {
  "use strict";
  function chart(target) {
    var el = typeof target === "string" ? document.getElementById(target) : target;
    if (!el || !el.id || !root.HTMLWidgets) throw new Error("VI_UPDATE_TARGET: rendered widget required");
    var widget = root.HTMLWidgets.find("#" + root.CSS.escape(el.id));
    var instance = widget && widget.getChart && widget.getChart();
    if (!instance || instance.isDisposed()) throw new Error("VI_UPDATE_TARGET: live VI instance required");
    return instance;
  }
  function object(value, label) {
    if (!value || typeof value !== "object" || Array.isArray(value)) throw new Error(label + ": object required");
  }
  root.VisualizationIntelligence = {
    getChart: chart,
    update: function(target, option, settings) {
      object(option, "VI_UPDATE_OPTION");
      settings = settings || {}; object(settings, "VI_UPDATE_SETTINGS");
      // Native functions remain functions. No parsing/evaluation or analytical validation.
      var instance = chart(target);
      instance.setOption(option, settings);
      return instance;
    },
    append: function(target, params) {
      object(params, "VI_APPEND");
      if (!Number.isInteger(params.seriesIndex) || params.seriesIndex < 0 || params.data == null)
        throw new Error("VI_APPEND: seriesIndex and supported native data required");
      var instance = chart(target), model = instance.getModel().getSeriesByIndex(params.seriesIndex);
      // ECharts appendData does not support dataset-backed series.
      if (!model || model.get('data') == null || ['scatter','lines'].indexOf(model.subType) < 0)
        throw new Error("VI_APPEND_UNSUPPORTED: use inline scatter/lines data; update dataset with setOption");
      instance.appendData(params);
      return instance;
    },
    action: function(target, action, options) {
      object(action, "VI_ACTION");
      if (typeof action.type !== "string" || !action.type) throw new Error("VI_ACTION: type required");
      var instance = chart(target); instance.dispatchAction(action, options); return instance;
    }
  };
})(window);
