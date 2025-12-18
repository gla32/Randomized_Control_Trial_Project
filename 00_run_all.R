# ==============================================================================
# MASTER SCRIPT: 00_run_all.R
# PURPOSE: Run complete analysis pipeline for Education RCT Impact Evaluation
# AUTHOR: Research Team
# DATE: December 2025
# ==============================================================================
#
# This script runs all analysis steps in sequence to produce the complete
# reproducibility package including cleaned data, analysis results, and report.
#
# INSTRUCTIONS:
# 1. Ensure all required packages are installed (run install script below if needed)
# 2. Set working directory to project root (pre_doc folder)
# 3. Run this script from start to finish
# 4. Output will be generated in 01_data_derived and 03_report folders
#
# ==============================================================================

# Clear environment
rm(list = ls())

# Set working directory to script location (works on any computer)
# Check if we're in the correct directory by looking for key folders
if (!dir.exists("01_data_derived") || !dir.exists("Raw data")) {
  # Try to detect script location
  if (!interactive()) {
    # Get script path from command line args
    args <- commandArgs(trailingOnly = FALSE)
    script_path <- sub("--file=", "", args[grep("--file=", args)])
    if (length(script_path) > 0) {
      setwd(dirname(script_path))
    }
  }
}

# Verify we're in the correct directory
if (!dir.exists("01_data_derived") || !dir.exists("Raw data")) {
  stop("Error: Cannot find project directories. Please run this script from the project root directory (pre_doc folder).")
}

cat("\n")
cat("================================================================================\n")
cat("EDUCATION RCT IMPACT EVALUATION - REPRODUCIBILITY PACKAGE\n")
cat("================================================================================\n")
cat("\n")
cat("Working directory:", getwd(), "\n")
cat("Starting complete analysis pipeline...\n")
cat("Start time:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
cat("\n")

# ==============================================================================
# CHECK AND INSTALL REQUIRED PACKAGES
# ==============================================================================

cat("Checking required packages...\n")

required_packages <- c("tidyverse", "fixest", "modelsummary", "knitr", 
                      "kableExtra", "ggplot2", "rmarkdown")

missing_packages <- required_packages[!(required_packages %in% installed.packages()[,"Package"])]

if(length(missing_packages) > 0) {
  cat("\nInstalling missing packages:", paste(missing_packages, collapse=", "), "\n")
  install.packages(missing_packages)
} else {
  cat("All required packages are installed.\n")
}

cat("\n")

# ==============================================================================
# STEP 1: DATA PROCESSING
# ==============================================================================

cat("================================================================================\n")
cat("STEP 1: DATA PROCESSING\n")
cat("================================================================================\n")
cat("\n")

tryCatch({
  source("02_code/01_data_processing.R")
  cat("\n✓ Data processing completed successfully\n\n")
}, error = function(e) {
  cat("\n✗ ERROR in data processing:\n")
  cat(conditionMessage(e), "\n\n")
  stop("Pipeline stopped due to data processing error")
})

# ==============================================================================
# STEP 2: DESCRIPTIVE ANALYSIS
# ==============================================================================

cat("================================================================================\n")
cat("STEP 2: DESCRIPTIVE ANALYSIS (Balance Checks & Attrition)\n")
cat("================================================================================\n")
cat("\n")

tryCatch({
  source("02_code/02_descriptive_analysis.R")
  cat("\n✓ Descriptive analysis completed successfully\n\n")
}, error = function(e) {
  cat("\n✗ ERROR in descriptive analysis:\n")
  cat(conditionMessage(e), "\n\n")
  stop("Pipeline stopped due to descriptive analysis error")
})

# ==============================================================================
# STEP 3: ECONOMETRIC ANALYSIS
# ==============================================================================

cat("================================================================================\n")
cat("STEP 3: ECONOMETRIC ANALYSIS (Regressions & Heterogeneity)\n")
cat("================================================================================\n")
cat("\n")

tryCatch({
  source("02_code/03_econometric_analysis.R")
  cat("\n✓ Econometric analysis completed successfully\n\n")
}, error = function(e) {
  cat("\n✗ ERROR in econometric analysis:\n")
  cat(conditionMessage(e), "\n\n")
  stop("Pipeline stopped due to econometric analysis error")
})

# ==============================================================================
# STEP 4: VISUALIZATIONS
# ==============================================================================

cat("================================================================================\n")
cat("STEP 4: VISUALIZATIONS\n")
cat("================================================================================\n")
cat("\n")

tryCatch({
  source("02_code/04_visualizations.R")
  cat("\n✓ Visualizations completed successfully\n\n")
}, error = function(e) {
  cat("\n✗ ERROR in visualizations:\n")
  cat(conditionMessage(e), "\n\n")
  stop("Pipeline stopped due to visualization error")
})

# ==============================================================================
# STEP 5: GENERATE REPORT
# ==============================================================================

cat("================================================================================\n")
cat("STEP 5: GENERATING FINAL REPORT\n")
cat("================================================================================\n")
cat("\n")

tryCatch({
  # Render R Markdown report to HTML
  cat("Rendering HTML report...\n")
  rmarkdown::render("03_report/Final_Report.Rmd", 
                   output_format = "html_document",
                   output_file = "Final_Report.html",
                   quiet = FALSE)
  cat("✓ HTML report generated: 03_report/Final_Report.html\n\n")
  
  # Render R Markdown report to PDF (requires LaTeX)
  cat("Rendering PDF report...\n")
  tryCatch({
    rmarkdown::render("03_report/Final_Report.Rmd", 
                     output_format = "pdf_document",
                     output_file = "Final_Report.pdf",
                     quiet = FALSE)
    cat("✓ PDF report generated: 03_report/Final_Report.pdf\n\n")
  }, error = function(e) {
    cat("⚠ Warning: PDF generation failed (LaTeX may not be installed)\n")
    cat("  HTML report is available as alternative.\n")
    cat("  Error message:", conditionMessage(e), "\n\n")
  })
  
}, error = function(e) {
  cat("\n✗ ERROR in report generation:\n")
  cat(conditionMessage(e), "\n\n")
  cat("Note: If LaTeX errors occur, the HTML version should still work.\n\n")
})

# ==============================================================================
# PIPELINE COMPLETE
# ==============================================================================

cat("\n")
cat("================================================================================\n")
cat("ANALYSIS PIPELINE COMPLETE!\n")
cat("================================================================================\n")
cat("\n")
cat("End time:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
cat("\n")
cat("OUTPUT FILES:\n")
cat("-------------\n")
cat("\n")
cat("Cleaned Data:\n")
cat("  - 01_data_derived/cleaned_data.rds\n")
cat("  - 01_data_derived/cleaned_data.csv\n")
cat("  - 01_data_derived/schools_clean.rds\n")
cat("\n")
cat("Analysis Results:\n")
cat("  - 01_data_derived/balance_table_school.csv\n")
cat("  - 01_data_derived/response_rates.csv\n")
cat("  - 01_data_derived/outcome_descriptives.csv\n")
cat("  - 01_data_derived/regression_models.rds\n")
cat("  - 01_data_derived/results_summary.csv\n")
cat("  - 01_data_derived/regression_table_*.html\n")
cat("\n")
cat("Visualizations:\n")
cat("  - 03_report/figure_dropout_by_gender.png\n")
cat("  - 03_report/figure_treatment_effects.png\n")
cat("  - 03_report/figure_heterogeneity_gender.png\n")
cat("  - 03_report/figure_secondary_outcomes.png\n")
cat("  - 03_report/figure_sample_sizes.png\n")
cat("\n")
cat("Final Report:\n")
cat("  - 03_report/Final_Report.html\n")
cat("  - 03_report/Final_Report.pdf (if LaTeX available)\n")
cat("\n")
cat("================================================================================\n")
cat("\n")
cat("To view the report:\n")
cat("  - Open 03_report/Final_Report.html in your web browser, or\n")
cat("  - Open 03_report/Final_Report.pdf in a PDF reader\n")
cat("\n")
cat("For questions or issues, see README.md\n")
cat("\n")
cat("================================================================================\n")
