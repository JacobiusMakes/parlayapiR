window_example <- function(age_ms) {
  compare_window("example-log.csv", "2026-10-01T14:00:00Z", "2026-10-01T14:00:11Z",
                 1000, age_ms, "fictional-final", "game", "Harbor Owls", "north", "south")
}

render_example <- function(template) {
  cell <- function(state, price, age) {
    if (state == "quoted") return(sprintf("<strong>%.2f</strong><small>age %s ms</small>", price, age))
    switch(state, unseen = "Unseen", stale = sprintf("Too old<small>age %s ms</small>", age),
           withdrawn = "Withdrawn", conflict = "Conflicting prices")
  }
  panel <- function(age_ms) {
    rows <- window_example(age_ms)
    eligible <- rows$comparison != "unavailable"
    labels <- c(book_a_higher = "North", book_b_higher = "South", tied = "Tied", unavailable = "—")
    records <- vapply(seq_len(nrow(rows)), function(i) {
      sprintf('<tr%s><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>',
              if (eligible[i]) ' class="eligible"' else "",
              substr(rows$cutoff_utc[i], 12, 19),
              cell(rows$a_state[i], rows$a_price[i], rows$a_age_ms[i]),
              cell(rows$b_state[i], rows$b_price[i], rows$b_age_ms[i]), labels[[rows$comparison[i]]])
    }, character(1))
    paste0('<details class="limit"', if (age_ms == 4000) ' open' else '', '><summary>',
           '<strong>', age_ms / 1000, '-second limit</strong><span>',
           sum(eligible), ' of ', nrow(rows), ' decisions comparable</span></summary>',
           '<div class="tablewrap"><table aria-label="Decisions with a ', age_ms / 1000,
           '-second maximum source age"><thead><tr><th scope="col">Deadline UTC</th>',
           '<th scope="col">North</th><th scope="col">South</th><th scope="col">Higher price</th>',
           '</tr></thead><tbody>', paste(records, collapse = "\n"), '</tbody></table></div></details>')
  }
  html <- paste(readLines(template, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  stopifnot(length(gregexpr("@@TABLES@@", html, fixed = TRUE)[[1]]) == 1L,
            grepl("@@TABLES@@", html, fixed = TRUE))
  sub("@@TABLES@@", paste(vapply(c(2000, 4000, 5000), panel, character(1)), collapse = "\n"),
      html, fixed = TRUE)
}
