# ==============================================================================
# SCRIPT: 02_descriptive_analysis.R
# PURPOSE: Conduct balance checks and attrition analysis
# AUTHOR: Research Team
# DATE: December 2025
# ==============================================================================

# Clear environment
rm(list = ls())

# Load required packages
library(tidyverse)
library(fixest)
library(modelsummary)

# Set working directory - when called from master script, already correct
# When run standalone, try to navigate to project root
if (!dir.exists("01_data_derived")) {
  if (dir.exists("../01_data_derived")) {
    setwd("..")
  } else {
    stop("Cannot find project root. Please run from pre_doc directory or use 00_run_all.R")
  }
}

# ==============================================================================
# 1. LOAD CLEANED DATA
# ==============================================================================

cat("Loading cleaned data...\n")

# Load the cleaned dataset
data <- readRDS("01_data_derived/cleaned_data.rds")
schools <- readRDS("01_data_derived/schools_clean.rds")

cat("Data loaded successfully!\n\n")

# ==============================================================================
# 2. BASELINE BALANCE CHECKS
# ==============================================================================

cat("==============================================================================\n")
cat("BASELINE BALANCE CHECKS\n")
cat("==============================================================================\n\n")

# Create baseline student-level data (one observation per student)
baseline_data <- data %>%
  filter(year == 3) %>%  # Use year 3 to ensure we have one obs per student
  distinct(student_id, .keep_all = TRUE)

# --- School-level balance checks ---
cat("SCHOOL-LEVEL CHARACTERISTICS\n")
cat("--------------------------------------\n")

# Variables to check balance on
school_vars <- c("n_teachers", "n_teachers_fem", "female_head_teacher",
                 "n_students_total", "pct_students_fem", "n_schools_2km",
                 "av_teacher_age", "av_student_score", "n_latrines")

# Create balance table
balance_school <- schools %>%
  group_by(treatment_label) %>%
  summarise(
    across(all_of(school_vars), 
           list(mean = ~mean(.x, na.rm = TRUE),
                sd = ~sd(.x, na.rm = TRUE)),
           .names = "{.col}_{.fn}"),
    n_schools = n()
  )

# Calculate differences and p-values
balance_results_school <- list()

for(var in school_vars) {
  # Run regression with clustering at school level (using stratum as FE)
  formula_str <- paste0(var, " ~ treatment")
  
  tryCatch({
    model <- feols(as.formula(formula_str), 
                   data = schools,
                   cluster = ~school_id)
    
    balance_results_school[[var]] <- list(
      variable = var,
      control_mean = mean(schools[[var]][schools$treatment == 0], na.rm = TRUE),
      treatment_mean = mean(schools[[var]][schools$treatment == 1], na.rm = TRUE),
      difference = coef(model)["treatment1"],
      p_value = pvalue(model)["treatment1"],
      n_obs = nobs(model)
    )
  }, error = function(e) {
    balance_results_school[[var]] <- list(
      variable = var,
      control_mean = mean(schools[[var]][schools$treatment == 0], na.rm = TRUE),
      treatment_mean = mean(schools[[var]][schools$treatment == 1], na.rm = TRUE),
      difference = NA,
      p_value = NA,
      n_obs = sum(!is.na(schools[[var]]))
    )
  })
}

# Convert to dataframe
balance_table_school <- bind_rows(balance_results_school) %>%
  mutate(
    p_value_star = case_when(
      p_value < 0.01 ~ "***",
      p_value < 0.05 ~ "**",
      p_value < 0.10 ~ "*",
      TRUE ~ ""
    )
  )

print(balance_table_school)

# --- Student-level balance checks ---
cat("\n\nSTUDENT-LEVEL CHARACTERISTICS\n")
cat("--------------------------------------\n")

# Check gender balance
gender_balance <- baseline_data %>%
  group_by(treatment_label, sex) %>%
  summarise(n = n(), .groups = "drop") %>%
  group_by(treatment_label) %>%
  mutate(pct = n / sum(n) * 100)

print(gender_balance)

# Check age balance
age_balance <- baseline_data %>%
  group_by(treatment_label) %>%
  summarise(
    mean_age = mean(age_baseline, na.rm = TRUE),
    sd_age = sd(age_baseline, na.rm = TRUE),
    n = sum(!is.na(age_baseline))
  )

cat("\nAge at baseline:\n")
print(age_balance)

# Test age difference with clustering
age_model <- feols(age_baseline ~ treatment, 
                   data = baseline_data,
                   cluster = ~school_id)

cat("\nAge difference (p-value):", pvalue(age_model)["treatment1"], "\n")

# ==============================================================================
# 3. ATTRITION ANALYSIS
# ==============================================================================

cat("\n==============================================================================\n")
cat("ATTRITION ANALYSIS\n")
cat("==============================================================================\n\n")

# Create response indicators for each follow-up wave
attrition_data <- data %>%
  mutate(
    # Response indicator (not missing outcome data)
    responded = as.numeric(!is.na(dropout))
  )

# Calculate response rates by treatment and year
response_rates <- attrition_data %>%
  group_by(treatment_label, year) %>%
  summarise(
    n_students = n(),
    n_responded = sum(responded, na.rm = TRUE),
    response_rate = mean(responded, na.rm = TRUE) * 100,
    .groups = "drop"
  )

cat("RESPONSE RATES BY TREATMENT AND YEAR\n")
cat("--------------------------------------\n")
print(response_rates)

# Test for differential attrition - Year 3
cat("\n\nDIFFERENTIAL ATTRITION TEST - YEAR 3\n")
cat("--------------------------------------\n")

attrition_year3 <- attrition_data %>%
  filter(year == 3)

attrition_model_y3 <- feols(responded ~ treatment, 
                            data = attrition_year3,
                            cluster = ~school_id)

cat("Treatment effect on response rate (Year 3):\n")
print(summary(attrition_model_y3))

# Test for differential attrition - Year 5
cat("\n\nDIFFERENTIAL ATTRITION TEST - YEAR 5\n")
cat("--------------------------------------\n")

attrition_year5 <- attrition_data %>%
  filter(year == 5)

attrition_model_y5 <- feols(responded ~ treatment, 
                            data = attrition_year5,
                            cluster = ~school_id)

cat("Treatment effect on response rate (Year 5):\n")
print(summary(attrition_model_y5))

# ==============================================================================
# 4. DESCRIPTIVE STATISTICS - OUTCOMES
# ==============================================================================

cat("\n==============================================================================\n")
cat("DESCRIPTIVE STATISTICS - OUTCOMES\n")
cat("==============================================================================\n\n")

# Summary statistics for main outcomes by treatment status
outcome_stats <- data %>%
  filter(!is.na(dropout)) %>%
  group_by(treatment_label, year) %>%
  summarise(
    n = n(),
    dropout_rate = mean(dropout, na.rm = TRUE) * 100,
    married_rate = mean(married, na.rm = TRUE) * 100,
    pregnancy_rate = mean(pregnant, na.rm = TRUE) * 100,
    .groups = "drop"
  )

cat("OUTCOME RATES BY TREATMENT AND YEAR\n")
cat("--------------------------------------\n")
print(outcome_stats)

# By gender
outcome_stats_gender <- data %>%
  filter(!is.na(dropout)) %>%
  group_by(treatment_label, sex, year) %>%
  summarise(
    n = n(),
    dropout_rate = mean(dropout, na.rm = TRUE) * 100,
    married_rate = mean(married, na.rm = TRUE) * 100,
    pregnancy_rate = mean(pregnant, na.rm = TRUE) * 100,
    .groups = "drop"
  )

cat("\n\nOUTCOME RATES BY TREATMENT, GENDER, AND YEAR\n")
cat("--------------------------------------\n")
print(outcome_stats_gender)

# ==============================================================================
# 5. SAVE RESULTS
# ==============================================================================

cat("\n\nSaving results...\n")

# Save balance table
write_csv(balance_table_school, "01_data_derived/balance_table_school.csv")

# Save response rates
write_csv(response_rates, "01_data_derived/response_rates.csv")

# Save outcome statistics
write_csv(outcome_stats, "01_data_derived/outcome_descriptives.csv")
write_csv(outcome_stats_gender, "01_data_derived/outcome_descriptives_gender.csv")

# Save models for later use
balance_models <- list(
  age_balance = age_model,
  attrition_year3 = attrition_model_y3,
  attrition_year5 = attrition_model_y5
)

saveRDS(balance_models, "01_data_derived/balance_attrition_models.rds")

cat("\n==============================================================================\n")
cat("DESCRIPTIVE ANALYSIS COMPLETE!\n")
cat("==============================================================================\n")
cat("Results saved to 01_data_derived/\n")
cat("- balance_table_school.csv\n")
cat("- response_rates.csv\n")
cat("- outcome_descriptives.csv\n")
cat("- outcome_descriptives_gender.csv\n")
cat("==============================================================================\n")
