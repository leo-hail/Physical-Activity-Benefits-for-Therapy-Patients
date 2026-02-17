library(RSQLite)
library(dplyr)
library(ggplot2)
library(ggrepel)


con <- dbConnect(RSQLite::SQLite(), 
                 dbname = "C:/Users/Hailey/OneDrive/Desktop/CHIP 732 Project/Mental Health Database.db")
# RQ2: Screen Time + Work Hours vs Physical Activity

df2 <- dbGetQuery(con, "
WITH pa AS (
    SELECT 
        mh.country_id,
        c.country_name,
        AVG(mh.physical_activity_hours) AS avg_pa,
        AVG(mh.work_hours) AS avg_work
    FROM mental_health mh
    JOIN country_table c ON mh.country_id = c.country_id
    GROUP BY mh.country_id
),
screen AS (
    SELECT
        ml.country_id,
        c.country_name,
        AVG(ml.screen_time_per_day) AS avg_screen
    FROM mental_lifestyle ml
    JOIN country_table c ON ml.country_id = c.country_id
    GROUP BY ml.country_id
)
SELECT
    pa.country_name,
    pa.avg_pa,
    pa.avg_work,
    screen.avg_screen
FROM pa
JOIN screen USING (country_id);
")

# Correlations
cor(df2$avg_pa, df2$avg_work)       # physical activity vs work hours
cor(df2$avg_pa, df2$avg_screen)     # physical activity vs screen time

# Regression Model
model_rq2 <- lm(avg_pa ~ avg_work + avg_screen, data = df2)
summary(model_rq2)

# Visualization: Screen Time vs PA
ggplot(df2, aes(x = avg_screen, y = avg_pa)) +
  geom_point(size = 3, color = "darkgreen") +
  geom_smooth(method = "lm", se = TRUE) +
  geom_text_repel(aes(label = country_name), size = 3) +
  labs(
    title = "Screen Time vs Physical Activity (Country-Level)",
    x = "Average Screen Time",
    y = "Average Physical Activity Hours"
  ) +
  theme_minimal()

# Visualization: Work Hours vs PA
ggplot(df2, aes(x = avg_work, y = avg_pa)) +
  geom_point(size = 3, color = "firebrick") +
  geom_smooth(method = "lm", se = TRUE) +
  geom_text_repel(aes(label = country_name), size = 3) +
  labs(
    title = "Work Hours vs Physical Activity (Country-Level)",
    x = "Average Work Hours per Week",
    y = "Average Physical Activity Hours"
  ) +
  theme_minimal()


