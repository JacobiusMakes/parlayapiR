source("replay.R")
source("replay-log.R")
base <- read.csv("example-log.csv", colClasses = "character", na.strings = character())
run <- function(data = base, when = "2026-10-01T14:00:06.050Z") {
  f <- tempfile(fileext = ".csv")
  on.exit(unlink(f))
  write.csv(data, f, row.names = FALSE, na = "")
  replay_file(f, when)
}
bad <- function(x) inherits(try(x, silent = TRUE), "try-error")
pick <- function(data, source = "north") data[data$book == source & data$selection == "Harbor Owls", , drop = FALSE]
a <- run()
stopifnot(nrow(a) == 3L, pick(a)$decimal_price == 2.10,
          pick(a, "south")$updated_utc == "2026-10-01T14:00:04.001Z",
          pick(run(when = "2026-10-01T14:00:06.049Z"))$decimal_price == 1.90,
          nrow(run(when = "2026-10-01T14:00:04Z")) == 2L,
          nrow(run(when = "2026-10-01T14:00:00Z")) == 0L,
          nrow(run(base[FALSE, ])) == 0L)
later <- pick(run(when = "2026-10-01T14:00:09Z"))
stopifnot(later$state == "withdrawn", is.na(later$decimal_price))
extra <- base[3, ]; extra$decimal_price <- "2.25"
conflict <- pick(run(rbind(extra, base)))
stopifnot(conflict$state == "conflict", is.na(conflict$decimal_price))
stopifnot(identical(unname(as.matrix(run(base[nrow(base):1, ]))), unname(as.matrix(a))))
second <- base[1, ]; second$event_id <- "fictional-rematch"; second$decimal_price <- "1.31"
stopifnot(nrow(run(rbind(base, second))) == 4L)
second$event_id <- base$event_id[1]; second$period <- "first_half"
stopifnot(nrow(run(rbind(base, second))) == 4L)
for (stamp in c("2026-02-30T12:00:00Z", "2026-10-01T14:00:03",
                "2026-10-01T25:00:00Z", "2026-10-01T14:00:03.1234Z")) {
  stopifnot(bad(run(when = stamp)))
}
wrong <- base; wrong$decimal_price[5] <- "1.85"; stopifnot(bad(run(wrong)))
wrong <- base; wrong$received_utc[1] <- "2026-10-01T13:00:00Z"; stopifnot(bad(run(wrong)))
wrong <- base; wrong$market[1] <- "spreads"; stopifnot(bad(run(wrong)))
wrong <- base; wrong$decimal_price[1] <- "NA"; stopifnot(bad(run(wrong)))
stopifnot(bad(run(base[, -1L])))
cat("Cutoff, identity, withdrawal, conflict, ordering and input checks passed.\n")

header <- paste(names(base), collapse = ",")
raw_input <- function(text) {
  tmp <- tempfile()
  on.exit(unlink(tmp))
  writeBin(charToRaw(text), tmp)
  replay_file(tmp, "2026-10-01T14:00:06.050Z")
}
stopifnot(bad(raw_input(paste0(header, '\n"unclosed identity'))))
first <- paste(unlist(base[1, ], use.names = FALSE), collapse = ",")
stopifnot(bad(raw_input(paste0(header, "\n", sub("1.90$", '"1.90', first)))),
          nrow(raw_input(paste0(header, "\n", first))) == 1L)
quoted <- base[1, ]; quoted$selection <- 'Harbor "Owls", North\nCourt'
stopifnot(run(quoted)$selection == quoted$selection)
