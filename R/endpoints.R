#' List available sports
#'
#' Fetches the sports catalog. Each row has the sport `key` (which the
#' other request functions take as their `sport` argument), a display
#' `title`, a `group`, and an `active` flag.
#'
#' @param all Logical, include inactive and out-of-season sports.
#'   Ignored in sandbox mode.
#' @param sandbox Logical or `NULL`. `TRUE` uses the keyless sandbox
#'   endpoint, `FALSE` the live endpoint, `NULL` (default) defers to the
#'   global [pa_sandbox()] toggle.
#' @return A data frame of sports.
#' @export
#' @examples
#' \donttest{
#' sports <- pa_sports(sandbox = TRUE)
#' sports$key
#' }
pa_sports <- function(all = FALSE, sandbox = NULL) {
  sandbox <- pa_sandbox_enabled(sandbox)
  query <- if (sandbox) list() else list(all = if (isTRUE(all)) TRUE)
  pa_request(pa_sports_prefix(sandbox), query, sandbox = sandbox)
}

#' Get game odds across sportsbooks
#'
#' Fetches current odds for a sport. The response uses the same event
#' shape as The Odds API v4 (events containing `bookmakers`, each with
#' `markets`, each with `outcomes`). Validate the returned R structures,
#' identities and supported filters when migrating an existing client.
#'
#' In sandbox mode the endpoint is keyless and serves synthetic events;
#' prices follow `odds_format`.
#'
#' @param sport A sport key such as `"basketball_nba"` or a short league name
#'   such as `"nba"`, `"nfl"`, `"nhl"` or `"epl"`. See
#'   [pa_sports()].
#' @param regions Comma-separated regions string or character vector,
#'   default `"us"`.
#' @param markets Markets to include, e.g. `"h2h,spreads,totals"`.
#'   Character vectors are collapsed with commas.
#' @param odds_format `"decimal"` or `"american"`.
#' @param bookmakers Optional bookmaker keys to filter to.
#' @param event_ids Optional event ids to filter to (live mode only).
#' @param commence_time_from,commence_time_to Optional ISO 8601 bounds
#'   on event start time (live mode only).
#' @inheritParams pa_sports
#' @return A data frame of events with a `bookmakers` list-column.
#' @export
#' @examples
#' \donttest{
#' events <- pa_odds("basketball_nba", markets = "h2h", sandbox = TRUE)
#' events$home_team
#' }
pa_odds <- function(sport,
                    regions = "us",
                    markets = "h2h",
                    odds_format = c("decimal", "american"),
                    bookmakers = NULL,
                    event_ids = NULL,
                    commence_time_from = NULL,
                    commence_time_to = NULL,
                    sandbox = NULL) {
  sport <- pa_check_sport(sport)
  odds_format <- match.arg(odds_format)
  sandbox <- pa_sandbox_enabled(sandbox)
  query <- list(
    regions = regions,
    markets = markets,
    oddsFormat = odds_format,
    bookmakers = bookmakers
  )
  if (!sandbox) {
    query$eventIds <- event_ids
    query$commenceTimeFrom <- commence_time_from
    query$commenceTimeTo <- commence_time_to
  }
  events <- pa_request(
    c(pa_sports_prefix(sandbox), sport, "odds"),
    query,
    sandbox = sandbox
  )
  if (!sandbox && length(events) == 0L) {
    message(
      "No games came back for \"", sport, "\" with these filters. ",
      "pa_odds() lists games that have not started, so the list can be ",
      "empty during games or out of season. Check the key with pa_sports()."
    )
  }
  events
}

#' Get scores for events in a sport
#'
#' Check the completion flag before treating a score as a final result.
#' A score can be missing for a scheduled event. The live response's
#' `last_update` records when the response was built. The sandbox returns
#' fictional events and accepts no lookback or date-format options.
#'
#' @inheritParams pa_odds
#' @param days_from Optional whole number from 1 to 14. Where score history
#'   is available, requesting completed events over this lookback uses two
#'   credits instead of the base one credit.
#' @param date_format Live timestamps in ISO format (`"iso"`) or Unix
#'   seconds (`"unix"`).
#' @return A data frame with one row per returned event. The `scores`
#'   list-column holds team names and score values when available. An
#'   empty result has zero rows.
#' @export
#' @examples
#' \donttest{
#' games <- pa_scores("basketball_nba", sandbox = TRUE)
#' games[, c("id", "home_team", "away_team", "completed")]
#' }
pa_scores <- function(sport, days_from = NULL,
                      date_format = c("iso", "unix"), sandbox = NULL) {
  sport <- pa_check_sport(sport)
  sandbox <- pa_sandbox_enabled(sandbox)
  date_format <- match.arg(date_format)
  query <- list()
  if (!sandbox) {
    if (!is.null(days_from) &&
        !(is.numeric(days_from) && length(days_from) == 1L &&
          is.finite(days_from) && days_from >= 1 && days_from <= 14 &&
          days_from == trunc(days_from))) {
      stop("`days_from` must be a whole number from 1 to 14.", call. = FALSE)
    }
    query <- list(daysFrom = days_from, dateFormat = date_format)
  }
  events <- pa_request(c(pa_sports_prefix(sandbox), sport, "scores"), query,
                       sandbox = sandbox)
  if (length(events) == 0L) {
    timestamp <- if (sandbox || date_format == "iso") character() else numeric()
    return(data.frame(id = character(), sport_key = character(),
                      commence_time = timestamp, completed = logical(),
                      home_team = character(), away_team = character(),
                      scores = I(list()), last_update = timestamp))
  }
  events
}

#' Get player props as a flat table
#'
#' Fetches player props as a flat data frame of paired over/under
#' quotes: one row per bookmaker, player, and market, with `line`,
#' `over_price`, `under_price`, and implied probabilities. This is a
#' ParlayAPI extension endpoint (The Odds API has no flat-props shape).
#'
#' @inheritParams pa_odds
#' @param markets Optional prop market keys, e.g.
#'   `"player_points,player_rebounds"`.
#' @param player Optional player name filter (live mode only).
#' @param event_id Optional event id filter (live mode only).
#' @param limit,offset Pagination controls (live mode only).
#' @return A data frame of prop quotes.
#' @export
#' @examples
#' \donttest{
#' props <- pa_props("basketball_nba", sandbox = TRUE)
#' head(props[, c("bookmaker", "player_name", "market_key", "line")])
#' }
pa_props <- function(sport,
                     markets = NULL,
                     bookmakers = NULL,
                     player = NULL,
                     event_id = NULL,
                     odds_format = c("american", "decimal"),
                     limit = NULL,
                     offset = NULL,
                     sandbox = NULL) {
  sport <- pa_check_sport(sport)
  odds_format <- match.arg(odds_format)
  sandbox <- pa_sandbox_enabled(sandbox)
  query <- list(markets = markets, bookmakers = bookmakers)
  if (!sandbox) {
    query$player <- player
    query$eventId <- event_id
    query$oddsFormat <- odds_format
    query$limit <- limit
    query$offset <- offset
  }
  out <- pa_request(
    c(pa_sports_prefix(sandbox), sport, "props"),
    query,
    sandbox = sandbox
  )
  # The endpoint wraps rows in {sport_key, count, props}; return rows.
  if (is.list(out) && !is.null(out$props)) {
    if (!sandbox && length(out$props) == 0L && (is.null(offset) || offset == 0)) {
      message(
        "No player props came back for \"", sport, "\" with these filters. ",
        "The sport may be out of season or have no props listed yet. ",
        "Check the key with pa_sports()."
      )
    }
    return(out$props)
  }
  out
}

#' Look up archived odds by UTC game date
#'
#' Fetches available game odds for one sport and game date. Passing a
#' timestamp selects the date in its first ten characters. To reconstruct
#' what your application knew at a particular time, use a log that retains
#' each quote and when your application received it.
#'
#' Requires an API key and a date within the plan's historical window.
#' Check the [archive coverage](https://parlay-api.com/historical-coverage)
#' for your sport and source before spending credits. Its date span can
#' contain gaps. The one-moneyline request below costs 10 credits. It can
#' return an empty result, which costs nothing. The Free plan looks back
#' 48 hours; longer windows are on paid plans.
#' There is no sandbox equivalent.
#'
#' @inheritParams pa_odds
#' @param sandbox Use `FALSE` for an archive request. With `NULL`, the
#'   global [pa_sandbox()] setting applies. When sandbox mode is enabled,
#'   this function stops before making a request.
#' @param date Character string with the intended UTC game date in
#'   `YYYY-MM-DD` format. Convert local times to UTC before choosing the date.
#' @return Parsed archive results with available events, bookmakers, markets
#'   and outcomes. The result can be empty.
#' @export
#' @examples
#' \dontrun{
#' # Yesterday (UTC) is inside every plan's window, Free included.
#' games <- pa_historical(
#'   "basketball_nba",
#'   date = format(Sys.time() - 86400, "%Y-%m-%d", tz = "UTC"),
#'   regions = "us",
#'   markets = "h2h",
#'   sandbox = FALSE
#' )
#' }
pa_historical <- function(sport,
                          date,
                          regions = "us",
                          markets = "h2h",
                          odds_format = c("decimal", "american"),
                          sandbox = NULL) {
  sport <- pa_check_sport(sport)
  odds_format <- match.arg(odds_format)
  if (pa_sandbox_enabled(sandbox)) {
    stop(
      "Historical endpoints have no sandbox equivalent. ",
      "Call pa_historical() with sandbox = FALSE and an API key.",
      call. = FALSE
    )
  }
  pa_request(
    c("v1", "historical", "sports", sport, "odds"),
    list(
      date = date,
      regions = regions,
      markets = markets,
      oddsFormat = odds_format
    )
  )
}

#' Get historical closing odds
#'
#' Fetches historical closing lines for model calibration and CLV analysis.
#' Available books, markets and dates depend on the dataset and account.
#' Requires an API key; errors in sandbox mode.
#'
#' @inheritParams pa_odds
#' @param sandbox Use `FALSE` for an archive request. With `NULL`, the
#'   global [pa_sandbox()] setting applies. When sandbox mode is enabled,
#'   this function stops before making a request.
#' @param season Optional season filter, e.g. `"2023"`.
#' @param date Optional single date filter (`"YYYY-MM-DD"`).
#' @param date_from,date_to Optional date range filters.
#' @param player Optional player name filter for prop closing lines.
#' @return Parsed closing-lines data.
#' @export
#' @examples
#' \dontrun{
#' # Yesterday (UTC) is inside every plan's window, Free included.
#' closes <- pa_closing_odds(
#'   "basketball_nba",
#'   markets = "h2h",
#'   date = format(Sys.time() - 86400, "%Y-%m-%d", tz = "UTC"),
#'   sandbox = FALSE
#' )
#' }
pa_closing_odds <- function(sport,
                            markets = "h2h",
                            bookmakers = NULL,
                            season = NULL,
                            date = NULL,
                            date_from = NULL,
                            date_to = NULL,
                            player = NULL,
                            odds_format = c("american", "decimal"),
                            sandbox = NULL) {
  sport <- pa_check_sport(sport)
  odds_format <- match.arg(odds_format)
  if (pa_sandbox_enabled(sandbox)) {
    stop(
      "Historical endpoints have no sandbox equivalent. ",
      "Call pa_closing_odds() with sandbox = FALSE and an API key.",
      call. = FALSE
    )
  }
  pa_request(
    c("v1", "historical", "sports", sport, "closing-odds"),
    list(
      markets = markets,
      bookmakers = bookmakers,
      season = season,
      date = date,
      dateFrom = date_from,
      dateTo = date_to,
      player = player,
      oddsFormat = odds_format
    )
  )
}
