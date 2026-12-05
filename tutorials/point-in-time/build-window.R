# Run from tutorials/point-in-time during the existing reference-site build.
for (file in c("replay.R", "replay-log.R", "compare-books.R", "compare-window.R",
               "render-window.R", "register-report.R")) source(file)
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
dir.create(args[1], recursive = TRUE, showWarnings = FALSE)
dest <- normalizePath(args[1], mustWork = TRUE)
writeLines(enc2utf8(render_example("window-template.html")), file.path(dest, "index.html"), useBytes = TRUE)
write.csv(window_example(4000), file.path(dest, "worked.csv"), row.names = FALSE, na = "")
build_project <- function(archive) {
  root <- getwd()
  stage <- tempfile("window-project-")
  dir.create(stage)
  on.exit({setwd(root); unlink(stage, recursive = TRUE)}, add = TRUE)
  files <- c("compare-window.R", "compare-books.R", "replay.R", "replay-log.R",
             "example-log.csv", "test_compare_window.R")
  stopifnot(all(file.copy(files, stage)),
            file.copy("COMPARE-WINDOW.md", file.path(stage, "README.md")),
            file.copy("../../LICENSE.md", file.path(stage, "LICENSE.md")))
  setwd(stage)
  files <- c(files, "README.md", "LICENSE.md")
  if (file.exists(archive)) unlink(archive)
  stopifnot(utils::zip(archive, files, flags = "-qX") == 0L)
  stopifnot(setequal(utils::unzip(archive, list = TRUE)$Name, files))
}
build_project(file.path(dest, "project.zip"))
register_report(file.path(dirname(dest), "sitemap.xml"), "https://jacobiusmakes.github.io/parlayapiR/two-book-window/")
