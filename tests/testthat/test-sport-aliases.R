test_that("league names resolve while independent sport keys retain their meaning", {
  expect_identical(pa_check_sport("NBA"), "basketball_nba")
  expect_identical(pa_check_sport("cfb"), "americanfootball_ncaaf")
  expect_identical(pa_check_sport("EPL"), "soccer_epl")
  expect_identical(pa_check_sport("mma"), "mma")
  expect_identical(pa_check_sport("UFC"), "mma_mixed_martial_arts")
  expect_identical(pa_check_sport("basketball_nba"), "basketball_nba")
  expect_identical(pa_check_sport("Future_League"), "Future_League")
  for (bad in list("", NA_character_, 42, c("nba", "nfl"), character(0))) {
    expect_error(pa_check_sport(bad), "single sport key")
  }
})

test_that("sport-scoped requests use the resolved key", {
  paths <- list()
  local_mocked_bindings(
    pa_request = function(path, query, sandbox) {
      paths[[length(paths) + 1L]] <<- path
      list()
    }
  )
  pa_odds("NBA", sandbox = TRUE)
  pa_scores("NBA", sandbox = FALSE)
  pa_props("NBA", sandbox = TRUE)
  pa_historical("NBA", "2026-11-01T12:00:00Z", sandbox = FALSE)
  pa_closing_odds("NBA", sandbox = FALSE)
  expect_identical(paths, list(
    c("v1", "sandbox", "sports", "basketball_nba", "odds"),
    c("v1", "sports", "basketball_nba", "scores"),
    c("v1", "sandbox", "sports", "basketball_nba", "props"),
    c("v1", "historical", "sports", "basketball_nba", "odds"),
    c("v1", "historical", "sports", "basketball_nba", "closing-odds")
  ))
})
