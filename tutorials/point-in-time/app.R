library(shiny)
source("replay.R", local = TRUE)

log <- example_log()
ui <- fluidPage(
  tags$main(style = "max-width:48rem;margin:2rem auto;padding:0 1rem",
    h1("Which quote had arrived?"),
    p("A fictional basketball game has six quote messages. Pick a decision time to compare the home price the analyst had received with the price a backtest would assign using source timestamps alone."),
    radioButtons("second", "Decision time (UTC)",
                 choices = setNames(c(0, 4, 6, 7, 8, 9, 10, 11),
                                    paste0("14:00:", c("00", "04", "06", "07", "08", "09", "10", "11"))),
                 selected = 4, inline = TRUE),
    tags$div(`aria-live` = "polite", `aria-atomic` = "true",
      fluidRow(
        column(6, h2("Received by the analyst"), p(strong(textOutput("answer", inline = TRUE)))),
        column(6, h2("Source clock alone"), p(strong(textOutput("source_answer", inline = TRUE))))
      )
    ),
    p(textOutput("explanation", inline = TRUE)),
    h3("Messages received by the decision time"),
    tags$div(style = "overflow-x:auto;max-width:100%", role = "region",
             `aria-label` = "Received quote messages", tabindex = "0",
             tableOutput("arrivals")),
    p("Try this with an actual game. ",
      a("Inspect the public NBA preview",
        href = "https://parlay-api.com/try?utm_source=shinylive&utm_medium=r_tutorial&utm_campaign=r_clock_comparison",
        target = "_blank", rel = "noopener noreferrer"),
      " and record when your client receives the response. The market timestamp in the response is a separate observation.")
  )
)
server <- function(input, output, session) {
  cutoff <- reactive(example_start() + as.integer(input$second))
  display_quote <- function(row) {
    switch(row$state,
      quoted = sprintf("%.2f decimal", row$price),
      unseen = "No quote yet",
      withdrawn = "Withdrawn",
      conflict = "Conflicting messages"
    )
  }
  output$answer <- renderText(display_quote(quote_at(log, "home", cutoff())))
  output$source_answer <- renderText(display_quote(quote_at(log, "home", cutoff(), clock = "updated")))
  output$explanation <- renderText({
    switch(input$second,
      "0" = "The log contains later quotes. None had arrived when this decision was made.",
      "4" = "The 2.10 update was created at 14:00:03. It arrives two seconds after this decision.",
      "6" = "The 2.10 update arrives exactly at the cutoff and is now eligible.",
      "7" = "A delayed 1.85 message just arrived. Its source update is older than the 2.10 update.",
      "8" = "The source stamped a withdrawal at 14:00:08. The analyst still saw 2.10 until the message arrived one second later.",
      "9" = "The source withdrew the quote. Carrying 2.10 forward would invent an available price.",
      "10" = "The source stamped a new 1.97 quote at 14:00:10. The analyst still saw a withdrawal until 14:00:11.",
      "11" = "The source issued a new quote after the withdrawal."
    )
  })
  output$arrivals <- renderTable({
    rows <- log[log$received <= cutoff(), ]
    data.frame(Selection = rows$stream,
               Updated = format(rows$updated, "%H:%M:%S", tz = "UTC"),
               Received = format(rows$received, "%H:%M:%S", tz = "UTC"),
               State = rows$state, Price = rows$price)
  }, digits = 2, na = "—")
}
shinyApp(ui, server)
