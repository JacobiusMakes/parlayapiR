# Rscript /path/to/run.R [scope.csv [fixtures.csv observations.csv]]
args <- commandArgs(trailingOnly = TRUE)
if (!length(args) %in% c(0L, 1L, 3L)) {
  stop("Usage: Rscript run.R [scope.csv [fixtures.csv observations.csv]]")
}
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
# Rscript on Unix encodes spaces in its --file argument.
if (!file.exists(script)) script <- gsub("~+~", " ", script, fixed = TRUE)
base <- dirname(normalizePath(script, mustWork = TRUE))
source(file.path(base, "..", "point-in-time", "replay.R"))
source(file.path(base, "fixture_report.R"))
paths <- file.path(base, c("scope.csv", "fixtures.csv", "observations.csv"))
paths[seq_along(args)] <- args
report <- fixture_report(read_card(paths[2]), read_card(paths[3]), read_card(paths[1]))
write.csv(report, stdout(), row.names = FALSE, na = "")
