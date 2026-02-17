import pandas as pd

# ======================================
# 1. LOAD THE RAW CSV FILES
# ======================================
mh = pd.read_csv("Mental Health.csv")
ml = pd.read_csv("Mental and Lifestyle.csv")

# ======================================
# 2. STANDARDIZE COLUMN NAMES
# ======================================
mh.columns = mh.columns.str.lower().str.replace(" ", "_")
ml.columns = ml.columns.str.lower().str.replace(" ", "_")

# ======================================
# 3. DROP UNNEEDED COLUMNS
# ======================================

# Mental Health columns to drop
mh_drop = [
    "user_id",
    "occupation",
    "mental_health_condition",
    "severity",
    "consultation_history",
    "stress_level"
]
mh = mh.drop(columns=mh_drop, errors="ignore")

# Mental Lifestyle columns to drop
ml_drop = [
    "exercise_level",
    "sleep_hours",
    "diet_type",
    "work_hours_per_week",
]
ml = ml.drop(columns=ml_drop, errors="ignore")

# ======================================
# 4. RENAME COLUMNS TO MATCH FINAL SCHEMA
# ======================================
ml = ml.rename(columns={
    "screen_time_per_day_(hours)": "screen_time_per_day",
    "social_interaction_score": "social_interaction"
})

# ======================================
# 5. ADD PRIMARY KEYS (seq_id)
# ======================================
mh["seq1_id"] = range(1, len(mh) + 1)
ml["seq2_id"] = range(1, len(ml) + 1)

# ======================================
# 6. CREATE COUNTRY TABLE
# ======================================
# Extract unique countries from both datasets
all_countries = pd.concat([mh["country"], ml["country"]]).unique()

country_df = pd.DataFrame({
    "country_name": all_countries
})

# Assign numeric country_id
country_df["country_id"] = pd.factorize(country_df["country_name"])[0] + 1

# Save country table
country_df.to_csv("country_table.csv", index=False)

# ======================================
# 7. MERGE country_id INTO BOTH DATASETS
# ======================================
mh = mh.merge(country_df, left_on="country", right_on="country_name")
ml = ml.merge(country_df, left_on="country", right_on="country_name")

# Remove the duplicate country name columns
mh = mh.drop(columns=["country", "country_name"])
ml = ml.drop(columns=["country", "country_name"])

# ======================================
# 8. SAVE CLEANED DATASETS
# ======================================
mh.to_csv("cleaned_mental_health.csv", index=False)
ml.to_csv("cleaned_mental_lifestyle.csv", index=False)

print("Cleaning complete! Files saved:")
print("cleaned_mental_health.csv")
print("cleaned_mental_lifestyle.csv")
print("country_table.csv")
