# Discovers guidance. A fixed filename list is not the audit.
# tests/testthat/fixtures/guidance-review-files.txt records the files the
# independent review named, and each one must be found by the walk.

pe_guidance_archive <- c(
  "ar4", "agent-effectiveness-3.0", "pm6", "api-design-0.3.0",
  "competitive-1.0", "pc5", "benchmarks", "attempts", "archived", "historical"
)

pe_guidance_collect <- function(root, source) {
  root <- normalizePath(root, winslash = "/", mustWork = TRUE)
  pattern <- "\\.(md|R|r|py)$"
  if (source) {
    files <- list.files(root, pattern = "\\.md$", full.names = TRUE, ignore.case = TRUE)
    for (dir in c("docs-site/source", "dev/fixtures/guidance", "inst", file.path("python", "examples"))) {
      base <- file.path(root, dir)
      if (dir.exists(base)) {
        files <- c(files, list.files(base, pattern = pattern, full.names = TRUE, recursive = TRUE, ignore.case = TRUE))
      }
    }
  } else {
    files <- list.files(root, pattern = pattern, full.names = TRUE, recursive = TRUE, ignore.case = TRUE)
    rel <- substring(normalizePath(files, winslash = "/"), nchar(root) + 2)
    files <- files[!grepl("^(R|help|html|libs|Meta|doc|tests)/", rel)]
  }
  unique(normalizePath(files, winslash = "/", mustWork = TRUE))
}

pe_guidance_record <- function(path, root) {
  path <- normalizePath(path, winslash = "/")
  root <- normalizePath(root, winslash = "/")
  rel <- substring(path, nchar(root) + 2)
  parts <- strsplit(rel, "/", fixed = TRUE)[[1]]
  lines <- readLines(path, warn = FALSE, encoding = "bytes")
  lines <- iconv(lines, from = "UTF-8", to = "UTF-8", sub = "")
  lines[is.na(lines)] <- ""
  text <- paste(lines, collapse = "\n")
  head <- paste(utils::head(lines, 40), collapse = "\n")
  historical <- grepl("not current", head, ignore.case = TRUE) ||
    grepl("HISTORICAL", basename(path)) ||
    any(parts %in% pe_guidance_archive)
  problem <- NULL
  if (!historical) {
    if (grepl("(?<![.\\w])vi_[A-Za-z0-9_]+\\(", text, perl = TRUE)) problem <- "call"
    ext <- tolower(tools::file_ext(path))
    if (is.null(problem) && ext == "md") {
      for (line in lines) {
        names_unexported <- grepl("(?<![.\\w])vi_[A-Za-z0-9_]+\\b", line, perl = TRUE)
        denied <- grepl("not current|obsolete|migrated|unexported|historical|naming candidate|do not|earlier", line, ignore.case = TRUE)
        if (names_unexported && !denied) {
          problem <- line
          break
        }
      }
    }
  }
  list(rel = rel, installed = sub("^inst/", "", rel), class = if (historical) "historical" else "active", problem = problem, path = path)
}

pe_guidance_audit <- function(root, source) {
  files <- pe_guidance_collect(root, source)
  records <- lapply(files, pe_guidance_record, root = root)
  problems <- Filter(function(rec) !is.null(rec$problem), records)
  expect_identical(
    vapply(problems, function(rec) paste(rec$rel, rec$problem, sep = ": "), ""),
    character()
  )
  records
}

test_that("guidance discovery separates active instructions from historical records", {
  fixture <- readLines(testthat::test_path("fixtures", "guidance-review-files.txt"), warn = FALSE, encoding = "UTF-8")
  fixture <- fixture[nzchar(fixture)]
  expect_gte(length(fixture), 70L)
  expect_true("DATA_HELPERS_0_2_0.md" %in% fixture)
  expect_true("examples/data-helpers-0.2.0.R" %in% fixture)
  checkout <- normalizePath(testthat::test_path("..", ".."), winslash = "/", mustWork = TRUE)
  source <- dir.exists(file.path(checkout, "inst", "examples"))
  root <- if (source) checkout else find.package("PlotEngine")
  records <- pe_guidance_audit(root, source)
  installed <- vapply(records, `[[`, "", "installed")
  missing <- setdiff(fixture, installed)
  expect_length(missing, 0L)
  for (item in fixture) {
    rec <- records[[match(item, installed)]]
    expect_identical(rec$class, "historical", info = item)
  }
  active_rels <- vapply(records, `[[`, "", "rel")
  expect_true("README.md" %in% active_rels[vapply(records, `[[`, "", "class") == "active"])
  expect_true("dev/fixtures/guidance/authoring.md" %in% active_rels[vapply(records, `[[`, "", "class") == "active"])
  expect_true(any(grepl("^dev/fixtures/guidance/tasks.md$", active_rels[vapply(records, `[[`, "", "class") == "active"])))
  expect_true("Lines" %in% Discover()$families)
  expect_true(all(c("Live", "State", "Play", "Pause", "Seek") %in% Discover()$operations))
  active_examples <- Filter(function(rec) {
    rec$class == "active" && grepl("^examples/.*\\.(R|r)$", rec$installed)
  }, records)
  expect_true(length(active_examples) >= 1L)
  expect_false(any(vapply(active_examples, function(rec) rec$installed %in% fixture, logical(1))))
  classes <- unique(vapply(records, `[[`, "", "class"))
  expect_true(all(c("active", "historical") %in% classes))
})

test_that("active R examples parse and the public grouped example runs from library(PlotEngine)", {
  checkout <- normalizePath(testthat::test_path("..", ".."), winslash = "/", mustWork = TRUE)
  source <- dir.exists(file.path(checkout, "inst", "examples"))
  root <- if (source) checkout else find.package("PlotEngine")
  records <- lapply(pe_guidance_collect(root, source), pe_guidance_record, root = root)
  active <- Filter(function(rec) rec$class == "active" && tolower(tools::file_ext(rec$path)) == "r", records)
  expect_true(length(active) >= 1L)
  for (rec in active) {
    parsed <- try(suppressWarnings(parse(file = rec$path)), silent = TRUE)
    expect_true(inherits(parsed, "expression"), info = rec$installed)
  }
  grouped <- Filter(function(rec) grepl("lines-grouped-minimal\\.R$", rec$path), active)
  expect_length(grouped, 1L)
  env <- new.env(parent = globalenv())
  old <- setwd(tempdir())
  on.exit(setwd(old), add = TRUE)
  capture.output(sys.source(grouped[[1]]$path, envir = env))
  expect_true(exists("chart", envir = env, inherits = FALSE))
  expect_s3_class(env$chart, "vi_visualization")
})
