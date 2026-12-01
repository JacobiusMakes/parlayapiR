test_that("scores use the matching route and only send live options with an account", {
  request <- NULL
  local_mocked_bindings(
    pa_request = function(path, query, sandbox) {
      request <<- list(path = path, query = query, sandbox = sandbox)
      list()
    }
  )
  empty <- pa_scores("basketball_nba", days_from = 2, date_format = "unix", sandbox = TRUE)
  expect_identical(request, list(path = c("v1", "sandbox", "sports", "basketball_nba", "scores"),
                                 query = list(), sandbox = TRUE))
  expect_equal(nrow(empty), 0L)
  expect_type(empty$commence_time, "character")
  expect_type(empty$scores, "list")

  empty <- pa_scores("basketball_nba", days_from = 2, date_format = "unix", sandbox = FALSE)
  expect_identical(request, list(path = c("v1", "sports", "basketball_nba", "scores"),
                                 query = list(daysFrom = 2, dateFormat = "unix"), sandbox = FALSE))
  expect_type(empty$commence_time, "double")
  for (invalid in list(0, 15, 1.5, NA_real_, c(2, 3))) {
    expect_error(pa_scores("basketball_nba", days_from = invalid, sandbox = FALSE), "1 to 14")
  }
})
