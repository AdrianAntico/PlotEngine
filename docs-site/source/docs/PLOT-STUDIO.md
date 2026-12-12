# Plot Studio

Plot Studio is a local visual chart editor powered by the installed Python PlotEngine package. It uses the same native chart constructors, typed settings, interactive renderer, and editable archives as ordinary PlotEngine code.

![The standalone Plot Studio showing a native lines chart and its data mappings](../../../man/figures/plot-studio-desktop.png)

## Launch on Windows and other Python hosts

Plot Studio is included in the Python package. From an environment with PlotEngine installed, launch the editor with:

```sh
python -m plotengine.studio
```

For a source install, run `python -m pip install ./python` from the PlotEngine checkout. Use `python -m pip install "./python[slides]"` if you need PowerPoint export.

The launcher opens one browser page and serves it on loopback. For a terminal or a container, run `python -m plotengine.studio --no-browser` and open the printed URL. R and Shiny are optional for other PlotEngine workflows. Studio itself needs Python, Polars, and a current browser. Running with the same local port and browser profile makes **Save** available across launches. **Download chart** produces an ordinary native archive you can take to another machine, and **Open chart** reopens it.

## Create and edit

1. Open **Data & mapping** and select a family. Expand **Prepared JSON data** to paste a table or open a JSON file. JSON may describe columns or records. Each field keeps the meaning supplied by the table.
2. Map the relevant columns and choose **Create chart**. Lines, Areas, Bars, and Points support a second Y series and grouping where the native constructor allows it. Heatmap supports an explicit color scale, Candles uses supplied OHLC, and Forest uses supplied estimates and interval bounds.
3. In **Appearance**, choose one of PlotEngine's built-in themes or change the title, legend, labels, font, axes, or series color. The advanced section includes a labeled Y reference line on Cartesian charts. Apply edits explicitly. Undo and redo operate on admitted chart revisions.
4. Open **Python source** to copy the generated Polars and PlotEngine program. Change the literal table, family, mappings, or typed settings and select **Build from Python**. The browser parses this supported subset and calls the same installed constructors. Run broader Python workflows in your own interpreter and open their native chart archives in Studio.
5. Save the native chart, or export interactive HTML or an editable PowerPoint slide where supported by [PlotEngine's native slide exporter](SLIDES.md).

Studio retains supplied values. Smooth and stack controls invoke owner presentation settings. Studio derives no observations or statistics. The default example is illustrative prepared data.

[See the 390 px layout](../../../man/figures/plot-studio-narrow.png).

## Browser host contract

The standalone launcher and an embedding host can use the same editor module. A Python host instantiates `plotengine.studio.StudioSession` per editor, exposes its `execute(command)` through an authenticated transport, and supplies a dataset resolver when needed. A resolver receives a host dataset reference and returns its exact prepared Polars DataFrame. It should enforce that caller's dataset permissions. The optional `allow(type, active_artifact_id, command)` callback can refuse any command, including creation of a new artifact ID. The host owns durable persistence and supplies its revision tokens.

Load the scripts from public `plotengine.Assets(...)` in their returned order. Serve the installed `plotengine.studio` resource `host.js` as a JavaScript module. To embed the complete editor, put the controls from the installed HTML in a container with class `plot-studio-app`, load `studio.css`, and call `mountPlotStudio(container, {send, onSaveRequest, loadSaved, sample: false})` from `editor.js`. Use one complete control surface per document. The lower-level chart adapter can mount into multiple distinct containers. The adapter itself is independent of the standalone file picker and storage.

```js
import {attachPlotHost} from "./host.js";

const editor = attachPlotHost(document.querySelector("#chart"), {
  send: command => callAuthenticatedHost(command),
  onChange: (result, operation) => showRevision(result.artifactId, result.revision, operation),
  onSaveRequest: ({artifactId, hostRevision, archive}) =>
    storeNativeArchiveIfCurrent(artifactId, hostRevision, archive)
});

const opened = await editor.execute({
  type: "open", newArtifactId: artifact.id, hostRevision: artifact.revision,
  archive: artifact.base64NativeArchive
});
if (opened.ok) {
  await editor.execute({
    type: "render", artifactId: opened.artifactId, expectedRevision: opened.revision
  });
}
```

| Command | Behavior |
| --- | --- |
| `catalog` | Lists the visual family mappings and native theme names |
| `create`, `validate` | Accept `family`, `mapping`, optional `settings` and `appearance`, and exactly one of `datasetRef`, `dataText` or `data`. Validate can also accept the archive |
| `open` | Accepts `archive`, the base64 of the native PlotEngine file |
| `state` | Returns the admitted family, retained series and table descriptions, editor and host revisions, source when available, and undo/redo availability |
| `edit` | Accepts one typed `appearance` edit, one replacement table through native Update, or a supported `source` program |
| `snapshot` | Returns the native archive plus revision metadata |
| `render` | Mounts PlotEngine's public mount record in the supplied browser container |
| `undo`, `redo` | Restore an admitted native chart and advance its editor revision |
| `save` | Requests persistence of the native archive using the current host revision |
| `export` | Uses native HTML or PowerPoint export and returns the resulting files |
| `destroy` | Disposes the native render and releases the editing session |

Create and open take `newArtifactId` and `hostRevision`. Replacing a document and all commands that target its revision take the current `artifactId` and `expectedRevision`. Responses are structured as `{ok: true, ...}` or `{ok: false, code, message}`. Model admission and browser paint are separate. The render response means the mount call completed. Use the existing native renderer events when a host needs paint evidence.

On save the host should store only when its prior revision matches the supplied `hostRevision`. Return `{ok: true, hostRevision: nextRevision}` after storage succeeds, or `{ok: false, message}` to refuse. The JavaScript adapter forwards the acknowledgment using the Python session's save ticket. A canceled or refused save leaves the previous saved revision intact.

Use a direct Polars resolver or raw `dataText` when preserving values that cannot round-trip through a JavaScript object. JavaScript's built-in JSON serializer does not retain signed zero and cannot represent every 64-bit integer. The native archive is transferred as opaque bytes.

## Supported boundaries

- The visual builder covers seven families. Other single native chart archives can be opened and rendered with the installed runtime. Admitted edits depend on their native PlotEngine capabilities. Interactive camera, hover, zoom, and legend state are browser state.
- Studio holds one chart. PlotEngine's composition, frames, layers, geographic registries and full parameter catalog remain available in its Python API. Studio does not expose visual editors for all of them.
- Visual edits remount the chart preview. Undo/redo is bounded to the last 12 edits and belongs to the current session. Native archives keep chart state and data. Studio-generated source is available for supported literal-table sessions and can be copied before closing. An opened archive does not acquire fabricated Python source.
- Native HTML and editable PowerPoint support depend on PlotEngine's existing export limits. PowerPoint requires the slides extra.
- The standalone HTTP service binds to loopback and uses an unguessable capability URL. Keep that URL in the local browser. Embedded deployments supply their own authenticated access and permission policy.
