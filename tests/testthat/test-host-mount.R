dbl_hex <- function(x) {
  x <- as.numeric(x)
  con <- rawConnection(raw(0), "wb")
  on.exit(close(con), add = TRUE)
  writeBin(x, con, endian = "little")
  paste(sprintf("%02x", as.integer(rawConnectionValue(con))), collapse = "")
}

test_that("Discover lists the host-page operations", {
  index <- Discover()
  expect_true(all(c("Assets", "Mount") %in% index$operations))
  expect_true(all(c("Assets", "Mount") %in% getNamespaceExports("PlotEngine")))
  expect_identical(names(formals(Assets)), c("path", "overwrite"))
  expect_identical(names(formals(Mount)), c("chart", "options_only"))
})

test_that("Assets copies the runtime and refuses a different existing file", {
  root <- tempfile("pe-assets-")
  receipt <- Assets(root)
  sources <- Assets()
  expect_identical(sources$scripts,receipt$scripts)
  expect_identical(unname(tools::md5sum(sources$sources)),unname(tools::md5sum(file.path(root,receipt$files))))
  expect_true(all(file.exists(file.path(root, receipt$scripts))))
  expect_true(file.exists(file.path(root, "r-mount.js")))
  expect_true(file.exists(file.path(root, "plotengine.js")))
  expect_true(file.exists(file.path(root, "echarts-gl.min.js")))
  text <- paste(readLines(file.path(root, "r-mount.js"), warn = FALSE), collapse = "\n")
  expect_match(text, "root.VIR=", fixed = TRUE)
  expect_match(text, "vi.mount(el,x)", fixed = TRUE)
  expect_false(grepl("HTMLWidgets.widget", text, fixed = TRUE))
  resize <- paste(readLines(file.path(root, "vi-resize.js"), warn = FALSE), collapse = "\n")
  expect_true(regexpr("frameRequested(el)", resize, fixed = TRUE) < regexpr("if(hostOwned(el))", resize, fixed = TRUE))
  again <- Assets(root)
  expect_identical(again$scripts, receipt$scripts)
  writeLines("changed", file.path(root, "r-mount.js"))
  expect_error(Assets(root), "existing file differs")
  expect_error(Assets(file.path(root, "r-mount.js")), "path is a file")
})

test_that("Mount keeps supplied values, tools, and the resize frame without copying the table", {
  skip_if_not_installed("data.table")
  d <- data.table::data.table(
    month = c("Jan", "Feb", "Mar"),
    amount = c(1 + 2^-52, -0, .Machine$double.xmax)
  )
  addr <- data.table::address(d)
  chart <- Lines(d, x = "month", y = "amount", TitleParams = TitleParams(text = 'Say "hello" <b>'))
  prepared <- chart$prepared$data
  prepared_addr <- if (data.table::is.data.table(prepared)) data.table::address(prepared) else NA_character_
  record <- Mount(chart)
  expect_identical(Mount(chart, options_only=TRUE), lapply(record$charts, function(leaf) leaf$value$option))
  expect_s3_class(record, "vi_mount")
  expect_identical(record$contract, "plotengine.mount")
  expect_identical(data.table::address(d), addr)
  if (!is.na(prepared_addr)) expect_identical(data.table::address(chart$prepared$data), prepared_addr)
  expect_match(record$markup, 'data-vi-resize="frame"', fixed = TRUE)
  expect_match(record$markup, "vi-mount-0", fixed = TRUE)
  expect_match(record$markup, "&quot;hello&quot;", fixed = TRUE)
  expect_match(record$markup, "&lt;b&gt;", fixed = TRUE)
  expect_false(grepl("htmlwidgets", record$markup, fixed = TRUE))
  expect_false(grepl("<iframe", record$markup, fixed = TRUE))
  expect_match(record$json, "1.0000000000000002", fixed = TRUE)
  expect_match(record$json, "toolbox", fixed = TRUE)
  expect_match(record$json, "dataZoom", fixed = TRUE)
  expect_match(record$json, "Say \\\"hello\\\"", fixed = TRUE)
  parsed <- jsonlite::fromJSON(record$json, simplifyVector = FALSE)
  expect_identical(parsed$charts[[1]]$id, "vi-mount-0")
  expect_false(grepl("htmlwidgets.js", record$json, fixed = TRUE))
  node <- Sys.which("node")
  expect_true(nzchar(node))
  script <- tempfile(fileext = ".js")
  payload <- tempfile(fileext = ".json")
  writeLines(record$json, payload, useBytes = TRUE)
  writeLines(c(
    "const fs=require('fs');",
    "const payload=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));",
    "const dataset=payload.charts[0].value.option.dataset;",
    "const source=(Array.isArray(dataset)?dataset[0]:dataset).source;",
    "const values=Array.isArray(source)?source.map(row=>row.amount):source.amount;",
    "function hex(n){if(n===null)return 'null';const buf=new ArrayBuffer(8);new Float64Array(buf)[0]=n;const text=Buffer.from(buf).toString('hex');return Object.is(n,-0)?'neg0:'+text:text;}",
    "process.stdout.write(values.map(hex).join(','));"
  ), script)
  out <- system2(node, c(script, payload), stdout = TRUE, stderr = TRUE)
  status <- attr(out, "status")
  expect_identical(if (is.null(status)) 0L else status, 0L, info = paste(out, collapse = "\n"))
  expect_identical(paste(out, collapse = ""), paste(vapply(d$amount, function(value) {
    text <- dbl_hex(value)
    if (identical(value, -0) || identical(text, dbl_hex(-0))) paste0("neg0:", dbl_hex(value)) else text
  }, ""), collapse = ","))
  edited <- Update(chart, TitleParams = TitleParams(text = "Edited"))
  updated <- Mount(edited)
  expect_identical(data.table::address(d), addr)
  expect_match(updated$json, "Edited", fixed = TRUE)
  expect_match(updated$json, "1.0000000000000002", fixed = TRUE)
  expect_error(Mount(list()), "retained chart")
})

test_that("a display mounts each leaf in the host markup", {
  d <- data.table::data.table(month = c("Jan", "Feb"), amount = c(1, 2))
  line <- Lines(d, x = "month", y = "amount", TitleParams = TitleParams(text = "Line"))
  bars <- Bars(d, x = "month", y = "amount", TitleParams = TitleParams(text = "Bars"))
  board <- Display(list(line, bars), columns = 2L, titles = c("Line", "Bars"))
  record <- Mount(board)
  expect_length(record$charts, 2L)
  expect_match(record$markup, "vi-partition-header", fixed = TRUE)
  expect_match(record$markup, "data-vi-panel", fixed = TRUE)
  expect_match(record$markup, "vi-mount-0", fixed = TRUE)
  expect_match(record$markup, "vi-mount-1", fixed = TRUE)
  expect_false(grepl('data-vi-resize="frame"', record$markup, fixed = TRUE))
})

test_that("a host page mounts the chart, keeps the resize frame, and applies an update", {
  chrome <- "/usr/bin/google-chrome-stable"
  if (!file.exists(chrome)) chrome <- Sys.which("google-chrome")
  if (!nzchar(chrome) && .Platform$OS.type == "windows") chrome <- file.path(Sys.getenv("ProgramFiles"), "Google/Chrome/Application/chrome.exe")
  skip_if(!nzchar(chrome) || !file.exists(chrome), "chrome is not installed")
  d <- data.table::data.table(month = c("Jan", "Feb"), amount = c(1 + 2^-52, -0))
  chart <- Lines(d, x = "month", y = "amount", TitleParams = TitleParams(text = "Hosted"))
  initial <- Mount(chart)
  edited <- Mount(Update(chart, TitleParams = TitleParams(text = "Updated")))
  host <- tempfile("pe-host-")
  dir.create(host)
  Assets(file.path(host, "assets"))
  # Inline the records. A virtual-time fetch never settles, so the page has no second request.
  writeLines(c(
    "<!doctype html><html lang='en'><head><meta charset='utf-8'><title>PlotEngine host</title></head><body>",
    "<p>Host document. The chart is mounted here, not in an iframe.</p><div id='pe-host'></div>",
    "<script type='application/json' id='pe-record'>", initial$json, "</script>",
    "<script type='application/json' id='pe-next'>", edited$json, "</script>",
    "<script src='assets/vi-layout.js'></script><script src='assets/r-mount.js'></script>",
    "<script src='assets/echarts.min.js'></script><script src='assets/echarts-gl.min.js'></script>",
    "<script src='assets/vi-selection.js'></script><script src='assets/vi-live.js'></script>",
    "<script src='assets/vi-player.js'></script><script src='assets/vi-resize.js'></script>",
    "<script src='assets/plotengine.js'></script>",
    "<script>",
    "const api=window.VIR;",
    "const record=JSON.parse(document.getElementById('pe-record').textContent);",
    "const next=JSON.parse(document.getElementById('pe-next').textContent);",
    "record.charts[0].value.option.animation=false; next.charts[0].value.option.animation=false;",
    "const el=document.getElementById('pe-host'); el.innerHTML=record.markup; api.install(el);",
    "record.charts.forEach(function(chart){api.mount(document.getElementById(chart.id), chart.value);});",
    "api.apply({op:'chart', index:0, chart:next.charts[0].value});",
    "const node=document.querySelector('.plotengine');",
    "const title=window.PlotEngine.instance(node).getChart().getOption().title[0].text;",
    "document.documentElement.setAttribute('data-pe-mounted', String(record.charts.length));",
    "document.documentElement.setAttribute('data-pe-frame', document.querySelector('.vi-resize-handle') ? 'yes' : 'no');",
    "document.documentElement.setAttribute('data-pe-render', node.getAttribute('data-vi-render') || '');",
    "document.documentElement.setAttribute('data-pe-title', title);",
    "document.documentElement.setAttribute('data-pe-toolbox', next.charts[0].value.option.toolbox ? 'yes' : 'no');",
    "</script></body></html>"
  ), file.path(host, "index.html"), useBytes = TRUE)
  page <- tempfile(fileext = ".html")
  log <- tempfile("pe-chrome-")
  profile <- tempfile("pe-chrome-profile-")
  dir.create(profile)
  target <- pe_test_file_uri(file.path(host, "index.html"))
  chrome_status <- system2(chrome, c(
    "--headless=new", "--disable-gpu", "--no-sandbox",
    paste0("--user-data-dir=", profile), "--virtual-time-budget=4000", "--dump-dom", target
  ), stdout = page, stderr = log, timeout = 20)
  expect_identical(chrome_status, 0L, info = paste(readLines(log, warn = FALSE), collapse = "\n"))
  html <- paste(readLines(page, warn = FALSE), collapse = "\n")
  expect_match(html, 'data-pe-mounted="1"', fixed = TRUE)
  expect_match(html, 'data-pe-frame="yes"', fixed = TRUE)
  expect_match(html, 'data-pe-render="ready"', fixed = TRUE)
  expect_match(html, 'data-pe-title="Updated"', fixed = TRUE)
  expect_match(html, 'data-pe-toolbox="yes"', fixed = TRUE)
  expect_false(grepl("data-pe-error=\"", html, fixed = TRUE))
  expect_false(grepl("<iframe", html, fixed = TRUE))
})

test_that("mount and update payload cost stays with serialization, not a table copy", {
  n <- 10000L
  d <- data.table::data.table(
    month = rep(c("Jan", "Feb", "Mar"), length.out = n),
    amount = rep(c(1 + 2^-52, -0, 3), length.out = n)
  )
  addr <- data.table::address(d)
  chart <- Lines(d, x = "month", y = "amount")
  copy_seconds <- system.time(data.table::copy(d))[["elapsed"]]
  mount_seconds <- system.time(record <- Mount(chart))[["elapsed"]]
  update_seconds <- system.time(updated <- Mount(Update(chart, TitleParams = TitleParams(text = "Next"))))[["elapsed"]]
  expect_identical(data.table::address(d), addr)
  expect_match(record$json, "1.0000000000000002", fixed = TRUE)
  expect_match(updated$json, "Next", fixed = TRUE)
  expect_true(mount_seconds < 30)
  expect_true(update_seconds < 30)
  message(sprintf(
    "r_mount_seconds=%.4f r_update_seconds=%.4f r_copy_seconds=%.4f rows=%d",
    mount_seconds, update_seconds, copy_seconds, n
  ))
})


test_that("reusing the last mount never changes a callback, label or value", {
  for (i in 1:6) {
    d <- data.table::data.table(region=c("A", paste0("B\\\"",i)), units=c(1/3, i*1.01))
    widget <- Bars(d, "region", "units", animation=i>3)
    mounted <- Mount(widget)
    record <- unclass(mounted)
    record$json <- NULL
    expect_identical(mounted$json, PlotEngine:::.pe_mount_encode(record))
    value <- record$charts[[1]]$value
    paths <- value$evals
    value$evals <- NULL
    expected <- lapply(htmlwidgets::JSEvals(value), function(x) strsplit(x, ".", fixed=TRUE)[[1]])
    expect_identical(paths, expected)
  }
  for (x in list(as.Date("2020-01-01"), htmlwidgets::JS("function(x){return x}"), list(1), matrix(1))) {
    expect_null(PlotEngine:::.pe_mount_shape(list(option=list(dataset=list(source=list(x=x))))))
  }
})
