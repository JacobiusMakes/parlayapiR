test_that("american to decimal conversion is correct", {
  expect_equal(pa_american_to_decimal(100), 2)
  expect_equal(pa_american_to_decimal(-100), 2)
  expect_equal(pa_american_to_decimal(150), 2.5)
  expect_equal(pa_american_to_decimal(-110), 1 + 100 / 110)
  expect_equal(pa_american_to_decimal(-200), 1.5)
})

test_that("decimal to american conversion is correct", {
  expect_equal(pa_decimal_to_american(2.5), 150)
  expect_equal(pa_decimal_to_american(2), 100)
  expect_equal(pa_decimal_to_american(1.5), -200)
})

test_that("conversions round trip", {
  am <- c(-350, -110, -101, 100, 125, 900)
  expect_equal(pa_decimal_to_american(pa_american_to_decimal(am)), am)
})

test_that("implied probability is 1 over decimal odds", {
  expect_equal(pa_implied_prob(2), 0.5)
  expect_equal(pa_implied_prob(4), 0.25)
  expect_equal(
    pa_implied_prob(-110, odds_format = "american"),
    110 / 210
  )
})

test_that("conversion input validation", {
  expect_error(pa_american_to_decimal(50), "American odds")
  expect_error(pa_decimal_to_american(0.9), "greater than 1")
  expect_error(pa_implied_prob(1), "greater than 1")
  expect_error(pa_american_to_decimal("x"), "numeric")
})

test_that("quoted overround agrees across formats and with devigging", {
  expect_equal(pa_hold(c(-110, -110), odds_format = "american"), 1 / 21)
  prices <- c(2.45, 3.40, 3.10)
  expect_identical(pa_hold(prices), attr(pa_devig(prices), "overround"))
  expect_equal(pa_hold(probs = c(0.48, 0.50)), -0.02)
  expect_equal(pa_hold(c(2, 2)), 0)
})

test_that("overround requires a complete market with valid probabilities", {
  expect_error(pa_hold(c(-110), odds_format = "american"), "at least two")
  expect_error(pa_hold(), "exactly one")
  expect_error(pa_hold(c(2, 2), c(0.5, 0.5)), "exactly one")
  expect_error(pa_hold(probs = c(0.5, NA_real_)), "between 0 and 1")
  expect_error(pa_hold(probs = c(0.5, 1)), "between 0 and 1")
})
