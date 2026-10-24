dbl_hex <- function(x) {
  x <- as.numeric(x)
  con <- rawConnection(raw(0), "wb")
  on.exit(close(con), add = TRUE)
  writeBin(x, con, endian = "little")
  paste(sprintf("%02x", as.integer(rawConnectionValue(con))), collapse = "")
}

js_hexes <- function(json_text) {
  node <- Sys.which("node")
  expect_true(nzchar(node), "Node is required for JavaScript numeric readback")
  directory <- tempfile("vi-num-")
  dir.create(directory)
  json_path <- file.path(directory, "payload.json")
  script <- file.path(directory, "read.js")
  writeLines(as.character(json_text), json_path, useBytes = TRUE)
  writeLines(c(
    "const fs = require('fs');",
    "const payload = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));",
    "const root = payload.x ? payload.x : payload;",
    "function hex(n) {",
    "  if (n === null) return 'null';",
    "  const buf = new ArrayBuffer(8);",
    "  new Float64Array(buf)[0] = n;",
    "  const text = Buffer.from(buf).toString('hex');",
    "  if (Object.is(n, -0)) return 'neg0:' + text;",
    "  return text;",
    "}",
    "const source = root.option.dataset.source;",
    "const values = Array.isArray(source) ? source.map(row => row.y) : source.y;",
    "process.stdout.write(values.map(hex).join(','));"
  ), script)
  out <- system2(node, c(script, json_path), stdout = TRUE, stderr = FALSE)
  status <- attr(out, "status")
  expect_true(is.null(status) || identical(status, 0L))
  strsplit(paste(out, collapse = ""), ",", fixed = TRUE)[[1]]
}

witness <- function() {
  c(
    1 + 2^-52,
    1 - 2^-53,
    .Machine$double.eps,
    .Machine$double.neg.eps,
    .Machine$double.xmin,
    .Machine$double.xmin / 2,
    .Machine$double.xmin * 2^-52,
    .Machine$double.xmax,
    -.Machine$double.xmax,
    1e308,
    -1e308,
    0,
    1,
    -1,
    0.1,
    1 / 3,
    pi,
    -42.5,
    1.602176634e-19,
    6.02214076e23,
    log(1e-12),
    exp(-20),
    2^53,
    2^53 + 2,
    NA_real_,
    -.Machine$double.xmin
  )
}

expect_wire <- function(json_text, values) {
  root <- jsonlite::fromJSON(json_text, simplifyVector = TRUE)
  if (!is.null(root$x)) root <- root$x
  got <- root$option$dataset$source$y
  expect_identical(got, values)
  expected_hex <- vapply(values, function(value) {
    if (is.na(value) && !is.nan(value)) "null" else dbl_hex(value)
  }, "")
  expect_identical(js_hexes(json_text), expected_hex)
}

payload_json <- function(widget) {
  htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget))
}

test_that("finite doubles round-trip through the HTML payload and JavaScript", {
  values <- witness()
  caller <- data.frame(y = values)
  widget <- vi_render(list(), vi_payload(caller))
  expect_identical(caller$y, values)
  expect_identical(attr(widget$x, "TOJSON_ARGS")$digits, 17L)
  payload <- payload_json(widget)
  expect_wire(payload, values)
  expect_match(payload, "1.7976931348623157e+308", fixed = TRUE)
  expect_no_match(payload, "1.797693134862316e+308", fixed = TRUE)
  direct <- htmlwidgets:::toJSON(widget$x)
  expect_match(direct, "1.797693134862316e+308", fixed = TRUE)
  expect_false(identical(
    jsonlite::fromJSON(direct)$option$dataset$source$y[[1]],
    1 + 2^-52
  ))
})

test_that("a plain htmlwidgets list without TOJSON_ARGS still uses 16 digits", {
  plain <- htmlwidgets:::toJSON(list(v = 1 + 2^-52))
  expect_false(identical(jsonlite::fromJSON(plain)$v, 1 + 2^-52))
})

test_that("htmlwidgets:::toJSON is not replaced", {
  expect_null(attr(htmlwidgets:::toJSON, "vi_wrapped", exact = TRUE))
  attributed <- list(v = 1 + 2^-52)
  attr(attributed, "TOJSON_ARGS") <- list(digits = 17L, use_signif = TRUE)
  json_text <- htmlwidgets:::toJSON(attributed)
  expect_false(identical(jsonlite::fromJSON(json_text)$v, 1 + 2^-52))
})

test_that("a finite stress sample round-trips on the HTML payload", {
  set.seed(20261023)
  values <- (runif(400, -1, 1)) * 2^sample(-1070:1020, 400, TRUE)
  values <- values[is.finite(values)]
  values <- unique(c(witness()[is.finite(witness())], values))
  widget <- vi_render(list(), vi_payload(data.frame(y = values)))
  expect_wire(payload_json(widget), values)
})

test_that("negative zero keeps its sign bit on the HTML payload", {
  neg <- -1 * 0
  expect_identical(1 / neg, -Inf)
  widget <- vi_render(list(), vi_payload(data.frame(y = neg)))
  json_text <- payload_json(widget)
  expect_match(json_text, "-0", fixed = TRUE)
  expect_identical(js_hexes(json_text), paste0("neg0:", dbl_hex(neg)))
})

test_that("Inf and NaN stop the render and leave the caller unchanged", {
  caller <- data.frame(y = c(1, Inf))
  expect_error(vi_render(list(), vi_payload(caller)), "cannot be JSON numbers")
  expect_identical(caller$y, c(1, Inf))
  expect_error(vi_render(list(series = list(list(data = c(-Inf))))), "cannot be JSON numbers")
  expect_error(vi_render(list(series = list(list(data = c(NaN))))), "cannot be JSON numbers")
  expect_error(vi_render(list(), vi_payload(data.frame(y = c(NA_real_, NaN)))), "cannot be JSON numbers")
  expect_error(
    vi_render(list(), vi_payload(data.frame(day = as.Date(Inf, origin = "1970-01-01")))),
    "cannot be JSON numbers"
  )
  pos_inf <- as.POSIXct(Inf, origin = "1970-01-01", tz = "UTC")
  expect_error(vi_render(list(), vi_payload(data.frame(when = pos_inf))), "cannot be JSON numbers")
  expect_error(
    vi_render(list(), vi_payload(data.frame(span = as.difftime(Inf, units = "secs")))),
    "cannot be JSON numbers"
  )
  expect_error(vi_render(list(series = list(list(data = complex(real = Inf))))), "cannot be JSON numbers")
  ordinary <- data.frame(
    day = as.Date("2024-06-15"),
    when = as.POSIXct("2024-06-15 13:45:30", tz = "UTC"),
    label = factor("a")
  )
  expect_s3_class(vi_render(list(), vi_payload(ordinary)), "htmlwidget")
})

test_that("dates and fractional POSIXct follow the documented wire spelling", {
  frame <- data.frame(
    day = as.Date("2024-06-15") + c(0L, 1L),
    when = as.POSIXct("2024-06-15 13:45:30", tz = "UTC") + c(0, 1.25)
  )
  widget <- vi_render(list(), vi_payload(frame))
  json_text <- payload_json(widget)
  expect_match(json_text, "2024-06-16", fixed = TRUE)
  expect_match(json_text, "2024-06-15T13:45:30.000000Z", fixed = TRUE)
  expect_match(json_text, "2024-06-15T13:45:31.250000Z", fixed = TRUE)
  missing_when <- as.POSIXct("2024-06-15 13:45:30", tz = "UTC")
  missing_when[2] <- NA
  missing <- vi_render(list(), vi_payload(data.frame(when = missing_when)))
  expect_match(payload_json(missing), "null", fixed = TRUE)
  one_when <- as.POSIXct("2024-06-15 13:45:30", tz = "UTC")
  one <- vi_render(list(), vi_payload(data.frame(
    day = as.Date("2024-06-15"),
    when = one_when,
    span = as.difftime(1.5, units = "secs")
  )))
  expect_identical(one$x$option$dataset$source$day, list(as.Date("2024-06-15")))
  expect_equal(one$x$option$dataset$source$when[[1]], one_when)
  expect_equal(one$x$option$dataset$source$span[[1]], as.difftime(1.5, units = "secs"))
  one_json <- payload_json(one)
  expect_match(one_json, '"day":["2024-06-15"]', fixed = TRUE)
  expect_match(one_json, '"when":["2024-06-15T13:45:30.000000Z"]', fixed = TRUE)
  expect_match(one_json, '"span":[', fixed = TRUE)
})

test_that("indexes stay JSON scalars beside a high-precision series", {
  option <- list(
    yAxis = list(list(type = "value"), list(type = "value")),
    series = list(list(
      type = "line",
      yAxisIndex = 1L,
      data = list(.Machine$double.xmax)
    ))
  )
  widget <- vi_render(option)
  json_text <- as.character(htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget)))
  expect_match(json_text, '"yAxisIndex":1', fixed = TRUE)
  expect_match(json_text, "1.7976931348623157e+308", fixed = TRUE)
  expect_identical(widget$x$option$series[[1]]$yAxisIndex, 1L)
  expect_identical(widget$x$option$series[[1]]$data, list(.Machine$double.xmax))
})
