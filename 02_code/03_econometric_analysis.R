# ==============================================================================
# SCRIPT: 03_econometric_analysis.R
# PURPOSE: Run primary regression specifications and heterogeneity analysis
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

cat("Data loaded successfully!\n\n")

# ==============================================================================
# 2. PRIMARY SPECIFICATION - SCHOOL EVASION (DROPOUT)
# ==============================================================================

cat("==============================================================================\n")
cat("PRIMARY SPECIFICATION: SCHOOL EVASION (DROPOUT)\n")
cat("==============================================================================\n\n")

# --- Year 3 Results ---
cat("YEAR 3 RESULTS\n")
cat("--------------------------------------\n")

# Filter data for Year 3 with non-missing outcomes
data_y3 <- data %>%
  filter(year == 3, !is.na(dropout))

# Model 1: Simple treatment effect
model_y3_simple <- feols(dropout ~ treatment,
                         data = data_y3,
                         cluster = ~school_id)

# Model 2: Add controls
model_y3_controls <- feols(dropout ~ treatment + sex + age_baseline + 
                            location + n_students_total,
                          data = data_y3,
                          cluster = ~school_id)

# Model 3: Add stratum fixed effects (pair fixed effects)
model_y3_fe <- feols(dropout ~ treatment + sex + age_baseline | stratum,
                     data = data_y3,
                     cluster = ~school_id)

cat("\nYear 3 - Simple Model:\n")
print(summary(model_y3_simple))

cat("\nYear 3 - With Controls:\n")
print(summary(model_y3_controls))

cat("\nYear 3 - With Stratum FE:\n")
print(summary(model_y3_fe))

# --- Year 5 Results ---
cat("\n\nYEAR 5 RESULTS\n")
cat("--------------------------------------\n")

# Filter data for Year 5
data_y5 <- data %>%
  filter(year == 5, !is.na(dropout))

# Model 1: Simple treatment effect
model_y5_simple <- feols(dropout ~ treatment,
                         data = data_y5,
                         cluster = ~school_id)

# Model 2: Add controls
model_y5_controls <- feols(dropout ~ treatment + sex + age_baseline + 
                            location + n_students_total,
                          data = data_y5,
                          cluster = ~school_id)

# Model 3: Add stratum fixed effects
model_y5_fe <- feols(dropout ~ treatment + sex + age_baseline | stratum,
                     data = data_y5,
                     cluster = ~school_id)

cat("\nYear 5 - Simple Model:\n")
print(summary(model_y5_simple))

cat("\nYear 5 - With Controls:\n")
print(summary(model_y5_controls))

cat("\nYear 5 - With Stratum FE:\n")
print(summary(model_y5_fe))

# ==============================================================================
# 3. HETEROGENEITY ANALYSIS BY GENDER
# ==============================================================================

cat("\n\n==============================================================================\n")
cat("HETEROGENEITY ANALYSIS: TREATMENT EFFECTS BY GENDER\n")
cat("==============================================================================\n\n")

# --- Year 3 Heterogeneity ---
cat("YEAR 3 - GENDER HETEROGENEITY\n")
cat("--------------------------------------\n")

# Create interaction term
model_y3_het <- feols(dropout ~ treatment + sex + treatment:sex + age_baseline | stratum,
                      data = data_y3,
                      cluster = ~school_id)

cat("\nYear 3 - Treatment x Gender Interaction:\n")
print(summary(model_y3_het))

# Calculate marginal effects
# Treatment effect for males (reference group)
te_males_y3 <- coef(model_y3_het)["treatment1"]

# Treatment effect for females (add interaction)
te_females_y3 <- coef(model_y3_het)["treatment1"] + 
                 coef(model_y3_het)["treatment1:sexFemale"]

cat("\nMarginal Effects (Year 3):\n")
cat("  Treatment effect for Males:", round(te_males_y3, 4), "\n")
cat("  Treatment effect for Females:", round(te_females_y3, 4), "\n")

# --- Year 5 Heterogeneity ---
cat("\n\nYEAR 5 - GENDER HETEROGENEITY\n")
cat("--------------------------------------\n")

model_y5_het <- feols(dropout ~ treatment + sex + treatment:sex + age_baseline | stratum,
                      data = data_y5,
                      cluster = ~school_id)

cat("\nYear 5 - Treatment x Gender Interaction:\n")
print(summary(model_y5_het))

# Calculate marginal effects
te_males_y5 <- coef(model_y5_het)["treatment1"]
te_females_y5 <- coef(model_y5_het)["treatment1"] + 
                 coef(model_y5_het)["treatment1:sexFemale"]

cat("\nMarginal Effects (Year 5):\n")
cat("  Treatment effect for Males:", round(te_males_y5, 4), "\n")
cat("  Treatment effect for Females:", round(te_females_y5, 4), "\n")

# ==============================================================================
# 4. SECONDARY OUTCOMES
# ==============================================================================

cat("\n\n==============================================================================\n")
cat("SECONDARY OUTCOMES\n")
cat("==============================================================================\n\n")

# --- Teen Pregnancy (Females only) ---
cat("TEEN PREGNANCY (FEMALES ONLY)\n")
cat("--------------------------------------\n")

# Year 3
data_y3_females <- data_y3 %>% filter(sex == "Female", !is.na(pregnant))

model_preg_y3 <- feols(pregnant ~ treatment + age_baseline | stratum,
                       data = data_y3_females,
                       cluster = ~school_id)

cat("\nYear 3 - Teen Pregnancy:\n")
print(summary(model_preg_y3))

# Year 5
data_y5_females <- data_y5 %>% filter(sex == "Female", !is.na(pregnant))

model_preg_y5 <- feols(pregnant ~ treatment + age_baseline | stratum,
                       data = data_y5_females,
                       cluster = ~school_id)

cat("\nYear 5 - Teen Pregnancy:\n")
print(summary(model_preg_y5))

# --- Early Marriage ---
cat("\n\nEARLY MARRIAGE\n")
cat("--------------------------------------\n")

# Year 3
data_y3_marriage <- data_y3 %>% filter(!is.na(married))

model_marriage_y3 <- feols(married ~ treatment + sex + age_baseline | stratum,
                           data = data_y3_marriage,
                           cluster = ~school_id)

cat("\nYear 3 - Early Marriage:\n")
print(summary(model_marriage_y3))

# Year 5
data_y5_marriage <- data_y5 %>% filter(!is.na(married))

model_marriage_y5 <- feols(married ~ treatment + sex + age_baseline | stratum,
                           data = data_y5_marriage,
                           cluster = ~school_id)

cat("\nYear 5 - Early Marriage:\n")
print(summary(model_marriage_y5))

# Heterogeneity for marriage by gender
model_marriage_y5_het <- feols(married ~ treatment + sex + treatment:sex + age_baseline | stratum,
                               data = data_y5_marriage,
                               cluster = ~school_id)

cat("\nYear 5 - Marriage (Gender Heterogeneity):\n")
print(summary(model_marriage_y5_het))

# ==============================================================================
# 5. CREATE REGRESSION TABLES
# ==============================================================================

cat("\n\nCreating regression tables...\n")

# Main results table - Dropout
main_models <- list(
  "Y3 Simple" = model_y3_simple,
  "Y3 Controls" = model_y3_controls,
  "Y3 FE" = model_y3_fe,
  "Y5 Simple" = model_y5_simple,
  "Y5 Controls" = model_y5_controls,
  "Y5 FE" = model_y5_fe
)

# Save regression table
modelsummary(main_models,
             output = "01_data_derived/regression_table_main.txt",
             stars = c('*' = .1, '**' = .05, '***' = .01),
             gof_map = c("nobs", "r.squared", "FE: stratum"))

modelsummary(main_models,
             output = "01_data_derived/regression_table_main.html",
             stars = c('*' = .1, '**' = .05, '***' = .01),
             title = "Treatment Effects on School Dropout")

# Heterogeneity table
het_models <- list(
  "Dropout Y3" = model_y3_het,
  "Dropout Y5" = model_y5_het,
  "Marriage Y5" = model_marriage_y5_het
)

modelsummary(het_models,
             output = "01_data_derived/regression_table_heterogeneity.txt",
             stars = c('*' = .1, '**' = .05, '***' = .01))

modelsummary(het_models,
             output = "01_data_derived/regression_table_heterogeneity.html",
             stars = c('*' = .1, '**' = .05, '***' = .01),
             title = "Heterogeneous Treatment Effects by Gender")

# Secondary outcomes table
secondary_models <- list(
  "Pregnancy Y3" = model_preg_y3,
  "Pregnancy Y5" = model_preg_y5,
  "Marriage Y3" = model_marriage_y3,
  "Marriage Y5" = model_marriage_y5
)

modelsummary(secondary_models,
             output = "01_data_derived/regression_table_secondary.txt",
             stars = c('*' = .1, '**' = .05, '***' = .01))

modelsummary(secondary_models,
             output = "01_data_derived/regression_table_secondary.html",
             stars = c('*' = .1, '**' = .05, '***' = .01),
             title = "Secondary Outcomes: Teen Pregnancy and Early Marriage")

# ==============================================================================
# 6. SAVE ALL MODELS
# ==============================================================================

cat("\nSaving model objects...\n")

# Save all models for use in report
all_models <- list(
  # Primary outcome models
  dropout_y3_simple = model_y3_simple,
  dropout_y3_controls = model_y3_controls,
  dropout_y3_fe = model_y3_fe,
  dropout_y5_simple = model_y5_simple,
  dropout_y5_controls = model_y5_controls,
  dropout_y5_fe = model_y5_fe,
  
  # Heterogeneity models
  dropout_y3_het = model_y3_het,
  dropout_y5_het = model_y5_het,
  
  # Secondary outcomes
  pregnancy_y3 = model_preg_y3,
  pregnancy_y5 = model_preg_y5,
  marriage_y3 = model_marriage_y3,
  marriage_y5 = model_marriage_y5,
  marriage_y5_het = model_marriage_y5_het
)

saveRDS(all_models, "01_data_derived/regression_models.rds")

# Save key results summary
results_summary <- data.frame(
  outcome = c("Dropout Y3", "Dropout Y5", "Pregnancy Y3", "Pregnancy Y5", 
              "Marriage Y3", "Marriage Y5"),
  treatment_effect = c(
    coef(model_y3_fe)["treatment1"],
    coef(model_y5_fe)["treatment1"],
    coef(model_preg_y3)["treatment1"],
    coef(model_preg_y5)["treatment1"],
    coef(model_marriage_y3)["treatment1"],
    coef(model_marriage_y5)["treatment1"]
  ),
  se = c(
    se(model_y3_fe)["treatment1"],
    se(model_y5_fe)["treatment1"],
    se(model_preg_y3)["treatment1"],
    se(model_preg_y5)["treatment1"],
    se(model_marriage_y3)["treatment1"],
    se(model_marriage_y5)["treatment1"]
  ),
  p_value = c(
    pvalue(model_y3_fe)["treatment1"],
    pvalue(model_y5_fe)["treatment1"],
    pvalue(model_preg_y3)["treatment1"],
    pvalue(model_preg_y5)["treatment1"],
    pvalue(model_marriage_y3)["treatment1"],
    pvalue(model_marriage_y5)["treatment1"]
  )
) %>%
  mutate(
    ci_lower = treatment_effect - 1.96 * se,
    ci_upper = treatment_effect + 1.96 * se,
    significant = p_value < 0.05
  )

write_csv(results_summary, "01_data_derived/results_summary.csv")

cat("\n==============================================================================\n")
cat("ECONOMETRIC ANALYSIS COMPLETE!\n")
cat("==============================================================================\n")
cat("Results saved to 01_data_derived/\n")
cat("- regression_models.rds (all model objects)\n")
cat("- regression_table_main.txt/html\n")
cat("- regression_table_heterogeneity.txt/html\n")
cat("- regression_table_secondary.txt/html\n")
cat("- results_summary.csv\n")
cat("==============================================================================\n")
