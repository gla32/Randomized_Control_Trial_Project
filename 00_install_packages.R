# ==============================================================================
# SCRIPT: 00_install_packages.R
# PURPOSE: Install all required R packages for the analysis
# AUTHOR: Research Team
# DATE: December 2025
# ==============================================================================
#
# Run this script FIRST before running any analysis
# This only needs to be done once (or when packages need updating)
#
# ==============================================================================

cat("\n")
cat("================================================================================\n")
cat("INSTALLING REQUIRED PACKAGES FOR EDUCATION RCT ANALYSIS\n")
cat("================================================================================\n")
cat("\n")

# List of required packages
required_packages <- c(
  "tidyverse",    # Data manipulation and visualization
  "fixest",       # Fast fixed-effects regressions with clustered SE
  "modelsummary", # Regression tables
  "ggplot2",      # Visualizations (included in tidyverse)
  "knitr",        # Report generation
  "kableExtra",   # Table formatting
  "rmarkdown"     # R Markdown reports
)

cat("Packages to install/check:\n")
cat(paste("-", required_packages, collapse = "\n"), "\n\n")

# Check which packages are already installed
installed <- installed.packages()[, "Package"]
to_install <- required_packages[!(required_packages %in% installed)]

if (length(to_install) == 0) {
  cat("✓ All required packages are already installed!\n\n")
} else {
  cat("Installing missing packages:\n")
  cat(paste("-", to_install, collapse = "\n"), "\n\n")
  
  # Install missing packages
  for (pkg in to_install) {
    cat("Installing", pkg, "...\n")
    tryCatch({
      install.packages(pkg, dependencies = TRUE)
      cat("  ✓", pkg, "installed successfully\n\n")
    }, error = function(e) {
      cat("  ✗ Error installing", pkg, ":\n")
      cat("   ", conditionMessage(e), "\n\n")
    })
  }
}

# Verify all packages can be loaded
cat("================================================================================\n")
cat("VERIFYING PACKAGE INSTALLATION\n")
cat("================================================================================\n\n")

all_loaded <- TRUE
for (pkg in required_packages) {
  tryCatch({
    library(pkg, character.only = TRUE)
    cat("✓", pkg, "loaded successfully\n")
  }, error = function(e) {
    cat("✗", pkg, "FAILED to load:\n")
    cat("  ", conditionMessage(e), "\n")
    all_loaded <- FALSE
  })
}

cat("\n")
if (all_loaded) {
  cat("================================================================================\n")
  cat("SUCCESS! All packages installed and loaded correctly.\n")
  cat("================================================================================\n")
  cat("\n")
  cat("You can now run the analysis:\n")
  cat("  source('00_run_all.R')\n")
  cat("\n")
} else {
  cat("================================================================================\n")
  cat("WARNING: Some packages failed to load.\n")
  cat("================================================================================\n")
  cat("\n")
  cat("Please try:\n")
  cat("1. Restart R/RStudio\n")
  cat("2. Update R to the latest version\n")
  cat("3. Run this script again\n")
  cat("4. Install packages individually if needed:\n")
  cat("   install.packages('package_name')\n")
  cat("\n")
}

cat("Package installation complete!\n")
cat("================================================================================\n")
