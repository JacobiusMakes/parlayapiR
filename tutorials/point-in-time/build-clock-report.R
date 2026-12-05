# Run in this directory after pkgdown builds the reference site.
build_report <- function(destination) {
  dir.create(destination, showWarnings = FALSE, recursive = TRUE)
  destination <- normalizePath(destination, mustWork = TRUE)
  source("replay.R", local = TRUE)
  t0 <- example_start()
  intervals <- clock_intervals(example_log(), "home", t0, t0 + 12)
  utc <- function(x) format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  csv <- data.frame(
    start_utc = utc(intervals$cutoff), end_utc = utc(intervals$end),
    duration_seconds = intervals$seconds, received_state = intervals$state,
    received_price = intervals$price, source_state = intervals$source_state,
    source_price = intervals$source_price, different = intervals$different
  )
  csv_name <- "decision-clock-intervals.csv"
  write.csv(csv, file.path(destination, csv_name), row.names = FALSE, na = "")

  render <- function(input, out, params = NULL) {
    rmarkdown::render(input, output_file = "index.html", output_dir = out,
                      params = params, envir = new.env(parent = globalenv()), quiet = TRUE)
  }
  check_render <- function(path, expected, row_count) {
    html <- xml2::read_html(path)
    result <- xml2::xml_text(xml2::xml_find_first(html, "//*[@class='result']"))
    stopifnot(grepl(expected, gsub("[[:space:]]+", " ", result), fixed = TRUE),
              length(xml2::xml_find_all(html, "//table/tbody/tr")) == row_count)
  }
  render("clock-report.Rmd", destination)
  # Add the public address after Pandoc makes the HTML self-contained. A reader's
  # locally rendered report can use a different window and needs no canonical URL.
  url <- "https://jacobiusmakes.github.io/parlayapiR/clock-report/"
  published <- file.path(destination, "index.html")
  lines <- readLines(published, warn = FALSE, encoding = "UTF-8")
  close_head <- which(trimws(lines) == "</head>")
  stopifnot(length(close_head) == 1L)
  canonical <- sprintf('<link rel="canonical" href="%s" />', url)
  writeLines(append(lines, canonical, after = close_head - 1L), published, useBytes = TRUE)
  links <- xml2::xml_find_all(xml2::read_html(published), "//head/link[@rel='canonical']")
  stopifnot(identical(xml2::xml_attr(links, "href"), url))
  check_render(published, "7 seconds of the 12-second window", nrow(csv))
  stage <- tempfile()
  dir.create(stage)
  on.exit(unlink(stage, recursive = TRUE), add = TRUE)
  sources <- c("clock-report.Rmd", "replay.R", "test_replay.R")
  assets <- c("index.html", csv_name)
  stopifnot(all(file.copy(sources, stage)), all(file.copy(file.path(destination, assets), stage)))
  project <- file.path(destination, "project.zip")
  previous <- setwd(stage)
  on.exit(setwd(previous), add = TRUE, after = FALSE)
  if (file.exists(project)) unlink(project)
  stopifnot(utils::zip(project, c(sources, assets), flags = "-q") == 0L,
            setequal(utils::unzip(project, list = TRUE)$Name, c(sources, assets)))
  extracted <- file.path(stage, "extracted")
  utils::unzip(project, exdir = extracted)
  stopifnot(identical(unname(tools::md5sum(c(sources, assets))),
                      unname(tools::md5sum(file.path(extracted, c(sources, assets))))))
  render(file.path(extracted, "clock-report.Rmd"), extracted,
         params = list(start_second = 8, end_second = 9))
  check_render(file.path(extracted, "index.html"), "1 second of the 1-second window", 1L)

  sitemap <- file.path(dirname(destination), "sitemap.xml")
  xml <- xml2::read_xml(sitemap)
  locate <- function(x) xml2::xml_text(xml2::xml_find_all(x, "//*[local-name()='loc']"))
  before <- locate(xml)
  if (!url %in% before) {
    node <- xml2::xml_add_child(xml2::xml_root(xml), "url")
    xml2::xml_add_child(node, "loc", url)
    xml2::write_xml(xml, sitemap)
  }
  after <- locate(xml2::read_xml(sitemap))
  stopifnot(identical(after[after != url], before[before != url]), sum(after == url) == 1L)
}

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
build_report(args[[1L]])
