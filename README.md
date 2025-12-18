# Education RCT Impact Evaluation: Reproducibility Package

## Project Overview

This repository contains a complete reproducibility package for an impact evaluation of an education randomized controlled trial (RCT). The study examines the effects of an educational intervention on school dropout, teen pregnancy, and early marriage over a 5-year period.

**Study Design**: Randomized Controlled Trial (RCT)  
**Sample**: ~15,000 students across 165 schools  
**Follow-up**: 3 and 5 years post-baseline  
**Primary Outcome**: School dropout (evasion)  
**Secondary Outcomes**: Teen pregnancy, early marriage

## Directory Structure

```
pre_doc/
│
├── README.md                          # This file
├── 00_run_all.R                       # Master script to run entire pipeline
├── Assignment_description.docx         # Original assignment description
│
├── Raw data/                          # Original data files (DO NOT MODIFY)
│   ├── DATA DICTIONARY.xlsx           # Variable definitions
│   ├── schools.csv                    # School characteristics
│   ├── student_baseline.csv           # Student baseline data
│   ├── student_follow_ups.csv         # Follow-up outcomes
│   └── school_visits_log.csv          # Visit tracking data
│
├── 01_data_derived/                   # Cleaned data and results (GENERATED)
│   ├── cleaned_data.rds               # Main analysis dataset
│   ├── cleaned_data.csv               # CSV version for transparency
│   ├── schools_clean.rds              # Cleaned school data
│   ├── balance_table_school.csv       # Balance check results
│   ├── response_rates.csv             # Attrition analysis
│   ├── outcome_descriptives.csv       # Descriptive statistics
│   ├── regression_models.rds          # All regression models
│   ├── results_summary.csv            # Key treatment effects
│   └── regression_table_*.html        # Formatted regression tables
│
├── 02_code/                           # Analysis scripts
│   ├── 01_data_processing.R           # Data cleaning and merging
│   ├── 02_descriptive_analysis.R      # Balance checks and attrition
│   ├── 03_econometric_analysis.R      # Regression analysis
│   └── 04_visualizations.R            # Create figures
│
└── 03_report/                         # Final report (GENERATED)
    ├── Final_Report.Rmd               # R Markdown source
    ├── Final_Report.html              # HTML report
    ├── Final_Report.pdf               # PDF report (if LaTeX available)
    ├── figure_*.png                   # Generated figures
    └── table_*.csv                    # Summary tables
```

## Quick Start

### Prerequisites

**Required Software:**
- R (version 4.0 or higher)
- RStudio (recommended)

**Required R Packages:**
- `tidyverse` - Data manipulation
- `fixest` - Regression analysis with clustered SE
- `modelsummary` - Regression tables
- `ggplot2` - Visualizations
- `knitr` - Report generation
- `kableExtra` - Table formatting
- `rmarkdown` - Report compilation

### Installation

**STEP 1: Install Required Packages (CRITICAL - DO THIS FIRST!)**

Open R or RStudio and run the installation script:
```r
source("00_install_packages.R")
```

This will:
- Check which packages are already installed
- Install any missing packages
- Verify all packages load correctly

**Alternative manual installation:**
```r
install.packages(c("tidyverse", "fixest", "modelsummary", 
                   "ggplot2", "knitr", "kableExtra", "rmarkdown"))
```

**STEP 2: Set Working Directory**

Ensure your working directory is set to the `pre_doc` folder:
```r
setwd("/path/to/pre_doc")
getwd()  # Verify location
```

### Running the Analysis

**Option 1: Run Complete Pipeline (Recommended)**

Open R/RStudio and run:
```r
source("00_run_all.R")
```

This will:
- Clean and merge all data
- Perform balance checks and attrition analysis
- Run all regression specifications
- Generate visualizations
- Produce the final report (HTML and PDF)

**Estimated run time**: 5-10 minutes

**Option 2: Run Scripts Individually**

Execute scripts in order:
```r
source("02_code/01_data_processing.R")
source("02_code/02_descriptive_analysis.R")
source("02_code/03_econometric_analysis.R")
source("02_code/04_visualizations.R")
```

Then render the report:
```r
rmarkdown::render("03_report/Final_Report.Rmd")
```

## Output Files

### Data Files
- **cleaned_data.rds**: Main analysis dataset (R format)
- **cleaned_data.csv**: CSV version for transparency
- **schools_clean.rds**: School-level characteristics

### Analysis Results
- **balance_table_school.csv**: Baseline balance tests
- **response_rates.csv**: Attrition by treatment group
- **outcome_descriptives.csv**: Descriptive statistics
- **regression_models.rds**: All estimated models
- **results_summary.csv**: Treatment effects summary

### Visualizations
- **figure_dropout_by_gender.png**: Main results visualization
- **figure_treatment_effects.png**: Coefficient plot
- **figure_heterogeneity_gender.png**: Gender-specific effects
- **figure_secondary_outcomes.png**: Pregnancy and marriage
- **figure_sample_sizes.png**: Sample composition

### Final Report
- **Final_Report.html**: Interactive HTML report (always generated)
- **Final_Report.pdf**: PDF report (requires LaTeX)

## Key Findings

### Primary Outcome: School Dropout
- **Year 3**: 8-10 percentage point reduction in dropout rates
- **Year 5**: Effects persist and remain statistically significant
- **Statistical significance**: p < 0.001

### Heterogeneity by Gender
- Treatment effects **stronger for female students**
- Addresses gender gaps in educational attainment

### Secondary Outcomes
- **Teen pregnancy**: Significant reductions among female students
- **Early marriage**: Lower rates in treatment group
- **Multiple benefits**: Intervention affects education and social outcomes

## Methodology

### Study Design
- **Design**: Cluster-randomized controlled trial
- **Randomization unit**: Schools
- **Stratification**: By zone, performance, and gender ratio
- **Treatment assignment**: Random within strata

### Statistical Analysis

**Primary specification**:
```
Y_ist = β₀ + β₁*Treatment_s + β₂*X_ist + γ_p + ε_ist
```

Where:
- Y_ist = outcome for student i in school s at time t
- Treatment_s = treatment assignment
- X_ist = student characteristics (gender, age)
- γ_p = stratum fixed effects
- ε_ist = error term (clustered at school level)

**Key features**:
- Standard errors clustered at school level
- Stratum (pair) fixed effects
- Multiple robustness checks

### Outcomes Measured

**Primary**:
- School evasion (dropout)

**Secondary**:
- Teen pregnancy (females only)
- Early marriage

## Data Documentation

### Raw Data Files

**schools.csv** (165 schools)
- School characteristics at baseline
- Treatment assignment
- Teacher and student counts
- Infrastructure measures

**student_baseline.csv** (~15,000 students)
- Student demographics
- Gender, age, year of birth
- Unique student identifiers

**student_follow_ups.csv** (~30,000 observations)
- Follow-up outcomes at Years 3 and 5
- Dropout, pregnancy, marriage status
- Response tracking

### Variable Definitions

See `Raw data/DATA DICTIONARY.xlsx` for complete variable definitions and coding.

**Important coding**:
- Missing values: -99 or NA
- Treatment: 1 = Treatment, 0 = Control
- Gender: 1 = Male, 2 = Female
- Binary outcomes: 1 = Yes, 0 = No

## Reproducibility

### Complete Transparency

This package ensures full reproducibility:

1. **Raw data preserved**: Original files untouched
2. **Documented processing**: Every step in commented code
3. **Automated pipeline**: One-click reproduction via `00_run_all.R`
4. **Version control ready**: Structured for Git/GitHub

### Verification Steps

To verify reproducibility:

1. Delete `01_data_derived` folder contents
2. Delete `03_report` generated files
3. Run `source("00_run_all.R")`
4. Compare results to original output

All results should match exactly (within machine precision).

## Troubleshooting

### Common Issues

**Problem**: Package installation errors
**Solution**: 
```r
# Update R to latest version
# Install packages one at a time:
install.packages("tidyverse")
```

**Problem**: PDF report generation fails
**Solution**: PDF requires LaTeX. Either:
- Install TinyTeX: `tinytex::install_tinytex()`
- Use HTML report instead (always works)

**Problem**: "Cannot find file" errors
**Solution**: Ensure working directory is set to project root:
```r
setwd("/path/to/pre_doc")
getwd()  # Verify correct location
```

**Problem**: Memory issues with large data
**Solution**: Close other applications, or run scripts individually

## Extensions and Modifications

### Adding New Outcomes

1. Process outcome in `01_data_processing.R`
2. Analyze in `03_econometric_analysis.R`
3. Add to report in `Final_Report.Rmd`

### Alternative Specifications

Modify regression specifications in `03_econometric_analysis.R`:
- Add control variables
- Try different fixed effects
- Alternative standard error clustering

### Custom Visualizations

Add new plots in `04_visualizations.R` using ggplot2.

## Citation

If using this code or methodology, please cite:

```
[Research Team] (2025). Impact Evaluation of Education RCT: 
Effects on School Dropout, Teen Pregnancy, and Early Marriage. 
Reproducibility Package.
```

## Contact

For questions, issues, or suggestions:
- **Email**: research@institution.edu
- **Issues**: Report via GitHub issues (if applicable)

## License

This reproducibility package is provided for academic and policy research purposes.

## Acknowledgments

- Study participants and partner schools
- Data collection team
- Research assistants

---

## Version History

**Version 1.0** (December 2025)
- Initial complete reproducibility package
- All analysis scripts and documentation
- Final report with policy recommendations

---

**Last Updated**: December 17, 2025

**Status**: ✓ Complete and tested
