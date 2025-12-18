#!/bin/bash
# ==============================================================================
# SCRIPT: reset_project.sh
# PURPOSE: Remove all generated files and reset project to initial state
# AUTHOR: Research Team
# DATE: December 2025
# ==============================================================================
#
# WARNING: This script will DELETE all generated analysis files!
# Use this to reset the project and start fresh.
#
# USAGE:
#   chmod +x reset_project.sh    # Make executable (first time only)
#   ./reset_project.sh           # Run with default (Option 1)
#   ./reset_project.sh full      # Full reset (Option 2)
#
# ==============================================================================

echo ""
echo "================================================================================"
echo "PROJECT RESET AND CLEANUP UTILITY"
echo "================================================================================"
echo ""

# Navigate to project directory
cd "$(dirname "$0")" || exit
echo "Working directory: $(pwd)"
echo ""

# Determine cleanup option
if [ "$1" = "full" ]; then
    CLEANUP_OPTION=2
    echo "Mode: FULL RESET (removes scripts and documentation)"
else
    CLEANUP_OPTION=1
    echo "Mode: OUTPUT FILES ONLY (preserves scripts and documentation)"
fi
echo ""

# ==============================================================================
# OPTION 1: REMOVE GENERATED OUTPUT FILES
# ==============================================================================

echo "================================================================================"
echo "STEP 1: Removing generated data files from 01_data_derived/"
echo "================================================================================"
echo ""

if [ -d "01_data_derived" ]; then
    file_count=$(find 01_data_derived -type f | wc -l | tr -d ' ')
    if [ "$file_count" -gt 0 ]; then
        echo "Files to be deleted: $file_count"
        find 01_data_derived -type f -exec echo "  - {}" \;
        echo ""
        rm -f 01_data_derived/*
        echo "✓ Removed $file_count files from 01_data_derived/"
    else
        echo "No files to remove in 01_data_derived/"
    fi
else
    echo "Directory 01_data_derived/ does not exist"
fi
echo ""

# ==============================================================================
# REMOVE GENERATED REPORT FILES
# ==============================================================================

echo "================================================================================"
echo "STEP 2: Removing generated reports and figures from 03_report/"
echo "================================================================================"
echo ""

removed_count=0

# Remove report files
for file in Final_Report.html Final_Report.pdf Final_Report.log Final_Report.tex Final_Report.knit.md; do
    if [ -f "03_report/$file" ]; then
        echo "  Removing: 03_report/$file"
        rm -f "03_report/$file"
        ((removed_count++))
    fi
done

# Remove figure files
if ls 03_report/figure_*.png 1> /dev/null 2>&1; then
    echo ""
    echo "  Removing figure files:"
    for file in 03_report/figure_*.png; do
        echo "    - $(basename "$file")"
        rm -f "$file"
        ((removed_count++))
    done
fi

# Remove table files
if ls 03_report/table_*.csv 1> /dev/null 2>&1; then
    echo ""
    echo "  Removing table files:"
    for file in 03_report/table_*.csv; do
        echo "    - $(basename "$file")"
        rm -f "$file"
        ((removed_count++))
    done
fi

echo ""
echo "✓ Removed $removed_count files from 03_report/"
echo ""

# ==============================================================================
# OPTION 2: REMOVE SCRIPTS AND DOCUMENTATION
# ==============================================================================

if [ "$CLEANUP_OPTION" -eq 2 ]; then
    echo "================================================================================"
    echo "STEP 3: Removing analysis scripts and documentation"
    echo "================================================================================"
    echo ""
    
    # Remove code scripts
    if [ -d "02_code" ]; then
        code_count=$(find 02_code -type f | wc -l | tr -d ' ')
        if [ "$code_count" -gt 0 ]; then
            echo "Removing $code_count script files from 02_code/:"
            find 02_code -type f -exec basename {} \; | sed 's/^/  - /'
            rm -f 02_code/*
            echo ""
            echo "✓ Code scripts removed"
        fi
    fi
    echo ""
    
    # Remove R Markdown report
    if [ -f "03_report/Final_Report.Rmd" ]; then
        echo "Removing 03_report/Final_Report.Rmd"
        rm -f "03_report/Final_Report.Rmd"
    fi
    
    # Remove master scripts
    echo ""
    echo "Removing master scripts:"
    for file in 00_run_all.R 00_install_packages.R 00_reset_and_cleanup.R; do
        if [ -f "$file" ]; then
            echo "  - $file"
            rm -f "$file"
        fi
    done
    
    # Remove documentation
    echo ""
    echo "Removing documentation:"
    for file in README.md INSTRUCTIONS_TO_RUN_ANALYSIS.md; do
        if [ -f "$file" ]; then
            echo "  - $file"
            rm -f "$file"
        fi
    done
    
    # Remove this script itself (if full reset)
    if [ -f "reset_project.sh" ]; then
        echo "  - reset_project.sh (this script)"
        # We'll delete it at the very end
    fi
    
    echo ""
    echo "✓ All scripts and documentation removed"
    echo ""
fi

# ==============================================================================
# VERIFICATION
# ==============================================================================

echo "================================================================================"
echo "CLEANUP VERIFICATION"
echo "================================================================================"
echo ""

# Check data_derived
data_remaining=$(find 01_data_derived -type f 2>/dev/null | wc -l | tr -d ' ')
echo "Files remaining in 01_data_derived/: $data_remaining"

# Check report folder
report_remaining=$(find 03_report -type f \( -name "*.html" -o -name "*.pdf" -o -name "*.png" -o -name "*.csv" \) 2>/dev/null | wc -l | tr -d ' ')
echo "Generated files remaining in 03_report/: $report_remaining"

if [ "$CLEANUP_OPTION" -eq 2 ]; then
    code_remaining=$(find 02_code -type f 2>/dev/null | wc -l | tr -d ' ')
    echo "Files remaining in 02_code/: $code_remaining"
fi

echo ""

# ==============================================================================
# CLEANUP COMPLETE
# ==============================================================================

echo "================================================================================"
echo "CLEANUP COMPLETE!"
echo "================================================================================"
echo ""

if [ "$CLEANUP_OPTION" -eq 1 ]; then
    echo "✓ All generated output files have been removed"
    echo "✓ Analysis scripts and documentation preserved"
    echo ""
    echo "Project status: Ready for fresh analysis run"
    echo "To re-run analysis in R: source('00_run_all.R')"
else
    echo "✓ Complete reset to original state"
    echo "✓ All generated files, scripts, and documentation removed"
    echo ""
    echo "Project status: Reset to raw data only"
    echo "Remaining folders:"
    echo "  - Raw data/ (preserved)"
    echo "  - 01_data_derived/ (empty)"
    echo "  - 02_code/ (empty)"
    echo "  - 03_report/ (empty)"
    
    # Delete this script itself as final step
    echo ""
    echo "Removing reset_project.sh (this script)..."
    rm -f "$0"
fi

echo ""
echo "================================================================================"
