# Model-switch rendering

The installed R and Python bike reports were published by ReportIntelligence f0694f6238551125f9030def6a9dba183d71eaa2 on the same machine. The control used PlotEngine 7d5fcde04d4210fcc42eef1750dbe548dab4c7df. Each host and build performed 18 alternating model switches in three fresh offline Chrome processes. Each switch checked the selected prediction and retained the reader's 15?75% zoom.

| Synchronous median | R before | R after | Python before | Python after |
|---|---:|---:|---:|---:|
| Native setOption calls per switch | 2 | 1 | 2 | 1 |
| PlotEngine.update (ms) | 15.9 | 8.6 | 13.2 | 7.9 |
| Complete model-click handler (ms) | 17.2 | 9.9 | 14.6 | 9.3 |
| PlotEngine.state (ms) | 0.5 | 0.5 | 0.5 | 0.5 |

The previous update applied the model and then applied the tooltip in a second native draw. Compatible ordinary updates now include the normalized tooltip in the first call. Media tooltip overrides retain the separate pass. Browser regression checks compared native classes, confine, transition duration, rich-text mode, custom formatter and media overrides against the control. These timings exclude waiting for a display frame and cold initialization.

Run `python measure.py BEFORE AFTER` from outside the checkout. Each argument is the directory of a matched installed bike-report export containing bike-1-r.html, bike-1-python.html and bike-1.json. Requires Chrome and Python Playwright. See [individual measurements](model-switch-runs.json).
