(() => {
  const {cards, groups, themes} = window.example;
  const el = id => document.getElementById(id);
  const root = el("explorer");
  const select = root.querySelector("select");
  const modal = root.querySelector("dialog");
  const search = root.querySelector(".query input");
  const priority = "sankey points surface3d heatmap network bars pie candles lines planets yields earthquakes".split(" ");
  const rank = id => priority.includes(id) ? priority.indexOf(id) : 99;
  cards.sort((a,b) => rank(a.id)-rank(b.id));
  const glyphs = [
    "M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z",
    "M2 18l6-8 5 4 8-10M15 4h6v6", "M4 20v-7h3v7zm7 0V4h3v16zm7 0V8h3v12z",
    "M2 20C12 20 6 4 12 4S14 20 22 20", "M3 18L21 6M5 8h1m6 10h1m5-6h1",
    "M10 3a9 9 0 1 0 11 11H10zM14 2v8h8a9 9 0 0 0-8-8",
    "M5 5l14 7-14 7zM2 3h4v4H2zm15 7h4v4h-4zM2 17h4v4H2z",
    "M3 12h18M12 3a9 9 0 1 0 .01 0M12 3q-8 9 0 18 8-9 0-18",
    "M3 7l9-5 9 5v10l-9 5-9-5zM3 7l9 5 9-5m-9 5v10",
    "M4 6q8-7 16 0v12q-8 7-16 0zM4 6q8 7 16 0M4 12q8 7 16 0"
  ];
  let edited, activeHash, paired=false;
  const second=el("second");
  const pairQuery=()=>paired?"&second="+second.value:"";
  const amounts = el("edits").querySelector("input");
  const serial = () => edited ? "&values="+edited.join(",") : "";
  function parse(raw) {
    const parts=raw.split(",");
    if (parts.length===12 && parts.every(x=>/^\d{1,8}(\.\d{1,6})?$/.test(x.trim()))) return parts.map(Number);
  }
  el("apply").onclick=()=>{
    const v=parse(amounts.value);
    if (!v) return message("Enter twelve nonnegative numbers separated by commas (up to 8 digits and 6 decimal places).");
    edited=v;
    update(language);
  };
  el("reset").onclick=()=>{edited=null; update(language);};
  amounts.onkeydown=e=>{if(e.key==="Enter") el("apply").click();};
  let group = "All examples", current, language = "Python", designShelf = location.hash!=="#recipes" && !location.hash.includes("view=recipe"), liveDesign = false, recipeView = false, download, timer;
  const all = [group,...groups];
  const designs = cards.filter(c => c.showcase);
  const studies = [
    ["surface3d","Flight delays by hour and month","NYC departures · 2013"],
    ["network","Flights from New York","Six destinations · Three airports"],
    ["calendar","A year of daily highs","Central Park · 2025"],
    ["sankey","Where electricity comes from","Global generation · 2025"],
    ["points","Earthquake depth and magnitude","USGS · 2,031 observations"],
    ["lines","The rise of solar power","Global generation · 2000–2025"],
    ["bars","How often the 7 pm flight ran late","NYC departures · 2013"],
    ["heatmap","Monthly temperature anomalies","NASA · 2000–2025"],
    ["pie","How astronomers found 6,063 planets","NASA Exoplanet Archive"],
    ["candles","The range of Treasury yields","10-year maturities · FRED"],
    ["distribution","Winter and summer in New York","Daily highs · Central Park"],
    ["treemap","Where people live","World Bank · Seven regions"]
  ].map(([id,title,detail])=>({...cards.find(c=>c.id===id),title,detail}));
  const highlights = designs.filter(c=>c.recipeCode);
  let browsing = false;
  function node(tag, text, parent) {
    const n = document.createElement(tag);
    n.textContent = text;
    parent.append(n);
    return n;
  }
  function pressed(button, state) { button.setAttribute("aria-pressed", String(state)); }
  all.forEach((name,i) => {
    const b = node("button","",el("groups"));
    b.innerHTML = `<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round"><path d="${glyphs[i]}"/></svg>`;
    node("span",name==="Real data" ? "Public datasets" : name,b);
    node("small","",b);
    b.onclick = () => { browsing=true; group=name; search.value=""; draw(); };
  });
  function draw() {
    const curated = !browsing && !search.value.trim();
    const shelf = curated ? (designShelf ? highlights : studies) : designs;
    el("catalog").hidden=!curated;
    const counts = new Map(all.map(name => [name, 0]));
    counts.set(all[0], designs.length);
    for (const c of designs) counts.set(c.group, counts.get(c.group)+1);
    if (!counts.get(group)) group = all[0];
    [...el("groups").children].forEach((b,i)=>{
      const n = counts.get(all[i]);
      b.style.display = n ? "" : "none";
      b.querySelector("small").textContent = n;
      pressed(b,!curated && all[i]===group);
    });
    const words=search.value.trim().toLowerCase().split(/\s+/);
    const matches=shelf.filter(c => (group===all[0] || c.group===group) &&
      words.every(w => [c.id,c.name,c.group,c.designTitle,c.designCaption,...c.columns].join(" ").toLowerCase().includes(w)));
    el("result").textContent=(curated ? (designShelf ? "Featured designs" : "Real data") : group)+" · "+matches.length;
    const grid=el("cards");
    grid.replaceChildren();
    grid.classList.add("designs");
    grid.classList.toggle("recipes",!designShelf);
    const spotlight=designShelf && curated;
    grid.classList.toggle("spotlight",spotlight);
    for (const c of matches) {
      const a=node("a","",grid);
      if (c.detail) {
        a.href="../live/atlas.html#card-"+c.id;
        const img=node("img","",a);
        img.src="../images/showcase/card-"+c.id+".png";
        img.alt=c.title;
        img.loading="lazy";
        const footer=node("div","",a);
        node("small",c.name+" / R + Python",footer);
        node("strong",c.title,footer);
        node("p",c.detail,footer);
        node("span","↗",footer);
        continue;
      }
      a.href="#"+c.id+"?theme="+select.value+"&lang="+language+(designShelf?"&view=design":"&view=recipe");
      a.setAttribute("aria-label","Open "+c.name);
      a.dataset.group=groups.indexOf(c.group);
      if (spotlight && c.id==="sankey") a.classList.add("lead");
      if (spotlight && ["points","surface3d"].includes(c.id)) a.classList.add("spot");
      const image=node("img","",a);
      image.alt="";
      image.loading=spotlight && (a.classList.contains("lead") || a.classList.contains("spot")) ? "eager" : "lazy";
      image.src=c.designImage;
      const footer=node("div","",a);
      node("small",designShelf ? c.group+" / "+c.name : c.group+(c.recipeCode?" / R + Python":" / Source"),footer);
      node("strong",designShelf ? c.designTitle : c.name,footer);
      node("p",designShelf ? c.designCaption : c.designTitle+" · "+c.designCaption,footer);
      node("span","↗︎",footer);
    }
    if (!matches.length) {
      const clear=node("button",designShelf ? "No matches. Show all live designs" : "No matches. Show all examples",grid);
      clear.onclick=()=>el("groups").firstChild.click();
    }
    pressed(el("art"),curated && designShelf);
    pressed(el("actual"),curated && !designShelf);
  }
  function message(text) {
    el("message").textContent=text;
    clearTimeout(timer);
    timer=setTimeout(()=>el("message").textContent="",3000);
  }
  async function copy(value) {
    try { await navigator.clipboard.writeText(value); message("Copied"); }
    catch { window.prompt("Copy this text",value); }
  }
  window.addEventListener("message",event=>{
    const frame=[...el("plots").querySelectorAll("iframe")].find(f=>f.contentWindow===event.source);
    if(frame && event.source===frame.contentWindow && event.data?.kind==="pe-height" &&
       Number.isFinite(event.data.height)) frame.style.height=Math.min(740,Math.max(150,event.data.height))+"px";
  });
  function openChart() {
    const [id,query]=location.hash.slice(1).split("?");
    const c=cards.find(x=>x.id===id);
    if (!c) {
      modal.close();
      if (id==="recipes" && designShelf) shelf(false);
      if (!id && !designShelf) shelf(true);
      return;
    }
    current=c;
    activeHash=location.hash;
    const state=new URLSearchParams(query);
    recipeView=state.get("view")==="recipe";
    liveDesign=!!c.showcase && (recipeView || state.get("view")==="design");
    const scripts=recipeView && c.recipeCode;
    modal.classList.toggle("recipe",!!scripts);
    const theme=themes.includes(state.get("theme")) ? state.get("theme") : (id==="bars"?"aurora":"nocturne");
    paired=!liveDesign && !!c.code && themes.includes(state.get("second"));
    second.value=paired ? state.get("second") : (theme==="porcelain"?"nocturne":"porcelain");
    el("pair").hidden=liveDesign || !c.code;
    pressed(el("pair"),paired);
    modal.classList.toggle("paired",paired);
    el("other").hidden=!paired;
    language=state.get("lang")==="R" ? "R" : "Python";
    const python=language==="Python";
    edited = c.values && parse(state.get("values") || "");
    el("edits").hidden=liveDesign || !c.values;
    if (c.values) amounts.value=(edited || c.values).join(", ");
    select.value=theme;
    el("heading").textContent=liveDesign ? c.designTitle : c.name;
    modal.classList.toggle("live-design",liveDesign);
    el("design-caption").hidden=!liveDesign;
    el("design-caption").textContent=liveDesign ? c.name+"  /  "+c.designCaption : "";
    el("guide").hidden=liveDesign;
    el("guide").href=c.guide;
    pressed(el("python"),python);
    pressed(el("r"),!python);
    el("picker").hidden=liveDesign || !c.code;
    el("preview-mode").hidden=!c.showcase || (liveDesign && !c.recipeCode);
    el("preview-mode").textContent=liveDesign && !recipeView ? "Open chart recipe" : "Open live design";
    el("preview-mode").onclick=()=>{
      const next=new URL(location.href);
      const args=new URLSearchParams(next.hash.split("?")[1]);
      if (liveDesign && !recipeView && c.recipeCode) args.set("view","recipe");
      else args.set("view","design");
      next.hash=id+"?"+args;
      location.hash=next.hash;
    };
    el("python").parentElement.hidden=liveDesign && !scripts;
    const url=liveDesign ? "../play/preview.html?chart=design"+id+"&theme=design" :
      c.code ? "../play/preview.html?chart="+id+"&theme="+theme+serial() :
      "../docs-site/real-world-gallery/"+(python?"html":"r-html")+"/"+id+"/index.html";
    el("full").href=url;

    function show(target, url) {
      if (el(target).firstChild?.getAttribute("src")===url) return;
      const frame=document.createElement("iframe");
      frame.title=c.name+" preview";
      frame.src=url;
      const pending=document.createElement("span");
      pending.textContent="Loading "+c.name+"…";
      frame.onload=()=>pending.remove();
      el(target).replaceChildren(frame,pending);
    }
    show("mount",liveDesign || c.code ? url : url.replace("/index.html","/embed.html"));
    if (paired) {
      const other=url.replace("theme="+theme,"theme="+second.value);
      el("otherfull").href=other;
      show("secondmount",other);
    } else el("secondmount").replaceChildren();
    el("files").replaceChildren();
    if (scripts) {
      const data=node("a","↓ "+c.recipeData,el("files"));
      data.download=c.recipeData;
      data.href="../play/"+c.recipeData;
    }
    for (const file of recipeView || (liveDesign && c.showcase==="synthetic") ? [] : c.samples) {
      const a=node("a","↓ "+file,el("files"));
      a.href="../play/"+file; a.download=file;
      if (edited) {
        const data="month,amount,plan\n"+"Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(" ").map((m,i)=>
          [m,edited[i],[44,44,50,54,60,66,70,70,64,58,54,66][i]].join(",")).join("\n");
        a.href="data:text/csv;charset=utf-8,"+encodeURIComponent(data);
      }
    }
    let code="";
    if (scripts) {
      code=scripts[language];
    } else if (liveDesign) {
      code=`# From the PlotEngine checkout, with PlotEngine installed:\npython docs-site/${c.designProgram} ${id} ${id}-design`;
    } else if (c.code) {
      code=c.code[language]+"\n\n"+(python ?
        `chart = pe.Update(chart, theme="${theme}")\npe.Export(chart, "${id}-report")` :
        `chart <- Update(chart, theme = "${theme}")\nExport(chart, "${id}-report")`);
    }
    if (!liveDesign && edited) {
      code=code.replace(python ? /("amount"\s*:\s*\[)[^\]]+/ : /(amount\s*=\s*c\()[^)]+/, (_, prefix)=>prefix+edited.join(", "));
    }
    if (paired) {
      code+=python ?
        `\n\nalternative = pe.Update(chart, theme="${second.value}")\npe.Export(alternative, "${id}-alternative")` :
        `\n\nalternative <- Update(chart, theme = "${second.value}")\nExport(alternative, "${id}-alternative")`;
    }
    const src=modal.querySelector("code");
    src.replaceChildren();
    for (const part of code.split(/("[^\"\n]*"|'[^'\n]*'|\b\d+(?:\.\d+)?\b|\b\w+(?=\())/g)) {
      const token=node("span",part,src);
      if (/^["']/.test(part)) token.className="literal";
      else if (/^\d/.test(part)) token.className="number";
      else if (/^\w+$/.test(part)) token.className="operation";
    }
    src.parentElement.hidden=!liveDesign && !c.code;
    el("copy").hidden=!liveDesign && !c.code;
    el("copy").onclick=()=>copy(code);
    if (download) URL.revokeObjectURL(download);
    const ext=python?"py":"R";
    if (liveDesign && !scripts) {
      const source=c.designSource;
      el("save").href="https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/"+source;
      el("save").removeAttribute("download");
      el("save").textContent="View PlotEngine source ↗";
    } else if(scripts || c.code) {
      download=URL.createObjectURL(new Blob([code+"\n"],{type:"text/plain"}));
      el("save").href=download;
      el("save").download=id+"."+ext;
      el("save").textContent="Save ."+ext;
    } else {
      el("save").href=c.guide;
      el("save").removeAttribute("download");
      el("save").textContent="View recipe ↗";
    }
    el("note").textContent=scripts ?
      "Save the JSON and script together. Run the script from that folder to export this design." : liveDesign ?
      (c.showcase==="observed" ? "PlotEngine design using published observations." :
       c.showcase==="sample" ? "PlotEngine design using the bundled example inputs." : "PlotEngine design using synthetic data.")+
      " Use the source link to inspect the design." : c.code ?
      "Preview built in Python. Run in "+language+" with PlotEngine installed. "+(c.samples.some(x=>x.endsWith(".geojson"))?"Save the map and CSV beside the script. ":"")+"Use a new export folder each time." :
      "Published "+language+" export. Open the full example for the dataset, source and chart recipe.";
    el("family").replaceChildren();
    const related = (liveDesign ? highlights : cards)
      .filter(x=>x!==c && (!liveDesign && c.values ? x.values : x.group===c.group))
      .sort((a,b)=>Number(!!b.values)-Number(!!a.values)).slice(0,4);
    if (related.length) node("strong",!liveDesign && c.values?"Same data":"Related",el("family"));
    related.forEach(x=>{
      node("a",x.name,el("family")).href="#"+x.id+"?theme="+theme+"&lang="+language+(liveDesign && x.showcase?(recipeView?"&view=recipe":"&view=design"):(x.values?serial():"")+pairQuery());
    });
    if(!modal.open) modal.showModal();
  }
  function update(lang) {
    history.replaceState(null,"","#"+current.id+"?theme="+select.value+"&lang="+lang+(recipeView?"&view=recipe":serial()+pairQuery()));
    openChart();
    draw();
  }
  for(const picker of [select, second]) {
    for(const mode of ["light","dark"]) {
      const group=node("optgroup","",picker);
      group.label=mode==="dark" ? "Dark" : "Light";
      for(const t of themes.filter(t=>window.example.modes[t]===mode).sort()) {
        group.append(new Option(mode+"-"+t.replace(/-(dark|light)$/,""),t));
      }
    }
  }
  select.value="nocturne";

  el("pair").onclick=()=>{paired=!paired; update(language);};
  second.onchange=()=>update(language);
  select.onchange=()=>update(language);
  el("python").onclick=()=>update("Python");
  el("r").onclick=()=>update("R");
  el("share").onclick=()=>copy(location.href);
  el("close").onclick=()=>modal.close();
  modal.onclose=()=>{
    if (modal.open) return;
    el("mount").replaceChildren();
    el("secondmount").replaceChildren();
    if (current && location.hash===activeHash)
      history.replaceState(null,"",location.pathname+location.search+(designShelf?"":"#recipes"));
    draw();
  };
  el("appearance").onclick=()=>{
    const light=root.classList.toggle("light");
    el("appearance").textContent=light?"◐ Dark":"☼ Light";
  };
  function shelf(live) {
    designShelf=live;
    browsing=false;
    group=all[0];
    history.replaceState(null,"",location.pathname+location.search+(live?"":"#recipes"));
    draw();
  }
  el("catalog").onclick=()=>{el("groups").firstChild.click();root.scrollIntoView();};
  el("art").onclick=()=>shelf(true);
  el("actual").onclick=()=>shelf(false);
  search.oninput=draw;
  window.addEventListener("keydown",e=>{
    if(e.key==="/" && !modal.open && e.target!==search){e.preventDefault();search.focus();}
  });
  window.addEventListener("hashchange",openChart);
  draw();
  openChart();
  root.classList.add("ready");
})();
