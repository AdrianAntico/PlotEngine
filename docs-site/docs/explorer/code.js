// Static pages and editable gallery programs use the same TextEngine renderer.
function renderPlotCode(source, language) {
  const spec = TextEngineRuntime.parseJSON(plotCodeSpecs[language]);
  spec.content.content[0].content[0].text = source;
  const host = document.createElement("div");
  const component = TextEngineRuntime.mount(host, spec);
  try {
    const block = host.querySelector("pre code").cloneNode(true);
    if (block.textContent !== source) throw new Error("TextEngine changed the program text");
    // ProseMirror adds an editing caret after a final newline.
    block.querySelector("br.ProseMirror-trailingBreak")?.remove();
    block.dataset.renderer = "TextEngine";
    return block;
  } finally {
    component.Destroy();
  }
}
