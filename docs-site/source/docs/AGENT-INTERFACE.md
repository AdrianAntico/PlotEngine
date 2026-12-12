# Agent interface

PlotEngine's agent interface is the exported public API plus `Discover` and `dev/fixtures/guidance/tasks.md`.

`Discover()` is a small structured index: families, operations, and themes. `Discover("Lines")` returns parameter names, required names, data roles, and one example. It does not return docstrings, a second renderer, or a catalog of every native field.

Typed `*Params` values are the configuration surface. `Update`, `Display`, `Save`, `Open`, `Export`, `Assets`, `Mount`, `CaptureSize`, `AddToDocument`, and `SavePDF` are the edit, composition, host-page, persistence, Word, and PDF operations. Errors name the conflict and the correction.

No MCP server is included. A tool transport would mirror these same calls and add a second schema to maintain. An independent evaluation of ten representative tasks, graded from the produced artifacts, passed all thirty runs: the public API alone, the API with the README, and the API with this skill. Recorded tool calls were 223 with no extra instructions (mean 22.3), 140 with the README (mean 14.0), and 274 with the skill (mean 27.4). The harness did not report token counts. The task text named the operations, each condition was a prompt boundary rather than a sandbox, and one model family was used. Every condition produced a correct artifact, and the README condition used the fewest calls, so the interface stays the exported API, `Discover`, and the skill.
