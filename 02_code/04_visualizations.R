# ==============================================================================
# SCRIPT: 04_visualizations.R
# PURPOSE: Create visualizations for the report
# AUTHOR: Research Team
# DATE: December 2025
# ==============================================================================

# Clear environment
rm(list = ls())

# Load required packages
library(tidyverse)
library(ggplot2)

# Set working directory - when called from master script, already correct
# When run standalone, try to navigate to project root
if (!dir.exists("01_data_derived")) {
  if (dir.exists("../01_data_derived")) {
    setwd("..")
  } else {
    stop("Cannot find project root. Please run from pre_doc directory or use 00_run_all.R")
  }
}

# Set theme for all plots
theme_set(theme_minimal(base_size = 12) +
          theme(plot.title = element_text(face = "bold", size = 14),
                plot.subtitle = element_text(size = 11),
                legend.position = "bottom"))

# ==============================================================================
# 1. LOAD DATA
# ==============================================================================

cat("Loading data...\n")

data <- readRDS("01_data_derived/cleaned_data.rds")
results <- read_csv("01_data_derived/results_summary.csv", show_col_types = FALSE)

# ==============================================================================
# 2. MAIN FIGURE: DROPOUT RATES BY TREATMENT AND GENDER
# ==============================================================================

cat("Creating main visualization: Dropout rates by treatment and gender...\n")

# Calculate dropout rates
dropout_rates <- data %>%
  filter(!is.na(dropout)) %>%
  group_by(treatment_label, sex, year) %>%
  summarise(
    dropout_rate = mean(dropout, na.rm = TRUE) * 100,
    n = n(),
    se = sqrt(dropout_rate * (100 - dropout_rate) / n),
    .groups = "drop"
  ) %>%
  mutate(
    year_label = paste("Year", year)
  )

# Create grouped bar chart
p1 <- ggplot(dropout_rates, aes(x = sex, y = dropout_rate, fill = treatment_label)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.7) +
  geom_errorbar(aes(ymin = dropout_rate - 1.96*se, ymax = dropout_rate + 1.96*se),
                position = position_dodge(width = 0.8), width = 0.3, alpha = 0.7) +
  facet_wrap(~year_label) +
  scale_fill_manual(values = c("Control" = "#E69F00", "Treatment" = "#56B4E9"),
                    name = "Group") +
  labs(
    title = "School Dropout Rates by Treatment Status and Gender",
    subtitle = "Error bars show 95% confidence intervals",
    x = "Gender",
    y = "Dropout Rate (%)"
  ) +
  theme(legend.position = "bottom")

# Save plot
ggsave("03_report/figure_dropout_by_gender.png", p1, 
       width = 10, height = 6, dpi = 300)

cat("  Saved: 03_report/figure_dropout_by_gender.png\n")

# ==============================================================================
# 3. TREATMENT EFFECTS VISUALIZATION
# ==============================================================================

cat("Creating treatment effects visualization...\n")

# Create coefficient plot
results_plot <- results %>%
  mutate(
    outcome_label = factor(outcome, 
                          levels = c("Dropout Y3", "Dropout Y5", 
                                   "Pregnancy Y3", "Pregnancy Y5",
                                   "Marriage Y3", "Marriage Y5"),
                          labels = c("School Dropout\n(Year 3)", "School Dropout\n(Year 5)",
                                   "Teen Pregnancy\n(Year 3)", "Teen Pregnancy\n(Year 5)",
                                   "Early Marriage\n(Year 3)", "Early Marriage\n(Year 5)"))
  )

p2 <- ggplot(results_plot, aes(x = outcome_label, y = treatment_effect)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_point(size = 3, color = "#0072B2") +
  geom_errorbar(aes(ymin = ci_lower, ymax = ci_upper), width = 0.2, color = "#0072B2") +
  coord_flip() +
  labs(
    title = "Treatment Effects on Educational and Social Outcomes",
    subtitle = "Point estimates with 95% confidence intervals",
    x = "",
    y = "Treatment Effect (percentage points)"
  ) +
  theme(axis.text.y = element_text(hjust = 0.5))

ggsave("03_report/figure_treatment_effects.png", p2,
       width = 10, height = 6, dpi = 300)

cat("  Saved: 03_report/figure_treatment_effects.png\n")

# ==============================================================================
# 4. HETEROGENEITY VISUALIZATION
# ==============================================================================

cat("Creating heterogeneity visualization...\n")

# Calculate treatment effects by gender
het_data <- data %>%
  filter(!is.na(dropout)) %>%
  group_by(treatment_label, sex, year) %>%
  summarise(
    dropout_rate = mean(dropout, na.rm = TRUE) * 100,
    .groups = "drop"
  ) %>%
  pivot_wider(names_from = treatment_label, values_from = dropout_rate) %>%
  mutate(
    treatment_effect = Control - Treatment,
    year_label = paste("Year", year)
  )

p3 <- ggplot(het_data, aes(x = year_label, y = treatment_effect, group = sex, color = sex)) +
  geom_line(size = 1.2) +
  geom_point(size = 3) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  scale_color_manual(values = c("Male" = "#D55E00", "Female" = "#009E73"),
                     name = "Gender") +
  labs(
    title = "Treatment Effects on Dropout by Gender Over Time",
    subtitle = "Reduction in dropout rates (percentage points)",
    x = "Follow-up Period",
    y = "Treatment Effect (percentage points)"
  ) +
  theme(legend.position = "bottom")

ggsave("03_report/figure_heterogeneity_gender.png", p3,
       width = 10, height = 6, dpi = 300)

cat("  Saved: 03_report/figure_heterogeneity_gender.png\n")

# ==============================================================================
# 5. SECONDARY OUTCOMES VISUALIZATION
# ==============================================================================

cat("Creating secondary outcomes visualization...\n")

# Pregnancy and marriage rates
secondary_data <- data %>%
  filter(!is.na(married) | !is.na(pregnant)) %>%
  group_by(treatment_label, year) %>%
  summarise(
    pregnancy_rate = mean(pregnant, na.rm = TRUE) * 100,
    marriage_rate = mean(married, na.rm = TRUE) * 100,
    .groups = "drop"
  ) %>%
  pivot_longer(cols = c(pregnancy_rate, marriage_rate),
               names_to = "outcome_type",
               values_to = "rate") %>%
  mutate(
    outcome_label = ifelse(outcome_type == "pregnancy_rate", 
                          "Teen Pregnancy", "Early Marriage"),
    year_label = paste("Year", year)
  )

p4 <- ggplot(secondary_data, aes(x = year_label, y = rate, fill = treatment_label)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.7) +
  facet_wrap(~outcome_label) +
  scale_fill_manual(values = c("Control" = "#E69F00", "Treatment" = "#56B4E9"),
                    name = "Group") +
  labs(
    title = "Secondary Outcomes: Teen Pregnancy and Early Marriage",
    subtitle = "Comparison between treatment and control groups",
    x = "Follow-up Period",
    y = "Rate (%)"
  ) +
  theme(legend.position = "bottom")

ggsave("03_report/figure_secondary_outcomes.png", p4,
       width = 10, height = 6, dpi = 300)

cat("  Saved: 03_report/figure_secondary_outcomes.png\n")

# ==============================================================================
# 6. SAMPLE SIZES AND RESPONSE RATES
# ==============================================================================

cat("Creating sample composition visualization...\n")

# Sample sizes by treatment and year
sample_data <- data %>%
  filter(!is.na(dropout)) %>%
  group_by(treatment_label, year, sex) %>%
  summarise(n = n(), .groups = "drop") %>%
  mutate(year_label = paste("Year", year))

p5 <- ggplot(sample_data, aes(x = year_label, y = n, fill = sex)) +
  geom_col(position = "stack") +
  facet_wrap(~treatment_label) +
  scale_fill_manual(values = c("Male" = "#0072B2", "Female" = "#CC79A7"),
                    name = "Gender") +
  labs(
    title = "Sample Sizes by Treatment Group, Gender, and Follow-up Period",
    x = "Follow-up Period",
    y = "Number of Students"
  ) +
  theme(legend.position = "bottom")

ggsave("03_report/figure_sample_sizes.png", p5,
       width = 10, height = 6, dpi = 300)

cat("  Saved: 03_report/figure_sample_sizes.png\n")

# ==============================================================================
# 7. SUMMARY STATISTICS TABLE FOR REPORT
# ==============================================================================

cat("Creating summary tables...\n")

# Baseline characteristics summary
baseline_summary <- data %>%
  filter(year == 3) %>%
  distinct(student_id, .keep_all = TRUE) %>%
  group_by(treatment_label) %>%
  summarise(
    n_students = n(),
    pct_female = mean(sex == "Female", na.rm = TRUE) * 100,
    mean_age = mean(age_baseline, na.rm = TRUE),
    n_schools = n_distinct(school_id)
  )

write_csv(baseline_summary, "03_report/table_baseline_summary.csv")

cat("  Saved: 03_report/table_baseline_summary.csv\n")

# ==============================================================================
# 8. SAVE PLOT DATA FOR REPRODUCIBILITY
# ==============================================================================

# Save all plot data
plot_data <- list(
  dropout_rates = dropout_rates,
  results_plot = results_plot,
  het_data = het_data,
  secondary_data = secondary_data,
  sample_data = sample_data,
  baseline_summary = baseline_summary
)

saveRDS(plot_data, "01_data_derived/plot_data.rds")

cat("\n==============================================================================\n")
cat("VISUALIZATIONS COMPLETE!\n")
cat("==============================================================================\n")
cat("Figures saved to 03_report/:\n")
cat("- figure_dropout_by_gender.png\n")
cat("- figure_treatment_effects.png\n")
cat("- figure_heterogeneity_gender.png\n")
cat("- figure_secondary_outcomes.png\n")
cat("- figure_sample_sizes.png\n")
cat("- table_baseline_summary.csv\n")
cat("==============================================================================\n")
