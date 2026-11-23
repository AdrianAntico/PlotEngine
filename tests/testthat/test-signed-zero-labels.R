`%||%` <- function(x, y) if (is.null(x)) y else x

test_that("painted labels keep signed zero in Word, PDF, and LibreOffice", {
  python <- Sys.getenv("PLOTENGINE_PYTHON", unset="")
  if(!nzchar(python)) python <- Sys.which("python3")
  skip_if(python=="", "python3 is not available")
  chart <- Bars(data.frame(q=c("Q1","Q4","Q2"), tonnes=c(12.5, -0, 0.30000000000000004)), x="q", y="tonnes")
  docx <- tempfile(fileext=".docx")
  pdf <- tempfile(fileext=".pdf")
  manifest <- AddToDocument(chart, DocumentParams=DocumentParams(docx, 0L, 5486400L, 3200400L))
  expect_identical(manifest$editability, "native")
  expect_true(manifest$numeric$signed_zero >= 1)
  script <- tempfile(fileext=".py")
  writeLines(c(
    "import sys, zipfile",
    "from lxml import etree",
    "xml=zipfile.ZipFile(sys.argv[1]).read('word/charts/chart1.xml')",
    "A='{http://schemas.openxmlformats.org/drawingml/2006/main}'",
    "C='{http://schemas.openxmlformats.org/drawingml/2006/chart}'",
    "root=etree.fromstring(xml)",
    "texts=[n.text for n in root.findall('.//'+C+'dLbl//'+A+'t')]",
    "vals={n.get('val') for n in root.findall('.//'+C+'showVal')}",
    "print('|'.join(texts))",
    "print(','.join(sorted(vals)))"
  ), script)
  labels <- system2(python, c(script, docx), stdout=TRUE, stderr=TRUE)
  expect_identical(attr(labels, "status") %||% 0L, 0L)
  expect_identical(labels[[1]], "12.5|-0.0|0.30000000000000004")
  expect_identical(labels[[2]], "0")
  pdf_manifest <- SavePDF(chart, PDFParams=PDFParams(pdf, 612L, 396L))
  expect_true(pdf_manifest$vector)
  pdf_script <- tempfile(fileext=".py")
  writeLines(c(
    "import sys",
    "data=open(sys.argv[1], 'rb').read()",
    "print('signed' if b'-0.0' in data else 'missing-signed')",
    "print('binary' if b'0.30000000000000004' in data else 'missing-binary')"
  ), pdf_script)
  pdf_marks <- system2(python, c(pdf_script, pdf), stdout=TRUE, stderr=TRUE)
  expect_identical(attr(pdf_marks, "status") %||% 0L, 0L)
  expect_identical(pdf_marks[[1]], "signed")
  expect_identical(pdf_marks[[2]], "binary")
  heat <- Heatmap(data.frame(x=c("Mon","Tue"), y=c("A","A"), v=c(-0, 0.30000000000000004)), x="x", y="y", value="v")
  heat_path <- tempfile(fileext=".docx")
  heat_manifest <- AddToDocument(heat, DocumentParams=DocumentParams(heat_path, 0L, 3657600L, 2743200L))
  expect_identical(heat_manifest$editability, "vector-image")
  svg_script <- tempfile(fileext=".py")
  writeLines(c(
    "import sys, zipfile",
    "archive=zipfile.ZipFile(sys.argv[1])",
    "blob=archive.read(next(n for n in archive.namelist() if n.endswith('.svg')))",
    "sys.stdout.buffer.write(blob)"
  ), svg_script)
  svg <- system2(python, c(svg_script, heat_path), stdout=TRUE, stderr=TRUE)
  expect_identical(attr(svg, "status") %||% 0L, 0L)
  svg_text <- paste(svg, collapse="\n")
  expect_true(grepl("-0.0", svg_text, fixed=TRUE))
  expect_true(grepl("0.30000000000000004", svg_text, fixed=TRUE))
  skip_if(Sys.which("soffice")=="", "LibreOffice is not available")
  skip_if(Sys.which("pdftotext")=="", "pdftotext is not available")
  out <- tempfile("lo-label-")
  dir.create(out)
  profile <- tempfile("lo-profile-")
  dir.create(profile)
  old_library <- Sys.getenv("LD_LIBRARY_PATH")
  Sys.setenv(LD_LIBRARY_PATH=paste("/usr/lib/libreoffice/program", old_library, sep=":"))
  on.exit(Sys.setenv(LD_LIBRARY_PATH=old_library), add=TRUE)
  converted <- system2("soffice", c("--headless","--norestore","--nolockcheck", paste0("-env:UserInstallation=file://", profile), "--convert-to","pdf","--outdir", out, docx), stdout=TRUE, stderr=TRUE)
  expect_identical(attr(converted, "status") %||% 0L, 0L)
  rendered <- file.path(out, sub("docx$", "pdf", basename(docx)))
  expect_true(file.exists(rendered))
  page <- system2("pdftotext", c("-layout", rendered, "-"), stdout=TRUE, stderr=TRUE)
  expect_identical(attr(page, "status") %||% 0L, 0L)
  page_text <- paste(page, collapse="\n")
  expect_true(grepl("-0.0", page_text, fixed=TRUE))
  expect_true(grepl("0.300000", page_text, fixed=TRUE))
  expect_true(grepl("00000000", page_text, fixed=TRUE))
  expect_true(grepl("004", page_text, fixed=TRUE))
})
