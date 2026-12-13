"""Host-facing command session. Native archives remain the document format."""

import base64
from pathlib import Path
from tempfile import TemporaryDirectory
from threading import RLock
from uuid import uuid4
from zipfile import BadZipFile, ZipFile

import plotengine as pe
import polars as pl
from plotengine.core import Chart
from plotengine.slides import SlidesError

from .authoring import Entry, ROLES, StudioError, build, decode_data, frame, from_source, obj, update

MAX_BYTES = 32 * 1024 * 1024


def archive(chart):
    with TemporaryDirectory(prefix="plot-studio-") as folder:
        path = Path(folder) / "chart.plotengine"
        pe.Save(chart, path)
        return encode_file(path)


def encode_file(path):
    if path.stat().st_size > MAX_BYTES:
        raise StudioError("Native output exceeds the Studio transfer limit.", "too_large")
    return base64.b64encode(path.read_bytes()).decode("ascii")


def open_archive(value):
    if not isinstance(value, str) or len(value) > ((MAX_BYTES + 2) // 3) * 4:
        raise StudioError("Supply a bounded native chart archive.", "invalid_archive")
    with TemporaryDirectory(prefix="plot-studio-") as folder:
        path = Path(folder) / "chart.plotengine"
        path.write_bytes(base64.b64decode(value, validate=True))
        with ZipFile(path) as packed:
            entries = packed.infolist()
            if len(entries) != 1 or entries[0].filename != "visualization.json" or entries[0].file_size > MAX_BYTES:
                raise StudioError("Expected one native chart archive.", "invalid_archive")
        return pe.Open(path)


def identity(value, label):
    if not isinstance(value, str) or not value.strip() or len(value) > 512:
        raise StudioError(f"Provide a nonempty {label}.")
    return value


class StudioSession:
    """Isolated chart authoring. A host provides dataset resolution and permissions."""

    def __init__(self, *, datasets=None, allow=None):
        self._datasets = datasets
        self._allow = allow
        self._lock = RLock()
        self._entry = None
        self._undo, self._redo = [], []
        self._revision = 0
        self._artifact = self._host_revision = self._saved = self._pending = None
        self._closed = False

    def execute(self, command):
        """Execute one command and return a structured success or refusal."""
        with self._lock:
            try:
                return {"ok": True, **self._execute(obj(command, "Command"))}
            except (StudioError, SlidesError) as error:
                return {"ok": False, "code": error.code, "message": str(error)}
            except (ValueError, TypeError, SyntaxError, KeyError, OverflowError, RuntimeError,
                    BadZipFile, OSError, pl.exceptions.PolarsError) as error:
                return {"ok": False, "code": "plotengine_refused", "message": str(error)}

    def _state(self, summary=False):
        result = dict(artifactId=self._artifact, hostRevision=self._host_revision,
                      revision=self._revision, savedRevision=self._saved,
                      undo=bool(self._undo), redo=bool(self._redo))
        if summary:
            entry = self._entry
            info = entry.chart.inspect()
            result["summary"] = {k: info[k] for k in ("family", "series", "datasets", "design", "frames")}
            option = pe.PlotOption(entry.chart)
            title = option.get("title", {})
            if isinstance(title, list):
                title = title[0] if title else {}
            result["summary"]["title"] = title.get("text") if isinstance(title, dict) else None
            result.update(source=entry.source, datasetRef=entry.dataset_ref)
        return result

    def _guard(self, command):
        revision = command.get("expectedRevision")
        if command.get("artifactId") != self._artifact or type(revision) is not int or revision != self._revision:
            raise StudioError("The current artifact or editor revision changed.", "stale_revision")

    def _data(self, command):
        choices = [key for key in ("dataText", "data", "datasetRef") if key in command]
        if len(choices) != 1:
            raise StudioError("Choose one prepared table or host dataset reference.")
        kind = choices[0]
        if kind == "datasetRef":
            ref = identity(command[kind], "dataset reference")
            if self._datasets is None:
                raise StudioError("The host has no dataset resolver.", "dataset_unavailable")
            return frame(self._datasets(ref)), ref
        value = command[kind]
        if kind == "dataText":
            if not isinstance(value, str) or len(value) > MAX_BYTES:
                raise StudioError("Prepared JSON exceeds the Studio input limit.")
            value = decode_data(value)
        return frame(value), None

    def _build(self, command):
        data, ref = self._data(command)
        return build(command.get("family"), data, command.get("mapping", {}),
                     command.get("settings", {}), command.get("appearance", {}), ref)

    def _open(self, command, kind):
        if self._entry is not None:
            self._guard(command)
        if self._pending is not None:
            raise StudioError("Wait for the current save acknowledgment.", "save_pending")
        artifact = identity(command.get("newArtifactId"), "artifact ID")
        version = identity(command.get("hostRevision"), "host revision")
        entry = Entry(open_archive(command.get("archive"))) if kind == "open" else self._build(command)
        if not isinstance(entry.chart, Chart):
            raise StudioError("This editor accepts one native chart.", "unsupported_document")
        self._artifact, self._host_revision = artifact, version
        self._entry = entry
        self._undo.clear()
        self._redo.clear()
        self._revision += 1
        self._saved = self._revision if kind == "open" else None
        return self._state(True)

    def _edit(self, command):
        choices = [key for key in ("source", "appearance", "dataText", "data", "datasetRef") if key in command]
        if len(choices) != 1:
            raise StudioError("Submit one source, presentation, or prepared data edit.")
        kind = choices[0]
        if kind == "source":
            entry = from_source(command[kind])
        elif kind == "appearance":
            entry = update(self._entry, command[kind])
        else:
            data, ref = self._data(command)
            entry = Entry(pe.Update(self._entry.chart, data=data), dataset_ref=ref)
        self._undo.append(self._entry)
        if len(self._undo) > 12:
            self._undo.pop(0)
        self._redo.clear()
        self._entry = entry
        self._revision += 1
        return self._state(True)

    def _execute(self, command):
        kind = command.get("type")
        if self._closed:
            raise StudioError("This plot session was destroyed.", "disposed")
        if self._allow is not None and not self._allow(kind, self._artifact, command):
            raise StudioError("The host refused this operation.", "forbidden")
        if kind == "catalog":
            themes = pe.Discover()["themes"]
            return {"families": ROLES, "themes": themes,
                    "modes": {k: pe.Theme(k).inspect()["settings"]["mode"] for k in themes}}
        if kind == "validate":
            entry = Entry(open_archive(command["archive"])) if "archive" in command else self._build(command)
            return {"family": entry.chart.inspect()["family"]}
        if kind in ("create", "open"):
            return self._open(command, kind)
        if kind == "destroy":
            self._entry = self._pending = None
            self._undo.clear()
            self._redo.clear()
            self._closed = True
            return {}
        if self._entry is None:
            raise StudioError("Create or open a chart first.", "no_document")
        if kind == "state":
            return self._state(True)
        if kind == "ackSave":
            return self._ack(command)
        self._guard(command)
        if kind == "render":
            return self._state() | {"mount": pe.Mount(self._entry.chart)["json"]}
        if kind == "snapshot":
            return self._snapshot()
        if kind == "edit":
            return self._edit(command)
        if kind in ("undo", "redo"):
            take, keep = (self._undo, self._redo) if kind == "undo" else (self._redo, self._undo)
            if not take:
                raise StudioError("No edit is available in that direction.", "no_history")
            keep.append(self._entry)
            self._entry = take.pop()
            self._revision += 1
            return self._state(True)
        if kind == "save":
            if command.get("hostRevision") != self._host_revision:
                raise StudioError("The stored artifact revision changed.", "stale_host_revision")
            if self._pending is not None:
                raise StudioError("A save is already pending.", "save_pending")
            snapshot = self._snapshot()
            ticket = uuid4().hex
            self._pending = ticket, self._revision
            return snapshot | {"ticket": ticket}
        if kind == "export":
            format_ = command.get("format")
            if format_ not in ("html", "pptx"):
                raise StudioError("Choose HTML or PowerPoint.", "unsupported_export")
            with TemporaryDirectory(prefix="plot-studio-export-") as folder:
                path = Path(folder)
                pe.Export(self._entry.chart, path / ("chart." + format_), format=format_)
                return {"files": [{"name": file.name, "bytes": encode_file(file)}
                                  for file in sorted(path.iterdir()) if file.is_file()]}
        raise StudioError("Unknown Plot Studio command.")

    def _snapshot(self):
        return self._state() | {"archive": archive(self._entry.chart)}

    def _ack(self, command):
        if command.get("artifactId") != self._artifact or self._pending is None or command.get("ticket") != self._pending[0]:
            raise StudioError("This acknowledgment does not match the pending save.", "invalid_ack")
        if command.get("accepted") is not True:
            self._pending = None
            raise StudioError("The host did not accept this save.", "save_refused")
        self._host_revision = identity(command.get("hostRevision"), "next host revision")
        self._saved = self._pending[1]
        self._pending = None
        return self._state()
