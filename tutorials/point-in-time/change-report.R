# Source replay.R and replay-log.R before using the functions interactively.
decision_changes <- function(path, before_utc, after_utc) {
  before <- parse_utc(before_utc)
  after <- parse_utc(after_utc)
  if (length(before) != 1L || length(after) != 1L || before >= after)
    stop("Choose two increasing UTC decision times.")

  rows <- read_log(path)
  first <- replay_rows(rows, before)
  last <- replay_rows(rows, after)
  fields <- c("event_id", "book", "market", "period", "selection")
  # A length prefix keeps a separator inside a team or bookmaker name unambiguous.
  identity_key <- function(frame) {
    if (!nrow(frame)) return(character())
    parts <- lapply(frame[fields], function(v) {
      v <- enc2utf8(v)
      paste0(nchar(v, type = "bytes"), ":", v)
    })
    do.call(paste0, unname(parts))
  }
  prior <- match(identity_key(last), identity_key(first))
  result <- last[fields]
  result$before_state <- first$state[prior]
  result$before_state[is.na(prior)] <- "unseen"
  result$before_price <- first$decimal_price[prior]
  result$before_updated <- first$updated_utc[prior]
  result$after_state <- last$state
  result$after_price <- last$decimal_price
  result$after_updated <- last$updated_utc
  change <- rep("Unchanged", nrow(last))
  repriced <- result$before_state == "quoted" & result$after_state == "quoted" &
    result$before_price != result$after_price
  change[repriced] <- "Price changed"
  change[result$before_state != result$after_state] <- "State changed"
  change[is.na(prior)] <- "First observed"
  result$change <- change
  result[order(change == "Unchanged", method = "radix"), , drop = FALSE]
}

escape_text <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}

render_changes <- function(rows, before_utc, after_utc, template, example = FALSE) {
  quote_label <- function(state, price) {
    switch(state, quoted = if (price == round(price, 2)) sprintf("%.2f", price) else as.character(price), withdrawn = "Withdrawn",
           conflict = "Conflicting observations", unseen = "Unseen")
  }
  observation <- function(label, value, updated) {
    clock <- if (is.na(updated)) "" else paste0("<small>Source update <time>", escape_text(updated), "</time></small>")
    paste0("<div><dt>", label, "</dt><dd>", escape_text(value), "</dd>", clock, "</div>")
  }
  card <- function(i) {
    row <- rows[i, , drop = FALSE]
    left <- quote_label(row$before_state, row$before_price)
    right <- quote_label(row$after_state, row$after_price)
    if (row$change == "Price changed" && identical(left, right)) {
      left <- sprintf("%.17g", row$before_price)
      right <- sprintf("%.17g", row$after_price)
    }
    paste0('<article class="selection"><header><h3>', escape_text(row$selection),
      '</h3><span>', escape_text(row$change), '</span></header><p class="identity">Book <b>', escape_text(row$book),
      '</b> · Event <b>', escape_text(row$event_id), '</b> · Market <b>', escape_text(row$market),
      '</b> · Period <b>', escape_text(row$period), '</b></p><dl>',
      observation("Before", left, row$before_updated),
      observation("After", right, row$after_updated), '</dl></article>')
  }
  n <- nrow(rows)
  count <- sum(rows$change != "Unchanged")
  text <- readLines(template, warn = FALSE, encoding = "UTF-8")
  # Expand complete marker lines. User text is inserted only as escaped text.
  slots <- list(
    "<!-- canonical -->" = if (example) '<link rel="canonical" href="https://jacobiusmakes.github.io/parlayapiR/decision-changes/">' else character(),
    "<!-- intro -->" = if (example)
      "<p>Fictional basketball final. North received a new Harbor Owls price exactly at the second cutoff. South still had 1.95 on the same team.</p>" else
      "<p>Selections are matched by event, book, market, period and outcome. Only observations received by each cutoff are eligible.</p>",
    "<!-- times -->" = paste0('<dl class="times"><div><dt>First cutoff · UTC</dt><dd>', escape_text(before_utc),
      '</dd></div><div><dt>Second cutoff · UTC</dt><dd>', escape_text(after_utc), '</dd></div></dl>'),
    "<!-- count -->" = if (n) paste0("<h2>", count, " of ", n, " ",
      if (n == 1L) "selection" else "selections", " changed</h2>") else "<h2>No observations yet</h2>",
    "<!-- selections -->" = if (n) vapply(seq_len(n), card, character(1)) else
      "<p>No selection in this file had been received by the second cutoff.</p>",
    "<!-- example links -->" = if (example) c(
      '<p><a href="project.zip" download>Download the base R project (ZIP)</a> to generate this report from your own nine-column moneyline CSV.</p>',
      '<p>For a collector that uses an account, <a href="https://parlay-api.com/signup?utm_source=r_reference&amp;utm_medium=report&amp;utm_campaign=decision_change_report&amp;utm_content=worked_example">get a ParlayAPI key</a>.</p>'
    ) else character()
  )
  for (name in names(slots)) stopifnot(sum(text == name) == 1L)
  unlist(lapply(text, function(line) if (line %in% names(slots)) slots[[line]] else line), use.names = FALSE)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 3L) stop("Usage: Rscript change-report.R FILE.csv BEFORE_UTC AFTER_UTC", call. = FALSE)
  script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  folder <- dirname(normalizePath(script))
  source(file.path(folder, "replay.R"))
  source(file.path(folder, "replay-log.R"))
  changes <- decision_changes(args[1L], args[2L], args[3L])
  writeLines(enc2utf8(render_changes(changes, args[2L], args[3L], file.path(folder, "change-report.html"))), stdout(), useBytes = TRUE)
}
