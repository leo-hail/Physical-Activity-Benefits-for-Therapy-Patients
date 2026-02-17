library(shiny)
library(DBI)
library(RSQLite)
library(plotly)

ui <- fluidPage(
  titlePanel("Exercise and Mental Health Dashboard"),
  sidebarLayout(
    sidebarPanel(
      selectInput("country", "Country:", choices = NULL),
      actionButton("update", "Update Plot")
    ),
    mainPanel(
      plotlyOutput("plot1")
    )
  )
)

server <- function(input, output, session) {
  
  # ---------------------------
  # 1. CONNECT TO SQLITE
  # ---------------------------
  con <- dbConnect(SQLite(), 
                   "C:/Users/Hailey/OneDrive/Desktop/CHIP 732 Project/Mental Health Database.db")
  
  # ---------------------------
  # 2. CREATE SQL VIEWS (OPTIONAL BUT ALLOWED)
  # ---------------------------
  dbExecute(con, "
    CREATE VIEW IF NOT EXISTS mh_country AS
    SELECT 
        country_id,
        AVG(age) AS avg_age,
        AVG(physical_activity_hours) AS avg_physical_activity,
        AVG(work_hours) AS avg_work_hours,
        AVG(stress_level) AS avg_stress
    FROM mental_health
    WHERE physical_activity_hours IS NOT NULL
    GROUP BY country_id;
  ")
  
  dbExecute(con, "
    CREATE VIEW IF NOT EXISTS ml_country AS
    SELECT 
        country_id,
        AVG(screen_time_per_day) AS avg_screen_time,
        AVG(happiness_score) AS avg_happiness,
        AVG(social_interaction) AS avg_social
    FROM mental_lifestyle
    WHERE happiness_score IS NOT NULL
    GROUP BY country_id;
  ")
  
  dbExecute(con, "
    CREATE VIEW IF NOT EXISTS combined_country AS
    SELECT 
        c.country_name,
        mh.avg_physical_activity,
        mh.avg_work_hours,
        mh.avg_stress,
        ml.avg_screen_time,
        ml.avg_happiness,
        ml.avg_social
    FROM mh_country mh
    JOIN ml_country ml 
        ON mh.country_id = ml.country_id
    JOIN country_table c 
        ON c.country_id = mh.country_id;
  ")
  
  # ---------------------------
  # 3. LOAD THE FINAL JOINED DATA
  # ---------------------------
  df <- dbGetQuery(con, "SELECT * FROM combined_country")
  
  # ---------------------------
  # 4. UPDATE COUNTRY DROPDOWN
  # ---------------------------
  updateSelectInput(session, "country", choices = df$country_name)
  
  # ---------------------------
  # 5. BUILD PLOT
  # ---------------------------
  output$plot1 <- renderPlotly({
    req(input$country)
    
    subset_df <- df[df$country_name == input$country, ]
    
    plot_ly(
      data = subset_df,
      x = ~avg_physical_activity,
      y = ~avg_happiness,
      type = "scatter",
      mode = "markers",
      marker = list(size = 12)
    ) %>%
      layout(
        xaxis = list(title = "Avg Physical Activity (hrs/day)"),
        yaxis = list(title = "Avg Happiness Score")
      )
  })
  
}

shinyApp(ui, server)








