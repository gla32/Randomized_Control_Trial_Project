# ==============================================================================
# SCRIPT: 00_reset_and_cleanup.R
# PURPOSE: Remove all generated files and reset project to initial state
# AUTHOR: Research Team
# DATE: December 2025
# ==============================================================================
#
# WARNING: This script will DELETE all generated analysis files!
# Use this to reset the project and start fresh.
#
# ==============================================================================

cat("\n")
cat("================================================================================\n")
cat("PROJECT RESET AND CLEANUP UTILITY\n")
cat("================================================================================\n")
cat("\n")

# Set working directory
setwd("/Users/gilbertakuja/pre_doc")

cat("Current working directory:", getwd(), "\n\n")

# ==============================================================================
# OPTION 1: REMOVE ONLY GENERATED OUTPUT FILES (keep scripts)
# ==============================================================================

cat("Choose cleanup option:\n")
cat("1. Remove ONLY generated output files (keep all scripts and documentation)\n")
cat("2. Remove EVERYTHING including scripts (full reset to original state)\n")
cat("\n")

# For non-interactive mode, default to option 1 (safer)
cleanup_option <- 1

cat("Proceeding with Option", cleanup_option, "\n\n")

# ==============================================================================
# REMOVE GENERATED DATA FILES
# ==============================================================================

cat("================================================================================\n")
cat("STEP 1: Removing generated data files from 01_data_derived/\n")
cat("================================================================================\n\n")

data_files <- list.files("01_data_derived", full.names = TRUE, recursive = TRUE)

if (length(data_files) > 0) {
  cat("Files to be deleted:\n")
  for (f in data_files) {
    cat("  -", f, "\n")
  }
  cat("\n")
  
  # Delete files
  unlink("01_data_derived/*", recursive = TRUE)
  cat("✓ Removed", length(data_files), "files from 01_data_derived/\n\n")
} else {
  cat("No files to remove in 01_data_derived/\n\n")
}

# ==============================================================================
# REMOVE GENERATED REPORT FILES
# ==============================================================================

cat("================================================================================\n")
cat("STEP 2: Removing generated reports and figures from 03_report/\n")
cat("================================================================================\n\n")

# Remove HTML and PDF reports
report_files <- c(
  "03_report/Final_Report.html",
  "03_report/Final_Report.pdf",
  "03_report/Final_Report.log",
  "03_report/Final_Report.tex",
  "03_report/Final_Report.knit.md"
)

removed_reports <- 0
for (f in report_files) {
  if (file.exists(f)) {
    cat("  Removing:", f, "\n")
    unlink(f)
    removed_reports <- removed_reports + 1
  }
}

# Remove figures
figure_files <- list.files("03_report", pattern = "^figure_.*\\.png$", full.names = TRUE)
if (length(figure_files) > 0) {
  cat("\n  Removing", length(figure_files), "figure files:\n")
  for (f in figure_files) {
    cat("    -", basename(f), "\n")
    unlink(f)
  }
  removed_reports <- removed_reports + length(figure_files)
}

# Remove table files
table_files <- list.files("03_report", pattern = "^table_.*\\.csv$", full.names = TRUE)
if (length(table_files) > 0) {
  cat("\n  Removing", length(table_files), "table files:\n")
  for (f in table_files) {
    cat("    -", basename(f), "\n")
    unlink(f)
  }
  removed_reports <- removed_reports + length(table_files)
}

cat("\n✓ Removed", removed_reports, "files from 03_report/\n\n")

# ==============================================================================
# OPTION 2: REMOVE SCRIPTS AND DOCUMENTATION (if selected)
# ==============================================================================

if (cleanup_option == 2) {
  cat("================================================================================\n")
  cat("STEP 3: Removing analysis scripts and documentation\n")
  cat("================================================================================\n\n")
  
  # Remove code scripts
  code_files <- list.files("02_code", full.names = TRUE)
  if (length(code_files) > 0) {
    cat("Removing", length(code_files), "script files from 02_code/:\n")
    for (f in code_files) {
      cat("  -", basename(f), "\n")
    }
    unlink("02_code/*")
    cat("\n✓ Code scripts removed\n\n")
  }
  
  # Remove R Markdown report
  if (file.exists("03_report/Final_Report.Rmd")) {
    cat("Removing 03_report/Final_Report.Rmd\n")
    unlink("03_report/Final_Report.Rmd")
  }
  
  # Remove master scripts
  master_scripts <- c(
    "00_run_all.R",
    "00_install_packages.R"
  )
  
  cat("\nRemoving master scripts:\n")
  for (f in master_scripts) {
    if (file.exists(f)) {
      cat("  -", f, "\n")
      unlink(f)
    }
  }
  
  # Remove documentation
  doc_files <- c(
    "README.md",
    "INSTRUCTIONS_TO_RUN_ANALYSIS.md"
  )
  
  cat("\nRemoving documentation:\n")
  for (f in doc_files) {
    if (file.exists(f)) {
      cat("  -", f, "\n")
      unlink(f)
    }
  }
  
  cat("\n✓ All scripts and documentation removed\n\n")
}

# ==============================================================================
# VERIFICATION
# ==============================================================================

cat("================================================================================\n")
cat("CLEANUP VERIFICATION\n")
cat("================================================================================\n\n")

# Check data_derived
remaining_data <- list.files("01_data_derived")
cat("Files remaining in 01_data_derived/:", length(remaining_data), "\n")

# Check report folder
remaining_reports <- list.files("03_report", 
                               pattern = "\\.(html|pdf|png|csv)$")
cat("Generated files remaining in 03_report/:", length(remaining_reports), "\n")

if (cleanup_option == 2) {
  remaining_code <- list.files("02_code")
  cat("Files remaining in 02_code/:", length(remaining_code), "\n")
}

cat("\n")

# ==============================================================================
# CLEANUP COMPLETE
# ==============================================================================

cat("================================================================================\n")
cat("CLEANUP COMPLETE!\n")
cat("================================================================================\n")
cat("\n")

if (cleanup_option == 1) {
  cat("✓ All generated output files have been removed\n")
  cat("✓ Analysis scripts and documentation preserved\n")
  cat("\n")
  cat("Project status: Ready for fresh analysis run\n")
  cat("To re-run analysis: source('00_run_all.R')\n")
} else {
  cat("✓ Complete reset to original state\n")
  cat("✓ All generated files, scripts, and documentation removed\n")
  cat("\n")
  cat("Project status: Reset to raw data only\n")
  cat("Remaining folders:\n")
  cat("  - Raw data/ (preserved)\n")
  cat("  - 01_data_derived/ (empty)\n")
  cat("  - 02_code/ (empty or removed)\n")
  cat("  - 03_report/ (empty or only .Rmd file)\n")
}

cat("\n")
cat("================================================================================\n")
