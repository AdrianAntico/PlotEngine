import {attachPlotHost} from "./host.js";

export function mountPlotStudio(root, options = {}) {
  const $ = id => root.querySelector("#" + id);
  const sample = {
    month: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct"],
    demand: [128, 142, 138, 157, 168, 181, 196, 190, 177, 162],
    available: [186, 185, 189, 196, 203, 205, 212, 211, 206, 202]
  };
  const descriptions = {
    x: "X column", y: "Y column", value: "Cell value", group: "Group",
    open: "Open", close: "Close", high: "High", low: "Low",
    label: "Row label", estimate: "Estimate", lower: "Lower bound", upper: "Upper bound"
  };
  let state, catalog, busy = false;

  function store() {
    return new Promise((resolve, reject) => {
      const request = indexedDB.open("plot-studio", 1);
      request.onupgradeneeded = () => request.result.createObjectStore("charts");
      request.onsuccess = () => resolve(request.result);
      request.onerror = () => reject(request.error);
    });
  }

  async function saveLocal(snapshot) {
    const db = await store();
    try {
      return await new Promise((resolve, reject) => {
        const tx = db.transaction("charts", "readwrite");
        const items = tx.objectStore("charts");
        const read = items.get(snapshot.artifactId);
        const hostRevision = crypto.randomUUID();
        let accepted = false;
        read.onsuccess = () => {
          if (read.result && read.result.hostRevision !== snapshot.hostRevision) return;
          accepted = true;
          items.put({...snapshot, hostRevision}, snapshot.artifactId);
          items.put(snapshot.artifactId, "latest");
        };
        tx.oncomplete = () => resolve(accepted ? {ok: true, hostRevision} :
          {ok: false, message: "Another session saved this chart first."});
        tx.onerror = tx.onabort = () => reject(tx.error);
      });
    } finally { db.close(); }
  }

  async function latest() {
    const db = await store();
    try {
      return await new Promise((resolve, reject) => {
        const tx = db.transaction("charts", "readonly");
        const items = tx.objectStore("charts");
        const pointer = items.get("latest");
        let value;
        pointer.onsuccess = () => {
          if (!pointer.result) return;
          const request = items.get(pointer.result);
          request.onsuccess = () => { value = request.result; };
        };
        tx.oncomplete = () => resolve(value);
        tx.onerror = tx.onabort = () => reject(tx.error);
      });
    } finally { db.close(); }
  }

  async function send(command) {
    const response = await fetch(location.pathname, {
      method: "POST", headers: {"Content-Type": "application/json"}, body: JSON.stringify(command)
    });
    if (!response.ok) throw Error("Plot Studio returned HTTP " + response.status);
    return response.json();
  }

  const guarded = type => ({type, artifactId: state?.artifactId, expectedRevision: state?.revision});
  const host = attachPlotHost($("plot"), {
    send: options.send ?? send, onSaveRequest: options.onSaveRequest ?? saveLocal, onChange: options.onChange
  });

  function announce(text, error = false) {
    const status = $("status");
    status.dataset.error = String(error);
    status.textContent = text;
  }

  function display(result) {
    state = result;
    const {summary} = state;
    $("chart-title").textContent = summary.title || "Untitled chart";
    $("family-label").textContent = (summary.design ? summary.design + " / " : "") + summary.family;
    $("inspect").textContent = [
      ...Object.values(summary.datasets).map(table => table.rows + " supplied rows, " +
        Object.keys(table.schema).length + " columns"),
      summary.series.length + " native series"
    ].join("  /  ");
    const appearance = $("appearance").elements;
    appearance.namedItem("TitleParams.text").placeholder = summary.title || "Chart title";
    const cartesian = ["Lines", "Areas", "Bars", "Points"].some(family => summary.family.toLowerCase() === family.toLowerCase());
    for (const name of ["Reference.value", "Reference.name"]) appearance.namedItem(name).disabled = !cartesian;
    $("source").value = result.source || "";
    $("source").placeholder = result.source ? "" : "Source generation is unavailable for this chart or table. The native archive remains editable.";
    $("source").readOnly = result.source === null;
    $("build-source").disabled = result.source === null;
    $("undo").disabled = !state.undo;
    $("redo").disabled = !state.redo;
    $("save-state").textContent = state.revision === state.savedRevision ? "Saved" : "Unsaved edits";
  }

  async function command(request) {
    const result = await host.execute(request);
    if (!result.ok) throw Error(result.message);
    return result;
  }

  async function refresh(result) {
    display(result);
    await command(guarded("render"));
  }

  async function act(operation) {
    if (busy) return;
    busy = true;
    $("preview").setAttribute("aria-busy", "true");
    try { await operation(); }
    catch (error) { announce(error.message, true); }
    finally {
      busy = false;
      $("preview").removeAttribute("aria-busy");
    }
  }

  function setOptions(select, names, empty) {
    const previous = select.value;
    select.replaceChildren(...(empty ? [new Option(empty, "")] : []), ...names.map(name => new Option(name, name)));
    if (names.includes(previous)) select.value = previous;
  }

  function columns() {
    try {
      const prepared = JSON.parse($("data").value);
      return Array.isArray(prepared) ? [...new Set(prepared.flatMap(row => row ? Object.keys(row) : []))] : Object.keys(prepared);
    } catch { return []; }
  }

  function roleControls() {
    const family = $("family").value;
    const roles = catalog.families[family];
    const previous = new FormData($("mapping"));
    const names = columns();
    setOptions($("group"), names, "No grouping");
    $("roles").replaceChildren(...roles.map((role, index) => {
      const label = document.createElement("label");
      label.textContent = descriptions[role] || role;
      const select = document.createElement("select");
      select.required = true;
      select.name = role;
      setOptions(select, names, "Choose column");
      if (names.includes(previous.get(role))) select.value = previous.get(role);
      else if (names[index]) select.value = names[index];
      label.append(select);
      return label;
    }));
    const settings = $("family-settings");
    settings.replaceChildren();
    const input = (label, name, type, placeholder) => {
      const field = document.createElement("label");
      field.textContent = label;
      const control = document.createElement("input");
      control.name = name;
      control.type = type;
      if (type === "number") control.step = "any";
      if (placeholder) control.placeholder = placeholder;
      field.append(control);
      settings.append(field);
    };
    if (["Lines", "Areas", "Bars", "Points"].includes(family)) {
      const field = document.createElement("label");
      field.textContent = "Additional Y series";
      const select = document.createElement("select");
      select.name = "extraY";
      setOptions(select, names, "No second series");
      if (names.includes(previous.get("extraY"))) select.value = previous.get("extraY");
      field.append(select);
      settings.append(field);
    }
    if (family === "Forest") input("Reference line (optional)", "reference", "number");
    if (family === "Heatmap") {
      input("Color scale minimum", "low", "number");
      input("Color scale maximum", "high", "number");
    }
    if (family === "Lines" || family === "Areas") input("Smooth line", "smooth", "checkbox");
    if (family === "Bars" || family === "Areas") input("Stack series", "stacked", "checkbox");
  }

  $("mapping").onsubmit = event => {
    event.preventDefault();
    void act(async () => {
      if (state && state.revision !== state.savedRevision && !confirm("Create a new chart and replace the unsaved chart?")) return;
      const fields = new FormData(event.target);
      const family = fields.get("family");
      const mapping = Object.fromEntries(catalog.families[family].map(role => [role, fields.get(role)]));
      if (fields.get("group")) mapping.group = fields.get("group");
      if (fields.get("extraY") && fields.get("extraY") !== mapping.y) mapping.y = [mapping.y, fields.get("extraY")];
      const settings = {};
      for (const name of ["stacked", "smooth"]) if (fields.has(name)) settings[name] = true;
      if (family === "Forest" && fields.get("reference")) settings.reference = Number(fields.get("reference"));
      if (family === "Heatmap" && (fields.get("low") || fields.get("high"))) {
        if (!fields.get("low") || !fields.get("high")) throw Error("Supply both color limits.");
        settings.domain = [Number(fields.get("low")), Number(fields.get("high"))];
      }
      await refresh(await command({...guarded("create"), newArtifactId: crypto.randomUUID(), hostRevision: "new",
        family, mapping, settings, dataText: $("data").value}));
      $("appearance").reset();
      announce("Chart created from supplied observations.");
    });
  };

  $("family").onchange = $("data").onchange = roleControls;
  $("data-file").onchange = () => act(async () => {
    const picker = $("data-file");
    const file = picker.files[0];
    if (!file) return;
    if (file.size > 32 * 1024 * 1024) throw Error("Prepared JSON files are limited to 32 MiB.");
    $("data").value = await file.text();
    roleControls();
    picker.value = "";
    announce("Prepared input loaded. Choose the chart mappings.");
  });
  $("appearance").onsubmit = event => {
    event.preventDefault();
    void act(async () => {
      const appearance = {};
      for (const [name, value] of new FormData(event.target)) {
        if (value === "") continue;
        if (name === "theme") appearance.theme = value;
        else {
          const [component, key] = name.split(".");
          const input = event.target.elements.namedItem(name);
          const parsed = input.type === "number" ? Number(value) :
            input.tagName === "SELECT" ? value === "true" : value;
          (appearance[component] ??= {})[key] = parsed;
        }
      }
      if (appearance.Reference) {
        const {name, value} = appearance.Reference;
        if (typeof value !== "number") throw Error("Supply the Y value for the reference line.");
        appearance.MarkLineParams = {DataParams: {yAxis: value, ...(name && {name})}};
        delete appearance.Reference;
      }
      await refresh(await command({...guarded("edit"), appearance}));
      announce("Appearance applied.");
    });
  };
  for (const type of ["undo", "redo"]) $(type).onclick = () => act(async () => {
    await refresh(await command(guarded(type)));
    announce(type === "undo" ? "Edit undone." : "Edit redone.");
  });
  $("build-source").onclick = () => act(async () => {
    await refresh(await command({...guarded("edit"), source: $("source").value}));
    announce("Chart rebuilt from the Python program.");
  });
  $("save").onclick = () => act(async () => {
    const saved = await command({...guarded("save"), hostRevision: state.hostRevision});
    state = {...state, ...saved};
    $("save-state").textContent = state.revision === state.savedRevision ? "Saved" : "Unsaved edits";
    announce("Saved to this browser. Download chart for a portable file.");
  });

  function download(file, filename, mime) {
    const data = Uint8Array.from(atob(file), char => char.charCodeAt(0));
    const url = URL.createObjectURL(new Blob([data], {type: mime}));
    const link = document.createElement("a");
    link.href = url;
    link.download = filename;
    link.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }

  $("download").onclick = () => act(async () => {
    const result = await command(guarded("snapshot"));
    download(result.archive, "chart.plotengine", "application/zip");
    announce("Native chart archive downloaded.");
  });
  $("open").onclick = () => {
    if (state && state.revision !== state.savedRevision && !confirm("Replace the unsaved chart?")) return;
    $("open-file").click();
  };
  $("open-file").onchange = () => act(async () => {
    const picker = $("open-file");
    const file = picker.files[0];
    if (!file) return;
    if (file.size > 32 * 1024 * 1024) throw Error("Native archives are limited to 32 MiB.");
    const archive = await new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.onload = () => resolve(reader.result.split(",")[1]);
      reader.onerror = reject;
      reader.readAsDataURL(file);
    });
    await refresh(await command({...guarded("open"), archive, newArtifactId: crypto.randomUUID(), hostRevision: "import"}));
    $("appearance").reset();
    picker.value = "";
    announce("Native chart opened.");
  });
  for (const format of ["html", "pptx"]) $(format).onclick = () => act(async () => {
    const {files} = await command({...guarded("export"), format});
    for (const file of files) download(file.bytes, file.name, format === "html" ? "text/html" : "application/octet-stream");
    announce("Exported " + files.map(file => file.name).join(", ") + ".");
  });

  async function start() {
    catalog = await command({type: "catalog"});
    setOptions($("family"), Object.keys(catalog.families));
    setOptions($("theme"), catalog.themes, "Keep current theme");
    for (const item of $("theme").options) {
      const mode = catalog.modes?.[item.value];
      if (mode) item.text = mode + "-" + item.value.replace(/-(light|dark)$/, "");
    }
    $("data").value = JSON.stringify(sample, null, 2);
    roleControls();
    $("family").value = "Lines";
    roleControls();
    $("mapping").elements.namedItem("extraY").value = "available";
    const current = await host.execute({type: "state"});
    if (current.ok) { await refresh(current); return; }
    let saved;
    try { saved = await (options.loadSaved ?? latest)(); } catch { /* Browser storage may be disabled. */ }
    if (saved) {
      const opened = await host.execute({type: "open", newArtifactId: saved.artifactId,
        hostRevision: saved.hostRevision, archive: saved.archive});
      if (opened.ok) { await refresh(opened); return; }
    }
    if (options.sample === false) { announce("Choose a prepared table to create a chart."); return; }
    await refresh(await command({type: "create", newArtifactId: crypto.randomUUID(), hostRevision: "new",
      family: "Lines", mapping: {x: "month", y: ["demand", "available"]}, data: sample,
      appearance: {TitleParams: {text: "Demand and available capacity", subtext: "Prepared example (MWh)"}, ToolboxParams: {show: false}}}));
    announce("Sample chart ready. Use Data & mapping to start with your data.");
  }

  const ready = act(start);
  return {host, ready};
}

const local = document.querySelector("body[data-plot-studio]");
if (local) mountPlotStudio(local);
