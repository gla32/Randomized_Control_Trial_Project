# ==============================================================================
# SCRIPT: 01_data_processing.R
# PURPOSE: Load, merge, and clean data for Education RCT Impact Evaluation
# AUTHOR: Research Team
# DATE: December 2025
# ==============================================================================

# Clear environment
rm(list = ls())

# Load required packages
library(tidyverse)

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
# 1. LOAD RAW DATA
# ==============================================================================

cat("Loading raw data files...\n")

# Load schools data
schools <- read_csv("Raw data/schools.csv", show_col_types = FALSE)

# Load student baseline data
student_baseline <- read_csv("Raw data/student_baseline.csv", show_col_types = FALSE)

# Load student follow-up data
student_followups <- read_csv("Raw data/student_follow_ups.csv", show_col_types = FALSE)

# Load school visits log (for reference)
school_visits <- read_csv("Raw data/school_visits_log.csv", show_col_types = FALSE)

cat("Data loaded successfully!\n")
cat("  Schools:", nrow(schools), "\n")
cat("  Students (baseline):", nrow(student_baseline), "\n")
cat("  Follow-up observations:", nrow(student_followups), "\n")

# ==============================================================================
# 2. DATA CLEANING AND PREPARATION
# ==============================================================================

cat("\nCleaning and preparing data...\n")

# --- Clean Schools Data ---
schools_clean <- schools %>%
  mutate(
    # Create treatment indicator (already exists as 1/0)
    treatment = as.factor(treatment),
    treatment_label = ifelse(treatment == 1, "Treatment", "Control"),
    
    # Location variable
    location = factor(location, levels = c(1, 2), labels = c("Urban", "Rural")),
    
    # Handle missing values (coded as -99) in school characteristics
    av_teacher_age = ifelse(av_teacher_age == -99, NA, av_teacher_age),
    av_student_score = ifelse(av_student_score == -99, NA, av_student_score),
    n_latrines = ifelse(n_latrines == -99, NA, n_latrines),
    
    # Calculate total students and proportion female
    n_students_total = n_students_fem + n_students_male,
    pct_students_fem = n_students_fem / n_students_total * 100,
    pct_teachers_fem = n_teachers_fem / n_teachers * 100
  )

# --- Clean Student Baseline Data ---
student_baseline_clean <- student_baseline %>%
  mutate(
    # Create gender variable
    sex = factor(sex, levels = c(1, 2), labels = c("Male", "Female")),
    
    # Handle missing year of birth (9999 = missing)
    yob = ifelse(yob == 9999, NA, yob),
    
    # Calculate age at baseline (assuming baseline year is 2008)
    age_baseline = ifelse(!is.na(yob), 2008 - yob, NA)
  )

# --- Clean Student Follow-up Data ---
student_followups_clean <- student_followups %>%
  mutate(
    # Handle -99 as missing for all outcomes
    died = ifelse(died == -99, NA, died),
    married = ifelse(married == -99, NA, married),
    children = ifelse(children == -99, NA, children),
    pregnant = ifelse(pregnant == -99, NA, pregnant),
    dropout = ifelse(dropout == -99, NA, dropout),
    
    # Create year indicators
    year_3 = ifelse(year == 3, 1, 0),
    year_5 = ifelse(year == 5, 1, 0)
  )

# ==============================================================================
# 3. MERGE DATASETS
# ==============================================================================

cat("\nMerging datasets...\n")

# Step 1: Merge student baseline with schools
merged_data <- student_baseline_clean %>%
  # Extract school_id from student_id (first digits before the student number)
  mutate(school_id = as.numeric(str_extract(as.character(student_id), "^\\d{1,3}"))) %>%
  left_join(schools_clean, by = "school_id")

# Step 2: Merge with follow-up data
final_data <- student_followups_clean %>%
  left_join(merged_data, by = c("school_id", "student_id"))

cat("Merge complete!\n")
cat("  Final dataset rows:", nrow(final_data), "\n")
cat("  Unique students:", length(unique(final_data$student_id)), "\n")
cat("  Unique schools:", length(unique(final_data$school_id)), "\n")

# ==============================================================================
# 4. CREATE ADDITIONAL VARIABLES
# ==============================================================================

cat("\nCreating additional variables...\n")

final_data <- final_data %>%
  mutate(
    # School evasion = dropout (this is the primary outcome)
    school_evasion = dropout,
    
    # Teen pregnancy (females only)
    teen_pregnancy = ifelse(sex == "Female", pregnant, NA),
    
    # Early marriage
    early_marriage = married,
    
    # Interaction terms for heterogeneity analysis
    treatment_x_female = as.numeric(treatment == 1 & sex == "Female"),
    treatment_x_male = as.numeric(treatment == 1 & sex == "Male")
  )

# ==============================================================================
# 5. DATA QUALITY CHECKS
# ==============================================================================

cat("\nPerforming data quality checks...\n")

# Check for duplicates
n_duplicates <- final_data %>%
  group_by(student_id, year) %>%
  filter(n() > 1) %>%
  nrow()

cat("  Duplicate student-year observations:", n_duplicates, "\n")

# Check missing data patterns
missing_summary <- final_data %>%
  summarise(
    missing_died = sum(is.na(died)),
    missing_married = sum(is.na(married)),
    missing_dropout = sum(is.na(dropout)),
    missing_pregnant = sum(is.na(pregnant)),
    missing_age = sum(is.na(age_baseline))
  )

cat("  Missing values:\n")
print(missing_summary)

# Check treatment balance
treatment_balance <- final_data %>%
  filter(year == 3) %>%
  group_by(treatment_label) %>%
  summarise(
    n_students = n(),
    n_schools = n_distinct(school_id)
  )

cat("\n  Treatment assignment:\n")
print(treatment_balance)

# ==============================================================================
# 6. SAVE CLEANED DATA
# ==============================================================================

cat("\nSaving cleaned data...\n")

# Save as RDS (R native format, preserves data types)
saveRDS(final_data, "01_data_derived/cleaned_data.rds")

# Also save as CSV for transparency
write_csv(final_data, "01_data_derived/cleaned_data.csv")

# Save schools data separately for reference
saveRDS(schools_clean, "01_data_derived/schools_clean.rds")
write_csv(schools_clean, "01_data_derived/schools_clean.csv")

cat("\nData processing complete!\n")
cat("Cleaned data saved to: 01_data_derived/cleaned_data.rds\n")

# ==============================================================================
# 7. CREATE DATA DOCUMENTATION
# ==============================================================================

# Summary statistics for documentation
data_summary <- list(
  n_observations = nrow(final_data),
  n_students = length(unique(final_data$student_id)),
  n_schools = length(unique(final_data$school_id)),
  years = unique(final_data$year),
  treatment_schools = sum(schools_clean$treatment == 1),
  control_schools = sum(schools_clean$treatment == 0),
  date_processed = Sys.time()
)

saveRDS(data_summary, "01_data_derived/data_summary.rds")

cat("\n==============================================================================\n")
cat("DATA PROCESSING SUMMARY\n")
cat("==============================================================================\n")
cat("Total observations:", data_summary$n_observations, "\n")
cat("Unique students:", data_summary$n_students, "\n")
cat("Unique schools:", data_summary$n_schools, "\n")
cat("Treatment schools:", data_summary$treatment_schools, "\n")
cat("Control schools:", data_summary$control_schools, "\n")
cat("Follow-up years:", paste(data_summary$years, collapse = ", "), "\n")
cat("==============================================================================\n")
