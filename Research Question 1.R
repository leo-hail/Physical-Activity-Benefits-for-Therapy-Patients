library (RSQLite)
library(dplyr)
library(ggplot2)
library(ggrepel)


con <- dbConnect(RSQLite::SQLite(), 
 dbname = "C:/Users/Hailey/OneDrive/Desktop/CHIP 732 Project/Mental Health Database.db")

#research question 1


dbGetQuery(con, "SELECT COUNT(DISTINCT country_id) FROM mental_health;")
dbGetQuery(con, "SELECT COUNT(DISTINCT country_id) FROM mental_lifestyle;")

df1 <- dbGetQuery(con, "
WITH pa AS (
    SELECT 
        mh.country_id,
        c.country_name,
        AVG(mh.physical_activity_hours) AS avg_pa
    FROM mental_health mh
    JOIN country_table c ON mh.country_id = c.country_id
    WHERE mh.physical_activity_hours IS NOT NULL
    GROUP BY mh.country_id
),
stress AS (
    SELECT 
        ml.country_id,
        AVG(CASE 
            WHEN ml.stress_level = 'Low' THEN 1
            WHEN ml.stress_level = 'Moderate' THEN 2
            WHEN ml.stress_level = 'High' THEN 3
        END) AS avg_stress
    FROM mental_lifestyle ml
    WHERE ml.stress_level IS NOT NULL
    GROUP BY ml.country_id
)
SELECT 
    pa.country_name,
    pa.avg_pa,
    stress.avg_stress
FROM pa
JOIN stress ON pa.country_id = stress.country_id;
")

cor(df1$avg_pa, df1$avg_stress)



ggplot(df1, aes(x = avg_pa, y = avg_stress)) +
  geom_point(size = 3, color = "steelblue") +
  geom_smooth(method = "lm", se = TRUE) +
  geom_text_repel(aes(label = country_name),
                  size = 3,
                  max.overlaps = 20) +
  labs(
    title = "Physical Activity vs Stress by Country",
    x = "Average Physical Activity Hours",
    y = "Average Stress Level"
  ) +
  theme_minimal()




