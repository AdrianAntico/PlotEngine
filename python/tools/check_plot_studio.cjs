const assert = require("node:assert/strict");
const {spawn} = require("node:child_process");
const {once} = require("node:events");
const {mkdir} = require("node:fs/promises");
const {join} = require("node:path");
const {chromium} = require(process.env.PLOT_STUDIO_PLAYWRIGHT || "playwright");

async function main() {
  const output = process.argv[2];
  if (!output) throw Error("Use node python/tools/check_plot_studio.cjs EVIDENCE_FOLDER");
  await mkdir(output, {recursive: true});
  const child = spawn(process.env.PLOT_STUDIO_PYTHON || "python",
    ["-m", "plotengine.studio", "--no-browser", "--port", "0"], {windowsHide: true});
  let browser;
  try {
    const [message] = await Promise.race([
      once(child.stdout, "data"),
      once(child, "exit").then(([code]) => { throw Error("Plot Studio exited " + code); }),
    ]);
    const url = message.toString().trim();
    browser = await chromium.launch({headless: true, channel: process.env.PLOT_STUDIO_CHROME || undefined,
      args: ["--disable-gpu", "--renderer-process-limit=2"], timeout: 12000});
    const page = await browser.newPage({viewport: {width: 1360, height: 935}, acceptDownloads: true});
    page.setDefaultTimeout(9000);
    page.on("dialog", dialog => dialog.accept());
    const errors = [];
    page.on("pageerror", error => errors.push(error.message));
    const status = async text => {
      await page.waitForFunction(value => {
        const status = document.querySelector("#status");
        return status.textContent.includes(value) || status.dataset.error === "true";
      }, text);
      assert.match(await page.locator("#status").textContent(), new RegExp(text));
    };
    const painted = () => page.waitForFunction(() => {
      const el = document.querySelector("#plot .plotengine");
      return Boolean(el?.querySelector("canvas, svg") && window.PlotEngine.getChart(el));
    });
    await page.goto(url);
    await status("Sample chart ready");
    await painted();
    assert.equal(await page.evaluate(() => PlotEngine.getChart(document.querySelector("#plot .plotengine")).getOption().series.length), 2);
    const cursor = await page.evaluate(() => {
      const el = document.querySelector("#plot .plotengine");
      const chart = PlotEngine.getChart(el);
      const [x, y] = chart.convertToPixel({seriesIndex: 0}, ["Apr", 157]);
      const frame = el.getBoundingClientRect();
      return {x: frame.left + x, y: frame.top + y};
    });
    await page.mouse.move(cursor.x, cursor.y);
    await page.waitForFunction(() => Array.from(document.querySelectorAll("#plot div"))
      .some(node => node.textContent.includes("157") && getComputedStyle(node).opacity === "1"
        && node.getBoundingClientRect().width > 0 && !node.querySelector("canvas")));
    await page.mouse.move(0, 0);
    await page.screenshot({path: join(output, "desktop.png")});

    await page.getByLabel("Chart title", {exact: true}).fill("Capacity study");
    await page.locator("#theme").selectOption("studio");
    await page.getByRole("button", {name: "Apply appearance"}).click();
    await status("Appearance applied");
    await painted();
    assert.equal(await page.locator("#chart-title").textContent(), "Capacity study");
    await page.getByRole("button", {name: "Undo", exact: true}).click();
    await status("Edit undone");
    assert.equal(await page.locator("#chart-title").textContent(), "Demand and available capacity");
    await page.getByRole("button", {name: "Redo", exact: true}).click();
    await status("Edit redone");
    await page.getByText("Python source", {exact: true}).click();
    const source = page.getByLabel("Python program");
    await source.fill((await source.inputValue()).replace("Capacity study", "Capacity review"));
    await page.getByRole("button", {name: "Build from Python"}).click();
    await status("rebuilt from the Python");
    assert.equal(await page.locator("#chart-title").textContent(), "Capacity review");
    await page.getByRole("button", {name: "Save", exact: true}).click();
    await status("Saved to this browser");
    assert.equal(await page.locator("#save-state").textContent(), "Saved");
    const saved = page.waitForEvent("download");
    await page.getByRole("button", {name: "Download chart"}).click();
    await (await saved).saveAs(join(output, "capacity.plotengine"));
    await page.locator("#open-file").setInputFiles(join(output, "capacity.plotengine"));
    await status("Native chart opened");
    assert.equal(await page.locator("#chart-title").textContent(), "Capacity review");
    await painted();
    await page.getByText("Export", {exact: true}).click();
    const exported = page.waitForEvent("download");
    await page.getByRole("button", {name: "Interactive HTML"}).click();
    await (await exported).saveAs(join(output, "capacity.html"));

    await page.getByText("Export", {exact: true}).click();
    await page.getByText("Python source", {exact: true}).click();
    await page.setViewportSize({width: 390, height: 840});
    await painted();
    const narrow = await page.evaluate(() => ({
      viewport: innerWidth, page: document.documentElement.scrollWidth,
      chart: document.querySelector("#plot .plotengine").getBoundingClientRect().width
    }));
    assert.ok(narrow.chart > 200 && narrow.page === narrow.viewport, JSON.stringify(narrow));
    await page.evaluate(() => window.scrollTo(0, 0));
    await page.screenshot({path: join(output, "narrow.png")});

    await page.locator("#family").selectOption("Forest");
    await page.getByText("Prepared JSON data", {exact: true}).click();
    await page.locator("#data").fill('{"label":["North","South"],"estimate":[3,5],"lower":[2,3],"upper":[4,6]}');
    await page.locator("#data").blur();
    await page.locator('input[name="reference"]').fill("0");
    await page.getByRole("button", {name: "Create chart"}).click();
    await status("Chart created");
    await painted();
    assert.match(await page.locator("#family-label").textContent(), /forest/i);

    // Exercise an independent embedded mount in a host-owned element using the
    // public adapter and native runtime already supplied by the installed app.
    const embedded = await page.evaluate(async () => {
      const {attachPlotHost} = await import("/host.js");
      const send = async command => (await fetch(location.pathname, {
        method: "POST", headers: {"Content-Type": "application/json"}, body: JSON.stringify(command),
      })).json();
      const old = await send({type: "state"});
      const off = document.createElement("div");
      off.style.width = "350px";
      document.body.append(off);
      const events = [];
      const host = attachPlotHost(off, {send, onChange: (r, kind) => events.push([r.artifactId, kind]),
        onSaveRequest: snapshot => {
          localStorage.setItem("embedded-chart", snapshot.archive);
          return {ok: true, hostRevision: "v2"};
        }});
      const start = await host.execute({type: "create", artifactId: old.artifactId, expectedRevision: old.revision,
        newArtifactId: "embedded", hostRevision: "v1", family: "Heatmap",
        dataText: '{"x":["Jan","Feb"],"y":["North","North"],"z":[-0.0,1.0000000000000002]}',
        mapping: {x: "x", y: "y", value: "z"}, settings: {domain: [-1, 2]}});
      if (!start.ok) throw Error(start.message);
      const guard = {artifactId: start.artifactId, expectedRevision: start.revision};
      const render = await host.execute({type: "render", ...guard});
      const save = await host.execute({type: "save", hostRevision: "v1", ...guard});
      const opened = await host.execute({type: "open", ...guard, archive: localStorage.getItem("embedded-chart"),
        hostRevision: save.hostRevision, newArtifactId: start.artifactId});
      const conflict = await host.execute({type: "undo", ...guard});
      const hasCanvas = Boolean(off.querySelector("canvas, svg"));
      const ended = await host.destroy();
      return {rendered: render.ok, saved: save.ok, reopened: opened.ok, conflict: conflict.code, events,
        hasCanvas, emptied: !off.children.length, destroyed: ended.ok};
    });
    assert.ok(embedded.rendered && embedded.saved && embedded.reopened && embedded.hasCanvas
      && embedded.emptied && embedded.destroyed, JSON.stringify(embedded));
    assert.equal(embedded.conflict, "stale_revision");
    assert.deepEqual(errors, []);
    console.log(JSON.stringify({narrow, embedded, screenshots: ["desktop.png", "narrow.png"]}, null, 2));
  } finally {
    if (browser) await browser.close();
    child.kill();
  }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
