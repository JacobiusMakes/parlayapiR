source("replay.R")
source("replay-log.R")
source("change-report.R")
before <- "2026-10-01T14:00:06.049Z"
after <- "2026-10-01T14:00:06.050Z"
changes <- decision_changes("example-log.csv", before, after)
stopifnot(nrow(changes) == 3L, identical(changes$change, c("Price changed", "Unchanged", "Unchanged")),
          changes$before_price[1L] == 1.9, changes$after_price[1L] == 2.1)
empty <- decision_changes("example-log.csv", "2026-01-01T00:00:00Z", "2026-01-02T00:00:00Z")
stopifnot(nrow(empty) == 0L)
withdraw <- decision_changes("example-log.csv", after, "2026-10-01T14:00:09Z")
stopifnot(withdraw$change[1] == "State changed", withdraw$after_state[1] == "withdrawn", is.na(withdraw$after_price[1]))
late <- decision_changes("example-log.csv", after, "2026-10-01T14:00:07Z")
stopifnot(all(late$change == "Unchanged"))
bad <- function(x) inherits(try(x, silent = TRUE), "try-error")
stopifnot(bad(decision_changes("example-log.csv", after, before)),
          bad(decision_changes("example-log.csv", after, after)),
          bad(decision_changes("example-log.csv", "bad", after)))

log <- read.csv("example-log.csv", colClasses = "character", na.strings = character())
extra <- log[3L, ]
extra$decimal_price <- "2.20"
log <- rbind(log, extra)
log$selection[log$selection == "Harbor Owls"] <- '<Harbor & "Owls">'
tmp <- tempfile(fileext = ".csv")
write.csv(log, tmp, row.names = FALSE)
both <- decision_changes(tmp, before, after)
stopifnot(both$after_state[1] == "conflict", is.na(both$after_price[1]))
html <- paste(render_changes(both, before, after, "change-report.html"), collapse = "\n")
stopifnot(grepl('&lt;Harbor &amp; "Owls"&gt;', html, fixed = TRUE),
          !grepl("<Harbor", html, fixed = TRUE), !grepl("project.zip", html, fixed = TRUE),
          !grepl('rel="canonical"', html, fixed = TRUE))
# These identities would collide if their fields were joined with a separator.
log <- log[c(1L, 2L), ]
log$event_id <- c("A|B", "A")
log$book <- c("C", "B|C")
log$selection <- "Same team"
log$decimal_price <- c("1.9", "1.8")
write.csv(log, tmp, row.names = FALSE)
new <- decision_changes(tmp, "2026-10-01T14:00:02Z", after)
stopifnot(nrow(new) == 2L, new$change[1] == "First observed",
          new$before_state[1] == "unseen", new$after_price[1] == 1.8)
unlink(tmp)
cat("Decision-change report checks passed.\n")
