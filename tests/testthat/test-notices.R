json_reply <- function(body, status = 200L, headers = list()) {
  function(req) {
    httr2::response(
      status_code = status,
      headers = c(list(`Content-Type` = "application/json"), headers),
      body = charToRaw(body)
    )
  }
}

test_that("an empty live answer says so and keeps its value", {
  httr2::local_mocked_responses(json_reply("[]"))
  expect_message(x <- pa_odds("mlb", sandbox = FALSE), "No games came back for \"baseball_mlb\"")
  expect_identical(x, list())
  httr2::local_mocked_responses(json_reply('{"props": []}'))
  expect_message(x <- pa_props("mlb", sandbox = FALSE), "No player props came back")
  expect_identical(x, list())
  expect_no_message(pa_props("mlb", offset = 5000, sandbox = FALSE))
})

test_that("pa_props() says when there is a next page", {
  row <- '{"props": [{"player": "A", "line": 1.5}]}'
  httr2::local_mocked_responses(json_reply(
    row, headers = list(`x-result-has-more` = "true", `x-next-offset` = "5000")
  ))
  expect_message(x <- pa_props("nfl", sandbox = FALSE), "offset = 5000")
  expect_equal(nrow(x), 1L)
  httr2::local_mocked_responses(json_reply(row, headers = list(`x-result-has-more` = "false")))
  expect_no_message(pa_props("nfl", sandbox = FALSE))
})

test_that("running out of credits shows the service's reason", {
  httr2::local_mocked_responses(json_reply(
    '{"detail": {"error": "OUT_OF_USAGE_CREDITS", "message": "Monthly credit limit reached."}}',
    status = 403L
  ))
  err <- expect_error(pa_odds("nba", sandbox = FALSE), class = "httr2_http_403")
  expect_match(conditionMessage(err), "Monthly credit limit reached")
})
