# Build the public worked example and downloadable project from the same source.
source("replay.R")
source("replay-log.R")
source("change-report.R")
source("register-report.R")
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
dir.create(args[1L], recursive = TRUE, showWarnings = FALSE)
dest <- normalizePath(args[1L], mustWork = TRUE)
before <- "2026-10-01T14:00:06.049Z"
after <- "2026-10-01T14:00:06.050Z"
rows <- decision_changes("example-log.csv", before, after)
stopifnot(nrow(rows) == 3L, sum(rows$change == "Price changed") == 1L)
html <- render_changes(rows, before, after, "change-report.html", example = TRUE)
writeLines(enc2utf8(html), file.path(dest, "index.html"), useBytes = TRUE)
files <- c("CHANGE-REPORT.md", "change-report.R", "change-report.html", "example-log.csv",
           "replay.R", "replay-log.R", "test_change_report.R")
archive <- file.path(dest, "project.zip")
if (file.exists(archive)) unlink(archive)
stopifnot(utils::zip(archive, files, flags = "-qX") == 0L)
stopifnot(setequal(utils::unzip(archive, list = TRUE)$Name, files))
register_report(file.path(dirname(dest), "sitemap.xml"),
                "https://jacobiusmakes.github.io/parlayapiR/decision-changes/")
