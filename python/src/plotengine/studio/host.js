const refused = (code, message) => ({ok: false, code, message});
const changes = new Set(["create", "open", "edit", "undo", "redo"]);

/**
 * Connect one editor container to a host-owned StudioSession transport.
 * Storage callbacks receive the untouched native archive and a CAS token.
 */
export function attachPlotHost(root, {send, onChange, onSaveRequest} = {}) {
  if (typeof send !== "function") throw new TypeError("A Plot Studio command transport is required.");
  let disposed = false, tail = Promise.resolve();
  const suffix = crypto.randomUUID();
  // PlotEngine observes physical removal and disposes the native widgets.
  const clear = () => root.replaceChildren();
  function paint(raw) {
    const record = JSON.parse(raw);
    const mount = globalThis.VIPython;
    if (record.contract !== "plotengine.mount" || !mount) throw Error("Load the installed PlotEngine runtime first.");
    const template = document.createElement("template");
    template.innerHTML = record.markup;
    const bindings = record.charts.map((chart, index) => {
      const element = template.content.getElementById(chart.id);
      if (!element) throw Error("Native chart mount element is missing.");
      element.id = "plot-studio-" + suffix + "-" + index;
      return [element, chart.value];
    });
    clear();
    root.append(template.content);
    mount.install(root);
    for (const [element, value] of bindings) {
      mount.mount(element, mount.revive(value, value.evals));
    }
  }

  async function execute(command) {
    if (disposed) return refused("disposed", "This chart editor is closed.");
    if (command.type === "save" && !onSaveRequest)
      return refused("save_unavailable", "The host has no persistence handler.");
    const result = await send(command);
    if (!result.ok) return result;
    if (command.type === "destroy") {
      clear();
      disposed = true;
    }
    if (command.type === "render") {
      try { paint(result.mount); }
      catch (error) { return refused("mount_failed", error.message); }
    }
    if (changes.has(command.type)) onChange?.(result, command.type);
    if (command.type === "save") {
      const {ticket, archive, artifactId, hostRevision, revision} = result;
      let response;
      try { response = await onSaveRequest({archive, artifactId, hostRevision, revision}); }
      catch (error) { response = {ok: false, message: error.message}; }
      const accepted = response?.ok === true && typeof response.hostRevision === "string" &&
        response.hostRevision.trim().length > 0 && response.hostRevision.length <= 512;
      const receipt = await send({type: "ackSave", ticket, artifactId, accepted, hostRevision: response?.hostRevision});
      return accepted ? receipt : refused("save_refused", response?.message ?? "The host refused the save.");
    }
    return result;
  }

  return {
    execute(command) {
      const result = tail.then(() => execute(command)).catch(error => refused("transport_error", error.message));
      tail = result;
      return result;
    },
    destroy() { return this.execute({type: "destroy"}); }
  };
}
