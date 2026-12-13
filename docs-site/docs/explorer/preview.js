// Only trusted mount records compiled from the bundled example programs.
const params = new URLSearchParams(location.search);
const slug = params.get("chart");
const theme = params.get("theme");
function fail(reason) {
  const message = document.createElement("p");
  message.textContent = "Could not render the example. " + reason;
  document.body.replaceChildren(message);
}
window.addEventListener("error", e => fail(e.message));
if (!/^[a-z0-9]+$/.test(slug || "")) throw Error("Invalid chart name");
const script = document.createElement("script");
script.src = slug + ".js";
script.onerror = () => fail("Open a complete copy of the gallery.");
script.onload = () => {
  if (!Object.hasOwn(window.example,theme)) return fail("Choose another theme.");
  const record = window.example[theme];
  if (params.has("values") && ["lines","areas","bars"].includes(slug)) {
    const values=params.get("values").split(",").map(Number);
    if(values.length!==12 || !values.every(x=>Number.isFinite(x)&&x>=0&&x<=1e8)) return fail("Check the twelve amounts.");
    const option=record.charts[0].value.option;
    option.dataset[0].source.amount=values;
    if(option.visualMap?.id==="vi-theme-value") {
      option.visualMap.min=Math.min(...values);
      option.visualMap.max=Math.max(...values);
    }
  }
  document.body.style.background=record.charts[0].value.option.backgroundColor;
  document.body.innerHTML = record.markup;
  // The preview pane controls size. External resize grips otherwise extend
  // three pixels beyond both edges of the embedded document.
  const style=document.createElement("style");
  style.textContent=".vi-resize-host > .vi-resize-handle{display:none!important}";
  document.head.append(style);
  VIPython.install(document);
  record.charts.forEach(c => VIPython.mount(document.getElementById(c.id),
    VIPython.revive(c.value,c.value.evals)));
  const host=document.querySelector(".vi-resize-host") || document.body;
  const height=host.getBoundingClientRect().height;
  if(height>0) parent.postMessage({kind:"pe-height",height},"*");
  document.title = slug + " · " + theme;
};
document.body.append(script);
