`%||%` <- function(x, y) if (is.null(x)) y else x

test_that("slide constructors match the slides/1 rules", {
  expect_error(PptxFrameParams(0, 0, 1.5, 10), "SLIDES_FRAME")
  expect_error(PptxFrameParams(-1, 0, 10, 10), "SLIDES_FRAME")
  expect_error(SlideExportParams(fallback="blank"), "SLIDES_UNSUPPORTED")
  expect_error(SlideTargetParams("deck.pptx", -1), "SLIDES_TARGET")
  frame <- PptxFrameParams(0L, 0L, 100L, 80L)
  expect_s3_class(frame, "pe_pptx_frame")
  expect_true("AddToSlide" %in% Discover()$operations)
  card <- Discover("PptxFrameParams")
  expect_true(all(c("left", "top", "width", "height") %in% card$parameters))
  expect_error(AddToSlide("chart.pptx", list(path="x", index=0), frame), "SLIDES_TARGET")
})

test_that("html Export is unchanged and a step line requires a picture", {
  chart <- Bars(data.frame(month=c("Jan","Feb"), a=c(1, 2)), x="month", y="a")
  folder <- tempfile("pe-html-")
  receipt <- Export(chart, folder)
  expect_true(file.exists(receipt$index))
  stepped <- Lines(data.frame(month=c("Jan","Feb"), a=c(1, 2)), x="month", y="a", step="middle")
  expect_error(Export(stepped, tempfile(fileext=".pptx"), format="pptx", SlideExportParams=SlideExportParams(fallback="picture")), "SLIDES_PICTURE_REQUIRED")
  deck <- tempfile(fileext=".pptx")
  manifest <- Export(chart, deck, format="pptx")
  expect_identical(manifest$editability, "native")
  expect_identical(manifest$executor, "python")
  expect_identical(manifest$objects[[1]]$pptx_type, "COLUMN_CLUSTERED")
})

.pe_slides_py <- function(python, code) {
  file <- tempfile(fileext=".py")
  writeLines(code, file, useBytes=TRUE)
  system2(python, file, stdout=TRUE, stderr=TRUE)
}

test_that("R pptx export matches the Python object inventory for one saved chart", {
  python <- Sys.getenv("PLOTENGINE_PYTHON", unset="")
  if(!nzchar(python)) python <- Sys.which("python3")
  skip_if(python=="", "python3 is not available")
  archive <- tempfile(fileext=".zip")
  py_path <- tempfile(fileext=".pptx")
  r_path <- tempfile(fileext=".pptx")
  status <- .pe_slides_py(python, c(
    "import json, polars as pl, plotengine as pe",
    paste0("archive = ", jsonlite::toJSON(archive, auto_unbox=TRUE)),
    paste0("py_path = ", jsonlite::toJSON(py_path, auto_unbox=TRUE)),
    "chart = pe.Bars(pl.DataFrame({'month':['Jan','Feb','Mar'], 'a':[1.0, 0.30000000000000004, -0.0]}), x='month', y='a')",
    "chart._metadata = dict(chart._metadata or {})",
    "chart._metadata['id'] = 'shared'",
    "pe.Save(chart, archive)",
    "manifest = pe.Export(pe.Open(archive), py_path, format='pptx')",
    "print(json.dumps({'names':[o['name'] for o in manifest['objects']],'kind':manifest['component_kind'],'edit':manifest['editability'],'type':manifest['objects'][0]['pptx_type'],'executor':manifest['executor'],'points':manifest['numeric']['exact_values'],'signed':manifest['numeric']['signed_zero']}))"
  ))
  expect_identical(attr(status, "status") %||% 0L, 0L)
  expect_true(file.exists(archive))
  python_manifest <- jsonlite::fromJSON(paste(status, collapse="\n"))
  r_manifest <- Export(archive, r_path, format="pptx")
  expect_identical(r_manifest$executor, "python")
  expect_identical(r_manifest$editability, python_manifest$edit)
  expect_identical(r_manifest$component_kind, python_manifest$kind)
  expect_identical(vapply(r_manifest$objects, function(o) o$name, ""), python_manifest$names)
  expect_identical(r_manifest$objects[[1]]$pptx_type, python_manifest$type)
  expect_identical(r_manifest$numeric$exact_values, python_manifest$points)
  expect_identical(r_manifest$numeric$signed_zero, python_manifest$signed)
  skip_if(pe_test_office()=="", "LibreOffice is not available")
  out <- tempfile("lo-")
  dir.create(out)
  profile <- tempfile("lo-profile-")
  dir.create(profile)
  # Debian R sets LD_LIBRARY_PATH, which hides LibreOffice's $ORIGIN libraries.
  old_library <- Sys.getenv("LD_LIBRARY_PATH")
  Sys.setenv(LD_LIBRARY_PATH=paste("/usr/lib/libreoffice/program", old_library, sep=":"))
  on.exit(Sys.setenv(LD_LIBRARY_PATH=old_library), add=TRUE)
  converted_status <- system2(pe_test_office(), c("--headless","--norestore","--nolockcheck", shQuote(paste0("-env:UserInstallation=", pe_test_file_uri(profile))), "--convert-to","pptx","--outdir", out, r_path), stdout=TRUE, stderr=TRUE)
  expect_identical(attr(converted_status, "status") %||% 0L, 0L)
  converted <- file.path(out, basename(r_path))
  expect_true(file.exists(converted))
  checked <- .pe_slides_py(python, c(
    "import json",
    "from pptx import Presentation",
    paste0("path = ", jsonlite::toJSON(converted, auto_unbox=TRUE)),
    "prs = Presentation(path)",
    "shape = next(s for s in prs.slides[0].shapes if getattr(s, 'has_chart', False))",
    "ns = '{http://schemas.openxmlformats.org/drawingml/2006/chart}'",
    "vals = [n.text for n in shape.chart._element.findall('.//' + ns + 'numCache//' + ns + 'v')]",
    "name = shape._element.find('.//{http://schemas.openxmlformats.org/presentationml/2006/main}cNvPr').get('name')",
    "print(json.dumps({'values': vals, 'name': name}))"
  ))
  expect_identical(attr(checked, "status") %||% 0L, 0L)
  payload <- jsonlite::fromJSON(paste(checked, collapse="\n"))
  expect_identical(payload$name, "PlotEngine:shared:chart")
  expect_true(any(grepl("0\\.30000000000000004|0\\.3", payload$values)))
})

test_that("NativeChart, saved R charts and data-backed charts survive spaced slide paths", {
  folder <- tempfile("project folder ")
  dir.create(folder)
  deck <- file.path(folder,"output deck.pptx")
  saved <- file.path(folder,"native chart.rds")
  chart <- NativeChart(SeriesParams=SeriesParams(type="bar", name="Orders", data=c(1.3,2)),
    XAxisParams=XAxisParams(type="category", data=c("Jan","Feb")),
    YAxisParams=YAxisParams(type="value"))
  Save(chart, saved)
  expect_identical(Export(chart, deck, format="pptx")$editability, "native")
  target <- SlideTargetParams(deck, 0L)
  frame <- PptxFrameParams(0L, 0L, 2000000L, 1500000L)
  expect_identical(AddToSlide(saved, target, frame)$editability, "native")
  bars <- Bars(data.frame(month=c("Jan","Feb"), Orders=c(3,4)), x="month", y="Orders")
  expect_identical(AddToSlide(bars, target, frame)$editability, "native")
  checked <- .pe_slides_py(PlotEngine:::.pe_slides_python(), c(
    "from pptx import Presentation",
    paste0("deck = Presentation(", jsonlite::toJSON(deck, auto_unbox=TRUE), ")"),
    "charts = [s.chart for s in deck.slides[0].shapes if s.has_chart]",
    "assert [c.series[0].values for c in charts] == [(1.3,2),(1.3,2),(3,4)]",
    "assert all([x.label for x in c.plots[0].categories] == ['Jan','Feb'] for c in charts)",
    "assert all(c.series[0].name == 'Orders' for c in charts)",
    "print('verified')"))
  expect_identical(checked, "verified")
})
