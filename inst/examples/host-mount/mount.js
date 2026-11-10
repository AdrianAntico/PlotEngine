const api = window.VIR || window.VIPython;
fetch("mount.json").then(function(response){return response.json();}).then(function(record){
  const host = document.getElementById("pe-host");
  host.innerHTML = record.markup;
  api.install(host);
  record.charts.forEach(function(chart){
    api.mount(document.getElementById(chart.id), chart.value);
  });
  host.setAttribute("data-pe-mounted", String(record.charts.length));
}).catch(function(error){
  document.body.setAttribute("data-pe-error", String(error && error.message || error));
});
