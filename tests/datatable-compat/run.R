# Reproducible data.table matrix for grouped Lines.
# Declared dependency: data.table >= 1.14.0.
#
# data.table 1.14.10 and 1.15.4 do not compile on R 4.5. That release removed
# Calloc, Free, and Realloc from the public headers, and those sources still
# call them. The behavior this matrix locks is in data.table's R code
# (transpose promotes mixed list columns before 1.16), so those two archives
# are built and run with an R 4.1-4.4 Rscript when one is installed.
# 1.16.0 and the data.table already installed for PlotEngine run on this R.
#
# From the repository root:
#   Rscript tests/datatable-compat/run.R
# PE_DATATABLE_LIB chooses the cache. The default is file.path(TEMP, "pe-datatable-matrix").
# PE_DATATABLE_OLD_RSCRIPT chooses the older Rscript. Otherwise the newest
# R 4.1-4.4 under "C:/Program Files/R" is used.
# A missing older R is MATRIX_UNTESTED, not a pass.

local({
  old_versions <- c("1.14.10", "1.15.4")
  current_versions <- "1.16.0"
  root <- Sys.getenv("PE_DATATABLE_LIB", unset = "")
  if (!nzchar(root)) {
    base <- Sys.getenv("TEMP", unset = "")
    if (!nzchar(base)) base <- tempdir()
    root <- file.path(base, "pe-datatable-matrix")
  }
  dir.create(root, recursive = TRUE, showWarnings = FALSE)
  root <- normalizePath(root, winslash = "/", mustWork = TRUE)
  script <- sub("^--file=", "", grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE))
  repo <- normalizePath(file.path(dirname(script), "..", ".."), winslash = "/", mustWork = TRUE)
  archive <- "https://cran.r-project.org/src/contrib/Archive/data.table"

  r_label <- function(version) {
    parts <- strsplit(as.character(version), ".", fixed = TRUE)[[1]]
    paste(parts[1], parts[2], sep = ".")
  }
  find_old_rscript <- function() {
    chosen <- Sys.getenv("PE_DATATABLE_OLD_RSCRIPT", unset = "")
    if (nzchar(chosen)) {
      if (!file.exists(chosen)) stop("PE_DATATABLE_OLD_RSCRIPT does not exist", call. = FALSE)
      return(normalizePath(chosen, winslash = "/"))
    }
    base <- "C:/Program Files/R"
    if (!dir.exists(base)) return(NA_character_)
    found <- list()
    for (dir in list.dirs(base, recursive = FALSE, full.names = TRUE)) {
      if (!grepl("^R-[0-9]+\\.[0-9]+", basename(dir))) next
      ver <- package_version(sub("^R-", "", basename(dir)))
      if (ver < "4.1.0" || ver >= "4.5.0") next
      rscript <- file.path(dir, "bin", "x64", "Rscript.exe")
      if (!file.exists(rscript)) rscript <- file.path(dir, "bin", "Rscript.exe")
      if (file.exists(rscript)) found[[length(found) + 1L]] <- list(ver = ver, rscript = normalizePath(rscript, winslash = "/"))
    }
    if (!length(found)) return(NA_character_)
    score <- function(ver) {
      parts <- as.integer(strsplit(as.character(ver), ".", fixed = TRUE)[[1]])
      parts[[1]] * 10000L + parts[[2]] * 100L + if (length(parts) >= 3L) parts[[3]] else 0L
    }
    found[[which.max(vapply(found, function(item) score(item$ver), 0L))]]$rscript
  }
  rtools_home <- function(label) {
    key <- paste0("RTOOLS", gsub(".", "", label, fixed = TRUE), "_HOME")
    home <- Sys.getenv(key, unset = "")
    if (!nzchar(home)) home <- paste0("C:/rtools", gsub(".", "", label, fixed = TRUE))
    home
  }
  with_rtools <- function(home, expr) {
    bins <- c(
      file.path(home, "x86_64-w64-mingw32.static.posix", "bin"),
      file.path(home, "ucrt64", "bin"),
      file.path(home, "usr", "bin")
    )
    bins <- bins[dir.exists(bins)]
    if (!length(bins)) stop("Rtools not found at ", home, call. = FALSE)
    old <- Sys.getenv("PATH")
    Sys.setenv(PATH = paste(c(bins, old), collapse = .Platform$path.sep))
    on.exit(Sys.setenv(PATH = old), add = TRUE)
    force(expr)
  }
  built_for <- function(lib, label) {
    desc <- file.path(lib, "data.table", "DESCRIPTION")
    if (!file.exists(desc)) return(FALSE)
    built <- grep("^Built:", readLines(desc, warn = FALSE), value = TRUE)
    length(built) == 1L && grepl(paste0("R ", label), built, fixed = TRUE)
  }
  locate_dt <- function(version, label) {
    candidates <- c(
      file.path(root, paste0("R-", label), version),
      file.path(root, version),
      file.path(root, "r42", version)
    )
    for (lib in candidates) if (built_for(lib, label)) return(normalizePath(lib, winslash = "/"))
    file.path(root, paste0("R-", label), version)
  }
  ensure_tarball <- function(version) {
    tarball <- file.path(root, paste0("data.table_", version, ".tar.gz"))
    if (!file.exists(tarball)) {
      utils::download.file(paste0(archive, "/data.table_", version, ".tar.gz"), tarball, mode = "wb", quiet = TRUE)
    }
    tarball
  }
  ensure_dt <- function(rscript, version, label, env = NULL) {
    lib <- locate_dt(version, label)
    if (built_for(lib, label)) return(lib)
    dir.create(lib, recursive = TRUE, showWarnings = FALSE)
    tarball <- ensure_tarball(version)
    log <- file.path(lib, "install.log")
    status <- with_rtools(rtools_home(label), {
      system2(file.path(dirname(rscript), if (.Platform$OS.type == "windows") "R.exe" else "R"), c("CMD", "INSTALL", "-l", lib, tarball), stdout = log, stderr = log)
    })
    if (!identical(as.integer(status), 0L) || !built_for(lib, label)) {
      cat("DT_BUILD_FAILED", version, "R", label, "\n")
      tail <- readLines(log, warn = FALSE)
      cat(paste(utils::tail(tail, 30), collapse = "\n"), "\n")
      return(NA_character_)
    }
    normalizePath(lib, winslash = "/")
  }
  ensure_plotengine <- function(rscript, label, env = NULL) {
    lib <- file.path(root, paste0("PlotEngine-R-", label))
    dir.create(lib, recursive = TRUE, showWarnings = FALSE)
    log <- file.path(root, paste0("plotengine-", label, ".log"))
    status <- with_rtools(rtools_home(label), {
      system2(file.path(dirname(rscript), if (.Platform$OS.type == "windows") "R.exe" else "R"), c("CMD", "INSTALL", "--preclean", "--clean", "-l", lib, repo), stdout = log, stderr = log)
    })
    if (!identical(as.integer(status), 0L) || !dir.exists(file.path(lib, "PlotEngine"))) {
      cat("PE_BUILD_FAILED R", label, "\n")
      tail <- readLines(log, warn = FALSE)
      cat(paste(utils::tail(tail, 30), collapse = "\n"), "\n")
      return(NA_character_)
    }
    normalizePath(lib, winslash = "/")
  }

  workload <- tempfile(fileext = ".R")
  writeLines(c(
    "suppressPackageStartupMessages(library(PlotEngine))",
    "suppressPackageStartupMessages(library(data.table))",
    "stopifnot(packageVersion('data.table') >= '1.14.0')",
    "numeric_rows <- data.table(g = rep(c('a','b'), each = 3), x = rep(1:3, 2), y = c(1.1, NA_real_, 3.3, 4.4, 5.5, 6.6))",
    "chart <- Lines(numeric_rows, x = 'x', y = 'y', group = 'g')",
    "points <- PlotOption(chart)$series[[1]]$data",
    "stopifnot(length(PlotOption(chart)$series) == 2L, identical(points[[1]][[1]], 1L), identical(points[[2]][[2]], NA_real_))",
    "precise <- data.table(g = c('a','a'), x = c(1, 2), y = c(1.2345678901234567e-20, .Machine$double.xmin))",
    "sp <- PlotOption(Lines(precise, x = 'x', y = 'y', group = 'g'))$series[[1]]$data",
    "stopifnot(identical(sp[[1]][[2]], 1.2345678901234567e-20), identical(sp[[2]][[2]], .Machine$double.xmin))",
    "dated <- data.table(g = rep(c('a','b'), each = 3), x = rep(as.Date('2026-01-01') + 0:2, 2), y = as.numeric(1:6))",
    "dp <- PlotOption(Lines(dated, x = 'x', y = 'y', group = 'g'))$series[[1]]$data",
    "stopifnot(inherits(dp[[2]][[1]], 'Date'), identical(dp[[2]][[1]], as.Date('2026-01-02')), identical(dp[[1]][[1]], as.Date('2026-01-01')))",
    "stamped <- as.POSIXct(c('2026-01-01 00:00:00', '2026-01-01 01:00:00'), tz = 'UTC')",
    "clock <- data.table(g = c('a','a'), x = stamped, y = c(1, 2))",
    "pp <- PlotOption(Lines(clock, x = 'x', y = 'y', group = 'g'))$series[[1]]$data",
    "stopifnot(inherits(pp[[1]][[1]], 'POSIXct'), identical(pp[[2]][[1]], stamped[[2]]))",
    "marked <- list(structure(1L, unit = 'm'), structure(2L, unit = 'm'))",
    "rows <- PlotEngine:::.vi_coordinate_rows(marked, c(1.5, 2.5))",
    "stopifnot(identical(attr(rows[[1]][[1]], 'unit'), 'm'), identical(rows[[1]][[1]], structure(1L, unit = 'm')))",
    "cat('MATRIX_OK', as.character(packageVersion('data.table')), 'R', as.character(getRversion()), '\\n')"
  ), workload)
  workload <- normalizePath(workload, winslash = "/")
  run_one <- function(rscript, libs, env = NULL) {
    libs <- normalizePath(libs, winslash = "/", mustWork = TRUE)
    driver <- tempfile(fileext = ".R")
    writeLines(c(
      paste0(".libPaths(c(", paste(sprintf('"%s"', libs), collapse = ", "), ", .libPaths()))"),
      sprintf("source(\"%s\")", workload)
    ), driver)
    system2(rscript, normalizePath(driver, winslash = "/"), stdout = TRUE, stderr = TRUE)
  }

  results <- list()
  rscript_bin <- function(home_bin) {
    normalizePath(file.path(home_bin, if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript"), winslash = "/", mustWork = TRUE)
  }
  # A child of this R inherits R_LIBS_USER for this R. An older R must not
  # load this R's compiled packages. system2(env=) is not used: on Windows it
  # was passed through as arguments. The parent environment is changed for the
  # duration of the older sessions and then restored.
  with_child_libs <- function(label, expr) {
    user <- Sys.getenv("R_LIBS_USER", unset = "")
    libs <- Sys.getenv("R_LIBS", unset = NA_character_)
    site <- Sys.getenv("R_LIBS_SITE", unset = NA_character_)
    if (nzchar(user)) Sys.setenv(R_LIBS_USER = file.path(dirname(user), label))
    Sys.unsetenv("R_LIBS")
    Sys.unsetenv("R_LIBS_SITE")
    on.exit({
      if (nzchar(user)) Sys.setenv(R_LIBS_USER = user) else Sys.unsetenv("R_LIBS_USER")
      if (!is.na(libs)) Sys.setenv(R_LIBS = libs) else Sys.unsetenv("R_LIBS")
      if (!is.na(site)) Sys.setenv(R_LIBS_SITE = site) else Sys.unsetenv("R_LIBS_SITE")
    }, add = TRUE)
    force(expr)
  }
  current_rscript <- rscript_bin(R.home("bin"))
  current_label <- r_label(getRversion())
  results[[paste0("installed:", as.character(utils::packageVersion("data.table")), ":R", getRversion())]] <- run_one(current_rscript, .libPaths()[[1]])
  for (version in current_versions) {
    lib <- ensure_dt(current_rscript, version, current_label)
    results[[paste0(version, ":R", current_label)]] <- if (is.na(lib)) "DT_BUILD_FAILED" else run_one(current_rscript, lib)
  }
  old_rscript <- find_old_rscript()
  if (is.na(old_rscript)) {
    for (version in old_versions) results[[version]] <- "MATRIX_UNTESTED no R 4.1-4.4 Rscript"
  } else {
    matched <- regmatches(old_rscript, regexpr("R-([0-9]+\\.[0-9]+)", old_rscript))
    old_label <- sub("^R-", "", matched)
    with_child_libs(old_label, {
      pe_lib <- ensure_plotengine(old_rscript, old_label)
      for (version in old_versions) {
        key <- paste0(version, ":R", old_label)
        if (is.na(pe_lib)) {
          results[[key]] <- "PE_BUILD_FAILED"
          next
        }
        lib <- ensure_dt(old_rscript, version, old_label)
        results[[key]] <- if (is.na(lib)) "DT_BUILD_FAILED" else run_one(old_rscript, c(lib, pe_lib))
      }
    })
  }
  unlink(workload)
  ok <- function(out) is.character(out) && any(grepl("^MATRIX_OK", out))
  failed <- names(results)[!vapply(results, ok, logical(1))]
  for (name in names(results)) {
    cat("---- ", name, " ----\n", sep = "")
    cat(paste(results[[name]], collapse = "\n"), "\n", sep = "")
  }
  if (length(failed)) {
    cat("MATRIX_FAILED", paste(failed, collapse = ","), "\n")
    quit(status = 1)
  }
  cat("MATRIX_ALL_OK\n")
})
