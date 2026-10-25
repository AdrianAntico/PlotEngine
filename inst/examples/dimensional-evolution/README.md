# One lifecycle across supplied 2D and 3D states

Run `source(system.file("examples/dimensional-evolution.R",package="VisualizationIntelligence"))` or pass a new export directory to Rscript. An ordinary R frame builder returns a retained 2D scatter or native 3D scatter from the supplied frame, through the existing player/update lifecycle. No new camera, player, model or estimator is introduced.

Actual Chromium checks: native Next control switches to WebGL with non-background pixel samples; exact nextafter and signed-zero coordinates survive; 24 alternating 2D/3D updates reuse one chart ID with bounded canvas count. The engine retains one GL canvas after first use, including while 2D is visible. This does not establish JS/GPU-memory plateau or broad GL interaction/accessibility acceptance. Screenshot and browser receipt accompany this example.

Current renderer policy bundles local echarts-gl2.1.0 for every widget, preserving ECharts6.1.0. Ordinary 2D widgets pay that size/parse cost; conditional/lazy loading remains explicit owner work. This policy supersedes the historical no-GL asset assertions without removing scientific transmission/callback guarantees.
