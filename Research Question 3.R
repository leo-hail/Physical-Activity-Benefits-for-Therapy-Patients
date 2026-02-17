library(RSQLite)
library(dplyr)
library(ggplot2)
library(ggrepel)


con <- dbConnect(RSQLite::SQLite(), 
                 dbname = "C:/Users/Hailey/OneDrive/Desktop/CHIP 732 Project/Mental Health Database.db")
# RQ2: Screen Time + Work Hours vs Physical Activity

df3 <- dbGetQuery(con, "
WITH pa AS (
    SELECT 
        mh.country_id,
        c.country_name,
        AVG(mh.physical_activity_hours) AS avg_pa
    FROM mental_health mh
    JOIN country_table c ON mh.country_id = c.country_id
    GROUP BY mh.country_id
),
happy AS (
    SELECT 
        ml.country_id,
        c.country_name,
        AVG(ml.happiness_score) AS avg_happiness,
        AVG(CASE 
            WHEN ml.stress_level = 'Low' THEN 1
            WHEN ml.stress_level = 'Medium' THEN 2
            WHEN ml.stress_level = 'High' THEN 3
        END) AS avg_stress
    FROM mental_lifestyle ml
    JOIN country_table c ON ml.country_id = c.country_id
    GROUP BY ml.country_id
)
SELECT
    pa.country_name,
    pa.avg_pa,
    happy.avg_happiness,
    happy.avg_stress
FROM pa
JOIN happy USING (country_id);
")
cor(df3$avg_pa, df3$avg_happiness)       # physical activity vs happiness

#Physical Activity vs Happiness
ggplot(df3, aes(x = avg_pa, y = avg_happiness)) +
  geom_point(size = 3, color = "purple") +
  geom_smooth(method = "lm", se = TRUE) +
  geom_text_repel(aes(label = country_name), size = 3) +
  labs(
    title = "Physical Activity vs Happiness by Country",
    x = "Average Physical Activity Hours",
    y = "Average Happiness Score"
  ) +
  theme_minimal()
